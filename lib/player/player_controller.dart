import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';

import 'package:jukebox_core/models/podcast.dart';
import 'package:jukebox_core/services/api_client.dart';
import 'package:jukebox_core/services/cache_store.dart';
import 'package:jukebox_core/services/diagnostic_log.dart';

import 'package:jukebox/player/audio_engine.dart';
import 'package:jukebox/player/heard_ranges.dart';
import 'package:jukebox/player/play_queue.dart';
import 'package:jukebox/player/playback_settings.dart';
import 'package:jukebox/player/sleep_timer.dart';

/// The speeds offered for spoken audio.
const List<double> kPlaybackSpeeds = [
  0.5,
  0.75,
  1.0,
  1.25,
  1.5,
  1.75,
  2.0,
  2.5,
  3.0,
];

enum PlayerEventKind { started, paused, seeked, completed }

/// Something the listener did or the player reached, with where in the
/// episode it happened, for anything that reports listening elsewhere.
class PlayerEvent {
  final PlayerEventKind kind;
  final PodcastEpisode episode;
  final Duration position;

  const PlayerEvent(this.kind, this.episode, this.position);

  @override
  String toString() => 'PlayerEvent(${kind.name}, ${episode.id}, $position)';
}

/// Where an episode streams from, with the headers that sign it in.
typedef StreamLocator =
    ({Uri uri, Map<String, String> headers}) Function(PodcastEpisode episode);

/// Where [episode] starts when it is opened afresh, given the position the
/// player kept for it.
typedef StartAt =
    Future<Duration> Function(PodcastEpisode episode, Duration saved);

({Uri uri, Map<String, String> headers}) serverStream(PodcastEpisode episode) {
  final api = ApiClient.instance;
  return (
    uri: api.buildUri('/podcasts/episodes/${episode.id}/stream'),
    headers: api.authHeaders,
  );
}

/// Plays an episode from its download when this device has one, which needs
/// no connection and no sign-in, and from [fallback] otherwise.
StreamLocator preferDownloaded(
  File? Function(int episodeId) localFile, {
  StreamLocator fallback = serverStream,
}) => (episode) {
  final file = localFile(episode.id);
  if (file != null) return (uri: file.uri, headers: const <String, String>{});
  return fallback(episode);
};

/// The one player in the app: what's queued, what's playing and how, over an
/// [AudioEngine]. System controls, the mini player and Now Playing all drive
/// and read this.
///
/// Listeners hear about changes of state — the episode, play/pause, loading,
/// the queue, speed, the sleep timer; [position] ticks on its own so a seek
/// bar can follow it without the whole player rebuilding.
class PlayerController extends ChangeNotifier {
  PlayerController({
    required AudioEngine engine,
    required this.cache,
    PlaybackSettingsService? settings,
    StreamLocator? locate,
    DateTime Function()? now,
    TimerFactory? createTimer,
    this.sleepFade = const Duration(seconds: 3),
    this.startAt,
  }) : _engine = engine,
       localEngine = engine,
       _settings = settings ?? PlaybackSettingsService(cache: cache),
       _locate = locate ?? serverStream,
       _now = now ?? DateTime.now {
    sleepTimer = SleepTimer(
      onFire: _fallAsleep,
      now: now,
      createTimer: createTimer,
    )..addListener(notifyListeners);
    _listenTo(_engine);
  }

  static PlayerController? _instance;

  /// The app's player, once [install] has run.
  static PlayerController get instance {
    final player = _instance;
    if (player == null) throw StateError('No player installed');
    return player;
  }

  static PlayerController? get maybeInstance => _instance;

  static void install(PlayerController player) => _instance = player;

  AudioEngine _engine;

  /// The engine this player was built with, which plays on this device.
  final AudioEngine localEngine;
  final CacheStore cache;
  final PlaybackSettingsService _settings;
  final StreamLocator _locate;
  final DateTime Function() _now;

  /// Asked where an episode opened afresh starts, given the position this
  /// player kept for it (zero when none). Without it, it starts there.
  StartAt? startAt;

  /// How long a timed sleep fades out before pausing, so it doesn't stop with
  /// a jolt.
  final Duration sleepFade;

