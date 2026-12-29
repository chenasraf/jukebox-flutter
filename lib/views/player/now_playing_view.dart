import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/utils/text_direction.dart';

import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/player_view_model.dart';
import 'package:jukebox/player/podcast_kind.dart';
import 'package:jukebox/player/sleep_timer.dart';
import 'package:jukebox/views/downloads/download_widgets.dart';
import 'package:jukebox/views/player/cast_button.dart';
import 'package:jukebox/views/player/cover_colors.dart';
import 'package:jukebox/views/player/player_controls.dart';
import 'package:jukebox/views/player/player_scope.dart';
import 'package:jukebox/views/player/queue_list.dart';
import 'package:jukebox/views/podcasts/episode_details_sheet.dart';
import 'package:jukebox/views/podcasts/podcast_widgets.dart';
import 'package:jukebox/widgets/context_menu.dart';

/// Opens Now Playing over everything, sliding up from the mini player.
Future<void> openNowPlaying(BuildContext context) {
  final player = PlayerScope.read(context);
  if (player == null) return Future.value();
  return Navigator.of(context, rootNavigator: true).push(
    PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (_, _, _) =>
          PlayerScope(player: player, child: const NowPlayingView()),
      transitionsBuilder: (context, animation, _, child) => SlideTransition(
        position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(
          CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
            reverseCurve: Curves.easeInCubic,
          ),
        ),
        child: child,
      ),
    ),
  );
}

/// The full-screen player on a phone: the cover large, the controls under
/// it, and the queue and the episode's notes in tabs below. Its colours come
/// from the cover. A swipe down closes it.
class NowPlayingView extends StatelessWidget {
  const NowPlayingView({super.key});

  @override
  Widget build(BuildContext context) {
    final player = PlayerScope.maybeOf(context);
    final item = player?.current;
    if (player == null || item == null) {
      // Everything was removed from the queue while this was open.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) Navigator.of(context).maybePop();
      });
      return const Scaffold();
    }
    return CoverTheme(
      coverUrl: item.cover,
      child: _NowPlayingBody(player: player),
    );
  }
}

class _NowPlayingBody extends StatelessWidget {
  final PlayerController player;

  const _NowPlayingBody({required this.player});

  void _close(BuildContext context) => Navigator.of(context).maybePop();

