import 'package:flutter_test/flutter_test.dart';

import 'package:jukebox/player/playable.dart';
import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/podcast_kind.dart';
import 'package:jukebox/player/sleep_timer.dart';
import 'package:jukebox_core/models/podcast.dart';

import '../helpers/fake_audio_engine.dart';
import '../helpers/test_playables.dart';

PodcastEpisode ep(int id) => PodcastEpisode(
  id: id,
  title: 'Episode $id',
  podcastTitle: 'Show',
  duration: 3600,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeAudioEngine engine;
  late PlayerController player;
  late TestBookKind books;
  var clock = DateTime.utc(2026, 12, 29, 12);

  PlayerController build(FakeAudioEngine engine) => PlayerController(
    engine: engine,
    cache: MemoryCacheStore(),
    kinds: PlayableKinds([
      PodcastKind(
        stream: (e) => (uri: Uri.parse('https://x/${e.id}'), headers: const {}),
      ),
      books,
    ]),
    sleepFade: Duration.zero,
    now: () => clock,
  );

  setUp(() {
    books = TestBookKind();
    engine = FakeAudioEngine()..loadedDuration = null;
    player = build(engine);
  });

  tearDown(() => player.dispose());

  /// Plays on through [span] from [from] within the file at [file], the
  /// clock keeping up.
  void playFor(Duration span, {required Duration from, int file = 0}) {
    var at = from;
    final end = from + span;
    while (at < end) {
      at += const Duration(milliseconds: 250);
      clock = clock.add(const Duration(milliseconds: 250));
      engine.emitPosition(at, index: file);
    }
  }

  group('a book of several files', () {
    test('opens every file as one item, at the file the start falls in', () {
      return player.playItem(book).then((_) {
        final load = engine.loads.single;
        expect(load.sources.map((s) => s.uri.toString()), [
          'https://cloud.example/book/7:0',
          'https://cloud.example/book/7:1',
        ]);
        expect(load.headers['Authorization'], 'Basic abc');
        expect(load.index, 0);
        expect(player.duration, minute * 50);
        expect(player.chapter?.title, 'One');
      });
    });

    test('plays through its files seamlessly, in whole-item and chapter '
        'positions', () async {
      await player.playItem(book);
      engine.emitPosition(minute * 29 + const Duration(seconds: 59));
      expect(player.position.value, minute * 29 + const Duration(seconds: 59));
      expect(player.chapter?.title, 'Two');
      expect(player.currentFile, 0);

      engine.enterFile(1, length: minute * 20);
      expect(player.position.value, minute * 30);
      expect(player.currentFile, 1);
      expect(player.chapter?.title, 'Two', reason: 'it spans both files');
      expect(player.chapterPosition, minute * 15);
      expect(player.chapterDuration, minute * 20);

      engine.emitPosition(minute * 6);
      expect(player.position.value, minute * 36);
      expect(player.chapterIndex, 2);
      expect(player.chapterPosition, minute);
      expect(player.chapterDuration, minute * 7);
      expect(player.isPlaying, isTrue);
      expect(engine.loads, hasLength(1), reason: 'no reload between files');
    });

    test('seeks across a file boundary', () async {
      await player.playItem(book);
      await player.seek(minute * 40);
      expect(engine.seeks.last, minute * 10);
      expect(engine.seekIndexes.last, 1);
      expect(player.position.value, minute * 40);
      expect(player.chapterIndex, 2);

      await player.seek(minute * 5);
      expect(engine.seeks.last, minute * 5);
      expect(engine.seekIndexes.last, 0);
    });

    test('jumps to a chapter', () async {
      await player.playItem(book);
      await player.seekToChapter(3);
      expect(engine.seeks.last, minute * 12);
      expect(engine.seekIndexes.last, 1);
      expect(player.chapter?.title, 'Four');
    });

    test('a start in the second file opens there', () async {
      books = TestBookKind();
      player.dispose();
      engine = FakeAudioEngine()..loadedDuration = null;
      player = build(engine);
      player.addToQueue(book);
      await player.seek(minute * 33);
      await player.play();
      expect(engine.loads.single.index, 1);
      expect(engine.loads.single.start, minute * 3);
    });

    test('next and previous go by chapter', () async {
      await player.playItem(book);
      player.addToQueue(EpisodePlayable(ep(1)));
      engine.emitPosition(minute * 16);
      expect(player.canGoNext, isTrue);

      await player.next();
      expect(player.position.value, minute * 35);
      expect(engine.seekIndexes.last, 1);

      // A few seconds in, previous goes back to the chapter before.
      engine.emitPosition(minute * 5 + const Duration(seconds: 2), index: 1);
      await player.previous();
      expect(player.position.value, minute * 15);

      // Further in, it restarts the chapter.
      engine.emitPosition(minute * 20, index: 0);
      await player.previous();
      expect(player.position.value, minute * 15);

      await player.seekToChapter(3);
      await player.next();
      expect(
        player.currentEpisode?.id,
        1,
        reason: 'past the last chapter is the next item',
      );
    });

    test('previous in the first seconds of the first chapter goes to the '
        'item before', () async {
      await player.playAll([EpisodePlayable(ep(1)), book], index: 1);
      engine.emitPosition(const Duration(seconds: 1));
      await player.previous();
      expect(player.currentEpisode?.id, 1);
    });

    test('playing out the last file completes and moves on', () async {
      await player.playItem(book);
      player.addToQueue(EpisodePlayable(ep(1)));
      engine.enterFile(1, length: minute * 20);
      playFor(
        const Duration(seconds: 10),
        from: minute * 20 - const Duration(seconds: 10),
        file: 1,
      );
      final events = <PlayerEvent>[];
      player.events.listen(events.add);
      engine.finish();
      await pumpEventQueue();
      expect(events.first.kind, PlayerEventKind.completed);
      expect(events.first.position, minute * 50);
      expect(player.currentEpisode?.id, 1);
    });

    test('events carry the file and where in it, and reach the kind\'s '
        'reporter', () async {
      final reporting = PlaybackReporting(
        events: player.events,
        kinds: player.kinds,
      );
      addTearDown(reporting.dispose);
      await player.playItem(book);
      await player.seek(minute * 37);
      await player.pause();
      await pumpEventQueue();
      expect(books.events.map((e) => e.kind), [
        PlayerEventKind.started,
        PlayerEventKind.seeked,
        PlayerEventKind.paused,
      ]);
      final paused = books.events.last;
      expect(paused.kind, PlayerEventKind.paused);
      expect(paused.item.key, 'audiobook:7');
      expect(paused.position, minute * 37);
      expect(paused.file, 1);
      expect(paused.filePosition, minute * 7);
    });

    test('sleeping at the end of the chapter pauses at its end', () async {
      await player.playItem(book);
      player.sleepAtEndOfChapter();
      expect(player.sleepTimer.mode, SleepMode.endOfChapter);
      playFor(
        const Duration(seconds: 2),
        from: minute * 15 - const Duration(seconds: 1),
      );
      await pumpEventQueue();
      expect(player.isPlaying, isFalse);
      expect(player.position.value, minute * 15);
      expect(player.chapter?.title, 'Two');
      expect(player.sleepTimer.mode, SleepMode.off);
    });

    test('a seek into the next chapter does not count as its end', () async {
      await player.playItem(book);
      player.sleepAtEndOfChapter();
      await player.seek(minute * 16);
      engine.emitPosition(minute * 16);
      expect(player.isPlaying, isTrue);
      expect(player.sleepTimer.mode, SleepMode.endOfChapter);
    });

    test('lengths the book lacks come from the engine', () async {
      const unknown = Playable(
        kind: PlayableKind.audiobook,
        id: '8',
        files: [
          PlayableFile(ref: '8:0'),
          PlayableFile(ref: '8:1'),
        ],
      );
      await player.playItem(unknown);
      expect(player.duration, isNull);
      engine.enterFile(0, length: minute * 10);
      engine.enterFile(1, length: minute * 5);
      expect(player.duration, minute * 15);
      engine.emitPosition(minute);
      expect(player.position.value, minute * 11);
    });
  });

  group('a single chapter', () {
    test(
      'an engine that clips is handed the stretch and counts within it',
      () async {
        await player.playItem(chapterClip);
        player.addToQueue(EpisodePlayable(ep(1)));
        final source = engine.loads.single.sources.single;
        expect(source.start, minute * 10);
        expect(source.end, minute * 15);
        expect(engine.loads.single.start, Duration.zero);
        expect(player.duration, minute * 5);

        playFor(
          const Duration(seconds: 4),
          from: minute * 5 - const Duration(seconds: 4),
        );
        engine.finish();
        await pumpEventQueue();
        expect(player.currentEpisode?.id, 1, reason: 'the queue moves on');
      },
    );

    test('on an engine that plays whole files it ends at its end', () async {
      final whole = FakeAudioEngine(clips: false)..loadedDuration = minute * 30;
      player.dispose();
      engine = whole;
      player = build(whole);
      final events = <PlayerEvent>[];
      player.events.listen(events.add);

      await player.playItem(chapterClip);
      player.addToQueue(EpisodePlayable(ep(1)));
      expect(whole.loads.single.start, minute * 10);
      expect(player.duration, minute * 5);

      whole.emitPosition(minute * 12);
      expect(player.position.value, minute * 2);
      await player.seek(minute * 3);
      expect(whole.seeks.last, minute * 13);

      playFor(
        const Duration(seconds: 5),
        from: minute * 15 - const Duration(seconds: 4),
      );
      await pumpEventQueue();
      expect(events.map((e) => e.kind), contains(PlayerEventKind.completed));
      final completed = events.firstWhere(
        (e) => e.kind == PlayerEventKind.completed,
      );
      expect(completed.position, minute * 5);
      expect(completed.filePosition, minute * 15);
      expect(player.currentEpisode?.id, 1);
      expect(whole.loads.last.uri.toString(), 'https://x/1');
    });

    test('the last item ending holds it at its own start', () async {
      final whole = FakeAudioEngine(clips: false)..loadedDuration = minute * 30;
      player.dispose();
      engine = whole;
      player = build(whole);
      await player.playItem(chapterClip);
      playFor(
        const Duration(seconds: 5),
        from: minute * 15 - const Duration(seconds: 4),
      );
      await pumpEventQueue();
      expect(player.isPlaying, isFalse);
      expect(player.position.value, Duration.zero);
      expect(whole.seeks.last, minute * 10);
    });
  });

  test('skip intervals follow the kind playing', () async {
    final cache = MemoryCacheStore();
    cache.set('settings:', {
      'podcast_skip_back': 10,
      'podcast_skip_forward': 45,
      'audiobook_skip_back': 30,
      'audiobook_skip_forward': 60,
    });
    final skipping = PlayerController(
      engine: FakeAudioEngine(),
      cache: cache,
      kinds: PlayableKinds([PodcastKind(), books]),
    )..restore();
    addTearDown(skipping.dispose);
    expect(skipping.skipIntervals!.forward, 45, reason: 'nothing queued');
    skipping.addToQueue(book);
    expect(skipping.skipIntervals!.back, 30);
    expect(skipping.skipIntervals!.forward, 60);
  });
}
