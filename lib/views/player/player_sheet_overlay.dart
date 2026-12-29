import 'package:material_ui/material_ui.dart';

import 'package:jukebox/player/player_view_model.dart';
import 'package:jukebox/views/player/cast_button.dart';
import 'package:jukebox/views/player/cover_colors.dart';
import 'package:jukebox/views/player/mini_player.dart';
import 'package:jukebox/views/player/now_playing_view.dart';
import 'package:jukebox/views/player/player_controls.dart';
import 'package:jukebox/views/player/player_sheet.dart';
import 'package:jukebox/views/podcasts/podcast_widgets.dart';

/// The player sheet while it is open or on its way: it grows from the mini
/// player's spot to the whole screen with the sheet's value, Now Playing
/// fading in inside it, while the cover, title and subtitle travel from their
/// spots in the mini player to theirs in Now Playing, growing into its type.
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
          child: Builder(
            builder: (context) {
              final theme = Theme.of(context);
              final scheme = theme.colorScheme;
              final miniBackground = miniPlayerBackground(scheme);
              final row = MiniPlayerRow(
                player: player,
                view: view,
                casting: casting,
                showArt: false,
              );
              return AnimatedBuilder(
                animation: sheet,
                child: const NowPlayingView(),
                builder: (context, nowPlaying) {
                  final t = sheet.value;
                  final reduce = sheet.reduceMotion;
                  final frame = reduce ? full : Rect.lerp(mini, full, t)!;
                  final rowOpacity = reduce
                      ? 0.0
                      : (1 - t / 0.3).clamp(0.0, 1.0);
                  return Stack(
                    children: [
                      Positioned.fromRect(
                        rect: frame,
                        child: Opacity(
                          opacity: reduce ? t : 1,
                          child: Material(
                            color: Color.lerp(
                              miniBackground,
                              scheme.surface,
                              t,
                            ),
                            elevation: reduce ? 0 : 3 * (1 - t),
                            shadowColor: Colors.black45,
                            borderRadius: BorderRadius.circular(
                              reduce ? 0 : 16 * (1 - t),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                // Laid out at full size throughout and carried
                                // up with the sheet's top edge, so nothing in
                                // it reflows on the way.
                                Positioned(
                                  left: -frame.left,
                                  top: 0,
                                  width: full.width,
                                  height: full.height,
                                  child: IgnorePointer(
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
                                if (rowOpacity > 0)
                                  Positioned(
                                    left: 0,
                                    right: 0,
                                    top: 0,
                                    height: kMiniPlayerHeight,
                                    child: IgnorePointer(
                                      child: Opacity(
                                        opacity: rowOpacity,
                                        child: row,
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
                          child: GlideLayer(
                            t: t,
                            items: _items(
                              theme,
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

  List<GlideItem> _items(
    ThemeData theme,
    PlayerViewModel view,
    String? casting,
    double coverSize,
    double t,
    Offset rest,
  ) {
    // Now Playing opens at its top, with the full player showing. Only when
    // it was left scrolled down to its tabs is the compact bar the one there.
    final toFull = anchors.full.cover.currentContext != null;
    final to = toFull ? anchors.full : anchors.compact;
    final toTitle = toFull
        ? NowPlayingTitle.titleStyle(theme)
        : NowPlayingCompactBar.titleStyle(theme);
    final toSubtitle = toFull
        ? NowPlayingTitle.subtitleStyle(theme)
        : NowPlayingCompactBar.subtitleStyle(theme);
    return [
      GlideItem(
        from: anchors.mini.cover,
        to: to.cover,
        toShift: rest,
        size: coverSize,
        child: PodcastCover(
          url: view.coverUrl,
          radius: scaledCoverRadius(
            from: (8, kMiniCoverSize),
            to: toFull ? (20, coverSize) : (10, kCompactPlayerHeight - 16),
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
          to: toTitle,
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
          t < 0.5 ? MiniPlayerTitle.subtitleOf(view, casting) : view.subtitle,
          from: MiniPlayerTitle.subtitleStyle(theme, view),
          to: toSubtitle,
          t: t,
          toCentered: toFull,
        ),
      ),
    ];
  }
}
