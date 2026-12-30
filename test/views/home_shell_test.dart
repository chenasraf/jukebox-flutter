import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/podcast_kind.dart';
import 'package:jukebox/views/home/home_floating_nav.dart';
import 'package:jukebox/views/home/home_nav_rail.dart';
import 'package:jukebox/views/home/home_shell.dart';
import 'package:jukebox/views/home/nav_section_meta.dart';
import 'package:jukebox/views/player/mini_player.dart';
import 'package:jukebox/views/player/now_playing_view.dart';
import 'package:jukebox/views/player/player_bar.dart';
import 'package:jukebox/views/player/player_dock.dart';
import 'package:jukebox/views/player/player_scope.dart';
import 'package:jukebox_core/models/nav_section.dart';
import 'package:jukebox_core/models/podcast.dart';
import 'package:jukebox_core/services/deep_link_service.dart';

import '../helpers/fake_audio_engine.dart';
import '../helpers/test_app.dart';

const _phone = Size(400, 860);

/// Lets motion finish without waiting on anything that never settles.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// The bottom padding each page last saw, by the text it shows.
final _padding = <String, double>{};

/// Records the bottom padding it is given under [label].
class _PaddingProbe extends StatelessWidget {
  final String label;
  const _PaddingProbe(this.label);

  @override
  Widget build(BuildContext context) {
    _padding[label] = MediaQuery.paddingOf(context).bottom;
    return const SizedBox.shrink();
  }
}

/// A section's root page: a long list whose rows open inner pages, and a
/// link it is handed opens one too.
class _FakeSection extends StatefulWidget {
  final NavSection section;
  final HomeSectionSlots slots;

  const _FakeSection({required this.section, required this.slots});

  @override
  State<_FakeSection> createState() => _FakeSectionState();
}

class _FakeSectionState extends State<_FakeSection> {
  @override
  void initState() {
    super.initState();
    widget.slots.deepLink.addListener(_follow);
    WidgetsBinding.instance.addPostFrameCallback((_) => _follow());
  }

  @override
  void dispose() {
    widget.slots.deepLink.removeListener(_follow);
    super.dispose();
  }

  void _follow() {
    final link = widget.slots.deepLink.value;
    if (link == null || !mounted) return;
    widget.slots.deepLink.value = null;
    _open('${widget.section.id} link ${link.objectId}');
  }

  void _open(String title) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => _FakeInnerPage(title: title)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.section.id;
    return Stack(
      children: [
        _PaddingProbe('$id root'),
        ListView(
          controller: widget.slots.scrollController,
          children: [
            for (var i = 0; i < 40; i++)
              ListTile(
                title: Text('$id row $i'),
                onTap: () => _open('$id page $i'),
              ),
          ],
        ),
      ],
    );
  }
}

class _FakeInnerPage extends StatelessWidget {
  final String title;
  const _FakeInnerPage({required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Column(
        children: [
          _PaddingProbe(title),
          Text('inside $title'),
          TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => _FakeInnerPage(title: '$title, deeper'),
              ),
            ),
            child: const Text('deeper'),
          ),
        ],
      ),
    );
  }
}

PodcastEpisode ep(int id) => PodcastEpisode(
  id: id,
  title: 'Episode $id',
  podcastTitle: 'Show $id',
  duration: 3600,
);

