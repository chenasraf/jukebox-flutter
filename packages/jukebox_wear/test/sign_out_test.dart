import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/services/api_client.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/sync/sync_executor.dart';
import 'package:jukebox_core/sync/sync_ids.dart';
import 'package:jukebox_core/sync/sync_manager.dart';
import 'package:jukebox_core/sync/sync_op.dart';
import 'package:jukebox_wear/src/account/sign_out_page.dart';
import 'package:jukebox_wear/src/wear_shape.dart';

/// What a sign-out owes a wearer who still has a write of their own waiting.
///
/// Every queue call goes through [WidgetTester.runAsync]. A store reads
/// its directory over a platform channel and writes over real file I/O, and
/// neither is driven to completion by the fake-async zone a `testWidgets` body
/// runs in — a `load()` awaited directly there simply never returns.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const secureStorage = MethodChannel(
    'plugins.it_nomads.com/flutter_secure_storage',
  );
  const pathProvider = MethodChannel('plugins.flutter.io/path_provider');

  final sync = SyncManager.instance;

  /// The entity the queued writes belong to. Its handler is a real request,
  /// so a 401 from the server is what decides whether a write is sent.
  const entity = SyncEntity('test_entity');

  late Directory dir;
  final storage = <String, String>{};

  setUp(() async {
    WearShape.markFrom(['round']);
    storage.clear();
    dir = await Directory.systemTemp.createTemp('wear_offline_test');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(pathProvider, (call) async => dir.path);
    messenger.setMockMethodCallHandler(secureStorage, (call) async {
      final key = call.arguments['key'] as String? ?? '';
      return switch (call.method) {
        'read' => storage[key],
        'write' => storage[key] = call.arguments['value'] as String,
        'readAll' => Map<String, String>.from(storage),
        _ => null,
      };
    });
    await AuthService.instance.adoptCredentials(
      const NextcloudCredentials(
        serverUrl: 'https://cloud.example',
        loginName: 'ada',
        appPassword: 'secret',
      ),
    );
    sync.registerHandler(entity, (op) async {
      await ApiClient.instance.delete('/test/${op.entityId}');
      return SyncResult.empty;
    });
    await sync.reset();
    sync.setOnline(true);
  });

  tearDown(() async {
    // The queue empties before the online flag comes back. Restoring it first
    // would kick a drain at a server this suite does not run, and the teardown
    // would then wait on it.
    await sync.reset();
    sync.setOnline(true);
    sync.unregisterHandler(entity);
    await dir.delete(recursive: true);
  });

  group('signing out', () {
    SyncOp queuedWrite(int itemId) => SyncOp(
      uuid: SyncIds.newOpUuid(),
      entity: entity,
      op: SyncOpKind.delete,
      entityId: itemId,
      createdAt: 0,
    );

    /// Queues [count] writes, offline so no drain reaches for a server this
    /// suite does not run — and inside [WidgetTester.runAsync], because an
    /// enqueue writes the queue file and a write started in the fake-async
    /// zone never finishes, wedging the `reset()` in teardown behind it.
    Future<void> queue(WidgetTester tester, int count) =>
        tester.runAsync(() async {
          sync.setOnline(false);
          for (var i = 1; i <= count; i++) {
            sync.enqueue(queuedWrite(i));
          }
        });

    /// The page *is* the confirmation: reaching it took a deliberate push, and
    /// the leading-edge strip it carries is the cancel a card on a crowded page
    /// could not offer.
    Future<void> pump(WidgetTester tester) async {
      tester.view.physicalSize = const Size(450, 450);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: SignOutPage())),
      );
      await tester.pump();
    }

    testWidgets('an empty queue asks and says nothing else', (tester) async {
      await pump(tester);

      expect(find.text(m.wear.signOutTitle), findsOneWidget);
      expect(find.text(m.wear.signOutBody), findsOneWidget);
      expect(find.text(m.common.logout), findsOneWidget);
      expect(find.text(m.wear.signOutAnyway), findsNothing);
    });

    testWidgets('an unsent write is said out loud first', (tester) async {
      await queue(tester, 2);
      await pump(tester);

      // A 401 happens *to* the wearer and holds the queue; this is chosen, and
      // "signed out" has to mean the account's data is off a watch that may
      // just have been handed to someone else. So the count is named, and
      // draining first is the offer rather than the only way out.
      expect(find.text(m.wear.signOutPending(2)), findsOneWidget);
      expect(find.text(m.wear.signOutWait), findsOneWidget);
      expect(find.text(m.wear.signOutAnyway), findsOneWidget);
    });

    testWidgets('choosing to wait holds the wearer there while it does', (
      tester,
    ) async {
      await queue(tester, 1);
      await pump(tester);

      // A 401 is what makes this deterministic *and* what makes it worth
      // asserting: the op is held rather than dropped, so the wait is real and
      // the watch must not sign out from under an unsent write.
      await http.runWithClient(() async {
        await tester.tap(find.text(m.wear.signOutWait));
        await tester.pump();
      }, () => MockClient((_) async => http.Response('{}', 401)));

      // The 401 arms the shared grace window before the degraded state is
      // published, and the held op arms the backlog indicator's; let both fire
      // rather than leaving a timer behind the page.
      await tester.pump(SyncManager.stallGrace + const Duration(seconds: 1));

      expect(sync.pendingCount.value, 1);
      expect(find.text(m.wear.signOutSending), findsOneWidget);
      expect(
        find.text(m.wear.signOutAnyway),
        findsNothing,
        reason:
            'the wearer has committed to waiting; the escape reappears '
            'only by leaving the page',
      );
    });
  });
}
