import 'package:jukebox_core/models/playlist.dart';
import 'package:jukebox_core/services/api_client.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/services/cache_store.dart';

/// Reads and changes the user's playlists on the server, keeping the last
/// answers on disk so the Playlists section and its pages open at once and
/// offline. Cache entries are keyed by account, as the music cache is.
class PlaylistService {
  PlaylistService({ApiClient? api, CacheStore? cache})
    : _api = api ?? ApiClient.instance,
      cache = cache ?? CacheStore('playlists_cache.json');

  static final PlaylistService instance = PlaylistService();

  final ApiClient _api;
  final CacheStore cache;

  String? get _account {
    final creds = AuthService.instance.credentials;
    if (creds == null) return null;
    return '${creds.loginName}@${creds.serverUrl}';
  }

  String get _listKey => 'playlists:${_account ?? ''}';
  String _detailsKey(int id) => 'playlist:${_account ?? ''}:$id';

  // -- Reading --

  List<PlaylistSummary>? cachedPlaylists() =>
      cache.getList(_listKey, PlaylistSummary.fromJson);

  /// The user's playlists by name, then the ones shared with them by name.
  Future<List<PlaylistSummary>> fetchPlaylists() async {
    final playlists = await _api
        .get<Map<String, dynamic>, List<PlaylistSummary>>(
          '/playlists',
          fromJson: (data) => [
            for (final p in (data['playlists'] as List?) ?? const [])
              if (p is Map<String, dynamic>) PlaylistSummary.fromJson(p),
          ],
        );
    cache.setList(_listKey, playlists, (p) => p.toJson());
    return playlists;
  }

  PlaylistDetails? cachedPlaylist(int id) {
    final json = cache.getObject(_detailsKey(id));
    return json == null ? null : PlaylistDetails.fromJson(json);
  }

  Future<PlaylistDetails> fetchPlaylist(int id) async {
    final details = await _api.get<Map<String, dynamic>, PlaylistDetails>(
      '/playlists/$id',
      fromJson: PlaylistDetails.fromJson,
    );
    _storeDetails(details);
    return details;
  }

  void _storeDetails(PlaylistDetails details) =>
      cache.set(_detailsKey(details.playlist.id), details.toJson());

  /// Keeps a change made here in the cached list and page, so both show it
  /// before the next read from the server.
  void _remember(PlaylistSummary changed) {
    final list = cachedPlaylists();
    final known = list?.where((p) => p.id == changed.id).firstOrNull;
    // A change's answer counts a smart playlist's stored items, of which it
    // has none: what its rules pick out stays as last read.
    final playlist = changed.smart && known != null
        ? changed.copyWith(itemCount: known.itemCount)
        : changed;
    if (list != null) {
      final at = list.indexWhere((p) => p.id == playlist.id);
      final updated = [...list];
      if (at < 0) {
        updated.add(playlist);
      } else {
        updated[at] = playlist;
      }
      cache.setList(_listKey, updated, (p) => p.toJson());
    }
    final details = cachedPlaylist(playlist.id);
    if (details != null) _storeDetails(details.copyWith(playlist: playlist));
  }

  void _forget(int id) {
    final list = cachedPlaylists();
    if (list != null) {
      cache.setList(_listKey, [
        for (final p in list)
          if (p.id != id) p,
      ], (p) => p.toJson());
    }
    cache.removeKey(_detailsKey(id));
  }

  /// Keeps the cached page's entries as [entries], after a change made here.
  void rememberEntries(int id, List<PlaylistEntry> entries) {
    final details = cachedPlaylist(id);
    if (details == null) return;
    _storeDetails(
      details.copyWith(
        entries: entries,
        playlist: details.playlist.copyWith(itemCount: entries.length),
      ),
    );
  }

  // -- Changing --

  static PlaylistSummary _summary(Map<String, dynamic> data) =>
      PlaylistSummary.fromJson(
        (data['playlist'] as Map?)?.cast<String, dynamic>() ?? const {},
      );

  /// Makes a playlist called [name], holding [items] from the start.
  Future<PlaylistSummary> create(
    String name, {
    List<PlaylistItemRef> items = const [],
  }) async {
    final created = await _api.post<Map<String, dynamic>, PlaylistSummary>(
      '/playlists',
      body: {
        'name': name,
        if (items.isNotEmpty) 'items': [for (final i in items) i.toJson()],
      },
      fromJson: _summary,
    );
    _remember(created);
    return created;
  }

  /// Renames [id], or describes it; an empty [description] clears it.
  Future<PlaylistSummary> update(
    int id, {
    String? name,
    String? description,
  }) async {
    final updated = await _api.put<Map<String, dynamic>, PlaylistSummary>(
      '/playlists/$id',
      body: {'name': ?name, 'description': ?description},
      fromJson: _summary,
    );
    _remember(updated);
    return updated;
  }

  /// Notes [index] as the item last played in [id], to carry on from.
  Future<void> saveLastIndex(int id, int index) async {
    await _api.put<Map<String, dynamic>, void>(
      '/playlists/$id',
      body: {'lastIndex': index},
      fromJson: (_) {},
    );
    final details = cachedPlaylist(id);
    if (details != null) {
      _storeDetails(
        details.copyWith(playlist: details.playlist.copyWith(lastIndex: index)),
      );
    }
  }

  Future<void> delete(int id) async {
    await _api.delete('/playlists/$id');
    _forget(id);
  }

  /// Adds [items] to the end of [id]. Answers how many the server took; it
  /// skips anything not in the library.
  Future<int> addItems(int id, List<PlaylistItemRef> items) async {
    final (added, playlist) = await _api
        .post<Map<String, dynamic>, (int, PlaylistSummary?)>(
          '/playlists/$id/items',
          body: {
            'items': [for (final i in items) i.toJson()],
          },
          fromJson: (data) => (
            ((data['added'] as num?) ?? 0).toInt(),
            data['playlist'] is Map ? _summary(data) : null,
          ),
        );
    if (playlist != null) _remember(playlist);
    // The page's entries are read afresh the next time it opens.
    if (added > 0) cache.removeKey(_detailsKey(id));
    return added;
  }

  Future<void> removeItem(int id, int itemId) =>
      _api.delete('/playlists/$id/items/$itemId');

  /// Puts [id]'s entries in the order of [itemIds], which holds every one of
  /// them once.
  Future<void> reorder(int id, List<int> itemIds) =>
      _api.put<Map<String, dynamic>, void>(
        '/playlists/$id/order',
        body: {'itemIds': itemIds},
        fromJson: (_) {},
      );
}
