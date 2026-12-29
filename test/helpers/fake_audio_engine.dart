import 'dart:async';

import 'package:jukebox/player/audio_engine.dart';
import 'package:jukebox_core/models/podcast.dart';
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
}

/// An [AudioEngine] that plays nothing: it records what it was asked and
/// reports whatever state a test pushes through it.
class FakeAudioEngine implements AudioEngine {
  final _state = StreamController<EngineState>.broadcast(sync: true);
  final _position = StreamController<Duration>.broadcast(sync: true);
  final _duration = StreamController<Duration?>.broadcast(sync: true);
  final _buffered = StreamController<Duration>.broadcast(sync: true);
  final _errors = StreamController<Object>.broadcast(sync: true);

  final loads = <({Uri uri, Map<String, String> headers, Duration start})>[];
  final seeks = <Duration>[];
  final speeds = <double>[];
  final volumes = <double>[];
  int plays = 0;
  int pauses = 0;
  int stops = 0;

  /// Thrown from the next [load], once.
  Object? failNextLoad;

  /// Reported as the stream's length on every load.
  Duration? loadedDuration = const Duration(minutes: 60);

  bool _playing = false;
  EngineStatus _status = EngineStatus.idle;
  Duration _at = Duration.zero;
  Duration? _total;

  void emit({bool? playing, EngineStatus? status}) {
    _playing = playing ?? _playing;
    _status = status ?? _status;
    _state.add(EngineState(playing: _playing, status: _status));
  }

  void emitPosition(Duration at) {
    _at = at;
    _position.add(at);
  }

  /// Plays the stream through to its end.
  void finish() => emit(playing: true, status: EngineStatus.completed);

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

  @override
  Future<void> load(
    Uri uri, {
    Map<String, String> headers = const {},
    Duration start = Duration.zero,
    PodcastEpisode? episode,
  }) async {
    loads.add((uri: uri, headers: headers, start: start));
    final failure = failNextLoad;
    if (failure != null) {
      failNextLoad = null;
      throw failure;
    }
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
  Future<void> seek(Duration position) async {
    seeks.add(position);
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
  }
}
