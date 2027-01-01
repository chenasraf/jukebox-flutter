import 'dart:async';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:jukebox/player/audio_engine.dart';
import 'package:jukebox/player/playable.dart';
import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/playback_settings.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/player_view_model.dart';
import 'package:jukebox/player/radio_kind.dart';
import 'package:jukebox/player/track_kind.dart';
import 'package:jukebox_core/models/music.dart';

import '../helpers/fake_audio_engine.dart';
import '../helpers/radio_fixtures.dart';

RadioPlayable radio(String uuid, String name) =>
    RadioPlayable(station(uuid, name));

TrackPlayable tr(int id) =>
    TrackPlayable(MusicTrack(id: id, title: 'Track $id', duration: 180));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeAudioEngine engine;
  late MemoryCacheStore cache;
  late FakeClock clock;
  late PlayerController player;

  /// What the server says when asked whether a station is gone, and who
  /// asked.
  late bool goneAnswer;
  late List<String> goneAsked;

  PlayerController build() => PlayerController(
    engine: engine,
    cache: cache,
    kinds: PlayableKinds([
      TrackKind(
        stream: (id) =>
            (uri: Uri.parse('https://cloud.example/t/$id'), headers: const {}),
      ),
      RadioKind(
        stream: (uuid) => (
          uri: Uri.parse('https://cloud.example/radio/$uuid/stream'),
          headers: const {'Authorization': 'Basic abc'},
        ),
        gone: (uuid) async {
          goneAsked.add(uuid);
          return goneAnswer;
        },
      ),
    ]),
    createTimer: clock.create,
    sleepFade: Duration.zero,
  );

  setUp(() {
    engine = FakeAudioEngine()..loadedDuration = null;
    cache = MemoryCacheStore();
    clock = FakeClock();
    goneAnswer = false;
    goneAsked = [];
    player = build();
  });

  tearDown(() => player.dispose());

  group('the radio kind', () {
    test('streams the station from the server, signed in', () {
      final kind = RadioKind();
      final item = radio(jazzUuid, 'Jazz FM');
      expect(kind.kind, PlayableKind.radio);
      expect(item.key, 'radio:$jazzUuid');
      expect(item.files.single.ref, jazzUuid);
      expect(kind.skips(SkipSettings.defaults), isNull);
      expect(kind.adjustableSpeed, isFalse);
      expect(kind.live, isTrue);
      expect(kind.gapless, isFalse);
      expect(kind.downloadable(item), isFalse);
      expect(kind.reporter, isNull);
      expect(kind.startAt, isNull);
    });

    test('a saved station reads back as the same, its picture once', () {
      final picture = 'data:image/png;base64,${base64Encode([1, 2, 3])}';
      final item = RadioPlayable(
        station(jazzUuid, 'Jazz FM').copyWith(picture: picture),
      );
      final json =
          jsonDecode(jsonEncode(item.toJson())) as Map<String, dynamic>;
      expect(json['cover'], picture);
      expect((json['station'] as Map).containsKey('favicon'), isFalse);

      final back = PlayableKinds([RadioKind()]).decode(json);
      expect(back, isA<RadioPlayable>());
      expect(back!.key, item.key);
      expect(back.title, 'Jazz FM');
      expect(back.subtitle, 'Netherlands · dutch');
      expect(back.cover, picture);
      expect(stationOf(back)?.remoteUuid, jazzUuid);
    });
  });

  group('playing a station', () {
    test('opens its stream with the sign-in and plays live', () async {
      await player.playItem(radio(jazzUuid, 'Jazz FM'));

      expect(
        engine.loads.single.uri.toString(),
        'https://cloud.example/radio/$jazzUuid/stream',
      );
      expect(engine.loads.single.headers['Authorization'], 'Basic abc');
      expect(player.isPlaying, isTrue);
      expect(player.isLive, isTrue);
      expect(player.skipIntervals, isNull);
      expect(player.speedAdjustable, isFalse);
      expect(player.currentStation?.remoteUuid, jazzUuid);
      expect(player.isCurrentStation(jazzUuid), isTrue);
    });

    test('has no position, seeking or restart', () async {
      await player.playItem(radio(jazzUuid, 'Jazz FM'));
      engine.emitPosition(const Duration(minutes: 3));
      expect(player.position.value, Duration.zero);

      await player.seek(const Duration(seconds: 30));
      expect(engine.seeks, isEmpty);
      await player.skipForward();
      await player.previous();
      expect(engine.seeks, isEmpty);
      expect(engine.loads, hasLength(1));

      final view = PlayerViewModel.of(player, player.position.value);
      expect(view.live, isTrue);
      expect(view.skips, isNull);
      expect(view.speedAdjustable, isFalse);
      expect(view.canPrevious, isFalse);
      expect(view.duration, isNull);
    });

    test('previous goes back to the item before it in the queue', () async {
      await player.playAll([tr(1), radio(jazzUuid, 'Jazz FM')], index: 1);
      await player.previous();
      expect(player.current?.key, TrackPlayable.keyOf(1));
    });

    test('is never lined up gaplessly after a track', () async {
      await player.playAll([tr(1), radio(jazzUuid, 'Jazz FM')]);
      expect(engine.linedUp, isNull);
      expect(player.kinds.gapless(radio(jazzUuid, 'Jazz FM')), isFalse);
    });

    test('a play after a pause joins the broadcast where it is', () async {
      await player.playItem(radio(jazzUuid, 'Jazz FM'));
      await player.pause();
      await player.play();
      expect(engine.loads, hasLength(2));
      expect(engine.loads.last.start, Duration.zero);
      expect(player.isPlaying, isTrue);
    });

    test('comes back from a restart at no position, paused', () async {
      await player.playItem(radio(jazzUuid, 'Jazz FM'));
      final key = 'state:${playerAccountKey() ?? ''}';
      cache.set(key, {...cache.getObject(key)!, 'position_ms': 90000});
      final restored = PlayerController(
        engine: FakeAudioEngine(),
        cache: cache,
        kinds: player.kinds,
      )..restore();
      addTearDown(restored.dispose);
      expect(restored.current?.key, 'radio:$jazzUuid');
      expect(restored.position.value, Duration.zero);
      expect(restored.isPlaying, isFalse);
    });

    test('an unsaved station comes back from a restart', () async {
      await player.playItem(
        RadioPlayable(station(jazzUuid, 'Jazz FM', id: null)),
      );
      final restored = PlayerController(
        engine: FakeAudioEngine(),
        cache: cache,
        kinds: player.kinds,
      )..restore();
      addTearDown(restored.dispose);
      expect(restored.current?.key, 'radio:$jazzUuid');
      expect(restored.currentStation?.saved, isFalse);
      expect(restored.currentStation?.name, 'Jazz FM');
    });
  });

  group('reconnecting', () {
    test('a drop is opened again after a second, then plays on', () async {
      await player.playItem(radio(jazzUuid, 'Jazz FM'));
      engine.fail(Exception('connection reset'));

      expect(player.failed, isFalse);
      expect(player.isLoading, isTrue);
      final retry = clock.pending(liveRetryDelay(0));
      expect(retry.duration, const Duration(seconds: 1));

      retry.fire();
      await pumpEventQueue();
      expect(engine.loads, hasLength(2));
      expect(player.isPlaying, isTrue);
      expect(player.isLoading, isFalse);
    });

    test('waits longer each time, then gives up with an error', () async {
      await player.playItem(radio(jazzUuid, 'Jazz FM'));
      engine.fail(Exception('connection reset'));
      final waits = <Duration>[];
      for (var i = 0; i < kLiveRetries; i++) {
        final retry = clock.active.single;
        waits.add(retry.duration);
        engine.failNextLoad = Exception('unreachable');
        retry.fire();
        await pumpEventQueue();
      }

      expect(waits, [
        const Duration(seconds: 1),
        const Duration(seconds: 2),
        const Duration(seconds: 4),
        const Duration(seconds: 8),
        const Duration(seconds: 16),
      ]);
      expect(clock.active, isEmpty);
      expect(player.failed, isTrue);
      expect(player.isLoading, isFalse);
      expect(
        PlayerViewModel.of(player, Duration.zero).failedMessage,
        'Lost the connection to the station',
      );

      // Retry starts over.
      await player.play();
      expect(player.failed, isFalse);
      expect(player.isPlaying, isTrue);
      engine.fail(Exception('again'));
      expect(clock.active.single.duration, const Duration(seconds: 1));
    });

    test('a stream that ends has dropped', () async {
      await player.playItem(radio(jazzUuid, 'Jazz FM'));
      engine.finish();
      expect(player.failed, isFalse);
      clock.pending(const Duration(seconds: 1)).fire();
      await pumpEventQueue();
      expect(engine.loads, hasLength(2));
      expect(player.current?.key, 'radio:$jazzUuid');
    });

    test('buffering for long while playing counts as a drop', () async {
      await player.playItem(radio(jazzUuid, 'Jazz FM'));
      engine.emit(playing: true, status: EngineStatus.buffering);
      final stall = clock.pending(kLiveStall);

      stall.fire();
      expect(player.isLoading, isTrue);
      clock.pending(const Duration(seconds: 1)).fire();
      await pumpEventQueue();
      expect(engine.loads, hasLength(2));
    });

    test('a stream that never opens counts as a drop', () async {
      engine.holdNextLoad = Completer<void>();
      unawaited(player.playItem(radio(jazzUuid, 'Jazz FM')));
      await pumpEventQueue();
      expect(player.isLoading, isTrue);

      clock.pending(kLiveStall).fire();
      expect(player.isLoading, isTrue);
      clock.pending(const Duration(seconds: 1)).fire();
      await pumpEventQueue();
      expect(engine.loads, hasLength(2));
      expect(player.isPlaying, isTrue);
    });

    test(
      'a stream that never opens, paused meanwhile, is left alone',
      () async {
        engine.holdNextLoad = Completer<void>();
        unawaited(player.playItem(radio(jazzUuid, 'Jazz FM')));
        await pumpEventQueue();
        await player.pause();
        expect(clock.active.where((t) => t.duration == kLiveStall), isEmpty);
      },
    );

    test('buffering that recovers is left alone', () async {
      await player.playItem(radio(jazzUuid, 'Jazz FM'));
      engine.emit(playing: true, status: EngineStatus.buffering);
      final stall = clock.pending(kLiveStall);
      engine.emit(playing: true, status: EngineStatus.ready);
      expect(stall.isActive, isFalse);
      expect(engine.loads, hasLength(1));
    });

    test('a pause while waiting stops reconnecting', () async {
      await player.playItem(radio(jazzUuid, 'Jazz FM'));
      engine.fail(Exception('connection reset'));
      final retry = clock.active.single;
      await player.pause();
      expect(retry.isActive, isFalse);
      expect(player.isLoading, isFalse);
      expect(player.failed, isFalse);
      expect(engine.loads, hasLength(1));
    });

    test(
      'the first drop asks whether the station is gone, only once',
      () async {
        await player.playItem(radio(jazzUuid, 'Jazz FM'));
        engine.fail(Exception('connection reset'));
        await pumpEventQueue();
        expect(goneAsked, [jazzUuid]);
        expect(player.gone, isFalse);

        engine.failNextLoad = Exception('unreachable');
        clock.active.single.fire();
        await pumpEventQueue();
        expect(goneAsked, [jazzUuid]);
        expect(player.isLoading, isTrue, reason: 'still reconnecting');
      },
    );

    test('a station gone from the directory stops at once', () async {
      goneAnswer = true;
      await player.playItem(radio(jazzUuid, 'Jazz FM'));
      engine.fail(Exception('404'));
      await pumpEventQueue();

      expect(player.failed, isTrue);
      expect(player.gone, isTrue);
      expect(player.isLoading, isFalse);
      expect(clock.active, isEmpty);
      expect(
        PlayerViewModel.of(player, Duration.zero).failedMessage,
        "Jazz FM isn't available any more",
      );

      // Playing it again tries afresh.
      goneAnswer = false;
      await player.play();
      expect(player.failed, isFalse);
      expect(player.gone, isFalse);
    });

    test('a pause before the answer keeps the station as it was', () async {
      goneAnswer = true;
      await player.playItem(radio(jazzUuid, 'Jazz FM'));
      engine.fail(Exception('404'));
      await player.pause();
      await pumpEventQueue();
      expect(player.failed, isFalse);
      expect(player.gone, isFalse);
    });

    test('a track that fails is not reopened', () async {
      await player.playItem(tr(1));
      engine.fail(Exception('connection reset'));
      expect(player.failed, isTrue);
      expect(clock.active, isEmpty);
    });
  });

  group('the song on now', () {
    late List<String> asked;
    late Map<String, String?> songs;
    late RadioNowPlaying poller;

    setUp(() {
      asked = [];
      songs = {jazzUuid: 'Miles Davis - So What', rockUuid: 'AC/DC - TNT'};
      poller = RadioNowPlaying(
        player: player,
        fetch: (uuid) async {
          asked.add(uuid);
          return songs[uuid];
        },
        createTimer: clock.create,
      );
    });

    tearDown(() => poller.dispose());

    test('is asked for at once, then every 20 seconds', () async {
      await player.playItem(radio(jazzUuid, 'Jazz FM'));
      await pumpEventQueue();
      expect(asked, [jazzUuid]);
      expect(player.liveTitle, 'Miles Davis - So What');
      final view = PlayerViewModel.of(player, Duration.zero);
      expect(view.title, 'Jazz FM');
      expect(view.subtitle, 'Miles Davis - So What');

      songs[jazzUuid] = 'John Coltrane - Naima';
      final next = clock.pending(kNowPlayingInterval);
      expect(next.duration, const Duration(seconds: 20));
      next.fire();
      await pumpEventQueue();
      expect(asked, [jazzUuid, jazzUuid]);
      expect(player.liveTitle, 'John Coltrane - Naima');
    });

    test('a station that says nothing keeps its byline', () async {
      songs[jazzUuid] = null;
      await player.playItem(radio(jazzUuid, 'Jazz FM'));
      await pumpEventQueue();
      expect(player.liveTitle, isNull);
      expect(
        PlayerViewModel.of(player, Duration.zero).subtitle,
        'Netherlands · dutch',
      );
    });

    test('stops while paused, and starts again on play', () async {
      await player.playItem(radio(jazzUuid, 'Jazz FM'));
      await pumpEventQueue();
      final next = clock.pending(kNowPlayingInterval);

      await player.pause();
      expect(next.isActive, isFalse);
      expect(player.liveTitle, isNull);

      await player.play();
      await pumpEventQueue();
      expect(asked, [jazzUuid, jazzUuid]);
      expect(player.liveTitle, 'Miles Davis - So What');
    });

    test('is not asked for while something else plays', () async {
      await player.playItem(tr(1));
      await pumpEventQueue();
      expect(asked, isEmpty);
      expect(clock.active, isEmpty);
    });

    test('an answer about the station before is dropped', () async {
      poller.dispose();
      final answers = <String, Completer<String?>>{};
      final slow = RadioNowPlaying(
        player: player,
        fetch: (uuid) => (answers[uuid] = Completer<String?>()).future,
        createTimer: clock.create,
      );
      addTearDown(slow.dispose);
      await player.playItem(radio(rockUuid, 'Rock Antenne'));
      await player.playItem(radio(jazzUuid, 'Jazz FM'));

      answers[jazzUuid]!.complete('Miles Davis - So What');
      await pumpEventQueue();
      answers[rockUuid]!.complete('AC/DC - TNT');
      await pumpEventQueue();
      expect(player.current?.key, 'radio:$jazzUuid');
      expect(player.liveTitle, 'Miles Davis - So What');
      expect(clock.active, hasLength(1), reason: 'one station asked about');
    });

    test('keeps asking while a dropped stream reconnects', () async {
      await player.playItem(radio(jazzUuid, 'Jazz FM'));
      await pumpEventQueue();
      final next = clock.pending(kNowPlayingInterval);
      engine.fail(Exception('connection reset'));
      expect(next.isActive, isTrue);
      expect(player.liveTitle, 'Miles Davis - So What');
    });
  });
}
