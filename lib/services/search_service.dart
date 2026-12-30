import 'package:jukebox_core/models/search.dart';
import 'package:jukebox_core/services/api_client.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/services/cache_store.dart';

/// Searches the user's library on the server, and keeps the searches they
/// made recently, per account.
class SearchService {
  SearchService({ApiClient? api, CacheStore? cache})
    : _api = api ?? ApiClient.instance,
      cache = cache ?? CacheStore('search_cache.json');

  static final SearchService instance = SearchService();

  /// How many recent searches are kept.
  static const recentLimit = 6;

  final ApiClient _api;
  final CacheStore cache;

  String? get _account {
    final creds = AuthService.instance.credentials;
    if (creds == null) return null;
    return '${creds.loginName}@${creds.serverUrl}';
  }

  String get _recentKey => 'recent:${_account ?? ''}';

  /// Everything matching [query] of the kinds [selected] holds, grouped by
  /// type in the server's order.
  Future<List<SearchResult>> search(String query, Set<SearchKind> selected) =>
      _api.get<Map<String, dynamic>, List<SearchResult>>(
        '/search',
        query: {
          'q': query,
          'types': searchTypesParam(selected),
          'limit': '${searchLimit(selected)}',
        },
        fromJson: (data) => [
          for (final r in (data['results'] as List?) ?? const [])
            if (r is Map) SearchResult.fromJson(r.cast<String, dynamic>()),
        ],
      );

  /// The latest first.
  List<String> recentSearches() => [
    for (final q in cache.get<List<dynamic>>(_recentKey) ?? const [])
      if (q is String) q,
  ];

  /// Puts [query] first among the recent searches, dropping an earlier
  /// search that differs only in case, and the oldest past [recentLimit].
  List<String> remember(String query) {
    final q = query.trim();
    if (q.isEmpty) return recentSearches();
    final recents = [
      q,
      ...recentSearches().where((r) => r.toLowerCase() != q.toLowerCase()),
    ].take(recentLimit).toList();
    cache.set(_recentKey, recents);
    return recents;
  }

  List<String> forget(String query) {
    final recents = recentSearches().where((r) => r != query).toList();
    cache.set(_recentKey, recents);
    return recents;
  }

  void forgetAll() => cache.set(_recentKey, const <String>[]);
}
