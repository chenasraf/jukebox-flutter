import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jukebox/player/audio_engine.dart';
import 'package:jukebox/player/playable.dart';
import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/playback_settings.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/track_kind.dart';
import 'package:jukebox/player/video_engine.dart';
import 'package:jukebox/player/video_kind.dart';
import 'package:jukebox/player/youtube_engine.dart';
import 'package:jukebox/player/youtube_kind.dart';
import 'package:jukebox_core/models/music.dart';
import 'package:jukebox_core/models/youtube.dart';

import '../helpers/fake_audio_engine.dart';
import '../helpers/fake_listening.dart';
import '../helpers/youtube_fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final talk = YouTubePlayable(ytVideo(1, title: 'A talk', duration: 600));
  final clip = YouTubePlayable(ytVideo(2, title: 'A clip', duration: 300));

  EngineSource sourceOf(Playable item) =>
      EngineSource(YouTubeKind().locate(item, 0).uri);

  group('a YouTube video as the player has it', () {
    test('is one "file", YouTube\'s id for it, under its Jukebox id', () {
      expect(talk.kind, PlayableKind.youtube);
      expect(talk.key, 'youtube:1');
      expect(talk.key, YouTubePlayable.keyOf(1));
      expect(talk.files.single.ref, 'vid1xxxxxxx');
      expect(talk.title, 'A talk');
      expect(talk.subtitle, 'Talks');
      expect(talk.duration, const Duration(minutes: 10));
      expect(youTubeIdOf(talk), 'vid1xxxxxxx');
      expect(isYouTubeItem(talk), isTrue);
      expect(isVideoItem(talk), isTrue, reason: 'it plays in the video area');
    });

    test('is never signed, downloaded or played at another speed, and '
        'skips ten seconds as videos do', () async {
      final kind = YouTubeKind();
      final kinds = PlayableKinds([kind]);
      expect(
        kind.locate(talk, 0).uri.toString(),
        'https://www.youtube.com/watch?v=vid1xxxxxxx',
      );
      await expectLater(kinds.sign(talk, 0), throwsUnsupportedError);
      expect(kinds.downloadable(talk), isFalse);
      expect(kinds.adjustableSpeed(talk), isFalse);
      expect(kinds.skips(talk, SkipSettings.defaults), kVideoSkips);
    });

    test('reads back as saved, a shared one staying shared', () {
      final kinds = PlayableKinds([YouTubeKind()]);
      final back = kinds.decode(talk.toJson())! as YouTubePlayable;
      expect(back.key, talk.key);
      expect(back.video, talk.video);
      expect(back.shared, isFalse);
      final shared = YouTubePlayable(talk.video, shared: true);
      expect(
        (kinds.decode(shared.toJson())! as YouTubePlayable).shared,
        isTrue,
      );
      expect(kinds.decode({'kind': 'youtube', 'id': '1'}), isNull);
    });
  });

  group('the YouTube engine', () {
    late List<FakeYouTubeBridge> bridges;
    late VideoOutput output;
    late YouTubeEngine engine;
    late List<EngineState> states;
    late List<Duration> positions;

    setUp(() {
      bridges = [];
      output = VideoOutput();
      engine = YouTubeEngine(
        bridge: () {
          final b = FakeYouTubeBridge();
          bridges.add(b);
          return b;
        },
        output: output,
      );
      states = [];
      positions = [];
      engine.stateStream.listen(states.add);
      engine.positionStream.listen(positions.add);
    });

    tearDown(() => engine.dispose());

    test('loading a video makes no page yet: its thumbnail stands in until '
        'the first play', () async {
      await engine.load(
        [sourceOf(talk)],
        start: const Duration(seconds: 90),
        item: talk,
      );
      expect(bridges, isEmpty);
      expect(output.value, isA<YouTubeVideoView>());
      expect(engine.position, const Duration(seconds: 90));
      expect(engine.duration, const Duration(minutes: 10));
      expect(states.last.playing, isFalse);
      expect(states.last.status, EngineStatus.ready);
    });

    test('the first play makes the page and opens the video where it was '
        'left, playing', () async {
      await engine.setVolume(0.5);
      await engine.load(
        [sourceOf(talk)],
        start: const Duration(seconds: 90),
        item: talk,
      );
      await engine.play();
      final page = bridges.single;
      expect(page.calls, ['volume 0.5', 'open vid1xxxxxxx 90 play']);
      expect(states.last.playing, isTrue);

      page.state(YouTubeState.playing, at: 90.2, duration: 612);
      expect(states.last, isA<EngineState>());
      expect(states.last.playing, isTrue);
      expect(states.last.status, EngineStatus.ready);
      expect(engine.duration, const Duration(seconds: 612));

      page.time(95.5);
      expect(positions.last, const Duration(milliseconds: 95500));

      page.state(YouTubeState.paused, at: 96);
      expect(states.last.playing, isFalse);
      expect(engine.position, const Duration(seconds: 96));
    });

    test('play, pause and seek go to the page once it is up', () async {
      await engine.load([sourceOf(talk)], item: talk);
      await engine.seek(const Duration(seconds: 30));
      await engine.play();
      final page = bridges.single;
      expect(page.calls.last, 'open vid1xxxxxxx 30 play');
      await engine.pause();
      await engine.seek(const Duration(seconds: 60));
      await engine.play();
      expect(page.calls.skip(2), ['pause', 'seek 60', 'play']);
    });

    test('a later video is cued in the same page, then played', () async {
      await engine.load([sourceOf(talk)], item: talk);
      await engine.play();
      await engine.load(
        [sourceOf(clip)],
        start: const Duration(seconds: 12),
        item: clip,
      );
      expect(bridges, hasLength(1));
      expect(bridges.single.calls.last, 'open vid2xxxxxxx 12');
      await engine.play();
      expect(bridges.single.calls.last, 'play');
    });

    test('the end reports completed at its length, and playing again starts '
        'it over', () async {
      await engine.load([sourceOf(talk)], item: talk);
      await engine.play();
      final page = bridges.single;
      page.state(YouTubeState.ended, duration: 600);
      expect(states.last.status, EngineStatus.completed);
      expect(engine.position, const Duration(minutes: 10));
      await engine.play();
      expect(page.calls.skip(2), ['seek 0', 'play']);
    });

    test('buffering keeps whether it plays', () async {
      await engine.load([sourceOf(talk)], item: talk);
      await engine.play();
      bridges.single.state(YouTubeState.playing);
      bridges.single.state(YouTubeState.buffering);
      expect(states.last.playing, isTrue);
      expect(states.last.status, EngineStatus.buffering);
    });

    test(
      'a video YouTube won\'t play here fails with the web\'s words',
      () async {
        final errors = <Object>[];
        engine.errorStream.listen(errors.add);
        await engine.load([sourceOf(talk)], item: talk);
        await engine.play();
        bridges.single.send(
          const YouTubeSignal(YouTubeSignalKind.error, error: 150),
        );
        expect(errors.single, isA<YouTubeError>());
        expect(
          (errors.single as YouTubeError).message,
          "This video can't be played outside YouTube",
        );
        expect(youTubeErrorText(100), contains('private'));
        expect(states.last.playing, isFalse);
      },
    );

    test('stopping takes the picture down and pauses the page', () async {
      await engine.load([sourceOf(talk)], item: talk);
      await engine.play();
      await engine.stop();
      expect(output.value, isNull);
      expect(states.last.status, EngineStatus.idle);
      expect(bridges.single.calls.last, 'pause');
    });

    test('an item that is no YouTube video is refused', () async {
      await expectLater(
        engine.load([EngineSource(Uri.parse('https://x/a.mp3'))]),
        throwsArgumentError,
      );
    });
  });

  group('the places that show YouTube\'s player', () {
    test('the one that appeared last shows it, the one before taking it '
        'back once that goes', () async {
      final slots = YouTubeSlots();
      final nowPlaying = Object();
      final fullscreen = Object();
      var told = 0;
      slots.addListener(() => told++);
      slots.add(nowPlaying);
      expect(slots.isFront(nowPlaying), isTrue);
      slots.add(fullscreen);
      expect(slots.isFront(fullscreen), isTrue);
      expect(slots.isFront(nowPlaying), isFalse);
      slots.remove(fullscreen);
      expect(slots.isFront(nowPlaying), isTrue);
      expect(told, 3, reason: 'told at once, for the page to move that frame');
      slots.remove(nowPlaying);
      expect(slots.isEmpty, isTrue);
    });

    test('one out of the tree for a moment stands aside, keeping its place '
        'for when it comes back', () {
      final slots = YouTubeSlots();
      final nowPlaying = Object();
      final corner = Object();
      var told = 0;
      slots
        ..add(corner)
        ..add(nowPlaying)
        ..addListener(() => told++);
      slots.setAway(nowPlaying, true);
      expect(slots.isFront(corner), isTrue);
      expect(told, 1);
      slots.setAway(nowPlaying, false);
      expect(slots.isFront(nowPlaying), isTrue);
      expect(told, 2);
      slots.setAway(corner, true);
      expect(told, 2, reason: 'which one shows it did not change');
    });
  });

  group('playing YouTube videos through the player', () {
    late FakeAudioEngine audio;
    late FakeYouTubeBridge page;
    late YouTubeEngine youTube;
    late PlayerController player;
    late FakeYouTubeService service;
    late VideoPositionLog log;
    late List<Duration> periods;
    late List<ManualTimer> timers;
    late YouTubeProgressReporter reporter;
    late PlaybackReporting reporting;
    late DateTime clock;

    setUp(() {
      clock = DateTime.utc(2026, 12, 30, 12);
      audio = FakeAudioEngine();
      page = FakeYouTubeBridge();
      youTube = YouTubeEngine(bridge: () => page, output: VideoOutput());
      service = FakeYouTubeService(
        videos: [
          ytVideo(1, title: 'A talk', position: 120, watchedAt: 5),
          ytVideo(2, title: 'A clip', duration: 300),
        ],
      );
      final cache = MemoryCacheStore();
      log = VideoPositionLog(cache: cache, name: 'youtube_positions');
      final kind = YouTubeKind(
        startFrom: YouTubeStartResolver(fetch: service.fetchVideo, log: log),
      );
      player = PlayerController(
        engine: RoutingEngine(
          audio: audio,
          video: youTube,
          playsAsVideo: isYouTubeItem,
        ),
        cache: cache,
        kinds: PlayableKinds([
          kind,
          TrackKind(
            stream: (id) => (uri: Uri.parse('https://x/t/$id'), headers: {}),
          ),
        ]),
        sleepFade: Duration.zero,
        now: () => clock,
      );
      periods = [];
      timers = [];
      reporter = YouTubeProgressReporter(
        player: player,
        save: (id, seconds, duration) =>
            service.saveProgress(id, seconds, duration: duration),
        log: log,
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
      reporter.dispose();
      reporting.dispose();
      player.dispose();
    });

    Future<void> playTalk() async {
      await player.playYouTubes([service.videos[0], service.videos[1]]);
      await pumpEventQueue();
      page.state(YouTubeState.playing, at: 120, duration: 600);
      await pumpEventQueue();
    }

    test('a video resumes where the server says the viewer left it', () async {
      await playTalk();
      expect(service.calls, contains('video 1'));
      expect(page.calls, contains('open vid1xxxxxxx 120 play'));
      expect(player.isPlaying, isTrue);
      expect(player.current?.key, 'youtube:1');
    });

    test('the player\'s controls drive it, and its position follows the '
        'page', () async {
      await playTalk();
      page.time(150);
      expect(player.position.value, const Duration(seconds: 150));
      await player.pause();
      expect(page.calls.last, 'pause');
      await player.seek(const Duration(seconds: 200));
      expect(page.calls.last, 'seek 200');
      await player.play();
      expect(page.calls.last, 'play');
    });

    test('the end moves on to the next in the queue', () async {
      await playTalk();
      // Watched to its end, as the page reports it four times a second.
      for (var at = 596; at < 600; at++) {
        page.time(at.toDouble());
        clock = clock.add(const Duration(seconds: 1));
      }
      page.state(YouTubeState.ended, duration: 600);
      await pumpEventQueue();
      await pumpEventQueue();
      expect(player.current?.key, 'youtube:2');
      // Cued in the page already up, then played.
      final calls = [
        for (final c in page.calls)
          if (!c.startsWith('volume')) c,
      ];
      expect(calls.sublist(calls.length - 2), ['open vid2xxxxxxx 0', 'play']);
      expect(service.saves.first, (
        1,
        600,
        600,
      ), reason: 'the whole length, which marks it watched');
    });

    test('Next moves on too', () async {
      await playTalk();
      await player.next();
      await pumpEventQueue();
      expect(player.current?.key, 'youtube:2');
    });

    test('its place is saved every 15 seconds while it plays, with its '
        'length', () async {
      await playTalk();
      expect(periods, contains(const Duration(seconds: 15)));
      page.time(135);
      timers.last.fire();
      await pumpEventQueue();
      expect(service.saves, [(1, 135, 600)]);
      expect(log[1]?.position, 135);
    });

    test(
      'a pause saves once, from the player or YouTube\'s own controls',
      () async {
        await playTalk();
        page.time(140);
        await player.pause();
        await pumpEventQueue();
        expect(service.saves, [(1, 140, 600)]);

        await player.play();
        page.state(YouTubeState.playing, at: 140);
        await pumpEventQueue();
        page.state(YouTubeState.paused, at: 170);
        await pumpEventQueue();
        expect(service.saves, [(1, 140, 600), (1, 170, 600)]);
        final ticks = timers.where((t) => t.isActive);
        expect(ticks, isEmpty, reason: 'no more ticks once paused');
      },
    );

    test('when the app goes to the background or ends', () async {
      await playTalk();
      page.time(180);
      reporter.onAppBackground();
      await pumpEventQueue();
      expect(service.saves, [(1, 180, 600)]);
      page.time(181);
      reporting.onAppExit();
      await pumpEventQueue();
      expect(service.saves.last, (1, 181, 600));
    });

    test('one from someone\'s shared playlist starts at the top and saves '
        'nothing', () async {
      await player.playItem(YouTubePlayable(service.videos[0], shared: true));
      await pumpEventQueue();
      expect(service.calls, isNot(contains('video 1')));
      expect(page.calls.last, 'open vid1xxxxxxx 0 play');
      page.state(YouTubeState.playing, at: 10);
      await player.pause();
      await pumpEventQueue();
      expect(service.saves, isEmpty);
    });

    test(
      'a song after it stops the page and plays on the audio engine',
      () async {
        await playTalk();
        await player.playItem(trackPlayable(3));
        await pumpEventQueue();
        expect(page.calls.last, 'pause');
        expect(audio.loads, isNotEmpty);
      },
    );
  });

  group('where a video starts when the server can\'t say', () {
    test('the newer of this device\'s place and the list\'s', () async {
      final log = VideoPositionLog(cache: MemoryCacheStore(), name: 'yt');
      final resolver = YouTubeStartResolver(
        fetch: (_) => Future.error(Exception('offline')),
        log: log,
        cached: (id) => ytVideo(id, position: 50, watchedAt: 100),
      );
      expect(
        await resolver(ytVideo(1), Duration.zero),
        const Duration(seconds: 50),
      );
      log.record(1, 80, 200);
      expect(
        await resolver(ytVideo(1), Duration.zero),
        const Duration(seconds: 80),
      );
      log.record(1, null, 300);
      expect(await resolver(ytVideo(1), Duration.zero), Duration.zero);
    });

    test('the top for one the server says is watched', () async {
      final resolver = YouTubeStartResolver(
        fetch: (id) async => ytVideo(id, watchedAt: 5),
        log: VideoPositionLog(cache: MemoryCacheStore(), name: 'yt'),
      );
      expect(
        await resolver(ytVideo(1, position: 90), Duration.zero),
        Duration.zero,
      );
    });

    test('the server keeps no place at the top or once watched', () {
      expect(keptYouTubePosition(0, 600), isNull);
      expect(keptYouTubePosition(300, 600), 300);
      expect(keptYouTubePosition(560, 600), isNull);
      expect(keptYouTubePosition(560, null), 560);
    });
  });

  group('leaving the app', () {
    late FakeAudioEngine engine;
    late PlayerController player;
    var pip = false;

    setUp(() {
      pip = false;
      engine = FakeAudioEngine();
      player = PlayerController(
        engine: engine,
        cache: MemoryCacheStore(),
        kinds: PlayableKinds([
          YouTubeKind(),
          TrackKind(
            stream: (id) => (uri: Uri.parse('https://x/t/$id'), headers: {}),
          ),
        ]),
      );
    });

    tearDown(() => player.dispose());

    YouTubeBackgroundPause watch() => YouTubeBackgroundPause(
      player: player,
      inPip: () => pip,
      observe: false,
    );

    test(
      'pauses a YouTube video, which can\'t play in the background',
      () async {
        await player.playItem(talk);
        final pause = watch();
        final before = engine.pauses;
        pause.didChangeAppLifecycleState(AppLifecycleState.inactive);
        expect(engine.pauses, before);
        pause.didChangeAppLifecycleState(AppLifecycleState.hidden);
        await pumpEventQueue();
        expect(engine.pauses, before + 1);
      },
    );

    test('leaves it playing in picture-in-picture', () async {
      await player.playItem(talk);
      pip = true;
      final before = engine.pauses;
      watch().didChangeAppLifecycleState(AppLifecycleState.paused);
      await pumpEventQueue();
      expect(engine.pauses, before);
    });

    test('leaves other kinds playing on', () async {
      await player.playItem(trackPlayable(1));
      final before = engine.pauses;
      watch().didChangeAppLifecycleState(AppLifecycleState.hidden);
      await pumpEventQueue();
      expect(engine.pauses, before);
    });
  });

  test('a completed event alone saves the whole length', () async {
    final saves = <(int, int, int?)>[];
    final player = PlayerController(
      engine: FakeAudioEngine(),
      cache: MemoryCacheStore(),
      kinds: PlayableKinds([YouTubeKind()]),
    );
    addTearDown(player.dispose);
    final reporter = YouTubeProgressReporter(
      player: player,
      save: (id, s, d) async {
        saves.add((id, s, d));
        return null;
      },
      log: VideoPositionLog(cache: MemoryCacheStore(), name: 'yt'),
    );
    addTearDown(reporter.dispose);
    reporter.onEvent(
      PlayerEvent(PlayerEventKind.completed, talk, const Duration(minutes: 10)),
    );
    await pumpEventQueue();
    expect(saves, [(1, 600, 600)]);
    expect(YouTubeVideo.fromJson(talk.video.toJson()).id, 1);
  });
}

TrackPlayable trackPlayable(int id) =>
    TrackPlayable(MusicTrack.fromJson({'id': id, 'title': 'Song $id'}));
