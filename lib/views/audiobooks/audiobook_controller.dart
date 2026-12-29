import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:jukebox_core/models/audiobook.dart';

import 'package:jukebox/services/audiobook_service.dart';

/// One book's page: its chapters, the user's place in it and its bookmarks.
class AudiobookController extends ChangeNotifier {
  final AudiobookService _service;
  AudiobookService get service => _service;

  AudiobookController(this._summary, {AudiobookService? service})
    : _service = service ?? AudiobookService.instance {
    _updates = _service.updates.listen((details) {
      if (details.book.id != _summary.id) return;
      _details = details;
      _failed = false;
      _notify();
    });
    _bookmarkUpdates = _service.bookmarkUpdates.listen((bookId) {
      if (bookId != _summary.id) return;
      _bookmarks = _service.cachedBookmarks(bookId);
      _notify();
    });
  }

  late final StreamSubscription<AudiobookDetails> _updates;
  late final StreamSubscription<int> _bookmarkUpdates;

  final Audiobook _summary;

  AudiobookDetails? _details;

  /// The book with its chapters, or null before they have loaded.
  AudiobookDetails? get details => _details;

  /// The book as the page heads it: from its details once they are in, and
  /// from the list it was opened from until then.
  Audiobook get book => _details?.book ?? _summary;

  List<AudiobookBookmark>? _bookmarks;
  List<AudiobookBookmark>? get bookmarks => _bookmarks;

  bool _refreshing = false;
  bool get refreshing => _refreshing;

  /// Whether the book's details couldn't be read on the last refresh.
  bool _failed = false;
  bool get failed => _failed;

  bool _disposed = false;

  Future<void> load() {
    _details = _service.cachedDetails(_summary.id);
    _bookmarks = _service.cachedBookmarks(_summary.id);
    _notify();
    return refresh();
  }

  Future<void> refresh() async {
    if (_refreshing) return;
    _refreshing = true;
    _notify();
    await Future.wait([
      () async {
        try {
          _details = await _service.fetchDetails(_summary.id);
          _failed = false;
        } catch (e) {
          debugPrint('[AudiobookController] $e');
          _failed = true;
        }
      }(),
      () async {
        try {
          _bookmarks = await _service.fetchBookmarks(_summary.id);
        } catch (e) {
          // The cached bookmarks, if any, keep showing.
          debugPrint('[AudiobookController] bookmarks: $e');
        }
      }(),
    ]);
    _refreshing = false;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_updates.cancel());
    unawaited(_bookmarkUpdates.cancel());
    super.dispose();
  }
}
