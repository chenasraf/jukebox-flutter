import 'dart:async';

import 'package:just_audio/just_audio.dart' as ja;

import 'package:jukebox_core/models/podcast.dart';

/// Where the platform player is with what it was given.
enum EngineStatus { idle, loading, buffering, ready, completed }

class EngineState {
  final bool playing;
  final EngineStatus status;

  const EngineState({required this.playing, required this.status});

  static const idle = EngineState(playing: false, status: EngineStatus.idle);
}

/// The platform player, reduced to what the app asks of it, so the rest of
/// the player can be driven by a fake in tests.
abstract class AudioEngine {
  Stream<EngineState> get stateStream;
  Stream<Duration> get positionStream;
  Stream<Duration?> get durationStream;
  Stream<Duration> get bufferedStream;

  /// Failures to open or keep reading the stream.
  Stream<Object> get errorStream;

  Duration get position;
  Duration? get duration;
  Duration get buffered;

  /// Opens [uri], sending [headers] with every request including the range
  /// requests a seek makes, and answers once it is ready to play from [start].
  /// [episode] is what the stream holds, for an engine that plays it
  /// somewhere [uri] can't be read from and has to fetch its own.
  Future<void> load(
    Uri uri, {
    Map<String, String> headers = const {},
    Duration start = Duration.zero,
    PodcastEpisode? episode,
  });

  /// Starts playing. Returns once playback has started, not when it ends.
  Future<void> play();
  Future<void> pause();
  Future<void> seek(Duration position);

  /// Playback rate, the pitch kept as recorded.
  Future<void> setSpeed(double speed);

  /// The player's own level, from 0 to 1; the device's volume stays as is.
  Future<void> setVolume(double volume);
  Future<void> stop();
  Future<void> dispose();
}

/// [AudioEngine] over `just_audio`: ExoPlayer on Android, AVPlayer on iOS and
/// macOS, and libmpv on Windows and Linux through `just_audio_media_kit`.
class JustAudioEngine implements AudioEngine {
  JustAudioEngine()
    : _player = ja.AudioPlayer(
        // Headers go to the platform player itself rather than through a
        // loopback proxy in Dart: the platform then makes its own range
        // requests, which is what lets a seek far into a long episode land
        // at once, and nothing needs the Dart isolate to keep serving bytes
        // while the app sits in the background.
        useProxyForRequestHeaders: false,
      );

  final ja.AudioPlayer _player;

  @override
  Stream<EngineState> get stateStream => _player.playerStateStream.map(
    (s) => EngineState(playing: s.playing, status: _status(s.processingState)),
  );

  static EngineStatus _status(ja.ProcessingState state) => switch (state) {
    ja.ProcessingState.idle => EngineStatus.idle,
    ja.ProcessingState.loading => EngineStatus.loading,
    ja.ProcessingState.buffering => EngineStatus.buffering,
    ja.ProcessingState.ready => EngineStatus.ready,
    ja.ProcessingState.completed => EngineStatus.completed,
  };

  @override
  Stream<Duration> get positionStream => _player.createPositionStream(
    minPeriod: const Duration(milliseconds: 200),
    maxPeriod: const Duration(milliseconds: 250),
  );

  @override
  Stream<Duration?> get durationStream => _player.durationStream;

  @override
  Stream<Duration> get bufferedStream => _player.bufferedPositionStream;

  @override
  Stream<Object> get errorStream => _player.errorStream;

  @override
  Duration get position => _player.position;

  @override
  Duration? get duration => _player.duration;

  @override
  Duration get buffered => _player.bufferedPosition;

  @override
  Future<void> load(
    Uri uri, {
    Map<String, String> headers = const {},
    Duration start = Duration.zero,
    PodcastEpisode? episode,
  }) async {
    await _player.setAudioSource(
      ja.AudioSource.uri(uri, headers: headers),
      initialPosition: start,
    );
  }

  @override
  Future<void> play() {
    // just_audio's play() completes only once playback stops again.
    unawaited(_player.play());
    return Future.value();
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> seek(Duration position) => _player.seek(position);

  @override
  Future<void> setSpeed(double speed) => _player.setSpeed(speed);

  @override
  Future<void> setVolume(double volume) => _player.setVolume(volume);

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> dispose() => _player.dispose();
}
