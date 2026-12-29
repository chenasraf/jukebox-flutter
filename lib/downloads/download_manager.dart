import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:jukebox_core/models/podcast.dart';
import 'package:jukebox_core/services/diagnostic_log.dart';

import 'package:jukebox/downloads/download_files.dart';
import 'package:jukebox/downloads/download_index.dart';
import 'package:jukebox/downloads/download_transport.dart';
import 'package:jukebox/downloads/network_gate.dart';
import 'package:jukebox/downloads/stream_links.dart';

enum DownloadPhase { queued, waitingForWifi, downloading, failed }

/// How far a download that hasn't finished has got.
class DownloadProgress {
  final DownloadPhase phase;
  final int received;
  final int? total;

  const DownloadProgress(this.phase, {this.received = 0, this.total});

  /// From 0 to 1, or null while the size is unknown.
  double? get fraction {
    final t = total;
    if (t == null || t <= 0) return null;
    return (received / t).clamp(0.0, 1.0);
  }

  DownloadProgress copyWith({
    DownloadPhase? phase,
    int? received,
    int? total,
  }) => DownloadProgress(
    phase ?? this.phase,
    received: received ?? this.received,
    total: total ?? this.total,
  );
}

/// An episode's place on this device: downloaded, on its way, or neither.
class DownloadStatus {
  final DownloadEntry? entry;
  final DownloadProgress? progress;

  const DownloadStatus({this.entry, this.progress});

  static const none = DownloadStatus();

  bool get downloaded => entry != null;

  /// Asked for and not finished or failed: it can be cancelled.
  bool get active =>
      progress != null && progress!.phase != DownloadPhase.failed;

  bool get failed => progress?.phase == DownloadPhase.failed;
}

typedef EpisodeSource =
    ({Uri uri, Map<String, String> headers}) Function(PodcastEpisode episode);

/// Brings a cover's bytes down, or answers null when it can't.
typedef CoverFetcher = Future<List<int>?> Function(String url);

/// The episodes this device keeps for listening with no connection, per
/// account: asking for them, following them down, and letting them go.
///
/// Files sit in a folder of the account's own under [root]; signing out takes
/// that folder with it, the same as every other cache the account leaves.
class DownloadManager extends ChangeNotifier {
  DownloadManager({
    required Future<Directory> Function() root,
    required DownloadTransport Function() transport,
    required String? Function() account,
    required EpisodeSource source,
    DownloadTransport Function()? fallbackTransport,
    StreamLinkSigner? signLink,
    NetworkGate? gate,
    bool Function()? overMobileData,
    CoverFetcher? fetchCover,
    String? Function(String? url)? coverUrl,
    DateTime Function()? now,
  }) : _root = root,
       _makeTransport = transport,
       _makeFallback = fallbackTransport,
       _signLink = signLink,
       _account = account,
       _source = source,
       _gate = gate ?? ConnectivityNetworkGate(),
       _overMobileData = overMobileData ?? (() => false),
       _fetchCover = fetchCover,
       _coverUrl = coverUrl ?? ((url) => url),
       _now = now ?? DateTime.now;

  static DownloadManager? _instance;

  /// The app's downloads, once [install] has run; null on hosts without any.
  static DownloadManager? get maybeInstance => _instance;

  static void install(DownloadManager manager) => _instance = manager;

  final Future<Directory> Function() _root;
  final DownloadTransport Function() _makeTransport;

  /// Used instead of a transport that [DownloadTransport.persistsJobs] when
  /// the server has no signed links to hand it.
  final DownloadTransport Function()? _makeFallback;
  final StreamLinkSigner? _signLink;
  final String? Function() _account;
  final EpisodeSource _source;
  final NetworkGate _gate;
  final bool Function() _overMobileData;
  final CoverFetcher? _fetchCover;
  final String? Function(String? url) _coverUrl;
  final DateTime Function() _now;

  DownloadIndex? _index;
  String? _folder;

  /// What new downloads start on.
  DownloadTransport? _transport;

  /// Every transport started this session, with what it reports: one fallen
  /// back from may still be carrying downloads.
  final Map<DownloadTransport, StreamSubscription<TransportUpdate>>
  _transports = {};
  StreamSubscription<bool>? _wifiUpdates;

  /// Signed links handed out in a row for one download, each refused as
  /// expired; capped so a server that refuses every link isn't asked forever.
  final Map<int, int> _renewals = {};
  final Set<int> _starting = {};
  static const _maxRenewals = 3;
  bool _onWifi = true;
  bool _disposed = false;

