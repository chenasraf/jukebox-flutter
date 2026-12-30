import 'package:flutter/foundation.dart';
import 'package:jukebox_core/models/music.dart';

import 'package:jukebox/services/music_service.dart';

/// One thing the Music section shows (a tab's list, or a page's album, artist
/// or genre): painted from the cache first, then read afresh from the server.
class MusicLoader<T> extends ChangeNotifier {
  final T? Function() _cached;
  final Future<T> Function() _fetch;
  final String _label;

  MusicLoader({
    required T? Function() cached,
    required Future<T> Function() fetch,
    String label = 'MusicLoader',
    T? initial,
  }) : _cached = cached,
       _fetch = fetch,
       _label = label,
       _value = initial;

  T? _value;

  /// Null before anything has loaded.
  T? get value => _value;

  bool _started = false;

  bool _refreshing = false;
  bool get refreshing => _refreshing;

  /// Whether the last refresh failed. Whatever was cached still shows.
  bool _failed = false;
  bool get failed => _failed;

  bool _disposed = false;

  Future<void> load() {
    _started = true;
    _value = _cached() ?? _value;
    _notify();
    return refresh();
  }

  /// Loads the first time it is called; a tab only loads once it is shown.
  Future<void> loadOnce() => _started ? Future.value() : load();

  Future<void> refresh() async {
    if (_refreshing) return;
    _started = true;
    _refreshing = true;
    _notify();
    try {
      _value = await _fetch();
      _failed = false;
    } catch (e) {
      // Offline, a server error, or an answer of an unexpected shape all
      // leave the cached answer showing.
      debugPrint('[$_label] $e');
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

/// The Music section's state: one list per tab, each loaded when its tab is
/// first shown and kept while the section lives.
class MusicController {
  final MusicService service;

  MusicController({MusicService? service})
    : service = service ?? MusicService.instance;

  late final albums = MusicLoader<List<MusicAlbum>>(
    cached: service.cachedAlbums,
    fetch: service.fetchAlbums,
    label: 'MusicAlbums',
  );
  late final artists = MusicLoader<List<MusicArtist>>(
    cached: service.cachedArtists,
    fetch: service.fetchArtists,
    label: 'MusicArtists',
  );
  late final tracks = MusicLoader<List<MusicTrack>>(
    cached: service.cachedTracks,
    fetch: service.fetchTracks,
    label: 'MusicTracks',
  );
  late final genres = MusicLoader<List<MusicGenre>>(
    cached: service.cachedGenres,
    fetch: service.fetchGenres,
    label: 'MusicGenres',
  );

  MusicLoader<List<Object>> loaderFor(MusicTab tab) => switch (tab) {
    MusicTab.albums => albums,
    MusicTab.artists => artists,
    MusicTab.tracks => tracks,
    MusicTab.genres => genres,
  };

  void dispose() {
    albums.dispose();
    artists.dispose();
    tracks.dispose();
    genres.dispose();
  }
}
