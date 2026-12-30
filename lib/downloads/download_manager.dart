import 'dart:async';
import 'dart:collection';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:jukebox_core/models/audiobook.dart';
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

/// A book's place on this device: every file down, some on their way, or
/// never asked for.
class BookDownloadStatus {
  final BookDownload? record;

  /// How far each of its files that isn't down has got, by file index.
  final Map<int, DownloadProgress> files;

  const BookDownloadStatus({this.record, this.files = const {}});

  static const none = BookDownloadStatus();

  bool get downloaded => record?.complete ?? false;

  bool get _unfinished => record != null && !record!.complete;

  /// Asked for, not every file down, and some file still coming: it can be
  /// cancelled.
  bool get active => _unfinished && !failed;

  /// Some file failed and no other is still coming: it can be tried again.
  bool get failed =>
      _unfinished &&
      files.values.any((p) => p.phase == DownloadPhase.failed) &&
      files.values.every((p) => p.phase == DownloadPhase.failed);

  int get failedCount =>
      files.values.where((p) => p.phase == DownloadPhase.failed).length;

  /// Where the book as a whole stands while it comes down.
  DownloadPhase? get phase {
    if (!_unfinished) return null;
    if (failed) return DownloadPhase.failed;
    final phases = files.values.map((p) => p.phase).toSet();
    if (phases.contains(DownloadPhase.downloading)) {
      return DownloadPhase.downloading;
    }
    if (phases.contains(DownloadPhase.queued)) return DownloadPhase.queued;
    if (phases.contains(DownloadPhase.waitingForWifi)) {
      return DownloadPhase.waitingForWifi;
    }
    return DownloadPhase.queued;
  }

  /// How much of the whole book is down, from 0 to 1: by bytes once every
  /// file's size is known, by files (each as far as it got) until then.
  /// Null for a book never asked for.
  double? get fraction {
    final r = record;
    if (r == null) return null;
    if (r.complete) return 1;
    if (r.files.isEmpty) return null;
    var received = 0;
    var total = 0;
    var share = 0.0;
    var sized = true;
    for (final f in r.files.values) {
      if (f.done) {
        received += f.size;
        total += f.size;
        share += 1;
        continue;
      }
      final p = files[f.index];
      final t = p?.total;
      if (p == null || t == null || t <= 0) {
        sized = false;
        continue;
      }
      received += p.received.clamp(0, t);
      total += t;
      share += p.fraction ?? 0;
    }
    if (sized && total > 0) return (received / total).clamp(0.0, 1.0);
    return (share / r.files.length).clamp(0.0, 1.0);
  }
}

typedef EpisodeSource =
    ({Uri uri, Map<String, String> headers}) Function(PodcastEpisode episode);

/// Where file [fileIndex] of book [bookId] streams from with the account's
/// sign-in.
typedef BookFileSource =
    ({Uri uri, Map<String, String> headers}) Function(
      int bookId,
      int fileIndex,
    );

/// Brings a cover's bytes down, or answers null when it can't.
typedef CoverFetcher = Future<List<int>?> Function(String url);

/// The episodes and books this device keeps for listening with no
/// connection, per account: asking for them, following them down, and
/// letting them go.
///
/// Files sit in a folder of the account's own under [root]; signing out takes
/// that folder with it, the same as every other cache the account leaves.
class DownloadManager extends ChangeNotifier {
  DownloadManager({
    required Future<Directory> Function() root,
    required DownloadTransport Function() transport,
    required String? Function() account,
    required EpisodeSource source,
    BookFileSource? bookSource,
    DownloadTransport Function()? fallbackTransport,
    StreamLinkSigner? signLink,
    BookLinkSigner? signBookLink,
    NetworkGate? gate,
    bool Function()? overMobileData,
    CoverFetcher? fetchCover,
    String? Function(String? url)? coverUrl,
    DateTime Function()? now,
  }) : _root = root,
       _makeTransport = transport,
       _makeFallback = fallbackTransport,
       _signLink = signLink,
       _signBookLink = signBookLink,
       _account = account,
       _source = source,
       _bookSource = bookSource,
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
  final BookLinkSigner? _signBookLink;
  final String? Function() _account;
  final EpisodeSource _source;
  final BookFileSource? _bookSource;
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

  // Every file on its way goes by a key: an episode's id, or
  // `book-<bookId>-<fileIndex>` for one of a book's files. Its transport job
  // is the key behind the account's folder name.

