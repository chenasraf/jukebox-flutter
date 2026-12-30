import 'dart:convert';

import 'package:jukebox/services/music_service.dart';
import 'package:jukebox_core/models/music.dart';
import 'package:jukebox_core/services/cache_store.dart';

/// A track as the server serializes it, every field present.
Map<String, dynamic> trackJson(
  int id, {
  String? title,
  int? trackNumber,
  int? discNumber,
  String? artist = 'Ada',
  String? album = 'Alpha',
  String? albumArtist = 'Ada',
  int duration = 200,
  String? genre = 'Rock',
  int? year = 2001,
  int mtime = 1700000000,
  bool art = true,
  bool untitled = false,
}) => {
  'id': id,
  'path': '/ada/files/Music/$id.mp3',
  'title': untitled ? null : (title ?? 'Track $id'),
  'trackNumber': trackNumber,
  'discNumber': discNumber,
  'replayGainTrack': null,
  'replayGainAlbum': null,
  'artist': artist,
  'album': album,
  'albumArtist': albumArtist,
  'duration': duration,
  'albumArt': art
      ? 'https://cloud.example/ocs/v2.php/apps/jukebox/api/music/tracks/$id/art?v=abc$id'
      : null,
  'genre': genre,
  'year': year,
  'bitrate': 320,
  'codec': 'mp3',
  'userId': 'ada',
  'mtime': mtime,
  'favorited': false,
};

/// Alpha: two discs, served in album order. Bravo: one disc, newer, by Bob.
/// An untagged track groups as an album with no name or artist.
final albumsJson = jsonEncode({
  'albums': [
    {
      'album': 'Alpha',
      'albumArtist': 'Ada',
      'year': 2001,
      'genre': 'Rock',
      'cover': trackJson(1)['albumArt'],
      'tracks': [
        trackJson(1, title: 'Opening', trackNumber: 1, discNumber: 1),
        trackJson(2, title: 'Second', trackNumber: 2, discNumber: 1),
        trackJson(3, title: 'Encore', trackNumber: 1, discNumber: 2),
      ],
    },
    {
      'album': 'Bravo',
      'albumArtist': 'Bob',
      'year': 2010,
      'genre': 'Jazz',
      'cover': null,
      'tracks': [
        trackJson(
          4,
          title: 'Blue',
          trackNumber: 1,
          artist: 'Bob',
          album: 'Bravo',
          albumArtist: 'Bob',
          genre: 'Jazz',
          year: 2010,
          mtime: 1600000000,
          art: false,
        ),
      ],
    },
    {
      'album': '',
      'albumArtist': '',
      'year': 0,
      'genre': '',
      'cover': null,
      'tracks': [
        trackJson(
          5,
          untitled: true,
          artist: '',
          album: '',
          albumArtist: '',
          genre: null,
          year: 0,
          mtime: 1800000000,
          art: false,
        ),
      ],
    },
  ],
});

final tracksJson = jsonEncode({
  'tracks': [
    for (final album in (jsonDecode(albumsJson)['albums'] as List))
      ...(album['tracks'] as List),
  ],
});

final artistsJson = jsonEncode({
  'artists': [
    {'name': 'Ada', 'cover': trackJson(1)['albumArt'], 'genre': 'Rock'},
    {'name': 'Bob', 'cover': null, 'genre': 'Jazz'},
  ],
});

final genresJson = jsonEncode({
  'genres': [
    {'name': 'Jazz', 'trackCount': 1, 'cover': null},
    {'name': 'Rock', 'trackCount': 3, 'cover': trackJson(1)['albumArt']},
  ],
});

