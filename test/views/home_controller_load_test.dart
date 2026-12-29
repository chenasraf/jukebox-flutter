import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jukebox/views/home/home_controller.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/services/server_version_service.dart';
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

  setUp(() async {
    await AuthService.instance.adoptCredentials(
      const NextcloudCredentials(
        serverUrl: 'https://cloud.example',
        loginName: 'ada',
        appPassword: 'secret',
      ),
    );
    SyncManager.instance.setOnline(true);
    ServerVersionService.instance.clear();
  });

  Future<HomeController> load(List<String> apps) async {
    final controller = HomeController();
    await http.runWithClient(
      controller.load,
      () => MockClient((req) async {
        if (req.url.path.endsWith('/core/navigation/apps')) {
          final entries = [for (final id in apps) '{"id":"$id","app":"$id"}'];
          return http.Response('{"ocs":{"data":[${entries.join(',')}]}}', 200);
        }
        return http.Response('{"ocs":{"data":{}}}', 200);
      }),
    );
    return controller;
  }

  test('shows the sections when the account has the Jukebox app', () async {
    final controller = await load(['files', 'jukebox']);

    expect(controller.isLoading, isFalse);
    expect(controller.serverAppMissing, isFalse);
  });

  test('says the app is missing when the account lacks it', () async {
    final controller = await load(['files']);

    expect(controller.isLoading, isFalse);
    expect(controller.serverAppMissing, isTrue);
  });

  test('keeps the sections when the server cannot be asked', () async {
    final controller = HomeController();
    await http.runWithClient(
      controller.load,
      () => MockClient((_) async => throw http.ClientException('offline')),
    );

    expect(controller.isLoading, isFalse);
    expect(controller.serverAppMissing, isFalse);
  });
}
