import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jukebox/services/podcast_service.dart';
import 'package:jukebox_core/models/podcast.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/services/cache_store.dart';
import 'package:jukebox_core/sync/sync_manager.dart';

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

  setUp(() async {
    await signIn('ada');
    SyncManager.instance.setOnline(true);
  });

  Future<T> withServer<T>(
    Future<T> Function() body,
    List<http.Request> requests,
  ) => http.runWithClient(
    body,
    () => MockClient((req) async {
      requests.add(req);
      final path = req.url.path;
      if (path.endsWith('/podcasts/subscriptions')) {
        return http.Response(
          jsonEncode({
            'subscriptions': [
              {'id': 4, 'title': 'One', 'favorited': false, 'groups': []},
            ],
          }),
          200,
        );
      }
      if (path.endsWith('/podcasts/next')) {
        return http.Response(
          jsonEncode({
            'episodes': [
              {'id': 8, 'played': false, 'position': 30, 'duration': 90},
            ],
          }),
          200,
        );
      }
      if (path.endsWith('/podcasts/subscriptions/4/episodes')) {
        return http.Response(jsonEncode({'episodes': []}), 200);
      }
      if (path.endsWith('/podcasts/subscriptions/4') && req.method == 'PUT') {
        final body = jsonDecode(req.body) as Map<String, dynamic>;
        return http.Response(
          jsonEncode({
            'id': 4,
            'title': 'One',
            'episode_order': body['episodeOrder'] ?? 'newest',
            'hide_played': body['hidePlayed'] ?? false,
          }),
          200,
        );
      }
      if (path.endsWith('/podcasts/episodes/8/details')) {
        return http.Response(
          jsonEncode({'notes': '<p>Hi</p>', 'chapters': []}),
          200,
        );
      }
      return http.Response('', 404);
    }),
  );

  test('reads the endpoints and caches the lists', () async {
    final service = PodcastService(cache: CacheStore('podcast_service_a.json'));
    final requests = <http.Request>[];

    final subs = await withServer(service.fetchSubscriptions, requests);
    final next = await withServer(service.fetchNextEpisodes, requests);
    final notes = await withServer(() => service.fetchShowNotes(8), requests);

    expect(subs.single.title, 'One');
    expect(next.single.inProgress, isTrue);
    expect(notes, '<p>Hi</p>');
    expect(
      requests.map((r) => r.url.path),
      everyElement(startsWith('/ocs/v2.php/apps/jukebox/api/podcasts/')),
    );
    expect(requests.first.headers['Authorization'], startsWith('Basic '));
    expect(service.cachedSubscriptions()?.single.id, 4);
    expect(service.cachedNextEpisodes()?.single.id, 8);
  });

  test('keeps each account apart in the cache', () async {
    final service = PodcastService(cache: CacheStore('podcast_service_b.json'));
    await withServer(service.fetchSubscriptions, []);

    await signIn('grace');

    expect(service.cachedSubscriptions(), isNull);
  });

  test('saves only the settings asked for', () async {
    final service = PodcastService(cache: CacheStore('podcast_service_c.json'));
    final requests = <http.Request>[];

    final updated = await withServer(
      () => service.updateSettings(4, hidePlayed: true),
      requests,
    );

    expect(jsonDecode(requests.single.body), {'hidePlayed': true});
    expect(updated.hidePlayed, isTrue);
    expect(updated.episodeOrder, EpisodeOrder.newest);
  });

  group('recordListening', () {
    const a = PodcastEpisode(id: 1, guid: 'a', subscriptionId: 4, duration: 90);
    const b = PodcastEpisode(id: 2, guid: 'b', subscriptionId: 4, duration: 90);
    const other = PodcastEpisode(id: 9, subscriptionId: 5, position: 10);

    PodcastService seeded(String file) {
      final service = PodcastService(cache: CacheStore(file));
      service.cache.setList('episodes:ada@https://cloud.example:4', [
        a,
        b,
      ], (e) => e.toJson());
      service.cache.setList('next:ada@https://cloud.example', [
        b,
        other,
      ], (e) => e.toJson());
      return service;
    }

    test('moves the episode on in its podcast\'s cached list', () async {
      final service = seeded('podcast_service_d.json');
      final changes = <ListeningChange>[];
      service.listeningChanges.listen(changes.add);
      service.recordListening(a, position: 30, played: false, at: 500);
      await pumpEventQueue();
      final listed = service.cachedEpisodes(4)!.firstWhere((e) => e.id == 1);
      expect(listed.position, 30);
      expect(listed.lastPlayedAt, 500);
      expect(changes.single.onServer, isFalse);
      expect(changes.single.subscriptionId, 4);
    });

    test('an episode in progress takes its podcast\'s continue place', () {
      final service = seeded('podcast_service_e.json');
      service.recordListening(a, position: 30, played: false, at: 500);
      expect(service.cachedNextEpisodes()!.map((e) => e.id), [1, 9]);
      expect(selectContinueEpisodes(service.cachedNextEpisodes()!).first.id, 1);
    });

    test('a finished episode leaves the continue row', () {
      final service = seeded('podcast_service_f.json');
      service.recordListening(b, position: 90, played: true, at: 500);
      final next = service.cachedNextEpisodes()!;
      expect(selectContinueEpisodes(next).map((e) => e.id), [9]);
    });

    test('finds a fuller cached copy of a kept episode', () {
      final service = seeded('podcast_service_g.json');
      const kept = PodcastEpisode(id: 2, subscriptionId: 4);
      expect(service.cachedEpisode(kept)?.guid, 'b');
    });
  });

  group('coverUrlOnServer', () {
    test('points the cover at the signed-in address', () {
      expect(
        coverUrlOnServer(
          'http://internal:8080/ocs/v2.php/apps/jukebox/api/podcasts/'
          'subscriptions/4/cover?v=abc',
        ),
        'https://cloud.example/ocs/v2.php/apps/jukebox/api/podcasts/'
        'subscriptions/4/cover?v=abc',
      );
    });

    test('leaves other addresses and no cover alone', () {
      expect(
        coverUrlOnServer('https://cdn.example/a.jpg'),
        'https://cdn.example/a.jpg',
      );
      expect(coverUrlOnServer(null), isNull);
      expect(coverUrlOnServer(''), isNull);
    });
  });
}
