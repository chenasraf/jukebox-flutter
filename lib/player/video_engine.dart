import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:media_kit/media_kit.dart' as mk;
import 'package:media_kit_video/media_kit_video.dart' as mkv;
import 'package:video_player/video_player.dart' as vp;

import 'package:jukebox_core/utils/platform_info.dart';

import 'package:jukebox/player/audio_engine.dart';
import 'package:jukebox/player/playable.dart';

/// The picture of the video playing, and its shape.
abstract class VideoView {
  /// Width over height, once the video says; 16:9 until then.
  double get aspectRatio;

  Widget build(BuildContext context);
}

/// Where the video playing on this device is drawn from: null while nothing
/// plays as a video here. One for the app, set by the engine playing it.
class VideoOutput extends ValueNotifier<VideoView?> {
  VideoOutput() : super(null);

  static final VideoOutput instance = VideoOutput();
}

/// How long a player put away is kept before it is disposed of, for the
/// picture still showing it to be taken down first.
const _letGo = Duration(milliseconds: 500);

/// An [AudioEngine] that also draws what it plays into a [VideoOutput].
abstract class VideoEngine implements AudioEngine {
  VideoOutput get output;
}

/// Plays the items of one kind on one engine and everything else on another:
/// videos on a [VideoEngine], audio on the audio engine. The player sees one
/// engine; the one not in use is stopped.
class RoutingEngine implements AudioEngine {
  RoutingEngine({
    required this.audio,
    required this.video,
    bool Function(Playable? item)? playsAsVideo,
  }) : _isVideo = playsAsVideo ?? ((item) => item?.kind == PlayableKind.video) {
    _listen(audio);
    _listen(video);
  }

  final AudioEngine audio;
  final AudioEngine video;
  final bool Function(Playable? item) _isVideo;

  late AudioEngine _active = audio;

  /// The engine playing now.
  AudioEngine get active => _active;

  final _state = StreamController<EngineState>.broadcast(sync: true);
  final _position = StreamController<Duration>.broadcast(sync: true);
  final _duration = StreamController<Duration?>.broadcast(sync: true);
  final _buffered = StreamController<Duration>.broadcast(sync: true);
  final _errors = StreamController<Object>.broadcast(sync: true);
  final _advanced = StreamController<void>.broadcast(sync: true);
  final List<StreamSubscription<Object?>> _subscriptions = [];

  void _listen(AudioEngine engine) {
    void forward<T>(Stream<T> from, StreamController<T> to) =>
        _subscriptions.add(
          from.listen((value) {
            if (identical(_active, engine) && !to.isClosed) to.add(value);
          }),
        );
    forward(engine.stateStream, _state);
    forward(engine.positionStream, _position);
    forward(engine.durationStream, _duration);
    forward(engine.bufferedStream, _buffered);
    forward(engine.errorStream, _errors);
    forward(engine.advancedStream, _advanced);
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
  Stream<void> get advancedStream => _advanced.stream;

  // The player works out where an item starts before it says which item it
  // is; videos are never clipped, so the audio engine's answer serves both.
  @override
  bool get clips => audio.clips;

  @override
  int get index => _active.index;
  @override
  Duration get position => _active.position;
  @override
  Duration? get duration => _active.duration;
  @override
  Duration get buffered => _active.buffered;

  @override
  Future<void> load(
    List<EngineSource> sources, {
    int index = 0,
    Duration start = Duration.zero,
    Playable? item,
  }) async {
    final next = _isVideo(item) ? video : audio;
    if (!identical(next, _active)) {
      final previous = _active;
      _active = next;
      await previous.stop();
    }
    await next.load(sources, index: index, start: start, item: item);
  }

  @override
  Future<void> lineUp(List<EngineSource>? sources) => _active.lineUp(sources);

  @override
  Future<void> play() => _active.play();
  @override
  Future<void> pause() => _active.pause();
  @override
  Future<void> seek(Duration position, {int? index}) =>
      _active.seek(position, index: index);
  @override
  Future<void> setSpeed(double speed) => _active.setSpeed(speed);
  @override
  Future<void> setVolume(double volume) => _active.setVolume(volume);
  @override
  Future<void> stop() => _active.stop();

  @override
  Future<void> dispose() async {
    for (final s in _subscriptions) {
      await s.cancel();
    }
    await audio.dispose();
    await video.dispose();
    for (final c in [_state, _position, _duration, _buffered, _errors]) {
      await c.close();
    }
    await _advanced.close();
  }
}

/// The video engine for this platform: AVPlayer on iOS and macOS and
/// ExoPlayer on Android through `video_player`, which keeps the system's
/// own decoding and picture-in-picture paths; libmpv on Windows and Linux
/// through `media_kit`, as audio plays there.
VideoEngine platformVideoEngine() =>
    PlatformInfo.isWindows || PlatformInfo.isLinux
    ? MediaKitVideoEngine()
    : NativeVideoEngine();

class _ControllerView implements VideoView {
  _ControllerView(this.controller);

