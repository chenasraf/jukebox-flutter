import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:jukebox_core/models/search.dart';
import 'package:jukebox_core/services/diagnostic_log.dart';

import 'package:jukebox/services/search_service.dart';

/// What the search screen shows: the query and kinds picked, the results the
/// server gave for them, and the recent searches while there is no query.
///
/// Typing searches once it pauses for [debounce]; picking a kind searches at
/// once. An answer to a search that has since changed is dropped.
class LibrarySearchController extends ChangeNotifier {
  LibrarySearchController({
    SearchService? service,
    SearchKind? initialKind,
    this.debounce = const Duration(milliseconds: 300),
  }) : service = service ?? SearchService.instance,
       _kinds = {?initialKind} {
    _recents = this.service.recentSearches();
  }

  /// The fewest characters the server searches for.
  static const minQueryLength = 2;

  final SearchService service;
  final Duration debounce;

  String _query = '';
  String get query => _query;

  /// Whether [query] is long enough to search for.
  bool get hasQuery => _query.length >= minQueryLength;

  final Set<SearchKind> _kinds;
  Set<SearchKind> get kinds => Set.unmodifiable(_kinds);

  List<SearchResult>? _results;

  /// The results for [query] and [kinds]; null before the first answer.
  List<SearchResult>? get results => _results;

  List<SearchGroup> get groups => groupSearchResults(_results ?? const []);

  bool _loading = false;
  bool get loading => _loading;

  bool _failed = false;
  bool get failed => _failed;

  late List<String> _recents;
  List<String> get recents => List.unmodifiable(_recents);

  Timer? _timer;
  int _generation = 0;
  bool _disposed = false;

  void setQuery(String text) {
    final q = text.trim();
    if (q == _query) return;
    _query = q;
    _timer?.cancel();
    if (!hasQuery) {
      _generation++;
      _results = null;
      _loading = false;
      _failed = false;
      _notify();
      return;
    }
    _timer = Timer(debounce, _search);
  }

  void toggleKind(SearchKind kind) {
    if (!_kinds.remove(kind)) _kinds.add(kind);
    _notify();
    if (hasQuery) {
      _timer?.cancel();
      _search();
    }
  }

  Future<void> retry() => _search();

  Future<void> _search() async {
    if (!hasQuery) return;
    final generation = ++_generation;
    _loading = true;
    _failed = false;
    _notify();
    try {
      final results = await service.search(_query, _kinds);
      if (generation != _generation) return;
      _results = results;
    } catch (e) {
      if (generation != _generation) return;
      DiagnosticLog.instance.warning('search', 'Search failed: $e');
      _failed = true;
    }
    _loading = false;
    _notify();
  }

  /// Keeps [query] among the recent searches, once it led somewhere.
  void rememberQuery() {
    if (!hasQuery) return;
    _recents = service.remember(_query);
    _notify();
  }

  void forgetRecent(String query) {
    _recents = service.forget(query);
    _notify();
  }

  void forgetAllRecents() {
    service.forgetAll();
    _recents = const [];
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    super.dispose();
  }
}
