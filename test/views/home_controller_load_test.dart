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

  /// Loads against a server publishing [version] under
  /// `capabilities.jukebox` (none when null) and listing [apps] for the
  /// account.
  Future<HomeController> load({
    String? version,
    List<String> apps = const ['files', 'jukebox'],
  }) async {
    final controller = HomeController();
    final requests = <String>[];
    await http.runWithClient(
      controller.load,
      () => MockClient((req) async {
        requests.add(req.url.path);
        if (req.url.path.endsWith('/core/navigation/apps')) {
          final entries = [for (final id in apps) '{"id":"$id","app":"$id"}'];
          return http.Response('{"ocs":{"data":[${entries.join(',')}]}}', 200);
        }
        if (req.url.path.endsWith('/cloud/capabilities')) {
          final jukebox = version == null
              ? ''
              : '"jukebox":{"version":"$version"}';
          return http.Response(
            '{"ocs":{"data":{"version":{"string":"32.0.0"},'
            '"capabilities":{$jukebox}}}}',
            200,
          );
        }
        return http.Response('', 404);
      }),
    );
    expect(
      requests.where((p) => p.contains('/apps/jukebox/')),
      isEmpty,
      reason: 'the gate itself calls no Jukebox endpoint',
    );
    return controller;
  }

  test('a release at or past the minimum is supported', () async {
    final controller = await load(version: '1.0.0');

    expect(controller.isLoading, isFalse);
    expect(controller.support, JukeboxSupport.supported);
    expect(controller.serverAppMissing, isFalse);

    ServerVersionService.instance.clear();
    expect((await load(version: '1.4.2')).support, JukeboxSupport.supported);
  });

  test('a read moments ago is not repeated', () async {
    await load(version: '1.0.0');
    final requests = <String>[];
    final controller = HomeController();
    await http.runWithClient(
      controller.load,
      () => MockClient((req) async {
        requests.add(req.url.path);
        return http.Response('', 500);
      }),
    );

    expect(requests, isEmpty);
    expect(controller.support, JukeboxSupport.supported);
  });

  test('a development build is supported', () async {
    final controller = await load(version: '0.0.0');

    expect(controller.support, JukeboxSupport.supported);
    expect(controller.serverAppMissing, isFalse);
  });

  test('a release before the minimum asks for an update', () async {
    final controller = await load(version: '0.9.3');

    expect(controller.support, JukeboxSupport.outdated);
    expect(controller.serverAppMissing, isTrue);
  });

  test('an installed app without the capability asks for an update', () async {
    final controller = await load();

    expect(controller.support, JukeboxSupport.outdated);
    expect(controller.serverAppMissing, isTrue);
  });

  test('says the app is missing when the account lacks it', () async {
    final controller = await load(apps: ['files']);

    expect(controller.isLoading, isFalse);
    expect(controller.support, JukeboxSupport.missing);
    expect(controller.serverAppMissing, isTrue);
  });

  test('keeps the sections when the server cannot be asked', () async {
    final controller = HomeController();
    await http.runWithClient(
      controller.load,
      () => MockClient((_) async => throw http.ClientException('offline')),
    );

    expect(controller.isLoading, isFalse);
    expect(controller.support, JukeboxSupport.unknown);
    expect(controller.serverAppMissing, isFalse);
  });
}
