import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:jukebox/downloads/download_manager.dart';
import 'package:jukebox/downloads/stream_links.dart';
import 'package:jukebox_core/models/podcast.dart';
import 'package:jukebox_core/services/api_client.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/sync/sync_manager.dart';

import '../helpers/fake_downloads.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory root;
  late FakeTransport native;
  late FakeTransport inApp;
  final built = <DownloadManager>[];

  setUp(() {
    root = Directory.systemTemp.createTempSync('signed_links');
    native = FakeTransport(waitsForWifi: true, persistsJobs: true);
    inApp = FakeTransport();
  });
  tearDown(() async {
    for (final manager in built) {
      await pumpEventQueue();
      await manager.flush();
      manager.dispose();
    }
    built.clear();
    root.deleteSync(recursive: true);
  });

  Future<DownloadManager> loaded(StreamLinkSigner? sign) async {
    final manager = buildDownloads(
      root: root,
      transport: native,
      fallback: inApp,
      signLink: sign,
    );
    built.add(manager);
    await manager.load();
    return manager;
  }

  SignedLink link(int n) => SignedLink(
    Uri.parse(
      'https://cloud.example/ocs/v2.php/apps/jukebox/api/stream-links/t$n',
    ),
    DateTime.utc(2026, 12, 29, 18),
  );

  test(
    'the platform\'s task gets a fresh signed link and no sign-in',
    () async {
      final asked = <int>[];
      final manager = await loaded((episode) async {
        asked.add(episode.id);
        // Not handed to the platform until the link is in hand.
        expect(native.started, isEmpty);
        return link(asked.length);
      });
      await manager.download(downloadEpisode(5));

      expect(asked, [5]);
      final job = native.started.single;
      expect(job.uri, link(1).uri);
      expect(job.headers, isEmpty);
      expect(job.headers.containsKey('Authorization'), isFalse);
      expect(inApp.started, isEmpty);
    },
  );

  test('an expired link is swapped for a fresh one and the task enqueued '
      'again', () async {
    var n = 0;
    final manager = await loaded((_) async => link(++n));
    await manager.download(downloadEpisode(5));
    native.fail(native.started.single, statusCode: 401);
    await pumpEventQueue();

    expect(native.started, hasLength(2));
    expect(native.started.last.uri, link(2).uri);
    expect(native.started.last.headers, isEmpty);
    expect(manager.statusOf(5).failed, isFalse);
    expect(manager.pending.single.id, 5);
  });

  test('a server refusing every link fails the download in the end', () async {
    var n = 0;
    final manager = await loaded((_) async => link(++n));
    await manager.download(downloadEpisode(5));
    for (var i = 0; i < 5; i++) {
      native.fail(native.started.last, statusCode: 401);
      await pumpEventQueue();
    }
    expect(native.started, hasLength(4));
    expect(manager.statusOf(5).failed, isTrue);
  });

  test('a server without signed links downloads in the app instead, never '
      'handing the platform the sign-in', () async {
    var asked = 0;
    final manager = await loaded((_) async {
      asked++;
      throw const StreamLinksUnavailable(404);
    });
    await manager.download(downloadEpisode(5));
    await manager.download(downloadEpisode(6));

    expect(native.started, isEmpty);
    expect(inApp.started.map((j) => j.id), [endsWith('-5'), endsWith('-6')]);
    expect(inApp.started.first.headers['Authorization'], 'Basic abc');
    expect(asked, 1);

    inApp.finish(inApp.started.first, [1, 2, 3], contentType: 'audio/mpeg');
    await pumpEventQueue();
    for (var i = 0; i < 100 && !manager.isDownloaded(5); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    expect(manager.isDownloaded(5), isTrue);
  });

  test('no link while offline fails the download rather than queueing the '
      'sign-in', () async {
    final manager = await loaded((_) async => throw const OfflineException());
    await manager.download(downloadEpisode(5));
    expect(native.started, isEmpty);
    expect(inApp.started, isEmpty);
    expect(manager.statusOf(5).failed, isTrue);
  });

  group('asking the server', () {
    const secureStorage = MethodChannel(
      'plugins.it_nomads.com/flutter_secure_storage',
    );

    setUp(() async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(secureStorage, (call) async => null);
      await AuthService.instance.adoptCredentials(
        const NextcloudCredentials(
          serverUrl: 'https://cloud.example',
          loginName: 'ada',
          appPassword: 'secret',
        ),
      );
      SyncManager.instance.setOnline(true);
    });

    const episode = PodcastEpisode(id: 42);

    test('posts the episode and reads the link', () async {
      late http.Request sent;
      final signed = await http.runWithClient(
        () => signEpisodeLink(episode),
        () => MockClient((request) async {
          sent = request;
          return http.Response(
            jsonEncode({
              'ocs': {
                'meta': {'status': 'ok', 'statuscode': 200},
                'data': {
                  'url':
                      'https://cloud.example/ocs/v2.php/apps/jukebox/api/stream-links/abc',
                  'expires': 1798583400,
                },
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
      );
      expect(sent.method, 'POST');
      expect(sent.url.path, endsWith('/apps/jukebox/api/stream-links'));
      expect(jsonDecode(sent.body), {'kind': 'podcast', 'item': '42'});
      expect(signed.uri.path, endsWith('/stream-links/abc'));
      expect(
        signed.expires,
        DateTime.fromMillisecondsSinceEpoch(1798583400000, isUtc: true),
      );
    });

    for (final status in [404, 405]) {
      test('a $status says the server has no links to give', () async {
        await expectLater(
          http.runWithClient(
            () => signEpisodeLink(episode),
            () => MockClient((_) async => http.Response('', status)),
          ),
          throwsA(isA<StreamLinksUnavailable>()),
        );
      });
    }
  });
}
