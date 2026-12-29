import 'package:jukebox_core/services/cache_store.dart';
import 'package:jukebox_core/sync/sync_op.dart';

/// Persistent FIFO of pending sync operations.
///
/// Ordering within an entity is preserved exactly; `merge()` collapses
/// redundant ops on the same record.
class SyncQueue {
  final CacheStore _store;
  final List<SyncOp> _ops = [];

  SyncQueue(this._store);

  static const _key = 'ops';

  Future<void> load() async {
    await _store.load();
    final stored =
        _store.getList<SyncOp>(_key, (j) => SyncOp.fromJson(j)) ?? const [];
    _ops
      ..clear()
      ..addAll(stored);
  }

  void _persist() => _store.setList(_key, _ops, (op) => op.toJson());

  List<SyncOp> all() => List.unmodifiable(_ops);

  int get length => _ops.length;
  bool get isEmpty => _ops.isEmpty;

  SyncOp? peek() => _ops.isEmpty ? null : _ops.first;

  /// Adds [op] at the end. A [SyncOpKind.snapshot] takes the place of one
  /// for the same record that nothing else for it has followed, so a stream
  /// of them made offline keeps one op rather than piling up.
  void enqueue(SyncOp op) {
    if (op.op == SyncOpKind.snapshot) {
      final last = _ops.lastIndexWhere((o) => _sameRecord(o, op));
      if (last >= 0 && _ops[last].op == SyncOpKind.snapshot) {
        _ops.removeAt(last);
      }
    }
    _ops.add(op);
    _persist();
  }

  static bool _sameRecord(SyncOp a, SyncOp b) =>
      a.entity == b.entity &&
      a.parentId == b.parentId &&
      a.effectiveEntityId == b.effectiveEntityId;

  void pop(String uuid) {
    _ops.removeWhere((o) => o.uuid == uuid);
    _persist();
  }

  void update(SyncOp op) {
    final i = _ops.indexWhere((o) => o.uuid == op.uuid);
    if (i == -1) return;
    _ops[i] = op;
    _persist();
  }

  /// Clears the retry counter on every queued op. Called when connectivity is
  /// restored so a new online session starts with a full retry budget instead
  /// of inheriting attempts spent during earlier flaky periods.
  void resetAttempts() {
    var changed = false;
    for (var i = 0; i < _ops.length; i++) {
      if (_ops[i].attemptCount != 0) {
        _ops[i] = _ops[i].copyWith(attemptCount: 0);
        changed = true;
      }
    }
    if (changed) _persist();
  }

  Future<void> clear() async {
    _ops.clear();
    await _store.clear();
  }

  /// Replace the queue contents from a (possibly mutated) snapshot. Used by
  /// merging and id-remap rewriting at flush time.
  void replaceAll(Iterable<SyncOp> ops) {
    _ops
      ..clear()
      ..addAll(ops);
    _persist();
  }

  /// Find ops referencing a specific (entity, id) — used by controllers to
  /// detect already-queued mutations on a record they're rendering.
  Iterable<SyncOp> forRecord(SyncEntity entity, int id) =>
      _ops.where((o) => o.entity == entity && o.effectiveEntityId == id);

  /// Collapse redundant ops in-place, preserving order across distinct
  /// records. Returns the number of ops removed.
  int merge() {
    if (_ops.length < 2) return 0;

    final before = _ops.length;
    final result = <SyncOp>[];

    // Copy into result, then collapse. Rules may cancel non-adjacent ops on
    // the same record, so we rewrite result in place rather than regrouping.
    for (final op in _ops) {
      result.add(op);
    }

    // Apply rules. We iterate to a fixed point so chained collapses settle.
    bool changed = true;
    while (changed) {
      changed = false;
      changed = _applyEmptyTrash(result) || changed;
      changed = _applyDeletePairs(result) || changed;
      changed = _applyArchivePairs(result) || changed;
      changed = _applyTogglePairs(result) || changed;
      changed = _applyUpdateCollapse(result) || changed;
      changed = _applyReorderCollapse(result) || changed;
      changed = _applyCreateFolds(result) || changed;
      changed = _applySnapshotRuns(result) || changed;
    }

    _ops
      ..clear()
      ..addAll(result);
    _persist();
    return before - _ops.length;
  }

  bool _applyEmptyTrash(List<SyncOp> ops) {
    bool changed = false;
    for (var i = 0; i < ops.length; i++) {
      final op = ops[i];
      if (op.op != SyncOpKind.emptyTrash) continue;
      final before = ops.length;
      ops.removeWhere(
        (o) =>
            o.uuid != op.uuid &&
            o.entity == op.entity &&
            (o.op == SyncOpKind.restore ||
                o.op == SyncOpKind.permanentDelete) &&
            o.parentId == op.parentId,
      );
      // Only signal `changed` when something actually collapsed: the
      // emptyTrash op is never removed here, so an unconditional `changed`
      // spun merge()'s fixed-point loop forever on a lone emptyTrash op.
      if (ops.length != before) changed = true;
    }
    return changed;
  }

