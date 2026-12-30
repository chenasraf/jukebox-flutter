import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:jukebox/player/playable.dart';
import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/subtitles.dart';
import 'package:jukebox/player/video_engine.dart';
import 'package:jukebox/player/video_kind.dart';
import 'package:jukebox/views/home/home_app_bar_spec.dart';
import 'package:jukebox/views/player/now_playing_view.dart';
import 'package:jukebox/views/player/player_scope.dart';
import 'package:jukebox/views/player/video_area.dart';
import 'package:jukebox/views/podcasts/podcast_widgets.dart';
import 'package:jukebox/views/videos/series_view.dart';
import 'package:jukebox/views/videos/videos_controller.dart';
import 'package:jukebox/views/videos/videos_section_view.dart';
import 'package:jukebox_core/models/nav_section.dart';
import 'package:jukebox_core/models/video.dart';
import 'package:jukebox_core/services/deep_link_service.dart';

import '../helpers/fake_audio_engine.dart';
import '../helpers/test_app.dart';
import '../helpers/video_fixtures.dart';

class FakeFullscreenSystem implements FullscreenSystem {
  final calls = <String>[];

  @override
  Future<void> enter({required bool phone}) async =>
      calls.add(phone ? 'enter phone' : 'enter');

  @override
  Future<void> exit({required bool phone}) async =>
      calls.add(phone ? 'exit phone' : 'exit');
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
    engine = FakeAudioEngine(clips: false)..loadedDuration = null;
    player = PlayerController(
      engine: engine,
      cache: MemoryCacheStore(),
      kinds: PlayableKinds([
        VideoKind(
          stream: (id) => (uri: Uri.parse('https://x/v/$id'), headers: {}),
        ),
      ]),
      sleepFade: Duration.zero,
    );
  });

  tearDown(() {
    VideoOutput.instance.value = null;
    player.dispose();
  });

  void phone(WidgetTester tester, {Size size = const Size(400, 900)}) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Widget host(Widget child) =>
      PlayerScope(player: player, child: wrapForTest(child));

  group('the Videos section', () {
    late FakeVideoService service;
    late VideosController controller;
    late ValueNotifier<HomeAppBarSpec?> appBar;
    late ValueNotifier<DeepLink?> deepLink;

    setUp(() {
      service = FakeVideoService();
      controller = VideosController(service: service);
      appBar = ValueNotifier(null);
      deepLink = ValueNotifier(null);
    });

    tearDown(() => controller.dispose());

    Future<void> pumpSection(WidgetTester tester) async {
      phone(tester, size: const Size(400, 2400));
      await tester.pumpWidget(
        host(
          VideosSectionView(
            scrollController: ScrollController(),
            controller: controller,
            appBarSpec: appBar,
            deepLink: deepLink,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    double top(WidgetTester tester, String text) =>
        tester.getTopLeft(find.text(text).first).dy;

    testWidgets('continue watching, then the shows, then the other videos', (
      tester,
    ) async {
      await pumpSection(tester);

      expect(find.text('Continue watching'), findsOneWidget);
      expect(find.text('Shows'), findsOneWidget);
      expect(find.text('Other videos'), findsOneWidget);
      expect(top(tester, 'Continue watching'), lessThan(top(tester, 'Shows')));
      expect(top(tester, 'Shows'), lessThan(top(tester, 'Other videos')));

      // Last watched first.
      final continueRow = find.byKey(const ValueKey('videos-continue'));
      expect(
        tester
            .getTopLeft(
              find.descendant(
                of: continueRow,
                matching: find.byKey(const ValueKey('continue-11')),
              ),
            )
            .dx,
        lessThan(
          tester
              .getTopLeft(
                find.descendant(
                  of: continueRow,
                  matching: find.byKey(const ValueKey('continue-1')),
                ),
              )
              .dx,
        ),
      );

      expect(find.byKey(const ValueKey('show-Night Shift')), findsOneWidget);
      expect(find.text('3 seasons · 4 episodes'), findsOneWidget);
      expect(find.text('The Lighthouse'), findsOneWidget);
      expect(find.byKey(const ValueKey('watched-2')), findsOneWidget);
      expect(find.byKey(const ValueKey('progress-1')), findsWidgets);
      expect(find.byKey(const ValueKey('progress-2')), findsNothing);
      expect(service.calls, ['videos']);
    });

    testWidgets('a film plays and the player comes up', (tester) async {
      await pumpSection(tester);
      await tester.tap(find.text('The Lighthouse'));
      await tester.pumpAndSettle();
      expect(player.current?.key, VideoPlayable.keyOf(2));
      expect(player.queue.map((e) => e.key), ['video:1', 'video:2']);
      expect(player.currentIndex, 1);
    });

    testWidgets('says when there are no videos', (tester) async {
      service.videos = const [];
      await pumpSection(tester);
      expect(find.text('No videos yet'), findsOneWidget);
    });

    testWidgets('a link plays its video, and another opens its show', (
      tester,
    ) async {
      await pumpSection(tester);
      deepLink.value = const DeepLink(
        section: NavSection.videos,
        objectType: kVideoLinkType,
        objectId: '2',
      );
      await tester.pumpAndSettle();
      expect(player.current?.key, 'video:2');

      deepLink.value = const DeepLink(
        section: NavSection.videos,
        objectType: kSeriesLinkType,
        objectId: 'Night Shift',
      );
      await tester.pumpAndSettle();
      expect(find.byType(SeriesView), findsOneWidget);
    });

    testWidgets('a show opens its page', (tester) async {
      await pumpSection(tester);
      await tester.tap(find.byKey(const ValueKey('show-Night Shift')));
      await tester.pumpAndSettle();
      expect(find.byType(SeriesView), findsOneWidget);
      expect(service.calls, contains('series Night Shift'));
    });
  });

  group('a show\'s page', () {
    late FakeVideoService service;

    setUp(() => service = FakeVideoService());

    Future<void> pumpSeries(WidgetTester tester) async {
      phone(tester, size: const Size(400, 3000));
      await tester.pumpWidget(
        host(SeriesView(name: 'Night Shift', service: service)),
      );
      await tester.pumpAndSettle();
    }

    double top(WidgetTester tester, String text) =>
        tester.getTopLeft(find.text(text).first).dy;

    testWidgets('lists the specials, then each season in order', (
      tester,
    ) async {
      await pumpSeries(tester);
      expect(find.text('Specials'), findsOneWidget);
      expect(find.text('Season 1'), findsOneWidget);
      expect(find.text('Season 2'), findsOneWidget);
      expect(top(tester, 'Specials'), lessThan(top(tester, 'Season 1')));
      expect(top(tester, 'Season 1'), lessThan(top(tester, 'Season 2')));
      expect(find.text('2 episodes'), findsOneWidget);
      expect(find.text('Episode 1 · Pilot'), findsOneWidget);
      expect(find.text('Episode 2 · Second'), findsOneWidget);
      expect(find.text('Behind the scenes'), findsOneWidget);
      expect(find.byKey(const ValueKey('progress-11')), findsOneWidget);
    });

    testWidgets('plays a season on its own', (tester) async {
      await pumpSeries(tester);
      await tester.tap(find.byKey(const ValueKey('play-season-1')));
      await tester.pumpAndSettle();
      expect(player.queue.map((e) => e.key), ['video:10', 'video:11']);
      expect(player.current?.key, 'video:10');
    });

    testWidgets('an episode plays its season from there', (tester) async {
      await pumpSeries(tester);
      await tester.tap(find.text('Episode 2 · Second'));
      await tester.pumpAndSettle();
      expect(player.current?.key, 'video:11');
      expect(player.queue.map((e) => e.key), ['video:10', 'video:11']);
    });

    testWidgets('a place saved while it shows comes in at once', (
      tester,
    ) async {
      await service.fetchVideos();
      await pumpSeries(tester);
      expect(find.byKey(const ValueKey('watched-10')), findsNothing);
      service.recordProgress(10, null);
      await tester.pump();
      expect(find.byKey(const ValueKey('watched-10')), findsOneWidget);
    });
  });

  group('the video in Now Playing', () {
    late SubtitleController subtitles;

    setUp(() {
      subtitles = SubtitleController(
        source: FakeSubtitleSource(
          tracks: {
            1: const [VideoSubtitle(label: 'EN', language: 'en', url: 'u')],
          },
          texts: {'1:0': englishVtt},
        ),
      );
      SubtitleController.install(subtitles);
    });

    Future<void> playFilm() async {
      await player.playItem(
        VideoPlayable(video(1, title: 'Holiday', duration: 600)),
      );
      await subtitles.showVideo(1);
    }

    testWidgets('takes the art\'s place, 16:9, with the poster until it '
        'plays', (tester) async {
      phone(tester);
      await playFilm();
      await tester.pumpWidget(host(const NowPlayingView()));
      await tester.pump();

      final area = find.byKey(const ValueKey('video-area'));
      expect(area, findsOneWidget);
      final size = tester.getSize(area);
      expect(size.width / size.height, closeTo(16 / 9, 0.01));
      expect(find.byKey(const ValueKey('fake-surface')), findsNothing);
      expect(find.byIcon(Icons.movie_outlined), findsWidgets);
      // Skips of ten seconds, and no speed, as on the web.
      expect(find.text('10'), findsWidgets);
      expect(find.text('1×'), findsNothing);
    });

    testWidgets('shows the picture once the engine draws it', (tester) async {
      phone(tester);
      await playFilm();
      VideoOutput.instance.value = FakeVideoView();
      await tester.pumpWidget(host(const NowPlayingView()));
      await tester.pump();
      expect(find.byKey(const ValueKey('fake-surface')), findsOneWidget);
    });

    testWidgets('shows the subtitles picked, none until then', (tester) async {
      phone(tester);
      await playFilm();
      VideoOutput.instance.value = FakeVideoView();
      await tester.pumpWidget(host(const NowPlayingView()));
      await tester.pump();
      player.position.value = const Duration(seconds: 2);
      await tester.pump();
      expect(find.byKey(const ValueKey('subtitle-text')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('subtitles-button')));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.text('EN'));
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pump(const Duration(milliseconds: 500));
      expect(subtitles.selected, 0);
      expect(find.text('Hello there'), findsOneWidget);

      player.position.value = const Duration(seconds: 10);
      await tester.pump();
      expect(find.byKey(const ValueKey('subtitle-text')), findsNothing);
    });

    testWidgets('a tap plays or pauses it', (tester) async {
      phone(tester);
      await playFilm();
      await tester.pumpWidget(host(const NowPlayingView()));
      await tester.pump();
      final pauses = engine.pauses;
      await tester.tap(find.byKey(const ValueKey('video-area')));
      await tester.pump(const Duration(milliseconds: 400));
      expect(engine.pauses, pauses + 1);
    });
  });

  group('fullscreen', () {
    late FakeFullscreenSystem system;
    late VideoFullscreen fullscreen;

    setUp(() {
      system = FakeFullscreenSystem();
      fullscreen = VideoFullscreen(system: system);
    });

    Future<void> pumpArea(WidgetTester tester, Size size) async {
      phone(tester, size: size);
      await player.playItem(VideoPlayable(video(1, title: 'Holiday')));
      VideoOutput.instance.value = FakeVideoView();
      await tester.pumpWidget(
        host(VideoArea(player: player, width: 320, fullscreen: fullscreen)),
      );
      await tester.pump();
    }

    testWidgets('turns a phone on its side, and back on leaving', (
      tester,
    ) async {
      await pumpArea(tester, const Size(400, 800));
      await tester.tap(find.byKey(const ValueKey('video-fullscreen')));
      await tester.pumpAndSettle();
      expect(fullscreen.active, isTrue);
      expect(system.calls, ['enter phone']);
      expect(
        find.byKey(const ValueKey('video-fullscreen-page')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('fake-surface')), findsWidgets);

      await tester.tap(find.byKey(const ValueKey('video-fullscreen-exit')));
      await tester.pumpAndSettle();
      expect(fullscreen.active, isFalse);
      expect(system.calls, ['enter phone', 'exit phone']);
      expect(find.byKey(const ValueKey('video-fullscreen-page')), findsNothing);
    });

    testWidgets('a tablet stays as it is held', (tester) async {
      await pumpArea(tester, const Size(1000, 800));
      await tester.tap(find.byKey(const ValueKey('video-fullscreen')));
      await tester.pumpAndSettle();
      expect(system.calls, ['enter']);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(system.calls, ['enter', 'exit']);
    });

    testWidgets('leaves once the video is gone from the player', (
      tester,
    ) async {
      await pumpArea(tester, const Size(400, 800));
      await tester.tap(find.byKey(const ValueKey('video-fullscreen')));
      await tester.pumpAndSettle();
      await player.clear();
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('video-fullscreen-page')), findsNothing);
      expect(system.calls.last, 'exit phone');
    });

    testWidgets('the controls hide while it plays, a tap bringing them back', (
      tester,
    ) async {
      await pumpArea(tester, const Size(400, 800));
      await tester.tap(find.byKey(const ValueKey('video-fullscreen')));
      await tester.pumpAndSettle();
      engine.emit(playing: true);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      AnimatedOpacity controls() => tester.widget<AnimatedOpacity>(
        find.descendant(
          of: find.byKey(const ValueKey('video-fullscreen-page')),
          matching: find.byType(AnimatedOpacity),
        ),
      );
      expect(controls().opacity, 0);
      await tester.tapAt(const Offset(200, 400));
      await tester.pump();
      expect(controls().opacity, 1);
      await player.pause();
      await tester.pumpAndSettle();
    });
  });

  group('the cover a player shows without one', () {
    testWidgets('is the kind\'s glyph', (tester) async {
      final glyphs = {
        PlayableKind.radio: Icons.radio_outlined,
        PlayableKind.track: Icons.music_note_rounded,
        PlayableKind.video: Icons.movie_outlined,
        PlayableKind.audiobook: Icons.auto_stories_outlined,
        PlayableKind.podcast: Icons.podcasts,
      };
      for (final MapEntry(key: kind, value: icon) in glyphs.entries) {
        expect(kindGlyph(kind), icon);
        await tester.pumpWidget(
          wrapForTest(
            SizedBox(width: 80, child: PodcastCover.ofKind(kind, url: null)),
          ),
        );
        expect(find.byIcon(icon), findsOneWidget);
      }
      expect(kindGlyph(null), Icons.podcasts);
    });
  });
}