  /// Signed links handed out in a row for one download, each refused as
  /// expired; capped so a server that refuses every link isn't asked forever.
  final Map<String, int> _renewals = {};
  final Set<String> _starting = {};
  static const _maxRenewals = 3;
  bool _onWifi = true;
  bool _disposed = false;

  final Map<String, DownloadProgress> _progress = {};

  /// Waiting for Wi-Fi without the transport holding them, so they start
  /// from here once it's back.
  final Set<String> _held = {};
  final Set<String> _completing = {};
  final Set<String> _canceling = {};
  final Map<int, ValueNotifier<DownloadStatus>> _watchers = {};
  final Map<int, ValueNotifier<BookDownloadStatus>> _bookWatchers = {};

  /// Book files waiting for a turn, in the order they were asked for, and the
  /// ones handed to a transport.
  final LinkedHashSet<String> _bookQueue = LinkedHashSet();
  final Set<String> _bookRunning = {};
  final Set<int> _coversFetching = {};

  /// How many book files go to a transport at once. One that keeps its jobs
  /// on disk gets them all, so they carry on with the app closed; the app's
  /// own client takes a few at a time, as the server's connections it shares
  /// with playback are few and a request waiting for one times out.
  int get _bookSlots =>
      _ensureTransport().persistsJobs ? 1 << 20 : _inAppBookSlots;
  static const _inAppBookSlots = 2;

  /// Finished downloads, newest first.
  List<DownloadEntry> get entries => _index?.entries ?? const [];

  /// Episodes asked for and not yet down.
  List<PodcastEpisode> get pending => _index?.pending ?? const [];

  /// Books with every file down, the most recently asked for first.
  List<BookDownload> get books => [
    for (final b in _index?.books ?? const <BookDownload>[])
      if (b.complete) b,
  ];

  /// Books asked for with some file not yet down.
  List<BookDownload> get pendingBooks => [
    for (final b in _index?.books ?? const <BookDownload>[])
      if (!b.complete) b,
  ];

  int get totalBytes => _index?.totalBytes ?? 0;

  bool get isEmpty =>
      entries.isEmpty && pending.isEmpty && (_index?.books.isEmpty ?? true);

  DownloadEntry? entry(int episodeId) => _index?[episodeId];

  bool isDownloaded(int episodeId) => _index?.contains(episodeId) ?? false;

  DownloadProgress? progressOf(int episodeId) => _progress['$episodeId'];

  DownloadStatus statusOf(int episodeId) {
    final entry = _index?[episodeId];
    final progress = _progress['$episodeId'];
    if (entry == null && progress == null) return DownloadStatus.none;
    return DownloadStatus(entry: entry, progress: progress);
  }

  /// [episodeId]'s status as it changes, for a row that redraws only when
  /// its own episode's does.
  ValueListenable<DownloadStatus> watch(int episodeId) => _watchers.putIfAbsent(
    episodeId,
    () => ValueNotifier(statusOf(episodeId)),
  );

  /// The book kept or on its way, finished or not.
  BookDownload? book(int bookId) => _index?.book(bookId);

  bool isBookDownloaded(int bookId) => book(bookId)?.complete ?? false;

  BookDownloadStatus bookStatusOf(int bookId) {
    final record = book(bookId);
    if (record == null) return BookDownloadStatus.none;
    return BookDownloadStatus(
      record: record,
      files: {
        for (final f in record.files.values)
          if (!f.done) f.index: ?_progress[_bookKey(bookId, f.index)],
      },
    );
  }

  /// [bookId]'s status as it changes.
  ValueListenable<BookDownloadStatus> watchBook(int bookId) => _bookWatchers
      .putIfAbsent(bookId, () => ValueNotifier(bookStatusOf(bookId)));

  /// The downloaded file for [episodeId], when it's on this device.
  File? localFile(int episodeId) {
    final index = _index;
    final entry = index?[episodeId];
    if (index == null || entry == null) return null;
    final file = index.fileOf(entry);
    return file.existsSync() ? file : null;
  }

  /// File [fileIndex] of book [bookId], once it is down on this device,
  /// whether or not the rest of the book is.
  File? bookFile(int bookId, int fileIndex) {
    final index = _index;
    final file = index?.book(bookId)?.files[fileIndex];
    if (index == null || file == null || !file.done) return null;
    final kept = index.fileOfBook(file);
    return kept.existsSync() ? kept : null;
  }

