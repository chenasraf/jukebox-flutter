import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:jukebox_core/models/audiobook.dart';

import 'package:jukebox/services/audiobook_service.dart';

/// The Audiobooks section's state: the books, and when each one in progress
/// was last listened to.
class AudiobooksController extends ChangeNotifier {
  final AudiobookService _service;
  AudiobookService get service => _service;

  AudiobooksController({AudiobookService? service})
    : _service = service ?? AudiobookService.instance;

  List<Audiobook>? _books;

  /// In the server's order, or null before anything has loaded.
  List<Audiobook>? get books => _books;

  Map<int, int> _lastListened = const {};

  /// When each book's progress was last saved, for the books it is known for.
  Map<int, int> get lastListened => _lastListened;

  List<Audiobook> get continueBooks =>
      selectContinueBooks(_books ?? const [], lastListened: _lastListened);

  bool _refreshing = false;
  bool get refreshing => _refreshing;

  /// Whether the last refresh failed. The books still show whatever was
  /// cached.
  bool _failed = false;
  bool get failed => _failed;

  bool _disposed = false;

  /// Paints the cached books, then refreshes them from the server.
  Future<void> load() {
    _books = _service.cachedBooks();
    _lastListened = _service.lastListened();
    _notify();
    return refresh();
  }

  Future<void> refresh() async {
    if (_refreshing) return;
    _refreshing = true;
    _notify();
    try {
      final books = await _service.fetchBooks();
      _books = books;
      _failed = false;
      _notify();
      // The list carries no listening times, and the continue row is ordered
      // by them: each book in progress says when it was last saved.
      await Future.wait([
        for (final b in books.where((b) => b.inProgress))
          _service
              .fetchDetails(b.id)
              .then<void>(
                (_) {},
                onError: (Object e) {
                  debugPrint('[AudiobooksController] ${b.id}: $e');
                },
              ),
      ]);
      _lastListened = _service.lastListened();
    } catch (e) {
      // Offline, a server error, or an answer of an unexpected shape all
      // leave the cached books showing.
      debugPrint('[AudiobooksController] $e');
      _failed = true;
    }
    _refreshing = false;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
