import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jukebox/services/radio_service.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/models/radio.dart';
import 'package:jukebox_core/services/cache_store.dart';

import '../helpers/radio_fixtures.dart';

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
      const NextcloudCredentials(
        serverUrl: 'https://cloud.example',
        loginName: 'ada',
        appPassword: 'secret',
      ),
    ),
  );

  const base = '/ocs/v2.php/apps/jukebox/api/radio';

  Map<String, dynamic> json(String uuid, String name, {bool fav = false}) => {
    'id': 1,
    'remoteUuid': uuid,
    'name': name,
    'favicon': null,
    'rawData': null,
    'favorited': fav,
    'groups': <String>[],
  };

  Future<T> withServer<T>(
    Future<T> Function() body,
    http.Response Function(http.Request req) answer, [
    List<http.Request>? requests,
  ]) => http.runWithClient(
    body,
    () => MockClient((req) async {
      requests?.add(req);
      return answer(req);
    }),
  );

  test('reads every page of stations, by name, and keeps them', () async {
    final service = RadioService(cache: CacheStore('radio_service_a.json'));
    final requests = <http.Request>[];
    final first = [
      for (var i = 0; i < RadioService.pageSize; i++)
        json(
          '00000000-0000-0000-0000-${'$i'.padLeft(12, '0')}',
          'Station ${'$i'.padLeft(3, '0')}',
        ),
    ];
    final stations = await withServer(service.fetchStations, (req) {
      expect(req.url.path, '$base/stations');
      final offset = req.url.queryParameters['offset'];
      return http.Response(
        jsonEncode({
          'stations': offset == '0'
              ? first
              : [json(jazzUuid, 'Aardvark Jazz', fav: true)],
        }),
        200,
      );
    }, requests);

    expect(requests.map((r) => r.url.queryParameters['offset']), [
      '0',
      '${RadioService.pageSize}',
    ]);
    expect(requests.first.url.queryParameters['limit'], '200');
    expect(requests.first.headers['Authorization'], startsWith('Basic '));
    expect(stations.length, RadioService.pageSize + 1);
    expect(stations.first.name, 'Aardvark Jazz');
    expect(service.cachedStations()?.length, stations.length);
  });

  test('searches several words as one name', () async {
    final service = RadioService(cache: CacheStore('radio_service_b.json'));
    final requests = <http.Request>[];
    final found = await withServer(
      () => service.search('  smooth jazz/fm '),
      (req) => http.Response(
        jsonEncode({
          'stations': [
            {...json(jazzUuid, 'Smooth Jazz FM'), 'id': null},
          ],
        }),
        200,
      ),
      requests,
    );

    expect(
      requests.single.url.toString(),
      'https://cloud.example$base/search/smooth%20jazz%2Ffm',
    );
    expect(found.single.name, 'Smooth Jazz FM');
    expect(found.single.saved, isFalse);
    expect(await service.search('   '), isEmpty, reason: 'nothing asked');
  });

  test('adds a station with its fields and listed icon', () async {
    final service = RadioService(cache: CacheStore('radio_service_c.json'));
    service.cache.setList('stations:ada@https://cloud.example', [
      station(newsUuid, 'News Radio'),
    ], (s) => s.toJson());
    final requests = <http.Request>[];
    // A result as the search answers it, its icon in rawData.
    final result = RadioStation.fromJson({
      ...json(rockUuid, 'Rock Antenne'),
      'id': null,
      'rawData': jsonEncode({'favicon': 'https://rock.example/logo.png'}),
    });
    final saved = await withServer(
      () => service.add(result),
      (req) => http.Response(
        jsonEncode({'station': json(rockUuid, 'Rock Antenne')}),
        200,
      ),
      requests,
    );

    final req = requests.single;
    expect(req.method, 'POST');
    expect(req.url.path, '$base/stations');
    final body = jsonDecode(req.body) as Map<String, dynamic>;
    final sent = body['station'] as Map<String, dynamic>;
    expect(sent['remoteUuid'], rockUuid);
    expect(sent['name'], 'Rock Antenne');
    expect(sent['favicon'], 'https://rock.example/logo.png');
    expect(saved.saved, isTrue);
    expect(saved.listedFavicon, 'https://rock.example/logo.png');
    expect(service.cachedStations()?.map((s) => s.name), [
      'News Radio',
      'Rock Antenne',
    ]);
  });

  test('removes a station by its id', () async {
    final service = RadioService(cache: CacheStore('radio_service_d.json'));
    service.cache.setList(
      'stations:ada@https://cloud.example',
      savedStations(),
      (s) => s.toJson(),
    );
    final requests = <http.Request>[];
    await withServer(
      () => service.remove(station(newsUuid, 'News Radio')),
      (req) => http.Response(jsonEncode({'message': 'Station deleted'}), 200),
      requests,
    );

    expect(requests.single.method, 'DELETE');
    expect(requests.single.url.path, '$base/stations/$newsUuid');
    expect(service.cachedStations()?.map((s) => s.remoteUuid), [
      jazzUuid,
      rockUuid,
    ]);
  });

  test('favourites and unfavourites as the web does', () async {
    final service = RadioService(cache: CacheStore('radio_service_e.json'));
    service.cache.setList(
      'stations:ada@https://cloud.example',
      savedStations(),
      (s) => s.toJson(),
    );
    final requests = <http.Request>[];
    final news = station(newsUuid, 'News Radio');
    final updated = await withServer(
      () => service.setFavorite(news, true),
      (req) => http.Response(
        jsonEncode({'station': json(newsUuid, 'News Radio', fav: true)}),
        200,
      ),
      requests,
    );

    expect(requests.single.method, 'PUT');
    expect(requests.single.url.path, '$base/stations/$newsUuid');
    expect(jsonDecode(requests.single.body), {
      'station': {'favorited': true},
    });
    expect(updated.favorited, isTrue);
    expect(
      service
          .cachedStations()!
          .firstWhere((s) => s.remoteUuid == newsUuid)
          .favorited,
      isTrue,
    );
  });

  test('a failed favourite throws and leaves the cache alone', () async {
    final service = RadioService(cache: CacheStore('radio_service_f.json'));
    service.cache.setList(
      'stations:ada@https://cloud.example',
      savedStations(),
      (s) => s.toJson(),
    );
    await expectLater(
      withServer(
        () => service.setFavorite(station(newsUuid, 'News Radio'), true),
        (req) => http.Response('{"message":"Failed"}', 500),
      ),
      throwsA(anything),
    );
    expect(
      service
          .cachedStations()!
          .firstWhere((s) => s.remoteUuid == newsUuid)
          .favorited,
      isFalse,
    );
  });

  test('reads the song a station is on, or that it says none', () async {
    final service = RadioService(cache: CacheStore('radio_service_g.json'));
    final requests = <http.Request>[];
    final song = await withServer(
      () => service.nowPlaying(jazzUuid),
      (req) =>
          http.Response(jsonEncode({'title': ' Miles Davis - So What '}), 200),
      requests,
    );
    expect(requests.single.url.path, '$base/$jazzUuid/now-playing');
    expect(song, 'Miles Davis - So What');

    final none = await withServer(
      () => service.nowPlaying(jazzUuid),
      (req) => http.Response(jsonEncode({'title': null}), 200),
    );
    expect(none, isNull);
  });
}
