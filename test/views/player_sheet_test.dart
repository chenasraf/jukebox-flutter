import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/podcast_kind.dart';
import 'package:jukebox/views/player/mini_player.dart';
import 'package:jukebox/views/player/now_playing_view.dart';
import 'package:jukebox/views/player/player_dock.dart';
import 'package:jukebox/views/player/player_scope.dart';
import 'package:jukebox/views/player/player_sheet.dart';
import 'package:jukebox/views/podcasts/podcast_widgets.dart';
import 'package:jukebox_core/models/podcast.dart';

import '../helpers/fake_audio_engine.dart';
import '../helpers/test_app.dart';

PodcastEpisode ep(int id) => PodcastEpisode(
  id: id,
  title: 'Episode $id',
  podcastTitle: 'Show $id',
  duration: 3600,
);

/// Lets motion finish without waiting on the playing bars, which never
/// settle.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

const _screen = Size(400, 860);
const _navKey = ValueKey('nav');
const _navHeight = 56.0;
const _navTravel = 80.0;

void main() {
  late FakeAudioEngine engine;
  late PlayerController player;

  setUp(() {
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

  Future<void> phone(WidgetTester tester, {Size size = _screen}) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Widget host(Widget child) =>
      PlayerScope(player: player, child: wrapForTest(child));

  /// The dock with a stand-in navigation bar beside it that slides away with
  /// the sheet, the way the home screen lays them out.
  Future<PlayerSheetController> dock(WidgetTester tester) async {
    await phone(tester);
    final sheet = PlayerSheetController(vsync: const TestVSync());
    addTearDown(sheet.dispose);
    await tester.pumpWidget(
      host(
        Stack(
          children: [
            PlayerDock(
              wide: false,
              sheet: sheet,
              child: const SizedBox.expand(),
            ),
            PlayerSheetSlideAway(
              sheet: sheet,
              distance: _navTravel,
              child: const Align(
                alignment: Alignment.bottomCenter,
                child: SizedBox(key: _navKey, width: 200, height: _navHeight),
              ),
            ),
          ],
        ),
      ),
    );
    return sheet;
  }

  double navTop(WidgetTester tester) =>
      tester.getTopLeft(find.byKey(_navKey)).dy;

  group('player sheet', () {
    testWidgets('opens with the finger and the nav slides away in step', (
      tester,
    ) async {
      player.queueEpisode(ep(1));
      final sheet = await dock(tester);
      final restingNav = navTop(tester);
      expect(restingNav, _screen.height - _navHeight);

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Episode 1')),
      );
      // Past the touch slop, so what follows moves the sheet one to one.
      await gesture.moveBy(const Offset(0, -30));
      await tester.pump();
      final travel = sheet.travel;
      expect(travel, closeTo(tester.getTopLeft(find.byType(MiniPlayer)).dy, 1));
      final before = sheet.value;

      await gesture.moveBy(const Offset(0, -150));
      await tester.pump();
      expect(sheet.value - before, closeTo(150 / travel, 0.001));
      expect(sheet.value, inExclusiveRange(0, 1));
      expect(find.byType(NowPlayingView), findsOneWidget);
      expect(
        navTop(tester),
        closeTo(restingNav + _navTravel * sheet.value, 0.5),
      );

      final midway = sheet.value;
      await gesture.moveBy(const Offset(0, 60));
      await tester.pump();
      expect(sheet.value, closeTo(midway - 60 / travel, 0.001));
      expect(
        navTop(tester),
        closeTo(restingNav + _navTravel * sheet.value, 0.5),
      );

      await gesture.up();
      await settle(tester);
      expect(sheet.value, 0);
      expect(navTop(tester), restingNav);
      expect(find.byType(NowPlayingView), findsNothing);
    });

    testWidgets('a release settles by position and by fling', (tester) async {
      player.queueEpisode(ep(1));
      final sheet = await dock(tester);

      // Slow and short: back down.
      await tester.timedDrag(
        find.text('Episode 1'),
        const Offset(0, -120),
        const Duration(seconds: 2),
      );
      await settle(tester);
      expect(sheet.value, 0);

      // Slow but past halfway: open.
      await tester.timedDrag(
        find.text('Episode 1'),
        Offset(0, -sheet.travel * 0.7),
        const Duration(seconds: 2),
      );
      await settle(tester);
      expect(sheet.value, 1);
      expect(navTop(tester), _screen.height - _navHeight + _navTravel);

      // A quick flick down from the header closes it.
      await tester.fling(find.text('Now playing'), const Offset(0, 80), 2000);
      await settle(tester);
      expect(sheet.value, 0);

      // A quick flick up, however short, opens it.
      await tester.fling(find.text('Episode 1'), const Offset(0, -60), 2000);
      await settle(tester);
      expect(sheet.value, 1);
      expect(find.byType(NowPlayingView), findsOneWidget);
    });

    testWidgets('dragging down scrolls the content back before closing', (
      tester,
    ) async {
      await player.playEpisodes([for (var i = 1; i <= 12; i++) ep(i)]);
      final sheet = await dock(tester);
      await tester.tap(find.byType(MiniPlayer));
      await settle(tester);
      expect(sheet.value, 1);

      final scroll = tester
          .widget<CustomScrollView>(find.byType(CustomScrollView))
          .controller!;
      await tester.drag(find.text('Now playing'), const Offset(0, -400));
      await settle(tester);
      final scrolled = scroll.offset;
      expect(scrolled, greaterThan(300));

      await tester.dragFrom(const Offset(200, 500), const Offset(0, 120));
      await settle(tester);
      expect(sheet.value, 1);
      expect(scroll.offset, lessThan(scrolled));

      // Back at the top, the same drag takes the sheet down.
      await tester.dragFrom(const Offset(200, 500), Offset(0, scrolled + 100));
      await settle(tester);
      await tester.dragFrom(const Offset(200, 300), const Offset(0, 400));
      await settle(tester);
      expect(sheet.value, 0);
    });

    testWidgets('back closes it', (tester) async {
      player.queueEpisode(ep(1));
      final sheet = await dock(tester);
      await tester.tap(find.text('Episode 1'));
      await settle(tester);
      expect(sheet.value, 1);

      await tester.binding.handlePopRoute();
      await settle(tester);
      expect(sheet.value, 0);
      expect(find.byType(NowPlayingView), findsNothing);
      expect(find.byType(MiniPlayer), findsOneWidget);
    });
  });

  group('Now Playing scroll', () {
    Future<void> open(WidgetTester tester, {Size size = _screen}) async {
      await phone(tester, size: size);
      await tester.pumpWidget(host(const NowPlayingView()));
      await tester.pump();
    }

    Finder row(String title) =>
        find.ancestor(of: find.text(title), matching: find.byType(ListTile));

    Finder inCompact(Finder finder) => find.descendant(
      of: find.byType(NowPlayingCompactBar),
      matching: finder,
    );

    testWidgets('keeps the content clear of the system gesture area', (
      tester,
    ) async {
      tester.view.viewPadding = const FakeViewPadding(bottom: 24);
      tester.view.padding = const FakeViewPadding(bottom: 24);
      tester.view.systemGestureInsets = const FakeViewPadding(bottom: 40);
      await player.playEpisodes([for (var i = 1; i <= 12; i++) ep(i)]);
      await open(tester);

      await tester.drag(find.text('Now playing'), const Offset(0, -6000));
      await settle(tester);
      expect(
        tester.getBottomLeft(row('Episode 12')).dy,
        closeTo(_screen.height - 40 - 16, 1),
      );
    });

    testWidgets('tapping a tab scrolls its content into view', (tester) async {
      await player.playEpisodes([ep(1), ep(2), ep(3)]);
      await open(tester);
      // The queue starts below the fold, if it is built at all yet.
      final first = row('Episode 1');
      expect(
        first.evaluate().isEmpty ||
            tester.getTopLeft(first).dy >= _screen.height - 1,
        isTrue,
      );

      await tester.tap(find.text('Queue'));
      await settle(tester);
      final top = tester.getTopLeft(row('Episode 1')).dy;
      expect(top, greaterThanOrEqualTo(kCompactPlayerHeight + 48 - 1));
      expect(
        tester.getBottomLeft(row('Episode 3')).dy,
        lessThan(_screen.height),
      );
      expect(find.byType(NowPlayingCompactBar), findsOneWidget);
    });

    testWidgets('the player shrinks into a working bar above the tabs', (
      tester,
    ) async {
      await player.playEpisodes([for (var i = 1; i <= 12; i++) ep(i)]);
      await open(tester);
      expect(find.byType(NowPlayingCompactBar), findsNothing);

      await tester.drag(find.text('Now playing'), const Offset(0, -1200));
      await settle(tester);
      final bar = find.byType(NowPlayingCompactBar);
      expect(bar, findsOneWidget);
      expect(tester.getTopLeft(bar).dy, 0);
      expect(tester.getSize(bar).height, kCompactPlayerHeight);
      expect(kCompactPlayerHeight, greaterThan(kMiniPlayerHeight));
      // Only the bar's controls are left on screen.
      expect(find.byTooltip('Pause'), findsOneWidget);
      expect(inCompact(find.byTooltip('Previous')), findsOneWidget);
      expect(inCompact(find.byTooltip('Next')), findsOneWidget);
      expect(inCompact(find.byTooltip('Back 15 seconds')), findsOneWidget);
      expect(inCompact(find.byTooltip('Forward 30 seconds')), findsOneWidget);

      await tester.tap(inCompact(find.byTooltip('Pause')));
      await tester.pump();
      expect(engine.pauses, 1);
      expect(inCompact(find.byTooltip('Play')), findsOneWidget);

      await tester.tap(inCompact(find.byTooltip('Next')));
      await tester.pump();
      expect(player.currentEpisode?.id, 2);

      // A tap on the bar itself brings the full player back.
      await tester.tap(inCompact(find.text('Episode 2')));
      await settle(tester);
      expect(find.byType(NowPlayingCompactBar), findsNothing);
      expect(find.text('Now playing'), findsOneWidget);
    });

    testWidgets('a narrow bar keeps previous/next and drops the skips', (
      tester,
    ) async {
      await player.playEpisodes([for (var i = 1; i <= 12; i++) ep(i)]);
      await open(tester, size: const Size(320, 700));
      await tester.drag(find.text('Now playing'), const Offset(0, -1200));
      await settle(tester);
      expect(inCompact(find.byTooltip('Pause')), findsOneWidget);
      expect(inCompact(find.byTooltip('Next')), findsOneWidget);
      expect(inCompact(find.byTooltip('Forward 30 seconds')), findsNothing);
      expect(inCompact(find.byTooltip('Back 15 seconds')), findsNothing);
    });

    testWidgets('the compact bar runs from the end in a right-to-left locale', (
      tester,
    ) async {
      await player.playEpisodes([for (var i = 1; i <= 12; i++) ep(i)]);
      await phone(tester);
      await tester.pumpWidget(
        host(
          const Directionality(
            textDirection: TextDirection.rtl,
            child: NowPlayingView(),
          ),
        ),
      );
      await tester.pump();
      await tester.drag(find.text('Now playing'), const Offset(0, -1200));
      await settle(tester);

      final cover = tester.getCenter(inCompact(find.byType(PodcastCover)));
      final title = tester.getCenter(inCompact(find.text('Episode 1')));
      final pause = tester.getCenter(inCompact(find.byTooltip('Pause')));
      final previous = tester.getCenter(inCompact(find.byTooltip('Previous')));
      final next = tester.getCenter(inCompact(find.byTooltip('Next')));
      expect(cover.dx, greaterThan(_screen.width / 2));
      expect(cover.dx, greaterThan(title.dx));
      expect(title.dx, greaterThan(pause.dx));
      expect(previous.dx, greaterThan(next.dx));
    });
  });
}
