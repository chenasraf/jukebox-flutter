import 'package:flutter_test/flutter_test.dart';

import 'package:jukebox/cast/cast_client.dart';
import 'package:jukebox/cast/cast_engine.dart';
import 'package:jukebox/cast/cast_failure.dart';
import 'package:jukebox/downloads/stream_links.dart';
import 'package:jukebox/player/audio_engine.dart';
import 'package:jukebox/player/podcast_kind.dart';
import 'package:jukebox_core/models/podcast.dart';

import '../helpers/fake_cast.dart';

final episode = EpisodePlayable(
  const PodcastEpisode(id: 7, title: ' ', podcastTitle: 'Show'),
);

List<EngineSource> file(String url) => [EngineSource(Uri.parse(url))];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeCastClient client;
  late CastEngine engine;
  late DateTime clock;
  var links = 0;

  setUp(() {
    client = FakeCastClient()..session(CastConnection.connected);
    clock = DateTime.utc(2026, 12, 29, 12);
    links = 0;
    engine = CastEngine(
      client: client,
      sign: (e, _) async => SignedLink(
        Uri.parse('https://cloud.example/s/${e.id}?t=${++links}'),
        clock.add(const Duration(hours: 6)),
      ),
      now: () => clock,
    );
  });

  tearDown(() => engine.dispose());

  test(
    'loads paused at the start it is given, untitled episodes named',
    () async {
      final states = <EngineState>[];
      engine.stateStream.listen(states.add);
      await engine.load(
        file('file:///x.mp3'),
        start: const Duration(seconds: 90),
        item: episode,
      );
      final load = client.loads.single;
      expect(load.autoplay, isFalse);
      expect(load.start, const Duration(seconds: 90));
      expect(load.media.title, 'Untitled episode');
      expect(states.last.status, EngineStatus.ready);
      expect(states.last.playing, isFalse);
    },
  );

  test('a load needs the episode', () {
    expect(() => engine.load(file('https://x')), throwsArgumentError);
  });

  test('a receiver that never answers fails the load', () async {
    engine = CastEngine(
      client: client,
      sign: (e, _) async => SignedLink(
        Uri.parse('https://tv-unreachable.lan/s'),
        clock.add(const Duration(hours: 6)),
      ),
      loadTimeout: const Duration(milliseconds: 10),
    );
    client.receiverLoads = null;
    await expectLater(
      engine.load(file('https://x'), item: episode),
      throwsA(
        isA<CastFailure>()
            .having((f) => f.problem, 'problem', CastProblem.receiverFailed)
            .having((f) => f.host, 'host', 'tv-unreachable.lan'),
      ),
    );
  });

  test('playing again after the end hands the media over again', () async {
    await engine.load(file('https://x'), item: episode);
    await engine.play();
    client.report(CastPlayerState.idle, reason: CastIdleReason.finished);
    await engine.seek(Duration.zero);
    await engine.play();
    expect(client.loads, hasLength(2));
    expect(client.loads.last.autoplay, isTrue);
    expect(client.loads.last.start, Duration.zero);
  });

  test('a session that outlives its link signs a fresh one', () async {
    await engine.load(file('https://x'), item: episode);
    await engine.play();
    client.position(const Duration(minutes: 30));
    clock = clock.add(const Duration(hours: 6));
    client.report(CastPlayerState.idle, reason: CastIdleReason.error);
    await pumpEventQueue();
    expect(links, 2);
    expect(client.loads.last.media.url.query, 't=2');
    expect(client.loads.last.start, const Duration(minutes: 30));
    expect(client.loads.last.autoplay, isTrue);
  });

  test('the receiver failing mid-play is a playback error', () async {
    final errors = <Object>[];
    engine.errorStream.listen(errors.add);
    await engine.load(file('https://x'), item: episode);
    await engine.play();
    client.report(CastPlayerState.idle, reason: CastIdleReason.error);
    expect(
      errors.single,
      isA<CastFailure>().having(
        (f) => f.problem,
        'problem',
        CastProblem.receiverFailed,
      ),
    );
  });

  test(
    'a seek leaves the receiver as it was, and volume is the TV\'s',
    () async {
      await engine.load(file('https://x'), item: episode);
      await engine.seek(const Duration(minutes: 2));
      await engine.setVolume(0.2);
      expect(client.seeks, [const Duration(minutes: 2)]);
      expect(client.plays, 0);
    },
  );
}
