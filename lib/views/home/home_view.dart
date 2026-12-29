import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:jukebox/main.dart' show appVersion;
import 'package:jukebox/views/onboarding/onboarding_pages.dart'
    show onboardingMarkSeenVersion;
import 'package:jukebox/views/onboarding/onboarding_view.dart'
    show showWhatsNewIfPending;

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/nav_section.dart';
import 'package:jukebox_core/services/deep_link_service.dart';
import 'package:jukebox_core/services/prefs_service.dart';
import 'package:jukebox/services/app_link_service.dart';
import 'package:jukebox/services/share_intent_service.dart';
import 'package:jukebox/services/unified_push_service.dart';
import 'package:jukebox/utils/form_factor.dart';
import 'package:jukebox/utils/modal_route.dart';
import 'package:jukebox/views/audiobooks/audiobooks_section_view.dart';
import 'package:jukebox/views/home/home_app_bar_spec.dart';
import 'package:jukebox/views/home/nav_section_meta.dart';
import 'package:jukebox/views/player/player_dock.dart';
import 'package:jukebox/views/player/player_sheet.dart';
import 'package:jukebox/views/podcasts/podcasts_section_view.dart';
import 'package:jukebox_core/services/server_version_service.dart';
import 'package:jukebox/widgets/refresh_shortcuts.dart';
import 'package:jukebox/views/notifications/notifications_controller.dart';
import 'package:jukebox/views/notifications/notifications_view.dart';
import 'package:jukebox/views/settings/settings_view.dart';
import 'package:jukebox/views/watch/watch_pairing_view.dart';
import 'package:jukebox/views/share/share_link_view.dart';
import 'package:jukebox/widgets/server_app_missing_view.dart';
import 'package:jukebox/widgets/user_menu_button.dart';
import 'home_floating_nav.dart';
import 'home_nav_rail.dart';
import 'home_controller.dart';

class HomeView extends StatefulWidget {
  final VoidCallback onLogout;

  const HomeView({super.key, required this.onLogout});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  late final _controller = HomeController();

  @override
  void initState() {
    super.initState();
    _controller.load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _controller,
      child: _HomeViewBody(onLogout: widget.onLogout),
    );
  }
}

class _HomeViewBody extends StatefulWidget {
  final VoidCallback onLogout;

  const _HomeViewBody({required this.onLogout});

  @override
  State<_HomeViewBody> createState() => _HomeViewBodyState();
}

