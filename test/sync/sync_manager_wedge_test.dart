import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/sync/sync_manager.dart';
import 'package:jukebox_core/sync/sync_op.dart';

import '../helpers/sync_test_entity.dart';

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
    registerTestHandler();
    await manager.reset();
    manager.setOnline(true);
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

  const createdBody = '{"id":50,"name":"Mix"}';
  const recordBody = '{"id":60,"name":"Track"}';

  final requests = <String>[];

  setUp(requests.clear);

  /// Answers like the real server: a temp (negative) id in the path names
  /// nothing it knows.
  http.Client server() => MockClient((req) async {
    requests.add('${req.method} ${req.url.path}');
    if (RegExp(r'/-\d+').hasMatch(req.url.path)) {
      return http.Response('{"message":"Not found"}', 404);
    }
    if (req.method == 'POST' && req.url.path.endsWith('/things')) {
      return http.Response(createdBody, 200);
    }
    return http.Response(recordBody, 200);
  });

  SyncOp create() => const SyncOp(
    uuid: 'create',
    entity: testEntity,
    op: SyncOpKind.create,
    tempEntityId: -1,
    body: {'name': 'Mix'},
    createdAt: 0,
  );

  SyncOp tempToggle(String uuid, {int tempId = -2}) => SyncOp(
    uuid: uuid,
    entity: testEntity,
    op: SyncOpKind.toggle,
    tempEntityId: tempId,
    createdAt: 0,
  );

  SyncOp toggleReal(String uuid) => SyncOp(
    uuid: uuid,
    entity: testEntity,
    op: SyncOpKind.toggle,
    entityId: 60,
    createdAt: 0,
  );

  test('a queue stuck behind a create that is gone drains', () async {
    final skipped = <SyncOpSkipped>[];
    final sub = manager.onSkipped.listen(skipped.add);
    addTearDown(sub.cancel);

    // Persisted from an earlier session: a toggle on a record whose create
    // never landed, and work queued behind it.
    manager.queueForTest
      ..enqueue(tempToggle('orphan'))
      ..enqueue(toggleReal('behind'));

    await http.runWithClient(manager.flushNow, server);
    await Future<void>.delayed(Duration.zero);

    expect(manager.queueForTest.all(), isEmpty);
    expect(requests, hasLength(1));
    expect(requests.single, endsWith('/things/60'));
    expect(skipped.map((s) => (s.op.uuid, s.reason)), [('orphan', 'orphaned')]);
    expect(manager.status.value, SyncStatus.idle);
  });

  test(
    'a create rejected by the server takes its follow-ups with it',
    () async {
      manager.queueForTest
        ..enqueue(
          const SyncOp(
            uuid: 'create',
            entity: testEntity,
            op: SyncOpKind.create,
            tempEntityId: -2,
            body: {'name': 'Mix'},
            createdAt: 0,
          ),
        )
        ..enqueue(tempToggle('toggle'))
        ..enqueue(toggleReal('behind'));

      final client = MockClient((req) async {
        requests.add('${req.method} ${req.url.path}');
        if (req.method == 'POST' && req.url.path.endsWith('/things')) {
          return http.Response('{}', 403);
        }
        return http.Response(recordBody, 200);
      });
      await http.runWithClient(manager.flushNow, () => client);

      expect(manager.queueForTest.all(), isEmpty);
      expect(requests, hasLength(2));
      expect(requests.last, endsWith('/things/60'));
    },
  );

  group('a stopped flush', () {
    late Duration grace;
    setUp(() {
      grace = SyncManager.stallGrace;
      SyncManager.stallGrace = const Duration(milliseconds: 200);
    });
    tearDown(() => SyncManager.stallGrace = grace);

    test('shows the changes it left once they have waited', () async {
      // A 401 holds the queue without marking a backlog or an error.
      final client = MockClient((req) async => http.Response('', 401));
      await http.runWithClient(() async {
        manager.queueForTest.enqueue(toggleReal('held'));
        await manager.flushNow();
      }, () => client);

      expect(manager.queueForTest.all(), hasLength(1));
      expect(manager.hasBacklog.value, isFalse);

      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(manager.hasBacklog.value, isTrue);
    });

    test('stays quiet when the next attempt clears it', () async {
      var status = 401;
      final client = MockClient(
        (req) async => http.Response(status == 200 ? recordBody : '', status),
      );
      await http.runWithClient(() async {
        manager.queueForTest.enqueue(toggleReal('held'));
        await manager.flushNow();
        status = 200;
        await manager.flushNow();
      }, () => client);

      expect(manager.queueForTest.all(), isEmpty);
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(manager.hasBacklog.value, isFalse);
    });
  });

  test('a change to a record created offline lands on its real id', () async {
    manager.queueForTest
      ..enqueue(create())
      ..enqueue(tempToggle('toggle', tempId: -1));

    await http.runWithClient(manager.flushNow, server);

    expect(manager.queueForTest.all(), isEmpty);
    expect(requests.where((r) => r.contains('/-')), isEmpty);
    expect(requests, [
      'POST /ocs/v2.php/apps/jukebox/api/things',
      'PUT /ocs/v2.php/apps/jukebox/api/things/50',
    ]);
  });
}
