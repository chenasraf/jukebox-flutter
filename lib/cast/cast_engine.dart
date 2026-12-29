import 'dart:async';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/podcast.dart';
import 'package:jukebox_core/services/diagnostic_log.dart';

import 'package:jukebox/cast/cast_client.dart';
import 'package:jukebox/cast/cast_failure.dart';
import 'package:jukebox/downloads/stream_links.dart';
import 'package:jukebox/player/audio_engine.dart';

/// The cover a receiver can show for an episode, or null when it can't
/// fetch the one the episode has.
typedef CastImage = Uri? Function(PodcastEpisode episode);

/// [AudioEngine] over a Cast receiver, for the player to drive while a cast
/// session is up: what the receiver does comes back as the engine's state
/// and position, so the player, its controls and its listening reports work
/// as they do on this device.
///
/// The receiver fetches the media itself and has neither the app's sign-in
/// nor the phone's files, so every load asks the server for a fresh signed
/// link to the episode, whatever source the player would use here.
class CastEngine implements AudioEngine {
  CastEngine({
    required CastClient client,
    required StreamLinkSigner sign,
    CastImage? imageFor,
    this.loadTimeout = const Duration(seconds: 30),
    DateTime Function()? now,
  }) : _client = client,
       _sign = sign,
       _imageFor = imageFor ?? ((_) => null),
       _now = now ?? DateTime.now {
    _subscriptions.addAll([
      _client.mediaStatusStream.listen(_onStatus),
      _client.positionStream.listen(_onPosition),
    ]);
  }

  final CastClient _client;
  final StreamLinkSigner _sign;
  final CastImage _imageFor;
  final DateTime Function() _now;

  /// How long the receiver has to start the media before the load counts as
  /// failed. One that can't reach the server often never says so.
  final Duration loadTimeout;

  /// A link this close to expiring is signed afresh before it is handed on.
  static const linkMargin = Duration(minutes: 5);

  final List<StreamSubscription<Object?>> _subscriptions = [];
  final _state = StreamController<EngineState>.broadcast(sync: true);
  final _position = StreamController<Duration>.broadcast(sync: true);
  final _duration = StreamController<Duration?>.broadcast(sync: true);
  final _buffered = StreamController<Duration>.broadcast(sync: true);
  final _errors = StreamController<Object>.broadcast(sync: true);
  final _failures = StreamController<CastFailure>.broadcast(sync: true);

  PodcastEpisode? _episode;
  CastMedia? _media;
  DateTime? _expires;
  Completer<void>? _loading;

  /// Whether the player asked for playing, which a receiver still loading or
  /// buffering hasn't caught up with.
  bool _wantsPlay = false;
  EngineState _reported = EngineState.idle;
  Duration _at = Duration.zero;
  Duration? _total;
  double _rate = 1;

  /// Every way casting failed, as it happens, for telling the listener which
  /// requirement wasn't met.
  Stream<CastFailure> get failures => _failures.stream;

  @override
  Stream<EngineState> get stateStream => _state.stream;
  @override
  Stream<Duration> get positionStream => _position.stream;
  @override
  Stream<Duration?> get durationStream => _duration.stream;
  @override
  Stream<Duration> get bufferedStream => _buffered.stream;
  @override
  Stream<Object> get errorStream => _errors.stream;

  @override
  Duration get position => _at;
  @override
  Duration? get duration => _total;
  @override
  Duration get buffered => Duration.zero;

  bool get _linkStale {
    final expires = _expires;
    return expires == null || !_now().isBefore(expires.subtract(linkMargin));
  }

  /// Whether the receiver holds the media, rather than having let it go.
  bool get _active =>
      _media != null &&
      _reported.status != EngineStatus.idle &&
      _reported.status != EngineStatus.completed;

