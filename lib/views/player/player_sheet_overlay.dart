import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';

import 'package:jukebox/views/player/cast_button.dart';
import 'package:jukebox/views/player/cover_colors.dart';
import 'package:jukebox/views/player/mini_player.dart';
import 'package:jukebox/views/player/now_playing_view.dart';
import 'package:jukebox/views/player/player_controls.dart';
import 'package:jukebox/views/player/player_sheet.dart';
import 'package:jukebox/views/podcasts/podcast_widgets.dart';

/// The player sheet while it is open or on its way: it grows from the mini
/// player's spot to the whole screen with the sheet's value, Now Playing
/// fading in inside it, while the cover and title travel from their spots in
/// the mini player to theirs in Now Playing.
///
/// [mini] is where the mini player rests and [screen] the whole overlay, both
/// in the overlay's coordinates; [media] is the screen's own, with the
/// insets the page around the mini player has already spent.
class PlayerSheetOverlay extends StatefulWidget {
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
  State<PlayerSheetOverlay> createState() => _PlayerSheetOverlayState();
}

class _PlayerSheetOverlayState extends State<PlayerSheetOverlay> {
  final _glideKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final sheet = widget.sheet;
    final mini = widget.mini;
    final full = Offset.zero & widget.screen;
    final coverSize = nowPlayingCoverSize(widget.screen);
    final casting = castSubtitle();
    if (mini.top > 0) sheet.travel = mini.top;

    return MediaQuery(
      data: widget.media,
      child: PlayerViewBuilder(
        builder: (context, player, view) => CoverTheme(
          coverUrl: view.coverUrl,
          child: Builder(
            builder: (context) {
              final scheme = Theme.of(context).colorScheme;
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
                          child: IgnorePointer(
                            child: Flow(
                              key: _glideKey,
                              delegate: _GlideDelegate(
                                sheet: sheet,
                                anchors: widget.anchors,
                                glideKey: _glideKey,
                                coverSize: coverSize,
                                miniTitleSize: Size(
                                  mini.width - 8 - kMiniCoverSize - 12 - 52,
                                  kMiniPlayerHeight - 16,
                                ),
                                fullTitleWidth: full.width - 48,
                              ),
                              children: [
                                PodcastCover(
                                  url: view.coverUrl,
                                  // The cover is drawn at its full size and
                                  // scaled, so its corners are set in that
                                  // size to come out as wide as the spot's.
                                  radius:
                                      lerpDouble(8, 20, t)! *
                                      coverSize /
                                      lerpDouble(kMiniCoverSize, coverSize, t)!,
                                  iconSize: 96,
                                ),
                                MiniPlayerTitle(view: view, casting: casting),
                                NowPlayingTitle(view: view),
                              ],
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
}

/// Paints the travelling cover and title between where they sit in the mini
/// player and where they sit in Now Playing, both read off the screen as it
/// is painted, so they land exactly on the spots, whichever way the page is
/// laid out or scrolled.
class _GlideDelegate extends FlowDelegate {
  final PlayerSheetController sheet;
  final PlayerSheetAnchors anchors;
  final GlobalKey glideKey;
  final double coverSize;
  final Size miniTitleSize;
  final double fullTitleWidth;

  _GlideDelegate({
    required this.sheet,
    required this.anchors,
    required this.glideKey,
    required this.coverSize,
    required this.miniTitleSize,
    required this.fullTitleWidth,
  }) : super(repaint: sheet);

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) =>
      switch (i) {
        0 => BoxConstraints.tight(Size.square(coverSize)),
        1 => BoxConstraints.tight(miniTitleSize),
        _ => BoxConstraints(minWidth: fullTitleWidth, maxWidth: fullTitleWidth),
      };

  @override
  void paintChildren(FlowPaintingContext context) {
    final glide = glideKey.currentContext?.findRenderObject();
    if (glide is! RenderBox || !glide.hasSize) return;
    final origin = glide.localToGlobal(Offset.zero);
    Rect? spot(GlobalKey key) {
      final box = key.currentContext?.findRenderObject();
      if (box is! RenderBox || !box.attached || !box.hasSize) return null;
      return (box.localToGlobal(Offset.zero) - origin) & box.size;
    }

    final t = sheet.value;
    final fullCover = spot(anchors.fullCover);
    // Scrolled down to the tabs, the full player is gone and the compact bar
    // holds the cover and title instead.
    final toFull = fullCover != null && fullCover.top >= 0;
    final fromCover = spot(anchors.miniCover);
    final toCover = toFull ? fullCover : spot(anchors.compactCover);
    if (fromCover != null && toCover != null) {
      final at = Rect.lerp(fromCover, toCover, t)!;
      final scale = at.width / coverSize;
      context.paintChild(
        0,
        transform: Matrix4.translationValues(at.left, at.top, 0)
          ..multiply(Matrix4.diagonal3Values(scale, scale, 1)),
      );
    }

    final fromTitle = spot(anchors.miniTitle);
    final toTitle = spot(toFull ? anchors.fullTitle : anchors.compactTitle);
    if (fromTitle == null || toTitle == null) return;
    final at = Offset.lerp(fromTitle.topLeft, toTitle.topLeft, t)!;
    final place = Matrix4.translationValues(at.dx, at.dy, 0);
    if (!toFull) {
      // The compact bar sets its title the way the mini player does.
      context.paintChild(1, transform: place);
      return;
    }
    final leaving = (1 - 2 * t).clamp(0.0, 1.0);
    final arriving = (2 * t - 1).clamp(0.0, 1.0);
    if (leaving > 0) context.paintChild(1, transform: place, opacity: leaving);
    if (arriving > 0) {
      context.paintChild(2, transform: place, opacity: arriving);
    }
  }

  @override
  bool shouldRelayout(_GlideDelegate oldDelegate) =>
      oldDelegate.coverSize != coverSize ||
      oldDelegate.miniTitleSize != miniTitleSize ||
      oldDelegate.fullTitleWidth != fullTitleWidth;

  @override
  bool shouldRepaint(_GlideDelegate oldDelegate) => true;
}