class _HomeViewBodyState extends State<_HomeViewBody>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  int _tabIndex = 0;
  // The phone's player sheet, shared with the nav so it slides away in step
  // as the player opens.
  late final _playerSheet = PlayerSheetController(vsync: this);
  // Order seen at the last pass, so a reorder in settings can remap _tabIndex
  // to follow the active section to its new position instead of snapping.
  late List<NavSection> _lastOrder = _navOrder;
  final _pageController = PageController();
  final _notificationsController = NotificationsController();
  // Per-section refresh holders. Keyed by NavSection so that reordering
  // the bottom bar doesn't rewire which tab pulls which refresher.
  final Map<NavSection, ValueNotifier<Future<void> Function()?>>
  _tabRefreshers = {for (final s in NavSection.values) s: ValueNotifier(null)};
  // Per-section scroll controllers, owned here so iOS status-bar-tap can scroll
  // the active tab to the top regardless of which view is hosting it.
  final Map<NavSection, ScrollController> _tabScrollers = {
    for (final s in NavSection.values) s: ScrollController(),
  };
  // Single shared AppBar; each section writes its leading/title/actions into
  // its own slot so the AppBar stays the same widget instance across tab
  // swipes and only its content swaps.
  final Map<NavSection, ValueNotifier<HomeAppBarSpec?>> _tabAppBarSpecs = {
    for (final s in NavSection.values) s: ValueNotifier(null),
  };
  // What each section offers the floating nav's trailing button, and how much
  // of the bottom edge it has taken for itself (a bar of its own resting there,
  // a focused input, a selection action bar) — which decides whether the nav
  // keeps its strip, shares the row, or gets out of the way.
  final Map<NavSection, ValueNotifier<NavPrimaryAction?>> _tabActions = {
    for (final s in NavSection.values) s: ValueNotifier(null),
  };
  // What each section offers the side button stacked above the trailing one.
  final Map<NavSection, ValueNotifier<NavPrimaryAction?>> _tabSideActions = {
    for (final s in NavSection.values) s: ValueNotifier(null),
  };
  final Map<NavSection, ValueNotifier<NavEdgeClaim>> _tabEdgeClaim = {
    for (final s in NavSection.values) s: ValueNotifier(NavEdgeClaim.none),
  };
  // Width of the nav's trailing button, measured as it is drawn, so a section
  // sharing the bottom row with it knows what to keep clear of.
  final ValueNotifier<double> _navFootprint = ValueNotifier(0);
  // Endpoints of a move that skips over destinations. The page animates
  // through the ones in between, and without knowing where the move started
  // and ends the nav would read their distance to the page and light each one
  // up on the way past.
  final ValueNotifier<({int from, int to})?> _navJump = ValueNotifier(null);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _notificationsController.load();
    PrefsService.instance.addListener(_onPrefsChanged);

    // Consume any deep link or share intent that arrived before we
    // mounted (e.g. from a cold-start notification tap or share sheet).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _consumePendingDeepLink();
      _consumePendingShare();
      _consumePendingWatchSetup();
      if (!mounted) return;
      final prefs = PrefsService.instance;
      if (prefs.lastSeenOnboardingVersion == null) {
        // A new account has nothing to catch up on.
        unawaited(
          prefs.setLastSeenOnboardingVersion(
            onboardingMarkSeenVersion(appVersion),
          ),
        );
      } else {
        unawaited(showWhatsNewIfPending(context, appVersion: appVersion));
      }
    });

    // Listen for deep links and share intents that arrive while the home
    // view is mounted.
    DeepLinkService.instance.pending.addListener(_consumePendingDeepLink);
    UnifiedPushService.instance.received.addListener(
      _notificationsController.refresh,
    );
    ShareIntentService.instance.pending.addListener(_consumePendingShare);
    AppLinkService.instance.pendingWatchSetup.addListener(
      _consumePendingWatchSetup,
    );
  }

  @override
  void dispose() {
    DeepLinkService.instance.pending.removeListener(_consumePendingDeepLink);
    UnifiedPushService.instance.received.removeListener(
      _notificationsController.refresh,
    );
    ShareIntentService.instance.pending.removeListener(_consumePendingShare);
    AppLinkService.instance.pendingWatchSetup.removeListener(
      _consumePendingWatchSetup,
    );
    PrefsService.instance.removeListener(_onPrefsChanged);
    WidgetsBinding.instance.removeObserver(this);
    _pageController.dispose();
    _notificationsController.dispose();
    for (final n in _tabRefreshers.values) {
      n.dispose();
    }
    for (final c in _tabScrollers.values) {
      c.dispose();
    }
    for (final n in _tabActions.values) {
      n.dispose();
    }
    for (final n in _tabSideActions.values) {
      n.dispose();
    }
    for (final n in _tabEdgeClaim.values) {
      n.dispose();
    }
    _navFootprint.dispose();
    _navJump.dispose();
    _playerSheet.dispose();
    for (final n in _tabAppBarSpecs.values) {
      n.dispose();
    }
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // The server may have gained, lost or updated Jukebox meanwhile.
      context.read<HomeController>().load();
      _notificationsController.refresh();
      _consumePendingDeepLink();
      _consumePendingShare();
    }
  }

  @override
  void handleStatusBarTap() {
    // iOS scroll-to-top: animate whichever scrollable is active in the
    // current tab. Scaffold's default handler looks for a PrimaryScrollController
    // above itself and finds none, so we drive this ourselves against the
    // per-section controller the active view is using.
    final order = _navOrder;
    if (order.isEmpty) return;
    final section = order[_tabIndex.clamp(0, order.length - 1)];
    final ctrl = _tabScrollers[section];
    if (ctrl == null || !ctrl.hasClients) return;
    ctrl.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void didChangeMetrics() {
    // Rotating between portrait (PageView) and landscape (IndexedStack +
    // NavigationRail) detaches the PageController; on re-attach it defaults
    // to initialPage 0, which leaves the body on the first tab while the
    // AppBar title still reflects _tabIndex. Re-sync after the rebuild.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!_pageController.hasClients) return;
      final page =
          (_pageController.page ?? _pageController.initialPage.toDouble())
              .round();
      if (page != _tabIndex) {
        _pageController.jumpToPage(_tabIndex);
      }
    });
  }

  /// A shared web link opens its own screen; anything else shared is ignored.
  void _consumePendingShare() {
    final files = ShareIntentService.instance.consume();
    if (files == null || files.isEmpty || !mounted) return;
    final link = sharedLink(files);
    if (link == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ShareLinkView(link: link),
        fullscreenDialog: true,
      ),
    );
  }

  /// The sections on screen, which tab indices count positions in.
  List<NavSection> get _navOrder => PrefsService.instance.enabledNavOrder;

  /// Keep the active section pinned when the user reorders or hides nav items
  /// in settings: find where the active section moved to and follow it.
  void _onPrefsChanged() {
    final newOrder = _navOrder;
    if (_listEqual(_lastOrder, newOrder)) return;
    final activeIndex = _tabIndex.clamp(0, _lastOrder.length - 1);
    final activeSection = _lastOrder[activeIndex];
    final newIndex = newOrder.indexOf(activeSection);
    _lastOrder = newOrder;
    if (newIndex < 0 || newIndex == _tabIndex) return;
    if (_pageController.hasClients) {
      _pageController.jumpToPage(newIndex);
    }
    if (mounted) setState(() => _tabIndex = newIndex);
  }

  static bool _listEqual(List<NavSection> a, List<NavSection> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  void _goToTab(int index) {
    if (index == _tabIndex) return;
    if (_pageController.hasClients) {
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
    } else {
      setState(() => _tabIndex = index);
    }
  }

  void _consumePendingDeepLink() {
    final link = DeepLinkService.instance.consume();
    if (link == null || !mounted) return;
    final displayIndex = _navOrder.indexOf(link.section);
    if (displayIndex < 0) return;
    _goToTab(displayIndex);
  }

  /// A watch handed this phone `jukebox://watch-setup`. It opens the pairing
  /// route over whatever the user was doing, because the wearer is standing
  /// there having just asked for it.
  ///
  /// Once, however many times they ask. The page is already the answer to the
  /// second ask, and a stack of copies is a back gesture that walks through
  /// screens the user has already finished with.
  void _consumePendingWatchSetup() {
    if (!AppLinkService.instance.pendingWatchSetup.value) return;
    AppLinkService.instance.pendingWatchSetup.value = false;
    if (!mounted) return;
    WatchPairingView.open(context);
  }

  /// Lays the floating nav over [child] and reserves the strip it obscures, so
  /// a section's last row stays reachable under the bar.
  ///
  /// The reserve rides on `MediaQuery.padding.bottom`, stacked on top of the
  /// system navigation inset: sections spend it as trailing scroll padding and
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
  Widget _withFloatingNav({
    required Widget child,
    required NavSection section,
    required List<NavDestination> destinations,
    required int tabIndex,
    required bool wide,
  }) {
    return ValueListenableBuilder<NavPrimaryAction?>(
      valueListenable: _tabActions[section]!,
      builder: (context, action, _) => ValueListenableBuilder<NavPrimaryAction?>(
        valueListenable: _tabSideActions[section]!,
        builder: (context, side, _) => ValueListenableBuilder<NavEdgeClaim>(
          valueListenable: _tabEdgeClaim[section]!,
          builder: (context, claim, _) {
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
                        onTap: _goToTab,
                        destinations: destinations,
                        action: action,
                        sideAction: side,
                        visible: visible,
                        footprintHolder: _navFootprint,
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  String _sectionTitle(NavSection s) => navSectionTitle(s);

  IconData _sectionIcon(NavSection s) => navSectionIcon(s);

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<HomeController>();
    // Rebuild when the nav order changes so a setting tweak applies live.
    context.watch<PrefsService>();
    // The same list feeds the nav destinations, the page bodies and every
    // index lookup, so indices stay aligned.
    final order = _navOrder;
    final destinations = [
      for (final s in order) (icon: _sectionIcon(s), label: _sectionTitle(s)),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        UserMenuButton userMenu({bool showName = false}) => UserMenuButton(
          onOpenSettings: () {
            Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const SettingsView()));
          },
          onLogout: widget.onLogout,
          notifications: _notificationsController,
          onOpenNotifications: () {
            Navigator.of(context).push(
              adaptiveModalRoute(
                context,
                NotificationsView(controller: _notificationsController),
              ),
            );
          },
          showName: showName,
        );

        final useRail = isWideWidth(constraints.maxWidth);
        final extendedRail = constraints.maxWidth >= 1100;
        // With a single visible section there's nothing to switch between,
        // so drop the rail / bottom bar and give the tab the full space.
        final showNav = order.length > 1;
        // With the side rail, the profile sits at its foot instead.
        final railHoldsUser = useRail && showNav;
        final tabIndex = _tabIndex.clamp(0, order.length - 1);
        final body = _buildBody(controller, useRail: useRail, order: order);

        // The active section populates its slot with the leading / title /
        // actions it wants the shared AppBar to carry.
        final currentSection = order[tabIndex];

        final appBar = PreferredSize(
          preferredSize: const Size.fromHeight(kToolbarHeight),
          child: ValueListenableBuilder<HomeAppBarSpec?>(
            valueListenable: _tabAppBarSpecs[currentSection]!,
            builder: (context, spec, _) {
              return AppBar(
                leading: spec?.leading,
                leadingWidth: spec?.leadingWidth,
                title: spec?.title ?? Text(_sectionTitle(currentSection)),
                titleSpacing: spec?.titleSpacing,
                // Apple platforms center the title once fewer than two
                // actions are left, as on a wide window without the avatar.
                centerTitle: false,
                actions: [
                  ...?spec?.actions,
                  if (usesPointer(context) && (spec?.hostRefresh ?? true))
                    ValueListenableBuilder<Future<void> Function()?>(
                      valueListenable: _tabRefreshers[currentSection]!,
                      builder: (_, refresh, _) => refresh == null
                          ? const SizedBox.shrink()
                          : IconButton(
                              icon: const Icon(Icons.refresh),
                              tooltip: m.common.refresh,
                              onPressed: refresh,
                            ),
                    ),
                  if (!railHoldsUser) userMenu(),
                ],
              );
            },
          ),
        );

        void refreshTab() => _tabRefreshers[currentSection]!.value?.call();

        if (useRail) {
          return RefreshShortcuts(
            onRefresh: refreshTab,
            child: Scaffold(
              body: SafeArea(
                child: PlayerDock(
                  wide: true,
                  child: Row(
                    children: [
                      if (showNav) ...[
                        HomeNavRail(
                          extended: extendedRail,
                          trailing: userMenu(showName: extendedRail),
                          selectedIndex: tabIndex,
                          onDestinationSelected: _goToTab,
                          destinations: destinations,
                          nested: const {},
                        ),
                        const VerticalDivider(width: 1, thickness: 1),
                      ],
                      Expanded(
                        child: Column(
                          children: [
                            appBar,
                            Expanded(
                              child: _withFloatingNav(
                                section: currentSection,
                                destinations: const [],
                                tabIndex: tabIndex,
                                wide: true,
                                child: body,
                              ),
                            ),
                          ],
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
          onRefresh: refreshTab,
          child: Scaffold(
            appBar: appBar,
            body: _withFloatingNav(
              section: currentSection,
              destinations: showNav ? destinations : const [],
              tabIndex: tabIndex,
              wide: false,
              child: PlayerDock(
                wide: false,
                sheet: _playerSheet,
                onNav: showNav,
                child: body,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody(
    HomeController controller, {
    required bool useRail,
    required List<NavSection> order,
  }) {
    if (controller.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.serverAppMissing) {
      return ServerAppMissingView(
        onRetry: controller.load,
        outdated: controller.support == JukeboxSupport.outdated,
      );
    }

    Widget pageFor(NavSection s) => switch (s) {
      NavSection.podcasts => PodcastsSectionView(
        key: const ValueKey('podcasts'),
        scrollController: _tabScrollers[s]!,
        refreshHolder: _tabRefreshers[s],
        appBarSpec: _tabAppBarSpecs[s],
      ),
      NavSection.audiobooks => AudiobooksSectionView(
        key: const ValueKey('audiobooks'),
        scrollController: _tabScrollers[s]!,
        refreshHolder: _tabRefreshers[s],
        appBarSpec: _tabAppBarSpecs[s],
      ),
    };
    final tabIndex = _tabIndex.clamp(0, order.length - 1);
    final pages = [for (final s in order) pageFor(s)];
    if (useRail) {
      return IndexedStack(index: tabIndex, children: pages);
    }
    return PageView(
      controller: _pageController,
      physics: const ClampingScrollPhysics(),
      onPageChanged: (i) => setState(() => _tabIndex = i),
      children: pages,
    );
  }
}
