import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/nav_section.dart';
import 'package:jukebox_core/services/deep_link_service.dart';
import 'package:jukebox/utils/form_factor.dart';
import 'package:jukebox/views/home/home_app_bar_spec.dart';
import 'package:jukebox/views/home/home_floating_nav.dart';
import 'package:jukebox/views/home/home_nav_rail.dart';
import 'package:jukebox/views/home/nav_section_meta.dart';
import 'package:jukebox/views/home/section_navigator.dart';
import 'package:jukebox/views/player/player_dock.dart';
import 'package:jukebox/views/player/player_sheet.dart';
import 'package:jukebox/views/search/search_shortcuts.dart';
import 'package:jukebox/widgets/refresh_shortcuts.dart';

/// What passes between the home shell and one section: what the section
/// offers the shared chrome (its app bar, its refresh, the nav's buttons, its
/// claim on the bottom edge), the list the shell scrolls back to the top, a
/// link the section is to open, and the navigator its inner pages open in.
///
/// Keyed by section rather than position, so reordering the navigation
/// doesn't rewire which section feeds which slot.
class HomeSectionSlots {
  final scrollController = ScrollController();
  final refresher = ValueNotifier<Future<void> Function()?>(null);
  final appBarSpec = ValueNotifier<HomeAppBarSpec?>(null);
  final action = ValueNotifier<NavPrimaryAction?>(null);
  final sideAction = ValueNotifier<NavPrimaryAction?>(null);
  final edgeClaim = ValueNotifier<NavEdgeClaim>(NavEdgeClaim.none);

  /// A link the section opens once it can, clearing it as it does.
  final deepLink = ValueNotifier<DeepLink?>(null);

  final navigatorKey = GlobalKey<NavigatorState>();

  /// Whether inner pages are open over the section's root page.
  final hasInnerPages = ValueNotifier(false);

  /// Whether the section's navigator has a back press of its own to handle:
  /// an inner page to pop, or a page holding back for itself.
  final handlesBack = ValueNotifier(false);

  void dispose() {
    scrollController.dispose();
    refresher.dispose();
    appBarSpec.dispose();
    action.dispose();
    sideAction.dispose();
    edgeClaim.dispose();
    deepLink.dispose();
    hasInnerPages.dispose();
    handlesBack.dispose();
  }
}

typedef HomeSectionBuilder =
    Widget Function(
      BuildContext context,
      NavSection section,
      HomeSectionSlots slots,
    );

/// The app's frame around the sections: the navigation (a floating bar on a
/// phone, a rail on a wide window) and one player, both standing still while
/// pages change beside them.
///
/// Each section has a navigator of its own, so a podcast, a book or Downloads
/// opens inside the section, under the player and the navigation, and each
/// section keeps its pages while another one is showing. Tapping the section
/// showing again goes back to its root page, and once there, to the top of its
/// list.
///
/// Back closes the open player first, then pops the section's pages, then
/// returns to the first section, and from there leaves the app.
class HomeShell extends StatefulWidget {
  /// The sections, in the order the navigation shows them.
  final List<NavSection> order;

  /// Builds a section's root page, below the app bar the shell gives it.
  final HomeSectionBuilder sectionBuilder;

  /// Shown on every section's root page in place of the section, while there
  /// is nothing the sections can show.
  final Widget? standIn;

  /// The account button: at the end of each section's app bar, or at the foot
  /// of the rail when there is one.
  final Widget Function({required bool showName})? userMenu;

  /// Opens search from a section's app bar, or on Cmd+K / Ctrl+K, starting
  /// on the section showing.
  final void Function(NavSection section)? onSearch;

  const HomeShell({
    super.key,
    required this.order,
    required this.sectionBuilder,
    this.standIn,
    this.userMenu,
    this.onSearch,
  });

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  int _tabIndex = 0;

  // The phone's player sheet, shared with the nav so it slides away in step
  // as the player opens.
  late final _playerSheet = PlayerSheetController(vsync: this);
  final _pageController = PageController();
  final Map<NavSection, HomeSectionSlots> _slots = {
    for (final s in NavSection.values) s: HomeSectionSlots(),
  };

  // Carries the sections, their navigators and everything open in them across
  // a change between the phone and the wide layout, which builds them in a
  // different place.
  final _sectionsKey = GlobalKey(debugLabel: 'home sections');

  // Width of the nav's trailing button, measured as it is drawn, so a section
  // sharing the bottom row with it knows what to keep clear of.
  final ValueNotifier<double> _navFootprint = ValueNotifier(0);

  // Endpoints of a move that skips over destinations. The page animates
  // through the ones in between, and without knowing where the move started
  // and ends the nav would read their distance to the page and light each one
  // up on the way past.
  final ValueNotifier<({int from, int to})?> _navJump = ValueNotifier(null);