  late final SleepTimer sleepTimer;
  final _queue = PlayQueue();
  final List<StreamSubscription<Object?>> _engineSubscriptions = [];
  final _events = StreamController<PlayerEvent>.broadcast();

  final ValueNotifier<Duration> position = ValueNotifier(Duration.zero);
  final ValueNotifier<Duration> buffered = ValueNotifier(Duration.zero);

  /// Run once, before the first episode starts in this process, for
  /// permission prompts that belong to playing rather than to launching.
  Future<void> Function()? beforeFirstPlay;
  bool _playedOnce = false;

  EngineState _engineState = EngineState.idle;
  Duration? _engineDuration;
  bool _failed = false;
  double _speed = 1;
  SkipIntervals _skips = SkipIntervals.defaults;

  /// The episode the engine has open, or null when nothing is loaded yet — a
  /// restored queue waits for the first play before it opens the stream.
  int? _loadedId;
  PodcastEpisode? _loaded;

  /// Asking [startAt] where the episode being opened starts.
  bool _resolving = false;
  final _heard = HeardRanges();

  /// Bumped by every load, so one overtaken by a later tap doesn't start.
  int _loadGeneration = 0;
  bool _completionHandled = false;
  Duration _lastSaved = Duration.zero;

  Stream<PlayerEvent> get events => _events.stream;

  /// The engine playing now: [localEngine], or the one [routeTo] moved
  /// playback onto.
  AudioEngine get engine => _engine;

  List<PodcastEpisode> get queue => _queue.items;
  int get currentIndex => _queue.currentIndex;
  PodcastEpisode? get current => _queue.current;
  List<PodcastEpisode> get upNext => _queue.upNext;
  bool get hasNext => _queue.hasNext;
  bool get hasPrevious => _queue.hasPrevious;

  bool get isPlaying => _engineState.playing && !_failed;
  bool get isLoading =>
      !_failed &&
      _loadedId != null &&
      (_resolving ||
          _engineState.status == EngineStatus.loading ||
          _engineState.status == EngineStatus.buffering);
  bool get failed => _failed;
  EngineStatus get status => _engineState.status;
  double get speed => _speed;
  SkipIntervals get skipIntervals => _skips;

  /// The episode's length: what the stream says once open, the feed's figure
  /// until then.
  Duration? get duration {
    final known = _engineDuration;
    if (known != null && known > Duration.zero) return known;
    final seconds = current?.duration;
    return seconds != null && seconds > 0 ? Duration(seconds: seconds) : null;
  }

  String get _stateKey => 'state:${playerAccountKey() ?? ''}';

  /// Puts back the last queue, position and speed this account left, paused.
  void restore() {
    _skips = _settings.cachedSkipIntervals();
    final saved = cache.getObject(_stateKey);
    if (saved == null) return;
    final queue = saved['queue'];
    if (queue is Map<String, dynamic>) {
      final restored = PlayQueue.fromJson(queue);
      _queue.replace(restored.items, index: restored.currentIndex);
    }
    final ms = saved['position_ms'];
    position.value = Duration(milliseconds: ms is int ? ms : 0);
    _lastSaved = position.value;
    final speed = saved['speed'];
    if (speed is num && kPlaybackSpeeds.contains(speed.toDouble())) {
      _speed = speed.toDouble();
    }
    notifyListeners();
  }

  /// Rereads the skip intervals from the server, keeping the last known ones
  /// when it can't be reached.
  Future<void> refreshSettings() async {
    try {
      final skips = await _settings.fetchSkipIntervals();
      if (skips == _skips) return;
      _skips = skips;
      notifyListeners();
    } catch (e) {
      DiagnosticLog.instance.warning('player', 'Settings not read: $e');
    }
  }

  void _save() {
    cache.set(_stateKey, {
      'queue': _queue.toJson(),
      'position_ms': position.value.inMilliseconds,
      'speed': _speed,
    });
    _lastSaved = position.value;
  }

  // -- Queue --