  @override
  Future<void> load(
    Uri uri, {
    Map<String, String> headers = const {},
    Duration start = Duration.zero,
    PodcastEpisode? episode,
  }) async {
    if (episode == null) throw ArgumentError.notNull('episode');
    _media = null;
    _episode = episode;
    _wantsPlay = false;
    _at = start;
    _total = episode.duration != null && episode.duration! > 0
        ? Duration(seconds: episode.duration!)
        : null;
    _emit(playing: false, status: EngineStatus.loading);
    final media = await _describe(episode);
    if (!identical(_episode, episode)) return;
    await _send(media, start: start, autoplay: false);
  }

  /// Signs a link to [episode] and says what the receiver shows for it.
  Future<CastMedia> _describe(PodcastEpisode episode) async {
    final SignedLink link;
    try {
      link = await _sign(episode);
    } on StreamLinksUnavailable {
      _emit(playing: false, status: EngineStatus.idle);
      throw _fail(CastProblem.serverTooOld);
    } catch (e) {
      DiagnosticLog.instance.warning(
        'cast',
        'No link for episode ${episode.id}: ${e.runtimeType}',
      );
      _emit(playing: false, status: EngineStatus.idle);
      throw _fail(CastProblem.linkFailed);
    }
    _expires = link.expires;
    final title = episode.title?.trim();
    return CastMedia(
      url: link.uri,
      // The receiver goes by the stream's own Content-Type; this is the hint
      // it starts from.
      contentType: 'audio/mpeg',
      title: title == null || title.isEmpty
          ? m.podcasts.untitledEpisode
          : title,
      subtitle: episode.podcastTitle,
      image: _imageFor(episode),
      duration: _total,
    );
  }

  Future<void> _send(
    CastMedia media, {
    required Duration start,
    required bool autoplay,
  }) async {
    final loaded = Completer<void>();
    // The receiver can fail the load before the request returns, when
    // nothing is waiting on it yet.
    loaded.future.ignore();
    _loading = loaded;
    _media = media;
    try {
      await _client.load(media, start: start, autoplay: autoplay, rate: _rate);
      await loaded.future.timeout(loadTimeout);
    } catch (e) {
      DiagnosticLog.instance.warning(
        'cast',
        'Receiver did not load: ${e.runtimeType}',
      );
      if (identical(_loading, loaded)) {
        _media = null;
        _wantsPlay = false;
        _emit(playing: false, status: EngineStatus.idle);
      }
      throw _fail(CastProblem.receiverFailed, host: media.url.host);
    } finally {
      if (identical(_loading, loaded)) _loading = null;
    }
  }

  CastFailure _fail(CastProblem problem, {String? host}) {
    final failure = CastFailure(problem, host: host);
    DiagnosticLog.instance.warning('cast', 'Cast failed: ${problem.name}');
    if (!_failures.isClosed) _failures.add(failure);
    return failure;
  }

  bool _isOurs(CastMediaStatus status, CastMedia media) {
    final id = status.contentId;
    if (id == null || id.isEmpty) return true;
    return id == media.contentId || Uri.tryParse(id) == media.url;
  }

  void _onStatus(CastMediaStatus? status) {
    final media = _media;
    if (status == null || media == null || !_isOurs(status, media)) return;
    final reported = status.duration;
    if (reported != null && reported > Duration.zero && reported != _total) {
      _total = reported;
      _duration.add(reported);
    }
    final loading = _loading;
    switch (status.state) {
      case CastPlayerState.playing:
        _settle(loading);
        _wantsPlay = true;
        _emit(playing: true, status: EngineStatus.ready);
      case CastPlayerState.paused:
        _settle(loading);
        _wantsPlay = false;
        _emit(playing: false, status: EngineStatus.ready);
      case CastPlayerState.buffering:
        _emit(playing: _wantsPlay, status: EngineStatus.buffering);
      case CastPlayerState.loading:
        _emit(playing: _wantsPlay, status: EngineStatus.loading);
      case CastPlayerState.idle:
        _onIdle(status.idleReason, media, loading);
    }
  }

  void _settle(Completer<void>? loading) {
    if (loading != null && !loading.isCompleted) loading.complete();
  }

