import 'dart:async';

import 'package:just_audio/just_audio.dart' as ja;

import 'package:jukebox_core/utils/platform_info.dart';

import 'package:jukebox/player/playable.dart';

/// Where the platform player is with what it was given.
enum EngineStatus { idle, loading, buffering, ready, completed }

class EngineState {
  final bool playing;
  final EngineStatus status;

  const EngineState({required this.playing, required this.status});

  static const idle = EngineState(playing: false, status: EngineStatus.idle);
}

/// One file for the engine to play, with the stretch of it that plays.
class EngineSource {
  final Uri uri;

  /// Sent with every request, including the range requests a seek makes.
  final Map<String, String> headers;

  /// The stretch of the file that plays, for an engine that
  /// [AudioEngine.clips].
  final Duration start;
  final Duration? end;

  const EngineSource(
    this.uri, {
    this.headers = const {},
    this.start = Duration.zero,
    this.end,
  });

  bool get clipped => start > Duration.zero || end != null;
}

/// The platform player, reduced to what the app asks of it, so the rest of
/// the player can be driven by a fake in tests.
///
/// It plays a list of files one after another as one, and speaks of where it
/// is as the file it is in ([index]) and the position within that file.
abstract class AudioEngine {
  Stream<EngineState> get stateStream;

  /// Within the file at [index].
  Stream<Duration> get positionStream;

  /// The length of the file at [index].
  Stream<Duration?> get durationStream;
  Stream<Duration> get bufferedStream;

  /// Failures to open or keep reading the stream.
  Stream<Object> get errorStream;

  /// Whether it plays only each source's start-to-end stretch itself, its
  /// positions and lengths then counted within that stretch. An engine that
  /// doesn't plays whole files, and the player keeps to the stretch.
  bool get clips;

  /// The file it is in.
  int get index;
  Duration get position;
  Duration? get duration;
  Duration get buffered;

  /// Opens [sources] and answers once ready to play from [start] within the
  /// one at [index]; it reports completed once the last has played to its
  /// end. [item] is what the sources hold, for an engine that plays it
  /// somewhere the sources can't be read from and has to fetch its own.
  Future<void> load(
    List<EngineSource> sources, {
    int index = 0,
    Duration start = Duration.zero,
    Playable? item,
  });

  /// Lines [sources] up to play straight after the loaded ones with no gap
  /// between, in place of whatever was lined up before; null lines nothing
  /// up. Once playback runs into them they are the loaded sources, [index]
  /// counts within them, and [advancedStream] says so. An engine that can't
  /// play them back to back ignores them and reports completed as before.
  Future<void> lineUp(List<EngineSource>? sources);

  /// Playback moved on into the sources [lineUp] gave.
  Stream<void> get advancedStream;

  /// Starts playing. Returns once playback has started, not when it ends.
  Future<void> play();
  Future<void> pause();

  /// Moves to [position] within the file at [index], or within the file it
  /// is in when null.
  Future<void> seek(Duration position, {int? index});

  /// Playback rate, the pitch kept as recorded.
  Future<void> setSpeed(double speed);

  /// The player's own level, from 0 to 1; the device's volume stays as is.
  Future<void> setVolume(double volume);
  Future<void> stop();
  Future<void> dispose();
}

/// [AudioEngine] over `just_audio`: ExoPlayer on Android, AVPlayer on iOS and
/// macOS, and libmpv on Windows and Linux through `just_audio_media_kit`.
/// Several files play as one gapless playlist, and what is lined up next
/// joins the end of it.
class JustAudioEngine implements AudioEngine {
  JustAudioEngine({bool? clips})
    // just_audio_media_kit opens a clipped source without its headers, so a
    // signed-in stream would be refused there; the player keeps to the
    // stretch instead.
    : clips = clips ?? !(PlatformInfo.isWindows || PlatformInfo.isLinux),
      _player = ja.AudioPlayer(
        // Headers go to the platform player itself rather than through a
        // loopback proxy in Dart: the platform then makes its own range
        // requests, which is what lets a seek far into a long episode land
        // at once, and nothing needs the Dart isolate to keep serving bytes
        // while the app sits in the background.
        useProxyForRequestHeaders: false,
      ) {
    _player.currentIndexStream.listen(_onIndex);
  }

  final ja.AudioPlayer _player;

  // The playlist holds what has played before the loaded sources, the loaded
  // sources, then what is lined up. Played entries are left in place, since
  // taking out entries before the one playing can upset AVQueuePlayer.
  int _offset = 0;
  int _count = 0;
  int _linedUp = 0;

  /// Bumped by every load, so a line-up overtaken by one leaves it alone.
  int _generation = 0;
  Future<void> _lining = Future.value();
  final _advanced = StreamController<void>.broadcast();

  void _onIndex(int? raw) {
    if (raw == null || _linedUp == 0) return;
    final next = _offset + _count;
    if (raw < next || raw >= next + _linedUp) return;
    _offset = next;
    _count = _linedUp;
    _linedUp = 0;
    _advanced.add(null);
  }

  @override
  Stream<void> get advancedStream => _advanced.stream;

  @override
  final bool clips;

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
  int get index => (_player.currentIndex ?? 0) - _offset;

  @override
  Duration get position => _player.position;

  @override
  Duration? get duration => _player.duration;

  @override
  Duration get buffered => _player.bufferedPosition;

  ja.AudioSource _source(EngineSource source) {
    final file = ja.AudioSource.uri(source.uri, headers: source.headers);
    if (!clips || !source.clipped) return file;
    return ja.ClippingAudioSource(
      child: file,
      start: source.start,
      end: source.end,
    );
  }

  @override
  Future<void> load(
    List<EngineSource> sources, {
    int index = 0,
    Duration start = Duration.zero,
    Playable? item,
  }) async {
    _generation++;
    _offset = 0;
    _count = sources.length;
    _linedUp = 0;
    if (sources.length == 1) {
      await _player.setAudioSource(
        _source(sources.single),
        initialPosition: start,
      );
      return;
    }
    await _player.setAudioSources(
      [for (final s in sources) _source(s)],
      initialIndex: index,
      initialPosition: start,
    );
  }

  @override
  Future<void> lineUp(List<EngineSource>? sources) {
    final generation = _generation;
    // One at a time, each working from where the one before left the
    // playlist.
    return _lining = _lining
        .then((_) async {
          if (generation != _generation) return;
          final at = _offset + _count;
          if (_linedUp > 0) {
            final end = at + _linedUp;
            _linedUp = 0;
            await _player.removeAudioSourceRange(at, end);
          }
          if (sources == null || sources.isEmpty) return;
          if (generation != _generation) return;
          _linedUp = sources.length;
          await _player.addAudioSources([for (final s in sources) _source(s)]);
        })
        .catchError((Object _) {});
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
  Future<void> seek(Duration position, {int? index}) =>
      _player.seek(position, index: index == null ? null : index + _offset);

  @override
  Future<void> setSpeed(double speed) => _player.setSpeed(speed);

  @override
  Future<void> setVolume(double volume) => _player.setVolume(volume);

  @override
  Future<void> stop() => _player.stop();

  @override
  Future<void> dispose() async {
    await _advanced.close();
    await _player.dispose();
  }
}