  /// Replaces the queue with [episode] and plays it from the start.
  Future<void> playEpisode(PodcastEpisode episode) async {
    _queue.playNow(episode);
    await _open(autoplay: true, start: Duration.zero);
  }

  /// Plays [episodes] in order from the one at [index].
  Future<void> playAll(List<PodcastEpisode> episodes, {int index = 0}) async {
    if (episodes.isEmpty) return;
    _queue.replace(episodes, index: index);
    await _open(autoplay: true, start: Duration.zero);
  }

  /// Queues [episode] right after the one playing. With nothing queued it
  /// becomes the current episode, ready to play.
  void playNext(PodcastEpisode episode) {
    final wasEmpty = _queue.isEmpty;
    if (!_queue.playNext(episode)) return;
    if (wasEmpty) _resetPosition();
    _changed();
  }

  /// Queues [episode] at the end. With nothing queued it becomes the current
  /// episode, ready to play.
  void addToQueue(PodcastEpisode episode) {
    final wasEmpty = _queue.isEmpty;
    if (!_queue.add(episode)) return;
    if (wasEmpty) _resetPosition();
    _changed();
  }

  Future<void> removeAt(int index) async {
    final wasPlaying = isPlaying;
    final currentChanged = _queue.removeAt(index);
    if (!currentChanged) return _changed();
    if (_queue.isEmpty) return clear();
    await _switchTo(playing: wasPlaying);
  }

  void move(int from, int to) {
    _queue.move(from, to);
    _changed();
  }

  Future<void> jumpTo(int index) async {
    if (index == _queue.currentIndex) return play();
    if (_queue.jumpTo(index) == null) return;
    await _open(autoplay: true, start: Duration.zero);
  }

  /// Stops playing and empties the queue.
  Future<void> clear() async {
    _leave();
    _loadGeneration++;
    _queue.clear();
    _unload();
    _failed = false;
    _engineDuration = null;
    _resetPosition();
    sleepTimer.cancel();
    await _engine.stop();
    _changed();
  }

  void _changed() {
    _save();
    notifyListeners();
  }

  void _resetPosition() {
    position.value = Duration.zero;
    buffered.value = Duration.zero;
  }

  void _unload() {
    _loadedId = null;
    _loaded = null;
    _resolving = false;
  }

  /// The episode playing is being put away for another, or for nothing: it
  /// stops where it is, which is what a listener elsewhere picks up from.
  void _leave() {
    final left = _loaded;
    if (left == null || _completionHandled || !isPlaying) return;
    _events.add(PlayerEvent(PlayerEventKind.paused, left, position.value));
  }

  // -- Transport --

  Future<void> play() async {
    final episode = current;
    if (episode == null) return;
    if (_loadedId != episode.id || _failed) {
      await _open(autoplay: true, start: position.value);
      return;
    }
    if (isPlaying || _resolving) return;
    if (_engineState.status == EngineStatus.completed) {
      await _engine.seek(Duration.zero);
    }
    await _startEngine(episode);
  }

  Future<void> pause() async {
    await _engine.pause();
    final episode = current;
    if (episode != null) {
      _events.add(PlayerEvent(PlayerEventKind.paused, episode, position.value));
    }
    _save();
  }

  Future<void> togglePlay() => isPlaying ? pause() : play();

  Future<void> seek(Duration to) async {
    final episode = current;
    if (episode == null) return;
    final total = duration;
    var target = to < Duration.zero ? Duration.zero : to;
    if (total != null && target > total) target = total;
    position.value = target;
    if (_loadedId == episode.id && !_failed) await _engine.seek(target);
    _events.add(PlayerEvent(PlayerEventKind.seeked, episode, target));
    _save();
    notifyListeners();
  }

  Future<void> skipBack() =>
      seek(position.value - Duration(seconds: _skips.back));

  Future<void> skipForward() {
    final total = duration;
    var target = position.value + Duration(seconds: _skips.forward);
    // Short of the very end, so a skip doesn't count as finishing it.
    if (total != null) {
      final limit = total - const Duration(milliseconds: 500);
      if (target > limit) target = limit;
    }
    return seek(target);
  }

