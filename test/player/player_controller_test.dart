import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:jukebox/player/audio_engine.dart';
import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/playback_settings.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/podcast_kind.dart';
import 'package:jukebox/player/sleep_timer.dart';
import 'package:jukebox_core/models/podcast.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/services/cache_store.dart';

import '../helpers/fake_audio_engine.dart';

PodcastEpisode ep(int id, {int duration = 3600}) => PodcastEpisode(
  id: id,
  title: 'Episode $id',
  podcastTitle: 'Show',
  duration: duration,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeAudioEngine engine;
  late CacheStore cache;
  late PlayerController player;
  late PodcastKind podcasts;
  var clock = DateTime.utc(2026, 12, 29, 12);

  PlayerController build() => PlayerController(
    engine: engine,
    cache: cache,
    kinds: PlayableKinds([podcasts]),
    sleepFade: Duration.zero,
    now: () => clock,
  );

  setUp(() {
    engine = FakeAudioEngine();
    cache = CacheStore('player_controller_test.json');
    podcasts = PodcastKind(
      stream: (e) => (
        uri: Uri.parse('https://cloud.example/stream/${e.id}'),
        headers: const {'Authorization': 'Basic abc'},
      ),
    );
    player = build();
  });

  tearDown(() => player.dispose());

  test('playing an episode streams it with the sign-in headers', () async {
    await player.playEpisode(ep(1));
    final load = engine.loads.single;
    expect(load.uri.toString(), 'https://cloud.example/stream/1');
    expect(load.headers['Authorization'], 'Basic abc');
    expect(load.start, Duration.zero);
    expect(engine.plays, 1);
    expect(player.isPlaying, isTrue);
    expect(player.currentEpisode?.id, 1);
  });

  test('the stream is the server endpoint, signed in as the account', () async {
    const secureStorage = MethodChannel(
      'plugins.it_nomads.com/flutter_secure_storage',
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorage, (call) async => null);
    await AuthService.instance.adoptCredentials(
      const NextcloudCredentials(
        serverUrl: 'https://cloud.example/nc',
        loginName: 'ada',
        appPassword: 'secret',
      ),
    );
    final source = serverStream(ep(42));
    expect(
      source.uri.toString(),
      'https://cloud.example/nc/ocs/v2.php/apps/jukebox/api/podcasts/episodes/42/stream',
    );
    expect(source.headers['Authorization'], startsWith('Basic '));
    expect(source.headers['OCS-APIREQUEST'], 'true');
  });

  test('play replaces the queue; next and add queue without playing', () async {
    await player.playEpisode(ep(1));
    player.queueEpisode(ep(3));
    player.playEpisodeNext(ep(2));
    expect(episodeIds(player.queue), [1, 2, 3]);
    expect(engine.loads, hasLength(1));

    await player.playEpisode(ep(9));
    expect(episodeIds(player.queue), [9]);
  });

  test('adding to an empty queue readies the episode without playing it', () {
    player.queueEpisode(ep(5));
    expect(player.currentEpisode?.id, 5);
    expect(player.isPlaying, isFalse);
    expect(engine.loads, isEmpty);
  });

  test('an episode ending goes on to the next one', () async {
    await player.playEpisode(ep(1));
    player.queueEpisode(ep(2));
    engine.finish();
    await pumpEventQueue();
    expect(player.currentEpisode?.id, 2);
    expect(engine.loads.map((l) => l.uri.pathSegments.last), ['1', '2']);
    expect(player.isPlaying, isTrue);
  });

  test('the last episode ending stops, back at its start', () async {
    await player.playEpisode(ep(1));
    engine.finish();
    await pumpEventQueue();
    expect(player.currentEpisode?.id, 1);
    expect(player.isPlaying, isFalse);
    expect(player.position.value, Duration.zero);
  });

  test('sleeping at the end of the episode stops there', () async {
    await player.playEpisode(ep(1));
    player.queueEpisode(ep(2));
    player.sleepAtEndOfEpisode();
    engine.finish();
    await pumpEventQueue();
    expect(player.currentEpisode?.id, 1);
    expect(player.isPlaying, isFalse);
    expect(player.sleepTimer.mode, SleepMode.off);
    expect(engine.loads, hasLength(1));
  });

  test('skips jump by the intervals and stay inside the episode', () async {
    await player.playEpisode(ep(1, duration: 100));
    engine.emitPosition(const Duration(seconds: 50));
    await player.skipForward();
    expect(engine.seeks.last, const Duration(seconds: 80));
    await player.skipBack();
    expect(engine.seeks.last, const Duration(seconds: 65));
    engine.emitPosition(const Duration(seconds: 5));
    await player.skipBack();
    expect(engine.seeks.last, Duration.zero);
  });

  test('skipping forward stops short of the very end', () async {
    engine.loadedDuration = const Duration(seconds: 100);
    await player.playEpisode(ep(1, duration: 100));
    engine.emitPosition(const Duration(seconds: 90));
    await player.skipForward();
    expect(engine.seeks.last, const Duration(milliseconds: 99500));
  });

  test('previous restarts the episode once it is under way', () async {
    await player.playEpisodes([ep(1), ep(2)], index: 1);
    engine.emitPosition(const Duration(seconds: 30));
    await player.previous();
    expect(player.currentEpisode?.id, 2);
    expect(engine.seeks.last, Duration.zero);
    engine.emitPosition(const Duration(seconds: 1));
    await player.previous();
    expect(player.currentEpisode?.id, 1);
  });

  test('previousItem goes back however far into the episode it is', () async {
    await player.playEpisodes([ep(1), ep(2)], index: 1);
    engine.emitPosition(const Duration(seconds: 30));
    expect(player.preceding?.id, '1');
    await player.previousItem();
    expect(player.currentEpisode?.id, 1);
    expect(player.isPlaying, isTrue);
  });

  test('nextItem moves on to the upcoming episode, still playing', () async {
    await player.playEpisodes([ep(1), ep(2)]);
    await player.nextItem();
    expect(player.currentEpisode?.id, 2);
    expect(player.isPlaying, isTrue);
    await player.nextItem();
    expect(player.currentEpisode?.id, 2);
  });

  test('removing the current episode while playing plays the next', () async {
    await player.playEpisodes([ep(1), ep(2)]);
    await player.removeAt(0);
    expect(player.currentEpisode?.id, 2);
    expect(engine.loads.last.uri.pathSegments.last, '2');
    expect(player.isPlaying, isTrue);
  });

  test('removing the last episode clears the player', () async {
    await player.playEpisode(ep(1));
    await player.removeAt(0);
    expect(player.current, isNull);
    expect(engine.stops, 1);
  });

  test('speed reaches the engine and is applied to each new stream', () async {
    await player.setSpeed(1.5);
    expect(engine.speeds.last, 1.5);
    await player.playEpisode(ep(1));
    expect(engine.speeds.last, 1.5);
  });

  test('a timed sleep pauses playback when it runs out', () async {
    void Function() fire = () {};
    player.dispose();
    engine = FakeAudioEngine();
    player = PlayerController(
      engine: engine,
      cache: cache,
      kinds: podcastKinds(
        (e) => (uri: Uri.parse('https://x/${e.id}'), headers: const {}),
      ),
      sleepFade: Duration.zero,
      createTimer: (d, f) {
        fire = f;
        return _NeverTimer();
      },
    );
    await player.playEpisode(ep(1));
    player.setSleepTimer(const Duration(minutes: 10));
    fire();
    await pumpEventQueue();
    expect(player.isPlaying, isFalse);
    expect(engine.volumes.last, 1);
  });

  group('volume', () {
    test('sets the engine, and is kept for the next run', () async {
      await player.playEpisode(ep(1));
      await player.setVolume(0.4);
      expect(engine.volumes.last, 0.4);

      final again = PlayerController(
        engine: FakeAudioEngine(),
        cache: cache,
        kinds: player.kinds,
      );
      addTearDown(again.dispose);
      expect(again.volume, 0.4);
    });

    test('carries over to the next item opened', () async {
      await player.setVolume(0.3);
      await player.playEpisode(ep(1));
      expect(engine.volumes.last, 0.3);
    });

    test('mute silences it, the volume kept for turning it back on', () async {
      await player.playEpisode(ep(1));
      await player.setVolume(0.6);
      await player.toggleMute();
      expect(player.muted, isTrue);
      expect(player.volume, 0.6);
      expect(engine.volumes.last, 0);

      await player.toggleMute();
      expect(engine.volumes.last, 0.6);
    });

    test('raising it from nothing turns the sound back on', () async {
      await player.playEpisode(ep(1));
      await player.toggleMute();
      await player.setVolume(0.5);
      expect(player.muted, isFalse);
      expect(engine.volumes.last, 0.5);
    });

    test('the sleep timer fades from it and puts it back', () async {
      void Function() fire = () {};
      player.dispose();
      engine = FakeAudioEngine();
      player = PlayerController(
        engine: engine,
        cache: cache,
        kinds: podcastKinds(
          (e) => (uri: Uri.parse('https://x/${e.id}'), headers: const {}),
        ),
        sleepFade: const Duration(milliseconds: 10),
        createTimer: (d, f) {
          fire = f;
          return _NeverTimer();
        },
      );
      await player.playEpisode(ep(1));
      await player.setVolume(0.5);
      final from = engine.volumes.length;
      player.setSleepTimer(const Duration(minutes: 10));
      fire();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await pumpEventQueue();
      final fading = engine.volumes.sublist(from);
      expect(fading.reduce(math.max), 0.5);
      expect(fading, contains(0));
      expect(fading.last, 0.5);
    });
  });

  test(
    'a stream that fails to open is reported, and play tries again',
    () async {
      engine.failNextLoad = Exception('404');
      await player.playEpisode(ep(1));
      expect(player.failed, isTrue);
      expect(player.isPlaying, isFalse);
      await player.play();
      expect(engine.loads, hasLength(2));
      expect(player.failed, isFalse);
      expect(player.isPlaying, isTrue);
    },
  );

  test('events report starts, pauses, seeks and completions', () async {
    final events = <PlayerEventKind>[];
    player.events.listen((e) => events.add(e.kind));
    await player.playEpisode(ep(1));
    await player.seek(const Duration(minutes: 1));
    await player.pause();
    engine.finish();
    await pumpEventQueue();
    expect(events, [
      PlayerEventKind.started,
      PlayerEventKind.seeked,
      PlayerEventKind.paused,
      PlayerEventKind.completed,
    ]);
  });

  test('a cold start restores the queue and position, paused', () async {
    await player.playEpisodes([ep(1), ep(2)], index: 1);
    await player.setSpeed(2);
    await player.seek(const Duration(minutes: 12));
    await player.pause();

    final restoredEngine = FakeAudioEngine();
    final restored = PlayerController(
      engine: restoredEngine,
      cache: cache,
      kinds: podcastKinds(
        (e) => (uri: Uri.parse('https://x/${e.id}'), headers: const {}),
      ),
    )..restore();
    addTearDown(restored.dispose);

    expect(episodeIds(restored.queue), [1, 2]);
    expect(restored.currentEpisode?.id, 2);
    expect(restored.position.value, const Duration(minutes: 12));
    expect(restored.speed, 2);
    expect(restored.isPlaying, isFalse);
    expect(restoredEngine.loads, isEmpty);

    await restored.play();
    expect(restoredEngine.loads.single.start, const Duration(minutes: 12));
    expect(restoredEngine.plays, 1);
  });

  test('a queue the episode-only player saved restores and plays', () async {
    final key = 'state:${playerAccountKey() ?? ''}';
    cache.set(key, <String, dynamic>{
      'queue': <String, dynamic>{
        'items': [ep(4).toJson(), ep(5).toJson()],
        'index': 1,
      },
      'position_ms': const Duration(minutes: 7).inMilliseconds,
      'speed': 1.25,
    });
    final restoredEngine = FakeAudioEngine();
    final restored = PlayerController(
      engine: restoredEngine,
      cache: cache,
      kinds: PlayableKinds([podcasts]),
    )..restore();
    addTearDown(restored.dispose);

    expect(episodeIds(restored.queue), [4, 5]);
    expect(restored.currentEpisode?.title, 'Episode 5');
    expect(restored.currentEpisode?.podcastTitle, 'Show');
    expect(restored.position.value, const Duration(minutes: 7));
    expect(restored.speed, 1.25);
    expect(restored.duration, const Duration(hours: 1));

    await restored.play();
    final load = restoredEngine.loads.single;
    expect(load.uri.toString(), 'https://cloud.example/stream/5');
    expect(load.start, const Duration(minutes: 7));

    // Saved again in the format that names each item's kind.
    final items = (cache.getObject(key)!['queue'] as Map)['items'] as List;
    expect((items.first as Map)['kind'], 'podcast');
  });

  test('engine states map onto loading and playing', () async {
    await player.playEpisode(ep(1));
    engine.emit(playing: true, status: EngineStatus.buffering);
    expect(player.isLoading, isTrue);
    engine.emit(status: EngineStatus.ready);
    expect(player.isLoading, isFalse);
    expect(player.isPlaying, isTrue);
  });

  group('start position', () {
    test('an episode opened afresh starts where startAt says, '
        'before it plays', () async {
      final asked = <(int, Duration)>[];
      podcasts.startFrom = (episode, saved) async {
        asked.add((episode.id, saved));
        return const Duration(minutes: 12, seconds: 34);
      };
      await player.playEpisode(ep(1));
      expect(asked, [(1, Duration.zero)]);
      expect(
        engine.loads.single.start,
        const Duration(minutes: 12, seconds: 34),
      );
      expect(engine.seeks, isEmpty);
      expect(engine.plays, 1);
      expect(player.position.value, const Duration(minutes: 12, seconds: 34));
    });

    test('resuming the episode already open does not ask again', () async {
      var asked = 0;
      podcasts.startFrom = (episode, saved) async {
        asked++;
        return const Duration(seconds: 30);
      };
      await player.playEpisode(ep(1));
      await player.pause();
      await player.play();
      expect(asked, 1);
      expect(engine.loads, hasLength(1));
    });

    test('a restored queue hands its kept position to startAt', () async {
      player.queueEpisode(ep(1));
      await player.seek(const Duration(minutes: 3));
      Duration? saved;
      podcasts.startFrom = (episode, s) async {
        saved = s;
        return s;
      };
      await player.play();
      expect(saved, const Duration(minutes: 3));
    });

    test('a later tap overtakes one still asking', () async {
      final slow = Completer<Duration>();
      podcasts.startFrom = (episode, saved) =>
          episode.id == 1 ? slow.future : Future.value(Duration.zero);
      final first = player.playEpisode(ep(1));
      await player.playEpisode(ep(2));
      slow.complete(const Duration(minutes: 5));
      await first;
      expect(engine.loads.map((l) => l.uri.pathSegments.last), ['2']);
      expect(player.currentEpisode?.id, 2);
    });
  });

  group('ended early', () {
    void playFor(Duration span, {Duration from = Duration.zero}) {
      var at = from;
      final end = from + span;
      while (at < end) {
        at += const Duration(milliseconds: 250);
        clock = clock.add(const Duration(milliseconds: 250));
        engine.emitPosition(at);
      }
    }

    test('a stream that jumps to its end stops where it was heard', () async {
      final events = <PlayerEvent>[];
      player.events.listen(events.add);
      await player.playEpisodes([ep(1), ep(2)]);
      playFor(const Duration(seconds: 20));
      engine.emitPosition(const Duration(minutes: 60));
      engine.finish();
      await pumpEventQueue();
      expect(player.currentEpisode?.id, 1);
      expect(player.isPlaying, isFalse);
      expect(player.position.value, const Duration(seconds: 20));
      expect(events.map((e) => e.kind), [
        PlayerEventKind.started,
        PlayerEventKind.paused,
      ]);
      expect(events.last.position, const Duration(seconds: 20));

      // The next play opens it afresh from there.
      await player.play();
      expect(engine.loads.last.start, const Duration(seconds: 20));
    });

    test('playing out the end completes and moves on', () async {
      final events = <PlayerEvent>[];
      player.events.listen(events.add);
      await player.playEpisodes([ep(1), ep(2)]);
      engine.emitPosition(const Duration(minutes: 59, seconds: 50));
      playFor(
        const Duration(seconds: 10),
        from: const Duration(minutes: 59, seconds: 50),
      );
      engine.finish();
      await pumpEventQueue();
      expect(events.map((e) => e.kind), contains(PlayerEventKind.completed));
      expect(player.currentEpisode?.id, 2);
    });
  });
}

class _NeverTimer implements Timer {
  @override
  void cancel() {}
  @override
  bool get isActive => true;
  @override
  int get tick => 0;
}
