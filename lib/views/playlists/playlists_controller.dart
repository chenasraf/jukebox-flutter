import 'package:flutter/foundation.dart';

import 'package:jukebox_core/models/playlist.dart';

import 'package:jukebox/services/playlist_service.dart';

/// The Playlists section's state: the playlists, painted from the cache
/// first and then read afresh, and the covers of their first items.
///
/// The list carries no covers, so each playlist's items are read once in
/// the background, and again only when it has changed since, for its
/// mosaic.
class PlaylistsController extends ChangeNotifier {
  PlaylistsController({PlaylistService? service, this.readCovers = true})
    : service = service ?? PlaylistService.instance;

  final PlaylistService service;

  /// Whether the items behind each playlist's mosaic are read in the
  /// background.
  final bool readCovers;

  List<PlaylistSummary>? _playlists;

  /// Null before anything has loaded.
  List<PlaylistSummary>? get playlists => _playlists;

  List<PlaylistSummary> get own => [
    for (final p in _playlists ?? const <PlaylistSummary>[])
      if (!p.shared) p,
  ];

  List<PlaylistSummary> get shared => [
    for (final p in _playlists ?? const <PlaylistSummary>[])
      if (p.shared) p,
  ];

  bool _refreshing = false;
  bool get refreshing => _refreshing;

  /// Whether the last refresh failed. Whatever was cached still shows.
  bool _failed = false;
  bool get failed => _failed;

  bool _disposed = false;
  int _coverRun = 0;

  /// Up to four distinct covers from [playlist]'s first items, as last read.
  List<String> coversOf(PlaylistSummary playlist) {
    final details = service.cachedPlaylist(playlist.id);
    if (details == null) return const [];
    final covers = <String>[];
    for (final entry in details.entries) {
      final cover = entry.cover;
      if (cover != null && !covers.contains(cover)) covers.add(cover);
      if (covers.length == 4) break;
    }
    return covers;
  }

  Future<void> load() {
    _playlists = service.cachedPlaylists() ?? _playlists;
    _notify();
    return refresh();
  }

  Future<void> refresh() async {
    if (_refreshing) return;
    _refreshing = true;
    _notify();
    try {
      _playlists = await service.fetchPlaylists();
      _failed = false;
    } catch (e) {
      debugPrint('[playlists] $e');
      _failed = true;
    }
    _refreshing = false;
    _notify();
    if (!_failed && readCovers) await _readCovers();
  }

  /// Shows the cache as it stands after a change made elsewhere, such as a
  /// playlist's page.
  void reread() {
    _playlists = service.cachedPlaylists() ?? _playlists;
    _notify();
  }

  Future<void> _readCovers() async {
    final run = ++_coverRun;
    for (final playlist in [...?_playlists]) {
      if (_disposed || run != _coverRun) return;
      final cached = service.cachedPlaylist(playlist.id);
      if (cached != null && cached.playlist.updated == playlist.updated) {
        continue;
      }
      try {
        await service.fetchPlaylist(playlist.id);
        _notify();
      } catch (e) {
        debugPrint('[playlists] ${playlist.id} not read: $e');
      }
    }
  }

  // -- Changes --

  Future<PlaylistSummary> create(String name) async {
    final created = await service.create(name);
    reread();
    return created;
  }

  Future<void> rename(PlaylistSummary playlist, String name) async {
    await service.update(playlist.id, name: name);
    reread();
  }

  Future<void> describe(PlaylistSummary playlist, String description) async {
    await service.update(playlist.id, description: description);
    reread();
  }

  Future<void> delete(PlaylistSummary playlist) async {
    await service.delete(playlist.id);
    reread();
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
