import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/video_engine.dart';
import 'package:jukebox/player/video_kind.dart';
import 'package:jukebox/views/player/player_scope.dart';
import 'package:jukebox/views/videos/video_page.dart';

import '../helpers/fake_audio_engine.dart';
import '../helpers/test_app.dart';
import '../helpers/video_fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const secureStorage = MethodChannel(
    'plugins.it_nomads.com/flutter_secure_storage',
  );

  late PlayerController player;

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorage, (call) async => null);
  });

  setUp(() {
    player = PlayerController(
      engine: FakeAudioEngine(clips: false)..loadedDuration = null,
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

  Future<void> pumpHost(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1400, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      PlayerScope(
        player: player,
        child: wrapForTest(
          Builder(
            builder: (context) => TextButton(
              key: const ValueKey('open'),
              onPressed: () => VideoPages.open(context),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> open(WidgetTester tester) async {
    await tester.tap(find.byKey(const ValueKey('open')));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the video playing, its show and episode under it', (
    tester,
  ) async {
    await player.playItem(
      VideoPlayable(
        video(
          1,
          title: 'Pilot',
          series: 'Lighthouse',
          season: 1,
          episode: 2,
          episodeTitle: 'Pilot',
        ),
      ),
    );
    await pumpHost(tester);
    await open(tester);

    expect(find.byType(VideoPage), findsOneWidget);
    expect(find.text('Pilot'), findsOneWidget);
    expect(find.text('Lighthouse'), findsOneWidget);
    expect(find.text('S1 E2'), findsOneWidget);
    expect(VideoPages.showing.value, isTrue);
  });

  testWidgets('opening it again keeps the one page', (tester) async {
    await player.playItem(VideoPlayable(video(1, title: 'Holiday')));
    await pumpHost(tester);
    await open(tester);
    VideoPages.open(tester.element(find.byType(VideoPage)));
    await tester.pumpAndSettle();
    expect(find.byType(VideoPage), findsOneWidget);
  });

  testWidgets('closes once no video plays, leaving the video to the rest', (
    tester,
  ) async {
    await player.playItem(VideoPlayable(video(1, title: 'Holiday')));
    await pumpHost(tester);
    await open(tester);
    expect(VideoPages.showing.value, isTrue);

    await player.clear();
    await tester.pumpAndSettle();
    expect(find.byType(VideoPage), findsNothing);
    expect(VideoPages.showing.value, isFalse);
  });

  testWidgets('a page over it takes it off screen until it comes back', (
    tester,
  ) async {
    await player.playItem(VideoPlayable(video(1, title: 'Holiday')));
    await pumpHost(tester);
    await open(tester);

    final navigator = Navigator.of(tester.element(find.byType(VideoPage)));
    navigator.push(
      MaterialPageRoute<void>(builder: (_) => const Scaffold(body: Text('x'))),
    );
    await tester.pumpAndSettle();
    expect(VideoPages.showing.value, isFalse);

    navigator.pop();
    await tester.pumpAndSettle();
    expect(VideoPages.showing.value, isTrue);
  });
}
