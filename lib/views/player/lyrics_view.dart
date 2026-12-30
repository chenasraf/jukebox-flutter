import 'dart:async';

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/lyrics.dart';
import 'package:jukebox_core/utils/text_direction.dart';

import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/track_kind.dart';
import 'package:jukebox/services/lyrics_service.dart';

/// Whether timed lyrics keep the line being sung in view. Scrolling them by
/// hand pauses that; it picks up again a few seconds after the scrolling
/// stops, or at once from [resume], which the "Follow along" chip calls.
class LyricsFollow extends ChangeNotifier {
  LyricsFollow({this.resumeAfter = const Duration(seconds: 4)});

  final Duration resumeAfter;
  Timer? _timer;
  bool _paused = false;
  bool _active = false;

  bool get paused => _paused;

  /// Whether the "Follow along" chip shows: following is paused on lyrics
  /// that are timed.
  bool get offerResume => _paused && _active;

  set active(bool value) {
    if (value == _active) return;
    _active = value;
    notifyListeners();
  }

  void pause() {
    _timer?.cancel();
    _timer = Timer(resumeAfter, resume);
    if (_paused) return;
    _paused = true;
    notifyListeners();
  }

  void resume() {
    _timer?.cancel();
    _timer = null;
    if (!_paused) return;
    _paused = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

/// The lyrics of the track playing. Timed ones mark the line being sung and
/// keep it in view, and a tap on a line plays the song from it; others read
/// as plain text.
class LyricsView extends StatefulWidget {
  final PlayerController player;
  final LyricsService? service;

  /// Shared with the chip that resumes following, where that sits outside
  /// this view. Without one the view keeps its own and shows the chip itself.
  final LyricsFollow? follow;

  /// The least scroll offset following may scroll to, and below which it
  /// leaves the scroll alone: in a scroll the view shares, the offset at
  /// which the lyrics have the screen to themselves.
  final double Function()? followFrom;

  /// Builds the lyrics as a sliver, for a scroll view it shares with more.
  final bool sliver;

  const LyricsView({super.key, required this.player, this.service})
    : follow = null,
      followFrom = null,
      sliver = false;

  const LyricsView.sliver({
    super.key,
    required this.player,
    this.service,
    this.follow,
    this.followFrom,
  }) : sliver = true;

  @override
  State<LyricsView> createState() => _LyricsViewState();
}

enum _Load { loading, none, failed, shown }

class _LyricsViewState extends State<LyricsView> {
  late final LyricsService _service = widget.service ?? LyricsService.instance;
  late final LyricsFollow _follow = widget.follow ?? LyricsFollow();
  final ScrollController _ownScroll = ScrollController();
  ScrollPosition? _sharedPosition;

  int? _trackId;
  _Load _load = _Load.loading;
  TrackLyrics? _lyrics;
  List<GlobalKey> _keys = const [];
  int? _line;

  /// Following was due while the lyrics were scrolled out of reach of it.
  bool _followDue = false;

  bool _built = false;

  @override
  void initState() {
    super.initState();
    widget.player.addListener(_onPlayer);
    widget.player.position.addListener(_onPosition);
    _follow.addListener(_onFollow);
    _ownScroll.addListener(_onScroll);
    _trackId = widget.player.currentTrack?.id;
    _fetch();
    _built = true;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!widget.sliver) return;
    final position = Scrollable.maybeOf(context)?.position;
    if (position == _sharedPosition) return;
    _sharedPosition?.removeListener(_onScroll);
    _sharedPosition = position?..addListener(_onScroll);
  }

  @override
  void dispose() {
    widget.player.removeListener(_onPlayer);
    widget.player.position.removeListener(_onPosition);
    _follow.removeListener(_onFollow);
    _sharedPosition?.removeListener(_onScroll);
    _ownScroll.dispose();
    if (widget.follow == null) _follow.dispose();
    super.dispose();
  }

  ScrollPosition? get _position => widget.sliver
      ? _sharedPosition
      : (_ownScroll.hasClients ? _ownScroll.position : null);

  void _onPlayer() {
    final id = widget.player.currentTrack?.id;
    if (id == _trackId) return;
    _trackId = id;
    _fetch();
  }

  void _fetch() {
    final id = _trackId;
    if (id == null) return _show(null);
    if (_service.isKnown(id)) return _show(_service.cached(id));
    _show(null, load: _Load.loading);
    _service
        .fetch(id)
        .then(
          (lyrics) {
            if (mounted && _trackId == id) _show(lyrics);
          },
          onError: (Object _) {
            if (mounted && _trackId == id) _show(null, load: _Load.failed);
          },
        );
  }

  void _show(TrackLyrics? lyrics, {_Load? load}) {
    void apply() {
      _lyrics = lyrics;
      _load = load ?? (lyrics == null ? _Load.none : _Load.shown);
      _keys = [for (final _ in lyrics?.lines ?? const []) GlobalKey()];
      _line = lyrics?.lineAt(widget.player.position.value);
    }

    if (_built) {
      setState(apply);
    } else {
      apply();
    }
    final synced = lyrics?.synced ?? false;
    // Notifying from initState would mark the Now Playing chip's builder
    // dirty while the tree is building.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _follow.active = synced;
      if (synced) _reveal(animate: false);
    });
  }

  void _onPosition() {
    final lyrics = _lyrics;
    if (lyrics == null || !lyrics.synced) return;
    final line = lyrics.lineAt(widget.player.position.value);
    if (line == _line) return;
    setState(() => _line = line);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _reveal();
    });
  }

  void _onFollow() {
    if (!_follow.paused) _reveal();
  }

  double _minOffset(ScrollPosition position) =>
      widget.followFrom?.call() ?? position.minScrollExtent;

  void _onScroll() {
    final position = _position;
    if (position == null) return;
    if (position.userScrollDirection != ScrollDirection.idle) {
      if (_lyrics?.synced ?? false) _follow.pause();
      return;
    }
    if (_followDue && position.pixels >= _minOffset(position) - 1) {
      _followDue = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _reveal();
      });
    }
  }

  /// Scrolls the line being sung, or else the first, to just above the
  /// middle of the view.
  void _reveal({bool animate = true}) {
    final lyrics = _lyrics;
    if (lyrics == null || !lyrics.synced || _follow.paused) return;
    final position = _position;
    final box = _keys[_line ?? 0].currentContext?.findRenderObject();
    if (position == null || box == null || !box.attached) return;
    final min = _minOffset(position);
    // With the full player still open above the lyrics, scrolling would
    // close it out from under the user.
    if (position.pixels < min - 1) {
      _followDue = true;
      return;
    }
    final viewport = RenderAbstractViewport.maybeOf(box);
    if (viewport == null) return;
    final target = viewport
        .getOffsetToReveal(box, 0.4)
        .offset
        .clamp(min, position.maxScrollExtent);
    if ((target - position.pixels).abs() < 1) return;
    if (!animate || MediaQuery.disableAnimationsOf(context)) {
      position.jumpTo(target);
    } else {
      unawaited(
        position.animateTo(
          target,
          duration: const Duration(milliseconds: 450),
          curve: Curves.easeInOutCubic,
        ),
      );
    }
  }

  Future<void> _seek(int index) async {
    final time = _lyrics?.lines[index].time;
    if (time == null) return;
    _follow.resume();
    final player = widget.player;
    await player.seek(time);
    if (!player.isPlaying) await player.play();
  }

  @override
  Widget build(BuildContext context) {
    final content = switch (_load) {
      _Load.loading => const Padding(
        padding: EdgeInsetsDirectional.all(32),
        child: Center(
          child: SizedBox.square(
            dimension: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      ),
      _Load.none => _Quiet(m.player.lyricsNone),
      _Load.failed => _Quiet(m.player.lyricsOffline),
      _Load.shown => _lines(context, _lyrics!),
    };
    if (widget.sliver) return SliverToBoxAdapter(child: content);
    return Stack(
      children: [
        CustomScrollView(
          controller: _ownScroll,
          slivers: [SliverToBoxAdapter(child: content)],
        ),
        PositionedDirectional(
          start: 0,
          end: 0,
          bottom: 16,
          child: Center(child: LyricsFollowChip(follow: _follow)),
        ),
      ],
    );
  }

  Widget _lines(BuildContext context, TrackLyrics lyrics) {
    return Padding(
      padding: const EdgeInsetsDirectional.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < lyrics.lines.length; i++)
            LyricsLineTile(
              key: _keys[i],
              index: i,
              text: lyrics.lines[i].text,
              timed: lyrics.synced,
              current: i == _line,
              onTap: lyrics.synced ? () => _seek(i) : null,
            ),
        ],
      ),
    );
  }
}

