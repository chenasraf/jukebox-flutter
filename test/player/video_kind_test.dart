import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:jukebox/player/audio_engine.dart';
import 'package:jukebox/player/playable.dart';
import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/playback_settings.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/shared_playlist_item.dart';
import 'package:jukebox/player/track_kind.dart';
import 'package:jukebox/player/video_engine.dart';
import 'package:jukebox/player/video_kind.dart';
import 'package:jukebox_core/models/video.dart';

import '../helpers/fake_audio_engine.dart';
import '../helpers/fake_listening.dart';
import 'package:jukebox_core/models/music.dart';
import '../helpers/video_fixtures.dart';

const minute = Duration(minutes: 1);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('a video as the player has it', () {
    test('streams by its id, its poster the cover', () {
      final episode = video(
        11,
        title: 'Second',
        series: 'Night Shift',
        season: 1,
        episode: 2,
        episodeTitle: 'The call',
        thumbnail: 'https://x/poster',
        duration: 1500,
      );
      final item = VideoPlayable(episode);
      expect(item.kind, PlayableKind.video);
      expect(item.key, 'video:11');
      expect(item.title, 'The call');
      expect(item.subtitle, 'Night Shift · S1 E2');
      expect(item.cover, 'https://x/poster');
      expect(item.duration, const Duration(seconds: 1500));
      expect(item.files.single.ref, '11');

      final film = VideoPlayable(video(1, title: 'Holiday', year: 2019));
      expect(film.title, 'Holiday');
      expect(film.subtitle, '2019');
    });

    test('reads back as saved', () {
      final kinds = PlayableKinds([VideoKind()]);
      final item = VideoPlayable(video(11, series: 'S', season: 1, episode: 2));
      final back = kinds.decode(item.toJson());
      expect(back, isA<VideoPlayable>());
      expect(back?.key, item.key);
      expect(videoOf(back)?.series, 'S');
    });

    test('skips ten seconds and plays as recorded, as the web does', () {
      final kind = VideoKind(
        stream: (id) => (uri: Uri.parse('https://x/v/$id'), headers: {}),
      );
      expect(kind.skips(SkipSettings.defaults), kVideoSkips);
      expect(kVideoSkips.back, 10);
      expect(kVideoSkips.forward, 10);
      expect(kind.adjustableSpeed, isFalse);
      expect(kind.live, isFalse);
      expect(kind.downloadable(VideoPlayable(video(1))), isFalse);
      expect(
        kind.locate(VideoPlayable(video(4)), 0).uri.toString(),
        'https://x/v/4',
      );
    });
  });

  group('the watched threshold', () {
    test('the server keeps no position from 92% on, nor at the top', () {
      expect(keptVideoPosition(0, 1000), isNull);
      expect(keptVideoPosition(919, 1000), 919);
      expect(keptVideoPosition(920, 1000), isNull);
      expect(keptVideoPosition(1000, 1000), isNull);
      expect(
        keptVideoPosition(5000, null),
        5000,
        reason: 'one of unknown length never counts as watched',
      );
    });
  });

  group('where a video starts', () {
    late MemoryCacheStore cache;
    late VideoPositionLog log;

    setUp(() {
      cache = MemoryCacheStore();
      log = VideoPositionLog(cache: cache);
    });

    test('where the server says it was left, on any device', () async {
      final resolver = VideoStartResolver(
        fetch: (id) async => video(id, position: 640, watchedAt: 9),
        log: log,
      );
      expect(
        await resolver(video(3), Duration.zero),
        const Duration(seconds: 640),
      );
    });

    test('at the top once watched or never started', () async {
      final resolver = VideoStartResolver(
        fetch: (id) async => video(id, watchedAt: 9),
        log: log,
      );
      expect(await resolver(video(3, position: 50), minute), Duration.zero);
    });

    test('without the server, the newer of this device and the list', () async {
      final resolver = VideoStartResolver(
        fetch: (id) async => throw Exception('offline'),
        log: log,
        cached: (id) => video(id, position: 100, watchedAt: 50),
      );
      expect(
        await resolver(video(3), Duration.zero),
        const Duration(seconds: 100),
      );
      log.record(3, 200, 60);
      expect(
        await resolver(video(3), Duration.zero),
        const Duration(seconds: 200),
      );
      log.record(3, null, 70);
      expect(
        await resolver(video(3), minute),
        Duration.zero,
        reason: 'watched here since',
      );
    });

    test('a server that takes too long is not waited on', () async {
      final resolver = VideoStartResolver(
        fetch: (id) => Completer<Video>().future,
        log: log,
        timeout: const Duration(milliseconds: 10),
      );
      expect(
        await resolver(video(3, position: 30, watchedAt: 1), Duration.zero),
        const Duration(seconds: 30),
      );
    });

    test('the player starts a video there', () async {
      final engine = FakeAudioEngine(clips: false)..loadedDuration = null;
      final kind = VideoKind(
        stream: (id) => (uri: Uri.parse('https://x/v/$id'), headers: {}),
        startFrom: VideoStartResolver(
          fetch: (id) async => video(id, position: 90, watchedAt: 1),
          log: log,
        ),
      );
      final player = PlayerController(
        engine: engine,
        cache: cache,
        kinds: PlayableKinds([kind]),
      );
      addTearDown(player.dispose);
      await player.playItem(VideoPlayable(video(3)));
      expect(engine.loads.single.start, const Duration(seconds: 90));
    });
  });

  group('saving where the viewer is', () {
    late FakeAudioEngine engine;
    late PlayerController player;
    late VideoProgressReporter reporter;
    late PlaybackReporting reporting;
    late VideoPositionLog log;
    late List<(int, int)> saves;
    late List<(int, int?)> recorded;
    late List<Duration> periods;
    late List<ManualTimer> timers;

    setUp(() {
      engine = FakeAudioEngine(clips: false)..loadedDuration = null;
      final cache = MemoryCacheStore();
      log = VideoPositionLog(cache: cache);
      saves = [];
      recorded = [];
      periods = [];
      timers = [];
      final kind = VideoKind(
        stream: (id) => (uri: Uri.parse('https://x/v/$id'), headers: {}),
      );
      player = PlayerController(
        engine: engine,
        cache: cache,
        kinds: PlayableKinds([
          kind,
          TrackKind(
            stream: (id) => (uri: Uri.parse('https://x/t/$id'), headers: {}),
          ),
        ], (path) => (uri: Uri.parse('https://x$path'), headers: {})),
      );
      reporter = VideoProgressReporter(
        player: player,
        save: (id, seconds) async {
          saves.add((id, seconds));
          return seconds;
        },
        log: log,
        onSaved: (id, position) => recorded.add((id, position)),
        now: () => DateTime.utc(2026, 12, 30, 12),
        every: (period, tick) {
          periods.add(period);
          final timer = ManualTimer(tick);
          timers.add(timer);
          return timer;
        },
      );
      kind.reporter = reporter;
      reporting = PlaybackReporting(events: player.events, kinds: player.kinds);
    });

    tearDown(() {
      reporting.dispose();
      player.dispose();
    });

    final film = VideoPlayable(video(5, duration: 1000));

    test('every 15 seconds while it plays, in whole seconds', () async {
      await player.playItem(film);
      await pumpEventQueue();
      expect(periods, [const Duration(seconds: 15)]);
      expect(saves, isEmpty);

      engine.emitPosition(const Duration(seconds: 30, milliseconds: 700));
      timers.single.fire();
      await pumpEventQueue();
      expect(saves, [(5, 30)]);
      expect(log[5]?.position, 30);
      expect(recorded, [(5, 30)]);
    });

    test('on a pause, and no more ticks after it', () async {
      await player.playItem(film);
      engine.emitPosition(const Duration(seconds: 40));
      await player.pause();
      await pumpEventQueue();
      expect(saves, [(5, 40)]);
      timers.single.fire();
      await pumpEventQueue();
      expect(saves, hasLength(1));
    });

    test('not on a seek, as the web saves none then', () async {
      await player.playItem(film);
      await player.seek(minute * 5);
      await pumpEventQueue();
      expect(saves, isEmpty);
    });

    test('its whole length at the end, which marks it watched', () async {
      reporter.onEvent(
        PlayerEvent(
          PlayerEventKind.completed,
          film,
          const Duration(seconds: 1000),
        ),
      );
      await pumpEventQueue();
      expect(saves.last, (5, 1000));
      expect(log[5]?.position, isNull, reason: 'watched');
      expect(recorded.last, (5, null));
    });

    test('when the app goes to the background or ends', () async {
      await player.playItem(film);
      await pumpEventQueue();
      engine.emitPosition(const Duration(seconds: 70));
      reporter.onAppBackground();
      await pumpEventQueue();
      expect(saves, [(5, 70)]);
      reporting.onAppExit();
      await pumpEventQueue();
      expect(saves, [(5, 70), (5, 70)]);
    });

    test('nothing for another kind or a video through a share', () async {
      await player.playItem(trackPlayable(1));
      await player.pause();
      await player.playItem(
        SharedPlaylistItem(
          kind: PlayableKind.video,
          id: 'video/9',
          streamPath: '/playlists/3/media/video/9/stream',
        ),
      );
      await player.pause();
      await pumpEventQueue();
      expect(saves, isEmpty);
    });
  });

  group('playing videos on their own engine', () {
    late FakeAudioEngine audio;
    late FakeAudioEngine video;
    late RoutingEngine engine;

    setUp(() {
      audio = FakeAudioEngine();
      video = FakeAudioEngine(clips: false);
      engine = RoutingEngine(audio: audio, video: video);
    });

    final sources = [EngineSource(Uri.parse('https://x'))];

    test('a video goes to the video engine, the audio one stopping', () async {
      final states = <EngineState>[];
      engine.stateStream.listen(states.add);
      await engine.load(sources, item: VideoPlayable(videoFixture()));
      expect(engine.active, same(video));
      expect(video.loads, hasLength(1));
      expect(audio.stops, 1);
      states.clear();

      audio.emit(playing: true, status: EngineStatus.ready);
      expect(states, isEmpty, reason: 'the engine not in use is not heard');
      video.emit(playing: true, status: EngineStatus.ready);
      expect(states.single.playing, isTrue);

      await engine.play();
      expect(video.plays, 1);
      expect(audio.plays, 0);
    });

    test('anything else goes back to the audio engine', () async {
      await engine.load(sources, item: VideoPlayable(videoFixture()));
      await engine.load(sources, item: trackPlayable(1));
      expect(engine.active, same(audio));
      expect(video.stops, 1);
      expect(audio.loads, hasLength(1));
      expect(engine.clips, isTrue, reason: 'the audio engine\'s, either way');
    });
  });
}

Video videoFixture() => video(3);

TrackPlayable trackPlayable(int id) =>
    TrackPlayable(MusicTrack.fromJson({'id': id, 'title': 'Song $id'}));
