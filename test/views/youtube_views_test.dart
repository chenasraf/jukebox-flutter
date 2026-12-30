import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:jukebox/cast/cast_engine.dart';
import 'package:jukebox/cast/cast_session.dart';
import 'package:jukebox/downloads/stream_links.dart';
import 'package:jukebox/player/picture_in_picture.dart';
import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/video_engine.dart';
import 'package:jukebox/player/youtube_engine.dart';
import 'package:jukebox/player/youtube_kind.dart';
import 'package:jukebox/views/home/home_app_bar_spec.dart';
import 'package:jukebox/views/player/cast_button.dart';
import 'package:jukebox/views/player/player_scope.dart';
import 'package:jukebox/views/player/video_area.dart';
import 'package:jukebox/views/videos/videos_controller.dart';
import 'package:jukebox/views/videos/videos_section_view.dart';
import 'package:jukebox/views/videos/youtube_channels_view.dart';
import 'package:jukebox/views/videos/youtube_controller.dart';
import 'package:jukebox/views/videos/youtube_tab.dart';
import 'package:jukebox/views/videos/youtube_widgets.dart';
import 'package:jukebox_core/models/nav_section.dart';
import 'package:jukebox_core/services/deep_link_service.dart';
import 'package:jukebox_core/services/prefs_service.dart';

import '../helpers/fake_audio_engine.dart';
import '../helpers/fake_cast.dart';
import '../helpers/test_app.dart';
import '../helpers/video_fixtures.dart';
import '../helpers/youtube_fixtures.dart';

class FakeFullscreenSystem implements FullscreenSystem {
  @override
  Future<void> enter({required bool phone}) async {}

  @override
  Future<void> exit({required bool phone}) async {}
}

class _FakePip implements PipPlatform {
  final window = StreamController<bool>.broadcast(sync: true);

  @override
  Stream<bool> get changes => window.stream;

  @override
  Future<bool> available() async => true;

  @override
  Future<void> setAutoEnter(bool on) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const secureStorage = MethodChannel(
    'plugins.it_nomads.com/flutter_secure_storage',
  );

