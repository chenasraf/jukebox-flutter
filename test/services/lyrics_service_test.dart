import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jukebox/services/lyrics_service.dart';
import 'package:jukebox_core/services/api_client.dart';
import 'package:jukebox_core/services/auth_service.dart';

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

  const base = '/ocs/v2.php/apps/jukebox/api/music/tracks';

  final timed = jsonEncode({
    'lyrics': {
      'source': 'file',
      'synced': true,
      'lines': [
        {'time': 1000, 'text': 'One'},
        {'time': 2000, 'text': 'Two'},
      ],
    },
  });

  Future<T> withServer<T>(
    Future<T> Function() body,
    List<String> requests, {
    bool offline = false,
  }) => http.runWithClient(
    body,
    () => MockClient((req) async {
      requests.add(req.url.path);
      if (offline) throw http.ClientException('offline');
      return switch (req.url.path) {
        '$base/1/lyrics' => http.Response(timed, 200),
        '$base/2/lyrics' => http.Response('{"lyrics":null}', 200),
        _ => http.Response('{"message":"Track not found"}', 404),
      };
    }),
  );

  test('reads a track\'s lyrics and keeps them for the session', () async {
    final service = LyricsService();
    final requests = <String>[];

    final lyrics = await withServer(() => service.fetch(1), requests);
    expect(lyrics?.synced, isTrue);
    expect(lyrics?.lines.map((l) => l.text), ['One', 'Two']);
    expect(service.isKnown(1), isTrue);
    expect(service.cached(1)?.lines.length, 2);

    await withServer(() => service.fetch(1), requests);
    expect(requests, ['$base/1/lyrics']);
  });

  test('asks once for a track asked for twice at the same time', () async {
    final service = LyricsService();
    final requests = <String>[];
    await withServer(
      () => Future.wait([service.fetch(1), service.fetch(1)]),
      requests,
    );
    expect(requests.length, 1);
  });

  test('a track with no lyrics has none, and is not asked for again', () async {
    final service = LyricsService();
    final requests = <String>[];
    expect(await withServer(() => service.fetch(2), requests), isNull);
    expect(service.isKnown(2), isTrue);
    await withServer(() => service.fetch(2), requests);
    expect(requests.length, 1);
  });

  test('a track the server does not know has none', () async {
    final service = LyricsService();
    final requests = <String>[];
    expect(await withServer(() => service.fetch(99), requests), isNull);
    expect(service.isKnown(99), isTrue);
  });

  test('offline it throws and asks again next time', () async {
    final service = LyricsService();
    final requests = <String>[];
    await expectLater(
      withServer(() => service.fetch(1), requests, offline: true),
      throwsA(isA<OfflineException>()),
    );
    expect(service.isKnown(1), isFalse);

    final lyrics = await withServer(() => service.fetch(1), requests);
    expect(lyrics, isNotNull);
    expect(requests.length, 2);
  });

  test('keeps each account\'s lyrics apart', () async {
    final service = LyricsService();
    final requests = <String>[];
    await withServer(() => service.fetch(1), requests);
    await AuthService.instance.adoptCredentials(
      const NextcloudCredentials(
        serverUrl: 'https://other.example',
        loginName: 'bob',
        appPassword: 'secret',
      ),
    );
    expect(service.isKnown(1), isFalse);
  });
}
