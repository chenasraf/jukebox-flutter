import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';

import 'package:jukebox/player/playable.dart';
import 'package:jukebox/views/player/player_scope.dart';

/// Three bouncing bars for the episode playing; still while it's paused.
class PlayingBars extends StatefulWidget {
  final bool paused;
  final double size;
  final Color? color;

  const PlayingBars({
    super.key,
    this.paused = false,
    this.size = 16,
    this.color,
  });

  @override
  State<PlayingBars> createState() => _PlayingBarsState();
}

class _PlayingBarsState extends State<PlayingBars>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(PlayingBars oldWidget) {
    super.didUpdateWidget(oldWidget);
    _sync();
  }

  void _sync() {
    final still = widget.paused || MediaQuery.disableAnimationsOf(context);
    if (still) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? IconTheme.of(context).color ?? Colors.white;
    // Whole pixels: fractions round differently per bar and come out uneven.
    final bar = math.max(2.0, (widget.size / 5).roundToDouble());
    final gap = math.max(1.0, (widget.size / 8).roundToDouble());
    const offsets = [0.33, 0.78, 0.55];
    return Semantics(
      label: widget.paused ? m.player.paused : m.player.playing,
      child: SizedBox(
        width: bar * 3 + gap * 2,
        height: widget.size,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final offset in offsets)
                Container(
                  width: bar,
                  height:
                      widget.size *
                      (0.3 +
                          0.7 *
                              (0.5 -
                                  0.5 *
                                      math.cos(
                                        2 *
                                            math.pi *
                                            (_controller.value + offset),
                                      ))),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Over a cover: the item playing is dimmed with bars over it.
class PlayStateOverlay extends StatelessWidget {
  final int? episodeId;
  final String? itemKey;
  final bool Function(Playable item)? matches;
  final double radius;
  final double iconSize;
  final Widget child;

  const PlayStateOverlay({
    super.key,
    required int this.episodeId,
    required this.child,
    this.radius = 12,
    this.iconSize = 24,
  }) : itemKey = null,
       matches = null;

  /// For any item, by its `Playable.key`.
  const PlayStateOverlay.item({
    super.key,
    required String this.itemKey,
    required this.child,
    this.radius = 12,
    this.iconSize = 24,
  }) : episodeId = null,
       matches = null;

  /// For whatever the playing item belongs to, such as an album for any of
  /// its tracks.
  const PlayStateOverlay.matching({
    super.key,
    required bool Function(Playable item) this.matches,
    required this.child,
    this.radius = 12,
    this.iconSize = 24,
  }) : episodeId = null,
       itemKey = null;

  @override
  Widget build(BuildContext context) {
    final key = itemKey;
    final match = matches;
    final state = match != null
        ? playStateWhere(context, match)
        : key != null
        ? playState(context, key)
        : episodePlayState(context, episodeId!);
    if (state == null) return child;
    return Stack(
      children: [
        child,
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(radius),
            ),
            child: Center(
              child: PlayingBars(
                paused: state == EpisodePlayState.paused,
                size: iconSize,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
