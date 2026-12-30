import 'dart:async';

import 'package:jukebox_core/models/audiobook.dart';
import 'package:jukebox_core/services/api_client.dart';
import 'package:jukebox_core/services/cache_store.dart';
import 'package:jukebox_core/services/diagnostic_log.dart';
import 'package:jukebox_core/sync/sync_executor.dart';
import 'package:jukebox_core/sync/sync_ids.dart';
import 'package:jukebox_core/sync/sync_manager.dart';
import 'package:jukebox_core/sync/sync_op.dart';

import 'package:jukebox/player/audiobook_kind.dart';
import 'package:jukebox/player/listening_reporter.dart';
import 'package:jukebox/player/playable.dart';
import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/playback_settings.dart';
import 'package:jukebox/player/player_controller.dart';

/// What the sync queue files a book's saved place under.
const audiobookProgressEntity = SyncEntity('audiobookProgress');

/// One `PUT /audiobooks/{id}/progress`: a place in a book, as a file and a
/// position within it, the way the web app saves and reads it.
class BookProgressSave {
  final int bookId;
  final int fileIndex;
  final int positionMs;

  /// When it was made, in unix seconds.
  final int at;

  const BookProgressSave({
    required this.bookId,
    required this.fileIndex,
    required this.positionMs,
    required this.at,
  });

  Map<String, dynamic> get body => {
    'fileIndex': fileIndex,
    'positionMs': positionMs,
  };

  /// A save says only where the book is, so a later one for the same book
  /// takes the place of one still waiting.
  SyncOp toSyncOp({DateTime? now}) => SyncOp(
    uuid: SyncIds.newOpUuid(),
    entity: audiobookProgressEntity,
    op: SyncOpKind.snapshot,
    entityId: bookId,
    body: body,
    createdAt: (now ?? DateTime.now()).millisecondsSinceEpoch,
  );
}

/// A place in a book as this device last knew it.
class BookPlace {
  final int fileIndex;
  final int positionMs;

  /// When it was noted, in unix seconds.
  final int at;

  const BookPlace({
    required this.fileIndex,
    required this.positionMs,
    required this.at,
  });

  Map<String, dynamic> toJson() => {
    'file': fileIndex,
    'ms': positionMs,
    'at': at,
  };

  static BookPlace? fromJson(Object? json) {
    if (json is! Map) return null;
    final file = json['file'];
    final ms = json['ms'];
    final at = json['at'];
    if (file is! int || ms is! int || at is! int) return null;
    return BookPlace(fileIndex: file, positionMs: ms, at: at);
  }
}

/// The last place this device saved in each book, per account, kept on disk
/// so a book opened offline picks up where it was left.
class BookPositionLog {
  BookPositionLog({required this.cache});

  final CacheStore cache;

  static const _limit = 200;

  String get _key => 'book_positions:${playerAccountKey() ?? ''}';

  Map<String, dynamic> get _entries => cache.getObject(_key) ?? const {};

  BookPlace? operator [](int bookId) => BookPlace.fromJson(_entries['$bookId']);

  void record(BookProgressSave save) {
    final entries = Map<String, dynamic>.of(_entries)..remove('${save.bookId}');
    entries['${save.bookId}'] = BookPlace(
      fileIndex: save.fileIndex,
      positionMs: save.positionMs,
      at: save.at,
    ).toJson();
    while (entries.length > _limit) {
      entries.remove(entries.keys.first);
    }
    cache.set(_key, entries);
  }
}

/// Where saves wait while they can't be sent.
abstract class BookProgressQueue {
  bool get online;

  /// Whether any save is waiting, for [bookId] alone when given.
  bool hasQueued({int? bookId});

  void enqueue(BookProgressSave save);
}

/// [BookProgressQueue] over the app's sync queue, which keeps saves on disk
/// per account and sends them in order once the server answers again.
class SyncManagerBookProgressQueue implements BookProgressQueue {
  const SyncManagerBookProgressQueue();

