import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';

import 'package:jukebox/cast/cast_session.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/player_view_model.dart';
import 'package:jukebox/views/player/cast_button.dart';
import 'package:jukebox/views/player/cover_colors.dart';
import 'package:jukebox/views/player/player_controls.dart';
import 'package:jukebox/views/player/player_sheet.dart';
import 'package:jukebox/views/podcasts/podcast_widgets.dart';
import 'package:jukebox/widgets/context_menu.dart';

/// Height of the mini player, for content under it to keep clear of.
const double kMiniPlayerHeight = 64;

const double kMiniCoverSize = 48;

/// The mini player's own colour, from the cover's scheme.
Color miniPlayerBackground(ColorScheme scheme) => Color.alphaBlend(
  scheme.primaryContainer.withValues(alpha: 0.55),
  scheme.surfaceContainerHigh,
);

/// The phone's player above the navigation: cover, title, podcast and
/// play/pause, with a thin line of progress along its foot. Its top edge is
/// the handle of the sheet it opens: a drag moves the sheet with the finger,
/// and a tap opens it.
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    final cast = CastSession.maybeInstance;
    if (cast == null) return _build(context);
    return ListenableBuilder(
      listenable: cast,
      builder: (context, _) => _build(context),
    );
  }

  /// Measures the travel from where the mini player rests to the top of the
  /// screen, which a drag is followed against.
  void _beginDrag(BuildContext context, PlayerSheetController sheet) {
    final box = context.findRenderObject();
    final overlay = Overlay.maybeOf(context)?.context.findRenderObject();
    if (box is RenderBox && box.hasSize) {
      final top = box
          .localToGlobal(
            Offset.zero,
            ancestor: overlay is RenderBox ? overlay : null,
          )
          .dy;
      if (top > 0) sheet.travel = top;
    }
    sheet.dragBy(0);
  }

  Widget _build(BuildContext context) {
    final casting = castSubtitle();
    final scope = PlayerSheetScope.maybeOf(context);
    return PlayerViewBuilder(
      builder: (context, player, view) => CoverTheme(
        coverUrl: view.coverUrl,
        child: Builder(
          builder: (context) {
            // Read under CoverTheme, so the controls take the cover's colours.
            final scheme = Theme.of(context).colorScheme;
            final sheet = scope?.sheet;
            Widget body = Material(
              color: miniPlayerBackground(scheme),
              elevation: 3,
              shadowColor: Colors.black45,
              borderRadius: BorderRadius.circular(16),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: sheet?.open,
                child: MiniPlayerRow(
                  player: player,
                  view: view,
                  casting: casting,
                  anchors: scope?.anchors,
                ),
              ),
            );
            if (sheet != null) {
              body = PlayerSheetDragArea(
                sheet: sheet,
                onStart: (_) => _beginDrag(context, sheet),
                child: body,
              );
            }
            final card = Semantics(
              container: true,
              label: m.player.miniPlayer,
              child: _CastMenuArea(child: body),
            );
            if (sheet == null) return card;
            // While the sheet is open or on its way, it draws the player; this
            // one stays in place under it, holding the drag that started here.
            return AnimatedBuilder(
              animation: sheet,
              child: card,
              builder: (context, card) => Opacity(
                opacity: sheet.isClosed || sheet.reduceMotion ? 1 : 0,
                child: card,
              ),
            );
          },
        ),
      ),
    );
  }
}

/// The inside of the mini player. Without [showArt] the cover and title leave
/// their spots empty, for the opening sheet that carries them elsewhere.
class MiniPlayerRow extends StatelessWidget {
  final PlayerController player;
  final PlayerViewModel view;
  final String? casting;
  final bool showArt;
  final PlayerSheetAnchors? anchors;

  const MiniPlayerRow({
    super.key,
    required this.player,
    required this.view,
    this.casting,
    this.showArt = true,
    this.anchors,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Widget art(GlobalKey? key, Widget child) => KeyedSubtree(
      key: key,
      child: Opacity(opacity: showArt ? 1 : 0, child: child),
    );
    return SizedBox(
      height: kMiniPlayerHeight,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 4, 8),
            child: Row(
              children: [
                art(
                  anchors?.mini.cover,
                  SizedBox.square(
                    dimension: kMiniCoverSize,
                    child: PodcastCover(
                      url: view.coverUrl,
                      radius: 8,
                      iconSize: 22,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: art(
                    null,
                    MiniPlayerTitle(
                      view: view,
                      casting: casting,
                      spots: anchors?.mini,
                    ),
                  ),
                ),
                PlayPauseButton(
                  player: player,
                  view: view,
                  size: 48,
                  foreground: scheme.primary,
                ),
              ],
            ),
          ),
          PositionedDirectional(
            start: 12,
            end: 12,
            bottom: 3,
            child: _MiniProgress(color: scheme.primary),
          ),
        ],
      ),
    );
  }
}

/// The title and podcast as the mini player shows them.
class MiniPlayerTitle extends StatelessWidget {
  final PlayerViewModel view;
  final String? casting;

  /// Where the lines register, for the opening sheet to carry them from.
  final GlideSpots? spots;

  const MiniPlayerTitle({
    super.key,
    required this.view,
    this.casting,
    this.spots,
  });

  /// The second line: the podcast, where it is casting, or that it failed.
  static String subtitleOf(PlayerViewModel view, String? casting) =>
      view.failed ? m.player.playFailed : casting ?? view.subtitle;

  static TextStyle? titleStyle(ThemeData theme) => theme.textTheme.titleSmall;

  static TextStyle? subtitleStyle(ThemeData theme, PlayerViewModel view) =>
      theme.textTheme.bodySmall?.copyWith(
        color: view.failed
            ? theme.colorScheme.error
            : theme.colorScheme.onSurfaceVariant,
      );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          key: spots?.title,
          view.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: titleStyle(theme),
        ),
        Text(
          key: spots?.subtitle,
          subtitleOf(view, casting),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: subtitleStyle(theme, view),
        ),
      ],
    );
  }
}

/// A long-press on the mini player offers casting, where the app can cast.
class _CastMenuArea extends StatelessWidget {
  final Widget child;

  const _CastMenuArea({required this.child});

  @override
  Widget build(BuildContext context) {
    if (CastSession.maybeInstance == null) return child;
    return ContextMenuArea(
      actions: () => [?castMenuAction(context)],
      child: child,
    );
  }
}

class _MiniProgress extends StatelessWidget {
  final Color color;

  const _MiniProgress({required this.color});

  @override
  Widget build(BuildContext context) {
    return PlayerViewBuilder(
      followPosition: true,
      builder: (context, _, view) => ClipRRect(
        borderRadius: BorderRadius.circular(1),
        child: LinearProgressIndicator(
          value: view.progress ?? 0,
          minHeight: 2,
          color: color,
          backgroundColor: color.withValues(alpha: 0.2),
        ),
      ),
    );
  }
}
