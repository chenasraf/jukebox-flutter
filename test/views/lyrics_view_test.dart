import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/podcast_kind.dart';
import 'package:jukebox/player/track_kind.dart';
import 'package:jukebox/services/lyrics_service.dart';
import 'package:jukebox/views/player/lyrics_view.dart';
import 'package:jukebox/views/player/now_playing_view.dart';
import 'package:jukebox/views/player/player_bar.dart';
import 'package:jukebox/views/player/player_dock.dart';
import 'package:jukebox/views/player/player_scope.dart';
import 'package:jukebox_core/models/lyrics.dart';
import 'package:jukebox_core/models/music.dart';
import 'package:jukebox_core/models/podcast.dart';
import 'package:jukebox_core/services/api_client.dart';

import '../helpers/fake_audio_engine.dart';
import '../helpers/test_app.dart';

/// Answers from [answers] by track id; a track missing from it fails as
/// offline when [offline], else has no lyrics.
class FakeLyricsService extends LyricsService {
  final Map<int, TrackLyrics?> answers;
  final bool offline;
  final calls = <int>[];

  FakeLyricsService(this.answers, {this.offline = false});

  @override
  bool isKnown(int trackId) => false;

  @override
  Future<TrackLyrics?> fetch(int trackId) async {
    calls.add(trackId);
    if (offline) throw const OfflineException('offline');
    return answers[trackId];
  }
}

const timed = TrackLyrics(
  source: LyricsSource.file,
  synced: true,
  lines: [
    LyricsLine(time: Duration(seconds: 2), text: 'First line'),
    LyricsLine(time: Duration(seconds: 5), text: 'Second line'),
    LyricsLine(time: Duration(seconds: 9), text: 'Third line'),
  ],
);

final long = TrackLyrics(
  synced: true,
  lines: [
    for (var i = 0; i < 40; i++)
      LyricsLine(
        time: Duration(seconds: i * 3),
        text: 'Line $i',
      ),
  ],
);

