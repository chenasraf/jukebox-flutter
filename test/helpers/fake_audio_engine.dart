import 'dart:async';

import 'package:jukebox/player/audio_engine.dart';
import 'package:jukebox/player/playable.dart';
import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/podcast_kind.dart';
import 'package:jukebox_core/services/cache_store.dart';

/// A [CacheStore] held in memory, so a widget test has no debounced write
/// left pending when it ends.
class MemoryCacheStore extends CacheStore {
  MemoryCacheStore() : super('memory_cache_store.json');

  final _values = <String, dynamic>{};

  @override
  T? get<T>(String key) => _values[key] as T?;

  @override
  void set<T>(String key, T? value) => _values[key] = value;

  @override
  Map<String, dynamic>? getObject(String key) {
    final v = _values[key];
    return v is Map<String, dynamic> ? v : null;
  }

  @override
  List<T>? getList<T>(String key, T Function(Map<String, dynamic>) fromJson) {
    final v = _values[key];
    if (v is! List) return null;
    return [for (final e in v) fromJson(e as Map<String, dynamic>)];
  }

  @override
  void setList<T>(
    String key,
    List<T> items,
    Map<String, dynamic> Function(T) toJson,
  ) => _values[key] = [for (final i in items) toJson(i)];
}

/// The player's kinds with podcasts streamed from wherever [locate] says.
PlayableKinds podcastKinds(EpisodeStream locate, {PodcastKind? podcasts}) =>
    PlayableKinds([podcasts ?? PodcastKind(stream: locate)]);

/// The episode ids of [items], in order.
List<int> episodeIds(List<Playable> items) => [
  for (final item in items) ?episodeOf(item)?.id,
];

typedef FakeLoad = ({
  Uri uri,
  Map<String, String> headers,
  Duration start,
  int index,
  List<EngineSource> sources,
});

/// An [AudioEngine] that plays nothing: it records what it was asked and
/// reports whatever state a test pushes through it.
class FakeAudioEngine implements AudioEngine {
  FakeAudioEngine({this.clips = true});

  final _state = StreamController<EngineState>.broadcast(sync: true);
  final _position = StreamController<Duration>.broadcast(sync: true);
  final _duration = StreamController<Duration?>.broadcast(sync: true);
  final _buffered = StreamController<Duration>.broadcast(sync: true);
  final _errors = StreamController<Object>.broadcast(sync: true);
  final _advanced = StreamController<void>.broadcast(sync: true);

  @override
  final bool clips;

  /// What each [lineUp] was given, null for taking back what was lined up.
  final lineUps = <List<EngineSource>?>[];

  /// What is lined up to play after the loaded sources now.
  List<EngineSource>? linedUp;

  /// What each load was given; `uri` and `headers` are the file it opened at.
  final loads = <FakeLoad>[];
  final seeks = <Duration>[];

  /// The file index each seek named, or null for the file it was in.
  final seekIndexes = <int?>[];
  final speeds = <double>[];
  final volumes = <double>[];
  int plays = 0;
  int pauses = 0;
  int stops = 0;

  /// Thrown from the next [load], once.
  Object? failNextLoad;

  /// When set, the next [load] reports loading and waits on it, as a stream
  /// that never opens does.
  Completer<void>? holdNextLoad;

  /// Reported as the opened file's length on every load.
  Duration? loadedDuration = const Duration(minutes: 60);

  bool _playing = false;
  EngineStatus _status = EngineStatus.idle;
  Duration _at = Duration.zero;
  Duration? _total;
  int _index = 0;

  void emit({bool? playing, EngineStatus? status}) {
    _playing = playing ?? _playing;
    _status = status ?? _status;
    _state.add(EngineState(playing: _playing, status: _status));
  }

  /// Reports [at] within the file at [index], or the file it is in.
  void emitPosition(Duration at, {int? index}) {
    if (index != null) _index = index;
    _at = at;
    _position.add(at);
  }

  /// Moves on to the file at [index], as a playlist does at a file's end,
  /// reporting its length.
  void enterFile(int index, {Duration? length}) {
    _index = index;
    _total = length;
    _duration.add(length);
    emitPosition(Duration.zero);
  }

  /// Plays the stream through to its end.
  void finish() => emit(playing: true, status: EngineStatus.completed);

  /// Fails reading the stream, as a dropped connection does.
  void fail(Object error) => _errors.add(error);

  /// Plays on from the loaded sources into what was lined up, as a gapless
  /// playlist does, reporting the new file's length.
  void advance({Duration? length}) {
    if (linedUp == null) throw StateError('Nothing lined up');
    linedUp = null;
    _index = 0;
    _at = Duration.zero;
    _total = length ?? loadedDuration;
    _advanced.add(null);
    _duration.add(_total);
  }

  @override
  Stream<void> get advancedStream => _advanced.stream;

  @override
  Future<void> lineUp(List<EngineSource>? sources) async {
    lineUps.add(sources);
    linedUp = sources;
  }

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
  int get index => _index;
  @override
  Duration get position => _at;
  @override
  Duration? get duration => _total;
  @override
  Duration get buffered => Duration.zero;

  @override
  Future<void> load(
    List<EngineSource> sources, {
    int index = 0,
    Duration start = Duration.zero,
    Playable? item,
  }) async {
    final opened = sources[index];
    loads.add((
      uri: opened.uri,
      headers: opened.headers,
      start: start,
      index: index,
      sources: sources,
    ));
    final hold = holdNextLoad;
    if (hold != null) {
      holdNextLoad = null;
      emit(playing: false, status: EngineStatus.loading);
      await hold.future;
    }
    final failure = failNextLoad;
    if (failure != null) {
      failNextLoad = null;
      throw failure;
    }
    linedUp = null;
    _index = index;
    _at = start;
    _total = loadedDuration;
    _duration.add(_total);
    emit(playing: false, status: EngineStatus.ready);
  }

  @override
  Future<void> play() async {
    plays++;
    emit(playing: true, status: EngineStatus.ready);
  }

  @override
  Future<void> pause() async {
    pauses++;
    emit(playing: false);
  }

  @override
  Future<void> seek(Duration position, {int? index}) async {
    seeks.add(position);
    seekIndexes.add(index);
    if (index != null) _index = index;
    _at = position;
    if (_status == EngineStatus.completed) emit(status: EngineStatus.ready);
  }

  @override
  Future<void> setSpeed(double speed) async => speeds.add(speed);

  @override
  Future<void> setVolume(double volume) async => volumes.add(volume);

  @override
  Future<void> stop() async {
    stops++;
    emit(playing: false, status: EngineStatus.idle);
  }

  @override
  Future<void> dispose() async {
    await _state.close();
    await _position.close();
    await _duration.close();
    await _buffered.close();
    await _errors.close();
    await _advanced.close();
  }
}
