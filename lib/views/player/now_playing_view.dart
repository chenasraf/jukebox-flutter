import 'dart:math' as math;
import 'dart:ui' as ui;
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/utils/text_direction.dart';

import 'package:jukebox/player/audiobook_kind.dart';
import 'package:jukebox/player/playable.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/player_view_model.dart';
import 'package:jukebox/player/podcast_kind.dart';
import 'package:jukebox/player/sleep_timer.dart';
import 'package:jukebox/player/track_kind.dart';
import 'package:jukebox/player/video_kind.dart';
import 'package:jukebox/services/audiobook_service.dart';
import 'package:jukebox/services/lyrics_service.dart';
import 'package:jukebox/services/podcast_service.dart';
import 'package:jukebox/views/audiobooks/bookmark_widgets.dart';
import 'package:jukebox/views/downloads/book_download_widgets.dart';
import 'package:jukebox/views/downloads/download_widgets.dart';
import 'package:jukebox/views/player/cast_button.dart';
import 'package:jukebox/views/player/chapter_list.dart';
import 'package:jukebox/views/player/cover_colors.dart';
import 'package:jukebox/views/player/cover_swipe.dart';
import 'package:jukebox/views/player/episode_actions.dart';
import 'package:jukebox/views/player/live_indicator.dart';
import 'package:jukebox/views/player/lyrics_view.dart';
import 'package:jukebox/views/player/mini_player.dart';
import 'package:jukebox/views/player/player_controls.dart';
import 'package:jukebox/views/player/player_glide_paint.dart';
import 'package:jukebox/views/player/player_scope.dart';
import 'package:jukebox/views/player/player_sheet.dart';
import 'package:jukebox/views/player/playing_info.dart';
import 'package:jukebox/views/player/queue_list.dart';
import 'package:jukebox/views/player/video_area.dart';
import 'package:jukebox/views/podcasts/episode_details_sheet.dart';
import 'package:jukebox/views/podcasts/podcast_widgets.dart';
import 'package:jukebox/views/radio/radio_widgets.dart';
import 'package:jukebox/widgets/context_menu.dart';

/// Height of the bar Now Playing shrinks into once its tabs reach the top.
const double kCompactPlayerHeight = 72;

const double _tabsHeight = 48;

/// How far above the system's bar at the foot the queue starts fading out.
const double _fadeLead = 24;

const double kCompactCoverSize = kCompactPlayerHeight - 16;

/// Width each control in the compact bar takes.
const double kCompactButtonSize = 40;

/// Icon sizes of the transport in the full player and in the compact bar,
/// for the copies that travel between them.
const double kFullPlaySize = 64;
const double kFullTrackIcon = 30;
const double kFullSkipIcon = 32;
const double kCompactIcon = 24;

/// The narrowest the compact bar lets its title get before it drops controls.
const double _compactTitleMin = 96;

/// Size of the cover in Now Playing on a screen of [screen].
double nowPlayingCoverSize(Size screen) =>
    math.min(screen.width - 64, screen.height * 0.42).clamp(160.0, 420.0);

/// Width of a video in Now Playing on a screen of [screen]: nearly the full
/// width, as tall as a cover at most.
double nowPlayingVideoWidth(Size screen) => math
    .min(screen.width - 32, nowPlayingCoverSize(screen) * kVideoAspect)
    .clamp(160.0, 720.0);

/// Closes Now Playing: the sheet it is open on, or the route it was pushed as.
void closeNowPlaying(BuildContext context) {
  final sheet = context
      .getInheritedWidgetOfExactType<PlayerSheetScope>()
      ?.sheet;
  if (sheet != null) {
    sheet.close();
  } else {
    Navigator.of(context).maybePop();
  }
}

/// The full-screen player on a phone: the cover large, the controls under
/// it, and the queue and the episode's notes in tabs below, all one scroll.
/// Scrolled up to its tabs, the player stays at hand as a compact bar pinned
/// above them. Its colours come from the cover.
class NowPlayingView extends StatefulWidget {
  /// Where a book's chapters, bookmarks and marks come from.
  final AudiobookService? books;

  /// Where a track's lyrics come from.
  final LyricsService? lyrics;

  const NowPlayingView({super.key, this.books, this.lyrics});

  @override
  State<NowPlayingView> createState() => _NowPlayingViewState();
}

class _NowPlayingViewState extends State<NowPlayingView> {
  /// Off the sheet, which otherwise holds it for its own colours too.
  CoverSwipe? _ownSwipe;

  @override
  void dispose() {
    _ownSwipe?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final player = PlayerScope.maybeOf(context);
    final item = player?.current;
    if (player == null || item == null) {
      // Everything was removed from the queue while this was open.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) closeNowPlaying(context);
      });
      return const SizedBox.shrink();
    }
    final swipe =
        PlayerSheetScope.maybeOf(context)?.sheet.coverSwipe ??
        (_ownSwipe ??= CoverSwipe());
    return CoverTheme(
      coverUrl: item.cover,
      swipe: swipe,
      child: _NowPlayingBody(
        player: player,
        swipe: swipe,
        books: widget.books,
        lyrics: widget.lyrics,
      ),
    );
  }
}

class _NowPlayingBody extends StatefulWidget {
  final PlayerController player;
  final CoverSwipe swipe;
  final AudiobookService? books;
  final LyricsService? lyrics;

  const _NowPlayingBody({
    required this.player,
    required this.swipe,
    this.books,
    this.lyrics,
  });

  @override
  State<_NowPlayingBody> createState() => _NowPlayingBodyState();
}

/// What Now Playing's tabs can hold; chapters only for an item with them,
/// bookmarks only for a book, lyrics only for a track.
enum _NowPlayingTab { queue, chapters, bookmarks, lyrics, info }