const plain = TrackLyrics(
  synced: false,
  lines: [
    LyricsLine(text: 'A verse'),
    LyricsLine(text: ''),
    LyricsLine(text: 'A chorus'),
  ],
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const secureStorage = MethodChannel(
    'plugins.it_nomads.com/flutter_secure_storage',
  );

  late FakeAudioEngine engine;
  late PlayerController player;

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorage, (call) async => null);
  });

  setUp(() {
    engine = FakeAudioEngine();
    player = PlayerController(
      engine: engine,
      cache: MemoryCacheStore(),
      kinds: PlayableKinds([
        PodcastKind(
          stream: (e) => (uri: Uri.parse('https://x/e/${e.id}'), headers: {}),
        ),
        TrackKind(
          stream: (id) => (uri: Uri.parse('https://x/t/$id'), headers: {}),
        ),
      ]),
      random: math.Random(3),
      sleepFade: Duration.zero,
    );
  });

  tearDown(() => player.dispose());

  TrackPlayable song(int id) =>
      TrackPlayable(MusicTrack(id: id, title: 'Song $id', duration: 180));

  Future<void> pumpView(WidgetTester tester, LyricsService service) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LyricsView(player: player, service: service),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();
  }

  bool isCurrent(WidgetTester tester, String text) => tester
      .widget<LyricsLineTile>(find.widgetWithText(LyricsLineTile, text))
      .current;

  group('timed lyrics', () {
    testWidgets('mark the line being sung as the song plays', (tester) async {
      await player.playItem(song(1));
      await pumpView(tester, FakeLyricsService({1: timed}));

      expect(find.text('First line'), findsOneWidget);
      expect(isCurrent(tester, 'First line'), isFalse, reason: 'not yet sung');

      engine.emitPosition(const Duration(seconds: 3));
      await tester.pump();
      expect(isCurrent(tester, 'First line'), isTrue);
      expect(isCurrent(tester, 'Second line'), isFalse);

      engine.emitPosition(const Duration(seconds: 6));
      await tester.pump();
      expect(isCurrent(tester, 'First line'), isFalse);
      expect(isCurrent(tester, 'Second line'), isTrue);
      await tester.pumpAndSettle();
    });

    testWidgets('play the song from a line tapped', (tester) async {
      await player.playItem(song(1));
      await player.pause();
      await pumpView(tester, FakeLyricsService({1: timed}));

      await tester.tap(find.text('Third line'));
      await tester.pumpAndSettle();
      expect(engine.seeks.last, const Duration(seconds: 9));
      expect(player.isPlaying, isTrue);
      expect(isCurrent(tester, 'Third line'), isTrue);
    });

    group('long enough to scroll', () {
      late Size screen;

      Future<void> pumpLong(WidgetTester tester) async {
        screen = const Size(400, 400);
        tester.view.physicalSize = screen;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await player.playItem(song(1));
        await pumpView(tester, FakeLyricsService({1: long}));
        await tester.pumpAndSettle();
      }

      bool onScreen(WidgetTester tester, String text) {
        final finder = find.text(text);
        if (finder.evaluate().isEmpty) return false;
        final rect = tester.getRect(finder);
        return rect.top >= 0 && rect.bottom <= screen.height;
      }

      final chip = find.byKey(const ValueKey('lyrics-follow'));
      double chipOpacity(WidgetTester tester) => tester
          .widget<AnimatedOpacity>(
            find.ancestor(of: chip, matching: find.byType(AnimatedOpacity)),
          )
          .opacity;

      testWidgets('keep the line being sung in view', (tester) async {
        await pumpLong(tester);
        expect(onScreen(tester, 'Line 30'), isFalse);

        engine.emitPosition(const Duration(seconds: 90));
        await tester.pumpAndSettle();
        expect(onScreen(tester, 'Line 30'), isTrue);
        expect(isCurrent(tester, 'Line 30'), isTrue);
      });

      testWidgets('scrolled by hand, stop following and offer to resume', (
        tester,
      ) async {
        await pumpLong(tester);
        expect(chipOpacity(tester), 0);

        await tester.drag(find.text('Line 2'), const Offset(0, -300));
        await tester.pumpAndSettle();
        expect(chipOpacity(tester), 1);

        engine.emitPosition(const Duration(seconds: 3));
        await tester.pumpAndSettle();
        expect(onScreen(tester, 'Line 1'), isFalse, reason: 'left alone');

        await tester.tap(chip);
        await tester.pumpAndSettle();
        expect(chipOpacity(tester), 0);
        expect(onScreen(tester, 'Line 1'), isTrue);
      });

      testWidgets('resume following by themselves a while after', (
        tester,
      ) async {
        await pumpLong(tester);
        await tester.drag(find.text('Line 2'), const Offset(0, -300));
        await tester.pumpAndSettle();
        expect(chipOpacity(tester), 1);

        await tester.pump(const Duration(seconds: 5));
        await tester.pumpAndSettle();
        expect(chipOpacity(tester), 0);
        expect(onScreen(tester, 'Line 0'), isTrue);
      });
    });
  });

  testWidgets('untimed lyrics read as text, no line marked or tappable', (
    tester,
  ) async {
    await player.playItem(song(1));
    await pumpView(tester, FakeLyricsService({1: plain}));

    expect(find.text('A verse'), findsOneWidget);
    expect(find.text('A chorus'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(LyricsLineTile),
        matching: find.byType(InkWell),
      ),
      findsNothing,
    );
    engine.emitPosition(const Duration(seconds: 30));
    await tester.pump();
    expect(isCurrent(tester, 'A verse'), isFalse);
  });

  testWidgets('a song without lyrics says so quietly', (tester) async {
    await player.playItem(song(1));
    await pumpView(tester, FakeLyricsService({}));
    expect(find.text('No lyrics for this song'), findsOneWidget);
  });

  testWidgets('offline, lyrics need the server', (tester) async {
    await player.playItem(song(1));
    await pumpView(tester, FakeLyricsService({}, offline: true));
    expect(find.text('Lyrics need your server'), findsOneWidget);
  });

  testWidgets('the next track brings its own lyrics', (tester) async {
    final service = FakeLyricsService({1: timed, 2: plain});
    await player.playAll([song(1), song(2)]);
    await pumpView(tester, service);
    expect(find.text('First line'), findsOneWidget);

    await player.next();
    await tester.pump();
    await tester.pump();
    expect(find.text('A verse'), findsOneWidget);
    expect(find.text('First line'), findsNothing);
    expect(service.calls, [1, 2]);
  });

  group('Now Playing', () {
    Future<void> openNowPlaying(
      WidgetTester tester,
      LyricsService service,
    ) async {
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        PlayerScope(
          player: player,
          child: wrapForTest(NowPlayingView(lyrics: service)),
        ),
      );
      await tester.pump();
    }

    testWidgets('has a Lyrics tab for a track, following the song', (
      tester,
    ) async {
      await player.playItem(song(1));
      await openNowPlaying(tester, FakeLyricsService({1: timed}));

      expect(find.widgetWithText(Tab, 'Lyrics'), findsOneWidget);
      await tester.tap(find.widgetWithText(Tab, 'Lyrics'));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.text('Second line'), findsOneWidget);

      engine.emitPosition(const Duration(seconds: 5));
      await tester.pump();
      expect(isCurrent(tester, 'Second line'), isTrue);

      await tester.tap(find.text('Third line'));
      await tester.pump();
      expect(engine.seeks.last, const Duration(seconds: 9));
      expect(isCurrent(tester, 'Third line'), isTrue);
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('leaves the full player open as the lyrics move on', (
      tester,
    ) async {
      await player.playItem(song(1));
      await openNowPlaying(tester, FakeLyricsService({1: long}));
      await tester.tap(find.widgetWithText(Tab, 'Lyrics'));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      // Back up to the full player.
      await tester.drag(
        find.widgetWithText(Tab, 'Lyrics'),
        const Offset(0, 900),
      );
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      final tabsTop = tester.getRect(find.widgetWithText(Tab, 'Lyrics')).top;
      expect(tabsTop, greaterThan(600));

      await tester.pump(const Duration(seconds: 5));
      engine.emitPosition(const Duration(seconds: 90));
      for (var i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(tester.getRect(find.widgetWithText(Tab, 'Lyrics')).top, tabsTop);
    });

    testWidgets('has no Lyrics tab for an episode', (tester) async {
      await player.playItem(
        EpisodePlayable(const PodcastEpisode(id: 1, title: 'E', duration: 60)),
      );
      await openNowPlaying(tester, FakeLyricsService({}));

      expect(find.widgetWithText(Tab, 'Queue'), findsOneWidget);
      expect(find.widgetWithText(Tab, 'Lyrics'), findsNothing);
    });
  });

  group('desktop', () {
    Future<void> pumpDock(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      addTearDown(() => PlayerPanelState.open.value = null);
      await tester.pumpWidget(
        PlayerScope(
          player: player,
          child: const MaterialApp(
            home: Scaffold(
              body: PlayerDock(wide: true, child: SizedBox.expand()),
            ),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('the bar opens lyrics in the side panel for a track', (
      tester,
    ) async {
      await player.playItem(song(1));
      await pumpDock(tester);

      final bar = find.byType(PlayerBar);
      final button = find.descendant(
        of: bar,
        matching: find.byTooltip('Lyrics'),
      );
      expect(button, findsOneWidget);
      await tester.tap(button);
      await tester.pump();
      expect(PlayerPanelState.open.value, PlayerPanelTab.lyrics);
      expect(find.byType(LyricsView), findsOneWidget);
    });

    testWidgets('the bar has no lyrics for an episode', (tester) async {
      await player.playItem(
        EpisodePlayable(const PodcastEpisode(id: 1, title: 'E', duration: 60)),
      );
      await pumpDock(tester);
      expect(
        find.descendant(
          of: find.byType(PlayerBar),
          matching: find.byTooltip('Lyrics'),
        ),
        findsNothing,
      );
    });
  });
}
