import 'dart:async';
import 'dart:math' as math;

import 'package:jukebox_core/models/audiobook.dart';
import 'package:jukebox_core/services/api_client.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/services/cache_store.dart';
import 'package:jukebox_core/services/diagnostic_log.dart';
import 'package:jukebox_core/sync/sync_executor.dart';
import 'package:jukebox_core/sync/sync_ids.dart';
import 'package:jukebox_core/sync/sync_manager.dart';
import 'package:jukebox_core/sync/sync_op.dart';

/// What the sync queue files bookmark changes under: by the bookmark's id,
/// with its book as the parent.
const audiobookBookmarkEntity = SyncEntity('audiobookBookmark');

/// What the sync queue files chapters marked listened or not under, by the
/// book's id.
const audiobookListenedEntity = SyncEntity('audiobookListened');

/// Reads the user's audiobooks from the server and keeps the last answers on
/// disk, so the Audiobooks section and each book open at once and offline.
/// Bookmarks and listened marks change here at once and reach the server
/// through the sync queue, in the order they were made.
///
/// Cache entries are keyed by account, as the podcast cache is.
class AudiobookService {
  AudiobookService({
    ApiClient? api,
    CacheStore? cache,
    DateTime Function()? now,
  }) : _api = api ?? ApiClient.instance,
       cache = cache ?? CacheStore('audiobooks_cache.json'),
       _now = now ?? DateTime.now;

  static final AudiobookService instance = AudiobookService();

  final ApiClient _api;
  final CacheStore cache;
  final DateTime Function() _now;

  SyncManager get _sync => SyncManager.instance;

  final _updates = StreamController<AudiobookDetails>.broadcast();
  final _bookmarkUpdates = StreamController<int>.broadcast();

  /// Each book's details as they are read afresh from the server or changed
  /// here, for pages showing the book to follow its place and listened
  /// chapters.
  Stream<AudiobookDetails> get updates => _updates.stream;

  /// The id of each book whose bookmarks changed, read afresh or here.
  Stream<int> get bookmarkUpdates => _bookmarkUpdates.stream;

  StreamSubscription<SyncOpApplied>? _applied;
  StreamSubscription<SyncOpSkipped>? _skipped;

  String? get _account {
    final creds = AuthService.instance.credentials;
    if (creds == null) return null;
    return '${creds.loginName}@${creds.serverUrl}';
  }

  String _key(String kind) => '$kind:${_account ?? ''}';
  String _bookKey(String kind, int bookId) => '${_key(kind)}:$bookId';

  int get _nowSeconds => _now().millisecondsSinceEpoch ~/ 1000;

  List<Audiobook>? cachedBooks() =>
      cache.getList(_key('books'), Audiobook.fromJson);

  /// The copy of a book kept with its download on this device, if it has
  /// one.
  AudiobookDetails? Function(int bookId)? keptDetails;

  /// A book's details as last read, or as kept with its download when they
  /// were never read on this device.
  AudiobookDetails? cachedDetails(int bookId) {
    final json = cache.getObject(_bookKey('book', bookId));
    if (json == null) return keptDetails?.call(bookId);
    return AudiobookDetails.fromJson(json);
  }

  List<AudiobookBookmark>? cachedBookmarks(int bookId) =>
      cache.getList(_bookKey('bookmarks', bookId), AudiobookBookmark.fromJson);

  /// When each book's progress was last saved, in unix seconds, as the list
  /// of books gave it or, from a server whose list doesn't carry it, for the
  /// books whose details have been read.
  Map<int, int> lastListened() {
    final json = cache.getObject(_key('listened'));
    if (json == null) return {};
    return {
      for (final e in json.entries)
        if (int.tryParse(e.key) case final id?)
          if (e.value case final num at) id: at.toInt(),
    };
  }

  bool _listsListeningTimes = false;

  /// Whether the last list of books said when each book in progress was last
  /// listened to. A server that doesn't leaves it to each book's details.
  bool get listsListeningTimes => _listsListeningTimes;

  Future<List<Audiobook>> fetchBooks() async {
    final listed = await _api
        .get<Map<String, dynamic>, List<(Audiobook, bool)>>(
          '/audiobooks',
          fromJson: (data) => [
            for (final b in (data['books'] as List?) ?? const [])
              (
                Audiobook.fromJson(b as Map<String, dynamic>),
                b.containsKey('progressUpdated'),
              ),
          ],
        );
    final books = [for (final (book, _) in listed) book];
    _listsListeningTimes = listed.every((e) => e.$2 || !e.$1.inProgress);
    cache.setList(_key('books'), books, (b) => b.toJson());
    if (_listsListeningTimes) _storeListeningTimes(books);
    return books;
  }

