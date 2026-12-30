import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jukebox/services/playlist_service.dart';
import 'package:jukebox/services/shared_link_service.dart';
import 'package:jukebox_core/models/playlist.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/services/cache_store.dart';

import '../helpers/playlist_fixtures.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const secureStorage = MethodChannel(
    'plugins.it_nomads.com/flutter_secure_storage',
  );

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorage, (call) async => null);
  });

  setUp(
    () => AuthService.instance.adoptCredentials(
      NextcloudCredentials(
        serverUrl: 'https://cloud.example',
        loginName: 'ada',
        appPassword: 'secret',
      ),
    ),
  );

  const base = '/ocs/v2.php/apps/jukebox/api';

  Map<String, dynamic> summary(int id, {String name = 'Road trip'}) => {
    'id': id,
    'name': name,
    'description': null,
    'items': 3,
    'updated': 1,
    'lastIndex': 0,
    'rules': null,
    'shared': false,
    'ownerName': null,
  };

  Future<T> withServer<T>(
    Future<T> Function() body,
    List<http.Request> requests,
  ) => http.runWithClient(
    body,
    () => MockClient((req) async {
      requests.add(req);
      final path = req.url.path.substring(base.length);
      final Object? answer = switch ((req.method, path)) {
        ('GET', '/playlists') => playlistsJson(),
        ('GET', '/playlists/1') => roadTripJson(),
        ('POST', '/playlists') => {'playlist': summary(9, name: 'New one')},
        ('PUT', '/playlists/1') => {'playlist': summary(1, name: 'Renamed')},
        ('DELETE', '/playlists/1') => {'deleted': true},
        ('POST', '/playlists/1/items') => {'added': 2, 'playlist': summary(1)},
        ('DELETE', '/playlists/1/items/12') => {'removed': true},
        ('PUT', '/playlists/1/order') => {'ordered': true},
        _ => null,
      };
      return answer == null
          ? http.Response('{"error":"Not found"}', 404)
          : http.Response.bytes(
              utf8.encode(jsonEncode(answer)),
              200,
              headers: {'content-type': 'application/json; charset=utf-8'},
            );
    }),
  );

  String call(http.Request r) =>
      '${r.method} ${r.url.path.substring(base.length)}';
  Map<String, dynamic> body(http.Request r) =>
      jsonDecode(r.body) as Map<String, dynamic>;

  test('reads the list and a playlist, keeping both for next time', () async {
    final service = PlaylistService(cache: CacheStore('playlists_a.json'));
    final requests = <http.Request>[];

    final list = await withServer(service.fetchPlaylists, requests);
    final details = await withServer(() => service.fetchPlaylist(1), requests);

    expect(list.map((p) => p.name), ['Road trip', 'Fresh rock', 'Bob’s mix']);
    expect(details.entries.length, 7);
    expect(requests.map(call), ['GET /playlists', 'GET /playlists/1']);
    expect(requests.first.headers['Authorization'], startsWith('Basic '));
    expect(service.cachedPlaylists()?.length, 3);
    expect(service.cachedPlaylist(1)?.entries.length, 7);
  });

  test('the cache is kept per account', () async {
    final service = PlaylistService(cache: CacheStore('playlists_b.json'));
    await withServer(service.fetchPlaylists, []);
    await AuthService.instance.adoptCredentials(
      NextcloudCredentials(
        serverUrl: 'https://cloud.example',
        loginName: 'bob',
        appPassword: 'secret',
      ),
    );
    expect(service.cachedPlaylists(), isNull);
  });

  group('each change goes to its endpoint', () {
    late PlaylistService service;
    late List<http.Request> requests;

    setUp(() {
      service = PlaylistService(cache: CacheStore('playlists_c.json'));
      requests = [];
    });

    test('create, with the items to start with', () async {
      final created = await withServer(
        () => service.create(
          'New one',
          items: [
            const PlaylistItemRef(PlaylistEntryType.track, 5),
            PlaylistItemRef.chapter(9, 3),
          ],
        ),
        requests,
      );
      expect(call(requests.single), 'POST /playlists');
      expect(body(requests.single), {
        'name': 'New one',
        'items': [
          {'type': 'track', 'id': 5},
          {'type': 'chapter', 'id': '9:3'},
        ],
      });
      expect(created.id, 9);
    });

    test('rename and describe', () async {
      await withServer(() => service.update(1, name: 'Renamed'), requests);
      await withServer(() => service.update(1, description: ''), requests);
      expect(requests.map(call), ['PUT /playlists/1', 'PUT /playlists/1']);
      expect(body(requests[0]), {'name': 'Renamed'});
      expect(body(requests[1]), {'description': ''});
    });

    test('the item last played, to carry on from', () async {
      await withServer(() => service.saveLastIndex(1, 4), requests);
      expect(call(requests.single), 'PUT /playlists/1');
      expect(body(requests.single), {'lastIndex': 4});
    });

    test('delete, which drops it from the cache', () async {
      await withServer(service.fetchPlaylists, []);
      await withServer(() => service.delete(1), requests);
      expect(call(requests.single), 'DELETE /playlists/1');
      expect(service.cachedPlaylists()?.map((p) => p.id), [2, 3]);
    });

    test('add items, answering how many went in', () async {
      final added = await withServer(
        () => service.addItems(1, [
          const PlaylistItemRef(PlaylistEntryType.podcast, 40),
          const PlaylistItemRef(PlaylistEntryType.track, 6),
        ]),
        requests,
      );
      expect(call(requests.single), 'POST /playlists/1/items');
      expect(body(requests.single), {
        'items': [
          {'type': 'podcast', 'id': 40},
          {'type': 'track', 'id': 6},
        ],
      });
      expect(added, 2);
    });

    test('remove an item by its id within the playlist', () async {
      await withServer(() => service.removeItem(1, 12), requests);
      expect(call(requests.single), 'DELETE /playlists/1/items/12');
    });

    test('reorder, naming every item once', () async {
      await withServer(() => service.reorder(1, [13, 11, 12]), requests);
      expect(call(requests.single), 'PUT /playlists/1/order');
      expect(body(requests.single), {
        'itemIds': [13, 11, 12],
      });
    });
  });

  test('the share screen picks from the playlists that take items', () async {
    final playlists = PlaylistService(cache: CacheStore('playlists_d.json'));
    final share = SharedLinkService(playlists: playlists);
    final choices = await withServer(share.fetchPlaylistChoices, []);
    expect(choices.map((c) => c.name), ['Road trip']);
  });
}