class _NowPlayingBodyState extends State<_NowPlayingBody>
    with TickerProviderStateMixin {
  List<_NowPlayingTab> _shown = const [
    _NowPlayingTab.queue,
    _NowPlayingTab.info,
  ];
  late TabController _tabs = _controllerFor(_shown);
  ScrollController? _scroll;
  late PlayerSheetAnchors _anchors;
  final _lyricsFollow = LyricsFollow();

  /// The full player's height as laid out, which can be more than the screen
  /// leaves it when the type is large or the screen short.
  double? _fullHeight;

  /// Scroll offset at which the tabs reach the top, under the compact bar.
  double _collapseOffset = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_scroll == null) {
      final scope = PlayerSheetScope.maybeOf(context);
      // On the sheet, the spots are shared with it, for the cover and title
      // to travel from the mini player straight to them.
      _anchors = scope?.anchors ?? PlayerSheetAnchors();
      _scroll = scope == null
          ? ScrollController()
          : PlayerSheetScrollController(scope.sheet);
    }
  }

  @override
  void dispose() {
    _tabs.dispose();
    _scroll?.dispose();
    _lyricsFollow.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (mounted) setState(() {});
  }

  TabController _controllerFor(
    List<_NowPlayingTab> tabs, {
    _NowPlayingTab? keep,
  }) {
    final at = keep == null ? 0 : tabs.indexOf(keep);
    return TabController(
      length: tabs.length,
      initialIndex: at < 0 ? 0 : at,
      vsync: this,
    )..addListener(_onTabChanged);
  }

  /// Puts the Chapters tab in or out as the item playing has chapters or
  /// not, the Bookmarks tab as it is a book or not, and the Lyrics tab as it
  /// is a track or not, staying on the tab that was open where it still
  /// exists.
  void _syncTabs({
    required bool chaptered,
    required bool book,
    required bool track,
  }) {
    final tabs = [
      _NowPlayingTab.queue,
      if (chaptered) _NowPlayingTab.chapters,
      if (book) _NowPlayingTab.bookmarks,
      if (track) _NowPlayingTab.lyrics,
      _NowPlayingTab.info,
    ];
    if (listEquals(tabs, _shown)) return;
    final open = _shown[_tabs.index];
    final old = _tabs;
    _shown = tabs;
    _tabs = _controllerFor(tabs, keep: open);
    // The tab bar lets go of the old controller in this frame's build.
    WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
  }

  void _onFullHeight(double height) {
    if (!mounted) return;
    if (_fullHeight != null && (height - _fullHeight!).abs() < 0.5) return;
    setState(() => _fullHeight = height);
  }

  void _scrollTo(double offset) {
    final scroll = _scroll;
    if (scroll == null || !scroll.hasClients) return;
    final target = offset.clamp(0.0, scroll.position.maxScrollExtent);
    if (MediaQuery.disableAnimationsOf(context)) {
      scroll.jumpTo(target);
    } else {
      scroll.animateTo(
        target,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    }
  }

  /// Brings the tab's content up under the pinned tabs, once it is laid out.
  void _showTab(int index) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _scrollTo(_collapseOffset);
    });
  }

  @override
  Widget build(BuildContext context) {
    final player = widget.player;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final view = PlayerViewModel.of(player, player.position.value);
    final media = MediaQuery.of(context);
    final viewport = media.size.height - media.padding.top;
    // What the gesture line or the navigation buttons cover at the foot of
    // the screen. The gesture inset is left out: on gesture navigation it
    // reaches higher than anything drawn there.
    final bottomInset = media.viewPadding.bottom;
    final fade = bottomInset + _fadeLead;
    // The open player's tabs end where the system's bar begins.
    final minFull = math.max(
      kCompactPlayerHeight + 1,
      viewport - _tabsHeight - bottomInset,
    );
    final fullExtent = math.max(minFull, _fullHeight ?? 0);
    _collapseOffset = fullExtent - kCompactPlayerHeight;
    final episode = episodeOf(view.item);
    _syncTabs(
      chaptered: player.chapters.isNotEmpty,
      book: player.currentBookId != null,
      track: player.currentTrack != null,
    );
    final tab = _shown[_tabs.index];

    // On the sheet, the sheet itself is the background, growing out of the
    // mini player's.
    final onSheet = PlayerSheetScope.maybeOf(context) != null;
    return Material(
      color: onSheet ? Colors.transparent : cs.surface,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (!onSheet)
            NowPlayingBackdrop(coverUrl: view.coverUrl, swipe: widget.swipe),
          SafeArea(
            bottom: false,
            child: CustomScrollView(
              controller: _scroll,
              physics: _SnapToCollapse(
                collapseOffset: () => _collapseOffset,
                parent: const AlwaysScrollableScrollPhysics(),
              ),
              slivers: [
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _PlayerHeader(
                    maxHeight: fullExtent,
                    player: player,
                    anchors: _anchors,
                    view: view,
                    coverSize: nowPlayingCoverSize(media.size),
                    full: _ReportsHeight(
                      onHeight: _onFullHeight,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: minFull),
                        child: _PlayerSection(
                          player: player,
                          view: view,
                          swipe: widget.swipe,
                          books: widget.books,
                        ),
                      ),
                    ),
                    compact: NowPlayingCompactBar(
                      player: player,
                      view: view,
                      onExpand: () => _scrollTo(0),
                    ),
                  ),
                ),
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _TabsHeader(
                    color: cs.surface,
                    controller: _tabs,
                    tabs: _shown,
                    onTap: _showTab,
                  ),
                ),
                // The last row scrolls up clear of the fade.
                SliverPadding(
                  padding: EdgeInsets.only(bottom: fade),
                  sliver: switch (tab) {
                    _NowPlayingTab.queue => QueueList.sliver(player: player),
                    _NowPlayingTab.chapters => ChapterList.sliver(
                      player: player,
                      service: widget.books,
                    ),
                    _NowPlayingTab.bookmarks => BookmarkList.sliver(
                      player: player,
                      service: widget.books,
                    ),
                    _NowPlayingTab.lyrics => LyricsView.sliver(
                      player: player,
                      service: widget.lyrics,
                      follow: _lyricsFollow,
                      followFrom: () => _collapseOffset,
                    ),
                    _NowPlayingTab.info => SliverToBoxAdapter(
                      child: episode != null
                          ? EpisodeDetails(
                              key: ValueKey(episode.id),
                              episode: episode,
                              showPlaybackButtons: false,
                              scrolls: false,
                            )
                          : PlayingInfo(player: player, service: widget.books),
                    ),
                  },
                ),
                _SliverReach(offset: _collapseOffset),
              ],
            ),
          ),
          // The queue and notes fade into the background before the system's
          // bar at the foot, which they'd otherwise run under. The fade only
          // reaches up as far as the tabs have risen clear of it: with the
          // player open it is solid under them, so nothing of the queue shows.
          AnimatedBuilder(
            animation: _scroll!,
            builder: (context, _) {
              final offset = _scroll!.hasClients ? _scroll!.offset : 0.0;
              final tabsBottom =
                  media.padding.top +
                  math.max(kCompactPlayerHeight, fullExtent - offset) +
                  _tabsHeight;
              final lead = (media.size.height - bottomInset - tabsBottom).clamp(
                0.0,
                _fadeLead,
              );
              final height = bottomInset + lead;
              // The backdrop ends in the surface colour at the foot, on the
              // sheet and off it, so the fade dissolves into exactly that.
              final background = cs.surface;
              return Positioned(
                key: const ValueKey('now-playing-bottom-fade'),
                left: 0,
                right: 0,
                bottom: 0,
                height: height,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          background.withValues(alpha: lead > 0 ? 0 : 1),
                          background,
                        ],
                        stops: [0, height > 0 ? lead / height : 0],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          if (tab == _NowPlayingTab.lyrics)
            PositionedDirectional(
              start: 0,
              end: 0,
              bottom: fade + 8,
              child: Center(child: LyricsFollowChip(follow: _lyricsFollow)),
            ),
        ],
      ),
    );
  }
}