  SyncManager get _manager => SyncManager.instance;

  @override
  bool get online => _manager.isOnline;

  @override
  bool hasQueued({int? bookId}) =>
      _manager.hasQueued(audiobookProgressEntity, entityId: bookId);

  @override
  void enqueue(BookProgressSave save) => _manager.enqueue(save.toSyncOp());
}

/// `PUT /audiobooks/{id}/progress`.
Future<void> putBookProgress(int bookId, Map<String, dynamic> body) =>
    ApiClient.instance.put<Object?, void>(
      '/audiobooks/$bookId/progress',
      body: body,
      fromJson: (_) {},
    );

/// Lets the sync queue deliver saved places in books. Registered before the
/// queue first flushes, or a save queued by an earlier run would find no
/// handler and be dropped.
void registerAudiobookProgressSync() {
  SyncManager.instance.registerHandler(audiobookProgressEntity, (op) async {
    final bookId = op.entityId;
    if (bookId != null) await putBookProgress(bookId, op.body);
    return SyncResult.empty;
  });
}

/// Sends saves one at a time, in the order they were made.
///
/// A save goes straight to the server while it answers and nothing is
/// waiting; otherwise, and whenever sending fails short of the server
/// refusing it, it joins [queue] behind the others so the order holds.
///
/// The queue keeps only the latest of a book's waiting saves, but the server
/// marks chapters listened from the step between one save and the next. So
/// when a save takes the place of one still waiting, [onStepUnseen] hears of
/// the step the server will never get, to mark what it played through.
class BookProgressSender {
  BookProgressSender({
    BookProgressQueue queue = const SyncManagerBookProgressQueue(),
    Future<void> Function(int bookId, Map<String, dynamic> body)? put,
    this.onStepUnseen,
  }) : _queue = queue,
       _put = put ?? putBookProgress;

  final BookProgressQueue _queue;
  final Future<void> Function(int bookId, Map<String, dynamic> body) _put;
  final void Function(BookProgressSave from, BookProgressSave to)? onStepUnseen;
  Future<void> _tail = Future.value();

  /// Each book's last save, sent or queued.
  final Map<int, BookProgressSave> _last = {};

  /// Whether saves for [bookId] are still waiting to be sent.
  bool hasUnsent(int bookId) => _queue.hasQueued(bookId: bookId);

  /// Sends [save], or queues it at once when [defer] — for a process about
  /// to end, which can't wait on a request. Answers whether it reached the
  /// server now.
  Future<bool> send(BookProgressSave save, {bool defer = false}) {
    final sent = _tail.then((_) => _deliver(save, defer: defer));
    _tail = sent.then<void>((_) {}, onError: (_) {});
    return sent;
  }

  Future<bool> _deliver(BookProgressSave save, {required bool defer}) async {
    final previous = _last[save.bookId];
    _last[save.bookId] = save;
    if (defer || !_queue.online || _queue.hasQueued()) {
      _enqueue(save, previous);
      return false;
    }
    try {
      await _put(save.bookId, save.body);
      return true;
    } on ApiException catch (e) {
      final status = e.statusCode;
      if (status == 0 ||
          status >= 500 ||
          status == 401 ||
          e is ServerRedirectException) {
        _enqueue(save, previous);
        return false;
      }
      DiagnosticLog.instance.warning(
        'player',
        'Place in book ${save.bookId} refused ($status)',
      );
      return false;
    } catch (e) {
      DiagnosticLog.instance.warning(
        'player',
        'Place in book ${save.bookId} not saved: $e',
      );
      return false;
    }
  }

  void _enqueue(BookProgressSave save, BookProgressSave? previous) {
    final replaces = _queue.hasQueued(bookId: save.bookId);
    _queue.enqueue(save);
    if (replaces && previous != null) onStepUnseen?.call(previous, save);
  }
}

