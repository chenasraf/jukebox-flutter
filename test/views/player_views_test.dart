import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/podcast_kind.dart';
import 'package:jukebox/views/player/now_playing_view.dart';
import 'package:jukebox/views/player/player_bar.dart';
import 'package:jukebox/views/player/player_dock.dart';
import 'package:jukebox/views/player/player_scope.dart';
import 'package:jukebox/views/player/playing_indicator.dart';
import 'package:jukebox/views/player/queue_list.dart';
import 'package:jukebox/views/podcasts/podcast_view.dart';
import 'package:jukebox_core/models/podcast.dart';

import '../helpers/fake_audio_engine.dart';
import '../helpers/test_app.dart';

PodcastEpisode ep(int id) => PodcastEpisode(
  id: id,
  title: 'Episode $id',
  podcastTitle: 'Show $id',
  duration: 3600,
);

/// Lets a route transition finish without waiting on the playing bars, which
/// never settle.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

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

  Widget host(Widget child) =>
      PlayerScope(player: player, child: wrapForTest(child));

  Future<void> phone(WidgetTester tester) async {
    tester.view.physicalSize = const Size(400, 860);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  group('mini player', () {
    testWidgets('stays hidden while nothing is queued', (tester) async {
      await phone(tester);
      await tester.pumpWidget(
        host(const PlayerDock(wide: false, child: SizedBox.expand())),
      );
      expect(find.text('Episode 1'), findsNothing);
      expect(find.byTooltip('Play'), findsNothing);
    });

    testWidgets('shows what is queued and plays it', (tester) async {
      await phone(tester);
      await tester.pumpWidget(
        host(const PlayerDock(wide: false, child: SizedBox.expand())),
      );
      player.queueEpisode(ep(1));
      await tester.pump();

      expect(find.text('Episode 1'), findsOneWidget);
      expect(find.text('Show 1'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);

      await tester.tap(find.byTooltip('Play'));
      await tester.pump();
      expect(engine.plays, 1);
      expect(engine.loads.single.uri.toString(), 'https://x/1');
      expect(find.byTooltip('Pause'), findsOneWidget);

      await tester.tap(find.byTooltip('Pause'));
      await tester.pump();
      expect(engine.pauses, 1);
      expect(find.byTooltip('Play'), findsOneWidget);
    });

    testWidgets('pads the content for the room it takes', (tester) async {
      await phone(tester);
      late double bottom;
      await tester.pumpWidget(
        host(
          PlayerDock(
            wide: false,
            child: Builder(
              builder: (context) {
                bottom = MediaQuery.paddingOf(context).bottom;
                return const SizedBox.expand();
              },
            ),
          ),
        ),
      );
      expect(bottom, 0);
      player.queueEpisode(ep(1));
      await tester.pump();
      expect(bottom, greaterThan(60));
    });

    testWidgets('a tap opens Now Playing, a swipe down closes it', (
      tester,
    ) async {
      await phone(tester);
      player.queueEpisode(ep(1));
      await tester.pumpWidget(
        host(const PlayerDock(wide: false, child: SizedBox.expand())),
      );
      await tester.tap(find.text('Episode 1'));
      await settle(tester);
      expect(find.byType(NowPlayingView), findsOneWidget);
      expect(find.text('Now playing'), findsOneWidget);

      await tester.fling(find.text('Now playing'), const Offset(0, 400), 1500);
      await settle(tester);
      expect(find.byType(NowPlayingView), findsNothing);
    });

    testWidgets('a swipe up opens Now Playing', (tester) async {
      await phone(tester);
      player.queueEpisode(ep(1));
      await tester.pumpWidget(
        host(const PlayerDock(wide: false, child: SizedBox.expand())),
      );
      await tester.fling(find.text('Episode 1'), const Offset(0, -200), 1200);
      await settle(tester);
      expect(find.byType(NowPlayingView), findsOneWidget);
    });
  });

  group('Now Playing', () {
    Future<void> open(WidgetTester tester) async {
      await phone(tester);
      await tester.pumpWidget(host(const NowPlayingView()));
      await tester.pump();
    }

    testWidgets('shows the episode with its transport', (tester) async {
      await player.playEpisodes([ep(1), ep(2)]);
      await open(tester);

      expect(find.text('Episode 1'), findsWidgets);
      // Once in the player's title; the queue below repeats it as it fades
      // out under the tabs.
      expect(
        find.descendant(
          of: find.byType(NowPlayingTitle),
          matching: find.text('Show 1'),
        ),
        findsOneWidget,
      );
      expect(find.byTooltip('Back 15 seconds'), findsOneWidget);
      expect(find.byTooltip('Forward 30 seconds'), findsOneWidget);
      expect(find.byTooltip('Pause'), findsOneWidget);
      expect(find.text('0:00'), findsOneWidget);
      expect(find.text('-1:00:00'), findsOneWidget);
      expect(find.byType(Slider), findsOneWidget);
      expect(find.text('Queue'), findsOneWidget);
      expect(find.text('Info'), findsOneWidget);
    });

    testWidgets('skip forward and next reach the engine', (tester) async {
      await player.playEpisodes([ep(1), ep(2)]);
      await open(tester);

      await tester.tap(find.byTooltip('Forward 30 seconds'));
      await tester.pump();
      expect(engine.seeks.last, const Duration(seconds: 30));

      await tester.tap(find.byTooltip('Next'));
      await tester.pump();
      expect(player.currentEpisode?.id, 2);
      expect(find.text('Show 2'), findsOneWidget);
    });

    testWidgets('a tap on the cover pauses and plays', (tester) async {
      await player.playEpisodes([ep(1), ep(2)]);
      await open(tester);
      final cover = find.bySemanticsLabel('Pause');

      await tester.tap(cover.first);
      await tester.pump();
      expect(player.isPlaying, isFalse);

      await tester.tap(find.bySemanticsLabel('Play').first);
      await tester.pump();
      expect(player.isPlaying, isTrue);
    });

    testWidgets('a short swipe on the cover springs back, a full one moves', (
      tester,
    ) async {
      await player.playEpisodes([ep(1), ep(2)]);
      await open(tester);
      final pages = find.byType(PageView);

      final drag = await tester.startGesture(tester.getCenter(pages));
      await drag.moveBy(const Offset(-20, 0));
      await drag.moveBy(const Offset(-240, 0));
      await tester.pump();
      // The incoming title takes over past halfway, before letting go.
      expect(player.currentEpisode?.id, 1);
      expect(
        find.descendant(
          of: find.byType(NowPlayingView),
          matching: find.text('Show 2'),
        ),
        findsWidgets,
      );
      await drag.moveBy(const Offset(200, 0));
      await drag.up();
      await settle(tester);
      expect(player.currentEpisode?.id, 1);

      await tester.fling(pages, const Offset(-300, 0), 1000);
      await settle(tester);
      expect(player.currentEpisode?.id, 2);
      expect(player.isPlaying, isTrue);
    });

    testWidgets('speed is picked from its panel', (tester) async {
      await player.playEpisode(ep(1));
      await open(tester);

      await tester.tap(find.text('1×'));
      await settle(tester);
      await tester.tap(find.text('1.5×'));
      await settle(tester);
      expect(engine.speeds.last, 1.5);
      expect(find.text('1.5×'), findsOneWidget);
    });

    testWidgets('a sleep timer shows the time left', (tester) async {
      await player.playEpisode(ep(1));
      await open(tester);

      await tester.tap(find.byTooltip('Sleep timer'));
      await settle(tester);
      await tester.tap(find.text('End of episode'));
      await settle(tester);
      expect(player.sleepTimer.isActive, isTrue);
      expect(find.text('End'), findsOneWidget);
      player.cancelSleepTimer();
    });

    testWidgets('the queue tab holds the queue', (tester) async {
      await player.playEpisodes([ep(1), ep(2), ep(3)]);
      await open(tester);
      expect(find.byType(QueueList, skipOffstage: false), findsOneWidget);
    });
  });

  group('queue list', () {
    Future<void> show(WidgetTester tester) async {
      await phone(tester);
      await tester.pumpWidget(host(QueueList(player: player)));
      await tester.pump();
    }

    testWidgets('lists the queue and plays the one tapped', (tester) async {
      await player.playEpisodes([ep(1), ep(2), ep(3)]);
      await show(tester);
      expect(find.text('Episode 1'), findsOneWidget);
      expect(find.text('Episode 3'), findsOneWidget);

      await tester.tap(find.text('Episode 3'));
      await tester.pump();
      expect(player.currentEpisode?.id, 3);
      expect(engine.loads.last.uri.toString(), 'https://x/3');
    });

    testWidgets('removes an episode', (tester) async {
      await player.playEpisodes([ep(1), ep(2), ep(3)]);
      await show(tester);
      await tester.tap(find.byTooltip('Remove from queue').at(1));
      await tester.pump();
      expect(episodeIds(player.queue), [1, 3]);
      expect(find.text('Episode 2'), findsNothing);
    });

    testWidgets('swiping a row either way removes it', (tester) async {
      await player.playEpisodes([ep(1), ep(2), ep(3)]);
      await show(tester);
      await tester.fling(find.text('Episode 2'), const Offset(-600, 0), 2000);
      await settle(tester);
      expect(episodeIds(player.queue), [1, 3]);
      expect(find.text('Episode 2'), findsNothing);

      await tester.fling(find.text('Episode 3'), const Offset(600, 0), 2000);
      await settle(tester);
      expect(episodeIds(player.queue), [1]);
    });

    testWidgets('a long press opens the menu', (tester) async {
      await player.playEpisodes([ep(1), ep(2), ep(3)]);
      await show(tester);
      await tester.longPress(find.text('Episode 3'));
      await settle(tester);
      expect(find.text('Play'), findsOneWidget);
      await tester.tap(find.text('Play next'));
      await settle(tester);
      expect(episodeIds(player.queue), [1, 3, 2]);
      // The toast sits over the rows until it goes
      await tester.pump(const Duration(seconds: 5));
      await settle(tester);

      await tester.longPress(find.text('Episode 3'));
      await settle(tester);
      // Episode 3 is next already
      expect(find.text('Play next'), findsNothing);
      await tester.tap(find.text('Remove from queue').last);
      await settle(tester);
      expect(episodeIds(player.queue), [1, 2]);
    });

    testWidgets('a row menu offers the played marks', (tester) async {
      await player.playEpisodes([ep(1), ep(2)]);
      await show(tester);
      await tester.longPress(find.text('Episode 2'));
      await settle(tester);
      expect(find.text('Mark as played'), findsOneWidget);
      expect(find.text('Mark as played up to here'), findsOneWidget);
    });

    testWidgets('reorders by dragging the handle', (tester) async {
      await player.playEpisodes([ep(1), ep(2), ep(3)]);
      await show(tester);
      final handle = find.byIcon(Icons.drag_indicator_rounded).first;
      final gesture = await tester.startGesture(tester.getCenter(handle));
      await tester.pump(const Duration(milliseconds: 50));
      await gesture.moveBy(const Offset(0, 300));
      await tester.pump();
      await gesture.up();
      await settle(tester);
      expect(episodeIds(player.queue), [2, 3, 1]);
      expect(player.currentEpisode?.id, 1);
    });

    testWidgets('says when nothing is queued', (tester) async {
      await show(tester);
      expect(find.text('Nothing is queued.'), findsOneWidget);
    });
  });

  group('player bar', () {
    testWidgets('sits along the foot of a wide window and opens the queue', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await player.playEpisodes([ep(1), ep(2)]);
      await tester.pumpWidget(
        host(const PlayerDock(wide: true, child: SizedBox.expand())),
      );

      expect(find.byType(PlayerBar), findsOneWidget);
      expect(find.byType(PlayerSidePanel), findsNothing);
      await tester.tap(find.byTooltip('Queue'));
      await tester.pump();
      expect(find.byType(PlayerSidePanel), findsOneWidget);
      expect(find.text('Show 2'), findsOneWidget);
      PlayerPanelState.open.value = null;
    });
  });

  group('playing indicator', () {
    testWidgets('marks the row of the episode playing, still when paused', (
      tester,
    ) async {
      await phone(tester);
      await tester.pumpWidget(
        host(
          Column(
            children: [
              EpisodeRow(episode: ep(1), onTap: () {}),
              EpisodeRow(episode: ep(2), onTap: () {}),
            ],
          ),
        ),
      );
      expect(find.byType(PlayingBars), findsNothing);

      await player.playEpisode(ep(2));
      await tester.pump();
      final bars = tester.widget<PlayingBars>(find.byType(PlayingBars));
      expect(bars.paused, isFalse);
      expect(
        find.descendant(
          of: find.byType(EpisodeRow).at(1),
          matching: find.byType(PlayingBars),
        ),
        findsOneWidget,
      );

      await player.pause();
      await tester.pump();
      expect(
        tester.widget<PlayingBars>(find.byType(PlayingBars)).paused,
        isTrue,
      );
    });

    testWidgets('a row menu queues the episode', (tester) async {
      await phone(tester);
      await player.playEpisode(ep(1));
      await tester.pumpWidget(host(EpisodeRow(episode: ep(2), onTap: () {})));
      await tester.tap(find.byTooltip('More actions'));
      await settle(tester);
      await tester.tap(find.text('Add to queue'));
      await settle(tester);
      expect(episodeIds(player.queue), [1, 2]);
      expect(find.text('Added to the queue'), findsOneWidget);
      // The toast's own timer.
      await tester.pump(const Duration(seconds: 5));
    });
  });
}