  void _onIdle(
    CastIdleReason reason,
    CastMedia media,
    Completer<void>? loading,
  ) {
    switch (reason) {
      case CastIdleReason.finished:
        if (loading != null) return;
        // The receiver's last reading can trail its end by a tick; it played
        // through, so the end is where it is.
        final end = _total;
        if (end != null) {
          _at = end;
          _position.add(end);
        }
        _wantsPlay = false;
        _emit(playing: false, status: EngineStatus.completed);
      case CastIdleReason.error:
        if (loading != null) {
          if (!loading.isCompleted) {
            loading.completeError(StateError('receiver error'));
          }
          return;
        }
        if (_linkStale && _episode != null) {
          unawaited(_reload());
          return;
        }
        final failure = _fail(CastProblem.receiverFailed, host: media.url.host);
        _wantsPlay = false;
        _emit(playing: false, status: EngineStatus.idle);
        _errors.add(failure);
      case CastIdleReason.none:
      case CastIdleReason.cancelled:
      case CastIdleReason.interrupted:
        // Before a load takes, the receiver can still be idle from what it
        // held before.
        if (loading != null) return;
        _wantsPlay = false;
        _emit(playing: false, status: EngineStatus.idle);
    }
  }

  /// Hands the receiver the episode again where it was, on a fresh link: a
  /// session that outlives a link loses the stream at its next request.
  Future<void> _reload() async {
    final episode = _episode;
    if (episode == null) return;
    final autoplay = _wantsPlay;
    try {
      final media = await _describe(episode);
      if (!identical(_episode, episode)) return;
      await _send(media, start: _at, autoplay: autoplay);
    } on CastFailure catch (failure) {
      if (!_errors.isClosed) _errors.add(failure);
    }
  }

  void _onPosition(Duration at) {
    if (_loading != null || !_active) return;
    _at = at;
    _position.add(at);
  }

  void _emit({required bool playing, required EngineStatus status}) {
    if (_state.isClosed) return;
    if (playing == _reported.playing && status == _reported.status) return;
    _reported = EngineState(playing: playing, status: status);
    _state.add(_reported);
  }

  @override
  Future<void> play() async {
    final episode = _episode;
    if (episode == null) return;
    _wantsPlay = true;
    if (_active) return _client.play();
    // The receiver let the media go — it played to its end, or was stopped —
    // so it is handed over again from where the player is. A failure here
    // reaches the player as a playback error, the way a stream drop does.
    try {
      final media = _linkStale || _media == null
          ? await _describe(episode)
          : _media!;
      if (!identical(_episode, episode)) return;
      await _send(media, start: _at, autoplay: true);
    } on CastFailure catch (failure) {
      if (!_errors.isClosed) _errors.add(failure);
    }
  }

  @override
  Future<void> pause() async {
    _wantsPlay = false;
    if (_active) return _client.pause();
    _emit(playing: false, status: _reported.status);
  }

  @override
  Future<void> seek(Duration position) async {
    _at = position;
    if (_active) await _client.seek(position);
  }

  @override
  Future<void> setSpeed(double speed) async {
    _rate = speed;
    if (_active) await _client.setRate(speed);
  }

  /// The receiver's volume is the room's, set from the TV or the phone's
  /// volume buttons; the player's own fades leave it alone.
  @override
  Future<void> setVolume(double volume) async {}

  @override
  Future<void> stop() async {
    final had = _media != null;
    _episode = null;
    _media = null;
    _loading = null;
    _wantsPlay = false;
    _emit(playing: false, status: EngineStatus.idle);
    if (had && _client.connection == CastConnection.connected) {
      await _client.stop();
    }
  }

  @override
  Future<void> dispose() async {
    for (final s in _subscriptions) {
      await s.cancel();
    }
    _episode = null;
    _media = null;
    await _state.close();
    await _position.close();
    await _duration.close();
    await _buffered.close();
    await _errors.close();
    await _failures.close();
  }
}