/// Saves the listener's place in audiobooks as the web player does: every
/// [interval] while a book plays, and whenever it pauses, seeks, ends, gives
/// way to another item, or the app goes to the background or ends. A chapter
/// played on its own saves to its book.
class BookProgressReporter implements PlaybackReporter {
  BookProgressReporter({
    required PlayerController player,
    required BookProgressSender sender,
    required BookPositionLog log,
    this.interval = const Duration(seconds: 15),
    this.onDelivered,
    DateTime Function()? now,
    PeriodicTimerFactory? every,
  }) : _player = player,
       _sender = sender,
       _log = log,
       _now = now ?? DateTime.now,
       _every = every ?? Timer.periodic;

  final PlayerController _player;
  final BookProgressSender _sender;
  final BookPositionLog _log;
  final DateTime Function() _now;
  final PeriodicTimerFactory _every;
  final Duration interval;

  /// A save made on a pause or at the end that the server took at once, so
  /// the book's listened chapters can be read again.
  final void Function(int bookId)? onDelivered;

  Timer? _ticker;

  /// The item playing since it last started, until it stops.
  Playable? _active;

  @override
  void onEvent(PlayerEvent event) {
    switch (event.kind) {
      case PlayerEventKind.started:
        _active = event.item;
        _ticker?.cancel();
        _ticker = _every(interval, (_) => _tick());
      case PlayerEventKind.paused:
        if (_active?.key == event.item.key) _stop();
        _save(event.item, event.file, event.filePosition, settled: true);
      case PlayerEventKind.seeked:
        _save(event.item, event.file, event.filePosition);
      case PlayerEventKind.completed:
        _stop();
        _save(event.item, event.file, event.filePosition, settled: true);
    }
  }

  void _stop() {
    _active = null;
    _ticker?.cancel();
    _ticker = null;
  }

  bool get _playingActive {
    final item = _active;
    return item != null &&
        _player.isPlaying &&
        !_player.isLoading &&
        _player.current?.key == item.key;
  }

  void _tick() {
    if (!_playingActive) return;
    _saveHere(_active!);
  }

  /// The app went to the background: a book playing saves its place, in
  /// case the system ends the process without warning.
  void onAppBackground() {
    if (!_playingActive) return;
    _saveHere(_active!);
  }

  /// The process is ending: a book still playing saves its place, queued
  /// rather than sent since nothing can wait on a request now.
  @override
  void onAppExit() {
    final item = _active;
    if (item == null) return;
    _stop();
    if (_player.current?.key != item.key) return;
    _saveHere(item, defer: true);
  }

  void _saveHere(Playable item, {bool defer = false}) {
    final line = _player.timeline ?? PlayableTimeline(item);
    final (file, within) = line.locate(_player.position.value);
    _save(item, file, line.filePosition(file, within), defer: defer);
  }

  void _save(
    Playable item,
    int file,
    Duration filePosition, {
    bool settled = false,
    bool defer = false,
  }) {
    if (file < 0 || file >= item.files.length) return;
    final ref = parseBookFileRef(item.files[file].ref);
    if (ref == null) return;
    final save = BookProgressSave(
      bookId: ref.bookId,
      fileIndex: ref.fileIndex,
      positionMs: filePosition.isNegative ? 0 : filePosition.inMilliseconds,
      at: _now().millisecondsSinceEpoch ~/ 1000,
    );
    _log.record(save);
    unawaited(
      _sender.send(save, defer: defer).then((sent) {
        if (sent && settled) onDelivered?.call(save.bookId);
      }),
    );
  }

  void dispose() => _stop();
}

/// Where in [item] the place [fileIndex] + [positionMs] lies, measured from
/// the item's start; the start again for a place at the book's end, so a
/// finished book is listened to again rather than at its last seconds.
Duration bookStartPosition(
  Playable item, {
  required int fileIndex,
  required int positionMs,
}) {
  final whole = bookPositionIn(
    item,
    fileIndex: fileIndex,
    positionMs: positionMs,
  );
  if (whole == null) return Duration.zero;
  final total = PlayableTimeline(item).total;
  if (total != null &&
      whole >= total - const Duration(milliseconds: kBookFinishedWithinMs)) {
    return Duration.zero;
  }
  return whole;
}

