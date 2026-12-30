import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:jukebox/player/playable.dart';
import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/podcast_kind.dart';
import 'package:jukebox/player/track_kind.dart';
import 'package:jukebox/views/music/album_view.dart';
import 'package:jukebox/views/music/artist_view.dart';
import 'package:jukebox/views/music/genre_view.dart';
import 'package:jukebox/views/music/music_controller.dart';
import 'package:jukebox/views/music/music_section_view.dart';
import 'package:jukebox/views/player/now_playing_view.dart';
import 'package:jukebox/views/player/player_bar.dart';
import 'package:jukebox/views/player/player_dock.dart';
import 'package:jukebox/views/player/player_scope.dart';
import 'package:jukebox/views/player/playing_indicator.dart';
import 'package:jukebox_core/models/music.dart';
import 'package:jukebox_core/models/podcast.dart';
import 'package:jukebox_core/services/prefs_service.dart';

import '../helpers/fake_audio_engine.dart';
import '../helpers/music_fixtures.dart';
import '../helpers/test_app.dart';

List<String> ids(List<Playable> items) => [for (final e in items) e.id];

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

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

  tearDown(() async {
    player.dispose();
    await PrefsService.instance.setMusicPref(
      MusicPrefs.tab,
      MusicTab.albums.id,
    );
    await PrefsService.instance.setMusicPref(
      MusicPrefs.tracksSort,
      TrackSort.title.id,
    );
  });

  void phone(WidgetTester tester, {Size size = const Size(400, 1600)}) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<void> pumpPage(
    WidgetTester tester,
    Widget Function(FakeMusicService service) page,
  ) async {
    phone(tester);
    final service = FakeMusicService();
    await tester.pumpWidget(
      PlayerScope(player: player, child: wrapForTest(page(service))),
    );
    await tester.pumpAndSettle();
  }

  Future<void> pumpAlbum(WidgetTester tester) => pumpPage(
    tester,
    (service) => AlbumView(
      album: const MusicAlbum(album: 'Alpha', albumArtist: 'Ada'),
      service: service,
    ),
  );

  group('album page', () {
    testWidgets('Play plays the album in disc and track order', (tester) async {
      await pumpAlbum(tester);
      await tester.tap(find.byKey(const ValueKey('play-all')));
      await tester.pump();

      expect(ids(player.queue), ['1', '2', '3']);
      expect(player.currentIndex, 0);
      expect(player.shuffle, isFalse);
      expect(engine.loads.single.uri.toString(), 'https://x/t/1');
    });

    testWidgets('Shuffle queues the album and turns shuffle on', (
      tester,
    ) async {
      await pumpAlbum(tester);
      await tester.tap(find.byKey(const ValueKey('shuffle-all')));
      await tester.pump();

      expect(player.shuffle, isTrue);
      expect(ids(player.queue), ['1', '2', '3'], reason: 'never reordered');
      expect(player.isPlaying, isTrue);
    });

    testWidgets('a track tapped plays the album from it', (tester) async {
      await pumpAlbum(tester);
      await tester.tap(find.text('Second'));
      await tester.pump();

      expect(ids(player.queue), ['1', '2', '3']);
      expect(player.currentIndex, 1);
    });

    testWidgets('the track playing is marked, still when paused', (
      tester,
    ) async {
      await pumpAlbum(tester);
      await tester.tap(find.text('Encore'));
      await tester.pump();
      final row = find.byKey(const ValueKey('track-3'));
      final bars = find.descendant(of: row, matching: find.byType(PlayingBars));
      expect(bars, findsOneWidget);
      expect(tester.widget<PlayingBars>(bars).paused, isFalse);

      await player.pause();
      await tester.pump();
      expect(tester.widget<PlayingBars>(bars).paused, isTrue);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('track-1')),
          matching: find.byType(PlayingBars),
        ),
        findsNothing,
      );
    });

    testWidgets("a track's menu plays it next or queues it", (tester) async {
      await pumpAlbum(tester);
      player.addToQueue(
        TrackPlayable(const MusicTrack(id: 9, title: 'Elsewhere')),
      );
      await tester.pump();

      await tester.longPress(find.text('Encore'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Play next'));
      await tester.pumpAndSettle();
      expect(ids(player.queue), ['9', '3']);

      await tester.tap(
        find.descendant(
          of: find.byKey(const ValueKey('track-2')),
          matching: find.byTooltip('More'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add to queue'));
      await tester.pumpAndSettle();
      expect(ids(player.queue), ['9', '3', '2']);
      expect(player.current?.id, '9');
    });
  });

  testWidgets('an artist page plays their tracks in album order', (
    tester,
  ) async {
    await pumpPage(
      tester,
      (service) => ArtistView(name: 'Ada', service: service),
    );
    await tester.tap(find.text('Second'));
    await tester.pump();

    expect(ids(player.queue), ['1', '2', '6']);
    expect(player.currentIndex, 1);
  });

  testWidgets("a genre page's Play plays its tracks as listed", (tester) async {
    await pumpPage(
      tester,
      (service) => GenreView(
        genre: const MusicGenre(name: 'Rock', trackCount: 3),
        service: service,
      ),
    );
    await tester.tap(find.byKey(const ValueKey('play-all')));
    await tester.pump();
    expect(ids(player.queue), ['1', '2', '3']);

    await tester.tap(find.text('Encore'));
    await tester.pump();
    expect(player.current?.id, '3');
    expect(player.currentIndex, 2);
  });

  group('music section', () {
    Future<void> pumpSection(WidgetTester tester, MusicTab tab) async {
      phone(tester);
      await PrefsService.instance.setMusicPref(MusicPrefs.tab, tab.id);
      final controller = MusicController(service: FakeMusicService());
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        PlayerScope(
          player: player,
          child: wrapForTest(
            MusicSectionView(
              scrollController: ScrollController(),
              controller: controller,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('the Tracks tab plays its list from the one tapped', (
      tester,
    ) async {
      await pumpSection(tester, MusicTab.tracks);
      // By title: the untitled one goes by its file name, 5.
      await tester.tap(find.text('Opening'));
      await tester.pump();
      expect(ids(player.queue), ['5', '4', '3', '1', '2']);
      expect(player.currentIndex, 3);
    });

    testWidgets('Play and Shuffle sit at the top of the Tracks tab', (
      tester,
    ) async {
      await pumpSection(tester, MusicTab.tracks);
      await tester.tap(find.byKey(const ValueKey('shuffle-all')));
      await tester.pump();
      expect(player.shuffle, isTrue);
      expect(ids(player.queue), ['5', '4', '3', '1', '2']);
    });

    testWidgets('an album card plays the whole album from its menu', (
      tester,
    ) async {
      await pumpSection(tester, MusicTab.albums);
      await tester.longPress(find.text('Alpha'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Play'));
      // The playing bars keep moving, so nothing settles from here on.
      await settle(tester);
      expect(ids(player.queue), ['1', '2', '3']);

      final card = find.byKey(const ValueKey('album-Ada|Alpha'));
      expect(
        find.descendant(of: card, matching: find.byType(PlayingBars)),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('album-Bob|Bravo')),
          matching: find.byType(PlayingBars),
        ),
        findsNothing,
      );

      await tester.longPress(find.text('Bravo'));
      await settle(tester);
      await tester.tap(find.text('Add to queue'));
      await settle(tester);
      expect(ids(player.queue), ['1', '2', '3', '4']);
      expect(find.text('Added to the queue'), findsOneWidget);
      // The toast's own timer.
      await tester.pump(const Duration(seconds: 5));
    });
  });

  group('shuffle and repeat', () {
    Future<void> openNowPlaying(WidgetTester tester) async {
      tester.view.physicalSize = const Size(400, 860);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        PlayerScope(player: player, child: wrapForTest(const NowPlayingView())),
      );
      await tester.pump();
    }

    List<TrackPlayable> album() => [
      for (var i = 1; i <= 3; i++)
        TrackPlayable(MusicTrack(id: i, title: 'Song $i', duration: 180)),
    ];

    testWidgets('Now Playing toggles both, lit while on', (tester) async {
      await player.playAll(album());
      await openNowPlaying(tester);

      expect(find.byTooltip('Shuffle'), findsOneWidget);
      expect(find.byTooltip('Repeat'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('shuffle-toggle')));
      await tester.pump();
      expect(player.shuffle, isTrue);
      expect(find.byTooltip('Shuffle is on'), findsOneWidget);
      expect(
        tester
            .widget<IconButton>(find.byKey(const ValueKey('shuffle-toggle')))
            .isSelected,
        isTrue,
      );

      await tester.tap(find.byKey(const ValueKey('repeat-toggle')));
      await tester.pump();
      expect(player.repeat, isTrue);
      expect(find.byTooltip('Repeat is on'), findsOneWidget);

      await tester.tap(find.byKey(const ValueKey('shuffle-toggle')));
      await tester.pump();
      expect(player.shuffle, isFalse);
    });

    testWidgets('a track has no skips or speed in Now Playing', (tester) async {
      await player.playAll(album());
      await openNowPlaying(tester);

      expect(find.byTooltip('Previous'), findsWidgets);
      expect(find.byTooltip('Next'), findsWidgets);
      expect(find.textContaining('seconds'), findsNothing);
      expect(find.byTooltip('Back 15 seconds'), findsNothing);
      expect(find.text('1×'), findsNothing);
    });

    testWidgets('an episode keeps its skips and speed beside them', (
      tester,
    ) async {
      await player.playItem(
        EpisodePlayable(const PodcastEpisode(id: 1, title: 'E', duration: 60)),
      );
      await openNowPlaying(tester);

      expect(find.byTooltip('Back 15 seconds'), findsOneWidget);
      expect(find.text('1×'), findsOneWidget);
      expect(find.byKey(const ValueKey('shuffle-toggle')), findsOneWidget);
      expect(find.byKey(const ValueKey('repeat-toggle')), findsOneWidget);
    });

    testWidgets('the desktop bar has both beside the transport', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await player.playAll(album());
      await tester.pumpWidget(
        PlayerScope(
          player: player,
          child: wrapForTest(
            const PlayerDock(wide: true, child: SizedBox.expand()),
          ),
        ),
      );

      final bar = find.byType(PlayerBar);
      await tester.tap(
        find.descendant(
          of: bar,
          matching: find.byKey(const ValueKey('repeat-toggle')),
        ),
      );
      await tester.pump();
      expect(player.repeat, isTrue);
      await tester.tap(
        find.descendant(
          of: bar,
          matching: find.byKey(const ValueKey('shuffle-toggle')),
        ),
      );
      await tester.pump();
      expect(player.shuffle, isTrue);
      expect(find.text('1×'), findsNothing);
    });
  });
}