/// One line of lyrics; a timed one is tapped to play from it.
class LyricsLineTile extends StatelessWidget {
  final int index;
  final String text;
  final bool timed;

  /// Whether this is the line being sung.
  final bool current;
  final VoidCallback? onTap;

  const LyricsLineTile({
    super.key,
    required this.index,
    required this.text,
    required this.timed,
    required this.current,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    if (!timed) {
      return Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 24,
          vertical: 2,
        ),
        child: Text(
          text,
          textDirection: detectTextDirection(text),
          style: theme.textTheme.bodyLarge,
        ),
      );
    }
    final base = theme.textTheme.titleLarge ?? const TextStyle(fontSize: 22);
    // A blank timed line is a break in the singing, marked so it can show
    // as the line being sung.
    final words = text.isEmpty ? '♪' : text;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: 24,
          vertical: 8,
        ),
        child: AnimatedDefaultTextStyle(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          style: base.copyWith(
            fontWeight: FontWeight.w700,
            color: current
                ? cs.onSurface
                : cs.onSurfaceVariant.withValues(alpha: 0.55),
          ),
          child: Text(
            words,
            key: ValueKey('lyrics-line-$index'),
            textDirection: detectTextDirection(words),
          ),
        ),
      ),
    );
  }
}

/// Brings timed lyrics back to following the song, shown while following
/// is paused.
class LyricsFollowChip extends StatelessWidget {
  final LyricsFollow follow;

  const LyricsFollowChip({super.key, required this.follow});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: follow,
      builder: (context, _) {
        final shown = follow.offerResume;
        return IgnorePointer(
          ignoring: !shown,
          child: AnimatedOpacity(
            opacity: shown ? 1 : 0,
            duration: const Duration(milliseconds: 200),
            child: ActionChip(
              key: const ValueKey('lyrics-follow'),
              avatar: const Icon(Icons.vertical_align_center_rounded),
              label: Text(m.player.lyricsFollow),
              onPressed: follow.resume,
            ),
          ),
        );
      },
    );
  }
}

class _Quiet extends StatelessWidget {
  final String text;

  const _Quiet(this.text);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.all(32),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