  /// Keeps the later of the list's time and one saved here that may not have
  /// reached the server yet; a book the list says was never started has none.
  void _storeListeningTimes(List<Audiobook> books) {
    final listened = {
      for (final e in lastListened().entries) '${e.key}': e.value,
    };
    for (final b in books) {
      final at = b.progressUpdated;
      if (at == null) {
        listened.remove('${b.id}');
      } else {
        listened['${b.id}'] = math.max(at, listened['${b.id}'] ?? 0);
      }
    }
    cache.set(_key('listened'), listened);
  }

  Future<AudiobookDetails> fetchDetails(int bookId) async {
    final fetched = await _api.get<Map<String, dynamic>, AudiobookDetails>(
      '/audiobooks/$bookId',
      fromJson: AudiobookDetails.fromJson,
    );
    return _storeDetails(_withQueuedMarks(fetched));
  }

  /// A book's bookmarks, in book order.
  Future<List<AudiobookBookmark>> fetchBookmarks(int bookId) async {
    final fetched = await _api
        .get<Map<String, dynamic>, List<AudiobookBookmark>>(
          '/audiobooks/$bookId/bookmarks',
          fromJson: (data) => [
            for (final b in (data['bookmarks'] as List?) ?? const [])
              AudiobookBookmark.fromJson(b as Map<String, dynamic>),
          ],
        );
    return _storeBookmarks(bookId, _withQueuedBookmarks(bookId, fetched));
  }

  /// Where [book]'s cover is served, behind the session's sign-in, or null
  /// when it has none.
  String? coverUrl(Audiobook book) => book.hasCover
      ? _api.buildUri('/audiobooks/${book.id}/cover').toString()
      : null;

  // -- Bookmarks --

  /// Marks [positionMs] into file [fileIndex] of book [bookId], with [note]
  /// when one is given. The bookmark shows at once, under a temporary id
  /// until the server has it.
  AudiobookBookmark addBookmark(
    int bookId, {
    required int fileIndex,
    required int positionMs,
    String? note,
  }) {
    final bookmark = AudiobookBookmark(
      id: _sync.newTempId(),
      fileIndex: fileIndex,
      positionMs: math.max(0, positionMs),
      created: _nowSeconds,
    ).withNote(note);
    _storeBookmarks(bookId, [...?cachedBookmarks(bookId), bookmark]);
    _sync.enqueue(
      _op(
        audiobookBookmarkEntity,
        SyncOpKind.create,
        tempEntityId: bookmark.id,
        parentId: bookId,
        body: {
          'fileIndex': bookmark.fileIndex,
          'positionMs': bookmark.positionMs,
          'note': ?bookmark.note,
        },
      ),
    );
    return bookmark;
  }

  /// Gives [bookmark] [note] in place of the one it has; a blank one removes
  /// it.
  void editBookmarkNote(int bookId, AudiobookBookmark bookmark, String? note) {
    final id = _currentBookmarkId(bookmark.id);
    final edited = bookmark.withNote(note);
    _storeBookmarks(bookId, [
      for (final b in cachedBookmarks(bookId) ?? const <AudiobookBookmark>[])
        b.id == id ? edited.copyWith(id: id) : b,
    ]);
    _sync.enqueue(
      _op(
        audiobookBookmarkEntity,
        SyncOpKind.update,
        entityId: id > 0 ? id : null,
        tempEntityId: id < 0 ? id : null,
        parentId: bookId,
        body: {'note': edited.note},
      ),
    );
  }

  /// Removes [bookmark]. One the server never got is simply never sent.
  void deleteBookmark(int bookId, AudiobookBookmark bookmark) {
    final id = _currentBookmarkId(bookmark.id);
    _storeBookmarks(bookId, [
      for (final b in cachedBookmarks(bookId) ?? const <AudiobookBookmark>[])
        if (b.id != id) b,
    ]);
    _sync.enqueue(
      _op(
        audiobookBookmarkEntity,
        SyncOpKind.delete,
        entityId: id > 0 ? id : null,
        tempEntityId: id < 0 ? id : null,
        parentId: bookId,
      ),
    );
  }

  /// Puts a removed [bookmark] back, as a new one at the same place.
  AudiobookBookmark restoreBookmark(int bookId, AudiobookBookmark bookmark) =>
      addBookmark(
        bookId,
        fileIndex: bookmark.fileIndex,
        positionMs: bookmark.positionMs,
        note: bookmark.note,
      );

  /// The id [id] goes by now: a temporary one becomes the server's once the
  /// bookmark has reached it.
  int _currentBookmarkId(int id) =>
      id < 0 ? (_sync.resolvedId(audiobookBookmarkEntity, id) ?? id) : id;

  // -- Listened marks --