  Future<void> next() async {
    if (_queue.advance() == null) return;
    await _switchTo(playing: isPlaying);
  }

  /// Back to the start of the episode, or to the previous one when already
  /// near its start.
  Future<void> previous() async {
    if (position.value > const Duration(seconds: 3) || !_queue.hasPrevious) {
      await seek(Duration.zero);
      return;
    }
    final wasPlaying = isPlaying;
    _queue.back();
    await _switchTo(playing: wasPlaying);
  }

  /// Moves to the queue's new current episode: playing it when [playing],
  /// otherwise holding it at its start until the next play opens it.
  Future<void> _switchTo({required bool playing}) async {
    if (playing) return _open(autoplay: true, start: Duration.zero);
    _leave();
    _loadGeneration++;
    _unload();
    _failed = false;
    _engineDuration = null;
    _resetPosition();
    _changed();
  }

  Future<void> setSpeed(double speed) async {
    _speed = speed;
    await _engine.setSpeed(speed);
    _changed();
  }

  void setSleepTimer(Duration after) => sleepTimer.start(after);
  void sleepAtEndOfEpisode() => sleepTimer.untilEndOfEpisode();
  void cancelSleepTimer() => sleepTimer.cancel();

  Future<void> _fallAsleep() async {
    if (!isPlaying) return;
    const steps = 10;
    for (var i = 1; i <= steps && sleepFade > Duration.zero; i++) {
      await Future<void>.delayed(sleepFade ~/ steps);
      await _engine.setVolume(1 - i / steps);
    }
    await pause();
    await _engine.setVolume(1);
  }

  // -- Routing --

  /// Moves playback onto [engine], which plays somewhere else: the episode
  /// carries on there from where it is, playing if it was. This device's
  /// engine stops.
  Future<void> routeTo(AudioEngine engine) async {
    if (identical(engine, _engine)) return;
    final wasPlaying = isPlaying || (isLoading && _loadedId != null);
    final at = position.value;
    final previous = _engine;
    _leave();
    _loadGeneration++;
    _unload();
    _failed = false;
    _swapEngine(engine);
    await previous.stop();
    if (current == null) return notifyListeners();
    await _open(autoplay: wasPlaying, start: at, resolveStart: false);
  }

  /// Brings playback back to [localEngine], paused where the engine it was
  /// routed to last was, so a play picks up from there on this device.
  Future<void> routeHome() async {
    if (identical(_engine, localEngine)) return;
    final at = position.value;
    final left = _loaded;
    // Also when the other engine already stopped on its own: a listener that
    // heard that stop as a pause ignores a second one.
    if (left != null && !_completionHandled) {
      _events.add(PlayerEvent(PlayerEventKind.paused, left, at));
    }
    _loadGeneration++;
    _unload();
    _failed = false;
    _swapEngine(localEngine);
    position.value = at;
    _changed();
  }

  void _swapEngine(AudioEngine engine) {
    for (final s in _engineSubscriptions) {
      s.cancel();
    }
    _engineSubscriptions.clear();
    _engine = engine;
    _engineState = EngineState.idle;
    _heard.pause();
    _listenTo(engine);
  }

  void _listenTo(AudioEngine engine) {
    _engineSubscriptions.addAll([
      engine.stateStream.listen(_onEngineState),
      engine.positionStream.listen(_onPosition),
      engine.durationStream.listen(_onDuration),
      engine.bufferedStream.listen((b) => buffered.value = b),
      engine.errorStream.listen(_onError),
    ]);
  }

  // -- Engine --