  final Map<int, DownloadProgress> _progress = {};

  /// Waiting for Wi-Fi without the transport holding them, so they start
  /// from here once it's back.
  final Set<int> _held = {};
  final Set<int> _completing = {};
  final Set<int> _canceling = {};
  final Map<int, ValueNotifier<DownloadStatus>> _watchers = {};

  /// Finished downloads, newest first.
  List<DownloadEntry> get entries => _index?.entries ?? const [];

  /// Episodes asked for and not yet down.
  List<PodcastEpisode> get pending => _index?.pending ?? const [];

  int get totalBytes => _index?.totalBytes ?? 0;

  bool get isEmpty => entries.isEmpty && pending.isEmpty;

  DownloadEntry? entry(int episodeId) => _index?[episodeId];

  bool isDownloaded(int episodeId) => _index?.contains(episodeId) ?? false;

  DownloadProgress? progressOf(int episodeId) => _progress[episodeId];

  DownloadStatus statusOf(int episodeId) {
    final entry = _index?[episodeId];
    final progress = _progress[episodeId];
    if (entry == null && progress == null) return DownloadStatus.none;
    return DownloadStatus(entry: entry, progress: progress);
  }

  /// [episodeId]'s status as it changes, for a row that redraws only when
  /// its own episode's does.
  ValueListenable<DownloadStatus> watch(int episodeId) => _watchers.putIfAbsent(
    episodeId,
    () => ValueNotifier(statusOf(episodeId)),
  );

  /// The downloaded file for [episodeId], when it's on this device.
  File? localFile(int episodeId) {
    final index = _index;
    final entry = index?[episodeId];
    if (index == null || entry == null) return null;
    final file = index.fileOf(entry);
    return file.existsSync() ? file : null;
  }

  /// The cover kept with a download for [url], an episode's `image`, so it
  /// shows with no connection.
  File? coverFile(String? url) {
    final index = _index;
    if (index == null || url == null || url.isEmpty) return null;
    final name = _coverName(url);
    for (final e in index.entries) {
      if (e.coverFileName == name) return index.coverOf(e);
    }
    return null;
  }

  static String _coverName(String url) => stableHash(url);

  bool get _wifiOnly => _gate.applies && !_overMobileData();

  String _jobId(int episodeId) => '$_folder-$episodeId';

  int? _episodeOf(String jobId) {
    final prefix = '$_folder-';
    if (_folder == null || !jobId.startsWith(prefix)) return null;
    return int.tryParse(jobId.substring(prefix.length));
  }

  File _targetOf(DownloadIndex index, int episodeId) =>
      File('${index.directory.path}/$episodeId.download');

  DownloadTransport _ensureTransport() =>
      _transport ?? _adopt(_makeTransport());

  DownloadTransport _adopt(DownloadTransport transport) {
    _transport = transport;
    _transports[transport] ??= transport.updates.listen(_onTransport);
    if (transport.waitsForWifi) unawaited(transport.setWifiOnly(_wifiOnly));
    return transport;
  }

  /// The server can't sign links, so downloads go through the transport that
  /// keeps nothing outside the app, with the account's sign-in. Null when
  /// there is none to fall back to.
  DownloadTransport? _fallBack() {
    final make = _makeFallback;
    if (make == null) return null;
    DiagnosticLog.instance.info(
      'downloads',
      'No signed stream links on this server; downloading in the app',
    );
    return _adopt(make());
  }

  /// Reads the signed-in account's downloads and picks up the ones that
  /// hadn't finished. Again after every sign-in.
  Future<void> load() async {
    final account = _account();
    _progress.clear();
    _held.clear();
    if (account == null) {
      _index = null;
      _folder = null;
      _changedAll();
      return;
    }
    final folder = accountFolderName(account);
    final root = await _root();
    final index = DownloadIndex(Directory('${root.path}/downloads/$folder'));
    await index.load();
    _index = index;
    _folder = folder;
    _watchWifi();
    _changedAll();
    // Left running rather than awaited: this is on the way to the first
    // frame, and the platform's transfer service can be slow to answer.
    if (index.pending.isNotEmpty) _resumed = _resumePending(index);
  }

  /// Completes once the index has every change so far on disk.
  Future<void> flush() => _index?.flush() ?? Future.value();

  Future<void> _resumed = Future.value();

  /// Completes once downloads left unfinished by an earlier run have been
  /// picked up again.
  @visibleForTesting
  Future<void> get resumed => _resumed;

