import 'package:jukebox_core/sync/sync_op.dart';

/// Result of executing a single op.
///
/// [entity] is the canonical server record (the response of the create/
/// update/restore/toggle call), or null for ops that return none. [serverId]
/// is the id the server gave a created record, which binds the op's temp id.
class SyncResult {
  final Object? entity;
  final int? serverId;
  const SyncResult(this.entity, {this.serverId});
  static const empty = SyncResult(null);
}

/// Sends one op to the server and reports what came back.
typedef SyncHandler = Future<SyncResult> Function(SyncOp op);

/// Thrown for an op whose entity has no registered handler. Nothing in this
/// build can deliver it, so the manager drops it instead of retrying.
class UnsupportedSyncOpException implements Exception {
  final SyncOp op;
  const UnsupportedSyncOpException(this.op);

  @override
  String toString() => 'No sync handler for ${op.entity.name}';
}

/// Maps a [SyncOp] to the handler registered for its entity. The only place
/// that knows how each entity reaches the server.
class SyncExecutor {
  final Map<SyncEntity, SyncHandler> _handlers = {};

  void register(SyncEntity entity, SyncHandler handler) {
    _handlers[entity] = handler;
  }

  void unregister(SyncEntity entity) => _handlers.remove(entity);

  Future<SyncResult> execute(SyncOp op) {
    final handler = _handlers[op.entity];
    if (handler == null) throw UnsupportedSyncOpException(op);
    return handler(op);
  }
}
