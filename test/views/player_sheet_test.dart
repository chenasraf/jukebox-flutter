import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/podcast_kind.dart';
import 'package:jukebox/views/player/cover_colors.dart';
import 'package:jukebox/views/player/mini_player.dart';
import 'package:jukebox/views/player/now_playing_view.dart';
import 'package:jukebox/views/player/player_controls.dart';
import 'package:jukebox/views/player/player_glide_paint.dart';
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

/// What a travelling copy last painted, on screen.
List<Rect> painted(WidgetTester tester, Finder copy) {
  final box = tester.renderObject<RenderGlidePaint>(copy);
  final origin = box.localToGlobal(Offset.zero);
  return [for (final rect in box.painted) rect.shift(origin)];
}

void expectNear(Rect actual, Rect expected, {double within = 2}) {
  expect(actual.left, closeTo(expected.left, within));
  expect(actual.top, closeTo(expected.top, within));
  expect(actual.width, closeTo(expected.width, within));
  expect(actual.height, closeTo(expected.height, within));
}

/// [middle] sits strictly between [a] and [b] wherever those two differ.
void expectBetween(Rect middle, Rect a, Rect b) {
  void check(double m, double x, double y) {
    if ((x - y).abs() < 1) return;
    expect(m, inExclusiveRange(x < y ? x : y, x < y ? y : x));
  }

  check(middle.center.dx, a.center.dx, b.center.dx);
  check(middle.center.dy, a.center.dy, b.center.dy);
  check(middle.width, a.width, b.width);
  check(middle.height, a.height, b.height);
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

      // Slow and barely moved: back down.
      await tester.timedDrag(
        find.text('Episode 1'),
        Offset(0, -sheet.travel * PlayerSheetController.commitDistance * 0.5),
        const Duration(seconds: 2),
      );
      await settle(tester);
      expect(sheet.value, 0);

      // Slow but a deliberate push up: carries on open.
      await tester.timedDrag(
        find.text('Episode 1'),
        Offset(0, -sheet.travel * PlayerSheetController.commitDistance * 1.5),
        const Duration(seconds: 2),
      );
      await settle(tester);
      expect(sheet.value, 1);

      // A slow push down from the header carries on closed.
      await tester.timedDrag(
        find.text('Now playing'),
        Offset(0, sheet.travel * PlayerSheetController.commitDistance * 1.5),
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
      await player.playEpisodes([for (var i = 1; i <= 30; i++) ep(i)]);
      final sheet = await dock(tester);
      await tester.tap(find.byType(MiniPlayer));
      await settle(tester);
      expect(sheet.value, 1);

      final scroll = tester
          .widget<CustomScrollView>(find.byType(CustomScrollView))
          .controller!;
      // Down into the queue, well past where the tabs pin.
      await tester.timedDrag(
        find.text('Now playing'),
        const Offset(0, -700),
        const Duration(seconds: 1),
      );
      await settle(tester);
      await tester.timedDragFrom(
        const Offset(200, 600),
        const Offset(0, -300),
        const Duration(seconds: 1),
      );
      await settle(tester);
      final scrolled = scroll.offset;
      expect(find.byType(NowPlayingCompactBar), findsOneWidget);

      await tester.timedDragFrom(
        const Offset(200, 500),
        const Offset(0, 120),
        const Duration(seconds: 1),
      );
      await settle(tester);
      expect(sheet.value, 1);
      expect(scroll.offset, lessThan(scrolled));

      // Back at the top, the same drag takes the sheet down.
      await tester.dragFrom(const Offset(200, 500), Offset(0, scrolled + 100));
      await settle(tester);
      expect(scroll.offset, 0);
      await tester.dragFrom(const Offset(200, 300), const Offset(0, 400));
      await settle(tester);
      expect(sheet.value, 0);
    });

    testWidgets('a short quick flick opens and closes it', (tester) async {
      player.queueEpisode(ep(1));
      final sheet = await dock(tester);

      await tester.fling(find.text('Episode 1'), const Offset(0, -40), 600);
      await settle(tester);
      expect(sheet.value, 1);

      await tester.fling(find.text('Now playing'), const Offset(0, 40), 600);
      await settle(tester);
      expect(sheet.value, 0);
    });

    testWidgets('the title travels from the mini player to the full player', (
      tester,
    ) async {
      player.queueEpisode(ep(1));
      final sheet = await dock(tester);
      Finder glided(String text) => find.descendant(
        of: find.byKey(const ValueKey('player-sheet-glide')),
        matching: find.text(text),
      );
      final miniTitle = tester.getRect(
        find.descendant(
          of: find.byType(MiniPlayer),
          matching: find.text('Episode 1'),
        ),
      );
      final miniSubtitle = tester.getRect(
        find.descendant(
          of: find.byType(MiniPlayer),
          matching: find.text('Show 1'),
        ),
      );
      await tester.tap(find.text('Episode 1'));
      await settle(tester);
      Rect inFull(String text) => tester.getRect(
        find.descendant(
          of: find.byType(NowPlayingTitle),
          matching: find.text(text),
        ),
      );
      final fullTitle = inFull('Episode 1');
      final fullSubtitle = inFull('Show 1');

      void expectNear(Rect actual, Rect expected) {
        expect(actual.left, closeTo(expected.left, 2));
        expect(actual.top, closeTo(expected.top, 2));
        expect(actual.width, closeTo(expected.width, 2));
        expect(actual.height, closeTo(expected.height, 2));
      }

      sheet.jumpTo(0.001);
      await tester.pump();
      expectNear(tester.getRect(glided('Episode 1')), miniTitle);
      expectNear(tester.getRect(glided('Show 1')), miniSubtitle);

      sheet.jumpTo(0.5);
      await tester.pump();
      final size = tester.widget<Text>(glided('Episode 1')).style!.fontSize!;
      final theme = Theme.of(tester.element(find.byType(NowPlayingView)));
      expect(
        size,
        inExclusiveRange(
          theme.textTheme.titleSmall!.fontSize!,
          theme.textTheme.titleLarge!.fontSize!,
        ),
      );
      final between = tester.getCenter(glided('Episode 1')).dy;
      expect(
        between,
        inExclusiveRange(fullTitle.center.dy, miniTitle.center.dy),
      );

      sheet.jumpTo(0.999);
      await tester.pump();
      expectNear(tester.getRect(glided('Episode 1')), fullTitle);
      expectNear(tester.getRect(glided('Show 1')), fullSubtitle);
    });

    testWidgets('progress and play/pause travel into Now Playing', (
      tester,
    ) async {
      await player.playEpisode(ep(1));
      final sheet = await dock(tester);
      engine.emitPosition(const Duration(minutes: 30));
      await tester.pump();
      Finder inMini(Finder f) =>
          find.descendant(of: find.byType(MiniPlayer), matching: f);
      final miniLine = tester.getRect(inMini(find.byType(PlayerProgressLine)));
      final miniPlay = tester.getRect(inMini(find.byType(PlayPauseButton)));

      await tester.tap(find.text('Episode 1'));
      await settle(tester);
      final fullTrack = seekTrackIn(tester.getRect(find.byType(Slider)));
      final fullPlay = tester.getRect(
        find.descendant(
          of: find.byType(TransportRow),
          matching: find.byType(PlayPauseButton),
        ),
      );
      final progress = find.byKey(const ValueKey('glide-progress'));
      final play = find.byKey(const ValueKey('glide-play'));

      void expectLive(List<Rect> drawn, double fraction) =>
          expect(drawn[1].width, closeTo(drawn[0].width * fraction, 0.5));

      sheet.jumpTo(0.001);
      await tester.pump();
      expectNear(painted(tester, progress)[0], miniLine);
      expectLive(painted(tester, progress), 0.5);
      expectNear(painted(tester, play)[0], miniPlay);

      sheet.jumpTo(0.5);
      await tester.pump();
      expectBetween(painted(tester, progress)[0], miniLine, fullTrack);
      expectBetween(painted(tester, play)[0], miniPlay, fullPlay);
      engine.emitPosition(const Duration(minutes: 45));
      await tester.pump();
      expectLive(painted(tester, progress), 0.75);

      sheet.jumpTo(0.999);
      await tester.pump();
      expectNear(painted(tester, progress)[0], fullTrack);
      expectLive(painted(tester, progress), 0.75);
      expectNear(painted(tester, play)[0], fullPlay);

      // Settled at either end, the real buttons take the taps.
      sheet.jumpTo(1);
      await tester.pump();
      expect(play, findsNothing);
      await tester.tap(
        find.descendant(
          of: find.byType(TransportRow),
          matching: find.byTooltip('Pause'),
        ),
      );
      await tester.pump();
      expect(engine.pauses, 1);
      sheet.jumpTo(0);
      await tester.pump();
      await tester.tap(inMini(find.byTooltip('Play')));
      await tester.pump();
      expect(engine.plays, 2);
    });

    testWidgets("the mini player's card grows into Now Playing", (
      tester,
    ) async {
      player.queueEpisode(ep(1));
      final sheet = await dock(tester);
      final miniCard = tester.getRect(find.byType(MiniPlayer));
      final scheme = Theme.of(
        tester.element(find.byType(MiniPlayer)),
      ).colorScheme;

      sheet.jumpTo(0.5);
      await tester.pump();
      final frame = find.byKey(const ValueKey('player-sheet-frame'));
      expectBetween(tester.getRect(frame), miniCard, Offset.zero & _screen);
      expect(
        tester.widget<Material>(frame).color,
        Color.lerp(miniPlayerBackground(scheme), scheme.surface, 0.5),
      );
      expect(
        tester.widget<Material>(frame).borderRadius,
        BorderRadius.circular(8),
      );
    });

    testWidgets('the docked player takes the cover colours, even late', (
      tester,
    ) async {
      const cover = 'https://x/palette-cover.jpg';
      player.queueEpisode(
        const PodcastEpisode(
          id: 1,
          title: 'Episode 1',
          podcastTitle: 'Show 1',
          duration: 3600,
          image: cover,
        ),
      );
      final sheet = await dock(tester);
      Color card() => tester
          .widget<Material>(
            find
                .descendant(
                  of: find.byType(MiniPlayer),
                  matching: find.byType(Material),
                )
                .first,
          )
          .color!;
      final app = Theme.of(tester.element(find.byType(MiniPlayer))).colorScheme;
      expect(card(), miniPlayerBackground(app));

      // The palette is worked out after the player is already showing, as
      // when the cover could only be read once the app had signed back in.
      final palette = ColorScheme.fromSeed(seedColor: Colors.red);
      debugRememberCoverColors(cover, Brightness.light, palette);
      await tester.pump();
      expect(card(), miniPlayerBackground(palette));
      expect(card(), isNot(miniPlayerBackground(app)));

      sheet.jumpTo(0.5);
      await tester.pump();
      expect(
        tester
            .widget<Material>(find.byKey(const ValueKey('player-sheet-frame')))
            .color,
        Color.lerp(miniPlayerBackground(palette), palette.surface, 0.5),
      );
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

    ScrollController scrollOf(WidgetTester tester) => tester
        .widget<CustomScrollView>(find.byType(CustomScrollView))
        .controller!;

    /// Where the tabs pin, found by asking a tab to show its content.
    Future<double> collapseOffset(WidgetTester tester) async {
      await tester.tap(find.text('Queue'));
      await settle(tester);
      final offset = scrollOf(tester).offset;
      await tester.tap(inCompact(find.text('Episode 1')));
      await settle(tester);
      expect(scrollOf(tester).offset, 0);
      return offset;
    }

    testWidgets('never rests between the full player and the pinned tabs', (
      tester,
    ) async {
      await player.playEpisodes([for (var i = 1; i <= 30; i++) ep(i)]);
      await open(tester);
      final scroll = scrollOf(tester);
      final collapse = await collapseOffset(tester);
      expect(collapse, greaterThan(200));

      // A slow, short scroll falls back to the full player.
      await tester.timedDragFrom(
        const Offset(200, 600),
        Offset(0, -collapse * 0.3),
        const Duration(seconds: 2),
      );
      await settle(tester);
      expect(scroll.offset, 0);

      // A slow one past halfway goes on to the pinned tabs.
      await tester.timedDragFrom(
        const Offset(200, 700),
        Offset(0, -collapse * 0.7),
        const Duration(seconds: 2),
      );
      await settle(tester);
      expect(scroll.offset, closeTo(collapse, 0.5));

      // A short flick goes the way it was flung.
      await tester.flingFrom(const Offset(200, 500), const Offset(0, 60), 1000);
      await settle(tester);
      expect(scroll.offset, 0);
      await tester.flingFrom(
        const Offset(200, 600),
        const Offset(0, -60),
        1000,
      );
      await settle(tester);
      expect(scroll.offset, closeTo(collapse, 0.5));

      // Once pinned, the queue scrolls freely.
      await tester.timedDragFrom(
        const Offset(200, 600),
        const Offset(0, -150),
        const Duration(seconds: 2),
      );
      await settle(tester);
      expect(scroll.offset, closeTo(collapse + 150, 20));
    });

    testWidgets('the cover and title travel into the compact bar', (
      tester,
    ) async {
      await player.playEpisodes([for (var i = 1; i <= 30; i++) ep(i)]);
      await open(tester);
      final collapse = await collapseOffset(tester);
      final fullCover = tester.getRect(find.byType(PodcastCover).first);
      final fullTitle = tester.getRect(
        find.descendant(
          of: find.byType(NowPlayingTitle),
          matching: find.text('Episode 1'),
        ),
      );

      final gesture = await tester.startGesture(const Offset(200, 700));
      await gesture.moveBy(const Offset(0, -30));
      await gesture.moveBy(Offset(0, -(collapse / 2 - 30)));
      await tester.pump();
      Finder hero(Finder finder) => find.descendant(
        of: find.byKey(const ValueKey('now-playing-hero')),
        matching: finder,
      );
      final midCover = tester.getRect(hero(find.byType(PodcastCover)));
      final midTitle = tester.getRect(hero(find.text('Episode 1')));
      await gesture.up();
      await settle(tester);
      expect(scrollOf(tester).offset, closeTo(collapse, 0.5));
      final compactCover = tester.getRect(inCompact(find.byType(PodcastCover)));
      final compactTitle = tester.getRect(inCompact(find.text('Episode 1')));

      expect(
        midCover.width,
        inExclusiveRange(compactCover.width, fullCover.width),
      );
      expect(midCover.top, inExclusiveRange(compactCover.top, fullCover.top));
      expect(
        midTitle.center.dy,
        inExclusiveRange(compactTitle.center.dy, fullTitle.center.dy),
      );
      expect(
        midTitle.height,
        inExclusiveRange(compactTitle.height, fullTitle.height),
      );
    });

    testWidgets('everything the bar shares travels into it, background too', (
      tester,
    ) async {
      await player.playEpisodes([for (var i = 1; i <= 30; i++) ep(i)]);
      engine.emitPosition(const Duration(minutes: 15));
      await open(tester);
      final collapse = await collapseOffset(tester);
      Finder inFull(Finder f) =>
          find.descendant(of: find.byType(TransportRow), matching: f);
      // The button a tooltip belongs to, the box the copy travels between.
      Finder button(Finder Function(Finder) within, String tooltip) => within(
        find.ancestor(
          of: find.byTooltip(tooltip),
          matching: find.byType(IconButton),
        ),
      ).first;
      const tooltips = [
        'Previous',
        'Back 15 seconds',
        'Forward 30 seconds',
        'Next',
      ];
      final fullTrack = seekTrackIn(tester.getRect(find.byType(Slider)));
      final fullPlay = tester.getRect(inFull(find.byType(PlayPauseButton)));
      final fullButtons = {
        for (final t in tooltips) t: tester.getRect(button(inFull, t)),
      };

      final gesture = await tester.startGesture(const Offset(200, 700));
      await gesture.moveBy(const Offset(0, -30));
      await gesture.moveBy(Offset(0, -(collapse / 2 - 30)));
      await tester.pump();
      Finder hero(Finder f) => find.descendant(
        of: find.byKey(const ValueKey('now-playing-hero')),
        matching: f,
      );
      final midTrack = painted(
        tester,
        hero(find.byKey(const ValueKey('glide-progress'))),
      );
      final midPlay = painted(
        tester,
        hero(find.byKey(const ValueKey('glide-play'))),
      )[0];
      final icons = {
        'Previous': Icons.skip_previous_rounded,
        'Back 15 seconds': Icons.rotate_left_rounded,
        'Forward 30 seconds': Icons.rotate_right_rounded,
        'Next': Icons.skip_next_rounded,
      };
      final midButtons = {
        for (final MapEntry(:key, :value) in icons.entries)
          key: painted(
            tester,
            hero(find.byKey(ValueKey('glide-${value.codePoint}'))),
          )[0],
      };
      final background = find.byKey(const ValueKey('compact-background'));
      final midBackground = tester.getRect(background);
      final midColor = tester
          .widget<Material>(
            find.descendant(of: background, matching: find.byType(Material)),
          )
          .color!;
      expect(midTrack[1].width, closeTo(midTrack[0].width * 0.25, 0.5));

      await gesture.up();
      await settle(tester);
      expect(scrollOf(tester).offset, closeTo(collapse, 0.5));
      final compactLine = tester.getRect(
        inCompact(find.byType(PlayerProgressLine)),
      );
      final compactPlay = tester.getRect(
        inCompact(find.byType(PlayPauseButton)),
      );
      expectBetween(midTrack[0], fullTrack, compactLine);
      expectBetween(midPlay, fullPlay, compactPlay);
      for (final t in tooltips) {
        expectBetween(
          midButtons[t]!,
          fullButtons[t]!,
          tester.getRect(button(inCompact, t)),
        );
      }

      // The full player's area shrinks into the bar's card, taking on its
      // colour on the way.
      final card = tester.getRect(background);
      expect(card.height, kCompactPlayerHeight);
      expect(midBackground.top, card.top);
      expect(
        midBackground.height,
        inExclusiveRange(card.height, _screen.height - 48),
      );
      expect(midColor.a, inExclusiveRange(0.0, 1.0));
    });

    // The gesture inset reaches higher than the gesture line it guards, so
    // it is set taller here than the padding the layout has to clear.
    for (final bar in [
      (name: 'gesture line', padding: 24.0, gestures: 32.0),
      (name: 'navigation buttons', padding: 48.0, gestures: 0.0),
    ]) {
      testWidgets('clears the system ${bar.name} and fades the queue out', (
        tester,
      ) async {
        tester.view.viewPadding = FakeViewPadding(bottom: bar.padding);
        tester.view.padding = FakeViewPadding(bottom: bar.padding);
        tester.view.systemGestureInsets = FakeViewPadding(bottom: bar.gestures);
        await player.playEpisodes([for (var i = 1; i <= 30; i++) ep(i)]);
        await open(tester);
        final fade = find.byKey(const ValueKey('now-playing-bottom-fade'));
        final surface = Theme.of(
          tester.element(find.byType(TabBar)),
        ).colorScheme.surface;
        LinearGradient gradient() =>
            (tester
                            .widget<DecoratedBox>(
                              find.descendant(
                                of: fade,
                                matching: find.byType(DecoratedBox),
                              ),
                            )
                            .decoration
                        as BoxDecoration)
                    .gradient!
                as LinearGradient;

        // Open and unscrolled, the tabs end right where the system's bar
        // begins, and under them is nothing but the background.
        final bottom = _screen.height - bar.padding;
        expect(
          tester.getRect(find.byType(TabBar)).bottom,
          closeTo(bottom, 0.5),
        );
        expect(tester.getRect(fade), Rect.fromLTRB(0, bottom, 400, 860));
        expect(gradient().colors, [surface, surface]);

        // Browsing the queue, it fades out a little above the bar, and its
        // last row still scrolls up clear of the fade.
        await tester.drag(find.text('Now playing'), const Offset(0, -9000));
        await settle(tester);
        final fadeRect = tester.getRect(fade);
        expect(fadeRect.height, bar.padding + 24);
        expect(gradient().colors.first, surface.withValues(alpha: 0));
        expect(gradient().colors.last, surface);
        expect(
          tester.getBottomLeft(row('Episode 30')).dy,
          closeTo(fadeRect.top, 1),
        );
      });
    }

    testWidgets('tapping a tab scrolls its content into view', (tester) async {
      await player.playEpisodes([ep(1), ep(2), ep(3)]);
      await open(tester);
      // The queue starts under the fade at the foot, if it is built at all.
      final first = row('Episode 1');
      final fade = tester.getRect(
        find.byKey(const ValueKey('now-playing-bottom-fade')),
      );
      expect(
        first.evaluate().isEmpty ||
            tester.getTopLeft(first).dy >= fade.top - 0.5,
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
