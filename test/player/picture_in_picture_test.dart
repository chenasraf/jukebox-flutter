import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:jukebox/player/audio_engine.dart';
import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/picture_in_picture.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/track_kind.dart';
import 'package:jukebox/player/video_kind.dart';
import 'package:jukebox_core/models/music.dart';

import '../helpers/fake_audio_engine.dart';
import '../helpers/video_fixtures.dart';

class FakePip implements PipPlatform {
  FakePip({this.isAvailable = true});

  final bool isAvailable;
  final autoEnters = <bool>[];
  final _changes = StreamController<bool>.broadcast(sync: true);

  void enterWindow() => _changes.add(true);
  void leaveWindow() => _changes.add(false);

  @override
  Future<bool> available() async => isAvailable;

  @override
  Future<void> setAutoEnter(bool on) async => autoEnters.add(on);

  @override
  Stream<bool> get changes => _changes.stream;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeAudioEngine engine;
  late PlayerController player;
  late FakePip platform;
  late PictureInPicture pip;
  late AppLifecycleState lifecycle;

  PlayerController build(FakeAudioEngine engine) => PlayerController(
    engine: engine,
    cache: MemoryCacheStore(),
    kinds: PlayableKinds([
      VideoKind(
        stream: (id) => (uri: Uri.parse('https://x/v/$id'), headers: {}),
      ),
      TrackKind(
        stream: (id) => (uri: Uri.parse('https://x/t/$id'), headers: {}),
      ),
    ]),
  );

  Future<void> start({bool available = true}) async {
    engine = FakeAudioEngine(clips: false)..loadedDuration = null;
    player = build(engine);
    platform = FakePip(isAvailable: available);
    lifecycle = AppLifecycleState.resumed;
    pip = PictureInPicture(
      player: player,
      platform: platform,
      lifecycle: () => lifecycle,
    );
    await pumpEventQueue();
  }

  tearDown(() {
    pip.dispose();
    player.dispose();
  });

  test('enters as the user leaves while a video plays here', () async {
    await start();
    expect(pip.available, isTrue);
    expect(platform.autoEnters, isEmpty);

    await player.playItem(VideoPlayable(video(1)));
    await pumpEventQueue();
    expect(pip.autoEnter, isTrue);
    expect(platform.autoEnters, [true]);

    await player.pause();
    await pumpEventQueue();
    expect(pip.autoEnter, isFalse, reason: 'nothing to watch while paused');
    expect(platform.autoEnters, [true, false]);
  });

  test('not for audio', () async {
    await start();
    await player.playItem(
      TrackPlayable(MusicTrack.fromJson({'id': 1, 'title': 'Song'})),
    );
    await pumpEventQueue();
    expect(platform.autoEnters, isEmpty);
  });

  test('not for a video cast to a TV', () async {
    await start();
    await player.playItem(VideoPlayable(video(1)));
    await pumpEventQueue();
    await player.routeTo(FakeAudioEngine(clips: false));
    await pumpEventQueue();
    expect(platform.autoEnters, [true, false]);
  });

  test('never where the device has none', () async {
    await start(available: false);
    await player.playItem(VideoPlayable(video(1)));
    await pumpEventQueue();
    expect(pip.available, isFalse);
    expect(platform.autoEnters, isEmpty);
  });

  test('says while the app is in the window', () async {
    await start();
    var heard = 0;
    pip.addListener(() => heard++);
    platform.enterWindow();
    expect(pip.active, isTrue);
    platform.leaveWindow();
    expect(pip.active, isFalse);
    expect(heard, 2);
  });

  testWidgets('closing the window pauses the video', (tester) async {
    engine = FakeAudioEngine(clips: false)..loadedDuration = null;
    player = build(engine);
    platform = FakePip();
    lifecycle = AppLifecycleState.inactive;
    pip = PictureInPicture(
      player: player,
      platform: platform,
      lifecycle: () => lifecycle,
    );
    await player.playItem(VideoPlayable(video(1)));
    await tester.pump();
    engine.emit(playing: true, status: EngineStatus.ready);
    platform.enterWindow();
    lifecycle = AppLifecycleState.paused;
    platform.leaveWindow();
    await tester.pump(PictureInPicture.settle);
    await tester.pump();
    expect(engine.pauses, 1);
  });

  testWidgets('opening the app from the window plays on', (tester) async {
    engine = FakeAudioEngine(clips: false)..loadedDuration = null;
    player = build(engine);
    platform = FakePip();
    lifecycle = AppLifecycleState.inactive;
    pip = PictureInPicture(
      player: player,
      platform: platform,
      lifecycle: () => lifecycle,
    );
    await player.playItem(VideoPlayable(video(1)));
    await tester.pump();
    platform.enterWindow();
    platform.leaveWindow();
    // The app says it is back after the window does.
    await tester.pump(const Duration(milliseconds: 100));
    lifecycle = AppLifecycleState.resumed;
    await tester.pump(PictureInPicture.settle);
    await tester.pump();
    expect(engine.pauses, 0);
  });
}
