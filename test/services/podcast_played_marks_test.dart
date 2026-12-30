import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:jukebox/services/podcast_service.dart';
import 'package:jukebox_core/models/podcast.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/sync/sync_manager.dart';

import '../helpers/fake_audio_engine.dart';

/// Podcast 4's episodes as the server keeps them, oldest first: 1 played, 3
/// half heard, 2 and 4 not started. Answers played marks the way the server
/// does, and notes each request.
class _Server {
  final requests = <String>[];
  final episodes = <int, Map<String, dynamic>>{
    for (final (id, day, played, position) in [
      (1, 1, true, 600),
      (2, 2, false, null),
      (3, 3, false, 300),
      (4, 4, false, null),
    ])
      id: {
        'id': id,
        'subscription_id': 4,
        'title': 'Episode $id',
        'duration': 600,
        'pub_date': '2026-12-0${day}T00:00:00+00:00',
        'played': played,
        'position': position,
      },
  };

  http.Client client() => MockClient((req) async {
    final path = req.url.path.replaceFirst('/ocs/v2.php/apps/jukebox/api', '');
    requests.add(
      '${req.method} $path${req.body.isEmpty ? '' : ' ${req.body}'}',
    );
    if (req.method == 'GET' && path == '/podcasts/subscriptions/4/episodes') {
      return _json({'episodes': episodes.values.toList().reversed.toList()});
    }
    if (req.method == 'GET' && path == '/podcasts/next') {
      return _json({
        'episodes': [
          for (final e in episodes.values)
            if (e['played'] != true && (e['position'] ?? 0) > 0) e,
        ],
      });
    }
    final mark = RegExp(r'^/podcasts/episodes/(\d+)/played$').firstMatch(path);
    if (mark != null) {
      final id = int.parse(mark.group(1)!);
      final body = (jsonDecode(req.body) as Map).cast<String, dynamic>();
      final played = body['played'] == true;
      final changed = <int>[];
      for (final e in episodes.values) {
        final covered =
            e['id'] == id || (body['upToHere'] == true && e['id'] < id);
        final settled = played
            ? e['played'] == true
            : e['played'] != true && (e['position'] ?? 0) == 0;
        if (!covered || settled) continue;
        e['played'] = played;
        e['position'] = played ? 600 : 0;
        changed.add(e['id'] as int);
      }
      return _json({'changed': changed});
    }
    return _json({'message': 'Not found'}, 404);
  });