  final ValueNotifier<bool> _navMenuOpen = ValueNotifier(false);

  final _showing = ValueNotifier<GlobalKey<NavigatorState>?>(null);

  bool _wide = false;
  bool _railHoldsUser = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // A link from a cold-start notification tap arrives before the shell.
    WidgetsBinding.instance.addPostFrameCallback((_) => _consumeDeepLink());
    DeepLinkService.instance.pending.addListener(_consumeDeepLink);
  }

  @override
  void didUpdateWidget(HomeShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    _followReorder(oldWidget.order, widget.order);
  }

  @override
  void dispose() {
    DeepLinkService.instance.pending.removeListener(_consumeDeepLink);
    WidgetsBinding.instance.removeObserver(this);
    _pageController.dispose();
    _navFootprint.dispose();
    _navJump.dispose();
    _navMenuOpen.dispose();
    _showing.dispose();
    _playerSheet.dispose();
    for (final slots in _slots.values) {
      slots.dispose();
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _consumeDeepLink();
  }

  @override
  void handleStatusBarTap() {
    // iOS scroll-to-top. Scaffold's default handler looks for a
    // PrimaryScrollController above itself and finds none, so it is driven
    // here against the list the section's root page is using.
    final slots = _currentSlots;
    if (slots == null || slots.hasInnerPages.value) return;
    _scrollToTop(slots);
  }

  NavSection? get _currentSection {
    final order = widget.order;
    if (order.isEmpty) return null;
    return order[_tabIndex.clamp(0, order.length - 1)];
  }

  HomeSectionSlots? get _currentSlots => switch (_currentSection) {
    final section? => _slots[section],
    null => null,
  };

  /// Keeps the active section showing when the navigation is reordered or
  /// trimmed in settings: finds where it moved to and follows it.
  void _followReorder(List<NavSection> before, List<NavSection> after) {
    if (listEquals(before, after) || before.isEmpty) return;
    final active = before[_tabIndex.clamp(0, before.length - 1)];
    final index = after.indexOf(active);
    if (index < 0 || index == _tabIndex) return;
    _tabIndex = index;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _pageController.hasClients) {
        _pageController.jumpToPage(index);
      }
    });
  }

  void _goToTab(int index) {
    if (index == _tabIndex) return;
    if (!_pageController.hasClients) {
      setState(() => _tabIndex = index);
      return;
    }
    if (_wide) {
      _pageController.jumpToPage(index);
      setState(() => _tabIndex = index);
      return;
    }
    final jump = (index - _tabIndex).abs() > 1
        ? (from: _tabIndex, to: index)
        : null;
    if (jump != null) _navJump.value = jump;
    _pageController
        .animateToPage(
          index,
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeInOut,
        )
        // Only retire our own move: a second one started mid-flight owns the
        // endpoints now, and clearing them would drop its indicator back onto
        // the destinations it is passing over.
        .whenComplete(() {
          if (_navJump.value == jump) _navJump.value = null;
        });
  }

  /// A destination tapped: another section opens where it was left; the one
  /// showing goes back to its root page, and from there to its top.
  void _select(int index) {
    if (index != _tabIndex) {
      _goToTab(index);
      return;
    }
    final slots = _currentSlots;
    if (slots == null) return;
    final navigator = slots.navigatorKey.currentState;
    if (navigator != null && navigator.canPop()) {
      navigator.popUntil((route) => route.isFirst);
    } else {
      _scrollToTop(slots);
    }
  }

  void _scrollToTop(HomeSectionSlots slots) {
    final scroller = slots.scrollController;
    if (!scroller.hasClients) return;
    scroller.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
    );
  }

  /// Back that nothing in front of the sections took. Every pop handler on
  /// the shell's route hears every back press, the player's and the nav
  /// menu's among them, so this stands back while either of those is open.
  /// The shell's handler is registered first, being their ancestor, so it
  /// sees them as they were before they reacted.
  Future<void> _back() async {
    if (!_playerSheet.isClosed || _navMenuOpen.value) return;
    final navigator = _currentSlots?.navigatorKey.currentState;
    if (navigator != null && await navigator.maybePop()) return;
    if (mounted && _tabIndex != 0) _goToTab(0);
  }

  void _consumeDeepLink() {
    if (!mounted || DeepLinkService.instance.pending.value == null) return;
    final link = DeepLinkService.instance.consume()!;
    final index = widget.order.indexOf(link.section);
    if (index < 0) return;
    final slots = _slots[link.section]!;
    slots.navigatorKey.currentState?.popUntil((route) => route.isFirst);
    if (link.objectType != null) slots.deepLink.value = link;
    _goToTab(index);
  }

  /// Lays the floating nav over [child] and reserves the strip it obscures, so
  /// a section's last row stays reachable under the bar.
  ///
  /// The reserve rides on `MediaQuery.padding.bottom`, stacked on top of the
  /// system navigation inset: pages spend it as trailing scroll padding and
  /// as the offset of anything they anchor to the bottom edge. It is deliberately
  /// not a `SafeArea` — content is meant to pass under the translucent bar, not
  /// stop above it.
  ///
  /// [destinations] is empty where something else already switches sections
  /// (the wide layout's rail), leaving the bar to carry the primary action
  /// alone. A lone button takes only the end of the bottom row, so where
  /// [wide] says the rail is the one switching sections, a section with a bar
  /// of its own along that edge runs beside the button instead of above it:
  /// the vertical reserve gives way to an end inset the section keeps clear.
  ///
  /// The section's buttons and its claim on the edge belong to its root page,
  /// and give way while an inner page is open over it.
  Widget _withFloatingNav({
    required Widget child,
    required NavSection section,
    required List<NavDestination> destinations,
    required int tabIndex,
    required bool wide,
  }) {
    final slots = _slots[section]!;
    return ListenableBuilder(
      listenable: Listenable.merge([
        slots.action,
        slots.sideAction,
        slots.edgeClaim,
        slots.hasInnerPages,
      ]),
      builder: (context, _) {
        final atRoot = !slots.hasInnerPages.value;
        final action = atRoot ? slots.action.value : null;
        final side = atRoot ? slots.sideAction.value : null;
        final claim = atRoot ? slots.edgeClaim.value : NavEdgeClaim.none;
        final drawsBar =
            destinations.length > 1 || action != null || side != null;
        final visible = drawsBar && claim != NavEdgeClaim.whole;
        final shareRow = visible && wide && claim == NavEdgeClaim.shared;
        // Above the full bar, the side button sits at the end of a resting
        // bar's row, which stops short of it.
        final sideBeside =
            visible &&
            !shareRow &&
            side != null &&
            claim == NavEdgeClaim.shared;
        final mq = MediaQuery.of(context);
        return Stack(
          children: [
            Positioned.fill(
              child: MediaQuery(
                data: mq.copyWith(
                  padding: mq.padding.copyWith(
                    bottom:
                        mq.padding.bottom +
                        (visible && !shareRow ? kFloatingNavReserve : 0),
                  ),
                ),
                child: ValueListenableBuilder<double>(
                  valueListenable: _navFootprint,
                  builder: (context, footprint, child) => FloatingNavEdge(
                    end: shareRow
                        ? footprint
                        : sideBeside
                        ? kNavSideButtonFootprint
                        : 0,
                    child: child!,
                  ),
                  child: child,
                ),
              ),
            ),
            if (drawsBar)
              Positioned.fill(
                child: PlayerSheetSlideAway(
                  sheet: wide
                      ? const AlwaysStoppedAnimation(0.0)
                      : _playerSheet,
                  distance: kFloatingNavReserve + mq.padding.bottom,
                  child: HomeFloatingNav(
                    pageController: _pageController,
                    jump: _navJump,
                    currentIndex: tabIndex,
                    onTap: _select,
                    destinations: destinations,
                    action: action,
                    sideAction: side,
                    visible: visible,
                    footprintHolder: _navFootprint,
                    menuOpenHolder: _navMenuOpen,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  PreferredSizeWidget _appBar(NavSection section) {
    final slots = _slots[section]!;
    return PreferredSize(
      preferredSize: const Size.fromHeight(kToolbarHeight),
      child: ValueListenableBuilder<HomeAppBarSpec?>(
        valueListenable: slots.appBarSpec,
        builder: (context, spec, _) => AppBar(
          leading: spec?.leading,
          leadingWidth: spec?.leadingWidth,
          title: spec?.title ?? Text(navSectionTitle(section)),
          titleSpacing: spec?.titleSpacing,
          // Apple platforms center the title once fewer than two actions are
          // left, as on a wide window without the avatar.
          centerTitle: false,
          actions: [
            if (widget.onSearch case final search? when widget.standIn == null)
              IconButton(
                icon: const Icon(Icons.search),
                tooltip: m.search.title,
                onPressed: () => search(section),
              ),
            ...?spec?.actions,
            if (usesPointer(context) && (spec?.hostRefresh ?? true))
              ValueListenableBuilder<Future<void> Function()?>(
                valueListenable: slots.refresher,
                builder: (_, refresh, _) => refresh == null
                    ? const SizedBox.shrink()
                    : IconButton(
                        icon: const Icon(Icons.refresh),
                        tooltip: m.common.refresh,
                        onPressed: refresh,
                      ),
              ),
            if (!_railHoldsUser) ?widget.userMenu?.call(showName: false),
          ],
        ),
      ),
    );
  }

  Widget _sectionNavigator(NavSection section) {
    final slots = _slots[section]!;
    return NotificationListener<NavigationNotification>(
      onNotification: (notification) {
        slots.handlesBack.value = notification.canHandlePop;
        slots.hasInnerPages.value =
            slots.navigatorKey.currentState?.canPop() ?? false;
        // The shell's own pop handling speaks for every section's navigator.
        return true;
      },
      child: Navigator(
        key: slots.navigatorKey,
        onGenerateInitialRoutes: (_, _) => [
          MaterialPageRoute<void>(
            builder: (context) => Scaffold(
              appBar: _appBar(section),
              body:
                  widget.standIn ??
                  widget.sectionBuilder(context, section, slots),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionPages(List<NavSection> order, {required bool wide}) {
    final current = _slots[order[_tabIndex.clamp(0, order.length - 1)]]!;
    return ValueListenableBuilder<bool>(
      valueListenable: current.hasInnerPages,
      builder: (context, inner, _) => PageView(
        controller: _pageController,
        // The rail alone switches sections on a wide window, and an inner
        // page leaves the horizontal drag to its own back swipe.
        physics: wide || inner
            ? const NeverScrollableScrollPhysics()
            : const ClampingScrollPhysics(),
        onPageChanged: (i) => setState(() => _tabIndex = i),
        children: [
          for (final s in order)
            _KeepAlive(key: ValueKey(s), child: _sectionNavigator(s)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final current = _currentSlots;
    // After the frame: pages listening rebuild, which they can't mid-build.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _showing.value = _currentSlots?.navigatorKey;
    });
    final search = widget.onSearch;
    final section = _currentSection;
    final shell = SearchShortcuts(
      onSearch: search == null || section == null || widget.standIn != null
          ? null
          : () => search(section),
      child: SectionNavigatorScope(
        current: () => _currentSlots?.navigatorKey.currentState,
        showing: _showing,
        child: LayoutBuilder(builder: _layout),
      ),
    );
    if (current == null) return shell;
    return ValueListenableBuilder<bool>(
      valueListenable: current.handlesBack,
      builder: (context, handlesBack, child) => PopScope(
        canPop: _tabIndex == 0 && !handlesBack,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _back();
        },
        child: child!,
      ),
      child: shell,
    );
  }

  Widget _layout(BuildContext context, BoxConstraints constraints) {
    final order = widget.order;
    if (order.isEmpty) return const SizedBox.shrink();
    final destinations = [
      for (final s in order)
        (icon: navSectionIcon(s), label: navSectionTitle(s)),
    ];
    final wide = isWideWidth(constraints.maxWidth);
    final extendedRail = constraints.maxWidth >= 1100;
    // With a single visible section there's nothing to switch between, so
    // the rail / bottom bar goes and the section gets the full space.
    final showNav = order.length > 1;
    _wide = wide;
    // With the side rail, the profile sits at its foot instead.
    _railHoldsUser = wide && showNav;
    final tabIndex = _tabIndex.clamp(0, order.length - 1);
    final section = order[tabIndex];
    final sections = KeyedSubtree(
      key: _sectionsKey,
      child: _sectionPages(order, wide: wide),
    );

    void refresh() => _slots[section]!.refresher.value?.call();

    if (wide) {
      return RefreshShortcuts(
        onRefresh: refresh,
        child: Scaffold(
          body: SafeArea(
            child: PlayerDock(
              wide: true,
              child: Row(
                children: [
                  if (showNav) ...[
                    HomeNavRail(
                      extended: extendedRail,
                      trailing: widget.userMenu?.call(showName: extendedRail),
                      selectedIndex: tabIndex,
                      onDestinationSelected: _select,
                      destinations: destinations,
                    ),
                    const VerticalDivider(width: 1, thickness: 1),
                  ],
                  Expanded(
                    child: _withFloatingNav(
                      section: section,
                      destinations: const [],
                      tabIndex: tabIndex,
                      wide: true,
                      child: sections,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return RefreshShortcuts(
      onRefresh: refresh,
      child: Scaffold(
        body: _withFloatingNav(
          section: section,
          destinations: showNav ? destinations : const [],
          tabIndex: tabIndex,
          wide: false,
          child: PlayerDock(
            wide: false,
            sheet: _playerSheet,
            onNav: showNav,
            child: sections,
          ),
        ),
      ),
    );
  }
}

/// Keeps a section and everything open in it alive while the page view has
/// another section showing.
class _KeepAlive extends StatefulWidget {
  final Widget child;

  const _KeepAlive({super.key, required this.child});

  @override
  State<_KeepAlive> createState() => _KeepAliveState();
}

class _KeepAliveState extends State<_KeepAlive>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