/// Where in [clip], a chapter on its own, the place [fileIndex] +
/// [positionMs] lies; null for a place outside it or in its last seconds,
/// where the chapter would only end at once.
Duration? chapterStartPosition(
  Playable clip, {
  required int fileIndex,
  required int positionMs,
}) {
  if (clip.files.length != 1) return null;
  final file = clip.files.single;
  if (parseBookFileRef(file.ref)?.fileIndex != fileIndex) return null;
  final at = Duration(milliseconds: positionMs);
  final end = file.end ?? file.duration;
  if (at < file.start) return null;
  if (end != null &&
      at >= end - const Duration(milliseconds: kBookFinishedWithinMs)) {
    return null;
  }
  return at - file.start;
}

/// Asks the server where a book starts, and falls back on what this device
/// knows when the server can't say in time or is behind. A chapter played on
/// its own starts at the book's place when that lies inside it, and
/// otherwise where the player kept it.
class BookStartResolver {
  BookStartResolver({
    required this.log,
    required this.hasUnsent,
    required Future<AudiobookDetails> Function(int bookId) fetch,
    AudiobookProgress? Function(int bookId)? cached,
    this.timeout = const Duration(seconds: 4),
  }) : _fetch = fetch,
       _cached = cached ?? ((_) => null);

  final BookPositionLog log;

  /// Whether saves for a book are still waiting to be sent. The server is
  /// then behind this device and is not asked.
  final bool Function(int bookId) hasUnsent;
  final Future<AudiobookDetails> Function(int bookId) _fetch;

  /// The place in a book as the server last gave it, kept on this device.
  final AudiobookProgress? Function(int bookId) _cached;
  final Duration timeout;

  Future<Duration> call(Playable item, Duration saved) async {
    final bookId = bookIdOf(item);
    if (bookId == null) return saved;
    final clip = isChapterClip(item);
    Duration startAt(int fileIndex, int positionMs) => clip
        ? chapterStartPosition(
                item,
                fileIndex: fileIndex,
                positionMs: positionMs,
              ) ??
              saved
        : bookStartPosition(
            item,
            fileIndex: fileIndex,
            positionMs: positionMs,
          );
    if (!hasUnsent(bookId)) {
      try {
        final details = await _fetch(bookId).timeout(timeout);
        final progress = details.progress;
        if (progress == null) return clip ? saved : Duration.zero;
        return startAt(progress.fileIndex, progress.positionMs);
      } catch (e) {
        DiagnosticLog.instance.info(
          'player',
          'Start of book $bookId from this device: $e',
        );
      }
    }
    final place = _newestKnown(bookId);
    if (place == null) return saved;
    return startAt(place.fileIndex, place.positionMs);
  }

  BookPlace? _newestKnown(int bookId) {
    final logged = log[bookId];
    final listed = _cached(bookId);
    if (listed == null) return logged;
    if (logged != null && logged.at >= listed.updated) return logged;
    return BookPlace(
      fileIndex: listed.fileIndex,
      positionMs: listed.positionMs,
      at: listed.updated,
    );
  }
}

/// The speed each book plays at, per account, kept on this device. A
/// chapter played on its own plays at its book's.
class BookSpeeds implements SpeedMemory {
  BookSpeeds({required this.cache});

  final CacheStore cache;

  String get _key => 'book_speeds:${playerAccountKey() ?? ''}';

  @override
  double? speedOf(Playable item) {
    final id = bookIdOf(item);
    if (id == null) return null;
    final speed = cache.getObject(_key)?['$id'];
    return speed is num ? speed.toDouble() : null;
  }

  @override
  void remember(Playable item, double speed) {
    final id = bookIdOf(item);
    if (id == null) return;
    cache.set(_key, {...?cache.getObject(_key), '$id': speed});
  }
}
