import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:jukebox/player/playback_settings.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/services/cache_store.dart';
import 'package:jukebox_core/sync/sync_manager.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SkipIntervals.fromSettings', () {
    test('reads the podcast intervals the server holds as strings', () {
      final skips = SkipIntervals.fromSettings({
        'podcast_skip_back': '10',
        'podcast_skip_forward': '45',
        'audiobook_skip_back': '60',
      });
      expect(skips, const SkipIntervals(back: 10, forward: 45));
      expect(
        SkipIntervals.fromSettings({
          'audiobook_skip_back': '60',
        }, kind: 'audiobook'),
        const SkipIntervals(back: 60, forward: 30),
      );
    });

    test('defaults to 15 back and 30 forward when absent', () {
      expect(SkipIntervals.fromSettings({}), SkipIntervals.defaults);
      expect(SkipIntervals.defaults.back, 15);
      expect(SkipIntervals.defaults.forward, 30);
    });

    test('falls back per direction on values the settings never offer', () {
      final skips = SkipIntervals.fromSettings({
        'podcast_skip_back': '3600',
        'podcast_skip_forward': 'soon',
      });
      expect(skips, SkipIntervals.defaults);
      expect(
        SkipIntervals.fromSettings({'podcast_skip_forward': 60}),
        const SkipIntervals(back: 15, forward: 60),
      );
    });
  });

  group('PlaybackSettingsService', () {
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

    test('reads GET /settings and remembers the answer', () async {
      final cache = CacheStore('playback_settings_test.json');
      final service = PlaybackSettingsService(cache: cache);
      expect(service.cachedSkips().podcast, SkipIntervals.defaults);

      final requests = <http.Request>[];
      final skips = await http.runWithClient(
        service.fetchSkips,
        () => MockClient((req) async {
          requests.add(req);
          return http.Response(
            jsonEncode({
              'podcast_skip_back': '5',
              'podcast_skip_forward': '60',
              'audiobook_skip_back': '30',
            }),
            200,
          );
        }),
      );

      expect(requests.single.url.path, '/ocs/v2.php/apps/jukebox/api/settings');
      expect(requests.single.headers['Authorization'], startsWith('Basic '));
      expect(skips.podcast, const SkipIntervals(back: 5, forward: 60));
      expect(skips.audiobook, const SkipIntervals(back: 30, forward: 30));
      expect(service.cachedSkips(), skips);
    });
  });
}
