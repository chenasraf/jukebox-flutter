import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';

/// A dot and "Live", for a broadcast, which has no position to show.
class LiveBadge extends StatelessWidget {
  final Color? color;

  /// The smaller size, for a bar's second line.
  final bool dense;

  const LiveBadge({super.key, this.color, this.dense = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tint = color ?? theme.colorScheme.error;
    final dot = dense ? 6.0 : 8.0;
    return Container(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: dense ? 6 : 10,
        vertical: dense ? 1 : 3,
      ),
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: dot,
            height: dot,
            decoration: BoxDecoration(color: tint, shape: BoxShape.circle),
          ),
          SizedBox(width: dense ? 4 : 6),
          Text(
            m.player.live,
            style:
                (dense
                        ? theme.textTheme.labelSmall
                        : theme.textTheme.labelMedium)
                    ?.copyWith(
                      color: tint,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
          ),
        ],
      ),
    );
  }
}

/// Where a seek bar would be, for a broadcast: that it is live, at the
/// height the seek bar and its times take, so the controls below stay put.
class LiveSeekBar extends StatelessWidget {
  final Color? color;
  final bool inline;

  const LiveSeekBar({super.key, this.color, this.inline = false});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: const ValueKey('live-indicator'),
      height: inline ? 48 : 66,
      child: Center(child: LiveBadge(color: color)),
    );
  }
}

/// A bar's second line with a small [LiveBadge] before it while [live]: the
/// mini player and the compact bar have no seek bar to stand in for.
class LiveLine extends StatelessWidget {
  final bool live;
  final Widget child;

  const LiveLine({super.key, required this.live, required this.child});

  @override
  Widget build(BuildContext context) {
    if (!live) return child;
    return Row(
      key: const ValueKey('live-line'),
      children: [
        const LiveBadge(dense: true),
        const SizedBox(width: 6),
        Flexible(child: child),
      ],
    );
  }
}