  late FakeAudioEngine engine;
  late PlayerController player;
  late FakeYouTubeService service;
  late YouTubeController controller;

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorage, (call) async => null);
  });

  setUp(() {
    debugYouTubePlaysInApp = true;
    engine = FakeAudioEngine();
    player = PlayerController(
      engine: engine,
      cache: MemoryCacheStore(),
      kinds: PlayableKinds([YouTubeKind()]),
      sleepFade: Duration.zero,
    );
    service = FakeYouTubeService();
    controller = YouTubeController(service: service);
  });

  tearDown(() {
    debugYouTubePlaysInApp = null;
    youTubeCornerDismissed.value = null;
    VideoOutput.instance.value = null;
    controller.dispose();
    player.dispose();
  });

  void phone(WidgetTester tester, {Size size = const Size(400, 2400)}) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Widget host(Widget child) =>
      PlayerScope(player: player, child: wrapForTest(child));

  // Settling around a live toast runs out its clock.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  group('the Videos section\'s tabs', () {
    late ValueNotifier<HomeAppBarSpec?> appBar;
    late VideosController videos;

    setUp(() {
      appBar = ValueNotifier(null);
      videos = VideosController(service: FakeVideoService());
    });

    tearDown(() async {
      videos.dispose();
      await PrefsService.instance.setVideosTab('videos');
    });

    Future<void> pumpSection(WidgetTester tester) async {
      phone(tester);
      await tester.pumpWidget(
        host(
          VideosSectionView(
            scrollController: ScrollController(),
            controller: videos,
            youTube: controller,
            appBarSpec: appBar,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('open on Videos, and YouTube is a swipe or tap away, '
        'remembered for next time', (tester) async {
      await pumpSection(tester);
      expect(find.text('Videos'), findsOneWidget);
      expect(find.text('YouTube'), findsOneWidget);
      expect(find.text('Shows'), findsOneWidget);
      expect(find.byKey(const ValueKey('videos-play-all')), findsNothing);
      expect(appBar.value?.actions, isNotEmpty);

      await tester.tap(find.text('YouTube'));
      await tester.pumpAndSettle();
      expect(find.byType(YouTubeTab), findsOneWidget);
      expect(find.text('All videos'), findsOneWidget);
      expect(PrefsService.instance.videosTab, 'youtube');
      final actions = appBar.value!.actions;
      expect(
        actions.map((a) => a.key),
        containsAll([
          const ValueKey('youtube-check'),
          const ValueKey('youtube-about'),
        ]),
      );
    });

    testWidgets('open on YouTube when that was the last tab', (tester) async {
      await PrefsService.instance.setVideosTab('youtube');
      await pumpSection(tester);
      expect(find.byType(YouTubeTab), findsOneWidget);
      expect(find.text('Saved talk'), findsWidgets);
    });

    testWidgets('a link to a YouTube video plays it', (tester) async {
      final link = ValueNotifier<DeepLink?>(null);
      addTearDown(link.dispose);
      phone(tester);
      await tester.pumpWidget(
        host(
          VideosSectionView(
            scrollController: ScrollController(),
            controller: videos,
            youTube: controller,
            deepLink: link,
          ),
        ),
      );
      await tester.pumpAndSettle();
      link.value = const DeepLink(
        section: NavSection.videos,
        objectType: kYouTubeLinkType,
        objectId: '2',
      );
      await tester.pumpAndSettle();
      expect(player.current?.key, 'youtube:2');
    });
  });

  group('the YouTube tab', () {
    Future<void> pumpTab(WidgetTester tester) async {
      phone(tester);
      controller.load();
      await tester.pumpWidget(
        host(
          YouTubeTab(
            controller: controller,
            scrollController: ScrollController(),
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('continues the started one, then lists every video, newest '
        'first, with the web\'s marks', (tester) async {
      await pumpTab(tester);
      expect(find.text('Continue watching'), findsOneWidget);
      expect(find.byKey(const ValueKey('yt-continue-1')), findsOneWidget);
      expect(find.text('All videos'), findsOneWidget);
      for (final id in [10, 11, 20]) {
        expect(find.byKey(ValueKey('new-$id')), findsOneWidget, reason: '$id');
      }
      for (final id in [1, 2, 21]) {
        expect(find.byKey(ValueKey('new-$id')), findsNothing, reason: '$id');
      }
      expect(find.byKey(const ValueKey('yt-progress-1')), findsWidgets);
      expect(find.byKey(const ValueKey('yt-watched-2')), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Saved talk').last).dy,
        lessThan(tester.getTopLeft(find.text('Seen from two')).dy),
      );
      expect(find.byKey(const ValueKey('channel-chip-1')), findsOneWidget);
      expect(service.calls, containsAll(['videos', 'channels']));
    });

    testWidgets('says when there are none, and offers to add one', (
      tester,
    ) async {
      service.videos = [];
      service.channels = [];
      await pumpTab(tester);
      expect(find.text('No YouTube videos yet'), findsOneWidget);
      expect(find.byKey(const ValueKey('youtube-empty-add')), findsOneWidget);
    });

    testWidgets('a video plays, the list around it queued', (tester) async {
      await pumpTab(tester);
      await tester.tap(find.text('Watched talk'));
      await tester.pumpAndSettle();
      expect(player.current?.key, 'youtube:2');
      expect(player.queue.length, 6);
    });

    testWidgets('where YouTube can\'t play in the app, a video says it opens '
        'in the browser', (tester) async {
      debugYouTubePlaysInApp = false;
      await pumpTab(tester);
      await tester.tap(find.text('Watched talk'));
      await tester.pump();
      expect(player.current, isNull);
      expect(
        find.text('YouTube videos open in your browser on this computer'),
        findsOneWidget,
      );
      await settle(tester);
    });

    testWidgets('a video\'s menu says it can\'t be downloaded', (tester) async {
      await pumpTab(tester);
      await tester.longPress(find.text('Watched talk'));
      await tester.pumpAndSettle();
      final download = find.ancestor(
        of: find.text("YouTube videos can't be downloaded"),
        matching: find.byType(PopupMenuItem<int>),
      );
      expect(download, findsOneWidget);
      expect(tester.widget<PopupMenuItem<int>>(download).enabled, isFalse);
      expect(find.text('Open on YouTube'), findsOneWidget);
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();
      expect(service.calls, contains('remove 2'));
      expect(find.text('Watched talk'), findsNothing);
    });

    group('adding by link', () {
      Future<void> enter(WidgetTester tester, String text) async {
        await pumpTab(tester);
        await tester.tap(find.byKey(const ValueKey('youtube-add')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const ValueKey('youtube-link-field')),
          text,
        );
        await tester.pump();
      }

      testWidgets('a video link adds the video', (tester) async {
        await enter(tester, 'https://youtu.be/dQw4w9WgXcQ');
        expect(find.text('Add video'), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('youtube-add-submit')));
        await tester.pump();
        await tester.pump();
        expect(service.calls, contains('add https://youtu.be/dQw4w9WgXcQ'));
        expect(find.text('Added “Added one”'), findsOneWidget);
        await settle(tester);
        expect(find.text('Added one'), findsWidgets);
      });

      testWidgets('a channel link follows the channel, its videos coming in', (
        tester,
      ) async {
        await enter(tester, '@gamma');
        expect(find.text('Follow channel'), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('youtube-add-submit')));
        await tester.pump();
        await tester.pump();
        expect(service.calls, containsAllInOrder(['follow @gamma', 'videos']));
        expect(find.text('Following Gamma'), findsOneWidget);
        await settle(tester);
        expect(find.byKey(const ValueKey('channel-chip-3')), findsOneWidget);
      });

      testWidgets('anything else is refused before it reaches the server', (
        tester,
      ) async {
        await enter(tester, 'hello there');
        await tester.tap(find.byKey(const ValueKey('youtube-add-submit')));
        await tester.pump();
        expect(
          find.text("That isn't a link to a YouTube video or channel"),
          findsOneWidget,
        );
        await tester.enterText(
          find.byKey(const ValueKey('youtube-link-field')),
          'https://www.youtube.com/playlist?list=PL1',
        );
        await tester.pump();
        await tester.tap(find.byKey(const ValueKey('youtube-add-submit')));
        await tester.pump();
        expect(find.textContaining('not playlists'), findsOneWidget);
        expect(service.calls.where((c) => c.startsWith('add')), isEmpty);
      });

      testWidgets('a refusal says so and keeps the dialog', (tester) async {
        await enter(tester, 'https://youtu.be/dQw4w9WgXcQ');
        service.failure = Exception('offline');
        await tester.tap(find.byKey(const ValueKey('youtube-add-submit')));
        await tester.pump();
        await tester.pump();
        expect(find.text("Couldn't add the video"), findsOneWidget);
        expect(
          find.byKey(const ValueKey('youtube-link-field')),
          findsOneWidget,
        );
      });
    });
  });

  group('the channels', () {
    Future<void> pumpChannels(WidgetTester tester) async {
      phone(tester, size: const Size(500, 1200));
      await controller.load();
      await tester.pumpWidget(
        host(YouTubeChannelsView(controller: controller)),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('list each with its new videos counted and notifications', (
      tester,
    ) async {
      await pumpChannels(tester);
      expect(find.text('Alpha talks'), findsOneWidget);
      expect(find.text('Beta clips'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('channel-new-1')),
          matching: find.text('2'),
        ),
        findsOneWidget,
      );
      expect(
        tester
            .widget<Switch>(find.byKey(const ValueKey('channel-notify-2')))
            .value,
        isTrue,
      );
    });

    testWidgets('notifications turn on and off', (tester) async {
      await pumpChannels(tester);
      await tester.tap(find.byKey(const ValueKey('channel-notify-1')));
      await tester.pumpAndSettle();
      expect(service.calls, contains('notify 1 true'));
      expect(
        tester
            .widget<Switch>(find.byKey(const ValueKey('channel-notify-1')))
            .value,
        isTrue,
      );
    });

    testWidgets('a refused change goes back and says so', (tester) async {
      await pumpChannels(tester);
      service.failure = Exception('offline');
      await tester.tap(find.byKey(const ValueKey('channel-notify-1')));
      await tester.pump();
      await tester.pump();
      expect(
        tester
            .widget<Switch>(find.byKey(const ValueKey('channel-notify-1')))
            .value,
        isFalse,
      );
      expect(
        find.text("Couldn't change the notifications for this channel"),
        findsOneWidget,
      );
      await settle(tester);
    });

    testWidgets('unfollowing asks first, and its videos go', (tester) async {
      await pumpChannels(tester);
      await tester.tap(find.byKey(const ValueKey('channel-menu-1')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Unfollow'));
      await tester.pumpAndSettle();
      expect(find.text('Unfollow Alpha talks?'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('youtube-unfollow-confirm')));
      await tester.pumpAndSettle();
      expect(service.calls, containsAllInOrder(['unfollow 1', 'videos']));
      expect(find.text('Alpha talks'), findsNothing);
      expect(controller.videosOf(1), isEmpty);
    });

    testWidgets('checking for new videos says how many came in', (
      tester,
    ) async {
      await pumpChannels(tester);
      service.added = 2;
      await tester.tap(find.byKey(const ValueKey('youtube-check-channels')));
      await tester.pump();
      await tester.pump();
      expect(service.calls, contains('refresh'));
      expect(find.text('2 new videos'), findsOneWidget);
      await settle(tester);
      service.added = 0;
      await tester.tap(find.byKey(const ValueKey('youtube-check-channels')));
      await tester.pump();
      await tester.pump();
      expect(find.text('No new videos'), findsOneWidget);
      await settle(tester);
    });

    testWidgets('a channel opens its videos, newest first', (tester) async {
      await pumpChannels(tester);
      await tester.tap(find.text('Alpha talks'));
      await tester.pumpAndSettle();
      expect(find.byType(YouTubeChannelView), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Newer upload')).dy,
        lessThanOrEqualTo(tester.getTopLeft(find.text('Older upload')).dy),
      );
      expect(
        tester.getTopLeft(find.text('Newer upload')).dx,
        lessThan(tester.getTopLeft(find.text('Older upload')).dx),
      );
      expect(find.text('Saved talk'), findsNothing);
    });

    testWidgets('a problem reading one shows under it', (tester) async {
      service.channels = [ytChannel(1, lastError: 'Not found')];
      await pumpChannels(tester);
      expect(
        find.text("Couldn't read this channel: Not found"),
        findsOneWidget,
      );
    });
  });

  group('the YouTube player in the app', () {
    late List<FakeYouTubeBridge> pages;
    late YouTubeEngine youTube;
    late int playRequests;

    setUp(() {
      pages = [];
      playRequests = 0;
      youTube = YouTubeEngine(
        bridge: () {
          final page = FakeYouTubeBridge();
          pages.add(page);
          return page;
        },
      )..onPlayRequest = () => playRequests++;
    });

    tearDown(() => youTube.dispose());

    Future<void> load() async {
      final talk = YouTubePlayable(ytVideo(1, title: 'A talk'));
      await player.playItem(talk);
      await youTube.load([], item: talk);
    }

    testWidgets('shows the thumbnail with a play button until the first '
        'play, then YouTube\'s player, which keeps the taps', (tester) async {
      phone(tester, size: const Size(400, 800));
      await load();
      await tester.pumpWidget(host(VideoArea(player: player, width: 320)));
      await tester.pump();
      expect(find.byKey(const ValueKey('youtube-surface')), findsOneWidget);
      expect(find.byKey(const ValueKey('fake-youtube-page')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('youtube-start')));
      expect(playRequests, 1);

      await youTube.play();
      await tester.pump();
      await tester.pump();
      expect(find.byKey(const ValueKey('fake-youtube-page')), findsOneWidget);
      final pauses = engine.pauses;
      await tester.tap(find.byKey(const ValueKey('video-area')));
      await tester.pump(const Duration(milliseconds: 400));
      expect(engine.pauses, pauses, reason: 'YouTube\'s own controls get it');
    });

    testWidgets('fullscreen takes the player, Now Playing getting it back on '
        'leaving', (tester) async {
      phone(tester, size: const Size(400, 800));
      await load();
      await youTube.play();
      final fullscreen = VideoFullscreen(system: FakeFullscreenSystem());
      await tester.pumpWidget(
        host(VideoArea(player: player, width: 320, fullscreen: fullscreen)),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('video-fullscreen')));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('video-fullscreen-page')),
        findsOneWidget,
      );
      expect(find.byKey(const ValueKey('fake-youtube-page')), findsOneWidget);
      expect(
        find.byKey(const ValueKey('youtube-surface'), skipOffstage: false),
        findsNWidgets(2),
      );
      // The player's own transport stays out of the way of YouTube's.
      expect(find.byIcon(Icons.skip_next_rounded), findsNothing);

      await tester.tap(find.byKey(const ValueKey('video-fullscreen-exit')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('fake-youtube-page')), findsOneWidget);
      expect(find.byKey(const ValueKey('youtube-surface')), findsOneWidget);
      expect(pages.single.mounts, 1, reason: 'the same page moved both ways');
    });

    testWidgets('fullscreen keeps the player when the layout beneath brings '
        'in another place', (tester) async {
      phone(tester, size: const Size(400, 800));
      await load();
      await youTube.play();
      final fullscreen = VideoFullscreen(system: FakeFullscreenSystem());
      final wide = ValueNotifier(false);
      addTearDown(wide.dispose);
      await tester.pumpWidget(
        host(
          ValueListenableBuilder<bool>(
            valueListenable: wide,
            builder: (context, isWide, _) => isWide
                // The side panel a phone turned for fullscreen lays out.
                ? Row(
                    children: [
                      VideoArea(
                        key: const ValueKey('side-panel'),
                        player: player,
                        width: 200,
                        fullscreen: fullscreen,
                      ),
                    ],
                  )
                : Column(
                    children: [
                      VideoArea(
                        player: player,
                        width: 320,
                        fullscreen: fullscreen,
                      ),
                    ],
                  ),
          ),
        ),
      );
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('video-fullscreen')));
      await tester.pumpAndSettle();

      wide.value = true;
      await tester.pumpAndSettle();
      final inFullscreen = find.descendant(
        of: find.byKey(const ValueKey('video-fullscreen-page')),
        matching: find.byKey(const ValueKey('fake-youtube-page')),
      );
      expect(inFullscreen, findsOneWidget);
      expect(pages.single.mounts, 1);

      await tester.tap(find.byKey(const ValueKey('video-fullscreen-exit')));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('side-panel')),
          matching: find.byKey(const ValueKey('fake-youtube-page')),
        ),
        findsOneWidget,
      );
      expect(pages.single.mounts, 1);
    });

    testWidgets('keeps one page playing as it moves between Now Playing, the '
        'corner, picture-in-picture and a turned screen\'s layout', (
      tester,
    ) async {
      phone(tester, size: const Size(400, 800));
      await load();
      await youTube.play();
      engine.emit(playing: true);
      final platform = _FakePip();
      final pip = PictureInPicture(
        player: player,
        platform: platform,
        lifecycle: () => AppLifecycleState.resumed,
      );
      addTearDown(pip.dispose);
      final place = ValueNotifier('now playing');
      addTearDown(place.dispose);
      await tester.pumpWidget(
        host(
          PipLayout(
            pip: pip,
            child: ValueListenableBuilder<String>(
              valueListenable: place,
              builder: (context, at, _) => switch (at) {
                'corner' => Stack(
                  children: [YouTubeCornerPlayer(player: player)],
                ),
                // A wide layout puts the video in a panel at the side.
                'wide' => Row(
                  children: [
                    Expanded(
                      child: LayoutBuilder(
                        builder: (context, box) =>
                            VideoArea(player: player, width: box.maxWidth),
                      ),
                    ),
                  ],
                ),
                _ => Column(children: [VideoArea(player: player, width: 320)]),
              },
            ),
          ),
        ),
      );
      await tester.pump();
      final pauses = engine.pauses;

      Future<void> check(String reason) async {
        await tester.pump();
        await tester.pump();
        expect(
          find.byKey(const ValueKey('fake-youtube-page')),
          findsOneWidget,
          reason: reason,
        );
        expect(pages.single.mounts, 1, reason: reason);
        expect(pages.single.calls, isNot(contains('pause')), reason: reason);
        expect(engine.pauses, pauses, reason: reason);
      }

      await check('in Now Playing');
      place.value = 'corner';
      await check('to the corner');
      place.value = 'now playing';
      await check('from the corner');
      platform.window.add(true);
      await check('into picture-in-picture');
      expect(find.byKey(const ValueKey('pip-video')), findsOneWidget);
      platform.window.add(false);
      await check('out of picture-in-picture');
      place.value = 'wide';
      await check('turned on its side');
      place.value = 'now playing';
      await check('turned back');
    });

    testWidgets('plays in the corner while nothing else shows it, and closing '
        'it pauses', (tester) async {
      phone(tester, size: const Size(400, 800));
      await load();
      await tester.pumpWidget(
        host(Stack(children: [YouTubeCornerPlayer(player: player)])),
      );
      await tester.pump();
      expect(
        find.byKey(const ValueKey('youtube-corner')),
        findsNothing,
        reason: 'not before its player is made',
      );
      await youTube.play();
      engine.emit(playing: true);
      await tester.pump();
      await tester.pump();
      expect(find.byKey(const ValueKey('youtube-corner')), findsOneWidget);
      expect(find.byKey(const ValueKey('fake-youtube-page')), findsOneWidget);

      final pauses = engine.pauses;
      await tester.tap(find.byKey(const ValueKey('youtube-corner-close')));
      await tester.pump();
      expect(engine.pauses, pauses + 1);
      expect(find.byKey(const ValueKey('youtube-corner')), findsNothing);
    });

    testWidgets('the cast button is disabled, saying why', (tester) async {
      final client = FakeCastClient();
      final session = CastSession(
        client: client,
        player: player,
        isYouTube: isYouTubeItem,
        createEngine: () => CastEngine(
          client: client,
          sign: (_, _) async =>
              SignedLink(Uri.parse('https://x'), DateTime(2030)),
        ),
      );
      addTearDown(session.dispose);
      await load();
      await tester.pumpWidget(host(CastButton(session: session)));
      final button = tester.widget<IconButton>(find.byType(IconButton));
      expect(button.onPressed, isNull);
      expect(button.tooltip, "YouTube videos can't be cast");
    });

    testWidgets('the about dialog says what YouTube can\'t do here', (
      tester,
    ) async {
      debugYouTubeHost = TargetPlatform.iOS;
      addTearDown(() => debugYouTubeHost = null);
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) => TextButton(
              onPressed: () => showYouTubeAbout(context),
              child: const Text('about'),
            ),
          ),
        ),
      );
      await tester.tap(find.text('about'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining("can't be downloaded or cast"),
        findsOneWidget,
      );
      expect(find.textContaining('no picture-in-picture'), findsOneWidget);

      debugYouTubeHost = TargetPlatform.android;
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('about'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('carries on in picture-in-picture'),
        findsOneWidget,
      );
    });
  });
}
