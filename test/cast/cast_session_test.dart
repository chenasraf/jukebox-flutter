import 'package:flutter_test/flutter_test.dart';

import 'package:jukebox/cast/cast_client.dart';
import 'package:jukebox/cast/cast_engine.dart';
import 'package:jukebox/cast/cast_failure.dart';
import 'package:jukebox/cast/cast_session.dart';
import 'package:jukebox/downloads/stream_links.dart';
import 'package:jukebox/player/listening_report.dart';
import 'package:jukebox/player/listening_reporter.dart';
import 'package:jukebox/player/listening_sync.dart';
import 'package:jukebox/player/playable.dart';
import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/podcast_kind.dart';
import 'package:jukebox_core/models/podcast.dart';

import '../helpers/fake_audio_engine.dart';
import '../helpers/fake_cast.dart';
import '../helpers/fake_listening.dart';

PodcastEpisode ep(int id, {int duration = 3600}) => PodcastEpisode(
  id: id,
  guid: 'guid-$id',
  title: 'Episode $id',
  podcastTitle: 'Show',
  image: 'https://feeds.example/cover-$id.jpg',
  duration: duration,
);

const tv = CastDevice(id: 'tv-1', name: 'Living Room TV', model: 'Chromecast');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeAudioEngine local;
  late FakeCastClient client;
  late PlayerController player;
  late CastSession session;
  late List<PodcastEpisode> signed;
  late List<CastPhase> phases;
  late List<CastFailure> failures;
  late Object? signFailure;
  var linkCount = 0;
  final clock = DateTime.utc(2026, 12, 29, 12);

  Future<SignedLink> sign(Playable item, int file) async {
    final failure = signFailure;
    if (failure != null) throw failure;
    final e = episodeOf(item)!;
    signed.add(e);
    linkCount++;
    return SignedLink(
      Uri.parse('https://cloud.example/s/${e.id}?t=$linkCount'),
      clock.add(const Duration(hours: 6)),
    );
  }

  setUp(() {
    local = FakeAudioEngine();
    client = FakeCastClient();
    signed = [];
    phases = [];
    failures = [];
    signFailure = null;
    linkCount = 0;
    player = PlayerController(
      engine: local,
      cache: MemoryCacheStore(),
      kinds: podcastKinds(
        (e) => (
          uri: Uri.parse('file:///downloads/${e.id}.mp3'),
          headers: const {},
        ),
      ),
      now: () => clock,
    );
    session =
        CastSession(
          client: client,
          player: player,
          createEngine: () => CastEngine(
            client: client,
            sign: sign,
            imageFor: (e) => Uri.parse(e.cover!),
            now: () => clock,
          ),
          onFailure: failures.add,
        )..addListener(() {
          if (phases.isEmpty || phases.last != session.phase) {
            phases.add(session.phase);
          }
        });
  });

  tearDown(() {
    session.dispose();
    player.dispose();
  });

  /// Plays [episode] here and lets it reach [at].
  Future<void> playLocally(PodcastEpisode episode, Duration at) async {
    await player.playEpisode(episode);
    local.emitPosition(at);
  }

  Future<void> castTo(CastDevice device) async {
    await session.connect(device);
    client.session(CastConnection.connected, device: device);
    await session.settled;
  }

  test('a session goes idle, connecting, connected, playing, paused, '
      'disconnected', () async {
    await session.start();
    client.found([tv]);
    expect(session.devices, [tv]);
    expect(session.phase, CastPhase.idle);

    await playLocally(ep(1), const Duration(minutes: 2));
    await castTo(tv);
    expect(session.isConnected, isTrue);
    expect(session.device, tv);

    await player.pause();
    await session.disconnect();
    await session.settled;

    expect(phases, [
      CastPhase.idle,
      CastPhase.connecting,
      CastPhase.connected,
      CastPhase.playing,
      CastPhase.paused,
      CastPhase.disconnected,
    ]);
    expect(session.failure, isNull);
  });

  test('connecting with nothing queued stays connected until something '
      'plays', () async {
    await castTo(tv);
    expect(session.phase, CastPhase.connected);
    expect(client.loads, isEmpty);

    await player.playEpisode(ep(4));
    expect(session.phase, CastPhase.playing);
    expect(client.loads.single.media.title, 'Episode 4');
  });

  test('connecting moves what plays to the TV at the same position, on a '
      'fresh signed link with its title, podcast and cover', () async {
    await playLocally(ep(1), const Duration(minutes: 2));
    await castTo(tv);

    expect(local.stops, 1, reason: 'the phone stops playing');
    expect(identical(player.engine, local), isFalse);
    expect(signed.single.id, 1);
    final load = client.loads.single;
    expect(load.start, const Duration(minutes: 2));
    expect(load.media.url.toString(), 'https://cloud.example/s/1?t=1');
    expect(load.media.title, 'Episode 1');
    expect(load.media.subtitle, 'Show');
    expect(load.media.image.toString(), 'https://feeds.example/cover-1.jpg');
    expect(load.media.duration, const Duration(hours: 1));
    expect(client.plays, 1, reason: 'it was playing, so it carries on');
    expect(player.isPlaying, isTrue);
  });

  test('a downloaded episode still casts from a signed link', () async {
    await playLocally(ep(2), Duration.zero);
    expect(local.loads.single.uri.scheme, 'file');
    await castTo(tv);
    expect(client.loads.single.media.url.scheme, 'https');
  });

  test('every load signs its own link', () async {
    await player.playEpisodes([ep(1), ep(2)]);
    await castTo(tv);
    await player.next();
    await player.previous();
    expect(
      [for (final l in client.loads) l.media.url.toString()],
      [
        'https://cloud.example/s/1?t=1',
        'https://cloud.example/s/2?t=2',
        'https://cloud.example/s/1?t=3',
      ],
    );
  });

  test('the phone controls the receiver', () async {
    await playLocally(ep(1), Duration.zero);
    await castTo(tv);

    await player.pause();
    expect(client.pauses, 1);
    expect(player.isPlaying, isFalse);
    await player.play();
    expect(client.plays, 2);

    client.position(const Duration(minutes: 10));
    await player.skipForward();
    expect(client.seeks.last, const Duration(minutes: 10, seconds: 30));
    await player.skipBack();
    expect(client.seeks.last, const Duration(minutes: 10, seconds: 15));
    await player.seek(const Duration(minutes: 20));
    expect(client.seeks.last, const Duration(minutes: 20));

    await player.setSpeed(1.5);
    expect(client.rates.last, 1.5);
  });

  test(
    'the receiver finishing an episode loads the next in the queue',
    () async {
      await player.playEpisodes([ep(1, duration: 60), ep(2)]);
      await castTo(tv);
      for (var s = 1; s <= 59; s++) {
        client.position(Duration(seconds: s));
      }
      client.report(CastPlayerState.idle, reason: CastIdleReason.finished);
      await pumpEventQueue();
      await session.settled;

      expect(player.currentEpisode?.id, 2);
      expect(client.loads.last.media.title, 'Episode 2');
      expect(client.loads.last.start, Duration.zero);
      expect(signed.map((e) => e.id), [1, 2]);
      expect(player.isPlaying, isTrue);
    },
  );

  test(
    'disconnecting comes back to the phone, paused where the TV was',
    () async {
      await playLocally(ep(1), const Duration(minutes: 1));
      await castTo(tv);
      client.position(const Duration(minutes: 7));

      await session.disconnect();
      await session.settled;

      expect(identical(player.engine, local), isTrue);
      expect(player.isPlaying, isFalse);
      expect(player.position.value, const Duration(minutes: 7));
      expect(session.phase, CastPhase.disconnected);

      await player.play();
      expect(local.loads.last.start, const Duration(minutes: 7));
    },
  );

  test('a dropped session says so and pauses on the phone', () async {
    await playLocally(ep(1), Duration.zero);
    await castTo(tv);
    client.position(const Duration(minutes: 3));

    client.session(CastConnection.disconnected);
    await session.settled;

    expect(session.failure?.problem, CastProblem.sessionDropped);
    expect(failures.single.problem, CastProblem.sessionDropped);
    expect(player.position.value, const Duration(minutes: 3));
    expect(player.isPlaying, isFalse);
  });

  test('progress is reported from the receiver position', () async {
    final posted = <Map<String, dynamic>>[];
    final timers = <ManualTimer>[];
    final reporter = ListeningReporter(
      player: player,
      sender: ListeningSender(
        queue: FakeListeningQueue(),
        post: (b) async => posted.add(b),
      ),
      log: ListeningLog(cache: MemoryCacheStore()),
      device: () => 'app-test',
      now: () => clock,
      every: (_, tick) {
        final timer = ManualTimer(tick);
        timers.add(timer);
        return timer;
      },
    );
    addTearDown(reporter.dispose);
    (player.kinds[PlayableKind.podcast]! as PodcastKind).reporter = reporter;
    final reporting = PlaybackReporting(
      events: player.events,
      kinds: player.kinds,
    );
    addTearDown(reporting.dispose);

    await playLocally(ep(1), const Duration(seconds: 40));
    await castTo(tv);
    await pumpEventQueue();
    client.position(const Duration(seconds: 65));
    timers.last.fire();
    await pumpEventQueue();

    final actions = [for (final b in posted) b['action']];
    expect(actions, ['play', 'pause', 'resume', 'progress']);
    expect(posted[1]['position'], 40, reason: 'paused here on handover');
    expect(posted.last['position'], 65);

    await player.pause();
    await pumpEventQueue();
    expect(posted.last['action'], 'pause');
    expect(posted.last['position'], 65);

    await player.play();
    for (var s = 66; s <= 3599; s += 1) {
      client.position(Duration(seconds: s));
    }
    client.report(CastPlayerState.idle, reason: CastIdleReason.finished);
    await pumpEventQueue();
    expect(posted.last['action'], 'complete');
  });

  group('failures', () {
    test('a server too old to sign links', () async {
      signFailure = const StreamLinksUnavailable(404);
      await playLocally(ep(1), Duration.zero);
      await castTo(tv);
      expect(session.failure?.problem, CastProblem.serverTooOld);
      expect(player.failed, isTrue);
    });

    test('a link the server could not give', () async {
      signFailure = Exception('offline');
      await playLocally(ep(1), Duration.zero);
      await castTo(tv);
      expect(session.failure?.problem, CastProblem.linkFailed);
    });

    test('a receiver that cannot load the media names the host', () async {
      client.receiverLoads = false;
      await playLocally(ep(1), Duration.zero);
      await castTo(tv);
      expect(session.failure?.problem, CastProblem.receiverFailed);
      expect(session.failure?.host, 'cloud.example');
      expect(player.failed, isTrue);
    });

    test('a device that refuses the session', () async {
      client.acceptConnect = false;
      await session.connect(tv);
      expect(session.failure?.problem, CastProblem.connectFailed);
      expect(session.failure?.device, 'Living Room TV');
      expect(session.phase, CastPhase.disconnected);
    });

    test('a session that fails to start', () async {
      await session.connect(tv);
      client.session(CastConnection.disconnected);
      expect(session.failure?.problem, CastProblem.connectFailed);
    });

    test('a new attempt clears the last failure', () async {
      client.acceptConnect = false;
      await session.connect(tv);
      client.acceptConnect = true;
      await session.connect(tv);
      expect(session.failure, isNull);
    });
  });

  test('YouTube items block casting', () {
    final blocking = CastSession(
      client: FakeCastClient(),
      player: player,
      createEngine: () => throw StateError('unused'),
      isYouTube: (_) => true,
    );
    addTearDown(blocking.dispose);
    player.queueEpisode(ep(1));
    expect(blocking.block, CastBlock.youTube);
  });
}
