import 'package:material_ui/material_ui.dart';

import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/player_view_model.dart';
import 'package:jukebox/player/video_kind.dart';
import 'package:jukebox/views/player/cast_button.dart';
import 'package:jukebox/views/player/cover_colors.dart';
import 'package:jukebox/views/player/mini_player.dart';
import 'package:jukebox/views/player/now_playing_view.dart';
import 'package:jukebox/views/player/player_controls.dart';
import 'package:jukebox/views/player/player_glide_paint.dart';
import 'package:jukebox/views/player/player_sheet.dart';
import 'package:jukebox/views/player/video_area.dart';
import 'package:jukebox/views/podcasts/podcast_widgets.dart';

/// The player sheet while it is open or on its way. The mini player's own
/// card grows into the whole screen with the sheet's value, its colour,
/// corners and shadow blending into Now Playing's, the cover's wash building
/// up across the whole way. Now Playing's other controls fade in inside it,
/// while the cover, title, subtitle, progress and play/pause travel from
/// their spots in the mini player to theirs in Now Playing.
///
/// [mini] is where the mini player rests and [screen] the whole overlay, both
/// in the overlay's coordinates; [media] is the screen's own, with the
/// insets the page around the mini player has already spent.
class PlayerSheetOverlay extends StatelessWidget {
  final PlayerSheetController sheet;
  final PlayerSheetAnchors anchors;
  final Rect mini;
  final Size screen;
  final MediaQueryData media;

  const PlayerSheetOverlay({
    super.key,
    required this.sheet,
    required this.anchors,
    required this.mini,
    required this.screen,
    required this.media,
  });

  @override
  Widget build(BuildContext context) {
    final full = Offset.zero & screen;
    final coverSize = nowPlayingCoverSize(screen);
    final casting = castSubtitle();
    if (mini.top > 0) sheet.travel = mini.top;

    return MediaQuery(
      data: media,
      child: PlayerViewBuilder(
        builder: (context, player, view) => CoverTheme(
          coverUrl: view.coverUrl,
          swipe: sheet.coverSwipe,
          child: Builder(
            builder: (context) {
              final scheme = Theme.of(context).colorScheme;
              final miniBackground = miniPlayerBackground(scheme);
              final backdrop = NowPlayingBackdrop(
                coverUrl: view.coverUrl,
                swipe: sheet.coverSwipe,
              );
              return AnimatedBuilder(
                animation: sheet,
                child: const NowPlayingView(),
                builder: (context, nowPlaying) {
                  final t = sheet.value;
                  final reduce = sheet.reduceMotion;
                  final frame = reduce ? full : Rect.lerp(mini, full, t)!;
                  // Laid out at full size throughout and carried up with the
                  // sheet's top edge, so nothing in it reflows on the way.
                  Widget fullSize(Widget child) => Positioned(
                    left: -frame.left,
                    top: 0,
                    width: full.width,
                    height: full.height,
                    child: child,
                  );
                  return Stack(
                    children: [
                      Positioned.fromRect(
                        rect: frame,
                        child: Opacity(
                          opacity: reduce ? t : 1,
                          child: Material(
                            key: const ValueKey('player-sheet-frame'),
                            color: reduce
                                ? scheme.surface
                                : Color.lerp(miniBackground, scheme.surface, t),
                            elevation: reduce ? 0 : 3 * (1 - t),
                            shadowColor: Colors.black45,
                            borderRadius: BorderRadius.circular(
                              reduce ? 0 : 16 * (1 - t),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                fullSize(
                                  Opacity(
                                    opacity: reduce ? 1 : t,
                                    child: backdrop,
                                  ),
                                ),
                                fullSize(
                                  IgnorePointer(
                                    ignoring: t < 1,
                                    child: Opacity(
                                      opacity: reduce
                                          ? 1
                                          : const Interval(
                                              0.15,
                                              0.7,
                                            ).transform(t),
                                      child: nowPlaying,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (!reduce && t < 1)
                        Positioned.fill(
                          key: const ValueKey('player-sheet-glide'),
                          child: IgnorePointer(
                            child: Stack(
                              fit: StackFit.expand,
                              children: _copies(
                                context,
                                player,
                                view,
                                casting,
                                coverSize,
                                t,
                                // Now Playing rides up with the sheet's top
                                // edge; the copies head for where its spots
                                // rest once it is open.
                                Offset(0, -frame.top),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _copies(
    BuildContext context,
    PlayerController player,
    PlayerViewModel view,
    String? casting,
    double coverSize,
    double t,
    Offset rest,
  ) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    // Now Playing opens at its top, with the full player showing. Only when
    // it was left scrolled down to its tabs is the compact bar the one there.
    final toFull = anchors.full.cover.currentContext != null;
    final to = toFull ? anchors.full : anchors.compact;
    return [
      GlideLayer(
        t: t,
        items: [
          GlideItem(
            from: anchors.mini.cover,
            to: to.cover,
            toShift: rest,
            size: coverSize,
            toAspect: toFull && isVideoItem(view.item) ? kVideoAspect : 1,
            child: PodcastCover.ofKind(
              view.item?.kind,
              url: view.coverUrl,
              radius: scaledCoverRadius(
                from: (8, kMiniCoverSize),
                to: toFull ? (20, coverSize) : (10, kCompactCoverSize),
                t: t,
                drawnAt: coverSize,
              ),
              iconSize: 96,
            ),
          ),
          GlideItem(
            from: anchors.mini.title,
            to: to.title,
            toShift: rest,
            child: GlideText(
              view.title,
              from: MiniPlayerTitle.titleStyle(theme),
              to: toFull
                  ? NowPlayingTitle.titleStyle(theme)
                  : NowPlayingCompactBar.titleStyle(theme),
              t: t,
              toLines: toFull ? 2 : 1,
              toCentered: toFull,
            ),
          ),
          GlideItem(
            from: anchors.mini.subtitle,
            to: to.subtitle,
            toShift: rest,
            child: GlideText(
              t < 0.5
                  ? MiniPlayerTitle.subtitleOf(view, casting)
                  : view.subtitle,
              from: MiniPlayerTitle.subtitleStyle(theme, view),
              to: toFull
                  ? NowPlayingTitle.subtitleStyle(theme)
                  : NowPlayingCompactBar.subtitleStyle(theme),
              t: t,
              toCentered: toFull,
            ),
          ),
        ],
      ),
      glideProgress(
        key: const ValueKey('glide-progress'),
        player: player,
        from: GlideProgressEnd.line((anchors.mini.progress, Offset.zero)),
        to: toFull
            ? GlideProgressEnd.slider(
                (to.progress, rest),
                elapsed: (to.elapsed, rest),
                remaining: (to.remaining, rest),
              )
            : GlideProgressEnd.line((to.progress, rest)),
        t: t,
        // The thumb and times only show once the bar is nearly in place.
        extras: toFull ? ((t - 0.8) / 0.2).clamp(0.0, 1.0) : 0,
        theme: theme,
        direction: Directionality.of(context),
      ),
      glidePlay(
        key: const ValueKey('glide-play'),
        player: player,
        from: GlideIconEnd(
          (anchors.mini.play, Offset.zero),
          iconSize: MiniPlayerRow.playIcon,
          color: cs.primary,
        ),
        to: toFull
            ? fullPlayEnd(cs, (to.play, rest))
            : compactPlayEnd(cs, (to.play, rest)),
        t: t,
      ),
    ];
  }
}
