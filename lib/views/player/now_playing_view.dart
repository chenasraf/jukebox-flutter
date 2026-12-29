import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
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
import 'package:jukebox/views/player/player_sheet.dart';
import 'package:jukebox/views/player/queue_list.dart';
import 'package:jukebox/views/podcasts/episode_details_sheet.dart';
import 'package:jukebox/views/podcasts/podcast_widgets.dart';
import 'package:jukebox/widgets/context_menu.dart';

/// Height of the bar Now Playing shrinks into once its tabs reach the top.
const double kCompactPlayerHeight = 72;

const double _tabsHeight = 48;

const double _compactCover = kCompactPlayerHeight - 16;

/// Width each control in the compact bar takes.
const double _compactButton = 40;

/// The narrowest the compact bar lets its title get before it drops controls.
const double _compactTitleMin = 96;

/// Size of the cover in Now Playing on a screen of [screen].
double nowPlayingCoverSize(Size screen) =>
    math.min(screen.width - 64, screen.height * 0.42).clamp(160.0, 420.0);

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
class NowPlayingView extends StatelessWidget {
  const NowPlayingView({super.key});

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
    return CoverTheme(
      coverUrl: item.cover,
      child: _NowPlayingBody(player: player),
    );
  }
}

class _NowPlayingBody extends StatefulWidget {
  final PlayerController player;

  const _NowPlayingBody({required this.player});

  @override
  State<_NowPlayingBody> createState() => _NowPlayingBodyState();
}

class _NowPlayingBodyState extends State<_NowPlayingBody>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs = TabController(length: 2, vsync: this)
    ..addListener(_onTabChanged);
  ScrollController? _scroll;
  late PlayerSheetAnchors _anchors;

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
    super.dispose();
  }

  void _onTabChanged() {
    if (mounted) setState(() {});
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
    final cover = coverImageProvider(view.coverUrl);
    final media = MediaQuery.of(context);
    final viewport = media.size.height - media.padding.top;
    final minFull = math.max(kCompactPlayerHeight + 1, viewport - _tabsHeight);
    final fullExtent = math.max(minFull, _fullHeight ?? 0);
    _collapseOffset = fullExtent - kCompactPlayerHeight;
    // Clears the gesture line or the navigation buttons, whichever the
    // system draws over the foot of the screen.
    final bottomInset = math.max(
      media.viewPadding.bottom,
      media.systemGestureInsets.bottom,
    );
    final episode = episodeOf(view.item);

    return Material(
      color: cs.surface,
      child: Stack(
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
                    background: cs.surface,
                    anchors: _anchors,
                    view: view,
                    coverSize: nowPlayingCoverSize(media.size),
                    full: _ReportsHeight(
                      onHeight: _onFullHeight,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(minHeight: minFull),
                        child: _PlayerSection(player: player, view: view),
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
                    onTap: _showTab,
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.only(bottom: bottomInset + 16),
                  sliver: _tabs.index == 0
                      ? QueueList.sliver(player: player)
                      : SliverToBoxAdapter(
                          child: episode == null
                              ? const SizedBox.shrink()
                              : EpisodeDetails(
                                  key: ValueKey(episode.id),
                                  episode: episode,
                                  showPlaybackButtons: false,
                                  scrolls: false,
                                ),
                        ),
                ),
                _SliverReach(offset: _collapseOffset),
              ],
            ),
          ),
        ],
      ),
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
/// then stays pinned. On the way the cover and title travel from their spots
/// in the full player to theirs in the bar, step for step with the scroll,
/// while the other controls cross-fade.
class _PlayerHeader extends SliverPersistentHeaderDelegate {
  final double maxHeight;
  final Color background;
  final PlayerSheetAnchors anchors;
  final PlayerViewModel view;
  final double coverSize;
  final Widget full;
  final Widget compact;