  void _watchWifi() {
    if (_wifiUpdates != null || !_gate.applies) return;
    try {
      _wifiUpdates = _gate.wifiChanges.listen(
        _onWifiChanged,
        onError: (Object e) =>
            DiagnosticLog.instance.warning('downloads', 'Network watch: $e'),
      );
    } catch (e) {
      DiagnosticLog.instance.warning('downloads', 'Network watch: $e');
    }
  }

  Future<void> _resumePending(DownloadIndex index) async {
    final Set<String> carried;
    try {
      carried = await _ensureTransport().restore();
    } catch (e) {
      DiagnosticLog.instance.warning('downloads', 'Not picked up again: $e');
      return;
    }
    for (final episode in index.pending) {
      if (!identical(index, _index) || !index.isPending(episode.id)) continue;
      if (_progress.containsKey(episode.id)) continue;
      if (carried.contains(_jobId(episode.id))) {
        _set(episode.id, const DownloadProgress(DownloadPhase.queued));
      } else if (await _targetOf(index, episode.id).exists()) {
        // Finished while the app wasn't there to hear it.
        await _complete(episode.id, null);
      } else {
        await _begin(episode);
      }
    }
  }

  /// Starts bringing [episode] down, unless it's already here or on its way.
  Future<void> download(PodcastEpisode episode) async {
    final index = _index;
    if (index == null) return;
    if (index.contains(episode.id)) return;
    final status = statusOf(episode.id);
    if (status.active) return;
    index.addPending(episode);
    await _begin(episode);
  }

  Future<void> _begin(PodcastEpisode episode) async {
    final id = episode.id;
    if (!_starting.add(id)) return;
    try {
      await _start(episode);
    } finally {
      _starting.remove(id);
    }
  }

  Future<void> _start(PodcastEpisode episode) async {
    final index = _index;
    if (index == null) return;
    final id = episode.id;
    final transport = _ensureTransport();
    if (_wifiOnly) _onWifi = await _gate.onWifi();
    final waiting = _wifiOnly && !_onWifi;
    if (waiting && !transport.waitsForWifi) {
      _set(id, const DownloadProgress(DownloadPhase.waitingForWifi));
      _held.add(id);
      return;
    }
    _set(
      id,
      DownloadProgress(
        waiting ? DownloadPhase.waitingForWifi : DownloadPhase.queued,
      ),
    );

    ({Uri uri, Map<String, String> headers})? source;
    if (transport.persistsJobs) {
      // The platform keeps a task on disk with its headers, so it is given a
      // link that needs no sign-in rather than the account's password.
      final sign = _signLink;
      try {
        if (sign == null) throw const StreamLinksUnavailable(0);
        final link = await sign(episode);
        source = (uri: link.uri, headers: const {});
      } on StreamLinksUnavailable {
        if (_fallBack() == null) {
          _fail(id, 'No way to download without keeping the sign-in');
          return;
        }
        return _start(episode);
      } catch (e) {
        _fail(id, 'No stream link: $e');
        return;
      }
    }
    source ??= _source(episode);
    if (!identical(index, _index) || !index.isPending(id)) return;
    await transport.start(
      DownloadJob(
        id: _jobId(id),
        uri: source.uri,
        headers: source.headers,
        target: _targetOf(index, id),
        displayName: episode.title ?? '',
      ),
    );
  }

  void _fail(int id, Object error, {int? statusCode}) {
    DiagnosticLog.instance.warning(
      'downloads',
      'Episode $id not downloaded (${statusCode ?? '-'}): $error',
    );
    _renewals.remove(id);
    _index?.removePending(id);
    _set(id, const DownloadProgress(DownloadPhase.failed));
  }

  /// Stops a download on its way and forgets it was asked for.
  Future<void> cancel(int episodeId) async {
    final index = _index;
    if (index == null) return;
    _canceling.add(episodeId);
    try {
      _held.remove(episodeId);
      _renewals.remove(episodeId);
      for (final transport in _transports.keys.toList()) {
        await transport.cancel(_jobId(episodeId));
      }
      _progress.remove(episodeId);
      index.removePending(episodeId);
      await _deleteQuietly(_targetOf(index, episodeId));
      await _deleteQuietly(File('${_targetOf(index, episodeId).path}.part'));
    } finally {
      _canceling.remove(episodeId);
    }
    _changed(episodeId);
  }

