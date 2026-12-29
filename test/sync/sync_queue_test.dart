import 'package:flutter_test/flutter_test.dart';
import 'package:jukebox_core/services/cache_store.dart';
import 'package:jukebox_core/sync/sync_op.dart';
import 'package:jukebox_core/sync/sync_queue.dart';

const eChecklistItem = SyncEntity('checklistItem');
const eNote = SyncEntity('note');

int _seq = 0;
SyncQueue _newQueue() => SyncQueue(CacheStore('test_queue_${_seq++}.json'));

SyncOp _op({
  required String uuid,
  required SyncEntity entity,
  required SyncOpKind op,
  int? entityId,
  int? tempEntityId,
  int? parentId,
  Map<String, dynamic> body = const {},
  int createdAt = 0,
}) => SyncOp(
  uuid: uuid,
  entity: entity,
  op: op,
  entityId: entityId,
  tempEntityId: tempEntityId,
  parentId: parentId,
  body: body,
  createdAt: createdAt,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('basic enqueue/peek/pop', () {
    test('FIFO ordering', () {
      final q = _newQueue();
      q.enqueue(_op(uuid: 'a', entity: eNote, op: SyncOpKind.create));
      q.enqueue(_op(uuid: 'b', entity: eNote, op: SyncOpKind.create));
      expect(q.peek()?.uuid, 'a');
      q.pop('a');
      expect(q.peek()?.uuid, 'b');
      q.pop('b');
      expect(q.isEmpty, isTrue);
    });
  });

  group('merge — updates', () {
    test('multiple updates on same record collapse, latest fields win', () {
      final q = _newQueue();
      q.enqueue(
        _op(
          uuid: 'u1',
          entity: eNote,
          op: SyncOpKind.update,
          entityId: 1,
          body: {'title': 'A', 'content': 'X'},
        ),
      );
      q.enqueue(
        _op(
          uuid: 'u2',
          entity: eNote,
          op: SyncOpKind.update,
          entityId: 1,
          body: {'title': 'B'},
        ),
      );
      q.merge();
      expect(q.length, 1);
      final merged = q.peek()!;
      expect(merged.uuid, 'u2');
      expect(merged.body['title'], 'B');
      expect(merged.body['content'], 'X');
    });
  });

  group('merge — create + update', () {
    test('update folds into create body', () {
      final q = _newQueue();
      q.enqueue(
        _op(
          uuid: 'c',
          entity: eNote,
          op: SyncOpKind.create,
          tempEntityId: -1,
          body: {'title': 'A'},
        ),
      );
      q.enqueue(
        _op(
          uuid: 'u',
          entity: eNote,
          op: SyncOpKind.update,
          tempEntityId: -1,
          body: {'title': 'B', 'content': 'X'},
        ),
      );
      q.merge();
      expect(q.length, 1);
      expect(q.peek()!.uuid, 'c');
      expect(q.peek()!.body['title'], 'B');
      expect(q.peek()!.body['content'], 'X');
    });
  });

  group('merge — create + delete on temp', () {
    test('drops both ops', () {
      final q = _newQueue();
      q.enqueue(
        _op(uuid: 'c', entity: eNote, op: SyncOpKind.create, tempEntityId: -1),
      );
      q.enqueue(
        _op(uuid: 'd', entity: eNote, op: SyncOpKind.delete, tempEntityId: -1),
      );
      q.merge();
      expect(q.isEmpty, isTrue);
    });
  });

  group('merge — update + delete', () {
    test('drops the earlier update', () {
      final q = _newQueue();
      q.enqueue(
        _op(
          uuid: 'u',
          entity: eNote,
          op: SyncOpKind.update,
          entityId: 5,
          body: {'title': 'X'},
        ),
      );
      q.enqueue(
        _op(uuid: 'd', entity: eNote, op: SyncOpKind.delete, entityId: 5),
      );
      q.merge();
      expect(q.length, 1);
      expect(q.peek()!.uuid, 'd');
    });
  });

  group('merge — toggles', () {
    test('even count collapses to nothing', () {
      final q = _newQueue();
      for (var i = 0; i < 4; i++) {
        q.enqueue(
          _op(
            uuid: 't$i',
            entity: eChecklistItem,
            op: SyncOpKind.toggle,
            entityId: 10,
          ),
        );
      }
      q.merge();
      expect(q.isEmpty, isTrue);
    });

    test('odd count collapses to one (the most recent)', () {
      final q = _newQueue();
      for (var i = 0; i < 3; i++) {
        q.enqueue(
          _op(
            uuid: 't$i',
            entity: eChecklistItem,
            op: SyncOpKind.toggle,
            entityId: 10,
          ),
        );
      }
      q.merge();
      expect(q.length, 1);
      expect(q.peek()!.uuid, 't2');
    });

    test('toggles on two records collapse independently', () {
      final q = _newQueue();
      for (final id in [10, 20]) {
        for (var i = 0; i < 2; i++) {
          q.enqueue(
            _op(
              uuid: 't$id-$i',
              entity: eChecklistItem,
              op: SyncOpKind.toggle,
              entityId: id,
            ),
          );
        }
      }
      q.merge();
      expect(q.isEmpty, isTrue);
    });

    SyncOp itemToggle(String uuid, bool done) => _op(
      uuid: uuid,
      entity: eChecklistItem,
      op: SyncOpKind.toggle,
      entityId: 10,
      body: {'done': done},
    );

    test('item toggles ending where they started collapse to nothing', () {
      final q = _newQueue()
        ..enqueue(itemToggle('t0', true))
        ..enqueue(itemToggle('t1', false));
      q.merge();
      expect(q.isEmpty, isTrue);
    });

    test('item toggles that move the item keep the latest', () {
      final q = _newQueue()
        ..enqueue(itemToggle('t0', true))
        ..enqueue(itemToggle('t1', false))
        ..enqueue(itemToggle('t2', true));
      q.merge();
      expect(q.length, 1);
      expect(q.peek()!.uuid, 't2');
      expect(q.peek()!.body['done'], isTrue);
    });

    test('repeated item toggles to one state keep the latest', () {
      final q = _newQueue()
        ..enqueue(itemToggle('t0', true))
        ..enqueue(itemToggle('t1', true));
      q.merge();
      expect(q.length, 1);
      expect(q.peek()!.uuid, 't1');
    });
  });

  group('merge — reorders', () {
    test('keeps only the latest reorder per parent', () {
      final q = _newQueue();
      q.enqueue(
        _op(
          uuid: 'r1',
          entity: eChecklistItem,
          op: SyncOpKind.reorder,
          parentId: 1,
        ),
      );
      q.enqueue(
        _op(
          uuid: 'r2',
          entity: eChecklistItem,
          op: SyncOpKind.reorder,
          parentId: 1,
        ),
      );
      q.enqueue(
        _op(
          uuid: 'r3',
          entity: eChecklistItem,
          op: SyncOpKind.reorder,
          parentId: 2,
        ),
      );
      q.merge();
      expect(q.length, 2);
      final uuids = q.all().map((o) => o.uuid).toSet();
      expect(uuids, {'r2', 'r3'});
    });
  });

  group('merge — trash interactions', () {
    test('delete + restore cancel out', () {
      final q = _newQueue();
      q.enqueue(
        _op(uuid: 'd', entity: eNote, op: SyncOpKind.delete, entityId: 1),
      );
      q.enqueue(
        _op(uuid: 'r', entity: eNote, op: SyncOpKind.restore, entityId: 1),
      );
      q.merge();
      expect(q.isEmpty, isTrue);
    });

    test('delete + permanentDelete keeps only the permanent', () {
      final q = _newQueue();
      q.enqueue(
        _op(uuid: 'd', entity: eNote, op: SyncOpKind.delete, entityId: 1),
      );
      q.enqueue(
        _op(
          uuid: 'p',
          entity: eNote,
          op: SyncOpKind.permanentDelete,
          entityId: 1,
        ),
      );
      q.merge();
      expect(q.length, 1);
      expect(q.peek()!.uuid, 'p');
    });

    test('restore + permanentDelete keeps only the permanent', () {
      final q = _newQueue();
      q.enqueue(
        _op(uuid: 'r', entity: eNote, op: SyncOpKind.restore, entityId: 1),
      );
      q.enqueue(
        _op(
          uuid: 'p',
          entity: eNote,
          op: SyncOpKind.permanentDelete,
          entityId: 1,
        ),
      );
      q.merge();
      expect(q.length, 1);
      expect(q.peek()!.uuid, 'p');
    });

    test('archive + unarchive cancel out', () {
      final q = _newQueue();
      q.enqueue(
        _op(
          uuid: 'a',
          entity: eChecklistItem,
          op: SyncOpKind.archive,
          entityId: 1,
        ),
      );
      q.enqueue(
        _op(
          uuid: 'u',
          entity: eChecklistItem,
          op: SyncOpKind.unarchive,
          entityId: 1,
        ),
      );
      q.merge();
      expect(q.isEmpty, isTrue);
    });

    test('archive + permanentDelete keeps only the permanent', () {
      final q = _newQueue();
      q.enqueue(
        _op(
          uuid: 'a',
          entity: eChecklistItem,
          op: SyncOpKind.archive,
          entityId: 1,
        ),
      );
      q.enqueue(
        _op(
          uuid: 'p',
          entity: eChecklistItem,
          op: SyncOpKind.permanentDelete,
          entityId: 1,
        ),
      );
      q.merge();
      expect(q.length, 1);
      expect(q.peek()!.uuid, 'p');
    });

    test('unarchive + permanentDelete keeps only the permanent', () {
      final q = _newQueue();
      q.enqueue(
        _op(
          uuid: 'u',
          entity: eChecklistItem,
          op: SyncOpKind.unarchive,
          entityId: 1,
        ),
      );
      q.enqueue(
        _op(
          uuid: 'p',
          entity: eChecklistItem,
          op: SyncOpKind.permanentDelete,
          entityId: 1,
        ),
      );
      q.merge();
      expect(q.length, 1);
      expect(q.peek()!.uuid, 'p');
    });

    test('emptyTrash with nothing to collapse terminates', () {
      final q = _newQueue();
      // A second, unrelated op so the queue clears merge()'s `length < 2`
      // early-return and actually enters the fixed-point loop. Before the fix
      // the emptyTrash op — which _applyEmptyTrash never removes — made that
      // loop report progress forever, hanging the isolate on the startup flush.
      q.enqueue(
        _op(
          uuid: 'c',
          entity: eChecklistItem,
          op: SyncOpKind.create,
          tempEntityId: 1,
        ),
      );
      q.enqueue(_op(uuid: 'e', entity: eNote, op: SyncOpKind.emptyTrash));
      q.merge();
      expect(q.length, 2);
      expect(q.all().map((o) => o.uuid), containsAll(['c', 'e']));
    });

    test(
      'emptyTrash collapses queued restore/permanentDelete, then settles',
      () {
        final q = _newQueue();
        q.enqueue(
          _op(uuid: 'r', entity: eNote, op: SyncOpKind.restore, entityId: 1),
        );
        q.enqueue(_op(uuid: 'e', entity: eNote, op: SyncOpKind.emptyTrash));
        q.merge();
        expect(q.length, 1);
        expect(q.peek()!.uuid, 'e');
      },
    );
  });

  group('merge — preserves order across distinct records', () {
    test('multiple records each independently collapsed', () {
      final q = _newQueue();
      q.enqueue(
        _op(
          uuid: 'a1',
          entity: eNote,
          op: SyncOpKind.update,
          entityId: 1,
          body: {'title': 'A'},
        ),
      );
      q.enqueue(
        _op(
          uuid: 'b1',
          entity: eNote,
          op: SyncOpKind.update,
          entityId: 2,
          body: {'title': 'X'},
        ),
      );
      q.enqueue(
        _op(
          uuid: 'a2',
          entity: eNote,
          op: SyncOpKind.update,
          entityId: 1,
          body: {'title': 'B'},
        ),
      );
      q.merge();
      expect(q.length, 2);
      final byId = {for (final o in q.all()) o.entityId: o};
      expect(byId[1]!.body['title'], 'B');
      expect(byId[2]!.body['title'], 'X');
    });

    // Two records' ops alternate, so collapsing the first record shifts the
    // second record's positions.
    SyncQueue interleaved(SyncOp Function(String uuid, int record) op) =>
        _newQueue()
          ..enqueue(op('a1', 1))
          ..enqueue(op('b1', 2))
          ..enqueue(op('a2', 1))
          ..enqueue(op('b2', 2));

    test('interleaved updates each keep their latest', () {
      final q = interleaved(
        (uuid, record) => _op(
          uuid: uuid,
          entity: eNote,
          op: SyncOpKind.update,
          entityId: record,
          body: {'title': uuid, if (uuid.endsWith('1')) 'content': uuid},
        ),
      );
      q.merge();
      expect(q.all().map((o) => o.uuid), ['a2', 'b2']);
      expect(q.all().map((o) => o.body), [
        {'title': 'a2', 'content': 'a1'},
        {'title': 'b2', 'content': 'b1'},
      ]);
    });

    test('interleaved reorders each keep their latest', () {
      final q = interleaved(
        (uuid, record) => _op(
          uuid: uuid,
          entity: eChecklistItem,
          op: SyncOpKind.reorder,
          parentId: record,
        ),
      );
      q.merge();
      expect(q.all().map((o) => o.uuid), ['a2', 'b2']);
    });
  });

  group('snapshots and events', () {
    const eListening = SyncEntity('podcastListening');
    SyncOp event(String uuid, int episode) => _op(
      uuid: uuid,
      entity: eListening,
      op: SyncOpKind.event,
      entityId: episode,
    );
    SyncOp snapshot(String uuid, int episode) => _op(
      uuid: uuid,
      entity: eListening,
      op: SyncOpKind.snapshot,
      entityId: episode,
    );

    test('a run of snapshots for one record keeps only the latest', () {
      final q = _newQueue()
        ..enqueue(event('play', 1))
        ..enqueue(snapshot('p1', 1))
        ..enqueue(snapshot('p2', 1))
        ..enqueue(snapshot('p3', 1));
      expect(q.all().map((o) => o.uuid), ['play', 'p3']);
    });

    test('events keep their order and the snapshots between them', () {
      final q = _newQueue()
        ..enqueue(event('play', 1))
        ..enqueue(snapshot('p1', 1))
        ..enqueue(event('pause', 1))
        ..enqueue(event('resume', 1))
        ..enqueue(snapshot('p2', 1))
        ..enqueue(snapshot('p3', 1))
        ..enqueue(event('complete', 1));
      q.merge();
      expect(q.all().map((o) => o.uuid), [
        'play',
        'p1',
        'pause',
        'resume',
        'p3',
        'complete',
      ]);
    });

    test('another record\'s ops do not break a run', () {
      final q = _newQueue()
        ..enqueue(snapshot('a1', 1))
        ..enqueue(event('b-play', 2))
        ..enqueue(snapshot('a2', 1));
      expect(q.all().map((o) => o.uuid), ['b-play', 'a2']);
    });

    test('a queue loaded with a run collapses it on merge', () {
      final q = _newQueue()
        ..replaceAll([
          event('play', 1),
          snapshot('p1', 1),
          snapshot('p2', 1),
          event('x-play', 2),
          snapshot('p3', 1),
          event('pause', 1),
        ]);
      q.merge();
      expect(q.all().map((o) => o.uuid), ['play', 'x-play', 'p3', 'pause']);
    });

    test('events never merge with each other', () {
      final q = _newQueue()
        ..enqueue(event('pause', 1))
        ..enqueue(event('pause2', 1));
      q.merge();
      expect(q.length, 2);
    });
  });

  group('resetAttempts', () {
    test('zeroes retry counters on every queued op', () {
      final q = _newQueue();
      q.enqueue(
        _op(
          uuid: 'a',
          entity: eNote,
          op: SyncOpKind.create,
        ).copyWith(attemptCount: 5),
      );
      q.enqueue(
        _op(
          uuid: 'b',
          entity: eNote,
          op: SyncOpKind.create,
        ).copyWith(attemptCount: 2),
      );

      q.resetAttempts();

      expect(q.all().map((o) => o.attemptCount), everyElement(0));
    });

    test('preserves order and op identity', () {
      final q = _newQueue();
      q.enqueue(
        _op(
          uuid: 'a',
          entity: eNote,
          op: SyncOpKind.create,
        ).copyWith(attemptCount: 3),
      );
      q.enqueue(_op(uuid: 'b', entity: eNote, op: SyncOpKind.create));

      q.resetAttempts();

      expect(q.all().map((o) => o.uuid), ['a', 'b']);
    });
  });
}
