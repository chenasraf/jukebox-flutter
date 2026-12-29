import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/sync/sync_manager.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const secureStorage = MethodChannel(
    'plugins.it_nomads.com/flutter_secure_storage',
  );
  final auth = AuthService.instance;
  final requests = <http.Request>[];

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorage, (call) async => null);
  });

  setUp(() async {
    requests.clear();
    await auth.adoptCredentials(
      const NextcloudCredentials(
        serverUrl: 'https://cloud.example',
        loginName: 'ada',
        appPassword: 'secret',
      ),
    );
    SyncManager.instance.setOnline(true);
  });

  tearDown(() => SyncManager.instance.setOnline(true));

  Future<void> withServer(
    Future<void> Function() body,
    Future<http.Response> Function(http.Request) handler,
  ) => http.runWithClient(
    body,
    () => MockClient((r) {
      requests.add(r);
      return handler(r);
    }),
  );

  http.Response ocs(Object? data, {int status = 200}) => http.Response(
    jsonEncode({
      'ocs': {'meta': <String, Object?>{}, 'data': data},
    }),
    status,
    headers: {'content-type': 'application/json'},
  );

  test('fetchUserProfile reads the Nextcloud user', () async {
    await withServer(
      auth.fetchUserProfile,
      (_) async => ocs({'display-name': 'Ada', 'language': 'en_GB'}),
    );

    expect(
      requests.single.url.toString(),
      'https://cloud.example/ocs/v2.php/cloud/user',
    );
    expect(auth.displayName, 'Ada');
    expect(auth.serverLanguage, 'en');
  });
}
