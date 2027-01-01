import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:jukebox/downloads/stream_links.dart';
import 'package:jukebox/player/audiobook_kind.dart';
import 'package:jukebox/player/audiobook_progress.dart';
import 'package:jukebox/player/playable.dart';
import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/playback_settings.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/podcast_kind.dart';
import 'package:jukebox_core/models/audiobook.dart';
import 'package:jukebox_core/models/podcast.dart';

import '../helpers/fake_audio_engine.dart';

const minute = Duration(minutes: 1);

/// Book 9: two files, the first holding two chapters (20 and 10 minutes,
/// the second untitled), the second one chapter of 25 minutes. The book's
/// length is in seconds; chapter and progress positions in milliseconds.
AudiobookDetails details({AudiobookProgress? progress}) => AudiobookDetails(
  book: const Audiobook(
    id: 9,
    title: 'The Book',
    author: 'An Author',
    duration: 3300,
    hasCover: true,
  ),
  files: const [
    AudiobookFile(index: 0, name: 'a.mp3'),
    AudiobookFile(index: 1, name: 'b.mp3'),
  ],
  chapters: const [
    AudiobookChapter(
      position: 0,
      title: 'Opening',
      fileIndex: 0,
      startMs: 0,
      durationMs: 1200000,
    ),
    AudiobookChapter(
      position: 1,
      fileIndex: 0,
      startMs: 1200000,
      durationMs: 600000,
    ),
    AudiobookChapter(
      position: 2,
      title: 'Ending',
      fileIndex: 1,
      startMs: 0,
      durationMs: 1500000,
    ),
  ],
  progress: progress,
);