  /// Deletes [episodeId]'s download from this device, or stops it coming.
  Future<void> remove(int episodeId) async {
    final index = _index;
    if (index == null) return;
    if (statusOf(episodeId).progress != null) await cancel(episodeId);
    final entry = index.remove(episodeId);
    if (entry == null) return;
    await _deleteQuietly(index.fileOf(entry));
    await _dropCoverIfUnused(index, entry);
    _changed(episodeId);
  }

  /// Deletes every download of an episode already played. Answers how many.
  Future<int> removePlayed() async {
    final played = [
      for (final e in entries)
        if (e.episode.played) e.episodeId,
    ];
    for (final id in played) {
      await remove(id);
    }
    return played.length;
  }

  /// Deletes every download, and stops the ones on their way.
  Future<void> removeAll() async {
    for (final e in pending) {
      await cancel(e.id);
    }
    for (final e in entries) {
      await remove(e.episodeId);
    }
  }

  /// The account is signing out: its downloads go with it.
  Future<void> clearAccount() async {
    final index = _index;
    for (final entry in _transports.entries.toList()) {
      try {
        await entry.key.cancelAll();
      } catch (e) {
        DiagnosticLog.instance.warning('downloads', 'Not cancelled: $e');
      }
      await entry.value.cancel();
    }
    // The next account may be on another server, which picks its own.
    _transports.clear();
    _transport = null;
    _renewals.clear();
    _index = null;
    _folder = null;
    _progress.clear();
    _held.clear();
    index?.clear();
    if (index != null) {
      await index.flush();
      try {
        if (await index.directory.exists()) {
          await index.directory.delete(recursive: true);
        }
      } catch (e) {
        DiagnosticLog.instance.warning('downloads', 'Not deleted: $e');
      }
    }
    _changedAll();
  }

  /// Listening on this device moved a downloaded episode on.
  void recordListening(
    PodcastEpisode episode, {
    required int position,
    required bool played,
    required int at,
  }) {
    final entry = _index?[episode.id];
    if (entry == null) return;
    _index!.updateEpisodes([
      entry.episode.copyWith(
        position: position,
        played: played,
        lastPlayedAt: at,
      ),
    ]);
    _changed(episode.id);
  }

  /// Fresher copies of episodes from the server, for the downloaded ones.
  void refreshEpisodes(Iterable<PodcastEpisode> episodes) {
    final index = _index;
    if (index == null) return;
    final ids = {
      for (final e in episodes)
        if (index.contains(e.id)) e.id,
    };
    if (ids.isEmpty) return;
    index.updateEpisodes(episodes.where((e) => ids.contains(e.id)));
    for (final id in ids) {
      _changed(id);
    }
  }

  /// The "download over mobile data" setting changed.
  Future<void> mobileDataChanged() async {
    final transport = _transport;
    if (transport != null && transport.waitsForWifi) {
      await transport.setWifiOnly(_wifiOnly);
    }
    if (_wifiOnly) _onWifi = await _gate.onWifi();
    await _onWifiChanged(_onWifi);
  }

  Future<void> _onWifiChanged(bool onWifi) async {
    _onWifi = onWifi;
    final transport = _transport;
    final index = _index;
    if (index == null) return;
    if (!_wifiOnly || onWifi) {
      for (final entry in _progress.entries.toList()) {
        if (entry.value.phase == DownloadPhase.waitingForWifi) {
          _set(entry.key, entry.value.copyWith(phase: DownloadPhase.queued));
        }
      }
      final held = _held.toList();
      _held.clear();
      for (final id in held) {
        final episode = index.pending.where((e) => e.id == id).firstOrNull;
        if (episode != null) await _begin(episode);
      }
      return;
    }
    for (final entry in _progress.entries.toList()) {
      final phase = entry.value.phase;
      if (phase == DownloadPhase.failed) continue;
      if (phase == DownloadPhase.waitingForWifi) continue;
      if (transport != null && !transport.waitsForWifi) {
        // Kept as far as it got, and carried on from there with a range
        // request once Wi-Fi is back.
        _held.add(entry.key);
        await transport.cancel(_jobId(entry.key), keepPartial: true);
      }
      _set(
        entry.key,
        entry.value.copyWith(phase: DownloadPhase.waitingForWifi),
      );
    }
  }