  _PlayerHeader({
    required this.maxHeight,
    required this.background,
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
    // The full player scrolls away under the travelling copies, which start
    // from where its spots sit before any scrolling.
    final home = Offset(0, shrinkOffset);
    return Stack(
      clipBehavior: Clip.hardEdge,
      children: [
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
                child: OverflowBox(
                  alignment: Alignment.topCenter,
                  minHeight: 0,
                  maxHeight: double.infinity,
                  child: full,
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
            child: ColoredBox(
              color: background.withValues(alpha: collapse),
              child: Opacity(
                opacity: collapse,
                child: PlayerGlideScope(
                  anchors: anchors,
                  hidden: collapse < 1,
                  child: compact,
                ),
              ),
            ),
          ),
        if (collapse > 0 && collapse < 1)
          Positioned.fill(
            key: const ValueKey('now-playing-hero'),
            child: GlideLayer(
              t: collapse,
              items: [
                GlideItem(
                  from: anchors.full.cover,
                  fromShift: home,
                  to: anchors.compact.cover,
                  size: coverSize,
                  child: PodcastCover(
                    url: view.coverUrl,
                    radius: scaledCoverRadius(
                      from: (20, coverSize),
                      to: (10, _compactCover),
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
          ),
      ],
    );
  }

  @override
  bool shouldRebuild(_PlayerHeader oldDelegate) => true;
}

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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final sheet = PlayerSheetScope.maybeOf(context)?.sheet;
    Widget bar = Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onExpand,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 4, 8),
          child: LayoutBuilder(
            builder: (context, constraints) {
              final room =
                  constraints.maxWidth - _compactCover - 12 - _compactTitleMin;
              final fits = (room / _compactButton).floor();
              final track = fits >= 3;
              final skips = fits >= 5;
              return Theme(
                data: theme.copyWith(visualDensity: VisualDensity.compact),
                child: Row(
                  children: [
                    PlayerSheetGlideTarget(
                      anchor: (a) => a.compact.cover,
                      child: SizedBox.square(
                        dimension: _compactCover,
                        child: PodcastCover(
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
                          if (view.subtitle.isNotEmpty)
                            PlayerSheetGlideTarget(
                              anchor: (a) => a.compact.subtitle,
                              child: Text(
                                view.subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: subtitleStyle(theme),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (track)
                      IconButton(
                        tooltip: m.player.previous,
                        onPressed: view.canPrevious ? player.previous : null,
                        icon: const Icon(Icons.skip_previous_rounded),
                      ),
                    if (skips)
                      SkipButton(
                        forward: false,
                        seconds: view.skips.back,
                        onPressed: player.skipBack,
                        size: 24,
                      ),
                    PlayPauseButton(
                      player: player,
                      view: view,
                      size: _compactButton,
                      foreground: cs.primary,
                    ),
                    if (skips)
                      SkipButton(
                        forward: true,
                        seconds: view.skips.forward,
                        onPressed: player.skipForward,
                        size: 24,
                      ),
                    if (track)
                      IconButton(
                        tooltip: m.player.next,
                        onPressed: view.canNext ? player.next : null,
                        icon: const Icon(Icons.skip_next_rounded),
                      ),
                  ],
                ),
              );
            },
          ),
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

  const _PlayerSection({required this.player, required this.view});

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
                CastButton(color: cs.onSurfaceVariant),
                _NowPlayingMenu(player: player),
              ],
            ),
          ),
          const SizedBox(height: 16),
          PlayerSheetGlideTarget(
            anchor: (a) => a.full.cover,
            child: Container(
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
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 24),
            child: NowPlayingTitle(view: view),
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
    );
  }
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
            m.player.playFailed,
            style: theme.textTheme.bodySmall?.copyWith(color: cs.error),
          ),
        ],
      ],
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
  final TabController controller;
  final ValueChanged<int> onTap;

  _TabsHeader({
    required this.color,
    required this.controller,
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
          Tab(text: m.player.queue),
          Tab(text: m.player.info),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(_TabsHeader oldDelegate) =>
      oldDelegate.color != color ||
      oldDelegate.controller != controller ||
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
