import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jukebox/services/wear_mirror_host.dart';
import 'package:jukebox_core/services/wear_link_service.dart';
import 'package:jukebox_core/services/wear_mirror_service.dart';
import 'package:jukebox_core/sync/sync_manager.dart';

/// The phone's half of the mirror: what it agrees to fetch on a watch's
/// behalf, and what it refuses to send.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const methods = MethodChannel('dev.casraf.jukebox/data_layer');
  const events = EventChannel('dev.casraf.jukebox/data_layer/events');

  final link = WearLinkService.instance;
  final host = WearMirrorHost.instance;

  final calls = <MethodCall>[];
  late _StreamHandler handler;

  void emit(String path, Map<String, dynamic> payload, {String? nodeId}) {
    handler.emit({
      'delivery': 'message',
      'path': path,
      'payload': jsonEncode(payload),
      'nodeId': nodeId ?? 'watch-1',
    });
  }

  setUp(() async {
    calls.clear();
    handler = _StreamHandler();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      ..setMockMethodCallHandler(methods, (call) async {
        calls.add(call);
        if (call.method == 'isAvailable') return true;
        return true;
      })
      ..setMockStreamHandler(events, handler);
    link.debugReset();
    WearLinkService.debugHostSupported = true;
    host.pairedNode = 'watch-1';
    await host.init();
  });

  tearDown(() async {
    host.pairedNode = null;
    await host.dispose();
    SyncManager.instance.setOnline(true);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      ..setMockMethodCallHandler(methods, null)
      ..setMockStreamHandler(events, null);
    WearLinkService.debugHostSupported = null;
    link.debugReset();
  });

  const tracks = MirrorEntity('tracks');
  var fetchFails = false;
  final fetched = <int>[];

  setUp(() {
    fetchFails = false;
    fetched.clear();
    host.registerSource(
      MirrorSource(
        entity: tracks,
        keyOf: (report) => report['album'],
        fetch: (key) async {
          if (fetchFails) throw Exception('offline');
          fetched.add(key);
          return [
            {'id': 1, 'album': key},
          ];
        },
      ),
    );
  });

  tearDown(() => host.unregisterSource(tracks));

  test('a scope report queues every source that names it', () async {
    emit(WearMirrorService.scopeReportPath, const {'album': 4});
    await pumpEventQueue();

    expect(host.debugPendingFor('watch-1'), {(entity: tracks, key: 4)});
  });

  test('a scope that names no source queues nothing', () async {
    emit(WearMirrorService.scopeReportPath, const {'artist': 9});
    await pumpEventQueue();

    expect(host.debugPendingFor('watch-1'), isEmpty);
  });

  test('a flush fetches and streams each queued snapshot', () async {
    emit(WearMirrorService.scopeReportPath, const {'album': 4});
    await pumpEventQueue();
    await host.debugFlush();

    expect(fetched, [4]);
    expect(calls.map((c) => c.method), contains('stream'));
  });

  test('a bare request falls back to the last scope the watch gave', () async {
    emit(WearMirrorService.scopeReportPath, const {'album': 4});
    await pumpEventQueue();
    await host.debugFlush();

    // A watch asking again after a wake need not repeat itself.
    emit(WearMirrorService.mirrorRequestPath, const {});
    await pumpEventQueue();

    expect(host.debugPendingFor('watch-1'), {(entity: tracks, key: 4)});
  });

  test('a watch that has said nothing is mirrored nothing', () async {
    emit(WearMirrorService.mirrorRequestPath, const {});
    await pumpEventQueue();
    host.nudge();

    expect(host.debugPendingFor('watch-1'), isEmpty);
  });

  test('an unpaired watch is answered nothing when it wakes', () async {
    // The failing case the published pairing exists for: the unpair reached
    // nobody, and the watch comes back reporting a scope as if nothing had
    // happened.
    emit(WearMirrorService.scopeReportPath, const {
      'album': 4,
    }, nodeId: 'watch-2');
    await pumpEventQueue();
    host.nudge();

    expect(host.debugPendingFor('watch-2'), isEmpty);
  });

  test('a snapshot that could not be fetched is not sent empty', () async {
    fetchFails = true;

    emit(WearMirrorService.scopeReportPath, const {'album': 4});
    await pumpEventQueue();
    await host.debugFlush();

    expect(calls.map((c) => c.method), isNot(contains('stream')));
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
