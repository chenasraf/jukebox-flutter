import 'package:flutter_test/flutter_test.dart';

import 'package:jukebox/downloads/stream_links.dart';
import 'package:jukebox/player/listening_reporter.dart';
import 'package:jukebox/player/listening_sync.dart';
import 'package:jukebox/player/listening_report.dart';
import 'package:jukebox/player/playable.dart';
import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/playback_settings.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/podcast_kind.dart';
import 'package:jukebox_core/models/podcast.dart';

import '../helpers/fake_audio_engine.dart';
import '../helpers/fake_listening.dart';
import '../helpers/test_playables.dart';

const episode = PodcastEpisode(
  id: 3,
  guid: 'guid-3',
  title: 'Episode 3',
  duration: 3600,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late TestBookKind books;
  late List<PodcastEpisode> signedEpisodes;
  late PodcastKind podcasts;
  late PlayableKinds kinds;

  setUp(() {
    books = TestBookKind();
    signedEpisodes = [];
    podcasts = PodcastKind(
      stream: (e) => (
        uri: Uri.parse('https://cloud.example/podcast/${e.id}'),
        headers: const {},
      ),
      sign: (e) async {
        signedEpisodes.add(e);
        return SignedLink(
          Uri.parse('https://cloud.example/s/${e.id}'),
          DateTime.utc(2026, 12, 29, 18),
        );
      },
    );
    kinds = PlayableKinds([podcasts, books]);
  });

  test('locates and signs each item by its own kind', () async {
    final podcast = EpisodePlayable(episode);
    expect(
      kinds.locate(podcast, 0).uri.toString(),
      'https://cloud.example/podcast/3',
    );
    expect(
      kinds.locate(book, 1).uri.toString(),
      'https://cloud.example/book/7:1',
    );

    final podcastLink = await kinds.sign(podcast, 0);
    expect(podcastLink.uri.path, '/s/3');
    expect(signedEpisodes.single.id, 3);

    final bookLink = await kinds.sign(book, 1);
    expect(bookLink.uri.path, '/s/7:1');
    expect(books.signed, ['7:1']);
  });

  test('an item of a kind nobody registered cannot be located', () {
    const station = Playable(
      kind: PlayableKind.radio,
      id: 'uuid',
      files: [PlayableFile(ref: 'uuid')],
    );
    expect(() => kinds.locate(station, 0), throwsStateError);
    expect(kinds.downloadable(station), isFalse);
  });

  test('skip intervals come from the settings of the item\'s kind', () {
    const settings = SkipSettings(
      podcast: SkipIntervals(back: 10, forward: 45),
      audiobook: SkipIntervals(back: 30, forward: 60),
    );
    expect(kinds.skips(EpisodePlayable(episode), settings)!.forward, 45);
    expect(kinds.skips(book, settings)!.forward, 60);
    expect(kinds.skips(null, settings)!.back, 10);
  });

  test('episodes can be downloaded; books here cannot', () {
    expect(kinds.downloadable(EpisodePlayable(episode)), isTrue);
    expect(kinds.downloadable(book), isFalse);
  });

  test('the podcast start position is asked about the episode', () async {
    final asked = <(int, Duration)>[];
    podcasts.startFrom = (e, saved) async {
      asked.add((e.id, saved));
      return const Duration(minutes: 2);
    };
    final start = await podcasts.startAt!(
      EpisodePlayable(episode),
      const Duration(seconds: 9),
    );
    expect(asked, [(3, const Duration(seconds: 9))]);
    expect(start, const Duration(minutes: 2));
    expect(books.startAt, isNull);
  });

  test('reports go to the reporter of the item\'s kind only', () async {
    final engine = FakeAudioEngine();
    final player = PlayerController(
      engine: engine,
      cache: MemoryCacheStore(),
      kinds: kinds,
    );
    addTearDown(player.dispose);
    final posted = <Map<String, dynamic>>[];
    final reporter = ListeningReporter(
      player: player,
      sender: ListeningSender(
        queue: FakeListeningQueue(),
        post: (b) async => posted.add(b),
      ),
      log: ListeningLog(cache: MemoryCacheStore()),
      device: () => 'app-test',
      every: (_, tick) => ManualTimer(tick),
    );
    addTearDown(reporter.dispose);
    podcasts.reporter = reporter;
    final reporting = PlaybackReporting(events: player.events, kinds: kinds);
    addTearDown(reporting.dispose);

    await player.playItem(book);
    await player.pause();
    await pumpEventQueue();
    expect(posted, isEmpty, reason: 'a book is not reported as an episode');
    expect(books.events.map((e) => e.kind), [
      PlayerEventKind.started,
      PlayerEventKind.paused,
    ]);

    await player.playEpisode(episode);
    await pumpEventQueue();
    expect([for (final b in posted) b['action']], ['play']);
    expect(posted.single['id'], 3);
    expect(books.events, hasLength(2));
  });

  test('a saved item with no kind is read as an episode', () {
    final item = kinds.decode(episode.toJson());
    expect(item, isA<EpisodePlayable>());
    expect(episodeOf(item)?.guid, 'guid-3');
    expect(kinds.decode({'kind': 'hologram'}), isNull);
    expect(kinds.decode('nonsense'), isNull);
    expect(kinds.decode(book.toJson())?.chapters, hasLength(4));
  });
}