  bool _applyDeletePairs(List<SyncOp> ops) {
    bool changed = false;
    for (var i = 0; i < ops.length; i++) {
      final a = ops[i];
      if (a.op != SyncOpKind.delete) continue;
      // delete + restore on same record → drop both
      final restoreIdx = ops.indexWhere(
        (b) =>
            b != a &&
            b.entity == a.entity &&
            b.effectiveEntityId == a.effectiveEntityId &&
            b.op == SyncOpKind.restore,
        i + 1,
      );
      if (restoreIdx != -1) {
        ops.removeAt(restoreIdx);
        ops.remove(a);
        changed = true;
        return true;
      }
      // delete + permanentDelete → keep only permanentDelete
      final permIdx = ops.indexWhere(
        (b) =>
            b != a &&
            b.entity == a.entity &&
            b.effectiveEntityId == a.effectiveEntityId &&
            b.op == SyncOpKind.permanentDelete,
        i + 1,
      );
      if (permIdx != -1) {
        ops.remove(a);
        changed = true;
        return true;
      }
      // update + delete → drop the update (earlier update on same record).
      for (var j = 0; j < ops.length; j++) {
        if (j == i) continue;
        final b = ops[j];
        if (b.op == SyncOpKind.update &&
            b.entity == a.entity &&
            b.effectiveEntityId == a.effectiveEntityId) {
          ops.removeAt(j);
          changed = true;
          return true;
        }
      }
      // create (temp) + delete → drop both (never reaches server)
      for (var j = 0; j < ops.length; j++) {
        if (j == i) continue;
        final b = ops[j];
        if (b.op == SyncOpKind.create &&
            b.entity == a.entity &&
            b.tempEntityId != null &&
            (a.tempEntityId == b.tempEntityId ||
                a.effectiveEntityId == b.tempEntityId)) {
          ops.removeAt(j);
          // recompute index for `a`
          final aIdx = ops.indexOf(a);
          if (aIdx != -1) ops.removeAt(aIdx);
          changed = true;
          return true;
        }
      }
    }
    // restore + permanentDelete → keep only permanentDelete
    for (var i = 0; i < ops.length; i++) {
      final a = ops[i];
      if (a.op != SyncOpKind.restore) continue;
      final permIdx = ops.indexWhere(
        (b) =>
            b != a &&
            b.entity == a.entity &&
            b.effectiveEntityId == a.effectiveEntityId &&
            b.op == SyncOpKind.permanentDelete,
        i + 1,
      );
      if (permIdx != -1) {
        ops.remove(a);
        changed = true;
        return true;
      }
    }
    return changed;
  }

  bool _applyArchivePairs(List<SyncOp> ops) {
    bool changed = false;
    for (var i = 0; i < ops.length; i++) {
      final a = ops[i];
      if (a.op != SyncOpKind.archive) continue;
      // archive + unarchive on same record → drop both
      final unarchiveIdx = ops.indexWhere(
        (b) =>
            b != a &&
            b.entity == a.entity &&
            b.effectiveEntityId == a.effectiveEntityId &&
            b.op == SyncOpKind.unarchive,
        i + 1,
      );
      if (unarchiveIdx != -1) {
        ops.removeAt(unarchiveIdx);
        ops.remove(a);
        changed = true;
        return true;
      }
      // archive + permanentDelete → keep only permanentDelete
      final permIdx = ops.indexWhere(
        (b) =>
            b != a &&
            b.entity == a.entity &&
            b.effectiveEntityId == a.effectiveEntityId &&
            b.op == SyncOpKind.permanentDelete,
        i + 1,
      );
      if (permIdx != -1) {
        ops.remove(a);
        changed = true;
        return true;
      }
    }
    // unarchive + permanentDelete → keep only permanentDelete
    for (var i = 0; i < ops.length; i++) {
      final a = ops[i];
      if (a.op != SyncOpKind.unarchive) continue;
      final permIdx = ops.indexWhere(
        (b) =>
            b != a &&
            b.entity == a.entity &&
            b.effectiveEntityId == a.effectiveEntityId &&
            b.op == SyncOpKind.permanentDelete,
        i + 1,
      );
      if (permIdx != -1) {
        ops.remove(a);
        changed = true;
        return true;
      }
    }
    return changed;
  }

