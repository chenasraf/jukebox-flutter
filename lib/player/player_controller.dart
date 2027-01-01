import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import 'package:jukebox_core/services/cache_store.dart';
import 'package:jukebox_core/services/diagnostic_log.dart';

import 'package:jukebox/player/audio_engine.dart';
import 'package:jukebox/player/heard_ranges.dart';
import 'package:jukebox/player/play_order.dart';
import 'package:jukebox/player/play_queue.dart';
import 'package:jukebox/player/playable.dart';
import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/playback_settings.dart';
import 'package:jukebox/player/player_event.dart';
import 'package:jukebox/player/podcast_kind.dart';
import 'package:jukebox/player/sleep_timer.dart';

export 'package:jukebox/player/player_event.dart';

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

/// How far into a chapter previous restarts it rather than going back one.
const _restartAfter = Duration(seconds: 3);

/// How many times a live stream that drops is opened again before playing
/// it counts as failed.
const kLiveRetries = 5;

/// How long a live stream may sit buffering while it should be playing
/// before it counts as dropped.
const kLiveStall = Duration(seconds: 10);

/// How long to wait before opening a dropped live stream again, the
/// [attempt]th time: doubling from a second, up to half a minute.
Duration liveRetryDelay(int attempt) =>
    Duration(seconds: math.min(30, 1 << math.min(attempt, 5)));

