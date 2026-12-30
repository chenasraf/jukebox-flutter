import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';

import 'package:jukebox/player/audio_engine.dart';
import 'package:jukebox/player/playable.dart';
import 'package:jukebox/player/video_engine.dart';
import 'package:jukebox/player/youtube_kind.dart';

/// What YouTube's IFrame Player API reports, as its `onStateChange` numbers
/// them.
abstract final class YouTubeState {
  static const unstarted = -1;
  static const ended = 0;
  static const playing = 1;
  static const paused = 2;
  static const buffering = 3;
  static const cued = 5;
}

enum YouTubeSignalKind { ready, state, time, error }

/// One message from the page that hosts YouTube's player.
class YouTubeSignal {
  final YouTubeSignalKind kind;

  /// For [YouTubeSignalKind.state], one of [YouTubeState].
  final int? state;

  /// Where the video is, and its length, with every message that carries
  /// them.
  final Duration? at;
  final Duration? duration;

  /// The share of the video loaded, from 0 to 1.
  final double? loaded;

  /// For [YouTubeSignalKind.error], the player's error code.
  final int? error;

  const YouTubeSignal(
    this.kind, {
    this.state,
    this.at,
    this.duration,
    this.loaded,
    this.error,
  });

  /// Reads a message the page posted: `{"event": "state", "state": 1,
  /// "time": 12.3, "duration": 600, "loaded": 0.2}`. Null for one it can't
  /// read.
  static YouTubeSignal? fromJson(Object? json) {
    if (json is! Map) return null;
    final kind = switch (json['event']) {
      'ready' => YouTubeSignalKind.ready,
      'state' => YouTubeSignalKind.state,
      'time' => YouTubeSignalKind.time,
      'error' => YouTubeSignalKind.error,
      _ => null,
    };
    if (kind == null) return null;
    Duration? seconds(Object? value) => value is num && value >= 0
        ? Duration(milliseconds: (value * 1000).round())
        : null;
    final loaded = json['loaded'];
    final state = json['state'];
    final error = json['code'];
    return YouTubeSignal(
      kind,
      state: state is num ? state.toInt() : null,
      at: seconds(json['time']),
      duration: seconds(json['duration']),
      loaded: loaded is num ? loaded.toDouble() : null,
      error: error is num ? error.toInt() : null,
    );
  }
}

/// YouTube's player in a page, reduced to the calls the engine makes and the
/// messages it hears back, so the engine can be driven by a fake in tests.
abstract class YouTubeBridge {
  Stream<YouTubeSignal> get signals;

  /// Opens [videoId] at [start], playing at once when [play], in place of
  /// whatever video it had.
  Future<void> open(String videoId, {required Duration start, bool play});

  Future<void> play();
  Future<void> pause();
  Future<void> seek(Duration to);

  /// From 0 to 1.
  Future<void> setVolume(double volume);

  /// The page itself, where YouTube's player shows.
  Widget build(BuildContext context);

  Future<void> dispose();
}

/// What the viewer is told when YouTube's player can't play a video, by its
/// error code, as the web says it.
String youTubeErrorText(int? code) => switch (code) {
  2 => m.youtube.errorInvalid,
  5 => m.youtube.errorPlayer,
  100 => m.youtube.errorGone,
  101 || 150 => m.youtube.errorEmbedding,
  _ => m.youtube.errorOther,
};

/// A failure YouTube's player reported.
class YouTubeError implements Exception {
  final int? code;

  const YouTubeError(this.code);

  String get message => youTubeErrorText(code);

  @override
  String toString() => 'YouTubeError($code)';
}

/// The places on screen that can show YouTube's player: Now Playing, the
/// side panel, fullscreen, a picture-in-picture window, the corner player.
/// A page can show in one place at a time, so it shows in the one of highest
/// [YouTubePlacePriority] that is in the tree, the latest to appear among
/// equals, the others standing by until it goes. Fullscreen and a
/// picture-in-picture window rank above the rest because the app's own
/// layout can bring a place in beneath them: a phone turned on its side for
/// fullscreen lays the app out wide, which brings in the side panel.
///
/// Listeners hear of a change in the front place at once, in the same frame
/// the places came or went: the page's one platform view can only move from
/// the old place to the new within a single frame. One that would hear of it
/// in the middle of laying out another part of the tree hears of it once the
/// frame is over, since nothing else may be marked for layout then.
class YouTubeSlots extends ChangeNotifier {
  final List<Object> _slots = [];
  final Set<Object> _away = {};
  final Map<Object, int> _priority = {};
  bool _telling = false;
  bool _disposed = false;

