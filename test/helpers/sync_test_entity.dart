import 'package:jukebox_core/services/api_client.dart';
import 'package:jukebox_core/sync/sync_executor.dart';
import 'package:jukebox_core/sync/sync_manager.dart';
import 'package:jukebox_core/sync/sync_op.dart';

/// The entity the sync tests queue ops for.
const testEntity = SyncEntity('thing');

/// Delivers [testEntity] ops the way a real handler would: a delete as a
/// DELETE of the record, a create as a POST to the collection, anything else
/// as a PUT to the record. The created record's `id` binds the temp id.
void registerTestHandler() {
  SyncManager.instance.registerHandler(testEntity, (op) async {
    final id = op.effectiveEntityId;
    switch (op.op) {
      case SyncOpKind.delete:
        await ApiClient.instance.delete('/things/$id');
        return SyncResult.empty;
      case SyncOpKind.create:
        final record = await ApiClient.instance
            .post<Map<String, dynamic>, Map<String, dynamic>>(
              '/things',
              body: op.body,
              fromJson: (data) => data,
            );
        return SyncResult(record, serverId: record['id'] as int?);
      default:
        final record = await ApiClient.instance
            .put<Map<String, dynamic>, Map<String, dynamic>>(
              '/things/$id',
              body: op.body,
              fromJson: (data) => data,
            );
        return SyncResult(record);
    }
  });
}
