import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jukebox/services/video_service.dart';
import 'package:jukebox_core/services/auth_service.dart';

import '../helpers/fake_audio_engine.dart';
import '../helpers/video_fixtures.dart';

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

  const base = '/ocs/v2.php/apps/jukebox/api/video';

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

  http.Response ok(Object body) => http.Response(
    jsonEncode(body),
    200,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );

  test('reads every video and keeps them for the next start', () async {
    final service = VideoService(cache: MemoryCacheStore());
    final requests = <http.Request>[];
    final videos = await withServer(
      service.fetchVideos,
      (req) => ok({
        'videos': [
          videoJson(1, title: 'Holiday', position: 30, watchedAt: 5),
          videoJson(2, series: 'Night Shift', season: 1, episode: 1),
          {'id': 0},
        ],
      }),
      requests,
    );
    expect(requests.single.url.path, base);
    expect(videos.map((v) => v.id), [1, 2]);
    expect(service.cachedVideos()?.map((v) => v.id), [1, 2]);
    expect(service.cachedVideo(1)?.position, 30);
  });

  test('reads a series by its slugged name', () async {
    final service = VideoService(cache: MemoryCacheStore());
    final requests = <http.Request>[];
    final episodes = await withServer(
      () => service.fetchSeries('Night Shift'),
      (req) => ok({
        'series': 'Night Shift',
        'videos': [videoJson(2, series: 'Night Shift', season: 1)],
      }),
      requests,
    );
    expect(requests.single.url.path, '$base/series/TmlnaHQgU2hpZnQ');
    expect(episodes.single.id, 2);
    expect(service.cachedSeries('Night Shift')?.single.id, 2);
  });

  test('reads a video\'s subtitles and one of them as WebVTT', () async {
    final service = VideoService(cache: MemoryCacheStore());
    final requests = <http.Request>[];
    final subs = await withServer(
      () => service.fetchSubtitles(4),
      (req) => ok({
        'subtitles': [
          {'label': 'EN', 'language': 'en', 'url': 'https://x/0'},
        ],
      }),
      requests,
    );
    expect(requests.single.url.path, '$base/4/subtitles');
    expect(subs.single.label, 'EN');

    final text = await withServer(
      () => service.fetchSubtitleText(4, 0),
      (req) => http.Response.bytes(utf8.encode(englishVtt), 200),
      requests,
    );
    expect(requests.last.url.path, '$base/4/subtitles/0');
    expect(text, englishVtt);
  });

  test('saves a place in seconds, and notes what the server keeps', () async {
    final service = VideoService(cache: MemoryCacheStore());
    await withServer(
      service.fetchVideos,
      (req) => ok({
        'videos': [videoJson(1, duration: 1000, series: 'S', season: 1)],
      }),
    );
    await withServer(
      () => service.fetchSeries('S'),
      (req) => ok({
        'series': 'S',
        'videos': [videoJson(1, duration: 1000, series: 'S', season: 1)],
      }),
    );
    var heard = 0;
    service.addListener(() => heard++);
    final requests = <http.Request>[];
    final kept = await withServer(
      () => service.saveProgress(1, 300),
      (req) => ok({'position': 300}),
      requests,
    );
    expect(requests.single.method, 'PUT');
    expect(requests.single.url.path, '$base/1/progress');
    expect(jsonDecode(requests.single.body), {'position': 300});
    expect(kept, 300);
    expect(service.cachedVideo(1)?.position, 300);
    expect(service.cachedSeries('S')?.single.position, 300);
    expect(heard, 1);

    final watched = await withServer(
      () => service.saveProgress(1, 990),
      (req) => ok({'position': null}),
    );
    expect(watched, isNull);
    expect(service.cachedVideo(1)?.watched, isTrue);
  });
}