  Object? get _front {
    Object? front;
    var best = 0;
    for (var i = _slots.length - 1; i >= 0; i--) {
      final slot = _slots[i];
      if (_away.contains(slot)) continue;
      final priority = _priority[slot] ?? 0;
      if (front == null || priority > best) {
        front = slot;
        best = priority;
      }
    }
    return front;
  }

  void add(Object slot, {int priority = 0}) {
    final was = _front;
    _away.remove(slot);
    _priority[slot] = priority;
    _slots
      ..remove(slot)
      ..add(slot);
    _changed(was);
  }

  void remove(Object slot) {
    final was = _front;
    _away.remove(slot);
    _priority.remove(slot);
    if (_slots.remove(slot)) _changed(was);
  }

  /// Sets [slot] aside while it is out of the tree, or brings it back, in
  /// the place it had: a place moved to another spot in the tree is out of
  /// it for a moment.
  void setAway(Object slot, bool away) {
    if (!_slots.contains(slot)) return;
    final was = _front;
    if (away) {
      _away.add(slot);
    } else {
      _away.remove(slot);
    }
    _changed(was);
  }

  void _changed(Object? was) {
    if (identical(was, _front) || _disposed) return;
    if (RenderObject.debugActiveLayout == null) {
      notifyListeners();
      return;
    }
    if (_telling) return;
    _telling = true;
    scheduleMicrotask(() {
      _telling = false;
      if (!_disposed) notifyListeners();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  bool isFront(Object slot) => identical(_front, slot);

  bool get isEmpty => _slots.isEmpty;
}

/// Plays YouTube videos in YouTube's official embedded player, one page
/// kept for every video so the player isn't made again each time.
///
/// The page is made the first time a video is played rather than when one is
/// merely put back in the player, as the web does; until then the video's
/// thumbnail stands in.
class YouTubeEngine extends ChangeNotifier implements VideoEngine {
  YouTubeEngine({
    required YouTubeBridge Function() bridge,
    VideoOutput? output,
    YouTubeSlots? slots,
  }) : _makeBridge = bridge,
       output = output ?? VideoOutput.instance,
       slots = slots ?? YouTubeSlots();

  final YouTubeBridge Function() _makeBridge;

  @override
  final VideoOutput output;

  final YouTubeSlots slots;

  /// Asks the player to play, for the play button over a video never
  /// started: the page that plays it is made by that play.
  VoidCallback? onPlayRequest;

  YouTubeBridge? _bridge;
  StreamSubscription<YouTubeSignal>? _signals;

  /// The page, once one has been made.
  YouTubeBridge? get bridge => _bridge;

  /// Keeps the page one widget as it moves between the places that show it.
  /// A page built afresh in each place gets a new platform view, which takes
  /// the web view off the screen for a moment; YouTube's player pauses as
  /// soon as its page is hidden.
  final GlobalKey pageKey = GlobalKey(debugLabel: 'youtube-player');

  Playable? _item;
  String? _videoId;

  /// The video the page has open, which may be one before [_videoId] until
  /// the next play.
  String? _opened;

  Duration _position = Duration.zero;
  Duration? _duration;
  Duration _buffered = Duration.zero;
  double _volume = 1;
  EngineState _reported = EngineState.idle;

  /// The item loaded, for the stand-in to show its thumbnail.
  Playable? get item => _item;

  final _state = StreamController<EngineState>.broadcast(sync: true);
  final _positions = StreamController<Duration>.broadcast(sync: true);
  final _durations = StreamController<Duration?>.broadcast(sync: true);
  final _bufferedStream = StreamController<Duration>.broadcast(sync: true);
  final _errors = StreamController<Object>.broadcast(sync: true);

  @override
  Stream<EngineState> get stateStream => _state.stream;
  @override
  Stream<Duration> get positionStream => _positions.stream;
  @override
  Stream<Duration?> get durationStream => _durations.stream;
  @override
  Stream<Duration> get bufferedStream => _bufferedStream.stream;
  @override
  Stream<Object> get errorStream => _errors.stream;
  @override
  Stream<void> get advancedStream => const Stream.empty();

  @override
  bool get clips => false;
  @override
  int get index => 0;
  @override
  Duration get position => _position;
  @override
  Duration? get duration => _duration;
  @override
  Duration get buffered => _buffered;

  EngineState get state => _reported;

  void _emit(EngineState state) {
    if (state.playing == _reported.playing &&
        state.status == _reported.status) {
      return;
    }
    _reported = state;
    if (!_state.isClosed) _state.add(state);
  }

  void _at(Duration at) {
    _position = at;
    if (!_positions.isClosed) _positions.add(at);
  }

  YouTubeBridge _ensureBridge() {
    final existing = _bridge;
    if (existing != null) return existing;
    final made = _makeBridge();
    _bridge = made;
    _signals = made.signals.listen(_onSignal);
    _tell(made.setVolume(_volume));
    notifyListeners();
    return made;
  }

  void _onSignal(YouTubeSignal signal) {
    final total = signal.duration;
    if (total != null && total > Duration.zero && total != _duration) {
      _duration = total;
      if (!_durations.isClosed) _durations.add(total);
    }
    final at = signal.at;
    if (at != null && _videoId != null && _opened == _videoId) _at(at);
    final loaded = signal.loaded;
    if (loaded != null && _duration != null) {
      _buffered = _duration! * loaded.clamp(0.0, 1.0);
      if (!_bufferedStream.isClosed) _bufferedStream.add(_buffered);
    }
    switch (signal.kind) {
      case YouTubeSignalKind.ready:
      case YouTubeSignalKind.time:
        break;
      case YouTubeSignalKind.state:
        if (_videoId == null) return;
        switch (signal.state) {
          case YouTubeState.playing:
            _emit(const EngineState(playing: true, status: EngineStatus.ready));
          case YouTubeState.paused || YouTubeState.cued:
            _emit(
              const EngineState(playing: false, status: EngineStatus.ready),
            );
          case YouTubeState.buffering:
            _emit(
              EngineState(
                playing: _reported.playing,
                status: EngineStatus.buffering,
              ),
            );
          case YouTubeState.ended:
            if (_duration != null) _at(_duration!);
            _emit(
              const EngineState(playing: false, status: EngineStatus.completed),
            );
        }
      case YouTubeSignalKind.error:
        _emit(const EngineState(playing: false, status: EngineStatus.ready));
        if (!_errors.isClosed) _errors.add(YouTubeError(signal.error));
    }
  }

  @override
  Future<void> load(
    List<EngineSource> sources, {
    int index = 0,
    Duration start = Duration.zero,
    Playable? item,
  }) async {
    final id =
        youTubeIdOf(item) ??
        (sources.isEmpty ? null : sources.first.uri.queryParameters['v']);
    if (id == null || id.isEmpty) {
      throw ArgumentError('${item?.key} is no YouTube video');
    }
    _item = item;
    _videoId = id;
    _duration = item?.duration;
    _buffered = Duration.zero;
    _at(start);
    if (_duration != null && !_durations.isClosed) _durations.add(_duration);
    output.value = YouTubeVideoView(this);
    notifyListeners();
    final bridge = _bridge;
    if (bridge != null && _opened != null) {
      // The page is up from an earlier video: this one is cued in it.
      _opened = id;
      _tell(bridge.open(id, start: start, play: false));
    }
    _emit(const EngineState(playing: false, status: EngineStatus.ready));
  }

  /// Hands the page a call without waiting on it: a page still loading
  /// takes it once ready, and what it does comes back as signals.
  static void _tell(Future<void>? call) =>
      unawaited(call?.catchError((Object _) {}));

  @override
  Future<void> lineUp(List<EngineSource>? sources) async {}

  @override
  Future<void> play() async {
    final id = _videoId;
    if (id == null) return;
    final bridge = _ensureBridge();
    final ended = _reported.status == EngineStatus.completed;
    _emit(const EngineState(playing: true, status: EngineStatus.buffering));
    if (_opened != id) {
      _opened = id;
      _tell(
        bridge.open(id, start: ended ? Duration.zero : _position, play: true),
      );
      return;
    }
    if (ended) _tell(bridge.seek(Duration.zero));
    _tell(bridge.play());
  }

  @override
  Future<void> pause() async {
    if (_videoId == null) return;
    _emit(EngineState(playing: false, status: _settled));
    _tell(_bridge?.pause());
  }

  EngineStatus get _settled => _reported.status == EngineStatus.completed
      ? EngineStatus.completed
      : EngineStatus.ready;

  @override
  Future<void> seek(Duration position, {int? index}) async {
    if (_videoId == null) return;
    _at(position);
    if (_reported.status == EngineStatus.completed) {
      _emit(const EngineState(playing: false, status: EngineStatus.ready));
    }
    if (_opened == _videoId) _tell(_bridge?.seek(position));
  }

  @override
  Future<void> setSpeed(double speed) async {}

  @override
  Future<void> setVolume(double volume) async {
    _volume = volume;
    _tell(_bridge?.setVolume(volume));
  }

  @override
  Future<void> stop() async {
    final had = _videoId != null;
    _videoId = null;
    _item = null;
    if (output.value is YouTubeVideoView) output.value = null;
    _emit(EngineState.idle);
    notifyListeners();
    if (had && _opened != null) _tell(_bridge?.pause());
  }

  @override
  Future<void> dispose() async {
    await _signals?.cancel();
    await _bridge?.dispose();
    _bridge = null;
    if (output.value is YouTubeVideoView) output.value = null;
    for (final c in [_state, _positions, _durations, _bufferedStream]) {
      await c.close();
    }
    await _errors.close();
    super.dispose();
  }
}

/// The picture of a YouTube video: YouTube's player, wherever it shows.
class YouTubeVideoView implements VideoView {
  YouTubeVideoView(this.engine);

  final YouTubeEngine engine;

  @override
  double get aspectRatio => 16 / 9;

  @override
  Widget build(BuildContext context) => YouTubeSurface(
    key: const ValueKey('youtube-surface'),
    engine: engine,
    onPlay: engine.onPlayRequest,
  );
}

/// How strongly the places below claim YouTube's player over the others; see
/// [YouTubeSlots].
class YouTubePlacePriority extends InheritedWidget {
  static const fullscreen = 1;
  static const pictureInPicture = 2;

  final int priority;

  const YouTubePlacePriority({
    super.key,
    required this.priority,
    required super.child,
  });

  static int of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<YouTubePlacePriority>()
          ?.priority ??
      0;

  @override
  bool updateShouldNotify(YouTubePlacePriority oldWidget) =>
      priority != oldWidget.priority;
}

/// One place that can show YouTube's player. While another place shows it
/// (see [YouTubeSlots]), and before the first play, it shows the
/// video's thumbnail, with a play button for one never started.
class YouTubeSurface extends StatefulWidget {
  final YouTubeEngine engine;

  /// Called by the play button over the thumbnail; no button without it.
  final VoidCallback? onPlay;

  const YouTubeSurface({super.key, required this.engine, this.onPlay});

  @override
  State<YouTubeSurface> createState() => _YouTubeSurfaceState();
}

/// The page moves between places by its [YouTubeEngine.pageKey], which works
/// only when the place it leaves and the place it goes to both rebuild in
/// the same frame. A place leaving the tree can't have the others rebuild
/// then, so each place decides what it shows in a [LayoutBuilder], which
/// can be asked to rebuild at any time before the frame is laid out.
class _YouTubeSurfaceState extends State<YouTubeSurface> {
  final _slot = Object();
  Element? _place;
  bool _inTree = true;
  int? _priority;

  @override
  void initState() {
    super.initState();
    _listen(widget.engine);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final priority = YouTubePlacePriority.of(context);
    if (priority == _priority) return;
    _priority = priority;
    widget.engine.slots.add(_slot, priority: priority);
  }

  @override
  void didUpdateWidget(YouTubeSurface oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.engine, widget.engine)) {
      _unlisten(oldWidget.engine);
      oldWidget.engine.slots.remove(_slot);
      _listen(widget.engine);
      widget.engine.slots.add(_slot, priority: _priority ?? 0);
    }
  }

  @override
  void deactivate() {
    _inTree = false;
    widget.engine.slots.setAway(_slot, true);
    super.deactivate();
  }

  @override
  void activate() {
    super.activate();
    _inTree = true;
    widget.engine.slots.setAway(_slot, false);
  }

  @override
  void dispose() {
    _unlisten(widget.engine);
    widget.engine.slots.remove(_slot);
    super.dispose();
  }

  void _listen(YouTubeEngine engine) {
    engine.addListener(_relayout);
    engine.slots.addListener(_relayout);
  }

  void _unlisten(YouTubeEngine engine) {
    engine.removeListener(_relayout);
    engine.slots.removeListener(_relayout);
  }

  void _relayout() {
    final place = _place;
    if (_inTree && place != null && place.mounted) place.markNeedsBuild();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, _) {
      _place = context as Element;
      final engine = widget.engine;
      final bridge = engine.bridge;
      if (bridge != null && engine.slots.isFront(_slot)) {
        return KeyedSubtree(key: engine.pageKey, child: bridge.build(context));
      }
      return _Standby(
        cover: engine.item?.cover,
        started: bridge != null,
        onPlay: widget.onPlay,
      );
    },
  );
}

class _Standby extends StatelessWidget {
  final String? cover;
  final bool started;
  final VoidCallback? onPlay;

  const _Standby({required this.cover, required this.started, this.onPlay});

  @override
  Widget build(BuildContext context) {
    final url = cover;
    return Stack(
      fit: StackFit.expand,
      children: [
        const ColoredBox(color: Colors.black),
        if (url != null && url.startsWith('http'))
          Image.network(
            url,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        if (!started && onPlay != null)
          Center(
            child: IconButton.filled(
              key: const ValueKey('youtube-start'),
              iconSize: 40,
              tooltip: m.player.play,
              onPressed: onPlay,
              icon: const Icon(Icons.play_arrow_rounded),
            ),
          ),
      ],
    );
  }
}