  final vp.VideoPlayerController controller;

  @override
  double get aspectRatio {
    final ratio = controller.value.aspectRatio;
    return ratio.isFinite && ratio > 0 ? ratio : 16 / 9;
  }

  @override
  Widget build(BuildContext context) => vp.VideoPlayer(controller);
}

/// [VideoEngine] over `video_player`.
class NativeVideoEngine implements VideoEngine {
  NativeVideoEngine({VideoOutput? output})
    : output = output ?? VideoOutput.instance;

  @override
  final VideoOutput output;

  vp.VideoPlayerController? _controller;
  EngineState _reported = EngineState.idle;
  Duration? _reportedDuration;
  Object? _reportedError;
  Timer? _ticker;

  final _state = StreamController<EngineState>.broadcast();
  final _position = StreamController<Duration>.broadcast();
  final _duration = StreamController<Duration?>.broadcast();
  final _buffered = StreamController<Duration>.broadcast();
  final _errors = StreamController<Object>.broadcast();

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
  Stream<void> get advancedStream => const Stream.empty();

  @override
  bool get clips => false;
  @override
  int get index => 0;
  @override
  Duration get position => _controller?.value.position ?? Duration.zero;
  @override
  Duration? get duration => _controller?.value.duration;
  @override
  Duration get buffered => _bufferedOf(_controller?.value);

  static Duration _bufferedOf(vp.VideoPlayerValue? value) {
    final ranges = value?.buffered ?? const [];
    return ranges.isEmpty ? Duration.zero : ranges.last.end;
  }

  void _emit(EngineState state) {
    if (state.playing == _reported.playing &&
        state.status == _reported.status) {
      return;
    }
    _reported = state;
    if (!_state.isClosed) _state.add(state);
  }

  void _onValue() {
    final controller = _controller;
    if (controller == null) return;
    final value = controller.value;
    if (value.hasError) {
      final error = value.errorDescription ?? 'Video failed';
      if (error != _reportedError) {
        _reportedError = error;
        if (!_errors.isClosed) _errors.add(error);
      }
      return;
    }
    final total = value.duration;
    if (total > Duration.zero && total != _reportedDuration) {
      _reportedDuration = total;
      _duration.add(total);
    }
    _buffered.add(_bufferedOf(value));
    final status = !value.isInitialized
        ? EngineStatus.loading
        : value.isCompleted
        ? EngineStatus.completed
        : value.isBuffering
        ? EngineStatus.buffering
        : EngineStatus.ready;
    _emit(
      EngineState(
        playing: value.isPlaying && status != EngineStatus.completed,
        status: status,
      ),
    );
  }

  Future<void> _release() async {
    _ticker?.cancel();
    _ticker = null;
    final old = _controller;
    _controller = null;
    output.value = null;
    if (old == null) return;
    old.removeListener(_onValue);
    await old.pause();
    // The picture showing it lets go of it on the next frame.
    unawaited(Future.delayed(_letGo, old.dispose));
  }

  @override
  Future<void> load(
    List<EngineSource> sources, {
    int index = 0,
    Duration start = Duration.zero,
    Playable? item,
  }) async {
    await _release();
    _reportedDuration = null;
    _reportedError = null;
    final source = sources[index.clamp(0, sources.length - 1)];
    final controller = vp.VideoPlayerController.networkUrl(
      source.uri,
      httpHeaders: source.headers,
      // Leaving the app goes on into picture-in-picture where there is
      // one, and as sound alone where there isn't.
      videoPlayerOptions: vp.VideoPlayerOptions(allowBackgroundPlayback: true),
    );
    _controller = controller;
    _emit(const EngineState(playing: false, status: EngineStatus.loading));
    controller.addListener(_onValue);
    await controller.initialize();
    if (!identical(_controller, controller)) return;
    if (start > Duration.zero) await controller.seekTo(start);
    output.value = _ControllerView(controller);
    // video_player says where it is only twice a second; the seek bar and
    // subtitles want it oftener.
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) {
      final c = _controller;
      if (c == null || !c.value.isPlaying || _position.isClosed) return;
      unawaited(
        c.position.then((at) {
          if (at != null && identical(c, _controller)) _position.add(at);
        }),
      );
    });
    _onValue();
    _position.add(controller.value.position);
  }

  @override
  Future<void> lineUp(List<EngineSource>? sources) async {}

  @override
  Future<void> play() async {
    final controller = _controller;
    if (controller == null) return;
    if (controller.value.isCompleted) await controller.seekTo(Duration.zero);
    await controller.play();
  }

  @override
  Future<void> pause() async => _controller?.pause();

  @override
  Future<void> seek(Duration position, {int? index}) async {
    final controller = _controller;
    if (controller == null) return;
    await controller.seekTo(position);
    _position.add(position);
  }

  @override
  Future<void> setSpeed(double speed) async =>
      _controller?.setPlaybackSpeed(speed);

  @override
  Future<void> setVolume(double volume) async => _controller?.setVolume(volume);

  @override
  Future<void> stop() async {
    await _release();
    _emit(EngineState.idle);
  }

  @override
  Future<void> dispose() async {
    await _release();
    for (final c in [_state, _position, _duration, _buffered, _errors]) {
      await c.close();
    }
  }
}

