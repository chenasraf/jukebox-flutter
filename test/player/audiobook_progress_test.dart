import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:jukebox/player/audiobook_kind.dart';
import 'package:jukebox/player/audiobook_progress.dart';
import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox_core/models/audiobook.dart';
import 'package:jukebox_core/services/api_client.dart';
import 'package:jukebox_core/sync/sync_op.dart';
import 'package:jukebox_core/sync/sync_queue.dart';

import '../helpers/fake_audio_engine.dart';
import '../helpers/fake_listening.dart';

const minute = Duration(minutes: 1);

/// Book 4: two files of 30 and 20 minutes, a chapter each half of the first
/// and one for the second.
final details = AudiobookDetails(
  book: const Audiobook(id: 4, title: 'Book', duration: 3000),
  files: const [
    AudiobookFile(index: 0, name: 'a.mp3'),
    AudiobookFile(index: 1, name: 'b.mp3'),
  ],
  chapters: const [
    AudiobookChapter(
      position: 0,
      title: 'One',
      fileIndex: 0,
      startMs: 0,
      durationMs: 900000,
    ),
    AudiobookChapter(
      position: 1,
      title: 'Two',
      fileIndex: 0,
      startMs: 900000,
      durationMs: 900000,
    ),
    AudiobookChapter(
      position: 2,
      title: 'Three',
      fileIndex: 1,
      startMs: 0,
      durationMs: 1200000,
    ),
  ],
);

/// A [BookProgressQueue] held in memory, online or not as a test sets it.
class FakeBookQueue implements BookProgressQueue {
  @override
  bool online = true;

  final queued = <BookProgressSave>[];

  @override
  bool hasQueued({int? bookId}) =>
      queued.any((s) => bookId == null || s.bookId == bookId);

  @override
  void enqueue(BookProgressSave save) => queued.add(save);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeAudioEngine engine;
  late PlayerController player;
  late FakeBookQueue queue;
  late List<String> puts;
  late List<ManualTimer> timers;
  late List<Duration> periods;
  late List<int> delivered;
  late BookProgressReporter reporter;
  late PlaybackReporting reporting;
  late BookPositionLog log;
  Object? failPut;
  var clock = DateTime.utc(2026, 12, 30, 12);