  /// Marks chapter [position] of book [bookId] listened or not, and with
  /// [upToHere] every chapter before it too. Shown at once; the server gets
  /// each mark in the order they were made, since marking one listened can
  /// move the place in the book.
  void markListened(
    int bookId,
    int position, {
    required bool listened,
    bool upToHere = false,
  }) {
    final details = cachedDetails(bookId);
    if (details != null) {
      _storeDetails(
        details.withListenedMark(
          position,
          listened: listened,
          upToHere: upToHere,
          now: _nowSeconds,
        ),
      );
    }
    _sync.enqueue(
      _op(
        audiobookListenedEntity,
        SyncOpKind.event,
        entityId: bookId,
        body: {
          'position': position,
          'listened': listened,
          'upToHere': upToHere && listened,
        },
      ),
    );
  }

  /// A step of listening from file [fromFile] at [fromMs] to [toFile] at
  /// [toMs] that the server will never see, because the saves at either end
  /// waited in the queue and only the later one is sent. Marks the chapters
  /// it played to their end listened, as the server would have from the two
  /// saves.
  void markPlayedThrough(
    int bookId, {
    required int fromFile,
    required int fromMs,
    required int toFile,
    required int toMs,
  }) {
    final details = cachedDetails(bookId);
    if (details == null) return;
    final passed = details.chaptersPlayedThrough(
      details.bookPositionOf(fromFile, fromMs),
      details.bookPositionOf(toFile, toMs),
    );
    for (final position in passed) {
      if (details.listened.contains(position)) continue;
      markListened(bookId, position, listened: true);
    }
  }

  // -- Sync --

  /// Lets the sync queue deliver bookmarks and listened marks, and follows
  /// what the server makes of them. Registered before the queue first
  /// flushes, or a change queued by an earlier run would find no handler and
  /// be dropped.
  void registerSync() {
    _sync.registerHandler(audiobookBookmarkEntity, _sendBookmark);
    _sync.registerHandler(audiobookListenedEntity, _sendListened);
    _applied ??= _sync.onApplied.listen(_onApplied);
    _skipped ??= _sync.onSkipped.listen(_onSkipped);
  }

  Future<SyncResult> _sendBookmark(SyncOp op) async {
    final bookId = op.parentId;
    if (bookId == null) throw UnsupportedSyncOpException(op);
    final base = '/audiobooks/$bookId/bookmarks';
    AudiobookBookmark read(Map<String, dynamic> data) =>
        AudiobookBookmark.fromJson(
          (data['bookmark'] as Map).cast<String, dynamic>(),
        );
    switch (op.op) {
      case SyncOpKind.create:
        final created = await _api
            .post<Map<String, dynamic>, AudiobookBookmark>(
              base,
              body: op.body,
              fromJson: read,
            );
        return SyncResult(created, serverId: created.id);
      case SyncOpKind.update:
        final updated = await _api.put<Map<String, dynamic>, AudiobookBookmark>(
          '$base/${op.effectiveEntityId}',
          body: op.body,
          fromJson: read,
        );
        return SyncResult(updated);
      case SyncOpKind.delete:
        await _api.delete('$base/${op.effectiveEntityId}');
        return SyncResult.empty;
      default:
        throw UnsupportedSyncOpException(op);
    }
  }

  Future<SyncResult> _sendListened(SyncOp op) async {
    final bookId = op.entityId;
    final position = op.body['position'];
    if (bookId == null || position is! int) {
      throw UnsupportedSyncOpException(op);
    }
    final answer = await _api.post<Map<String, dynamic>, Map<String, dynamic>>(
      '/audiobooks/$bookId/chapters/$position/listened',
      body: {
        'listened': op.body['listened'] == true,
        'upToHere': op.body['upToHere'] == true,
      },
      fromJson: (data) => data,
    );
    return SyncResult(answer);
  }

  void _onApplied(SyncOpApplied applied) {
    final op = applied.op;
    if (op.entity == audiobookBookmarkEntity &&
        op.op == SyncOpKind.create &&
        applied.entity is AudiobookBookmark) {
      final bookId = op.parentId;
      final tempId = op.tempEntityId;
      if (bookId == null || tempId == null) return;
      final server = applied.entity as AudiobookBookmark;
      _storeBookmarks(bookId, [
        for (final b in cachedBookmarks(bookId) ?? const <AudiobookBookmark>[])
          b.id == tempId
              ? b.copyWith(id: server.id, created: server.created)
              : b,
      ]);
      return;
    }
    if (op.entity == audiobookListenedEntity) {
      final bookId = op.entityId;
      final answer = applied.entity;
      if (bookId == null || answer is! Map) return;
      // A later mark still on its way would be undone on screen by this
      // answer, which knows nothing of it; the last one's answer settles all.
      if (_sync.hasQueued(audiobookListenedEntity, entityId: bookId)) return;
      _applyListenedAnswer(bookId, answer.cast<String, dynamic>());
    }
  }

