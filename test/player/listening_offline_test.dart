import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/sync/sync_manager.dart';

import 'package:jukebox/player/listening_report.dart';
import 'package:jukebox/player/listening_sync.dart';

ListeningReport report(ListeningAction action, int position) => ListeningReport(
  episodeId: 1,
  guid: 'guid-1',
  action: action,
  timestamp: 1000 + position,
  position: position,
  total: 3600,
  device: 'app-test',
);

/// Listening done offline reaches the server through the sync queue once it
/// answers again: in order, with the progress in between folded to the last.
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

  setUp(() async {
    registerListeningSync();
    await manager.reset();
    await AuthService.instance.adoptCredentials(
      const NextcloudCredentials(
        serverUrl: 'https://cloud.example',
        loginName: 'ada',
        appPassword: 'secret',
      ),
    );
  });

  tearDown(() async {
    await manager.reset();
    manager.setOnline(true);
  });

  test('offline listening goes out in order once reachable', () async {
    final sent = <Map<String, dynamic>>[];
    await http.runWithClient(
      () async {
        manager.setOnline(false);
        final sender = ListeningSender();
        await sender.send(report(ListeningAction.resume, 600));
        for (var p = 605; p <= 700; p += 5) {
          await sender.send(report(ListeningAction.progress, p));
        }
        await sender.send(report(ListeningAction.pause, 754));
        expect(sent, isEmpty);
        expect(manager.pendingCount.value, 3);
        expect(sender.hasUnsent(1), isTrue);

        // Coming back online starts the flush on its own.
        manager.setOnline(true);
        for (var i = 0; i < 50 && manager.pendingCount.value > 0; i++) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }
        expect(sender.hasUnsent(1), isFalse);
      },
      () => MockClient((req) async {
        expect(req.method, 'POST');
        expect(req.url.path, '/ocs/v2.php/apps/jukebox/api/podcasts/track');
        sent.add(jsonDecode(req.body) as Map<String, dynamic>);
        return http.Response('[]', 200);
      }),
    );

    expect(
      [for (final b in sent) b['action']],
      ['resume', 'progress', 'pause'],
    );
    expect([for (final b in sent) b['position']], [600, 700, 754]);
    expect(sent.last['device'], 'app-test');
  });
}
