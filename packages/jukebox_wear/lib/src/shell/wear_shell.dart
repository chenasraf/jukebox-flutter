import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/services/prefs_service.dart';

import '../account/account_page.dart';
import '../home/home_page.dart';
import '../services/rotary_service.dart';
import '../services/wear_deep_link.dart';
import '../widgets/wear_mechanics.dart';
import '../widgets/wear_metrics.dart';
import 'wear_rail.dart';

/// The livery of the shell's pages, none of which has a colour of its own.
const _chrome = Color(0xFFB6B6BE);

/// The watch's shell: a rail over a pager of full-height pages — home, then
/// account.
class WearShell extends StatefulWidget {
  const WearShell({super.key});

  @override
  State<WearShell> createState() => _WearShellState();
}

class _WearShellState extends State<WearShell> {
  final _pager = PageController();
  var _page = 0;

  /// What the wearer has said a turn of the bezel steers. Cached rather than
  /// read in `build`, so the pages are rebuilt when it changes and not on every
  /// other pref written anywhere in the app.
  var _crownTurnsPages = false;

  /// The shell's own subscription, held only while the crown turns pages —
  /// exactly the times no page holds one.
  StreamSubscription<double>? _rotary;

  /// Where the last detent was heading, so a fast turn accumulates pages
  /// instead of each detent re-measuring against one still in flight.
  int? _pageTarget;

  /// Whether anything is drawn over the shell. A page pushing its own route is
  /// invisible to the shell, and in page mode that would leave it turning
  /// pages under a route that is scrolling its own list, so the navigator is
  /// asked instead.
  var _uncovered = true;

  static const _homeIndex = 0;
  static const _accountIndex = 1;

  @override
  void initState() {
    super.initState();
    _crownTurnsPages = PrefsService.instance.wearCrownTurnsPages;
    PrefsService.instance.addListener(_onPrefs);
    WearDeepLink.instance.addListener(_onDeepLink);
    // A launch link is read from the entrypoint arguments before the first
    // frame, and the shell opens on home already, so it is spent here.
    WearDeepLink.instance.take();
  }

  /// `isCurrent` is carried on an inherited widget, so reading it here is also
  /// what has this called again when a route is pushed or popped over us.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _uncovered = ModalRoute.of(context)?.isCurrent ?? true;
    _syncRotary();
  }

  @override
  void dispose() {
    WearDeepLink.instance.removeListener(_onDeepLink);
    PrefsService.instance.removeListener(_onPrefs);
    _rotary?.cancel();
    _pager.dispose();
    super.dispose();
  }

  /// A link landing on an app that is already up brings home forward.
  void _onDeepLink() {
    if (WearDeepLink.instance.take() == null || !mounted) return;
    if (_page == _homeIndex || !_pager.hasClients) return;
    _pager.jumpToPage(_homeIndex);
  }

  // -- The crown -------------------------------------------------------------

  void _onPrefs() {
    final next = PrefsService.instance.wearCrownTurnsPages;
    if (next == _crownTurnsPages) return;
    setState(() => _crownTurnsPages = next);
    _syncRotary();
  }

  /// Exactly one reader of the detent stream, always. In page mode that is the
  /// shell and every page has gone quiet; otherwise it is the page in front,
  /// or the route standing over it.
  void _syncRotary() {
    final wanted = _crownTurnsPages && _uncovered;
    if (wanted == (_rotary != null)) return;
    _rotary?.cancel();
    _rotary = wanted ? RotaryService.instance.detents.listen(_onDetent) : null;
    _pageTarget = null;
  }

  /// The axis reports the opposite of what the wrist means: turning the bezel
  /// clockwise reads negative, and clockwise has to go to the next page.
  ///
  /// The step is one page and the snap table has nothing to say about it —
  /// stepping the table is a rule about a list, where a short header between
  /// two rows makes a fixed pixel step walk off the grid.
  void _onDetent(double detent) {
    if (!_pager.hasClients) return;
    final from = _pageTarget ?? _page;
    final next = (from + (detent < 0 ? 1 : -1)).clamp(0, _titles.length - 1);
    if (next == from) return;
    _pageTarget = next;
    unawaited(
      _pager
          .animateToPage(
            next,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
          )
          .whenComplete(() => _pageTarget = null),
    );
  }

  /// Following the rail's degraded line. It animates rather than jumping: the
  /// wearer tapped a signpost and the movement is what tells them the tap was
  /// read.
  void _showAccount() {
    if (_page == _accountIndex || !_pager.hasClients) return;
    _pager.animateToPage(
      _accountIndex,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  // -- Pages -----------------------------------------------------------------

  /// The page the crown scrolls: the one in front, and only while scrolling is
  /// what the crown does. With it turning pages instead, every page goes quiet
  /// and the shell is the one reader.
  bool _steersList(int index) => _page == index && !_crownTurnsPages;

  List<Widget> get _pages => [
    const HomePage(),
    AccountPage(rotary: _steersList(_accountIndex)),
  ];

  /// The rail names the page you are on, one entry per [_pages] entry.
  List<RailTitle> get _titles => [
    (label: m.wear.home, icon: Icons.home_outlined, color: _chrome),
    (label: m.wear.account, icon: Icons.person, color: _chrome),
  ];

  // -- Frame -----------------------------------------------------------------

  ThemeData _theme(BuildContext context) {
    final base = Theme.of(context);
    return base.copyWith(
      // Two planes, not one: the rail has to read as separate from the cards
      // that scroll under it.
      scaffoldBackgroundColor: const Color(0xFF0B0B0C),
      // Only the two ground planes are overridden. `primary` stays whatever
      // ThemingService seeded, so the watch wears the same accent as the phone
      // rather than a colour invented for it.
      colorScheme: base.colorScheme.copyWith(
        surface: const Color(0xFF0B0B0C),
        surfaceContainerHighest: const Color(0xFF17171A),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _theme(context),
      child: Builder(
        builder: (context) => Scaffold(
          backgroundColor: const Color(0xFF0B0B0C),
          body: LayoutBuilder(
            builder: (context, constraints) {
              final railHeight = WearMetrics.of(
                context,
              ).railHeight(constraints.maxHeight);
              final titles = _titles;
              return Stack(
                children: [
                  // The pages run full height with the rail over them: the
                  // falloff measures from the *screen's* centre, and a column
                  // would move that line.
                  Positioned.fill(
                    child: EdgeAwarePageView(
                      controller: _pager,
                      page: _page,
                      onPageChanged: (p) => setState(() => _page = p),
                      children: _pages,
                    ),
                  ),
                  PositionedDirectional(
                    top: 0,
                    start: 0,
                    end: 0,
                    child: WearRail(
                      title: titles[_page.clamp(0, titles.length - 1)],
                      page: _page,
                      pages: titles.length,
                      baseHeight: railHeight,
                      onNotice: _showAccount,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