/// Now Playing's background: the cover blurred, under a wash of the surface
/// that keeps text readable over any cover, in either brightness.
class NowPlayingBackdrop extends StatelessWidget {
  final String? coverUrl;

  /// A swipe on the cover, whose incoming cover fades in over this one.
  final CoverSwipe? swipe;

  const NowPlayingBackdrop({super.key, required this.coverUrl, this.swipe});

  static Widget _blurred(ImageProvider cover) => ImageFiltered(
    imageFilter: ui.ImageFilter.blur(sigmaX: 48, sigmaY: 48),
    child: Image(
      image: cover,
      fit: BoxFit.cover,
      gaplessPlayback: true,
      errorBuilder: (_, _, _) => const SizedBox.shrink(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final cover = coverImageProvider(coverUrl);
    final swipe = this.swipe;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (cover != null) _blurred(cover),
        if (swipe != null)
          ListenableBuilder(
            listenable: swipe,
            builder: (context, _) {
              final incoming = coverImageProvider(swipe.toward?.cover);
              if (incoming == null) return const SizedBox.shrink();
              return Opacity(opacity: swipe.t, child: _blurred(incoming));
            },
          ),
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
      ],
    );
  }
}

/// Keeps Now Playing from resting part way between the full player and its
/// tabs pinned under the compact bar: a gesture let go in between carries on
/// to the end it was flung towards, or else the nearer one. Past the pinned
/// point the queue and notes scroll freely.
class _SnapToCollapse extends ScrollPhysics {
  final double Function() collapseOffset;

  /// A release slower than this, in logical pixels a second, goes to the
  /// nearer end rather than the way it was moving.
  static const double _flingVelocity = 300;

  const _SnapToCollapse({required this.collapseOffset, super.parent});

  // Pulled down from its top, this scroll moves the sheet, which a short
  // flick has to be able to close.
  @override
  double get minFlingDistance => kSheetFlingDistance;

  @override
  _SnapToCollapse applyTo(ScrollPhysics? ancestor) => _SnapToCollapse(
    collapseOffset: collapseOffset,
    parent: buildParent(ancestor),
  );

  @override
  Simulation? createBallisticSimulation(
    ScrollMetrics position,
    double velocity,
  ) {
    final natural = super.createBallisticSimulation(position, velocity);
    final edge = collapseOffset();
    if (edge <= 0 || position.outOfRange) return natural;
    final tolerance = toleranceFor(position);
    final from = position.pixels;
    final rest = natural?.x(double.maxFinite) ?? from;
    final double target;
    if (from > edge + tolerance.distance) {
      if (rest >= edge) return natural;
      target = rest < edge / 2 ? 0 : edge;
    } else if (velocity.abs() >= _flingVelocity) {
      target = velocity > 0 ? edge : 0;
    } else {
      target = from < edge / 2 ? 0 : edge;
    }
    if ((target - from).abs() <= tolerance.distance && natural == null) {
      return null;
    }
    return ScrollSpringSimulation(
      spring,
      from,
      target,
      velocity,
      tolerance: tolerance,
    );
  }
}

