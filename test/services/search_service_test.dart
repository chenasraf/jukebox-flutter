import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jukebox/services/search_service.dart';
import 'package:jukebox_core/models/search.dart';
import 'package:jukebox_core/services/auth_service.dart';

import '../helpers/fake_audio_engine.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const secureStorage = MethodChannel(
    'plugins.it_nomads.com/flutter_secure_storage',
  );

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorage, (call) async => null);
  });

  Future<void> signIn(String login) => AuthService.instance.adoptCredentials(
    NextcloudCredentials(
      serverUrl: 'https://cloud.example',
      loginName: login,
      appPassword: 'secret',
    ),
  );

  setUp(() => signIn('ada'));

  group('search', () {
    Future<(List<SearchResult>, Uri)> run(Set<SearchKind> kinds) async {
      late Uri asked;
      final results = await http.runWithClient(
        () => SearchService(cache: MemoryCacheStore()).search('blue', kinds),
        () => MockClient((req) async {
          asked = req.url;
          return http.Response.bytes(
            utf8.encode(
              jsonEncode({
                'results': [
                  {
                    'type': 'track',
                    'id': '1',
                    'title': 'Blue in Green',
                    'subtitle': 'Miles Davis · Kind of Blue',
                    'path': '/albums/a/b',
                  },
                  {
                    'type': 'podcast',
                    'id': '2',
                    'title': 'Blue Podcast',
                    'subtitle': null,
                    'path': '/podcasts/2',
                  },
                ],
              }),
            ),
            200,
            headers: {'content-type': 'application/json; charset=utf-8'},
          );
        }),
      );
      return (results, asked);
    }

    test('asks for everything when no kind is picked', () async {
      final (results, asked) = await run({});
      expect(asked.path, '/ocs/v2.php/apps/jukebox/api/search');
      expect(asked.queryParameters['q'], 'blue');
      expect(asked.queryParameters['types'], '');
      expect(asked.queryParameters['limit'], '8');
      expect(results.map((r) => r.title), ['Blue in Green', 'Blue Podcast']);
      expect(results.last.subtitle, isNull);
    });

    test('narrows to the picked kinds', () async {
      final (_, asked) = await run({SearchKind.podcasts});
      expect(asked.queryParameters['types'], 'podcast,episode');
      expect(asked.queryParameters['limit'], '30');
    });
  });

  group('recent searches', () {
    test('keep the latest first, once each regardless of case', () {
      final service = SearchService(cache: MemoryCacheStore());
      service.remember('miles');
      service.remember('coltrane');
      expect(service.remember('Miles'), ['Miles', 'coltrane']);
      expect(service.recentSearches(), ['Miles', 'coltrane']);
    });

    test('keep only the latest few', () {
      final service = SearchService(cache: MemoryCacheStore());
      for (var i = 0; i < SearchService.recentLimit + 3; i++) {
        service.remember('query $i');
      }
      final recents = service.recentSearches();
      expect(recents, hasLength(SearchService.recentLimit));
      expect(recents.first, 'query ${SearchService.recentLimit + 2}');
    });

    test('ignore blank searches', () {
      final service = SearchService(cache: MemoryCacheStore());
      expect(service.remember('  '), isEmpty);
    });

    test('can be forgotten one at a time or all at once', () {
      final service = SearchService(cache: MemoryCacheStore());
      service.remember('a1');
      service.remember('b2');
      expect(service.forget('a1'), ['b2']);
      service.forgetAll();
      expect(service.recentSearches(), isEmpty);
    });

    test('belong to the account that made them', () async {
      final service = SearchService(cache: MemoryCacheStore());
      service.remember('ada searched');
      await signIn('grace');
      expect(service.recentSearches(), isEmpty);
      service.remember('grace searched');
      await signIn('ada');
      expect(service.recentSearches(), ['ada searched']);
    });
  });
}