  static http.Response _json(Object body, [int status = 200]) =>
      http.Response(jsonEncode(body), status);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const secureStorage = MethodChannel(
    'plugins.it_nomads.com/flutter_secure_storage',
  );
  final manager = SyncManager.instance;

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorage, (call) async => null);
  });

  late _Server server;
  late PodcastService service;
  late List<ListeningChange> changes;
  late List<List<int>> keptCopies;

  setUp(() async {
    await AuthService.instance.adoptCredentials(
      const NextcloudCredentials(
        serverUrl: 'https://cloud.example',
        loginName: 'ada',
        appPassword: 'secret',
      ),
    );
    await manager.reset();
    manager.setOnline(true);
    server = _Server();
    service = PodcastService(
      cache: MemoryCacheStore(),
      now: () => DateTime.utc(2026, 12, 30),
    )..registerSync();
    changes = [];
    final sub = service.listeningChanges.listen(changes.add);
    addTearDown(sub.cancel);
    keptCopies = [];
    service.onEpisodesFetched = (list) =>
        keptCopies.add([for (final e in list) e.id]);
  });

  tearDown(() async {
    await manager.reset();
    manager.setOnline(true);
  });

  /// Runs [body] against [server], then lets the queue drain.
  Future<T> online<T>(FutureOr<T> Function() body) =>
      http.runWithClient(() async {
        final result = await body();
        await pumpEventQueue();
        return result;
      }, server.client);

  Future<void> seed() => online(() async {
    await service.fetchEpisodes(4);
    await service.fetchNextEpisodes();
    server.requests.clear();
    keptCopies.clear();
  });

  PodcastEpisode cached(int id) =>
      service.cachedEpisodes(4)!.firstWhere((e) => e.id == id);

  test('marking played shows at once and reaches the server', () async {
    await seed();
    await online(() {
      service.markPlayed(cached(3), played: true);
      expect(cached(3).played, isTrue);
      expect(cached(3).inProgress, isFalse);
    });

    expect(changes.first.onServer, isFalse);

    expect(
      server.requests.first,
      'POST /podcasts/episodes/3/played '
      '{"played":true,"upToHere":false}',
    );
    expect(server.episodes[3]!['played'], isTrue);
    // Once the server has it the lists are read again.
    expect(changes.last.onServer, isTrue);
    expect(changes.last.subscriptionId, 4);
    expect(keptCopies.first, [3]);
  });

  test('a played episode leaves the continue row', () async {
    await seed();
    expect(selectContinueEpisodes(service.cachedNextEpisodes()!), isNotEmpty);
    manager.setOnline(false);
    service.markPlayed(cached(3), played: true);
    expect(selectContinueEpisodes(service.cachedNextEpisodes()!), isEmpty);
  });

  test('one started over leaves the continue row', () async {
    await seed();
    expect(selectContinueEpisodes(service.cachedNextEpisodes()!), isNotEmpty);
    manager.setOnline(false);
    service.markPlayed(cached(3), played: false);
    expect(cached(3).position, 0);
    expect(selectContinueEpisodes(service.cachedNextEpisodes()!), isEmpty);
  });

  test('up to here marks every earlier episode, and only those', () async {
    await seed();
    await online(() {
      service.markPlayed(cached(3), played: true, upToHere: true);
      expect(
        [for (final e in service.cachedEpisodes(4)!) (e.id, e.played)],
        [(4, false), (3, true), (2, true), (1, true)],
      );
    });

    expect(
      server.requests.first,
      'POST /podcasts/episodes/3/played '
      '{"played":true,"upToHere":true}',
    );
    // Episode 1 was played already, so it is neither changed nor passed on.
    expect(keptCopies.first..sort(), [2, 3]);
  });

  test(
    'the server\'s changed list marks episodes the lists left out',
    () async {
      // Episode 2's cached copy lacks its date, so only the server can tell it
      // was published before episode 3.
      await seed();
      service.cache.setList('episodes:ada@https://cloud.example:4', [
        for (final e in service.cachedEpisodes(4)!)
          e.id == 2
              ? PodcastEpisode(id: 2, subscriptionId: 4, duration: 600)
              : e,
      ], (e) => e.toJson());

      await online(() {
        service.markPlayed(cached(3), played: true, upToHere: true);
        expect(cached(2).played, isFalse);
      });

      expect(cached(2).played, isTrue);
    },
  );

  test('marking unplayed starts the episode again', () async {
    await seed();
    await online(() => service.markPlayed(cached(1), played: false));

    expect(cached(1).played, isFalse);
    expect(cached(1).position, 0);
    expect(
      server.requests.first,
      'POST /podcasts/episodes/1/played '
      '{"played":false,"upToHere":false}',
    );
  });

  test('marks made offline wait, survive a read, then go in order', () async {
    await seed();
    manager.setOnline(false);
    service.markPlayed(cached(4), played: true);
    service.markPlayed(cached(1), played: false);
    expect(server.requests, isEmpty);

    // A read while they wait keeps showing them.
    final read = await http.runWithClient(
      () => service.fetchEpisodes(4),
      server.client,
    );
    expect(
      [for (final e in read) (e.id, e.played)],
      [(4, true), (3, false), (2, false), (1, false)],
    );

    await online(() => manager.setOnline(true));

    expect(server.requests.where((r) => r.startsWith('POST')), [
      'POST /podcasts/episodes/4/played {"played":true,"upToHere":false}',
      'POST /podcasts/episodes/1/played {"played":false,"upToHere":false}',
    ]);
    expect(manager.queued(podcastPlayedEntity), isEmpty);
    // The lists are read again once, after the last mark.
    expect(changes.where((c) => c.onServer), hasLength(1));
  });
}