  void _applyListenedAnswer(int bookId, Map<String, dynamic> answer) {
    final details = cachedDetails(bookId);
    if (details == null) return;
    final listened = answer['listened'];
    final progress = answer['progress'];
    final place = progress is Map
        ? AudiobookProgress.fromJson(progress.cast<String, dynamic>())
        : null;
    _storeDetails(
      details.copyWith(
        listened: listened is List
            ? {
                for (final p in listened)
                  if (p is num) p.toInt(),
              }
            : null,
        progress: place,
        book: place == null
            ? null
            : details.book.copyWith(progressMs: place.bookPositionMs),
      ),
    );
  }

  /// The server refused a change: what it has takes the place of what was
  /// shown.
  void _onSkipped(SyncOpSkipped skipped) {
    final op = skipped.op;
    final Future<Object?> Function()? reread;
    if (op.entity == audiobookBookmarkEntity && op.parentId != null) {
      reread = () => fetchBookmarks(op.parentId!);
    } else if (op.entity == audiobookListenedEntity && op.entityId != null) {
      reread = () => fetchDetails(op.entityId!);
    } else {
      reread = null;
    }
    if (reread == null || !_sync.isOnline) return;
    unawaited(
      reread().then<void>(
        (_) {},
        onError: (Object e) {
          DiagnosticLog.instance.info('audiobooks', 'Not reread: $e');
        },
      ),
    );
  }

  /// [details] with the listened marks still waiting in the queue laid over
  /// them.
  AudiobookDetails _withQueuedMarks(AudiobookDetails details) {
    var marked = details;
    for (final op in _sync.queued(audiobookListenedEntity)) {
      if (op.entityId != details.book.id) continue;
      final position = op.body['position'];
      if (position is! int) continue;
      marked = marked.withListenedMark(
        position,
        listened: op.body['listened'] == true,
        upToHere: op.body['upToHere'] == true,
        now: op.createdAt ~/ 1000,
      );
    }
    return marked;
  }

  /// [bookmarks] with the changes to book [bookId]'s still waiting in the
  /// queue laid over them.
  List<AudiobookBookmark> _withQueuedBookmarks(
    int bookId,
    List<AudiobookBookmark> bookmarks,
  ) {
    var list = bookmarks;
    for (final op in _sync.queued(audiobookBookmarkEntity)) {
      if (op.parentId != bookId) continue;
      final id = op.effectiveEntityId;
      switch (op.op) {
        case SyncOpKind.create:
          if (id == null || list.any((b) => b.id == id)) continue;
          list = [
            ...list,
            AudiobookBookmark(
              id: id,
              fileIndex: op.body['fileIndex'] as int? ?? 0,
              positionMs: op.body['positionMs'] as int? ?? 0,
              created: op.createdAt ~/ 1000,
            ).withNote(op.body['note'] as String?),
          ];
        case SyncOpKind.update:
          list = [
            for (final b in list)
              b.id == id ? b.withNote(op.body['note'] as String?) : b,
          ];
        case SyncOpKind.delete:
          list = [
            for (final b in list)
              if (b.id != id) b,
          ];
        default:
          break;
      }
    }
    return list;
  }

  AudiobookDetails _storeDetails(AudiobookDetails details) {
    final bookId = details.book.id;
    cache.set(_bookKey('book', bookId), details.toJson());
    final listened = {
      for (final e in lastListened().entries) '${e.key}': e.value,
    };
    final updated = details.progress?.updated;
    if (updated == null) {
      listened.remove('$bookId');
    } else {
      listened['$bookId'] = updated;
    }
    cache.set(_key('listened'), listened);
    final books = cachedBooks();
    final i = books?.indexWhere((b) => b.id == bookId) ?? -1;
    if (books != null && i >= 0) {
      cache.setList(
        _key('books'),
        [...books]..[i] = withListedArrival(details.book, books[i]),
        (b) => b.toJson(),
      );
    }
    _updates.add(details);
    return details;
  }

  List<AudiobookBookmark> _storeBookmarks(
    int bookId,
    Iterable<AudiobookBookmark> bookmarks,
  ) {
    final sorted = sortBookmarks(bookmarks);
    cache.setList(_bookKey('bookmarks', bookId), sorted, (b) => b.toJson());
    _bookmarkUpdates.add(bookId);
    return sorted;
  }

  SyncOp _op(
    SyncEntity entity,
    SyncOpKind kind, {
    int? entityId,
    int? tempEntityId,
    int? parentId,
    Map<String, dynamic> body = const {},
  }) => SyncOp(
    uuid: SyncIds.newOpUuid(),
    entity: entity,
    op: kind,
    entityId: entityId,
    tempEntityId: tempEntityId,
    parentId: parentId,
    body: body,
    createdAt: _now().millisecondsSinceEpoch,
  );
}
