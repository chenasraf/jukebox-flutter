import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jukebox/services/music_service.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/services/cache_store.dart';

import '../helpers/music_fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const secureStorage = MethodChannel(
    'plugins.it_nomads.com/flutter_secure_storage',
  );

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorage, (call) async => null);
  });

  Future<void> signIn(String user) => AuthService.instance.adoptCredentials(
    NextcloudCredentials(
      serverUrl: 'https://cloud.example',
      loginName: user,
      appPassword: 'secret',
    ),
  );

  setUp(() => signIn('ada'));

  const base = '/ocs/v2.php/apps/jukebox/api/music';

  Future<T> withServer<T>(
    Future<T> Function() body, [
    List<http.Request>? requests,
  ]) => http.runWithClient(
    body,
    () => MockClient((req) async {
      requests?.add(req);
      final answer = switch (req.url.path) {
        '$base/albums' => albumsJson,
        '$base/artists' => artistsJson,
        '$base/tracks' => tracksJson,
        '$base/genres' => genresJson,
        // Ada / Alpha
        '$base/albums/QWRh/QWxwaGE' => jsonEncode(
          (jsonDecode(albumsJson)['albums'] as List).first,
        ),
        '$base/artists/QWRh' => artistJson,
        // Rock
        '$base/genres/Um9jaw' => genreJson,
        _ => null,
      };
      return answer == null
          ? http.Response('{"message":"Not found"}', 404)
          : http.Response(answer, 200);
    }),
  );

  test('reads each list and caches it', () async {
    final service = MusicService(cache: CacheStore('music_service_a.json'));
    final requests = <http.Request>[];

    final albums = await withServer(service.fetchAlbums, requests);
    final artists = await withServer(service.fetchArtists, requests);
    final tracks = await withServer(service.fetchTracks, requests);
    final genres = await withServer(service.fetchGenres, requests);

    expect(albums.length, 3);
    expect(artists.length, 2);
    expect(tracks.length, 5);
    expect(genres.length, 2);
    expect(requests.first.headers['Authorization'], startsWith('Basic '));
    expect(service.cachedAlbums()?.first.tracks.length, 3);
    expect(service.cachedArtists()?.map((a) => a.name), ['Ada', 'Bob']);
    expect(service.cachedTracks()?.length, 5);
    expect(service.cachedGenres()?.last.trackCount, 3);
  });

  test('reads the pages by their names\' slugs and caches them', () async {
    final service = MusicService(cache: CacheStore('music_service_b.json'));

    final album = await withServer(() => service.fetchAlbum('Ada', 'Alpha'));
    final artist = await withServer(() => service.fetchArtist('Ada'));
    final genre = await withServer(() => service.fetchGenre('Rock'));

    expect(album.tracks.map((t) => t.id), [1, 2, 3]);
    expect(artist.albums.length, 2);
    expect(genre.tracks.length, 3);
    expect(service.cachedAlbum('Ada', 'Alpha')?.tracks.length, 3);
    expect(service.cachedArtist('Ada')?.tracks.length, 3);
    expect(service.cachedGenre('Rock')?.name, 'Rock');
  });

  test('an album never opened comes from the cached album list', () async {
    final service = MusicService(cache: CacheStore('music_service_c.json'));
    await withServer(service.fetchAlbums);

    expect(service.cachedAlbum('Bob', 'Bravo')?.tracks.single.id, 4);
    expect(service.cachedAlbum('Bob', 'Nope'), isNull);
  });

  test('keeps each account apart in the cache', () async {
    final service = MusicService(cache: CacheStore('music_service_d.json'));
    await withServer(service.fetchAlbums);
    await withServer(() => service.fetchArtist('Ada'));

    await signIn('grace');

    expect(service.cachedAlbums(), isNull);
    expect(service.cachedArtist('Ada'), isNull);
  });

  test('covers are read from the session\'s own server address', () {
    final service = MusicService(cache: CacheStore('music_service_e.json'));
    expect(
      service.artUrl(
        'http://internal:8080/ocs/v2.php/apps/jukebox/api/music/tracks/12/art?v=ff00',
      ),
      'https://cloud.example/ocs/v2.php/apps/jukebox/api/music/tracks/12/art?v=ff00',
    );
    expect(service.artUrl(null), isNull);
  });
}
