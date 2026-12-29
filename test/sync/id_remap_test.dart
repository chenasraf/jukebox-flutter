import 'package:flutter_test/flutter_test.dart';
import 'package:jukebox_core/services/cache_store.dart';
import 'package:jukebox_core/sync/id_remap.dart';
import 'package:jukebox_core/sync/sync_op.dart';

const eCategory = SyncEntity('category');
const eChecklistItem = SyncEntity('checklistItem');
const eLabel = SyncEntity('label');
const eNote = SyncEntity('note');
const ePhoto = SyncEntity('photo');
const eStore = SyncEntity('store');

SyncOp _op({
  String uuid = 'u',
  required SyncOpKind kind,
  int? entityId,
  int? tempEntityId,
}) => SyncOp(
  uuid: uuid,
  entity: eChecklistItem,
  op: kind,
  entityId: entityId,
  tempEntityId: tempEntityId,
  createdAt: 0,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('IdRemap.rewrite', () {
    test('no-op when there is no temp id', () {
      final remap = IdRemap(CacheStore('test_remap.json'));
      final op = _op(kind: SyncOpKind.update, entityId: 5);
      expect(identical(remap.rewrite(op), op), isTrue);
    });

    test('no-op when temp id is unbound', () {
      final remap = IdRemap(CacheStore('test_remap.json'));
      final op = _op(kind: SyncOpKind.update, tempEntityId: -1);
      final out = remap.rewrite(op);
      expect(out.entityId, isNull);
      expect(out.tempEntityId, -1);
    });

    test('binds and rewrites a temp id to a real one', () {
      final remap = IdRemap(CacheStore('test_remap.json'));
      remap.bind(eChecklistItem, -7, 42);
      final op = _op(kind: SyncOpKind.update, tempEntityId: -7);
      final out = remap.rewrite(op);
      expect(out.entityId, 42);
      expect(out.tempEntityId, -7);
    });

    test('does not cross entity types', () {
      final remap = IdRemap(CacheStore('test_remap.json'));
      remap.bind(eNote, -7, 99);
      final op = _op(kind: SyncOpKind.update, tempEntityId: -7);
      final out = remap.rewrite(op);
      expect(out.entityId, isNull);
    });

    test('forget removes a binding', () {
      final remap = IdRemap(CacheStore('test_remap.json'));
      remap.bind(eChecklistItem, -3, 30);
      remap.forget(eChecklistItem, -3);
      final op = _op(kind: SyncOpKind.delete, tempEntityId: -3);
      expect(remap.rewrite(op).entityId, isNull);
    });
  });

  group('IdRemap.rewrite — reorder bodies', () {
    SyncOp reorder(SyncEntity entity, List<int> ids) => SyncOp(
      uuid: 'r',
      entity: entity,
      op: SyncOpKind.reorder,
      body: {
        'order': [
          for (var i = 0; i < ids.length; i++) {'id': ids[i], 'sortOrder': i},
        ],
      },
      createdAt: 0,
    );

    List<int> ids(SyncOp op) => [
      for (final e in op.body['order'] as List) (e as Map)['id'] as int,
    ];

    for (final entity in [eCategory, eStore, eLabel, ePhoto]) {
      test('remaps bound temp ids in a ${entity.name} reorder', () {
        final remap = IdRemap(CacheStore('test_remap.json'));
        remap.bind(entity, -4, 44);
        final out = remap.rewrite(reorder(entity, [3, -4, -9]));
        expect(ids(out), [3, 44, -9]);
        expect(
          [for (final e in out.body['order'] as List) (e as Map)['sortOrder']],
          [0, 1, 2],
        );
      });
    }

    test('resolves against the reorder\'s own entity', () {
      final remap = IdRemap(CacheStore('test_remap.json'));
      remap.bind(eStore, -4, 44);
      final op = reorder(eCategory, [-4]);
      expect(identical(remap.rewrite(op), op), isTrue);
    });
  });
}