  /// The cover kept with a download for [url], an episode's `image` or a
  /// book's cover address, so it shows with no connection.
  File? coverFile(String? url) {
    final index = _index;
    if (index == null || url == null || url.isEmpty) return null;
    final name = _coverName(url);
    for (final e in index.entries) {
      if (e.coverFileName == name) return index.coverOf(e);
    }
    for (final b in index.books) {
      if (b.coverFileName == name) return index.coverOfBook(b);
    }
    return null;
  }

  /// The cover kept with book [bookId]'s download.
  File? bookCoverFile(int bookId) {
    final index = _index;
    final record = index?.book(bookId);
    if (index == null || record == null) return null;
    return index.coverOfBook(record);
  }

  static String _coverName(String url) => stableHash(url);

  bool get _wifiOnly => _gate.applies && !_overMobileData();

  static String _bookKey(int bookId, int fileIndex) =>
      'book-$bookId-$fileIndex';

  static final _bookKeyPattern = RegExp(r'^book-(\d+)-(\d+)$');

  static ({int bookId, int fileIndex})? _bookFileOf(String key) {
    final match = _bookKeyPattern.firstMatch(key);
    if (match == null) return null;
    return (
      bookId: int.parse(match.group(1)!),
      fileIndex: int.parse(match.group(2)!),
    );
  }

  String _jobId(String key) => '$_folder-$key';

  String? _keyOf(String jobId) {
    final prefix = '$_folder-';
    if (_folder == null || !jobId.startsWith(prefix)) return null;
    return jobId.substring(prefix.length);
  }

