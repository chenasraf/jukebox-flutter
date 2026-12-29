import 'package:flutter_test/flutter_test.dart';
import 'package:jukebox_core/sync/sync_manager.dart';
import 'package:jukebox_core/sync/sync_op.dart';

import '../helpers/sync_test_entity.dart';

SyncOp _op({
  required String uuid,
  required SyncEntity entity,
  required SyncOpKind op,
  int? entityId,
  int? tempEntityId,
  int? parentId,
  Map<String, dynamic> body = const {},
}) => SyncOp(
  uuid: uuid,
  entity: entity,
  op: op,
  entityId: entityId,
  tempEntityId: tempEntityId,
  parentId: parentId,
  body: body,
  createdAt: 0,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final manager = SyncManager.instance;

  setUp(() async => manager.reset());
  tearDown(() async => manager.reset());

  List<SyncOp> queued() => manager.queueForTest.all().toList();

  group('dead-lettering a poison op', () {
    test('drops the op itself and emits onSkipped', () async {
      final create = _op(
        uuid: 'c',
        entity: testEntity,
        op: SyncOpKind.create,
        tempEntityId: -1,
        body: {'name': 'Aisle 8'},
      );
      manager.queueForTest.enqueue(create);

      final skipped = manager.onSkipped.first;
      manager.deadLetterForTest(create);

      expect(queued(), isEmpty);
      final event = await skipped;
      expect(event.op.uuid, 'c');
      expect(event.reason, 'exhausted');
    });

    test('does not touch unrelated ops queued behind it', () {
      final create = _op(
        uuid: 'c',
        entity: testEntity,
        op: SyncOpKind.create,
        tempEntityId: -1,
      );
      final other = _op(
        uuid: 'o',
        entity: testEntity,
        op: SyncOpKind.create,
        tempEntityId: -2,
      );
      manager.queueForTest.enqueue(create);
      manager.queueForTest.enqueue(other);

      manager.deadLetterForTest(create);

      expect(queued().map((o) => o.uuid), ['o']);
    });
  });

  group('cascade cleanup for a dead create', () {
    test('drops same-record follow-up update/delete on the temp id', () {
      final create = _op(
        uuid: 'c',
        entity: testEntity,
        op: SyncOpKind.create,
        tempEntityId: -1,
      );
      final update = _op(
        uuid: 'u',
        entity: testEntity,
        op: SyncOpKind.update,
        tempEntityId: -1,
        body: {'name': 'Renamed'},
      );
      manager.queueForTest.enqueue(create);
      manager.queueForTest.enqueue(update);

      manager.deadLetterForTest(create);

      expect(queued(), isEmpty);
    });

    test('prunes the dead id out of a reorder', () {
      final create = _op(
        uuid: 'c',
        entity: testEntity,
        op: SyncOpKind.create,
        tempEntityId: -1,
      );
      final reorder = _op(
        uuid: 'r',
        entity: testEntity,
        op: SyncOpKind.reorder,
        body: {
          'order': [
            {'id': 7, 'sortOrder': 0},
            {'id': -1, 'sortOrder': 1},
            {'id': 8, 'sortOrder': 2},
          ],
        },
      );
      manager.queueForTest.enqueue(create);
      manager.queueForTest.enqueue(reorder);

      manager.deadLetterForTest(create);

      final remaining = queued();
      expect(remaining.map((o) => o.uuid), ['r']);
      final order = (remaining.single.body['order'] as List).cast<Map>();
      expect(order.map((e) => e['id']), [7, 8]);
    });
  });
}
