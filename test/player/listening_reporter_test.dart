import 'package:flutter_test/flutter_test.dart';
import 'package:jukebox_core/models/podcast.dart';

import 'package:jukebox/player/audio_engine.dart';
import 'package:jukebox/player/listening_report.dart';
import 'package:jukebox/player/listening_reporter.dart';
import 'package:jukebox/player/listening_sync.dart';
import 'package:jukebox/player/playable.dart';
import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/podcast_kind.dart';

import '../helpers/fake_audio_engine.dart';
import '../helpers/fake_listening.dart';

PodcastEpisode ep(int id, {String? guid}) => PodcastEpisode(
  id: id,
  guid: guid ?? 'guid-$id',
  subscriptionId: 3,
  title: 'Episode $id',
  duration: 3600,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeAudioEngine engine;
  late PlayerController player;
  late FakeListeningQueue queue;
  late List<Map<String, dynamic>> posted;
  late List<ManualTimer> timers;
  late ListeningReporter reporter;
  late PlaybackReporting reporting;
  late ListeningLog log;
  late DateTime clock;
  late List<ListeningReport> recorded;

  setUp(() {
    engine = FakeAudioEngine();
    clock = DateTime.utc(2026, 12, 29, 12);
    player = PlayerController(
      engine: engine,
      cache: MemoryCacheStore(),
      kinds: podcastKinds(
        (e) => (uri: Uri.parse('https://x/${e.id}'), headers: const {}),
      ),
      now: () => clock,
    );
    queue = FakeListeningQueue();
    posted = [];
    timers = [];
    recorded = [];
    log = ListeningLog(cache: MemoryCacheStore());
    reporter = ListeningReporter(
      player: player,
      sender: ListeningSender(queue: queue, post: (b) async => posted.add(b)),
      log: log,
      device: () => 'app-test',
      now: () => clock,
      every: (period, tick) {
        expect(period, const Duration(seconds: 5));
        final timer = ManualTimer(tick);
        timers.add(timer);
        return timer;
      },
      onRecorded: (_, r) => recorded.add(r),
    );
    (player.kinds[PlayableKind.podcast]! as PodcastKind).reporter = reporter;
    reporting = PlaybackReporting(events: player.events, kinds: player.kinds);
  });

  tearDown(() {
    reporting.dispose();
    reporter.dispose();
    player.dispose();
  });

  List<String> actions() => [for (final b in posted) b['action'] as String];

  /// Moves the clock and the engine on by [by] of playing.
  void advance(Duration by) {
    clock = clock.add(by);
    engine.emitPosition(engine.position + by);
  }

  test('a fresh start reports play, with the episode and device', () async {
    await player.playEpisode(ep(1));
    await pumpEventQueue();
    expect(actions(), ['play']);
    expect(posted.single, {
      'id': 1,
      'guid': 'guid-1',
      'action': 'play',
      'timestamp': clock.millisecondsSinceEpoch ~/ 1000,
      'position': 0,
      'total': 3600,
      'device': 'app-test',
    });
  });

  test('progress goes out every 5 s while playing, then pause', () async {
    await player.playEpisode(ep(1));
    await pumpEventQueue();
    for (var i = 0; i < 3; i++) {
      advance(const Duration(seconds: 5));
      timers.last.fire();
    }
    await pumpEventQueue();
    expect(actions(), ['play', 'progress', 'progress', 'progress']);
    expect([for (final b in posted.skip(1)) b['position']], [5, 10, 15]);

    advance(const Duration(seconds: 2));
    await player.pause();
    await pumpEventQueue();
    expect(actions().last, 'pause');
    expect(posted.last['position'], 17);
    expect(timers.last.isActive, isFalse);
  });

  test('no progress while paused or loading', () async {
    await player.playEpisode(ep(1));
    await pumpEventQueue();
    advance(const Duration(seconds: 5));
    engine.emit(status: EngineStatus.buffering);
    timers.last.fire();
    await pumpEventQueue();
    expect(actions(), ['play']);
  });

  test('playing on from a position reports resume', () async {
    await player.playEpisode(ep(1));
    advance(const Duration(seconds: 30));
    await player.pause();
    await player.play();
    await pumpEventQueue();
    expect(actions(), ['play', 'pause', 'resume']);
    expect(posted.last['position'], 30);
  });

  test('switching episodes pauses the one left at its place', () async {
    await player.playEpisodes([ep(1), ep(2)]);
    advance(const Duration(seconds: 42));
    await player.next();
    await pumpEventQueue();
    expect(actions(), ['play', 'pause', 'play']);
    expect(posted[1]['id'], 1);
    expect(posted[1]['position'], 42);
    expect(posted[2]['id'], 2);
  });

  test('playing to the end reports complete', () async {
    await player.playEpisode(ep(1));
    engine.emitPosition(const Duration(seconds: 3590));
    for (var i = 0; i < 40; i++) {
      advance(const Duration(milliseconds: 250));
    }
    engine.finish();
    await pumpEventQueue();
    expect(actions(), ['play', 'complete']);
    expect(posted.last['position'], 3600);
    expect(log[1]?.played, isTrue);
  });

  test('a stream that jumps to its end reports pause, not complete', () async {
    await player.playEpisode(ep(1));
    for (var i = 0; i < 40; i++) {
      advance(const Duration(milliseconds: 250));
    }
    clock = clock.add(const Duration(milliseconds: 250));
    engine.emitPosition(const Duration(minutes: 60));
    engine.finish();
    await pumpEventQueue();
    expect(actions(), ['play', 'pause']);
    expect(posted.last['position'], 10);
    expect(player.position.value, const Duration(seconds: 10));
    expect(player.isPlaying, isFalse);
  });

  test('the process ending mid-play queues a pause', () async {
    await player.playEpisode(ep(1));
    await pumpEventQueue();
    advance(const Duration(seconds: 12));
    reporting.onAppExit();
    await pumpEventQueue();
    expect(actions(), ['play']);
    expect(queue.queued.single.action, ListeningAction.pause);
    expect(queue.queued.single.position, 12);
  });

  test('every report is noted on the device, sent or not', () async {
    queue.online = false;
    await player.playEpisode(ep(1));
    await pumpEventQueue();
    advance(const Duration(seconds: 5));
    timers.last.fire();
    await player.pause();
    await pumpEventQueue();
    expect(posted, isEmpty);
    expect(queue.queued.map((r) => r.action), [
      ListeningAction.play,
      ListeningAction.progress,
      ListeningAction.pause,
    ]);
    expect(recorded.map((r) => r.action), [
      ListeningAction.play,
      ListeningAction.progress,
      ListeningAction.pause,
    ]);
    expect(log[1]?.position, 5);
  });

  test('an episode with no guid is kept on the device only', () async {
    await player.playEpisode(const PodcastEpisode(id: 4, duration: 60));
    await pumpEventQueue();
    expect(posted, isEmpty);
    expect(queue.queued, isEmpty);
    expect(log[4], isNotNull);
  });

  test('the device id is made once and kept', () {
    final cache = MemoryCacheStore();
    final first = listeningDeviceId(cache);
    expect(first, matches(RegExp(r'^app-[0-9a-f]{8}$')));
    expect(listeningDeviceId(cache), first);
  });
}