  File _targetOf(DownloadIndex index, String key) =>
      File('${index.directory.path}/$key.download');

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
    _bookQueue.clear();
    _bookRunning.clear();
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
    if (index.pending.isNotEmpty || index.books.any((b) => !b.complete)) {
      _resumed = _resumePending(index);
    }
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
      final key = '${episode.id}';
      if (!identical(index, _index) || !index.isPending(episode.id)) continue;
      if (_progress.containsKey(key)) continue;
      if (carried.contains(_jobId(key))) {
        _set(key, const DownloadProgress(DownloadPhase.queued));
      } else if (await _targetOf(index, key).exists()) {
        // Finished while the app wasn't there to hear it.
        await _complete(key, null);
      } else {
        await _begin(key);
      }
    }
    for (final book in index.books) {
      for (final fileIndex in book.missing) {
        final key = _bookKey(book.bookId, fileIndex);
        if (!identical(index, _index) || !_wanted(index, key)) continue;
        if (_progress.containsKey(key)) continue;
        if (carried.contains(_jobId(key))) {
          _bookRunning.add(key);
          _set(key, const DownloadProgress(DownloadPhase.queued));
        } else if (await _targetOf(index, key).exists()) {
          await _complete(key, null);
        } else {
          _queueBookFile(key);
        }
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
    await _begin('${episode.id}');
  }

  /// Starts bringing every file of [details]' book down, or those still
  /// missing of one asked for before, failed ones included. [coverUrl] is
  /// where its cover is served, kept with it to show offline.
  Future<void> downloadBook(
    AudiobookDetails details, {
    String? coverUrl,
  }) async {
    final index = _index;
    if (index == null) return;
    final bookId = details.book.id;
    var record = index.book(bookId);
    if (record != null && record.complete) return;
    if (record == null) {
      if (details.fileIndexes.isEmpty) return;
      record = BookDownload.requested(details, at: _now(), coverUrl: coverUrl);
      index.putBook(record);
      _changedBook(bookId);
    }
    _startMissing(record);
  }

  /// Tries again the files of [bookId] that failed, and starts any missing
  /// that aren't on their way.
  void retryBook(int bookId) {
    final record = _index?.book(bookId);
    if (record == null || record.complete) return;
    _startMissing(record);
  }

  void _startMissing(BookDownload record) {
    for (final fileIndex in record.missing) {
      final key = _bookKey(record.bookId, fileIndex);
      final progress = _progress[key];
      if (progress != null && progress.phase != DownloadPhase.failed) continue;
      _renewals.remove(key);
      _queueBookFile(key);
    }
  }

  void _queueBookFile(String key) {
    _bookQueue.add(key);
    _set(key, const DownloadProgress(DownloadPhase.queued));
    _pumpBooks();
  }

  void _pumpBooks() {
    while (_bookQueue.isNotEmpty && _bookRunning.length < _bookSlots) {
      final key = _bookQueue.first;
      _bookQueue.remove(key);
      _bookRunning.add(key);
      unawaited(_begin(key));
    }
  }

  /// A book file stopped taking a transport's turn, for whatever reason. The
  /// next one starts after the transport's report that freed the turn has
  /// been handled, not inside it.
  void _bookFileEnded(String key) {
    if (!_bookRunning.remove(key)) return;
    scheduleMicrotask(() {
      if (!_disposed) _pumpBooks();
    });
  }

  /// Whether [key] is still wanted: an episode asked for and not down, or a
  /// book's file not down.
  bool _wanted(DownloadIndex index, String key) {
    final file = _bookFileOf(key);
    if (file == null) {
      final id = int.tryParse(key);
      return id != null && index.isPending(id);
    }
    final f = index.book(file.bookId)?.files[file.fileIndex];
    return f != null && !f.done;
  }

  Future<void> _begin(String key) async {
    if (!_starting.add(key)) return;
    try {
      await _start(key);
    } finally {
      _starting.remove(key);
    }
  }

  Future<void> _start(String key) async {
    final index = _index;
    if (index == null) return;
    final spec = _specOf(index, key);
    if (spec == null) {
      _bookFileEnded(key);
      return;
    }
    final transport = _ensureTransport();
    if (_wifiOnly) _onWifi = await _gate.onWifi();
    final waiting = _wifiOnly && !_onWifi;
    if (waiting && !transport.waitsForWifi) {
      _set(key, const DownloadProgress(DownloadPhase.waitingForWifi));
      _held.add(key);
      _bookFileEnded(key);
      return;
    }
    _set(
      key,
      DownloadProgress(
        waiting ? DownloadPhase.waitingForWifi : DownloadPhase.queued,
      ),
    );

    ({Uri uri, Map<String, String> headers})? source;
    if (transport.persistsJobs) {
      // The platform keeps a task on disk with its headers, so it is given a
      // link that needs no sign-in rather than the account's password.
      final sign = spec.sign;
      try {
        if (sign == null) throw const StreamLinksUnavailable(0);
        final link = await sign();
        source = (uri: link.uri, headers: const {});
      } on StreamLinksUnavailable {
        if (_fallBack() == null) {
          _fail(key, 'No way to download without keeping the sign-in');
          return;
        }
        return _start(key);
      } catch (e) {
        _fail(key, 'No stream link: $e');
        return;
      }
    }
    source ??= spec.source();
    if (!identical(index, _index) || !_wanted(index, key)) {
      _bookFileEnded(key);
      return;
    }
    await transport.start(
      DownloadJob(
        id: _jobId(key),
        uri: source.uri,
        headers: source.headers,
        target: _targetOf(index, key),
        displayName: spec.displayName,
      ),
    );
  }

  _FileSpec? _specOf(DownloadIndex index, String key) {
    final file = _bookFileOf(key);
    if (file == null) {
      final id = int.tryParse(key);
      final episode = index.pending.where((e) => e.id == id).firstOrNull;
      if (episode == null) return null;
      final sign = _signLink;
      return _FileSpec(
        displayName: episode.title ?? '',
        sign: sign == null ? null : () => sign(episode),
        source: () => _source(episode),
      );
    }
    final record = index.book(file.bookId);
    final f = record?.files[file.fileIndex];
    final bookSource = _bookSource;
    if (record == null || f == null || f.done || bookSource == null) {
      return null;
    }
    final sign = _signBookLink;
    final count = record.files.length;
    final place = record.files.keys.toList().indexOf(file.fileIndex) + 1;
    return _FileSpec(
      displayName: count > 1
          ? '${record.book.title} · $place/$count'
          : record.book.title,
      sign: sign == null ? null : () => sign(file.bookId, file.fileIndex),
      source: () => bookSource(file.bookId, file.fileIndex),
    );
  }

  void _fail(String key, Object error, {int? statusCode}) {
    DiagnosticLog.instance.warning(
      'downloads',
      '$key not downloaded (${statusCode ?? '-'}): $error',
    );
    _renewals.remove(key);
    if (_bookFileOf(key) == null) {
      final id = int.tryParse(key);
      if (id != null) _index?.removePending(id);
    }
    _set(key, const DownloadProgress(DownloadPhase.failed));
    _bookFileEnded(key);
  }

  /// Stops a download on its way and forgets it was asked for.
  Future<void> cancel(int episodeId) async {
    final index = _index;
    if (index == null) return;
    final key = '$episodeId';
    await _stop(index, key);
    index.removePending(episodeId);
    _changed(key);
  }

  /// Stops [key] on every transport and deletes what came down of it.
  Future<void> _stop(DownloadIndex index, String key) async {
    _canceling.add(key);
    try {
      _held.remove(key);
      _renewals.remove(key);
      _bookQueue.remove(key);
      for (final transport in _transports.keys.toList()) {
        await transport.cancel(_jobId(key));
      }
      _progress.remove(key);
      await _deleteQuietly(_targetOf(index, key));
      await _deleteQuietly(File('${_targetOf(index, key).path}.part'));
    } finally {
      _canceling.remove(key);
    }
  }

  /// Deletes [episodeId]'s download from this device, or stops it coming.
  Future<void> remove(int episodeId) async {
    final index = _index;
    if (index == null) return;
    if (statusOf(episodeId).progress != null) await cancel(episodeId);
    final entry = index.remove(episodeId);
    if (entry == null) return;
    await _deleteQuietly(index.fileOf(entry));
    await _dropCoverIfUnused(index, entry.coverFileName);
    _changed('$episodeId');
  }

  /// Deletes book [bookId]'s files from this device, and stops the ones on
  /// their way.
  Future<void> removeBook(int bookId) async {
    final index = _index;
    // Out of the index before anything is awaited, so no turn freed meanwhile
    // starts one of its files.
    final record = index?.removeBook(bookId);
    if (index == null || record == null) return;
    for (final f in record.files.values) {
      _bookQueue.remove(_bookKey(bookId, f.index));
    }
    _changedBook(bookId);
    for (final f in record.files.values) {
      final key = _bookKey(bookId, f.index);
      if (f.done) {
        await _deleteQuietly(index.fileOfBook(f));
      } else {
        _bookRunning.remove(key);
        await _stop(index, key);
      }
    }
    await _dropCoverIfUnused(index, record.coverFileName);
    _changedBook(bookId);
    _pumpBooks();
  }

  /// Deletes every download of an episode already played and of a book
  /// finished. Answers how many.
  Future<int> removePlayed() async {
    final played = [
      for (final e in entries)
        if (e.episode.played) e.episodeId,
    ];
    final finished = [
      for (final b in books)
        if (b.book.finished) b.bookId,
    ];
    for (final id in played) {
      await remove(id);
    }
    for (final id in finished) {
      await removeBook(id);
    }
    return played.length + finished.length;
  }

  /// How many downloads [removePlayed] would delete.
  int get playedCount =>
      entries.where((e) => e.episode.played).length +
      books.where((b) => b.book.finished).length;

  /// Deletes every download, and stops the ones on their way.
  Future<void> removeAll() async {
    for (final e in pending) {
      await cancel(e.id);
    }
    for (final e in entries) {
      await remove(e.episodeId);
    }
    for (final b in _index?.books ?? const <BookDownload>[]) {
      await removeBook(b.bookId);
    }
  }

  /// The account is signing out: its downloads go with it.
  Future<void> clearAccount() async {
    final index = _index;
    // Emptied first, so no turn the cancelling frees hands out another file.
    _bookQueue.clear();
    _bookRunning.clear();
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
    _changed('${episode.id}');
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
      _changed('$id');
    }
  }

  /// A fresher copy of a book, read from the server or changed here: the
  /// place in it, its progress and the chapters listened follow into the
  /// copy kept with its download. Its files and chapters stay as they were
  /// downloaded, which is what plays.
  void refreshBook(AudiobookDetails details) {
    final index = _index;
    final record = index?.book(details.book.id);
    if (index == null || record == null) return;
    index.putBook(
      record.copyWith(
        details: record.details.copyWith(
          book: details.book,
          progress: details.progress,
          listened: details.listened,
        ),
      ),
    );
    _changedBook(record.bookId);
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
      for (final key in held) {
        if (_bookFileOf(key) != null) {
          if (_wanted(index, key)) _queueBookFile(key);
        } else {
          await _begin(key);
        }
      }
      return;
    }
    for (final entry in _progress.entries.toList()) {
      final key = entry.key;
      final phase = entry.value.phase;
      if (phase == DownloadPhase.failed) continue;
      if (phase == DownloadPhase.waitingForWifi) continue;
      if (_bookQueue.contains(key)) {
        // Not handed to a transport yet; its turn holds it back by itself.
        _set(key, entry.value.copyWith(phase: DownloadPhase.waitingForWifi));
        continue;
      }
      if (transport != null && !transport.waitsForWifi) {
        // Kept as far as it got, and carried on from there with a range
        // request once Wi-Fi is back.
        _held.add(key);
        _bookRunning.remove(key);
        await transport.cancel(_jobId(key), keepPartial: true);
      }
      _set(key, entry.value.copyWith(phase: DownloadPhase.waitingForWifi));
    }
  }

  void _onTransport(TransportUpdate update) {
    final key = _keyOf(update.jobId);
    if (key == null) return;
    switch (update) {
      case TransportQueued():
        if (_completing.contains(key)) return;
        final waiting = _wifiOnly && !_onWifi;
        _set(
          key,
          (_progress[key] ?? const DownloadProgress(DownloadPhase.queued))
              .copyWith(
                phase: waiting
                    ? DownloadPhase.waitingForWifi
                    : DownloadPhase.queued,
              ),
        );
      case TransportProgress(:final received, :final total):
        if (_held.contains(key) || _completing.contains(key)) return;
        final known = _progress[key];
        _set(
          key,
          DownloadProgress(
            DownloadPhase.downloading,
            received: total == null && known != null
                ? known.received
                : received,
            total: total ?? known?.total,
          ),
        );
      case TransportDone(:final contentType):
        _renewals.remove(key);
        unawaited(_complete(key, contentType));
      case TransportFailed(:final error, :final statusCode):
        final index = _index;
        final renewals = _renewals[key] ?? 0;
        if (statusCode == 401 &&
            index != null &&
            _wanted(index, key) &&
            (_transport?.persistsJobs ?? false) &&
            renewals < _maxRenewals) {
          // The signed link expired — a download waiting hours for Wi-Fi
          // outlives one. A fresh link starts it again.
          _renewals[key] = renewals + 1;
          unawaited(_begin(key));
          return;
        }
        _fail(key, error, statusCode: statusCode);
      case TransportCanceled():
        if (_held.contains(key) || _canceling.contains(key)) return;
        if (_bookFileOf(key) != null) {
          // Stopped from outside the app, such as from the notification:
          // that file can be tried again, the rest of the book carries on.
          _set(key, const DownloadProgress(DownloadPhase.failed));
          _bookFileEnded(key);
          return;
        }
        _progress.remove(key);
        final id = int.tryParse(key);
        if (id != null) _index?.removePending(id);
        _changed(key);
    }
  }

  Future<void> _complete(String key, String? contentType) async {
    final index = _index;
    if (index == null || !_completing.add(key)) return;
    try {
      final file = _bookFileOf(key);
      if (file == null) {
        await _completeEpisode(index, key, contentType);
      } else {
        await _completeBookFile(index, key, file, contentType);
      }
    } catch (e) {
      DiagnosticLog.instance.warning('downloads', '$key not kept: $e');
      if (_bookFileOf(key) == null) {
        final id = int.tryParse(key);
        if (id != null) _index?.removePending(id);
      }
      _set(key, const DownloadProgress(DownloadPhase.failed));
    } finally {
      _completing.remove(key);
      _bookFileEnded(key);
    }
  }

  Future<void> _completeEpisode(
    DownloadIndex index,
    String key,
    String? contentType,
  ) async {
    final id = int.parse(key);
    final episode = index.pending.where((e) => e.id == id).firstOrNull;
    final target = _targetOf(index, key);
    if (episode == null || !await target.exists()) {
      await _deleteQuietly(target);
      _progress.remove(key);
      _changed(key);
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
    _progress.remove(key);
    _changed(key);
    unawaited(_keepCover(index, entry));
  }

  Future<void> _completeBookFile(
    DownloadIndex index,
    String key,
    ({int bookId, int fileIndex}) file,
    String? contentType,
  ) async {
    final target = _targetOf(index, key);
    final record = index.book(file.bookId);
    final f = record?.files[file.fileIndex];
    if (record == null || f == null || f.done || !await target.exists()) {
      await _deleteQuietly(target);
      _progress.remove(key);
      _changed(key);
      return;
    }
    final ext = await extensionFor(target, contentType);
    final name = '$key.$ext';
    final kept = File('${index.directory.path}/$name');
    if (await kept.exists()) await kept.delete();
    await target.rename(kept.path);
    final size = await kept.length();
    // Read again: the book may have been removed while the file was moved.
    final current = index.book(file.bookId);
    if (!identical(index, _index) || current == null) {
      await _deleteQuietly(kept);
      return;
    }
    var updated = current.withFile(file.fileIndex, name, size);
    if (updated.complete) updated = updated.copyWith(downloadedAt: _now());
    index.putBook(updated);
    _progress.remove(key);
    _changed(key);
    if (updated.coverFileName == null) {
      unawaited(_keepBookCover(index, file.bookId));
    }
  }

  Future<void> _keepCover(DownloadIndex index, DownloadEntry entry) async {
    final image = entry.episode.image;
    final name = await _fetchCoverFile(index, image);
    if (name == null) return;
    final current = index[entry.episodeId];
    if (current == null || !identical(index, _index)) return;
    index.put(current.copyWith(coverFileName: name));
    _changed('${entry.episodeId}');
  }

  Future<void> _keepBookCover(DownloadIndex index, int bookId) async {
    if (!_coversFetching.add(bookId)) return;
    try {
      final name = await _fetchCoverFile(index, index.book(bookId)?.coverUrl);
      if (name == null) return;
      final current = index.book(bookId);
      if (current == null || !identical(index, _index)) return;
      index.putBook(current.copyWith(coverFileName: name));
      _changedBook(bookId);
    } finally {
      _coversFetching.remove(bookId);
    }
  }

  /// Brings the cover at [url] into the covers folder unless it's there
  /// already. Answers its file name, or null when it couldn't be had.
  Future<String?> _fetchCoverFile(DownloadIndex index, String? url) async {
    final fetch = _fetchCover;
    if (fetch == null || url == null || url.isEmpty) return null;
    final name = _coverName(url);
    final file = File('${index.coversDirectory.path}/$name');
    try {
      if (!await file.exists()) {
        final resolved = _coverUrl(url);
        if (resolved == null) return null;
        final bytes = await fetch(resolved);
        if (bytes == null || bytes.isEmpty) return null;
        await index.coversDirectory.create(recursive: true);
        await file.writeAsBytes(bytes, flush: true);
      }
      return name;
    } catch (e) {
      DiagnosticLog.instance.info('downloads', 'Cover not kept: $e');
      return null;
    }
  }

  Future<void> _dropCoverIfUnused(DownloadIndex index, String? name) async {
    if (name == null) return;
    if (index.coverInUse(name)) return;
    await _deleteQuietly(File('${index.coversDirectory.path}/$name'));
  }

  static Future<void> _deleteQuietly(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } on FileSystemException {
      // Gone already.
    }
  }

  void _set(String key, DownloadProgress progress) {
    _progress[key] = progress;
    _changed(key);
  }

  void _changed(String key) {
    if (_disposed) return;
    final file = _bookFileOf(key);
    if (file != null) {
      _changedBook(file.bookId);
      return;
    }
    final id = int.tryParse(key);
    if (id != null) _watchers[id]?.value = statusOf(id);
    notifyListeners();
  }

  void _changedBook(int bookId) {
    if (_disposed) return;
    _bookWatchers[bookId]?.value = bookStatusOf(bookId);
    notifyListeners();
  }

  void _changedAll() {
    if (_disposed) return;
    for (final e in _watchers.entries) {
      e.value.value = statusOf(e.key);
    }
    for (final e in _bookWatchers.entries) {
      e.value.value = bookStatusOf(e.key);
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
    for (final w in _bookWatchers.values) {
      w.dispose();
    }
    if (identical(_instance, this)) _instance = null;
    super.dispose();
  }
}

/// One file to bring down, whatever it belongs to: what the platform shows
/// while it comes, how to get a link to it that needs no sign-in, and where
/// it streams from with the sign-in.
class _FileSpec {
  final String displayName;
  final Future<SignedLink> Function()? sign;
  final ({Uri uri, Map<String, String> headers}) Function() source;

  const _FileSpec({
    required this.displayName,
    required this.sign,
    required this.source,
  });
}
