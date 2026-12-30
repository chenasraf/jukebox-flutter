import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jukebox/services/youtube_service.dart';
import 'package:jukebox_core/services/api_client.dart';
import 'package:jukebox_core/services/auth_service.dart';

import '../helpers/fake_audio_engine.dart';
import '../helpers/youtube_fixtures.dart';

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

  const base = '/ocs/v2.php/apps/jukebox/api/youtube';

  late YouTubeService service;
  late List<http.Request> requests;

  setUp(() {
    service = YouTubeService(cache: MemoryCacheStore());
    requests = [];
  });

  Future<T> withServer<T>(
    Future<T> Function() body,
    http.Response Function(http.Request req) answer,
  ) => http.runWithClient(
    body,
    () => MockClient((req) async {
      requests.add(req);
      return answer(req);
    }),
  );

  http.Response ok(Object body, [int status = 200]) => http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );

  Future<void> seed() => withServer(
    () async {
      await service.fetchVideos();
      await service.fetchChannels();
    },
    (req) => req.url.path.endsWith('/channels')
        ? ok({
            'channels': [youTubeChannelJson(1), youTubeChannelJson(2)],
          })
        : ok({
            'videos': [
              youTubeVideoJson(1, duration: null),
              youTubeVideoJson(2, channel: 1),
            ],
          }),
  );

  test(
    'reads the videos and channels and keeps them for the next start',
    () async {
      final videos = await withServer(
        service.fetchVideos,
        (req) => ok({
          'videos': [
            youTubeVideoJson(1, title: 'One', position: 30),
            youTubeVideoJson(2, channel: 4),
            {'id': 0, 'videoId': 'x'},
            {'id': 5},
          ],
        }),
      );
      expect(requests.single.url.path, base);
      expect(videos.map((v) => v.id), [1, 2]);
      expect(service.cachedVideos()?.map((v) => v.id), [1, 2]);
      expect(service.cachedVideo(1)?.position, 30);

      final channels = await withServer(
        service.fetchChannels,
        (req) => ok({
          'channels': [youTubeChannelJson(4, notify: true)],
        }),
      );
      expect(requests.last.url.path, '$base/channels');
      expect(channels.single.notifyNewVideos, isTrue);
      expect(service.cachedChannels()?.single.id, 4);
    },
  );

  test('adds a video by its link, newest first in what is kept', () async {
    await seed();
    final video = await withServer(
      () => service.addVideo('https://youtu.be/abcdefghijk'),
      (req) => ok(youTubeVideoJson(7, videoId: 'abcdefghijk')),
    );
    expect(requests.last.method, 'POST');
    expect(requests.last.url.path, base);
    expect(jsonDecode(requests.last.body), {
      'url': 'https://youtu.be/abcdefghijk',
    });
    expect(video.videoId, 'abcdefghijk');
    expect(service.cachedVideos()?.map((v) => v.id), [7, 1, 2]);
  });

  test('a link the server refuses comes back with what it said', () async {
    await expectLater(
      withServer(
        () => service.addVideo('https://youtu.be/nope'),
        (req) =>
            ok({'message': 'This video can’t be played outside YouTube'}, 400),
      ),
      throwsA(
        isA<ApiException>().having(
          (e) => e.serverMessage,
          'serverMessage',
          'This video can’t be played outside YouTube',
        ),
      ),
    );
  });

  test('follows a channel, kept in name order', () async {
    await seed();
    final channel = await withServer(
      () => service.followChannel('@alpha'),
      (req) => ok(youTubeChannelJson(3, title: 'Aardvark')),
    );
    expect(requests.last.method, 'POST');
    expect(requests.last.url.path, '$base/channels');
    expect(jsonDecode(requests.last.body), {'url': '@alpha'});
    expect(channel.id, 3);
    expect(service.cachedChannels()?.map((c) => c.id), [3, 1, 2]);
  });

  test('turns a channel\'s notifications on', () async {
    await seed();
    await withServer(
      () => service.setNotify(2, true),
      (req) => ok(youTubeChannelJson(2, notify: true)),
    );
    expect(requests.last.method, 'PUT');
    expect(requests.last.url.path, '$base/channels/2');
    expect(jsonDecode(requests.last.body), {'notifyNewVideos': true});
    expect(
      service.cachedChannels()?.firstWhere((c) => c.id == 2).notifyNewVideos,
      isTrue,
    );
  });

  test('unfollows a channel and removes a video', () async {
    await seed();
    await withServer(
      () => service.unfollow(1),
      (req) => ok(<String, Object>{}),
    );
    expect(requests.last.method, 'DELETE');
    expect(requests.last.url.path, '$base/channels/1');
    expect(service.cachedChannels()?.map((c) => c.id), [2]);

    await withServer(
      () => service.removeVideo(2),
      (req) => ok(<String, Object>{}),
    );
    expect(requests.last.method, 'DELETE');
    expect(requests.last.url.path, '$base/2');
    expect(service.cachedVideos()?.map((v) => v.id), [1]);
  });

  test('checks the channels and says how many videos came in', () async {
    final added = await withServer(
      service.refreshChannels,
      (req) => ok({'added': 3}),
    );
    expect(requests.single.method, 'POST');
    expect(requests.single.url.path, '$base/channels/refresh');
    expect(added, 3);
  });

  test('saves a place with the player\'s length, and notes what the server '
      'keeps', () async {
    await seed();
    var heard = 0;
    service.addListener(() => heard++);
    final kept = await withServer(
      () => service.saveProgress(1, 120, duration: 600),
      (req) => ok({'position': 120}),
    );
    expect(requests.last.method, 'PUT');
    expect(requests.last.url.path, '$base/1/progress');
    expect(jsonDecode(requests.last.body), {'position': 120, 'duration': 600});
    expect(kept, 120);
    expect(service.cachedVideo(1)?.position, 120);
    expect(service.cachedVideo(1)?.duration, 600);
    expect(heard, 1);

    final watched = await withServer(
      () => service.saveProgress(1, 590),
      (req) => ok({'position': null}),
    );
    expect(jsonDecode(requests.last.body), {'position': 590});
    expect(watched, isNull);
    expect(service.cachedVideo(1)?.watched, isTrue);
  });

  test('reads one video and keeps it in the list', () async {
    await seed();
    final video = await withServer(
      () => service.fetchVideo(1),
      (req) => ok(youTubeVideoJson(1, position: 77)),
    );
    expect(requests.last.url.path, '$base/1');
    expect(video.position, 77);
    expect(service.cachedVideo(1)?.position, 77);
  });
}
