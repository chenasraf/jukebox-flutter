import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/services/wear_link_service.dart';
import 'package:jukebox_core/services/wear_mirror_service.dart';
import 'package:jukebox_core/sync/sync_ids.dart';
import 'package:jukebox_core/sync/sync_manager.dart';
import 'package:jukebox_core/sync/sync_op.dart';
import 'package:jukebox_wear/src/services/wear_mirror_client.dart';

/// The watch's half of the phone→watch mirror.
///
/// The invariant under everything here: **seed once, never mirror again, and
/// the watch is still fully correct.** A snapshot only ever saves the watch a
/// request it could have made itself, which is what turns standalone, F-Droid,
/// LTE and out-of-range watches into one case rather than four.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const methods = MethodChannel('dev.casraf.jukebox/data_layer');
  const events = EventChannel('dev.casraf.jukebox/data_layer/events');
  const secureStorage = MethodChannel(
    'plugins.it_nomads.com/flutter_secure_storage',
  );

  /// A kind of payload this suite lands, into [landed] rather than a cache.
  const entity = MirrorEntity('test_rows');

  final link = WearLinkService.instance;
  final mirror = WearMirrorService.instance;
  final client = WearMirrorClient.instance;

  final sent = <MethodCall>[];
  final storage = <String, String>{};
  final landed = <int, List<Map<String, dynamic>>>{};
  late _StreamHandler handler;

  Map<String, dynamic> snapshot(List<Map<String, dynamic>> rows) =>
      mirror.snapshot(rows, capturedAt: DateTime.fromMillisecondsSinceEpoch(1));

  void emit(
    String path,
    Map<String, dynamic> payload, {
    String delivery = 'channel',
  }) {
    handler.emit({
      'delivery': delivery,
      'path': path,
      'payload': jsonEncode(payload),
      'nodeId': 'phone-1',
    });
  }

  /// The paths the watch sent, in order — its scope reports and its requests.
  List<String> sentPaths() => [
    for (final call in sent)
      if (call.method == 'send') call.arguments['path'] as String,
  ];

  MirrorScopeReport lastReport() => MirrorScopeReport.fromJson(
    jsonDecode(sent.last.arguments['payload'] as String)
        as Map<String, dynamic>,
  );

  setUp(() async {
    sent.clear();
    storage.clear();
    landed.clear();
    handler = _StreamHandler();

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      ..setMockMethodCallHandler(methods, (call) async {
        sent.add(call);
        if (call.method == 'isAvailable') return true;
        if (call.method == 'nodes') {
          return [
            {'id': 'phone-1', 'name': 'Pixel', 'nearby': true},
          ];
        }
        return true;
      })
      ..setMockStreamHandler(events, handler)
      ..setMockMethodCallHandler(secureStorage, (call) async {
        final args = (call.arguments as Map?) ?? const {};
        switch (call.method) {
          case 'readAll':
            return Map<String, String>.from(storage);
          case 'write':
            storage[args['key'] as String] = args['value'] as String;
            return null;
          case 'delete':
            storage.remove(args['key'] as String);
            return null;
        }
        return null;
      });

    link.debugReset();
    WearLinkService.debugHostSupported = true;
    mirror.registerLander(entity, (key, rows) {
      landed[key] = rows;
      return true;
    });
    // A snapshot is landed only into a session it belongs to.
    await AuthService.instance.adoptCredentials(
      const NextcloudCredentials(
        serverUrl: 'https://cloud.example',
        loginName: 'ada',
        appPassword: 'secret',
      ),
    );
    await mirror.clear();
  });

  tearDown(() async {
    await client.debugReset();
    mirror.unregisterLander(entity);
    await AuthService.instance.logout(revoke: false);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      ..setMockMethodCallHandler(methods, null)
      ..setMockStreamHandler(events, null)
      ..setMockMethodCallHandler(secureStorage, null);
    WearLinkService.debugHostSupported = null;
    link.debugReset();
  });

  group('landing', () {
    test('a snapshot lands through the lander for its entity', () async {
      await client.start();
      await pumpEventQueue();

      emit(
        mirror.pathFor(entity, 4),
        snapshot([
          {'id': 1, 'name': 'One'},
          {'id': 2, 'name': 'Two'},
        ]),
      );
      await pumpEventQueue();

      expect(landed[4]?.map((r) => r['name']), ['One', 'Two']);
      expect(client.landedAt, isNotNull);
      expect(client.capturedAt, DateTime.fromMillisecondsSinceEpoch(1));
    });

    test('a mirror path on the wrong carrier is not landed', () async {
      await client.start();
      await pumpEventQueue();

      // `sendMessage` guarantees neither delivery nor ordering, so a snapshot
      // claiming to have arrived that way did not arrive whole.
      emit(
        mirror.pathFor(entity, 4),
        snapshot([
          {'id': 1},
        ]),
        delivery: 'message',
      );
      await pumpEventQueue();

      expect(landed, isEmpty);
      expect(client.landedAt, isNull);
    });

    test('a snapshot arriving after the session ends is dropped', () async {
      await client.start();
      await pumpEventQueue();

      // The phone coalesces for 800 ms, so a push already dispatched when the
      // unpair lands arrives at a watch that has just emptied its stores —
      // and would refill them with the account it was told to forget.
      await AuthService.instance.logout(revoke: false);

      emit(
        mirror.pathFor(entity, 4),
        snapshot([
          {'id': 1},
        ]),
      );
      await pumpEventQueue();

      expect(landed, isEmpty);
      expect(client.landedAt, isNull);
    });

    test('an entity this build cannot place is not landed', () async {
      await client.start();
      await pumpEventQueue();

      emit(
        mirror.pathFor(const MirrorEntity('from_a_newer_phone'), 4),
        snapshot([
          {'id': 1},
        ]),
      );
      await pumpEventQueue();

      expect(client.landedAt, isNull);
    });

    test('credential traffic on the link is not a snapshot', () async {
      await client.start();
      await pumpEventQueue();

      emit('/creds', const {'token': 'abc'});
      await pumpEventQueue();

      expect(client.landedAt, isNull);
    });
  });

  group('scope authority', () {
    test('the watch reports what it is showing, once per change', () async {
      await client.start();
      client.setScope('library', 1);
      await pumpEventQueue();
      sent.clear();

      // The same scope again: the phone already holds it, and re-sending would
      // only make it re-fetch something nothing has changed.
      client.setScope('library', 1);
      await client.reportScope();
      expect(sentPaths(), isEmpty);

      client.setScope('library', 9);
      await pumpEventQueue();

      expect(sentPaths(), [WearMirrorService.scopeReportPath]);
      expect(lastReport()['library'], 9);
    });

    test('every open scope is reported together', () async {
      await client.start();
      client.setScope('library', 1);
      client.setScope('playlist', 12);
      await pumpEventQueue();

      expect(lastReport().scopes, {'library': 1, 'playlist': 12});
    });

    test('closing a scope takes it out of the report', () async {
      await client.start();
      client.setScope('library', 1);
      client.setScope('playlist', 12);
      await pumpEventQueue();

      client.setScope('playlist', null);
      await pumpEventQueue();

      expect(lastReport().scopes, {'library': 1});
    });

    test('a watch with nothing open reports nothing to mirror', () async {
      await client.start();
      await pumpEventQueue();

      expect(sentPaths(), isNot(contains(WearMirrorService.scopeReportPath)));
    });

    test('an adopted scope waits to be reported', () async {
      await client.start();
      await pumpEventQueue();
      sent.clear();

      client.adoptScope(const MirrorScopeReport({'library': 3}));
      await pumpEventQueue();
      expect(sentPaths(), isEmpty);

      await client.reportScope();
      expect(sentPaths(), [WearMirrorService.scopeReportPath]);
      expect(lastReport()['library'], 3);
    });

    test('waking asks rather than waiting to be told', () async {
      await client.start();
      await pumpEventQueue();

      expect(sentPaths(), contains(WearMirrorService.mirrorRequestPath));
    });
  });

  test('a snapshot does not touch the queue holding a local write', () async {
    // The case that matters: a write still unsent while the phone is close
    // enough to push a snapshot of the same rows.
    SyncManager.instance.setOnline(false);
    SyncManager.instance.enqueue(
      SyncOp(
        uuid: SyncIds.newOpUuid(),
        entity: const SyncEntity('test_rows'),
        op: SyncOpKind.update,
        entityId: 1,
        createdAt: 0,
      ),
    );
    addTearDown(() => SyncManager.instance.reset());

    // The server's view of the row, which predates the wearer's write.
    mirror.land(
      mirror.pathFor(entity, 4),
      snapshot([
        {'id': 1},
      ]),
    );

    // The wearer's intent is the queue's, and a snapshot is not a writer of
    // it — a credential problem or a stale mirror can lose the cache, never
    // the record of what the wearer asked for.
    expect(SyncManager.instance.pendingCount.value, 1);
  });
}

class _StreamHandler extends MockStreamHandler {
  MockStreamHandlerEventSink? _sink;

  @override
  void onListen(Object? arguments, MockStreamHandlerEventSink events) =>
      _sink = events;

  @override
  void onCancel(Object? arguments) => _sink = null;

  void emit(Object? event) => _sink?.success(event);
}