void main() {
  late FakeAudioEngine engine;
  late PlayerController player;

  setUp(() {
    _padding.clear();
    engine = FakeAudioEngine();
    player = PlayerController(
      engine: engine,
      cache: MemoryCacheStore(),
      kinds: podcastKinds(
        (e) => (uri: Uri.parse('https://x/${e.id}'), headers: const {}),
      ),
      sleepFade: Duration.zero,
    );
  });

  tearDown(() => player.dispose());

  Future<void> pumpShell(WidgetTester tester, {Size size = _phone}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      PlayerScope(
        player: player,
        child: wrapForTest(
          HomeShell(
            order: const [NavSection.podcasts, NavSection.audiobooks],
            sectionBuilder: (context, section, slots) =>
                _FakeSection(section: section, slots: slots),
          ),
        ),
      ),
    );
    await settle(tester);
  }

  // An unselected destination shows its icon alone.
  Finder navItem(String label) => find.descendant(
    of: find.byType(HomeFloatingNav),
    matching: find.byIcon(switch (label) {
      'Podcasts' => navSectionIcon(NavSection.podcasts),
      _ => navSectionIcon(NavSection.audiobooks),
    }),
  );

  ScrollPosition listOf(WidgetTester tester, String section) => tester
      .state<ScrollableState>(
        find
            .ancestor(
              of: find.text('$section row 0', skipOffstage: false),
              matching: find.byType(Scrollable),
            )
            .first,
      )
      .position;

  testWidgets('search opens from the app bar and on Cmd+K, on the section '
      'showing', (tester) async {
    tester.view.physicalSize = _phone;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final searched = <NavSection>[];
    await tester.pumpWidget(
      PlayerScope(
        player: player,
        child: wrapForTest(
          HomeShell(
            order: const [NavSection.podcasts, NavSection.audiobooks],
            sectionBuilder: (context, section, slots) =>
                _FakeSection(section: section, slots: slots),
            onSearch: searched.add,
          ),
        ),
      ),
    );
    await settle(tester);

    await tester.tap(find.byTooltip('Search').first);
    await tester.tap(navItem('Audiobooks'));
    await settle(tester);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);

    expect(searched, [NavSection.podcasts, NavSection.audiobooks]);
  });

  testWidgets('a page opens under the one player and nav, which stay put', (
    tester,
  ) async {
    player.queueEpisode(ep(1));
    await pumpShell(tester);
    final dock = tester.state(find.byType(PlayerDock));
    final nav = tester.state(find.byType(HomeFloatingNav));
    final mini = tester.getRect(find.byType(MiniPlayer));
    final bar = tester.getRect(find.byType(HomeFloatingNav));

    await tester.tap(find.text('podcasts row 1'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    // Mid-transition: the page moves, the block doesn't.
    expect(find.text('inside podcasts page 1'), findsOneWidget);
    expect(find.text('podcasts row 1'), findsOneWidget);
    expect(find.byType(PlayerDock), findsOneWidget);
    expect(find.byType(MiniPlayer), findsOneWidget);
    expect(find.byType(HomeFloatingNav), findsOneWidget);
    expect(tester.getRect(find.byType(MiniPlayer)), mini);
    expect(tester.getRect(find.byType(HomeFloatingNav)), bar);

    await settle(tester);
    expect(find.text('inside podcasts page 1'), findsOneWidget);
    expect(find.byType(PlayerDock), findsOneWidget);
    expect(tester.state(find.byType(PlayerDock)), same(dock));
    expect(tester.state(find.byType(HomeFloatingNav)), same(nav));
    expect(tester.getRect(find.byType(MiniPlayer)), mini);
  });

  testWidgets('each section keeps its pages and scroll while another shows', (
    tester,
  ) async {
    await pumpShell(tester);
    await tester.tap(find.text('podcasts row 2'));
    await settle(tester);
    expect(find.text('inside podcasts page 2'), findsOneWidget);

    await tester.tap(navItem('Audiobooks'));
    await settle(tester);
    expect(find.text('audiobooks row 0'), findsOneWidget);
    expect(find.text('inside podcasts page 2'), findsNothing);
    listOf(tester, 'audiobooks').jumpTo(300);
    await tester.pump();

    await tester.tap(navItem('Podcasts'));
    await settle(tester);
    expect(find.text('inside podcasts page 2'), findsOneWidget);

    await tester.tap(navItem('Audiobooks'));
    await settle(tester);
    expect(listOf(tester, 'audiobooks').pixels, 300);
  });

  testWidgets('turning between the phone and wide layouts keeps every '
      "section's pages", (tester) async {
    await pumpShell(tester);
    await tester.tap(find.text('podcasts row 1'));
    await settle(tester);
    await tester.tap(navItem('Audiobooks'));
    await settle(tester);
    await tester.tap(find.text('audiobooks row 2'));
    await settle(tester);

    tester.view.physicalSize = const Size(1280, 800);
    await settle(tester);
    expect(find.byType(HomeNavRail), findsOneWidget);
    expect(find.text('inside audiobooks page 2'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(HomeNavRail),
        matching: find.byIcon(navSectionIcon(NavSection.podcasts)),
      ),
    );
    await settle(tester);
    expect(find.text('inside podcasts page 1'), findsOneWidget);

    tester.view.physicalSize = _phone;
    await settle(tester);
    expect(find.byType(HomeNavRail), findsNothing);
    expect(find.text('inside podcasts page 1'), findsOneWidget);
    await tester.tap(navItem('Audiobooks'));
    await settle(tester);
    expect(find.text('inside audiobooks page 2'), findsOneWidget);
  });

  testWidgets(
    'tapping the section showing goes back to its root, then its top',
    (tester) async {
      await pumpShell(tester);
      listOf(tester, 'podcasts').jumpTo(200);
      await tester.pump();
      await tester.tap(find.text('podcasts row 5'));
      await settle(tester);
      await tester.tap(find.text('deeper'));
      await settle(tester);
      expect(find.text('inside podcasts page 5, deeper'), findsOneWidget);

      await tester.tap(navItem('Podcasts'));
      await settle(tester);
      expect(find.textContaining('inside podcasts page'), findsNothing);
      expect(listOf(tester, 'podcasts').pixels, 200);

      await tester.tap(navItem('Podcasts'));
      await settle(tester);
      expect(listOf(tester, 'podcasts').pixels, 0);
    },
  );

  testWidgets('back closes the player, pops the section, then goes to the '
      'first section, then leaves', (tester) async {
    final platformCalls = <String>[];
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        platformCalls.add(call.method);
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    player.queueEpisode(ep(1));
    await pumpShell(tester);

    await tester.tap(navItem('Audiobooks'));
    await settle(tester);
    await tester.tap(find.text('audiobooks row 3'));
    await settle(tester);
    await tester.tap(find.byType(MiniPlayer));
    await settle(tester);
    expect(find.byType(NowPlayingView), findsOneWidget);

    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.byType(NowPlayingView), findsNothing);
    expect(find.text('inside audiobooks page 3'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text('inside audiobooks page 3'), findsNothing);
    expect(find.text('audiobooks row 0'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text('podcasts row 0'), findsOneWidget);
    expect(find.text('audiobooks row 0'), findsNothing);
    expect(platformCalls, isNot(contains('SystemNavigator.pop')));

    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(platformCalls, contains('SystemNavigator.pop'));
  });

  testWidgets('a notification link opens its page in its own section', (
    tester,
  ) async {
    await pumpShell(tester);
    await tester.tap(find.text('podcasts row 1'));
    await settle(tester);

    DeepLinkService.instance.push(
      const DeepLink(
        section: NavSection.audiobooks,
        objectType: 'book',
        objectId: '7',
      ),
    );
    await settle(tester);
    expect(find.text('inside audiobooks link 7'), findsOneWidget);

    DeepLinkService.instance.push(
      const DeepLink(
        section: NavSection.podcasts,
        objectType: 'podcast',
        objectId: '9',
      ),
    );
    await settle(tester);
    expect(find.text('inside podcasts link 9'), findsOneWidget);

    // The page it replaced is gone: the section went back to its root first.
    await tester.binding.handlePopRoute();
    await settle(tester);
    expect(find.text('podcasts row 0'), findsOneWidget);
    expect(find.textContaining('inside podcasts page'), findsNothing);
  });

  testWidgets('pages are padded clear of the nav, and of the player too once '
      'something is queued', (tester) async {
    await pumpShell(tester);
    await tester.tap(find.text('podcasts row 0'));
    await settle(tester);
    expect(_padding['podcasts root'], kFloatingNavReserve);
    expect(_padding['podcasts page 0'], kFloatingNavReserve);

    player.queueEpisode(ep(1));
    await settle(tester);
    expect(
      _padding['podcasts page 0'],
      kFloatingNavReserve + kMiniPlayerHeight,
    );
    expect(_padding['podcasts root'], kFloatingNavReserve + kMiniPlayerHeight);
    // Nothing the page lays out above its padding hides behind the block.
    expect(
      _phone.height - _padding['podcasts page 0']!,
      lessThanOrEqualTo(tester.getTopLeft(find.byType(MiniPlayer)).dy),
    );
  });

  testWidgets('a wide window keeps the player bar along the foot of every '
      'page', (tester) async {
    player.queueEpisode(ep(1));
    await pumpShell(tester, size: const Size(1280, 800));
    final dock = tester.state(find.byType(PlayerDock));
    final bar = tester.element(find.byType(PlayerBar));
    await tester.tap(find.text('podcasts row 1'));
    await settle(tester);

    expect(find.text('inside podcasts page 1'), findsOneWidget);
    expect(find.byType(PlayerBar), findsOneWidget);
    expect(tester.element(find.byType(PlayerBar)), same(bar));
    expect(tester.state(find.byType(PlayerDock)), same(dock));
    expect(_padding['podcasts page 1'], 0);
    final page = tester.getRect(
      find
          .ancestor(
            of: find.text('inside podcasts page 1'),
            matching: find.byType(Scaffold),
          )
          .first,
    );
    expect(
      page.bottom,
      lessThanOrEqualTo(tester.getTopLeft(find.byType(PlayerBar)).dy),
    );
  });
}