class _MediaKitView implements VideoView {
  _MediaKitView(this.controller, this.ratio);

  final mkv.VideoController controller;
  final double ratio;

  @override
  double get aspectRatio => ratio;

  @override
  Widget build(BuildContext context) =>
      mkv.Video(controller: controller, controls: mkv.NoVideoControls);
}

/// [VideoEngine] over `media_kit`, for Windows and Linux.
class MediaKitVideoEngine implements VideoEngine {
  MediaKitVideoEngine({VideoOutput? output})
    : output = output ?? VideoOutput.instance;

  @override
  final VideoOutput output;

  mk.Player? _player;
  final List<StreamSubscription<Object?>> _subscriptions = [];
  bool _playing = false;
  bool _buffering = false;
  bool _completed = false;
  bool _loading = false;
  EngineState _reported = EngineState.idle;

  final _state = StreamController<EngineState>.broadcast();
  final _position = StreamController<Duration>.broadcast();
  final _duration = StreamController<Duration?>.broadcast();
  final _buffered = StreamController<Duration>.broadcast();
  final _errors = StreamController<Object>.broadcast();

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
  Stream<void> get advancedStream => const Stream.empty();

  @override
  bool get clips => false;
  @override
  int get index => 0;
  @override
  Duration get position => _player?.state.position ?? Duration.zero;
  @override
  Duration? get duration => _player?.state.duration;
  @override
  Duration get buffered => _player?.state.buffer ?? Duration.zero;

  void _report() {
    final status = _loading
        ? EngineStatus.loading
        : _completed
        ? EngineStatus.completed
        : _buffering
        ? EngineStatus.buffering
        : _player == null
        ? EngineStatus.idle
        : EngineStatus.ready;
    final state = EngineState(playing: _playing && !_completed, status: status);
    if (state.playing == _reported.playing &&
        state.status == _reported.status) {
      return;
    }
    _reported = state;
    if (!_state.isClosed) _state.add(state);
  }

  Future<void> _release() async {
    for (final s in _subscriptions) {
      await s.cancel();
    }
    _subscriptions.clear();
    output.value = null;
    final player = _player;
    _player = null;
    if (player == null) return;
    await player.pause();
    unawaited(Future.delayed(_letGo, player.dispose));
  }

  @override
  Future<void> load(
    List<EngineSource> sources, {
    int index = 0,
    Duration start = Duration.zero,
    Playable? item,
  }) async {
    await _release();
    final source = sources[index.clamp(0, sources.length - 1)];
    final player = mk.Player();
    final video = mkv.VideoController(player);
    _player = player;
    _playing = false;
    _buffering = false;
    _completed = false;
    _loading = true;
    _report();
    _subscriptions.addAll([
      player.stream.playing.listen((p) {
        _playing = p;
        _report();
      }),
      player.stream.buffering.listen((b) {
        _buffering = b;
        _report();
      }),
      player.stream.completed.listen((c) {
        _completed = c;
        _report();
      }),
      player.stream.position.listen(_position.add),
      player.stream.duration.listen(_duration.add),
      player.stream.buffer.listen(_buffered.add),
      player.stream.error.listen(_errors.add),
      player.stream.videoParams.listen((params) {
        final w = params.dw ?? params.w;
        final h = params.dh ?? params.h;
        if (w != null && h != null && w > 0 && h > 0) {
          output.value = _MediaKitView(video, w / h);
        }
      }),
    ]);
    await player.open(
      mk.Media(
        source.uri.toString(),
        httpHeaders: source.headers,
        start: start,
      ),
      play: false,
    );
    if (!identical(_player, player)) return;
    _loading = false;
    output.value ??= _MediaKitView(video, 16 / 9);
    _report();
  }

  @override
  Future<void> lineUp(List<EngineSource>? sources) async {}

  @override
  Future<void> play() async {
    final player = _player;
    if (player == null) return;
    if (_completed) await player.seek(Duration.zero);
    await player.play();
  }

  @override
  Future<void> pause() async => _player?.pause();

  @override
  Future<void> seek(Duration position, {int? index}) async =>
      _player?.seek(position);

  @override
  Future<void> setSpeed(double speed) async => _player?.setRate(speed);

  @override
  Future<void> setVolume(double volume) async =>
      _player?.setVolume(volume * 100);

  @override
  Future<void> stop() async {
    await _release();
    _loading = false;
    _playing = false;
    _report();
  }

  @override
  Future<void> dispose() async {
    await _release();
    for (final c in [_state, _position, _duration, _buffered, _errors]) {
      await c.close();
    }
  }
}