  void _onTransport(TransportUpdate update) {
    final id = _episodeOf(update.jobId);
    if (id == null) return;
    switch (update) {
      case TransportQueued():
        if (_completing.contains(id)) return;
        final waiting = _wifiOnly && !_onWifi;
        _set(
          id,
          (_progress[id] ?? const DownloadProgress(DownloadPhase.queued))
              .copyWith(
                phase: waiting
                    ? DownloadPhase.waitingForWifi
                    : DownloadPhase.queued,
              ),
        );
      case TransportProgress(:final received, :final total):
        if (_held.contains(id) || _completing.contains(id)) return;
        final known = _progress[id];
        _set(
          id,
          DownloadProgress(
            DownloadPhase.downloading,
            received: total == null && known != null
                ? known.received
                : received,
            total: total ?? known?.total,
          ),
        );
      case TransportDone(:final contentType):
        _renewals.remove(id);
        unawaited(_complete(id, contentType));
      case TransportFailed(:final error, :final statusCode):
        final episode = _index?.pending.where((e) => e.id == id).firstOrNull;
        final renewals = _renewals[id] ?? 0;
        if (statusCode == 401 &&
            episode != null &&
            (_transport?.persistsJobs ?? false) &&
            renewals < _maxRenewals) {
          // The signed link expired — a download waiting hours for Wi-Fi
          // outlives one. A fresh link starts it again.
          _renewals[id] = renewals + 1;
          unawaited(_begin(episode));
          return;
        }
        _fail(id, error, statusCode: statusCode);
      case TransportCanceled():
        if (_held.contains(id) || _canceling.contains(id)) return;
        _progress.remove(id);
        _index?.removePending(id);
        _changed(id);
    }
  }

  Future<void> _complete(int id, String? contentType) async {
    final index = _index;
    if (index == null || !_completing.add(id)) return;
    try {
      final episode = index.pending.where((e) => e.id == id).firstOrNull;
      final target = _targetOf(index, id);
      if (episode == null || !await target.exists()) {
        await _deleteQuietly(target);
        _progress.remove(id);
        _changed(id);
        return;
      }
      final ext = await extensionFor(target, contentType);
      final name = '$id.$ext';
      final file = File('${index.directory.path}/$name');
      if (await file.exists()) await file.delete();
      await target.rename(file.path);
      final entry = DownloadEntry(
        episodeId: id,
        fileName: name,
        size: await file.length(),
        downloadedAt: _now(),
        episode: episode,
      );
      if (!identical(index, _index)) return;
      index.put(entry);
      _progress.remove(id);
      _changed(id);
      unawaited(_keepCover(index, entry));
    } catch (e) {
      DiagnosticLog.instance.warning('downloads', 'Episode $id not kept: $e');
      _index?.removePending(id);
      _set(id, const DownloadProgress(DownloadPhase.failed));
    } finally {
      _completing.remove(id);
    }
  }

  Future<void> _keepCover(DownloadIndex index, DownloadEntry entry) async {
    final fetch = _fetchCover;
    final image = entry.episode.image;
    if (fetch == null || image == null || image.isEmpty) return;
    final name = _coverName(image);
    final file = File('${index.coversDirectory.path}/$name');
    try {
      if (!await file.exists()) {
        final url = _coverUrl(image);
        if (url == null) return;
        final bytes = await fetch(url);
        if (bytes == null || bytes.isEmpty) return;
        await index.coversDirectory.create(recursive: true);
        await file.writeAsBytes(bytes, flush: true);
      }
      final current = index[entry.episodeId];
      if (current == null || !identical(index, _index)) return;
      index.put(current.copyWith(coverFileName: name));
      _changed(entry.episodeId);
    } catch (e) {
      DiagnosticLog.instance.info('downloads', 'Cover not kept: $e');
    }
  }

  Future<void> _dropCoverIfUnused(
    DownloadIndex index,
    DownloadEntry removed,
  ) async {
    final name = removed.coverFileName;
    if (name == null) return;
    if (index.entries.any((e) => e.coverFileName == name)) return;
    await _deleteQuietly(File('${index.coversDirectory.path}/$name'));
  }

  static Future<void> _deleteQuietly(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } on FileSystemException {
      // Gone already.
    }
  }

  void _set(int id, DownloadProgress progress) {
    _progress[id] = progress;
    _changed(id);
  }

  void _changed(int id) {
    if (_disposed) return;
    _watchers[id]?.value = statusOf(id);
    notifyListeners();
  }

  void _changedAll() {
    if (_disposed) return;
    for (final e in _watchers.entries) {
      e.value.value = statusOf(e.key);
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    for (final subscription in _transports.values) {
      unawaited(subscription.cancel());
    }
    unawaited(_wifiUpdates?.cancel());
    for (final w in _watchers.values) {
      w.dispose();
    }
    if (identical(_instance, this)) _instance = null;
    super.dispose();
  }
}