/// The player at the head of Now Playing: full while there is room, shrinking
/// into the compact bar as the tabs are scrolled up to the top, where the bar
/// then stays pinned. Step for step with the scroll, the full player's area
/// shrinks into the bar's card, its colour and corners blending into the
/// bar's, and everything the two share (cover, title, subtitle, progress,
/// play/pause and the transport the bar has room for) travels from its spot
/// in the full player to its spot in the bar. The rest of the full player
/// fades away.
class _PlayerHeader extends SliverPersistentHeaderDelegate {
  final double maxHeight;
  final PlayerController player;
  final PlayerSheetAnchors anchors;
  final PlayerViewModel view;
  final double coverSize;
  final Widget full;
  final Widget compact;

  _PlayerHeader({
    required this.maxHeight,
    required this.player,
    required this.anchors,
    required this.view,
    required this.coverSize,
    required this.full,
    required this.compact,
  });

  @override
  double get minExtent => kCompactPlayerHeight;

  @override
  double get maxExtent => maxHeight;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    final range = maxExtent - minExtent;
    final collapse = range <= 0 ? 1.0 : (shrinkOffset / range).clamp(0.0, 1.0);
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final shown = NowPlayingCompactBar.controlsFor(
      MediaQuery.sizeOf(context).width,
    );
    final full = anchors.full;
    final compact = anchors.compact;
    final extent = math.max(minExtent, maxExtent - shrinkOffset);
    // The full player scrolls away under the travelling copies, which start
    // from where its spots sit before any scrolling.
    final home = Offset(0, shrinkOffset);
    GlideSpot fromSpot(GlobalKey key) => (key, home);
    GlideSpot toSpot(GlobalKey key) => (key, Offset.zero);
    Widget icon(
      GlobalKey from,
      GlobalKey to,
      IconData icon, {
      required double fromSize,
      required double toSize,
      required Color color,
      String? label,
    }) => glideIcon(
      key: ValueKey('glide-${icon.codePoint}'),
      from: GlideIconEnd(fromSpot(from), iconSize: fromSize, color: color),
      to: GlideIconEnd(toSpot(to), iconSize: toSize, color: color),
      t: collapse,
      icon: () => icon,
      label: label,
    );
    Color enabled(bool on) =>
        on ? cs.onSurfaceVariant : cs.onSurface.withValues(alpha: 0.38);
    final skips = view.skips;

    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
        if (collapse > 0)
          Positioned(
            key: const ValueKey('compact-background'),
            left: 0,
            right: 0,
            top: 0,
            height: lerpDouble(extent, minExtent, collapse),
            child: Material(
              color: Color.lerp(
                cs.surface.withValues(alpha: 0),
                miniPlayerBackground(cs),
                collapse,
              ),
              elevation: 3 * collapse,
              shadowColor: Colors.black45,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(16 * collapse),
              ),
            ),
          ),
        if (collapse < 1)
          Positioned(
            key: const ValueKey('full'),
            top: -shrinkOffset,
            left: 0,
            right: 0,
            height: maxExtent,
            child: Opacity(
              opacity: (1 - 1.5 * collapse).clamp(0.0, 1.0),
              child: PlayerGlideScope(
                anchors: anchors,
                hidden: collapse > 0,
                // What the bar has no room for fades with the rest.
                keep: {
                  if (!shown.track) ...[full.previous, full.next],
                  if (!shown.skips) ...[full.skipBack, full.skipForward],
                },
                child: OverflowBox(
                  alignment: Alignment.topCenter,
                  minHeight: 0,
                  maxHeight: double.infinity,
                  child: this.full,
                ),
              ),
            ),
          ),
        if (collapse > 0)
          Positioned(
            key: const ValueKey('compact'),
            left: 0,
            right: 0,
            top: 0,
            height: minExtent,
            child: PlayerGlideScope(
              anchors: anchors,
              hidden: collapse < 1,
              child: this.compact,
            ),
          ),
        if (collapse > 0 && collapse < 1)
          Positioned.fill(
            key: const ValueKey('now-playing-hero'),
            child: IgnorePointer(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  glideProgress(
                    key: const ValueKey('glide-progress'),
                    player: player,
                    from: GlideProgressEnd.slider(
                      fromSpot(full.progress),
                      elapsed: fromSpot(full.elapsed),
                      remaining: fromSpot(full.remaining),
                    ),
                    to: GlideProgressEnd.line(toSpot(compact.progress)),
                    t: collapse,
                    extras: (1 - collapse / 0.2).clamp(0.0, 1.0),
                    theme: theme,
                    direction: Directionality.of(context),
                  ),
                  glidePlay(
                    key: const ValueKey('glide-play'),
                    player: player,
                    from: fullPlayEnd(cs, fromSpot(full.play)),
                    to: compactPlayEnd(cs, toSpot(compact.play)),
                    t: collapse,
                  ),
                  if (shown.track) ...[
                    icon(
                      full.previous,
                      compact.previous,
                      Icons.skip_previous_rounded,
                      fromSize: kFullTrackIcon,
                      toSize: kCompactIcon,
                      color: enabled(view.canPrevious),
                    ),
                    icon(
                      full.next,
                      compact.next,
                      Icons.skip_next_rounded,
                      fromSize: kFullTrackIcon,
                      toSize: kCompactIcon,
                      color: enabled(view.canNext),
                    ),
                  ],
                  if (shown.skips && skips != null) ...[
                    icon(
                      full.skipBack,
                      compact.skipBack,
                      Icons.rotate_left_rounded,
                      fromSize: kFullSkipIcon,
                      toSize: kCompactIcon,
                      color: cs.onSurface,
                      label: '${skips.back}',
                    ),
                    icon(
                      full.skipForward,
                      compact.skipForward,
                      Icons.rotate_right_rounded,
                      fromSize: kFullSkipIcon,
                      toSize: kCompactIcon,
                      color: cs.onSurface,
                      label: '${skips.forward}',
                    ),
                  ],
                  GlideLayer(
                    t: collapse,
                    items: [
                      GlideItem(
                        from: anchors.full.cover,
                        fromShift: home,
                        to: anchors.compact.cover,
                        size: coverSize,
                        fromAspect: isVideoItem(view.item) ? kVideoAspect : 1,
                        child: PodcastCover.ofKind(
                          view.item?.kind,
                          url: view.coverUrl,
                          radius: scaledCoverRadius(
                            from: (20, coverSize),
                            to: (10, kCompactCoverSize),
                            t: collapse,
                            drawnAt: coverSize,
                          ),
                          iconSize: 96,
                        ),
                      ),
                      GlideItem(
                        from: anchors.full.title,
                        fromShift: home,
                        to: anchors.compact.title,
                        child: GlideText(
                          view.title,
                          from: NowPlayingTitle.titleStyle(theme),
                          to: NowPlayingCompactBar.titleStyle(theme),
                          t: collapse,
                          fromLines: 2,
                          toLines: 1,
                          fromCentered: true,
                        ),
                      ),
                      if (view.subtitle.isNotEmpty)
                        GlideItem(
                          from: anchors.full.subtitle,
                          fromShift: home,
                          to: anchors.compact.subtitle,
                          child: GlideText(
                            view.subtitle,
                            from: NowPlayingTitle.subtitleStyle(theme),
                            to: NowPlayingCompactBar.subtitleStyle(theme),
                            t: collapse,
                            fromCentered: true,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  @override
  bool shouldRebuild(_PlayerHeader oldDelegate) => true;
}

/// The play/pause copy, its icon following the playing as it travels.
Widget glidePlay({
  Key? key,
  required PlayerController player,
  required GlideIconEnd from,
  required GlideIconEnd to,
  required double t,
}) => glideIcon(
  key: key,
  from: from,
  to: to,
  t: t,
  repaint: player,
  icon: () => PlayerViewModel.of(player, player.position.value).playing
      ? Icons.pause_rounded
      : Icons.play_arrow_rounded,
);

/// The big round play/pause of the full player.
GlideIconEnd fullPlayEnd(ColorScheme cs, GlideSpot spot) => GlideIconEnd(
  spot,
  iconSize: kFullPlaySize * 0.6,
  color: cs.onPrimary,
  fill: cs.primary,
);

/// The compact bar's play/pause.
GlideIconEnd compactPlayEnd(ColorScheme cs, GlideSpot spot) =>
    GlideIconEnd(spot, iconSize: kCompactButtonSize * 0.6, color: cs.primary);

/// Now Playing shrunk to a bar above its tabs: cover, title, play/pause, and
/// previous/next and the skips for as many as the width leaves room for. A
/// tap on it brings the full player back; a drag closes the sheet.
class NowPlayingCompactBar extends StatelessWidget {
  final PlayerController player;
  final PlayerViewModel view;
  final VoidCallback onExpand;

  const NowPlayingCompactBar({
    super.key,
    required this.player,
    required this.view,
    required this.onExpand,
  });

  static TextStyle? titleStyle(ThemeData theme) => theme.textTheme.titleSmall;

  static TextStyle? subtitleStyle(ThemeData theme) => theme.textTheme.bodySmall
      ?.copyWith(color: theme.colorScheme.onSurfaceVariant);

  static const _padding = EdgeInsetsDirectional.fromSTEB(12, 8, 4, 8);

  /// Which controls a bar [width] across has room for, besides play/pause:
  /// previous/next, and the skips too.
  static ({bool track, bool skips}) controlsFor(double width) {
    final room =
        width - _padding.horizontal - kCompactCoverSize - 12 - _compactTitleMin;
    final fits = (room / kCompactButtonSize).floor();
    return (track: fits >= 3, skips: fits >= 5);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final sheet = PlayerSheetScope.maybeOf(context)?.sheet;
    Widget spot(GlobalKey Function(GlideSpots s) key, Widget child) =>
        PlayerSheetGlideTarget(anchor: (a) => key(a.compact), child: child);
    Widget bar = Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onExpand,
        child: Stack(
          children: [
            Padding(
              padding: _padding,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final shown = controlsFor(
                    constraints.maxWidth + _padding.horizontal,
                  );
                  final track = shown.track;
                  final intervals = view.skips;
                  final skips = shown.skips && intervals != null;
                  return Theme(
                    data: theme.copyWith(visualDensity: VisualDensity.compact),
                    child: Row(
                      children: [
                        PlayerSheetGlideTarget(
                          anchor: (a) => a.compact.cover,
                          child: SizedBox.square(
                            dimension: kCompactCoverSize,
                            child: PodcastCover.ofKind(
                              view.item?.kind,
                              url: view.coverUrl,
                              radius: 10,
                              iconSize: 24,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              PlayerSheetGlideTarget(
                                anchor: (a) => a.compact.title,
                                child: Text(
                                  view.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: titleStyle(theme),
                                ),
                              ),
                              if (view.subtitle.isNotEmpty || view.live)
                                LiveLine(
                                  live: view.live,
                                  child: PlayerSheetGlideTarget(
                                    anchor: (a) => a.compact.subtitle,
                                    child: Text(
                                      view.subtitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: subtitleStyle(theme),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                        if (track)
                          spot(
                            (s) => s.previous,
                            IconButton(
                              tooltip: m.player.previous,
                              onPressed: view.canPrevious
                                  ? player.previous
                                  : null,
                              icon: const Icon(Icons.skip_previous_rounded),
                            ),
                          ),
                        if (skips)
                          spot(
                            (s) => s.skipBack,
                            SkipButton(
                              forward: false,
                              seconds: intervals.back,
                              onPressed: player.skipBack,
                              size: kCompactIcon,
                            ),
                          ),
                        spot(
                          (s) => s.play,
                          PlayPauseButton(
                            player: player,
                            view: view,
                            size: kCompactButtonSize,
                            foreground: cs.primary,
                          ),
                        ),
                        if (skips)
                          spot(
                            (s) => s.skipForward,
                            SkipButton(
                              forward: true,
                              seconds: intervals.forward,
                              onPressed: player.skipForward,
                              size: kCompactIcon,
                            ),
                          ),
                        if (track)
                          spot(
                            (s) => s.next,
                            IconButton(
                              tooltip: m.player.next,
                              onPressed: view.canNext ? player.next : null,
                              icon: const Icon(Icons.skip_next_rounded),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
            PositionedDirectional(
              start: 12,
              end: 12,
              bottom: 3,
              child: spot(
                (s) => s.progress,
                PlayerProgressLine(color: cs.primary),
              ),
            ),
          ],
        ),
      ),
    );
    if (sheet != null) {
      bar = PlayerSheetDragArea(sheet: sheet, child: bar);
    }
    return bar;
  }
}

class _PlayerSection extends StatelessWidget {
  final PlayerController player;
  final PlayerViewModel view;
  final CoverSwipe swipe;
  final AudiobookService? books;

  const _PlayerSection({
    required this.player,
    required this.view,
    required this.swipe,
    this.books,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final coverSize = nowPlayingCoverSize(MediaQuery.sizeOf(context));

    return Padding(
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
                  onPressed: () => closeNowPlaying(context),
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
                SavePlayingStation(player: player),
                CastButton(color: cs.onSurfaceVariant),
                _NowPlayingMenu(player: player),
              ],
            ),
          ),
          const SizedBox(height: 16),
          _CoverPager(player: player, swipe: swipe, coverSize: coverSize),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 24),
            child: _SwipedTitle(view: view, swipe: swipe),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 8),
            child: PlayerSeekBar(
              player: player,
              color: cs.primary,
              spots: (a) => a.full,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 8),
            child: TransportRow(
              player: player,
              view: view,
              accent: cs.primary,
              onAccent: cs.onPrimary,
              spots: (a) => a.full,
            ),
          ),
          const SizedBox(height: 8),
          PlayerViewBuilder(
            followPosition: view.sleepMode != SleepMode.off,
            builder: (context, player, live) => Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ShuffleButton(
                  player: player,
                  view: live,
                  color: cs.onSurfaceVariant,
                ),
                if (live.speedAdjustable)
                  SpeedButton(player: player, view: live),
                if (isVideoItem(live.item))
                  SubtitlesButton(color: cs.onSurfaceVariant),
                SleepTimerButton(player: player, view: live),
                if (player.currentBookId != null)
                  BookmarkButton(player: player, service: books),
                RepeatButton(
                  player: player,
                  view: live,
                  color: cs.onSurfaceVariant,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

/// The cover, between the previous and next items' covers: a tap plays or
/// pauses, a swipe moves to the item swiped in. The move happens only once
/// the swipe settles on the other page, so a swipe let go of short of it
/// springs back without touching playback.
class _CoverPager extends StatelessWidget {
  final PlayerController player;
  final CoverSwipe swipe;
  final double coverSize;

  const _CoverPager({
    required this.player,
    required this.swipe,
    required this.coverSize,
  });

  @override
  Widget build(BuildContext context) {
    final current = player.current;
    if (current == null) return const SizedBox.shrink();
    final previous = player.preceding;
    // Keyed by what's current and whether there's a page before it, so each
    // move starts afresh on the new current item's page.
    return _CoverPages(
      key: ValueKey('${current.key}:${previous != null}'),
      player: player,
      swipe: swipe,
      current: current,
      previous: previous,
      next: player.upcoming,
      coverSize: coverSize,
    );
  }
}

class _CoverPages extends StatefulWidget {
  final PlayerController player;
  final CoverSwipe swipe;
  final Playable current;
  final Playable? previous;
  final Playable? next;
  final double coverSize;

  const _CoverPages({
    super.key,
    required this.player,
    required this.swipe,
    required this.current,
    required this.previous,
    required this.next,
    required this.coverSize,
  });

  @override
  State<_CoverPages> createState() => _CoverPagesState();
}

class _CoverPagesState extends State<_CoverPages> {
  late final int _home = widget.previous == null ? 0 : 1;
  late final _pages = PageController(initialPage: _home)..addListener(_report);
  bool _moving = false;

  @override
  void initState() {
    super.initState();
    // A swipe that just moved here still reads as fully on this item, which
    // looks the same; it is let go of once this page is up.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) widget.swipe.update(null, 0);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // The neighbours' colours and backdrops ready before a swipe shows them.
    for (final item in [widget.previous, widget.next]) {
      if (item == null) continue;
      warmCoverColors(context, item.cover);
      final image = coverImageProvider(item.cover);
      if (image != null) {
        precacheImage(image, context, onError: (_, _) {});
      }
    }
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _report() {
    if (!_pages.hasClients || !_pages.position.haveDimensions) return;
    final page = _pages.page;
    if (page == null) return;
    final d = page - _home;
    final toward = d < 0
        ? widget.previous
        : d > 0
        ? widget.next
        : null;
    widget.swipe.update(toward, d.abs());
  }

  bool _onScrollEnd(ScrollEndNotification notification) {
    final page = _pages.page?.round();
    if (!_moving && page != null && page != _home) _move(back: page < _home);
    return false;
  }

  Future<void> _move({required bool back}) async {
    setState(() => _moving = true);
    final player = widget.player;
    await (back ? player.previousItem() : player.nextItem());
    // Moved, this page gives way to the new current item's. Still here, the
    // item it showed was no longer there to move to.
    if (!mounted) return;
    setState(() => _moving = false);
    if (_pages.hasClients) {
      await _pages.animateToPage(
        _home,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOutCubic,
      );
    }
  }

  Widget _framed({required double width, required Widget child}) => Container(
    width: width,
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
    child: child,
  );

  Widget _cover(Playable item, double size) => _framed(
    width: size,
    child: PodcastCover.ofKind(
      item.kind,
      url: item.cover,
      radius: 20,
      iconSize: 96,
    ),
  );

  Widget _currentPage(double coverSize, double videoWidth) {
    final player = widget.player;
    final item = widget.current;
    if (isVideoItem(item)) {
      return PlayerSheetGlideTarget(
        anchor: (a) => a.full.cover,
        child: _framed(
          width: videoWidth,
          child: VideoArea(player: player, width: videoWidth, radius: 20),
        ),
      );
    }
    final playing = PlayerViewModel.of(player, player.position.value).playing;
    return PlayerSheetGlideTarget(
      anchor: (a) => a.full.cover,
      child: Semantics(
        button: true,
        label: playing ? m.player.pause : m.player.play,
        child: _framed(
          width: coverSize,
          child: _TapToPlay(
            playing: playing,
            onTap: player.togglePlay,
            child: PodcastCover.ofKind(
              item.kind,
              url: item.cover,
              radius: 20,
              iconSize: 96,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final videoWidth = nowPlayingVideoWidth(screen);
    final height = isVideoItem(widget.current)
        ? videoWidth / kVideoAspect
        : widget.coverSize;
    final neighbourSize = math.min(widget.coverSize, height);
    final pages = [
      if (widget.previous case final previous?) _cover(previous, neighbourSize),
      _currentPage(widget.coverSize, videoWidth),
      if (widget.next case final next?) _cover(next, neighbourSize),
    ];
    return SizedBox(
      height: height,
      // Clipped at the sides only: the cover's shadow reaches below it.
      child: ClipRect(
        clipper: const _SidesOnly(bleed: 48),
        child: NotificationListener<ScrollEndNotification>(
          onNotification: _onScrollEnd,
          child: PageView(
            controller: _pages,
            clipBehavior: Clip.none,
            physics: _moving ? const NeverScrollableScrollPhysics() : null,
            children: [for (final page in pages) Center(child: page)],
          ),
        ),
      ),
    );
  }
}

/// The cover as a button: a ripple on tap, and the icon of what the tap did
/// (pause or play) popping up over it and fading.
class _TapToPlay extends StatefulWidget {
  final bool playing;
  final VoidCallback onTap;
  final Widget child;

  const _TapToPlay({
    required this.playing,
    required this.onTap,
    required this.child,
  });

  @override
  State<_TapToPlay> createState() => _TapToPlayState();
}

class _TapToPlayState extends State<_TapToPlay>
    with SingleTickerProviderStateMixin {
  late final _flash = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );

  /// What the last tap did: paused when true.
  bool _paused = false;

  @override
  void dispose() {
    _flash.dispose();
    super.dispose();
  }

  void _onTap() {
    setState(() => _paused = widget.playing);
    widget.onTap();
    if (!MediaQuery.disableAnimationsOf(context)) _flash.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(20);
    return Stack(
      alignment: Alignment.center,
      children: [
        widget.child,
        Positioned.fill(
          child: Material(
            type: MaterialType.transparency,
            borderRadius: radius,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: _onTap,
              splashColor: Colors.white24,
              highlightColor: Colors.white10,
            ),
          ),
        ),
        IgnorePointer(
          child: AnimatedBuilder(
            animation: _flash,
            builder: (context, _) {
              final t = _flash.value;
              if (t == 0 || t == 1) return const SizedBox.shrink();
              final grow = Curves.easeOutBack.transform(
                (t / 0.35).clamp(0.0, 1.0),
              );
              final fade =
                  1 -
                  Curves.easeIn.transform(((t - 0.45) / 0.55).clamp(0.0, 1.0));
              return Opacity(
                opacity: fade,
                child: Transform.scale(
                  scale: 0.6 + 0.4 * grow,
                  child: Container(
                    padding: const EdgeInsetsDirectional.all(18),
                    decoration: const BoxDecoration(
                      color: Colors.black45,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _paused ? Icons.pause_rounded : Icons.play_arrow_rounded,
                      size: 56,
                      color: Colors.white,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _SidesOnly extends CustomClipper<Rect> {
  final double bleed;

  const _SidesOnly({required this.bleed});

  @override
  Rect getClip(Size size) =>
      Rect.fromLTRB(0, -bleed, size.width, size.height + bleed);

  @override
  bool shouldReclip(_SidesOnly oldClipper) => oldClipper.bleed != bleed;
}

/// [NowPlayingTitle], handing over to the title of the item a swipe brings
/// in: the current one fades out over the first half of the swipe, the
/// incoming one in over the second.
class _SwipedTitle extends StatelessWidget {
  final PlayerViewModel view;
  final CoverSwipe swipe;

  const _SwipedTitle({required this.view, required this.swipe});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: swipe,
    builder: (context, current) {
      final toward = swipe.toward;
      final t = swipe.t;
      if (toward == null || t < 0.5) {
        return Opacity(opacity: (1 - 2 * t).clamp(0.0, 1.0), child: current);
      }
      final theme = Theme.of(context);
      final title = toward.displayTitle;
      final subtitle = toward.subtitle ?? '';
      return Opacity(
        opacity: (2 * t - 1).clamp(0.0, 1.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Directionality(
              textDirection: detectTextDirection(title),
              child: Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: NowPlayingTitle.titleStyle(theme),
              ),
            ),
            if (subtitle.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: NowPlayingTitle.subtitleStyle(theme),
              ),
            ],
          ],
        ),
      );
    },
    child: NowPlayingTitle(view: view),
  );
}

/// The title, podcast and any failure to play, as Now Playing shows them.
class NowPlayingTitle extends StatelessWidget {
  final PlayerViewModel view;

  const NowPlayingTitle({super.key, required this.view});

  static TextStyle? titleStyle(ThemeData theme) => theme.textTheme.titleLarge;

  static TextStyle? subtitleStyle(ThemeData theme) =>
      theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        PlayerSheetGlideTarget(
          anchor: (a) => a.full.title,
          child: Directionality(
            textDirection: detectTextDirection(view.title),
            child: Text(
              view.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: titleStyle(theme),
            ),
          ),
        ),
        if (view.subtitle.isNotEmpty) ...[
          const SizedBox(height: 4),
          PlayerSheetGlideTarget(
            anchor: (a) => a.full.subtitle,
            child: Text(
              view.subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: subtitleStyle(theme),
            ),
          ),
        ],
        if (view.failed) ...[
          const SizedBox(height: 8),
          Text(
            view.failedMessage,
            style: theme.textTheme.bodySmall?.copyWith(color: cs.error),
          ),
          // A broadcast that kept dropping is offered again outright.
          if (view.live && !view.gone)
            TextButton.icon(
              key: const ValueKey('live-retry'),
              onPressed: PlayerScope.read(context)?.play,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(m.common.retry),
            ),
        ],
      ],
    );
  }
}

/// The ⋮ at the top of Now Playing, with what can be done to the episode or
/// book playing beyond playing it.
class _NowPlayingMenu extends StatelessWidget {
  final PlayerController player;

  const _NowPlayingMenu({required this.player});

  List<ContextMenuAction> _actions(BuildContext context) {
    final episode = player.currentEpisode;
    if (episode != null) {
      // The cached lists follow listening and marks made since the episode
      // was queued, which the player's copy doesn't.
      final podcasts = PodcastService.instance;
      return [
        ?downloadMenuAction(context, episode),
        ...episodePlayedActions(
          podcasts.cachedEpisode(episode) ?? episode,
          service: podcasts,
        ),
      ];
    }
    final bookId = player.currentBookId;
    if (bookId != null) return [?bookDownloadMenuAction(context, bookId)];
    return const [];
  }

  @override
  Widget build(BuildContext context) {
    if (_actions(context).isEmpty) return const SizedBox(width: 48);
    return Builder(
      builder: (anchor) => IconButton(
        tooltip: m.player.moreActions,
        icon: const Icon(Icons.more_vert_rounded),
        onPressed: () {
          // Read when opened, so it reflects a download that finished or a
          // mark made while the page was open.
          final actions = _actions(context);
          if (actions.isEmpty) return;
          showContextMenuBelow(anchor, actions);
        },
      ),
    );
  }
}

class _TabsHeader extends SliverPersistentHeaderDelegate {
  final Color color;
  final TabController controller;
  final List<_NowPlayingTab> tabs;
  final ValueChanged<int> onTap;

  _TabsHeader({
    required this.color,
    required this.controller,
    required this.tabs,
    required this.onTap,
  });

  @override
  double get minExtent => _tabsHeight;

  @override
  double get maxExtent => _tabsHeight;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlaps) {
    return ColoredBox(
      color: overlaps ? color : Colors.transparent,
      child: TabBar(
        controller: controller,
        onTap: onTap,
        dividerColor: Colors.transparent,
        tabs: [
          for (final tab in tabs)
            Tab(
              text: switch (tab) {
                _NowPlayingTab.queue => m.player.queue,
                _NowPlayingTab.chapters => m.audiobooks.chapters,
                _NowPlayingTab.bookmarks => m.audiobooks.bookmarks,
                _NowPlayingTab.lyrics => m.player.lyrics,
                _NowPlayingTab.info => m.player.info,
              },
            ),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(_TabsHeader oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.controller != controller ||
      oldDelegate.tabs != tabs ||
      oldDelegate.onTap != onTap;
}

/// Reports its child's laid-out height after each layout that changes it.
class _ReportsHeight extends SingleChildRenderObjectWidget {
  final ValueChanged<double> onHeight;

  const _ReportsHeight({required this.onHeight, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderReportsHeight(onHeight);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderReportsHeight renderObject,
  ) => renderObject.onHeight = onHeight;
}

class _RenderReportsHeight extends RenderProxyBox {
  ValueChanged<double> onHeight;
  double? _reported;

  _RenderReportsHeight(this.onHeight);

  @override
  void performLayout() {
    super.performLayout();
    final height = size.height;
    if (height == _reported) return;
    _reported = height;
    SchedulerBinding.instance.addPostFrameCallback((_) => onHeight(height));
  }
}

/// Room at the end of the scroll for it to reach [offset] whatever the tab
/// holds, so a short queue can still bring the tabs up to the top.
class _SliverReach extends LeafRenderObjectWidget {
  final double offset;

  const _SliverReach({required this.offset});

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderSliverReach(offset);

  @override
  void updateRenderObject(BuildContext context, _RenderSliverReach r) =>
      r.offset = offset;
}

class _RenderSliverReach extends RenderSliver {
  double _offset;

  _RenderSliverReach(this._offset);

  set offset(double value) {
    if (value == _offset) return;
    _offset = value;
    markNeedsLayout();
  }

  @override
  void performLayout() {
    final extent = math.max(
      0.0,
      _offset +
          constraints.viewportMainAxisExtent -
          constraints.precedingScrollExtent,
    );
    final paintExtent = calculatePaintOffset(constraints, from: 0, to: extent);
    geometry = SliverGeometry(
      scrollExtent: extent,
      paintExtent: paintExtent,
      maxPaintExtent: extent,
    );
  }
}
