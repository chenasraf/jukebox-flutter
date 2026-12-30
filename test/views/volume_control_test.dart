import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/podcast_kind.dart';
import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/views/player/volume_control.dart';

import '../helpers/fake_audio_engine.dart';
import '../helpers/test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late PlayerController player;

  setUp(() {
    player = PlayerController(
      engine: FakeAudioEngine(),
      cache: MemoryCacheStore(),
      kinds: PlayableKinds([
        PodcastKind(
          stream: (e) => (uri: Uri.parse('https://x/${e.id}'), headers: {}),
        ),
      ]),
      sleepFade: Duration.zero,
    );
  });

  tearDown(() => player.dispose());

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    wrapForTest(
      Align(
        alignment: Alignment.bottomRight,
        child: VolumeControl(player: player),
      ),
    ),
  );

  IconData icon(WidgetTester tester) => tester
      .widget<Icon>(
        find.descendant(
          of: find.byKey(const ValueKey('volume-button')),
          matching: find.byType(Icon),
        ),
      )
      .icon!;

  testWidgets('the button mutes and unmutes, its icon following', (
    tester,
  ) async {
    await pump(tester);
    expect(icon(tester), Icons.volume_up_rounded);

    await tester.tap(find.byKey(const ValueKey('volume-button')));
    await tester.pump();
    expect(player.muted, isTrue);
    expect(icon(tester), Icons.volume_off_rounded);

    await tester.tap(find.byKey(const ValueKey('volume-button')));
    await tester.pump();
    expect(player.muted, isFalse);

    await player.setVolume(0.2);
    await tester.pump();
    expect(icon(tester), Icons.volume_mute_rounded);
    await player.setVolume(0.5);
    await tester.pump();
    expect(icon(tester), Icons.volume_down_rounded);
  });

  testWidgets('the slider shows while the pointer is over the button, and '
      'leaves once it goes', (tester) async {
    await pump(tester);
    expect(find.byKey(const ValueKey('volume-slider')), findsNothing);

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    addTearDown(mouse.removePointer);
    await mouse.addPointer(location: Offset.zero);
    await mouse.moveTo(
      tester.getCenter(find.byKey(const ValueKey('volume-button'))),
    );
    await tester.pump();
    expect(find.byKey(const ValueKey('volume-slider')), findsOneWidget);

    await mouse.moveTo(Offset.zero);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const ValueKey('volume-slider')), findsNothing);
  });

  testWidgets('scrolling over the button turns it down', (tester) async {
    await pump(tester);
    final at = tester.getCenter(find.byKey(const ValueKey('volume-button')));
    final pointer = TestPointer(1, PointerDeviceKind.mouse);
    pointer.hover(at);
    await tester.sendEventToBinding(pointer.scroll(const Offset(0, 100)));
    await tester.pump();
    expect(player.volume, closeTo(0.9, 0.001));
  });
}