  /// A pull down past the top closes the page, whichever way the platform
  /// reports scrolling beyond an edge.
  bool _onScroll(BuildContext context, ScrollNotification n) {
    if (n.depth != 0) return false;
    final pulledPastTop =
        (n is OverscrollNotification &&
            n.overscroll < -8 &&
            n.dragDetails != null) ||
        (n is ScrollUpdateNotification &&
            n.metrics.pixels < -72 &&
            n.dragDetails != null);
    if (pulledPastTop) _close(context);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final view = PlayerViewModel.of(player, player.position.value);
    final cover = coverImageProvider(view.coverUrl);
    final media = MediaQuery.of(context);
    final height = media.size.height;

    return Scaffold(
      backgroundColor: cs.surface,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (cover != null)
            ImageFiltered(
              imageFilter: ui.ImageFilter.blur(sigmaX: 48, sigmaY: 48),
              child: Image(
                image: cover,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            ),
          // Keeps text readable over any cover, in either brightness.
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  cs.surface.withValues(alpha: 0.72),
                  cs.surface.withValues(alpha: 0.92),
                  cs.surface,
                ],
                stops: const [0, 0.55, 1],
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: DefaultTabController(
              length: 2,
              child: NotificationListener<ScrollNotification>(
                onNotification: (n) => _onScroll(context, n),
                child: NestedScrollView(
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  headerSliverBuilder: (context, _) => [
                    SliverToBoxAdapter(
                      child: ConstrainedBox(
                        // The player fills the screen but for the tabs, which
                        // peek in from the foot.
                        constraints: BoxConstraints(
                          minHeight:
                              height -
                              media.padding.top -
                              media.padding.bottom -
                              48,
                        ),
                        child: _PlayerSection(player: player, view: view),
                      ),
                    ),
                    SliverPersistentHeader(
                      pinned: true,
                      delegate: _TabsHeader(color: cs.surface),
                    ),
                  ],
                  body: TabBarView(
                    children: [
                      QueueList(
                        player: player,
                        padding: EdgeInsets.only(
                          bottom: media.padding.bottom + 16,
                        ),
                      ),
                      if (episodeOf(view.item) case final episode?)
                        EpisodeDetails(
                          key: ValueKey(episode.id),
                          episode: episode,
                          showPlaybackButtons: false,
                        )
                      else
                        const SizedBox.shrink(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayerSection extends StatelessWidget {
  final PlayerController player;
  final PlayerViewModel view;

  const _PlayerSection({required this.player, required this.view});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final media = MediaQuery.of(context);
    final coverSize = math
        .min(media.size.width - 64, media.size.height * 0.42)
        .clamp(160.0, 420.0);

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onVerticalDragEnd: (d) {
        if ((d.primaryVelocity ?? 0) > 300) Navigator.of(context).maybePop();
      },
      child: Padding(
        padding: const EdgeInsetsDirectional.only(bottom: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(8, 4, 8, 0),
              child: Row(
                children: [
                  IconButton(
                    tooltip: m.player.close,
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.keyboard_arrow_down_rounded),
                    iconSize: 32,
                  ),
                  Expanded(
                    child: Text(
                      m.player.nowPlaying,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ),
                  CastButton(color: cs.onSurfaceVariant),
                  _NowPlayingMenu(player: player),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              width: coverSize,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 32,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: PodcastCover(url: view.coverUrl, radius: 20, iconSize: 96),
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 24),
              child: Column(
                children: [
                  Directionality(
                    textDirection: detectTextDirection(view.title),
                    child: Text(
                      view.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  if (view.subtitle.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      view.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: cs.primary,
                      ),
                    ),
                  ],
                  if (view.failed) ...[
                    const SizedBox(height: 8),
                    Text(
                      m.player.playFailed,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: cs.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 8),
              child: PlayerSeekBar(player: player, color: cs.primary),
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsetsDirectional.symmetric(horizontal: 8),
              child: TransportRow(
                player: player,
                view: view,
                accent: cs.primary,
                onAccent: cs.onPrimary,
              ),
            ),
            const SizedBox(height: 8),
            PlayerViewBuilder(
              followPosition: view.sleepMode != SleepMode.off,
              builder: (context, player, live) => Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  SpeedButton(player: player, view: live),
                  SleepTimerButton(player: player, view: live),
                ],
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

/// The ⋮ at the top of Now Playing, with what can be done to the episode
/// playing beyond playing it.
class _NowPlayingMenu extends StatelessWidget {
  final PlayerController player;

  const _NowPlayingMenu({required this.player});

  @override
  Widget build(BuildContext context) {
    final episode = player.currentEpisode;
    final download = episode == null
        ? null
        : downloadMenuAction(context, episode);
    if (download == null) return const SizedBox(width: 48);
    return Builder(
      builder: (anchor) => IconButton(
        tooltip: m.player.moreActions,
        icon: const Icon(Icons.more_vert_rounded),
        onPressed: () {
          // Read when opened, so it reflects a download that finished while
          // the page was open.
          final current = player.currentEpisode;
          if (current == null) return;
          final action = downloadMenuAction(context, current);
          showContextMenuBelow(anchor, [?action]);
        },
      ),
    );
  }
}

class _TabsHeader extends SliverPersistentHeaderDelegate {
  final Color color;

  _TabsHeader({required this.color});

  @override
  double get minExtent => 48;

  @override
  double get maxExtent => 48;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    return ColoredBox(
      color: overlaps ? color : Colors.transparent,
      child: TabBar(
        dividerColor: Colors.transparent,
        tabs: [
          Tab(text: m.player.queue),
          Tab(text: m.player.info),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(_TabsHeader oldDelegate) => oldDelegate.color != color;
}