AudiobookProgress at(int fileIndex, int positionMs, {int updated = 100}) =>
    AudiobookProgress(
      fileIndex: fileIndex,
      positionMs: positionMs,
      bookPositionMs: 0,
      updated: updated,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('a book as one item', () {
    test('has every file in order, with lengths from its chapters', () {
      final item = bookPlayable(details(), cover: 'https://x/cover');
      expect(item.kind, PlayableKind.audiobook);
      expect(item.id, '9');
      expect(item.title, 'The Book');
      expect(item.subtitle, 'An Author');
      expect(item.cover, 'https://x/cover');
      expect(item.duration, minute * 55);
      expect(item.files.map((f) => f.ref), ['9:0', '9:1']);
      expect(item.files.map((f) => f.duration), [minute * 30, minute * 25]);
      expect(item.files.every((f) => !f.clipped), isTrue);
    });

    test('places its chapters in their files, untitled ones numbered', () {
      final item = bookPlayable(details());
      expect(item.chapters.map((c) => c.title), [
        'Opening',
        'Chapter 2',
        'Ending',
      ]);
      expect(item.chapters.map((c) => c.fileIndex), [0, 0, 1]);
      expect(item.chapters.map((c) => c.start), [
        Duration.zero,
        minute * 20,
        Duration.zero,
      ]);
      expect(item.chapters.map((c) => c.end), [
        minute * 20,
        minute * 30,
        minute * 25,
      ]);
      final line = PlayableTimeline(item);
      expect(line.total, minute * 55);
      expect(line.chapterStart(2), minute * 30);
      expect(line.chapterEnd(1), minute * 30);
    });

    test('one chapter on its own is the stretch of its file', () {
      final clip = chapterPlayable(details(), 1);
      expect(clip.id, '9/1');
      expect(isChapterClip(clip), isTrue);
      expect(bookIdOf(clip), 9);
      expect(clip.title, 'Chapter 2');
      expect(clip.subtitle, 'The Book · An Author');
      expect(clip.duration, minute * 10);
      final file = clip.files.single;
      expect(file.ref, '9:0');
      expect(file.start, minute * 20);
      expect(file.end, minute * 30);
      expect(clip.chapters, isEmpty);
      expect(PlayableTimeline(clip).total, minute * 10);

      final whole = bookPlayable(details());
      expect(isChapterClip(whole), isFalse);
      expect(bookIdOf(whole), 9);
    });

    test('survives being saved with the queue', () {
      final kinds = PlayableKinds([AudiobookKind()]);
      final saved = bookPlayable(details()).toJson();
      final back = kinds.decode(saved)!;
      expect(back.key, 'audiobook:9');
      expect(back.files.map((f) => f.ref), ['9:0', '9:1']);
      expect(back.chapters.length, 3);
    });
  });

  group('the audiobook kind', () {
    test('streams each file by its book and index', () {
      final asked = <(int, int)>[];
      final kind = AudiobookKind(
        stream: (book, file) {
          asked.add((book, file));
          return (
            uri: Uri.parse('https://cloud.example/books/$book/$file'),
            headers: const {'Authorization': 'Basic abc'},
          );
        },
      );
      final item = bookPlayable(details());
      final source = kind.locate(item, 1);
      expect(source.uri.toString(), 'https://cloud.example/books/9/1');
      expect(source.headers['Authorization'], 'Basic abc');
      kind.locate(chapterPlayable(details(), 2), 0);
      expect(asked, [(9, 1), (9, 1)]);
    });

    test('plays each downloaded file from this device, with no sign-in, the '
        'rest from the server', () {
      final kept = File('/downloads/book-9-0.mp3');
      final kind = AudiobookKind(
        stream: (book, file) => (
          uri: Uri.parse('https://cloud.example/books/$book/$file'),
          headers: const {'Authorization': 'Basic abc'},
        ),
        downloaded: (book, file) => book == 9 && file == 0 ? kept : null,
      );
      final book = bookPlayable(details());
      final first = kind.locate(book, 0);
      expect(first.uri, kept.uri);
      expect(first.headers, isEmpty);
      expect(
        kind.locate(book, 1).uri.toString(),
        'https://cloud.example/books/9/1',
      );

      // A chapter on its own plays from the same file of the book.
      final clip = kind.locate(chapterPlayable(details(), 1), 0);
      expect(clip.uri, kept.uri);
      expect(clip.headers, isEmpty);
      expect(
        kind.locate(chapterPlayable(details(), 2), 0).uri.toString(),
        'https://cloud.example/books/9/1',
      );
      expect(kind.downloadable(book), isTrue);
    });

    test('signs a file as the audiobook kind, by bookId:fileIndex', () async {
      final signed = <(String, String)>[];
      final kind = AudiobookKind(
        sign: (kind, item) async {
          signed.add((kind, item));
          return SignedLink(
            Uri.parse('https://cloud.example/s/$item'),
            DateTime.utc(2027),
          );
        },
      );
      final link = await kind.sign(bookPlayable(details()), 1);
      expect(link.uri.path, '/s/9:1');
      expect(signed, [('audiobook', '9:1')]);
    });

    test('skips by the server\'s audiobook intervals', () {
      final kind = AudiobookKind();
      final settings = SkipSettings.fromSettings({
        'podcast_skip_back': 10,
        'audiobook_skip_back': 30,
        'audiobook_skip_forward': 60,
      });
      expect(kind.skips(settings), const SkipIntervals(back: 30, forward: 60));
      expect(
        kind.skips(SkipSettings.fromSettings(const {})),
        const SkipIntervals(back: 15, forward: 30),
      );
    });

    test('a start asked for wins once, then the resolver decides', () async {
      final kind = AudiobookKind(startFrom: (item, saved) async => minute * 7);
      final item = bookPlayable(details());
      kind.requestStart(item, minute * 30);
      expect(await kind.startAt!(item, Duration.zero), minute * 30);
      expect(await kind.startAt!(item, Duration.zero), minute * 7);
    });

    test('a downloaded book plays from this device across its files, the '
        'server never asked', () async {
      final engine = FakeAudioEngine();
      final player = PlayerController(
        engine: engine,
        cache: MemoryCacheStore(),
        kinds: PlayableKinds([
          AudiobookKind(
            stream: (book, file) =>
                throw StateError('Streamed $book:$file with no connection'),
            downloaded: (book, file) => File('/downloads/book-$book-$file.mp3'),
            startFrom: (item, saved) async =>
                bookStartPosition(item, fileIndex: 1, positionMs: 60000),
          ),
        ]),
      );
      addTearDown(player.dispose);

      await player.playItem(bookPlayable(details()));
      final load = engine.loads.single;
      expect(load.sources.map((s) => s.uri.path), [
        '/downloads/book-9-0.mp3',
        '/downloads/book-9-1.mp3',
      ]);
      expect(load.sources.every((s) => s.headers.isEmpty), isTrue);
      expect(load.index, 1);
      expect(load.start, minute);
    });
  });

  group('where a book starts', () {
    late BookPositionLog log;
    late Set<int> unsent;
    late AudiobookDetails Function() server;
    late int fetches;
    AudiobookProgress? cached;

    BookStartResolver resolver() => BookStartResolver(
      log: log,
      hasUnsent: unsent.contains,
      fetch: (id) async {
        fetches++;
        return server();
      },
      cached: (_) => cached,
    );

    setUp(() {
      log = BookPositionLog(cache: MemoryCacheStore());
      unsent = {};
      fetches = 0;
      cached = null;
      server = () => details(progress: at(1, 600000));
    });

    final item = bookPlayable(details());

    test('at the server\'s place, from the file and the position in it', () {
      return resolver()(item, Duration.zero).then((start) {
        expect(start, minute * 40);
        expect(fetches, 1);
      });
    });

    test('from the top for a book finished or never started', () async {
      server = () => details(progress: at(1, 1500000 - 10000));
      expect(await resolver()(item, minute * 3), Duration.zero);
      server = () => details();
      expect(await resolver()(item, minute * 3), Duration.zero);
    });

    test('offline, from the last place this device saved', () async {
      server = () => throw const SocketishException();
      log.record(
        const BookProgressSave(
          bookId: 9,
          fileIndex: 0,
          positionMs: 1500000,
          at: 200,
        ),
      );
      expect(await resolver()(item, Duration.zero), minute * 25);
    });

    test('without asking a server that is behind this device', () async {
      unsent.add(9);
      log.record(
        const BookProgressSave(bookId: 9, fileIndex: 1, positionMs: 0, at: 1),
      );
      expect(await resolver()(item, Duration.zero), minute * 30);
      expect(fetches, 0);
    });

    test('offline, the newer of the saved and the last read place', () async {
      server = () => throw const SocketishException();
      cached = at(1, 300000, updated: 500);
      log.record(
        const BookProgressSave(bookId: 9, fileIndex: 0, positionMs: 0, at: 50),
      );
      expect(await resolver()(item, Duration.zero), minute * 35);
    });

    test('offline with nothing known, where the player kept it', () async {
      server = () => throw const SocketishException();
      expect(await resolver()(item, minute * 12), minute * 12);
    });

    test(
      'a chapter on its own starts at the book\'s place inside it',
      () async {
        server = () => details(progress: at(0, 1500000));
        final clip = chapterPlayable(details(), 1);
        expect(await resolver()(clip, Duration.zero), minute * 5);
      },
    );

    test('a chapter on its own the book\'s place is not in starts where the '
        'player kept it', () async {
      final clip = chapterPlayable(details(), 1);
      expect(await resolver()(clip, minute * 2), minute * 2);
      server = () => details(progress: at(0, 1800000 - 10000));
      expect(await resolver()(clip, Duration.zero), Duration.zero);
      server = () => details();
      expect(await resolver()(clip, minute * 2), minute * 2);
    });

    test('offline, a chapter on its own starts at the last place this device '
        'saved inside it', () async {
      server = () => throw const SocketishException();
      log.record(
        const BookProgressSave(
          bookId: 9,
          fileIndex: 1,
          positionMs: 60000,
          at: 200,
        ),
      );
      final clip = chapterPlayable(details(), 2);
      expect(await resolver()(clip, Duration.zero), minute);
    });

    test('Listen again starts a finished book at its top', () async {
      server = () => details(progress: at(1, 1500000));
      final kind = AudiobookKind(startFrom: resolver().call);
      kind.requestStart(item, Duration.zero);
      expect(await kind.startAt!(item, minute * 54), Duration.zero);
      expect(fetches, 0);
    });
  });

  group('speed per book', () {
    late FakeAudioEngine engine;
    late PlayerController player;

    setUp(() {
      engine = FakeAudioEngine()..loadedDuration = null;
      final cache = MemoryCacheStore();
      player = PlayerController(
        engine: engine,
        cache: cache,
        kinds: PlayableKinds([
          PodcastKind(
            stream: (e) => (uri: Uri.parse('https://x/${e.id}'), headers: {}),
          ),
          AudiobookKind(
            stream: (b, f) => (uri: Uri.parse('https://x/$b/$f'), headers: {}),
            speeds: BookSpeeds(cache: cache),
          ),
        ]),
      );
    });

    tearDown(() => player.dispose());

    const episode = PodcastEpisode(id: 1, title: 'Episode', duration: 600);

    test('is kept for the book, apart from everything else', () async {
      final book = bookPlayable(details());
      await player.playItem(book);
      await player.setSpeed(1.5);
      expect(engine.speeds.last, 1.5);

      await player.playEpisode(episode);
      expect(player.speed, 1);
      expect(engine.speeds.last, 1);
      await player.setSpeed(1.25);

      await player.playItem(book);
      expect(player.speed, 1.5);
      expect(engine.speeds.last, 1.5);

      // A chapter of the book on its own plays at the book's speed.
      await player.playItem(chapterPlayable(details(), 2));
      expect(engine.speeds.last, 1.5);

      await player.playEpisode(episode);
      expect(engine.speeds.last, 1.25);
    });
  });
}

class SocketishException implements Exception {
  const SocketishException();
}
