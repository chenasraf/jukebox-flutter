import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:jukebox_core/services/api_client.dart';

import 'package:jukebox/player/listening_report.dart';
import 'package:jukebox/player/listening_sync.dart';

import '../helpers/fake_listening.dart';

ListeningReport report(ListeningAction action, int position, {int id = 1}) =>
    ListeningReport(
      episodeId: id,
      guid: 'guid-$id',
      action: action,
      timestamp: 1000 + position,
      position: position,
      total: 3600,
      device: 'app-test',
    );

void main() {
  late FakeListeningQueue queue;
  late List<Map<String, dynamic>> posted;
  Object? failWith;

  ListeningSender sender() => ListeningSender(
    queue: queue,
    post: (body) async {
      final failure = failWith;
      if (failure != null) throw failure;
      posted.add(body);
    },
  );

  setUp(() {
    queue = FakeListeningQueue();
    posted = [];
    failWith = null;
  });

  test('a report goes to the track endpoint with every field', () async {
    final sent = await sender().send(report(ListeningAction.pause, 754));
    expect(sent, isTrue);
    expect(posted.single, {
      'id': 1,
      'guid': 'guid-1',
      'action': 'pause',
      'timestamp': 1754,
      'position': 754,
      'total': 3600,
      'device': 'app-test',
    });
  });

  test('a report that cannot reach the server waits in the queue', () async {
    failWith = const OfflineException('no route');
    final sent = await sender().send(report(ListeningAction.pause, 754));
    expect(sent, isFalse);
    expect(posted, isEmpty);
    expect(queue.queued.single.position, 754);
  });

  test('a server failing keeps the report for later', () async {
    failWith = ApiException(503, 'down');
    await sender().send(report(ListeningAction.play, 0));
    expect(queue.queued, hasLength(1));
  });

  test('a report the server refuses is not queued again', () async {
    failWith = ApiException(400, 'Invalid action');
    await sender().send(report(ListeningAction.play, 0));
    expect(queue.queued, isEmpty);
  });

  test('offline, reports queue without trying the server', () async {
    queue.online = false;
    final s = sender();
    await s.send(report(ListeningAction.play, 0));
    await s.send(report(ListeningAction.pause, 10));
    expect(posted, isEmpty);
    expect(queue.queued.map((r) => r.action), [
      ListeningAction.play,
      ListeningAction.pause,
    ]);
  });

  test('once one waits, the rest line up behind it in order', () async {
    var calls = 0;
    final s = ListeningSender(
      queue: queue,
      post: (body) async {
        // Only the first attempt fails; the server answering again must not
        // let a later report overtake it.
        if (calls++ == 0) throw const OfflineException('no route');
        posted.add(body);
      },
    );
    unawaited(s.send(report(ListeningAction.play, 0)));
    unawaited(s.send(report(ListeningAction.progress, 5)));
    await s.send(report(ListeningAction.pause, 8));
    expect(posted, isEmpty);
    expect(queue.queued.map((r) => r.action), [
      ListeningAction.play,
      ListeningAction.progress,
      ListeningAction.pause,
    ]);
  });

  test('deferred reports are queued at once', () async {
    await sender().send(report(ListeningAction.pause, 30), defer: true);
    expect(posted, isEmpty);
    expect(queue.queued, hasLength(1));
  });

  test('a progress report is a snapshot op, the rest are events', () {
    expect(report(ListeningAction.progress, 5).toSyncOp().op.name, 'snapshot');
    for (final action in [
      ListeningAction.play,
      ListeningAction.resume,
      ListeningAction.pause,
      ListeningAction.complete,
    ]) {
      expect(report(action, 5).toSyncOp().op.name, 'event');
    }
    final op = report(ListeningAction.pause, 5, id: 9).toSyncOp();
    expect(op.entity, listeningEntity);
    expect(op.entityId, 9);
    expect(op.body['position'], 5);
  });
}