  bool _applyTogglePairs(List<SyncOp> ops) {
    // A toggle that names its target in `done` collapses to the last op when
    // the group ends where it started moving, and to nothing when it ends where
    // it began. A toggle without `done` flips, so an even number of those is a
    // no-op.
    final byRecord = <String, List<SyncOp>>{};
    for (final op in ops) {
      if (op.op != SyncOpKind.toggle) continue;
      final k = '${op.entity.name}:${op.effectiveEntityId}';
      byRecord.putIfAbsent(k, () => []).add(op);
    }
    final dropped = <String>{};
    for (final group in byRecord.values) {
      if (group.length < 2) continue;
      final SyncOp? keep;
      if (group.every((o) => o.body['done'] is bool)) {
        keep = group.last.body['done'] == group.first.body['done']
            ? group.last
            : null;
      } else {
        keep = group.length.isOdd ? group.last : null;
      }
      for (final op in group) {
        if (op != keep) dropped.add(op.uuid);
      }
    }
    if (dropped.isEmpty) return false;
    ops.removeWhere((o) => dropped.contains(o.uuid));
    return true;
  }

  bool _applyUpdateCollapse(List<SyncOp> ops) {
    // Merge multiple `update`s on the same record into the latest, with
    // earlier-op fields filled in where the later op didn't specify them.
    final byRecord = <String, List<int>>{};
    for (var i = 0; i < ops.length; i++) {
      final op = ops[i];
      if (op.op != SyncOpKind.update) continue;
      // The parent is part of the record's identity: a record addressed by
      // (parent, id) can repeat its id under another parent.
      final k = '${op.entity.name}:${op.parentId}:${op.effectiveEntityId}';
      byRecord.putIfAbsent(k, () => []).add(i);
    }
    return _collapseGroups(ops, byRecord.values, (group) {
      final mergedBody = <String, dynamic>{};
      for (final op in group) {
        mergedBody.addAll(op.body);
      }
      return group.last.copyWith(body: mergedBody);
    });
  }

  /// Keeps only the last op of each group in [groups] (ascending indices into
  /// [ops]), replaced by [fold] of the whole group when given. Every group is
  /// resolved against the original positions before [ops] changes; removing one
  /// group's ops first would shift the next group's indices onto other ops.
  bool _collapseGroups(
    List<SyncOp> ops,
    Iterable<List<int>> groups, [
    SyncOp Function(List<SyncOp> group)? fold,
  ]) {
    final drop = <int>[];
    final replace = <int, SyncOp>{};
    for (final indices in groups) {
      if (indices.length < 2) continue;
      drop.addAll(indices.take(indices.length - 1));
      if (fold != null) {
        replace[indices.last] = fold([for (final i in indices) ops[i]]);
      }
    }
    if (drop.isEmpty) return false;
    replace.forEach((i, op) => ops[i] = op);
    drop.sort((a, b) => b.compareTo(a));
    for (final i in drop) {
      ops.removeAt(i);
    }
    return true;
  }

  bool _applyReorderCollapse(List<SyncOp> ops) {
    final byParent = <String, List<int>>{};
    for (var i = 0; i < ops.length; i++) {
      final op = ops[i];
      if (op.op != SyncOpKind.reorder) continue;
      // What a reorder rearranges inside: its parent, or the whole collection
      // when it names none.
      final k = '${op.entity.name}:${op.parentId}';
      byParent.putIfAbsent(k, () => []).add(i);
    }
    return _collapseGroups(ops, byParent.values);
  }

  /// Drops every snapshot whose record's next op is another snapshot. One
  /// followed by any other kind stays: it is where the record stood when that
  /// op happened.
  bool _applySnapshotRuns(List<SyncOp> ops) {
    final drop = <int>{};
    for (var i = 0; i < ops.length; i++) {
      if (ops[i].op != SyncOpKind.snapshot) continue;
      for (var j = i + 1; j < ops.length; j++) {
        if (!_sameRecord(ops[i], ops[j])) continue;
        if (ops[j].op == SyncOpKind.snapshot) drop.add(i);
        break;
      }
    }
    if (drop.isEmpty) return false;
    for (final i in drop.toList()..sort((a, b) => b.compareTo(a))) {
      ops.removeAt(i);
    }
    return true;
  }

  bool _applyCreateFolds(List<SyncOp> ops) {
    // create(tempId) + update(tempId) → fold update body into create body.
    bool changed = false;
    for (var i = 0; i < ops.length; i++) {
      final c = ops[i];
      if (c.op != SyncOpKind.create) continue;
      final tempId = c.tempEntityId;
      if (tempId == null) continue;
      for (var j = i + 1; j < ops.length; j++) {
        final u = ops[j];
        if (u.op != SyncOpKind.update) continue;
        if (u.entity != c.entity) continue;
        if (u.effectiveEntityId != tempId) continue;
        final mergedBody = <String, dynamic>{...c.body, ...u.body};
        ops[i] = c.copyWith(body: mergedBody);
        ops.removeAt(j);
        changed = true;
        return true;
      }
    }
    return changed;
  }
}