/// The one player in the app: what's queued, what's playing and how, over an
/// [AudioEngine]. System controls, the mini player and Now Playing all drive
/// and read this.
///
/// An item plays as one, however many files it spans: [position] and
/// [duration] cover the whole item, and an item with chapters also says
/// which one is playing and where in it. What differs between kinds of item
/// comes from [kinds].
///
/// Listeners hear about changes of state — the item, play/pause, loading,
/// the queue, speed, the sleep timer, the chapter; [position] ticks on its
/// own so a seek bar can follow it without the whole player rebuilding.
class PlayerController extends ChangeNotifier {
  PlayerController({
    required AudioEngine engine,
    required this.cache,
    PlayableKinds? kinds,
    PlaybackSettingsService? settings,
    DateTime Function()? now,
    TimerFactory? createTimer,
    math.Random? random,
    this.sleepFade = const Duration(seconds: 3),
  }) : _engine = engine,
       localEngine = engine,
       kinds = kinds ?? PlayableKinds([PodcastKind()]),
       _settings = settings ?? PlaybackSettingsService(cache: cache),
       _now = now ?? DateTime.now,
       _createTimer = createTimer ?? Timer.new,
       _random = random ?? math.Random() {
    _order = PlayOrder(random: _random);
    sleepTimer =
        SleepTimer(onFire: _fallAsleep, now: now, createTimer: createTimer)
          ..addListener(notifyListeners)
          // Stopping at the end of the item means not running into the next.
          ..addListener(_lineUpNext);
    _order
      ..setShuffle(cache.get<bool>(_shuffleKey) ?? false, _queue)
      ..setRepeat(cache.get<bool>(_repeatKey) ?? false, _queue);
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

  /// What the player knows of each kind of item; a kind registers here to be
  /// playable.
  final PlayableKinds kinds;
  final PlaybackSettingsService _settings;
  final DateTime Function() _now;
  final TimerFactory _createTimer;

  /// How long a timed sleep fades out before pausing, so it doesn't stop with
  /// a jolt.
  final Duration sleepFade;

  late final SleepTimer sleepTimer;
  final _queue = PlayQueue();
  final math.Random _random;
  late final PlayOrder _order;

  /// The move under way is previous stepping back, which shuffle's history
  /// doesn't record again.
  bool _goingBack = false;
  final List<StreamSubscription<Object?>> _engineSubscriptions = [];
  final _events = StreamController<PlayerEvent>.broadcast();

  /// Into the whole item.
  final ValueNotifier<Duration> position = ValueNotifier(Duration.zero);

  /// How far the engine has read into the file it is in.
  final ValueNotifier<Duration> buffered = ValueNotifier(Duration.zero);

  /// Run once, before the first item starts in this process, for permission
  /// prompts that belong to playing rather than to launching.
  Future<void> Function()? beforeFirstPlay;
  bool _playedOnce = false;

  EngineState _engineState = EngineState.idle;
  bool _failed = false;
  bool _gone = false;
  double _speed = 1;
  SkipSettings _skips = SkipSettings.defaults;

  /// The item the engine has open, or null when nothing is loaded yet — a
  /// restored queue waits for the first play before it opens the stream.
  String? _loadedKey;
  Playable? _loaded;
  PlayableTimeline? _line;

  /// Asking where the item being opened starts.
  bool _resolving = false;

  /// The engine has the loaded item open, so something can be lined up
  /// after it.
  bool _engineReady = false;

  /// The item lined up on the engine to follow the loaded one with no gap.
  String? _linedUpKey;
  final _heard = HeardRanges();

  /// Bumped by every load, so one overtaken by a later tap doesn't start.
  int _loadGeneration = 0;
  bool _completionHandled = false;
  Duration _lastSaved = Duration.zero;
  int? _lastChapter;

  /// The listener wants the live item playing, so its stream stopping is a
  /// drop to recover from rather than the end of it.
  bool _liveWanted = false;
  int _liveTries = 0;
  Timer? _liveRetry;
  Timer? _liveStall;
  String? _liveTitle;
  String? _liveTitleKey;

  Stream<PlayerEvent> get events => _events.stream;

  /// The engine playing now: [localEngine], or the one [routeTo] moved
  /// playback onto.
  AudioEngine get engine => _engine;

  List<Playable> get queue => _queue.items;
  int get currentIndex => _queue.currentIndex;
  Playable? get current => _queue.current;
  List<Playable> get upNext => _queue.upNext;

  /// Whether something plays after the current item: the next in order or
  /// shuffled, or the queue starting over on repeat.
  bool get hasNext => _order.upcomingIndex(_queue) != null;

  /// Whether previous has an earlier item to go back to: the one before in
  /// the queue, or before in shuffle's history.
  bool get hasPrevious => _order.hasPrevious(_queue);

  /// The item played after the current one, picked ahead when shuffled.
  Playable? get upcoming {
    final at = _order.upcomingIndex(_queue);
    return at == null ? null : _queue.items[at];
  }

  /// The item [previousItem] goes back to: the one before in the queue, or
  /// before in shuffle's history.
  Playable? get preceding {
    final at = _order.peekPreviousIndex(_queue);
    return at == null ? null : _queue.items[at];
  }

  static const _shuffleKey = 'shuffle';
  static const _repeatKey = 'repeat';

  /// Whether the queue plays shuffled. Kept for this device, whoever signs
  /// in.
  bool get shuffle => _order.shuffle;

  /// Whether the queue starts over once everything has played. Kept for this
  /// device, whoever signs in.
  bool get repeat => _order.repeat;

  void setShuffle(bool on) {
    if (on == shuffle) return;
    _order.setShuffle(on, _queue);
    cache.set(_shuffleKey, on);
    _changed();
  }

  void setRepeat(bool on) {
    if (on == repeat) return;
    _order.setRepeat(on, _queue);
    cache.set(_repeatKey, on);
    _changed();
  }

  static const _volumeKey = 'volume';
  static const _mutedKey = 'muted';

  late double _volume = (cache.get<num>(_volumeKey) ?? 1).toDouble().clamp(
    0.0,
    1.0,
  );
  late bool _muted = cache.get<bool>(_mutedKey) ?? false;

  /// How far the sleep timer has faded the sound out, from 1 down to 0.
  double _fade = 1;

  /// The listener's own volume, from 0 to 1, whatever [muted] says. Kept for
  /// this device, whoever signs in.
  double get volume => _volume;

  /// Whether the sound is off, the [volume] kept for turning it back on.
  bool get muted => _muted;

  /// Sets the volume. Raising it from nothing turns the sound back on.
  Future<void> setVolume(double value) {
    _volume = value.clamp(0.0, 1.0);
    if (_volume > 0) _muted = false;
    cache.set(_volumeKey, _volume);
    cache.set(_mutedKey, _muted);
    notifyListeners();
    return _applyVolume();
  }

  Future<void> toggleMute() {
    _muted = !_muted;
    cache.set(_mutedKey, _muted);
    notifyListeners();
    return _applyVolume();
  }

  Future<void> _applyVolume() =>
      _engine.setVolume(_muted ? 0 : _volume * _fade);

  bool get isPlaying => _engineState.playing && !_failed;
  bool get isLoading =>
      !_failed &&
      (_liveRetry != null ||
          _loadedKey != null &&
              (_resolving ||
                  _engineState.status == EngineStatus.loading ||
                  _engineState.status == EngineStatus.buffering));
  bool get failed => _failed;

  /// Whether playing failed because the live item is gone for good, such as
  /// a station its directory no longer lists.
  bool get gone => _failed && _gone;
  EngineStatus get status => _engineState.status;

  /// Whether the current item is a live broadcast: no length, no position to
  /// move to, joined where it is whenever it plays.
  bool get isLive => kinds.live(current);

  /// What the live item playing says is on now, such as a station's song;
  /// null when it doesn't say.
  String? get liveTitle {
    final item = current;
    return item != null && item.key == _liveTitleKey ? _liveTitle : null;
  }

  void setLiveTitle(Playable item, String? title) {
    if (_liveTitleKey == item.key && _liveTitle == title) return;
    _liveTitleKey = item.key;
    _liveTitle = title;
    notifyListeners();
  }

  /// The current item's own speed when its kind keeps one, the player's
  /// otherwise.
  double get speed {
    final item = current;
    if (!kinds.adjustableSpeed(item)) return 1;
    return _ownSpeed(item) ?? _speed;
  }

  /// Whether the current item plays at a speed the listener picks.
  bool get speedAdjustable => kinds.adjustableSpeed(current);

  double? _ownSpeed(Playable? item) {
    if (item == null) return null;
    final own = kinds[item.kind]?.speeds?.speedOf(item);
    return own != null && kPlaybackSpeeds.contains(own) ? own : null;
  }

  static const _wholeItemKey = 'seek_whole_item';
  bool? _seekWholeItem;

  /// Whether the seek bar of an item with chapters covers the whole item
  /// rather than the chapter playing. Kept for this device, whoever signs in.
  bool get seekWholeItem =>
      _seekWholeItem ??= cache.get<bool>(_wholeItemKey) ?? false;

  void setSeekWholeItem(bool whole) {
    if (whole == seekWholeItem) return;
    _seekWholeItem = whole;
    cache.set(_wholeItemKey, whole);
    notifyListeners();
  }

  /// How far the skip buttons jump, or null when the current item has none.
  SkipIntervals? get skipIntervals => kinds.skips(current, _skips);

  /// The current item laid out, kept while it stays current so the file
  /// lengths the engine reports stay with it.
  PlayableTimeline? get timeline {
    final item = current;
    if (item == null) return null;
    final line = _line;
    if (line != null && line.item.key == item.key) return line;
    return _line = PlayableTimeline(item);
  }

  /// The whole item's length: what its files say once open, its listing's
  /// figure until then.
  Duration? get duration => timeline?.total;

  List<PlayableChapter> get chapters => current?.chapters ?? const [];

  /// The chapter playing, by its place in [chapters], or null for an item
  /// without chapters.
  int? get chapterIndex => timeline?.chapterAt(position.value);

  PlayableChapter? get chapter {
    final i = chapterIndex;
    return i == null ? null : chapters[i];
  }

  /// Into the chapter playing.
  Duration get chapterPosition {
    final line = timeline;
    final i = chapterIndex;
    if (line == null || i == null) return position.value;
    final at = position.value - line.chapterStart(i);
    return at.isNegative ? Duration.zero : at;
  }

  Duration? get chapterDuration {
    final line = timeline;
    final i = chapterIndex;
    if (line == null || i == null) return duration;
    final end = line.chapterEnd(i);
    return end == null ? null : end - line.chapterStart(i);
  }

  /// The file playing, by its place in the item's files.
  int get currentFile => timeline?.locate(position.value).$1 ?? 0;

  /// Whether next goes anywhere: a later chapter, or a later item.
  bool get canGoNext {
    final i = chapterIndex;
    return hasNext || (i != null && i < chapters.length - 1);
  }

  String get _stateKey => 'state:${playerAccountKey() ?? ''}';

  /// Puts back the last queue, position and speed this account left, paused.
  void restore() {
    _skips = _settings.cachedSkips();
    final saved = cache.getObject(_stateKey);
    if (saved == null) return;
    final queue = saved['queue'];
    if (queue is Map<String, dynamic>) {
      final restored = PlayQueue.fromJson(queue, decode: kinds.decode);
      _queue.replace(restored.items, index: restored.currentIndex);
      // The round isn't kept: what came before the current item counts as
      // played, as when shuffle is turned on partway.
      _order.setShuffle(_order.shuffle, _queue);
    }
    final ms = saved['position_ms'];
    position.value = Duration(milliseconds: ms is int && !isLive ? ms : 0);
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
      final skips = await _settings.fetchSkips();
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

  /// Replaces the queue with [item] and plays it from the start.
  Future<void> playItem(Playable item) async {
    _order.reset();
    _queue.playNow(item);
    await _open(autoplay: true, start: Duration.zero);
  }

  /// Plays [items] from the one at [index]: in order, or shuffled when
  /// shuffle is on.
  Future<void> playAll(List<Playable> items, {int index = 0}) async {
    if (items.isEmpty) return;
    _order.reset();
    _queue.replace(items, index: index);
    await _open(autoplay: true, start: Duration.zero);
  }

  /// Queues [items] and plays them shuffled, from one picked at random.
  Future<void> playShuffled(List<Playable> items) {
    if (items.isEmpty) return Future.value();
    if (!shuffle) {
      _order.setShuffle(true, _queue);
      cache.set(_shuffleKey, true);
    }
    return playAll(items, index: _random.nextInt(items.length));
  }

  /// Queues [items], in their order, right after the one playing. With
  /// nothing queued the first becomes the current item, ready to play.
  void playAllNext(List<Playable> items) {
    if (items.isEmpty) return;
    if (_queue.isEmpty) {
      addAllToQueue(items);
      return;
    }
    var moved = false;
    for (final item in items.reversed) {
      moved = _queue.playNext(item) || moved;
    }
    if (moved) _changed();
  }

  /// Queues [items], in their order, at the end, leaving out any already
  /// queued. With nothing queued the first becomes the current item, ready
  /// to play. Answers how many were added.
  int addAllToQueue(List<Playable> items) {
    final wasEmpty = _queue.isEmpty;
    var added = 0;
    for (final item in items) {
      if (_queue.add(item)) added++;
    }
    if (added == 0) return 0;
    if (wasEmpty) _resetPosition();
    _changed();
    return added;
  }

  /// Queues [item] right after the one playing. With nothing queued it
  /// becomes the current item, ready to play.
  void playNext(Playable item) {
    final wasEmpty = _queue.isEmpty;
    if (!_queue.playNext(item)) return;
    if (wasEmpty) _resetPosition();
    _changed();
  }

  /// Queues [item] at the end. With nothing queued it becomes the current
  /// item, ready to play.
  void addToQueue(Playable item) {
    final wasEmpty = _queue.isEmpty;
    if (!_queue.add(item)) return;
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
    _stopReconnecting();
    _loadGeneration++;
    _queue.clear();
    _order.reset();
    _unload();
    _failed = false;
    _gone = false;
    _line = null;
    _resetPosition();
    sleepTimer.cancel();
    await _engine.stop();
    _changed();
  }

  void _changed() {
    _order.sync(_queue, back: _goingBack);
    _goingBack = false;
    _lineUpNext();
    _save();
    notifyListeners();
  }

  /// Lines the upcoming item up on the engine when it can follow the loaded
  /// one with no gap, and takes back what was lined up when that changed.
  void _lineUpNext() {
    if (!_engineReady || _failed) return;
    final next = _gaplessNext();
    if (next?.key == _linedUpKey) return;
    _linedUpKey = next?.key;
    final sources = next == null
        ? null
        : [
            for (var i = 0; i < next.files.length; i++)
              _sourceOf(next, i, kinds.locate(next, i)),
          ];
    unawaited(_engine.lineUp(sources));
  }

  Playable? _gaplessNext() {
    final item = _loaded;
    if (item == null || item.key != current?.key) return null;
    final mode = sleepTimer.mode;
    if (mode == SleepMode.endOfEpisode || mode == SleepMode.endOfChapter) {
      return null;
    }
    final next = upcoming;
    if (next == null || !kinds.gapless(item) || !kinds.gapless(next)) {
      return null;
    }
    return next;
  }

  void _resetPosition() {
    position.value = Duration.zero;
    buffered.value = Duration.zero;
  }

  void _unload() {
    _loadedKey = null;
    _loaded = null;
    _resolving = false;
    _engineReady = false;
    _linedUpKey = null;
  }

  PlayerEvent _event(PlayerEventKind kind, Playable item, Duration at) {
    final known = _line;
    final line = known != null && known.item.key == item.key
        ? known
        : PlayableTimeline(item);
    final (file, within) = line.locate(at);
    return PlayerEvent(
      kind,
      item,
      at,
      file: file,
      filePosition: line.filePosition(file, within),
    );
  }

  void _emit(PlayerEventKind kind, Playable item, Duration at) =>
      _events.add(_event(kind, item, at));

  /// The item playing is being put away for another, or for nothing: it
  /// stops where it is, which is what a listener elsewhere picks up from.
  void _leave() {
    final left = _loaded;
    if (left == null || _completionHandled || !isPlaying) return;
    _emit(PlayerEventKind.paused, left, position.value);
  }

  // -- Transport --

  Future<void> play() async {
    final item = current;
    if (item == null) return;
    if (kinds.live(item)) {
      if ((isPlaying || isLoading) && _loadedKey == item.key) return;
      // From where the broadcast is now, not from where it was paused.
      await _open(autoplay: true, start: Duration.zero);
      return;
    }
    if (_loadedKey != item.key || _failed) {
      await _open(autoplay: true, start: position.value);
      return;
    }
    if (isPlaying || _resolving) return;
    if (_engineState.status == EngineStatus.completed) {
      await _seekEngine(Duration.zero);
    }
    if (_completionHandled) {
      // Played through and held at its start: this play is a fresh listen.
      _completionHandled = false;
      _heard.reset();
    }
    await _startEngine(item);
  }

  Future<void> pause() async {
    _stopReconnecting();
    await _engine.pause();
    final item = current;
    if (item != null) _emit(PlayerEventKind.paused, item, position.value);
    _save();
  }

  Future<void> togglePlay() => isPlaying ? pause() : play();

  /// Moves to [to] in the whole item.
  Future<void> seek(Duration to) async {
    final item = current;
    if (item == null || kinds.live(item)) return;
    final total = duration;
    var target = to < Duration.zero ? Duration.zero : to;
    if (total != null && target > total) target = total;
    position.value = target;
    _lastChapter = timeline?.chapterAt(target);
    if (_loadedKey == item.key && !_failed) await _seekEngine(target);
    _emit(PlayerEventKind.seeked, item, target);
    _save();
    notifyListeners();
  }

  Future<void> _seekEngine(Duration whole) {
    final line = timeline;
    if (line == null) return _engine.seek(whole);
    final (file, within) = line.locate(whole);
    final at = line.enginePosition(file, within, clips: _engine.clips);
    return _engine.seek(at, index: line.fileCount > 1 ? file : null);
  }

  /// Moves to the start of the chapter at [index].
  Future<void> seekToChapter(int index) async {
    final line = timeline;
    if (line == null || index < 0 || index >= chapters.length) return;
    await seek(line.chapterStart(index));
  }

  Future<void> skipBack() async {
    final skips = skipIntervals;
    if (skips == null) return;
    await seek(position.value - Duration(seconds: skips.back));
  }

  Future<void> skipForward() {
    final skips = skipIntervals;
    if (skips == null) return Future.value();
    final total = duration;
    var target = position.value + Duration(seconds: skips.forward);
    // Short of the very end, so a skip doesn't count as finishing it.
    if (total != null) {
      final limit = total - const Duration(milliseconds: 500);
      if (target > limit) target = limit;
    }
    return seek(target);
  }

  /// On to the next chapter of an item with chapters, else the next item.
  Future<void> next() async {
    final i = chapterIndex;
    if (i != null && i < chapters.length - 1) return seekToChapter(i + 1);
    final to = _order.upcomingIndex(_queue);
    if (to == null) return;
    final wasPlaying = isPlaying;
    _order.advancing(_queue);
    _queue.jumpTo(to);
    await _switchTo(playing: wasPlaying);
  }

  /// On to the [upcoming] item, past any chapters left in this one.
  Future<void> nextItem() async {
    final to = _order.upcomingIndex(_queue);
    if (to == null) return;
    final wasPlaying = isPlaying || isLoading;
    _order.advancing(_queue);
    _queue.jumpTo(to);
    await _switchTo(playing: wasPlaying);
  }

  /// Back to the [preceding] item, however far into this one it is.
  Future<void> previousItem() async {
    final to = _order.previousIndex(_queue);
    if (to == null) return;
    final wasPlaying = isPlaying || isLoading;
    _goingBack = true;
    _queue.jumpTo(to);
    await _switchTo(playing: wasPlaying);
  }

  /// Back to the start of the chapter (or of an item without chapters), or
  /// to the one before when already near its start.
  Future<void> previous() async {
    if (isLive) {
      // A broadcast has no start to go back to.
      final to = _order.previousIndex(_queue);
      if (to == null) return;
      final wasPlaying = isPlaying || isLoading;
      _goingBack = true;
      _queue.jumpTo(to);
      return _switchTo(playing: wasPlaying);
    }
    final line = timeline;
    final i = chapterIndex;
    if (line != null && i != null) {
      final start = line.chapterStart(i);
      if (position.value - start > _restartAfter) return seek(start);
      if (i > 0) return seekToChapter(i - 1);
    }
    final to = position.value > _restartAfter
        ? null
        : _order.previousIndex(_queue);
    if (to == null) {
      await seek(Duration.zero);
      return;
    }
    final wasPlaying = isPlaying;
    _goingBack = true;
    _queue.jumpTo(to);
    await _switchTo(playing: wasPlaying);
  }

  /// Moves to the queue's new current item: playing it when [playing],
  /// otherwise holding it at its start until the next play opens it.
  Future<void> _switchTo({required bool playing}) async {
    if (playing) return _open(autoplay: true, start: Duration.zero);
    _leave();
    _stopReconnecting();
    _loadGeneration++;
    _unload();
    _failed = false;
    _gone = false;
    _line = null;
    _resetPosition();
    _changed();
  }

  Future<void> setSpeed(double speed) async {
    if (!speedAdjustable) return;
    final item = current;
    final memory = item == null ? null : kinds[item.kind]?.speeds;
    if (memory != null) {
      memory.remember(item!, speed);
    } else {
      _speed = speed;
    }
    await _engine.setSpeed(speed);
    _changed();
  }

  void setSleepTimer(Duration after) => sleepTimer.start(after);
  void sleepAtEndOfEpisode() => sleepTimer.untilEndOfEpisode();
  void sleepAtEndOfChapter() => sleepTimer.untilEndOfChapter();
  void cancelSleepTimer() => sleepTimer.cancel();

  Future<void> _fallAsleep() async {
    if (!isPlaying) return;
    const steps = 10;
    for (var i = 1; i <= steps && sleepFade > Duration.zero; i++) {
      await Future<void>.delayed(sleepFade ~/ steps);
      _fade = 1 - i / steps;
      await _applyVolume();
    }
    await pause();
    _fade = 1;
    await _applyVolume();
  }

  // -- Routing --

  /// Moves playback onto [engine], which plays somewhere else: the item
  /// carries on there from where it is, playing if it was. This device's
  /// engine stops.
  Future<void> routeTo(AudioEngine engine) async {
    if (identical(engine, _engine)) return;
    final wasPlaying = isPlaying || (isLoading && _loadedKey != null);
    final at = position.value;
    final previous = _engine;
    _leave();
    _stopReconnecting();
    _loadGeneration++;
    _unload();
    _failed = false;
    _gone = false;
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
      _emit(PlayerEventKind.paused, left, at);
    }
    _stopReconnecting();
    _loadGeneration++;
    _unload();
    _failed = false;
    _gone = false;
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
      engine.advancedStream.listen(_onAdvanced),
    ]);
  }

  // -- Engine --

  /// Opens the current item on the engine at [start], after asking its kind
  /// where it starts when [resolveStart] — not for a hand-over, which keeps
  /// the position the listener is at. A [reconnect] opens a live stream
  /// that dropped again, counting toward giving up.
  Future<void> _open({
    required bool autoplay,
    required Duration start,
    bool resolveStart = true,
    bool reconnect = false,
  }) async {
    final item = current;
    if (item == null) return;
    _leave();
    if (!reconnect) _stopReconnecting();
    final live = kinds.live(item);
    if (live) {
      start = Duration.zero;
      _liveWanted = autoplay;
    }
    final generation = ++_loadGeneration;
    _engineReady = false;
    _linedUpKey = null;
    _loadedKey = item.key;
    _loaded = item;
    _line = PlayableTimeline(item);
    _failed = false;
    _gone = false;
    _completionHandled = false;
    _heard.reset();
    position.value = start;
    _lastChapter = timeline?.chapterAt(start);
    buffered.value = Duration.zero;
    final resolve = resolveStart ? kinds[item.kind]?.startAt : null;
    _resolving = resolve != null;
    _changed();
    try {
      if (resolve != null) {
        final resolved = await resolve(item, start);
        if (generation != _loadGeneration) return;
        _resolving = false;
        start = resolved;
        position.value = start;
        _lastChapter = timeline?.chapterAt(start);
      }
      final line = timeline!;
      final sources = [
        for (var i = 0; i < item.files.length; i++)
          _sourceOf(item, i, kinds.locate(item, i)),
      ];
      final (file, within) = line.locate(start);
      // The start goes in with the stream rather than as a seek after it, so
      // nothing from the top plays before the jump.
      await _engine.load(
        sources,
        index: file,
        start: line.enginePosition(file, within, clips: _engine.clips),
        item: item,
      );
      if (generation != _loadGeneration) return;
      _engineReady = true;
      _lineUpNext();
      await _engine.setSpeed(speed);
      // Each kind may play on an engine of its own, which starts at full
      // volume.
      await _applyVolume();
      // A live stream paused while it opened stays paused.
      if (autoplay && (!live || _liveWanted)) await _startEngine(item);
    } catch (e) {
      if (generation != _loadGeneration) return;
      DiagnosticLog.instance.warning('player', '${item.key} not opened: $e');
      _unload();
      if (!_liveDropped(item)) _failed = true;
      notifyListeners();
    }
  }

  /// The live [item] stopped without the listener stopping it: it is opened
  /// again after a wait, a few times over, before it counts as failed.
  /// Answers whether it will be.
  bool _liveDropped(Playable item) {
    if (!kinds.live(item) || !_liveWanted) return false;
    _liveStall?.cancel();
    _liveStall = null;
    if (_liveRetry != null) return true;
    if (_liveTries >= kLiveRetries) {
      DiagnosticLog.instance.warning('player', '${item.key} gave up');
      _stopReconnecting();
      return false;
    }
    if (_liveTries == 0) unawaited(_checkGone(item));
    final delay = liveRetryDelay(_liveTries++);
    DiagnosticLog.instance.info(
      'player',
      '${item.key} dropped; again in ${delay.inSeconds}s',
    );
    _liveRetry = _createTimer(delay, () {
      _liveRetry = null;
      if (current?.key != item.key || !_liveWanted) return notifyListeners();
      unawaited(_open(autoplay: true, start: Duration.zero, reconnect: true));
    });
    return true;
  }

  /// Stops reopening the dropped live [item] once its kind says it is gone.
  Future<void> _checkGone(Playable item) async {
    bool gone;
    try {
      gone = await kinds.of(item).gone(item);
    } catch (e) {
      DiagnosticLog.instance.info('player', '${item.key} not checked: $e');
      return;
    }
    // Still reconnecting to it, rather than paused or moved on.
    if (!gone || current?.key != item.key || !_liveWanted) return;
    DiagnosticLog.instance.warning('player', '${item.key} is gone');
    _stopReconnecting();
    _loadGeneration++;
    _unload();
    _failed = true;
    _gone = true;
    notifyListeners();
    await _engine.pause();
  }

  void _stopReconnecting() {
    _liveWanted = false;
    _liveTries = 0;
    _liveRetry?.cancel();
    _liveRetry = null;
    _liveStall?.cancel();
    _liveStall = null;
  }

  /// Keeps an eye on a live stream's state: one that plays has recovered,
  /// and one that opens or buffers for long has dropped without saying so.
  /// A stream that never opens never fails its load either: AVPlayer keeps
  /// asking for an HLS playlist's missing segments rather than giving up.
  void _watchLive(EngineState state) {
    final item = _loaded;
    if (item == null || !kinds.live(item)) return;
    if (state.playing && state.status == EngineStatus.ready) {
      _liveTries = 0;
    }
    final waiting =
        state.status == EngineStatus.buffering ||
        state.status == EngineStatus.loading;
    if (!waiting || !_liveWanted) {
      _liveStall?.cancel();
      _liveStall = null;
      return;
    }
    _liveStall ??= _createTimer(kLiveStall, () {
      _liveStall = null;
      if (_loaded?.key != item.key) return;
      _unload();
      if (!_liveDropped(item)) _failed = true;
      unawaited(_engine.pause());
      notifyListeners();
    });
  }

  static EngineSource _sourceOf(Playable item, int i, StreamSource source) {
    final file = item.files[i];
    return EngineSource(
      source.uri,
      headers: source.headers,
      start: file.start,
      end: file.end,
    );
  }

  Future<void> _startEngine(Playable item) async {
    if (kinds.live(item)) _liveWanted = true;
    if (!_playedOnce) {
      _playedOnce = true;
      await beforeFirstPlay?.call();
    }
    await _engine.play();
    _emit(PlayerEventKind.started, item, position.value);
  }

  void _onEngineState(EngineState state) {
    final before = _engineState;
    _engineState = state;
    if (!state.playing) _heard.pause();
    _watchLive(state);
    final loaded = _loaded;
    if (loaded != null &&
        kinds.live(loaded) &&
        state.status == EngineStatus.completed &&
        before.status != EngineStatus.completed) {
      // A broadcast doesn't end: its stream dropped.
      _unload();
      if (!_liveDropped(loaded)) _failed = true;
      notifyListeners();
      return;
    }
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
    final item = _loaded;
    if (item == null || _loadedKey != current?.key || _resolving) return;
    // A broadcast has no position of its own to follow.
    if (kinds.live(item)) return;
    final line = timeline;
    if (line == null) return;
    // Already into what was lined up, before the engine has said so.
    if (_engine.index >= line.fileCount) return;
    final file = _engine.index.clamp(0, line.fileCount - 1);
    final end = item.files[file].end;
    if (!_engine.clips && end != null && at >= end) {
      _stretchEnded(line, file);
      return;
    }
    final within = line.stretchPosition(file, at, clips: _engine.clips);
    final before = position.value;
    final whole = line.wholePosition(file, within);
    position.value = whole;
    if (_engineState.playing) _heard.sample(whole, _now(), speed: _speed);
    _onChapterTick(line, before, whole);
    if ((whole - _lastSaved).abs() >= const Duration(seconds: 10)) _save();
  }

  /// A file's stretch played out on an engine that plays whole files: on to
  /// the next file's stretch, or the item's end.
  void _stretchEnded(PlayableTimeline line, int file) {
    if (_completionHandled) return;
    if (file < line.fileCount - 1) {
      final next = file + 1;
      unawaited(_engine.seek(line.item.files[next].start, index: next));
      return;
    }
    final total = line.total;
    if (total != null) position.value = total;
    _heard.sample(position.value, _now(), speed: _speed);
    unawaited(Future.microtask(_onCompleted));
  }

  void _onChapterTick(PlayableTimeline line, Duration before, Duration now) {
    final chapter = line.chapterAt(now);
    final last = _lastChapter;
    _lastChapter = chapter;
    if (chapter == last) return;
    notifyListeners();
    // Played into the next chapter, rather than a seek landing there.
    final played =
        last != null &&
        chapter == last + 1 &&
        now >= before &&
        now - before < const Duration(seconds: 2);
    if (played && isPlaying && sleepTimer.takeChapterEnd()) {
      unawaited(_sleepAt(line.chapterStart(chapter!)));
    }
  }

  Future<void> _sleepAt(Duration boundary) async {
    await pause();
    await seek(boundary);
  }

  void _onDuration(Duration? total) {
    if (_loadedKey == null) return;
    final line = timeline;
    if (line == null || _engine.index >= line.fileCount) return;
    final file = _engine.index.clamp(0, line.fileCount - 1);
    if (line.learn(file, total, clipped: _engine.clips)) notifyListeners();
  }

  /// The engine played on into the item lined up after the one it had: that
  /// one is finished and the lined-up one is current, already playing.
  void _onAdvanced(void _) {
    final left = _loaded;
    final key = _linedUpKey;
    _linedUpKey = null;
    if (left == null || key == null) return;
    final at = _queue.items.indexWhere((e) => e.key == key);
    if (at < 0) {
      // It left the queue as playback reached it: on as if nothing had been
      // lined up.
      unawaited(Future.microtask(_onCompleted));
      return;
    }
    _emit(PlayerEventKind.completed, left, duration ?? position.value);
    _order.advancing(_queue);
    _queue.jumpTo(at);
    final item = _queue.current!;
    _loadedKey = item.key;
    _loaded = item;
    final line = _line = PlayableTimeline(item);
    line.learn(0, _engine.duration, clipped: _engine.clips);
    _completionHandled = false;
    _heard.reset();
    _lastChapter = null;
    _resetPosition();
    _emit(PlayerEventKind.started, item, Duration.zero);
    _changed();
  }

  void _onError(Object error) {
    DiagnosticLog.instance.warning('player', 'Playback error: $error');
    final item = _loaded;
    if (item != null && isPlaying && !_completionHandled) {
      _emit(PlayerEventKind.paused, item, position.value);
    }
    _unload();
    if (item == null || !_liveDropped(item)) _failed = true;
    notifyListeners();
  }

  Future<void> _onCompleted() async {
    final item = current;
    if (item == null || _completionHandled) return;
    _completionHandled = true;
    final total = duration;
    if (total != null && _heard.endedEarly(total)) {
      return _stopShort(item, _heard.furthestBefore(total));
    }
    _emit(PlayerEventKind.completed, item, duration ?? position.value);
    final to = _order.upcomingIndex(_queue);
    if (sleepTimer.takeEpisodeEnd() || to == null) {
      await _engine.pause();
      await _seekEngine(Duration.zero);
      position.value = Duration.zero;
      _lastChapter = timeline?.chapterAt(Duration.zero);
      _save();
      notifyListeners();
      return;
    }
    _order.advancing(_queue);
    _queue.jumpTo(to);
    await _open(autoplay: true, start: Duration.zero);
  }

  /// The stream said it ended without its end being heard — it dropped and
  /// jumped there. That isn't finishing the item, so it stops at [at], as
  /// far as the listening reached, and opens afresh on the next play.
  Future<void> _stopShort(Playable item, Duration at) async {
    DiagnosticLog.instance.warning(
      'player',
      '${item.key} jumped to its end; stopping at $at instead',
    );
    _loadGeneration++;
    _unload();
    await _engine.pause();
    position.value = at;
    _emit(PlayerEventKind.paused, item, at);
    _save();
    notifyListeners();
  }

  @override
  void dispose() {
    for (final s in _engineSubscriptions) {
      s.cancel();
    }
    _stopReconnecting();
    sleepTimer.dispose();
    position.dispose();
    buffered.dispose();
    _events.close();
    unawaited(localEngine.dispose());
    if (identical(_instance, this)) _instance = null;
    super.dispose();
  }
}