  setUp(() {
    engine = FakeAudioEngine()..loadedDuration = null;
    queue = FakeBookQueue();
    puts = [];
    timers = [];
    periods = [];
    delivered = [];
    failPut = null;
    final cache = MemoryCacheStore();
    log = BookPositionLog(cache: cache);
    final kind = AudiobookKind(
      stream: (b, f) => (uri: Uri.parse('https://x/$b/$f'), headers: {}),
    );
    player = PlayerController(
      engine: engine,
      cache: cache,
      kinds: PlayableKinds([kind]),
      now: () => clock,
    );
    reporter = BookProgressReporter(
      player: player,
      sender: BookProgressSender(
        queue: queue,
        put: (id, body) async {
          final failure = failPut;
          if (failure != null) throw failure;
          puts.add("$id:${body['fileIndex']}:${body['positionMs']}");
        },
      ),
      log: log,
      onDelivered: delivered.add,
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

  final book = bookPlayable(details);

  /// A save as `bookId:fileIndex:positionMs`.
  String saved(int file, Duration at) => '4:$file:${at.inMilliseconds}';

  group('saving the place in a book', () {
    test('every 15 seconds while it plays, as a file and a position', () async {
      await player.playItem(book);
      await pumpEventQueue();
      expect(periods, [const Duration(seconds: 15)]);
      expect(puts, isEmpty);

      // A minute into the second file, 31 minutes into the book.
      engine.emitPosition(minute, index: 1);
      timers.single.fire();
      await pumpEventQueue();
      expect(puts, [saved(1, minute)]);
      expect(log[4]?.fileIndex, 1);
      expect(log[4]?.positionMs, minute.inMilliseconds);

      await player.pause();
      engine.emitPosition(minute * 2, index: 1);
      timers.single.fire();
      await pumpEventQueue();
      expect(puts.length, 2, reason: 'saved on pause, then no more ticks');
      expect(puts.last, saved(1, minute));
      expect(delivered, [4]);
    });

    test('on a seek and a chapter jump', () async {
      await player.playItem(book);
      await player.seek(minute * 10);
      await player.next();
      await pumpEventQueue();
      expect(puts, [saved(0, minute * 10), saved(0, minute * 15)]);
      expect(delivered, isEmpty, reason: 'only a pause rereads the book');
    });

    test('when another item takes its place', () async {
      await player.playItem(book);
      await player.seek(minute * 35);
      await pumpEventQueue();
      puts.clear();
      await player.playItem(chapterPlayable(details, 0));
      await pumpEventQueue();
      expect(puts.first, saved(1, minute * 5));
    });

    test('on going to the background and on exit, while playing', () async {
      await player.playItem(book);
      await pumpEventQueue();
      engine.emitPosition(minute * 3);
      reporter.onAppBackground();
      await pumpEventQueue();
      expect(puts, [saved(0, minute * 3)]);

      reporter.onAppExit();
      await pumpEventQueue();
      expect(puts.length, 1);
      expect(queue.queued.single.positionMs, (minute * 3).inMilliseconds);

      reporter.onAppBackground();
      await pumpEventQueue();
      expect(puts.length, 1, reason: 'nothing playing any more');
    });

    test('at the end of the book', () async {
      await player.playItem(book);
      var at = minute * 19;
      while (at < minute * 20) {
        at += const Duration(milliseconds: 250);
        clock = clock.add(const Duration(milliseconds: 250));
        engine.emitPosition(at, index: 1);
      }
      engine.finish();
      await pumpEventQueue();
      expect(puts.last, saved(1, minute * 20));
    });

    test('a chapter played on its own saves to its book', () async {
      final clip = chapterPlayable(details, 1);
      await player.playItem(clip);
      engine.emitPosition(minute * 4);
      await player.pause();
      await pumpEventQueue();
      // Four minutes into the chapter, which starts 15 minutes into file 0.
      expect(puts.single, saved(0, minute * 19));
      expect(delivered, [4]);
    });
  });

  group('offline', () {
    test('saves queue in order behind anything waiting', () async {
      queue.online = false;
      await player.playItem(book);
      await player.seek(minute * 5);
      await player.seek(minute * 6);
      await pumpEventQueue();
      expect(puts, isEmpty);
      expect(queue.queued.map((s) => s.positionMs), [
        (minute * 5).inMilliseconds,
        (minute * 6).inMilliseconds,
      ]);

      queue.online = true;
      await player.seek(minute * 7);
      await pumpEventQueue();
      expect(puts, isEmpty, reason: 'behind the queued ones');
      expect(queue.queued.length, 3);
    });

    test('a save the server could not take waits in the queue', () async {
      failPut = ApiException(0, 'offline');
      await player.playItem(book);
      await player.seek(minute * 5);
      await pumpEventQueue();
      expect(queue.queued.single.positionMs, (minute * 5).inMilliseconds);

      failPut = ApiException(404, 'gone');
      queue.queued.clear();
      await player.seek(minute * 6);
      await pumpEventQueue();
      expect(queue.queued, isEmpty, reason: 'refused, not retried');
    });

    test('queued saves come down to the latest per book', () {
      final ops = SyncQueue(MemoryCacheStore());
      for (final (book, ms) in [(4, 1000), (5, 7000), (4, 2000), (4, 3000)]) {
        ops.enqueue(
          BookProgressSave(
            bookId: book,
            fileIndex: 1,
            positionMs: ms,
            at: 0,
          ).toSyncOp(),
        );
      }
      final left = ops.all();
      expect(left.every((o) => o.op == SyncOpKind.snapshot), isTrue);
      expect(left.every((o) => o.entity == audiobookProgressEntity), isTrue);
      expect(
        [for (final o in left) (o.entityId, o.body['positionMs'])],
        [(5, 7000), (4, 3000)],
      );
      expect(left.last.body, {'fileIndex': 1, 'positionMs': 3000});
    });
  });

  test('a played-out sender still keeps order across saves', () async {
    final order = <int>[];
    final gate = Completer<void>();
    final sender = BookProgressSender(
      queue: FakeBookQueue(),
      put: (id, body) async {
        if (order.isEmpty) await gate.future;
        order.add(body['positionMs'] as int);
      },
    );
    final first = sender.send(
      const BookProgressSave(bookId: 1, fileIndex: 0, positionMs: 1, at: 0),
    );
    final second = sender.send(
      const BookProgressSave(bookId: 1, fileIndex: 0, positionMs: 2, at: 0),
    );
    gate.complete();
    expect(await first, isTrue);
    expect(await second, isTrue);
    expect(order, [1, 2]);
  });

  test(
    'a save taking the place of one waiting tells of the step lost',
    () async {
      final queue = FakeBookQueue();
      final steps = <String>[];
      final sender = BookProgressSender(
        queue: queue,
        put: (id, body) async {},
        onStepUnseen: (from, to) =>
            steps.add('${from.positionMs}->${to.positionMs}'),
      );
      BookProgressSave save(int ms, {int book = 1}) =>
          BookProgressSave(bookId: book, fileIndex: 0, positionMs: ms, at: 0);

      // Sent while online: the server sees each step itself.
      await sender.send(save(1));
      await sender.send(save(2));
      queue.online = false;
      // The first queued follows one the server has.
      await sender.send(save(3));
      expect(steps, isEmpty);
      // These take the place of the one waiting.
      await sender.send(save(4));
      await sender.send(save(5));
      // Another book's first save waits behind them but replaces nothing.
      await sender.send(save(9, book: 2));
      expect(steps, ['3->4', '4->5']);
    },
  );
}
