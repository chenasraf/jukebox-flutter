import 'package:material_ui/material_ui.dart';

import 'package:jukebox/utils/form_factor.dart';
import 'package:jukebox/views/player/mini_player.dart';
import 'package:jukebox/views/player/player_bar.dart';
import 'package:jukebox/views/player/player_scope.dart';

/// Gap between the mini player and what it floats above.
const double _miniPlayerGap = 8;

/// Puts the player beside a screen's content while something is queued: the
/// mini player floating at the foot on a phone, above whatever already
/// claims the bottom padding (the navigation bar), and the player bar with
/// its side panel on a wide window.
///
/// The mini player's room is added to the bottom padding [child] sees, the
/// way the floating navigation reserves its own, so the last row of a list
/// still scrolls clear of it.
class PlayerDock extends StatelessWidget {
  final Widget child;

  /// Whether to lay out for a wide window; by the window's width when null.
  final bool? wide;

  const PlayerDock({super.key, required this.child, this.wide});

  @override
  Widget build(BuildContext context) {
    final player = PlayerScope.maybeOf(context);
    if (player == null || player.current == null) return child;
    final isWide = wide ?? isWideWidth(MediaQuery.sizeOf(context).width);

    if (isWide) {
      return Column(
        children: [
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeBottom: true,
              child: ValueListenableBuilder<PlayerPanelTab?>(
                valueListenable: PlayerPanelState.open,
                builder: (context, tab, _) => Row(
                  children: [
                    Expanded(child: child),
                    if (tab != null) PlayerSidePanel(player: player, tab: tab),
                  ],
                ),
              ),
            ),
          ),
          const PlayerBar(),
        ],
      );
    }

    final mq = MediaQuery.of(context);
    return Stack(
      children: [
        Positioned.fill(
          child: MediaQuery(
            data: mq.copyWith(
              padding: mq.padding.copyWith(
                bottom: mq.padding.bottom + kMiniPlayerHeight + _miniPlayerGap,
              ),
            ),
            child: child,
          ),
        ),
        PositionedDirectional(
          start: 8,
          end: 8,
          bottom: mq.padding.bottom + _miniPlayerGap / 2,
          child: const MiniPlayer(),
        ),
      ],
    );
  }
}
