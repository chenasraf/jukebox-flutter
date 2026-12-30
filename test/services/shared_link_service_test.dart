import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jukebox/services/podcast_service.dart';
import 'package:jukebox/services/shared_link_service.dart';
import 'package:jukebox/views/share/share_link_controller.dart';
import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/podcast.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/sync/sync_manager.dart';

class _CachedPodcasts extends PodcastService {
  final List<PodcastSubscription>? cached;

  _CachedPodcasts([this.cached]);

  @override
  List<PodcastSubscription>? cachedSubscriptions() => cached;
}

http.Response _json(Object body, [int status = 200]) =>
    http.Response(jsonEncode(body), status);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const secureStorage = MethodChannel(
    'plugins.it_nomads.com/flutter_secure_storage',
  );

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorage, (call) async => null);
  });

  setUp(() async {
    await AuthService.instance.adoptCredentials(
      const NextcloudCredentials(
        serverUrl: 'https://cloud.example',
        loginName: 'ada',
        appPassword: 'secret',
      ),
    );
    SyncManager.instance.setOnline(true);
  });

  final requests = <http.Request>[];
  setUp(requests.clear);

  /// Runs [body] against a server that answers with [respond].
  Future<T> withServer<T>(
    Future<T> Function() body,
    Future<http.Response> Function(http.Request req) respond,
  ) => http.runWithClient(
    body,
    () => MockClient((req) async {
      requests.add(req);
      return respond(req);
    }),
  );

  String path(http.Request req) =>
      req.url.path.replaceFirst('/ocs/v2.php/apps/jukebox/api', '');

  Map<String, dynamic> body(http.Request req) =>
      jsonDecode(req.body) as Map<String, dynamic>;

  group('SharedLinkService', () {
    test('subscribing posts the feed address', () async {
      final service = SharedLinkService(podcasts: _CachedPodcasts());
      final result = await withServer(
        () => service.subscribePodcast('https://feeds.example.com/show'),
        (_) async => _json({
          'subscription': {'id': 7, 'title': 'Show'},
        }, 201),
      );
      expect(requests.single.method, 'POST');
      expect(path(requests.single), '/podcasts/subscriptions');
      expect(body(requests.single), {'url': 'https://feeds.example.com/show'});
      expect(result.subscription.id, 7);
      expect(result.existing, isFalse);
    });

    test('a podcast the lists already hold under that address is not '
        'posted', () async {
      final service = SharedLinkService(
        podcasts: _CachedPodcasts([
          const PodcastSubscription(id: 3, url: 'https://feeds.example.com/a'),
        ]),
      );
      final result = await withServer(
        () => service.subscribePodcast('https://feeds.example.com/a'),
        (_) async => fail('no request expected'),
      );
      expect(requests, isEmpty);
      expect(result.subscription.id, 3);
      expect(result.existing, isTrue);
    });

    test('the server answering with a podcast the lists hold marks it as '
        'already subscribed', () async {
      final service = SharedLinkService(
        podcasts: _CachedPodcasts([
          const PodcastSubscription(id: 3, url: 'https://other.example/a'),
        ]),
      );
      final result = await withServer(
        () => service.subscribePodcast('https://feeds.example.com/a'),
        (_) async => _json({
          'subscription': {'id': 3},
        }),
      );
      expect(result.existing, isTrue);
    });

    test('saving a video and following a channel post the link', () async {
      final service = SharedLinkService(podcasts: _CachedPodcasts());
      final video = await withServer(
        () => service.saveYouTubeVideo('https://youtu.be/abc'),
        (_) async => _json({'id': 11, 'title': 'A video'}),
      );
      final channel = await withServer(
        () => service.followYouTubeChannel('https://youtube.com/@someone'),
        (_) async => _json({'id': 12, 'title': 'Someone'}),
      );
      expect([for (final r in requests) path(r)], [
        '/youtube',
        '/youtube/channels',
      ]);
      expect(body(requests[0]), {'url': 'https://youtu.be/abc'});
      expect(body(requests[1]), {'url': 'https://youtube.com/@someone'});
      expect(video.id, 11);
      expect(channel.title, 'Someone');
    });

    test('playlist choices leave out shared and smart playlists', () async {
      final service = SharedLinkService(podcasts: _CachedPodcasts());
      final choices = await withServer(
        service.fetchPlaylistChoices,
        (_) async => _json({
          'playlists': [
            {'id': 1, 'name': 'Mine', 'shared': false, 'rules': null},
            {'id': 2, 'name': 'Smart', 'shared': false, 'rules': {}},
            {'id': 3, 'name': 'Theirs', 'shared': true, 'rules': null},
          ],
        }),
      );
      expect([for (final c in choices) c.name], ['Mine']);
    });

    test('a video goes in a playlist as a youtube item', () async {
      final service = SharedLinkService(podcasts: _CachedPodcasts());
      final added = await withServer(
        () => service.addYouTubeVideoToPlaylist(4, 11),
        (_) async => _json({'added': 1, 'playlist': {}}),
      );
      expect(path(requests.single), '/playlists/4/items');
      expect(body(requests.single), {
        'items': [
          {'type': 'youtube', 'id': 11},
        ],
      });
      expect(added, isTrue);
    });
  });

  group('ShareLinkController', () {
    ShareLinkController controllerFor(
      String link, [
      List<PodcastSubscription>? cached,
    ]) {
      final controller = ShareLinkController(
        Uri.parse(link),
        service: SharedLinkService(podcasts: _CachedPodcasts(cached)),
      );
      addTearDown(controller.dispose);
      return controller;
    }

    test('offers per kind what the server can do', () {
      expect(controllerFor('https://feeds.example.com/show').actions, [
        ShareAction.subscribe,
      ]);
      expect(controllerFor('https://youtu.be/abc').actions, [
        ShareAction.save,
        ShareAction.addToPlaylist,
      ]);
      expect(controllerFor('https://youtube.com/@someone').actions, [
        ShareAction.follow,
      ]);
      expect(
        controllerFor('https://youtube.com/playlist?list=PL1').actions,
        isEmpty,
      );
      expect(controllerFor('https://example.com/a.m3u').actions, isEmpty);
      expect(controllerFor('https://example.com/').actions, isEmpty);
    });

    test('subscribing answers the podcast and says so', () async {
      final controller = controllerFor('https://feeds.example.com/show');
      final podcast = await withServer(
        controller.subscribe,
        (_) async => _json({
          'subscription': {'id': 7},
        }, 201),
      );
      expect(podcast?.id, 7);
      expect(controller.isDone(ShareAction.subscribe), isTrue);
      expect(controller.message, m.share.subscribed);
      expect(controller.busy, isNull);
    });

    test('an existing subscription is opened as it is', () async {
      final controller = controllerFor('https://feeds.example.com/show', [
        const PodcastSubscription(id: 2, url: 'https://feeds.example.com/show'),
      ]);
      final podcast = await withServer(
        controller.subscribe,
        (_) async => fail('no request expected'),
      );
      expect(podcast?.id, 2);
      expect(controller.message, m.share.alreadySubscribed);
    });

    test('the server explaining a failure is shown as it said it', () async {
      final controller = controllerFor('https://feeds.example.com/show');
      final podcast = await withServer(
        controller.subscribe,
        (_) async => _json({'error': 'Failed to parse feed'}, 400),
      );
      expect(podcast, isNull);
      expect(controller.error, 'Failed to parse feed');
      expect(controller.isDone(ShareAction.subscribe), isFalse);
      expect(controller.busy, isNull);
    });

    test('an unreachable server says the action needs it', () async {
      final controller = controllerFor('https://youtu.be/abc');
      await withServer(
        controller.save,
        (_) async => throw http.ClientException('Connection refused'),
      );
      expect(controller.error, m.share.needsServer);
      expect(controller.isDone(ShareAction.save), isFalse);
    });

    test('a failure without a readable reason falls back to a plain '
        'one', () async {
      final controller = controllerFor('https://youtube.com/@someone');
      await withServer(
        controller.follow,
        (_) async => http.Response('<html>Bad gateway</html>', 502),
      );
      expect(controller.error, m.share.failed);
    });

    test('following a channel says so', () async {
      final controller = controllerFor('https://youtube.com/@someone');
      await withServer(
        controller.follow,
        (_) async => _json({'id': 5, 'title': 'Someone'}),
      );
      expect(controller.isDone(ShareAction.follow), isTrue);
      expect(controller.message, m.share.following);
    });

    test('adding to a playlist saves the video once, then adds it', () async {
      final controller = controllerFor('https://youtu.be/abc');
      Future<http.Response> server(http.Request req) async =>
          switch (path(req)) {
            '/youtube' => _json({'id': 11}),
            '/playlists' => _json({
              'playlists': [
                {'id': 4, 'name': 'Road trip', 'shared': false},
              ],
            }),
            '/playlists/4/items' => _json({'added': 1}),
            _ => http.Response('', 404),
          };
      final choices = await withServer(controller.playlistChoices, server);
      expect(controller.isDone(ShareAction.save), isTrue);
      await withServer(() => controller.addToPlaylist(choices!.single), server);
      await withServer(controller.playlistChoices, server);

      expect([for (final r in requests) path(r)], [
        '/youtube',
        '/playlists',
        '/playlists/4/items',
        '/playlists',
      ]);
      expect(controller.isDone(ShareAction.addToPlaylist), isTrue);
    });

    test('adding to a playlist says where it went', () async {
      final controller = controllerFor('https://youtu.be/abc');
      Future<http.Response> server(http.Request req) async =>
          switch (path(req)) {
            '/youtube' => _json({'id': 11}),
            '/playlists' => _json({
              'playlists': [
                {'id': 4, 'name': 'Road trip'},
              ],
            }),
            _ => _json({'added': 1}),
          };
      final choices = await withServer(controller.playlistChoices, server);
      await withServer(() => controller.addToPlaylist(choices!.single), server);
      expect(controller.message, m.share.addedTo('Road trip'));
    });

    test('a playlist that skips the video reports a failure', () async {
      final controller = controllerFor('https://youtu.be/abc');
      Future<http.Response> server(http.Request req) async =>
          switch (path(req)) {
            '/youtube' => _json({'id': 11}),
            '/playlists' => _json({
              'playlists': [
                {'id': 4, 'name': 'Road trip'},
              ],
            }),
            _ => _json({'added': 0}),
          };
      final choices = await withServer(controller.playlistChoices, server);
      await withServer(() => controller.addToPlaylist(choices!.single), server);
      expect(controller.error, m.share.failed);
    });
  });
}
