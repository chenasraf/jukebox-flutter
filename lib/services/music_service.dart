import 'package:jukebox_core/models/music.dart';
import 'package:jukebox_core/services/api_client.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/services/cache_store.dart';

/// Reads the user's music library from the server and keeps the last answers
/// on disk, so the Music section and its pages open at once and offline.
///
/// The server answers each list whole, with no paging. Cache entries are keyed
/// by account, as the podcast cache is.
class MusicService {
  MusicService({ApiClient? api, CacheStore? cache})
    : _api = api ?? ApiClient.instance,
      cache = cache ?? CacheStore('music_cache.json');

  static final MusicService instance = MusicService();

  final ApiClient _api;
  final CacheStore cache;

  String? get _account {
    final creds = AuthService.instance.credentials;
    if (creds == null) return null;
    return '${creds.loginName}@${creds.serverUrl}';
  }

  String _key(String kind) => '$kind:${_account ?? ''}';

  // -- Lists --

  List<MusicAlbum>? cachedAlbums() =>
      cache.getList(_key('albums'), MusicAlbum.fromJson);

  List<MusicArtist>? cachedArtists() =>
      cache.getList(_key('artists'), MusicArtist.fromJson);

  List<MusicTrack>? cachedTracks() =>
      cache.getList(_key('tracks'), MusicTrack.fromJson);

  List<MusicGenre>? cachedGenres() =>
      cache.getList(_key('genres'), MusicGenre.fromJson);

  Future<List<MusicAlbum>> fetchAlbums() async {
    final albums = await _api.get<Map<String, dynamic>, List<MusicAlbum>>(
      '/music/albums',
      fromJson: (data) => _list(data['albums'], MusicAlbum.fromJson),
    );
    cache.setList(_key('albums'), albums, (a) => a.toJson());
    return albums;
  }

  Future<List<MusicArtist>> fetchArtists() async {
    final artists = await _api.get<Map<String, dynamic>, List<MusicArtist>>(
      '/music/artists',
      fromJson: (data) => _list(data['artists'], MusicArtist.fromJson),
    );
    cache.setList(_key('artists'), artists, (a) => a.toJson());
    return artists;
  }

  Future<List<MusicTrack>> fetchTracks() async {
    final tracks = await _api.get<Map<String, dynamic>, List<MusicTrack>>(
      '/music/tracks',
      fromJson: (data) => _list(data['tracks'], MusicTrack.fromJson),
    );
    cache.setList(_key('tracks'), tracks, (t) => t.toJson());
    return tracks;
  }

  Future<List<MusicGenre>> fetchGenres() async {
    final genres = await _api.get<Map<String, dynamic>, List<MusicGenre>>(
      '/music/genres',
      fromJson: (data) => _list(data['genres'], MusicGenre.fromJson),
    );
    cache.setList(_key('genres'), genres, (g) => g.toJson());
    return genres;
  }

  // -- Pages --

  String _albumKey(String artist, String album) =>
      '${_key('album')}:${musicSlug(artist)}/${musicSlug(album)}';
  String _artistKey(String name) => '${_key('artist')}:${musicSlug(name)}';
  String _genreKey(String name) => '${_key('genre')}:${musicSlug(name)}';

  /// The album as its page last read it, or else as the album list has it,
  /// which carries the same tracks.
  MusicAlbum? cachedAlbum(String albumArtist, String album) {
    final json = cache.getObject(_albumKey(albumArtist, album));
    if (json != null) return MusicAlbum.fromJson(json);
    final key = '$albumArtist|$album';
    return cachedAlbums()?.where((a) => a.key == key).firstOrNull;
  }

  MusicArtistDetails? cachedArtist(String name) {
    final json = cache.getObject(_artistKey(name));
    return json == null ? null : MusicArtistDetails.fromJson(json);
  }

  MusicGenreDetails? cachedGenre(String name) {
    final json = cache.getObject(_genreKey(name));
    return json == null ? null : MusicGenreDetails.fromJson(json);
  }

  Future<MusicAlbum> fetchAlbum(String albumArtist, String album) async {
    final fetched = await _api.get<Map<String, dynamic>, MusicAlbum>(
      '/music/albums/${musicSlug(albumArtist)}/${musicSlug(album)}',
      fromJson: MusicAlbum.fromJson,
    );
    cache.set(_albumKey(albumArtist, album), fetched.toJson());
    return fetched;
  }

  Future<MusicArtistDetails> fetchArtist(String name) async {
    final fetched = await _api.get<Map<String, dynamic>, MusicArtistDetails>(
      '/music/artists/${musicSlug(name)}',
      fromJson: MusicArtistDetails.fromJson,
    );
    cache.set(_artistKey(name), fetched.toJson());
    return fetched;
  }

  Future<MusicGenreDetails> fetchGenre(String name) async {
    final fetched = await _api.get<Map<String, dynamic>, MusicGenreDetails>(
      '/music/genres/${musicSlug(name)}',
      fromJson: MusicGenreDetails.fromJson,
    );
    cache.set(_genreKey(name), fetched.toJson());
    return fetched;
  }

  // -- Art --

  static final _artPath = RegExp(r'/music/tracks/(\d+)/art$');

  /// Where the cover at [url] is served from this session's server address.
  ///
  /// The server writes cover addresses out in full from its own idea of its
  /// address, which a reverse proxy can make one the app can't reach; the
  /// track id and version in them are all that's kept.
  String? artUrl(String? url) {
    if (url == null) return null;
    final uri = Uri.tryParse(url);
    final id = uri == null ? null : _artPath.firstMatch(uri.path)?.group(1);
    if (uri == null || id == null) return url;
    final version = uri.queryParameters['v'];
    return _api.buildUri('/music/tracks/$id/art', {'v': ?version}).toString();
  }

  static List<T> _list<T>(
    Object? json,
    T Function(Map<String, dynamic>) fromJson,
  ) => [
    for (final item in (json as List?) ?? const [])
      fromJson((item as Map).cast<String, dynamic>()),
  ];
}