  /// Opens the current episode on the engine at [start], after asking
  /// [startAt] when [resolveStart] — not for a hand-over, which keeps the
  /// position the listener is at.
  Future<void> _open({
    required bool autoplay,
    required Duration start,
    bool resolveStart = true,
  }) async {
    final episode = current;
    if (episode == null) return;
    _leave();
    final generation = ++_loadGeneration;
    _loadedId = episode.id;
    _loaded = episode;
    _failed = false;
    _engineDuration = null;
    _completionHandled = false;
    _heard.reset();
    position.value = start;
    buffered.value = Duration.zero;
    final resolve = resolveStart ? startAt : null;
    _resolving = resolve != null;
    _changed();
    try {
      if (resolve != null) {
        final resolved = await resolve(episode, start);
        if (generation != _loadGeneration) return;
        _resolving = false;
        start = resolved;
        position.value = start;
      }
      final source = _locate(episode);
      // The start goes in with the stream rather than as a seek after it, so
      // nothing from the top plays before the jump.
      await _engine.load(
        source.uri,
        headers: source.headers,
        start: start,
        episode: episode,
      );
      if (generation != _loadGeneration) return;
      await _engine.setSpeed(_speed);
      if (autoplay) await _startEngine(episode);
    } catch (e) {
      if (generation != _loadGeneration) return;
      DiagnosticLog.instance.warning(
        'player',
        'Episode ${episode.id} not opened: $e',
      );
      _failed = true;
      _unload();
      notifyListeners();
    }
  }

  Future<void> _startEngine(PodcastEpisode episode) async {
    if (!_playedOnce) {
      _playedOnce = true;
      await beforeFirstPlay?.call();
    }
    await _engine.play();
    _events.add(PlayerEvent(PlayerEventKind.started, episode, position.value));
  }

  void _onEngineState(EngineState state) {
    final before = _engineState;
    _engineState = state;
    if (!state.playing) _heard.pause();
    if (state.status == EngineStatus.completed &&
        before.status != EngineStatus.completed) {
      // After this state has reached every listener, since moving on talks
      // back to the engine that is still delivering it.
      unawaited(Future.microtask(_onCompleted));
    }
    if (before.playing != state.playing || before.status != state.status) {
      notifyListeners();
    }
  }

  void _onPosition(Duration at) {
    if (_loadedId == null || _loadedId != current?.id || _resolving) return;
    position.value = at;
    if (_engineState.playing) _heard.sample(at, _now(), speed: _speed);
    if ((at - _lastSaved).abs() >= const Duration(seconds: 10)) _save();
  }

  void _onDuration(Duration? total) {
    if (_loadedId == null) return;
    _engineDuration = total;
    notifyListeners();
  }

  void _onError(Object error) {
    DiagnosticLog.instance.warning('player', 'Playback error: $error');
    final episode = _loaded;
    if (episode != null && isPlaying && !_completionHandled) {
      _events.add(PlayerEvent(PlayerEventKind.paused, episode, position.value));
    }
    _failed = true;
    _unload();
    notifyListeners();
  }

  Future<void> _onCompleted() async {
    final episode = current;
    if (episode == null || _completionHandled) return;
    _completionHandled = true;
    final total = duration;
    if (total != null && _heard.endedEarly(total)) {
      return _stopShort(episode, _heard.furthestBefore(total));
    }
    _events.add(
      PlayerEvent(
        PlayerEventKind.completed,
        episode,
        duration ?? position.value,
      ),
    );
    if (sleepTimer.takeEpisodeEnd() || !_queue.hasNext) {
      await _engine.pause();
      await _engine.seek(Duration.zero);
      position.value = Duration.zero;
      _save();
      notifyListeners();
      return;
    }
    _queue.advance();
    await _open(autoplay: true, start: Duration.zero);
  }

  /// The stream said it ended without its end being heard — it dropped and
  /// jumped there. That isn't finishing the episode, so it stops at [at],
  /// as far as the listening reached, and opens afresh on the next play.
  Future<void> _stopShort(PodcastEpisode episode, Duration at) async {
    DiagnosticLog.instance.warning(
      'player',
      'Episode ${episode.id} jumped to its end; stopping at $at instead',
    );
    _loadGeneration++;
    _unload();
    await _engine.pause();
    position.value = at;
    _events.add(PlayerEvent(PlayerEventKind.paused, episode, at));
    _save();
    notifyListeners();
  }

  @override
  void dispose() {
    for (final s in _engineSubscriptions) {
      s.cancel();
    }
    sleepTimer.dispose();
    position.dispose();
    buffered.dispose();
    _events.close();
    unawaited(localEngine.dispose());
    if (identical(_instance, this)) _instance = null;
    super.dispose();
  }
}