/// `GET /music/artists/{Ada}`: her own album, and a track of hers on Bob's.
final artistJson = jsonEncode({
  'name': 'Ada',
  'cover': trackJson(1)['albumArt'],
  'genre': 'Rock',
  'albums': [
    {
      'album': 'Alpha',
      'albumArtist': 'Ada',
      'year': 2001,
      'cover': trackJson(1)['albumArt'],
      'genre': 'Rock',
    },
    {
      'album': 'Bravo',
      'albumArtist': 'Bob',
      'year': 2010,
      'cover': null,
      'genre': 'Jazz',
    },
  ],
  'tracks': [
    trackJson(1, title: 'Opening', trackNumber: 1, discNumber: 1),
    trackJson(
      6,
      title: 'Guest Spot',
      trackNumber: 2,
      album: 'Bravo',
      albumArtist: 'Bob',
      year: 2010,
    ),
    trackJson(2, title: 'Second', trackNumber: 2, discNumber: 1),
  ],
});

/// `GET /music/genres/{Rock}`: Alpha's tracks, by path.
final genreJson = jsonEncode({
  'name': 'Rock',
  'tracks': [
    trackJson(3, title: 'Encore', trackNumber: 1, discNumber: 2),
    trackJson(1, title: 'Opening', trackNumber: 1, discNumber: 1),
    trackJson(2, title: 'Second', trackNumber: 2, discNumber: 1),
  ],
});

List<T> _list<T>(String json, String key, T Function(Map<String, dynamic>) f) =>
    [
      for (final item in (jsonDecode(json)[key] as List))
        f(item as Map<String, dynamic>),
    ];

/// Answers from the fixtures above, without the network or the disk.
class FakeMusicService extends MusicService {
  final bool empty;
  final bool failing;

  /// What each fetch was asked for, in order.
  final calls = <String>[];

  FakeMusicService({this.empty = false, this.failing = false})
    : super(cache: CacheStore('fake_music_cache.json'));

  Future<T> _answer<T>(String call, T Function() value) async {
    calls.add(call);
    if (failing) throw Exception('offline');
    return value();
  }

  @override
  List<MusicAlbum>? cachedAlbums() => null;
  @override
  List<MusicArtist>? cachedArtists() => null;
  @override
  List<MusicTrack>? cachedTracks() => null;
  @override
  List<MusicGenre>? cachedGenres() => null;
  @override
  MusicAlbum? cachedAlbum(String albumArtist, String album) => null;
  @override
  MusicArtistDetails? cachedArtist(String name) => null;
  @override
  MusicGenreDetails? cachedGenre(String name) => null;
  @override
  String? artUrl(String? url) => null;

  @override
  Future<List<MusicAlbum>> fetchAlbums() => _answer(
    'albums',
    () => empty ? [] : _list(albumsJson, 'albums', MusicAlbum.fromJson),
  );

  @override
  Future<List<MusicArtist>> fetchArtists() => _answer(
    'artists',
    () => empty ? [] : _list(artistsJson, 'artists', MusicArtist.fromJson),
  );

  @override
  Future<List<MusicTrack>> fetchTracks() => _answer(
    'tracks',
    () => empty ? [] : _list(tracksJson, 'tracks', MusicTrack.fromJson),
  );

  @override
  Future<List<MusicGenre>> fetchGenres() => _answer(
    'genres',
    () => empty ? [] : _list(genresJson, 'genres', MusicGenre.fromJson),
  );

  @override
  Future<MusicAlbum> fetchAlbum(String albumArtist, String album) => _answer(
    'album:$albumArtist|$album',
    () => _list(
      albumsJson,
      'albums',
      MusicAlbum.fromJson,
    ).firstWhere((a) => a.key == '$albumArtist|$album'),
  );

  @override
  Future<MusicArtistDetails> fetchArtist(String name) => _answer(
    'artist:$name',
    () => MusicArtistDetails.fromJson(
      jsonDecode(artistJson) as Map<String, dynamic>,
    ),
  );

  @override
  Future<MusicGenreDetails> fetchGenre(String name) => _answer(
    'genre:$name',
    () => MusicGenreDetails.fromJson(
      jsonDecode(genreJson) as Map<String, dynamic>,
    ),
  );
}
