import 'dart:async';

import 'package:jukebox_core/models/audiobook.dart';
import 'package:jukebox_core/services/api_client.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/services/cache_store.dart';

/// Reads the user's audiobooks from the server and keeps the last answers on
/// disk, so the Audiobooks section and each book open at once and offline.
///
/// Cache entries are keyed by account, as the podcast cache is.
class AudiobookService {
  AudiobookService({ApiClient? api, CacheStore? cache})
    : _api = api ?? ApiClient.instance,
      cache = cache ?? CacheStore('audiobooks_cache.json');

  static final AudiobookService instance = AudiobookService();

  final ApiClient _api;
  final CacheStore cache;

  final _updates = StreamController<AudiobookDetails>.broadcast();

  /// Each book's details as they are read afresh from the server, for pages
  /// showing the book to follow its place and listened chapters.
  Stream<AudiobookDetails> get updates => _updates.stream;

  String? get _account {
    final creds = AuthService.instance.credentials;
    if (creds == null) return null;
    return '${creds.loginName}@${creds.serverUrl}';
  }

  String _key(String kind) => '$kind:${_account ?? ''}';
  String _bookKey(String kind, int bookId) => '${_key(kind)}:$bookId';

  List<Audiobook>? cachedBooks() =>
      cache.getList(_key('books'), Audiobook.fromJson);

  AudiobookDetails? cachedDetails(int bookId) {
    final json = cache.getObject(_bookKey('book', bookId));
    return json == null ? null : AudiobookDetails.fromJson(json);
  }

  List<AudiobookBookmark>? cachedBookmarks(int bookId) =>
      cache.getList(_bookKey('bookmarks', bookId), AudiobookBookmark.fromJson);

  /// When each book's progress was last saved, in unix seconds, for the books
  /// whose details have been read. The list of books doesn't carry it.
  Map<int, int> lastListened() {
    final json = cache.getObject(_key('listened'));
    if (json == null) return {};
    return {
      for (final e in json.entries)
        if (int.tryParse(e.key) case final id?)
          if (e.value case final num at) id: at.toInt(),
    };
  }

  Future<List<Audiobook>> fetchBooks() async {
    final books = await _api.get<Map<String, dynamic>, List<Audiobook>>(
      '/audiobooks',
      fromJson: (data) => [
        for (final b in (data['books'] as List?) ?? const [])
          Audiobook.fromJson(b as Map<String, dynamic>),
      ],
    );
    cache.setList(_key('books'), books, (b) => b.toJson());
    return books;
  }

  Future<AudiobookDetails> fetchDetails(int bookId) async {
    final details = await _api.get<Map<String, dynamic>, AudiobookDetails>(
      '/audiobooks/$bookId',
      fromJson: AudiobookDetails.fromJson,
    );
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
    _updates.add(details);
    return details;
  }

  /// A book's bookmarks, in book order.
  Future<List<AudiobookBookmark>> fetchBookmarks(int bookId) async {
    final bookmarks = await _api
        .get<Map<String, dynamic>, List<AudiobookBookmark>>(
          '/audiobooks/$bookId/bookmarks',
          fromJson: (data) => [
            for (final b in (data['bookmarks'] as List?) ?? const [])
              AudiobookBookmark.fromJson(b as Map<String, dynamic>),
          ],
        );
    cache.setList(_bookKey('bookmarks', bookId), bookmarks, (b) => b.toJson());
    return bookmarks;
  }

  /// Where [book]'s cover is served, behind the session's sign-in, or null
  /// when it has none.
  String? coverUrl(Audiobook book) => book.hasCover
      ? _api.buildUri('/audiobooks/${book.id}/cover').toString()
      : null;
}
