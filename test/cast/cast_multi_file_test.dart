import 'package:flutter_test/flutter_test.dart';

import 'package:jukebox/cast/cast_client.dart';
import 'package:jukebox/cast/cast_engine.dart';
import 'package:jukebox/downloads/stream_links.dart';
import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/podcast_kind.dart';
import 'package:jukebox_core/models/podcast.dart';

import '../helpers/fake_audio_engine.dart';
import '../helpers/fake_cast.dart';
import '../helpers/test_playables.dart';

/// An item of several files on a receiver: each file goes over on its own
/// signed link, and the player keeps the whole item's position.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeCastClient client;
  late TestBookKind books;
  late PlayerController player;
  late DateTime clock;

  setUp(() {
    client = FakeCastClient()..session(CastConnection.connected);
    books = TestBookKind();
    clock = DateTime.utc(2026, 12, 29, 12);
    final kinds = PlayableKinds([
      PodcastKind(
        stream: (e) =>
            (uri: Uri.parse('file:///downloads/${e.id}'), headers: const {}),
        sign: (e) async => SignedLink(
          Uri.parse('https://cloud.example/s/episode-${e.id}'),
          DateTime.utc(2026, 12, 29, 18),
        ),
      ),
      books,
    ]);
    player = PlayerController(
      engine: CastEngine(client: client, sign: kinds.sign, now: () => clock),
      cache: MemoryCacheStore(),
      kinds: kinds,
      now: () => clock,
    );
  });

  tearDown(() => player.dispose());

  /// The receiver plays on through [span] from [from] in the file it holds.
  void receiverPlays(Duration span, {required Duration from}) {
    var at = from;
    while (at < from + span) {
      at += const Duration(milliseconds: 250);
      clock = clock.add(const Duration(milliseconds: 250));
      client.position(at);
    }
  }

  List<String> loaded() => [
    for (final l in client.loads) l.media.url.toString(),
  ];

  test('loads the file the item is at, on a link of its own', () async {
    await player.playItem(book);
    expect(books.signed, ['7:0']);
    expect(loaded(), ['https://cloud.example/s/7:0?t=1']);
    expect(client.loads.single.media.title, 'The Book');
    expect(client.loads.single.media.subtitle, 'An Author');
    expect(client.loads.single.media.duration, minute * 30);
    expect(player.isPlaying, isTrue);
    expect(player.duration, minute * 50);
  });

  test('the next file follows on a fresh link as each finishes, the '
      'position counting on through the item', () async {
    await player.playItem(book);
    player.queueEpisode(const PodcastEpisode(id: 1, duration: 600));
    receiverPlays(const Duration(seconds: 10), from: minute * 29);
    expect(player.position.value, minute * 29 + const Duration(seconds: 10));

    client.position(minute * 30);
    client.report(CastPlayerState.idle, reason: CastIdleReason.finished);
    await pumpEventQueue();
    expect(loaded(), [
      'https://cloud.example/s/7:0?t=1',
      'https://cloud.example/s/7:1?t=2',
    ]);
    expect(client.loads.last.start, Duration.zero);
    expect(client.loads.last.autoplay, isTrue);
    expect(player.position.value, minute * 30);
    expect(player.isPlaying, isTrue);
    expect(player.currentEpisode, isNull, reason: 'still the book');

    client.position(minute * 6);
    expect(player.position.value, minute * 36);
    expect(player.chapter?.title, 'Three');

    receiverPlays(
      const Duration(seconds: 10),
      from: minute * 20 - const Duration(seconds: 10),
    );
    client.report(CastPlayerState.idle, reason: CastIdleReason.finished);
    await pumpEventQueue();
    expect(player.currentEpisode?.id, 1, reason: 'the book completed');
    expect(loaded().last, 'https://cloud.example/s/episode-1');
  });

  test('a seek into another file hands that file over there', () async {
    await player.playItem(book);
    await player.seek(minute * 41);
    expect(loaded().last, 'https://cloud.example/s/7:1?t=2');
    expect(client.loads.last.start, minute * 11);
    expect(client.loads.last.autoplay, isTrue);
    expect(player.position.value, minute * 41);

    await player.seek(minute * 44);
    expect(client.loads, hasLength(2), reason: 'same file: a plain seek');
    expect(client.seeks.last, minute * 14);
  });

  test('a chapter clip starts at its stretch and ends at its end', () async {
    await player.playItem(chapterClip);
    player.queueEpisode(const PodcastEpisode(id: 1, duration: 600));
    expect(client.loads.single.start, minute * 10);
    client.position(minute * 12);
    expect(player.position.value, minute * 2);
    receiverPlays(
      const Duration(seconds: 5),
      from: minute * 15 - const Duration(seconds: 4),
    );
    await pumpEventQueue();
    expect(player.currentEpisode?.id, 1);
  });
}
