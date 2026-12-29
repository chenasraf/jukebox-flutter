import 'dart:async';

import 'package:jukebox_core/services/api_client.dart';
import 'package:jukebox_core/services/diagnostic_log.dart';
import 'package:jukebox_core/sync/sync_executor.dart';
import 'package:jukebox_core/sync/sync_manager.dart';

import 'package:jukebox/player/listening_report.dart';

/// Where reports wait while they can't be sent.
abstract class ListeningQueue {
  /// Whether the server answered the last request that reached it.
  bool get online;

  /// Whether any report is waiting, for [episodeId] alone when given.
  bool hasQueued({int? episodeId});

  void enqueue(ListeningReport report);
}

/// [ListeningQueue] over the app's sync queue, which keeps reports on disk
/// per account and sends them in order once the server answers again.
class SyncManagerListeningQueue implements ListeningQueue {
  const SyncManagerListeningQueue();

  SyncManager get _manager => SyncManager.instance;

  @override
  bool get online => _manager.isOnline;

  @override
  bool hasQueued({int? episodeId}) =>
      _manager.hasQueued(listeningEntity, entityId: episodeId);

  @override
  void enqueue(ListeningReport report) => _manager.enqueue(report.toSyncOp());
}

/// `POST /podcasts/track`.
Future<void> postListeningReport(Map<String, dynamic> body) =>
    ApiClient.instance.postForStatus('/podcasts/track', body: body);

/// Lets the sync queue deliver listening reports. Registered before the
/// queue first flushes, or a report queued by an earlier run would find no
/// handler and be dropped.
void registerListeningSync() {
  SyncManager.instance.registerHandler(listeningEntity, (op) async {
    await postListeningReport(op.body);
    return SyncResult.empty;
  });
}

/// Sends listening reports one at a time, in the order they were made.
///
/// A report goes straight to the server while it answers and nothing is
/// waiting; otherwise, and whenever sending fails short of the server
/// refusing it, it joins [queue] behind the others so the order holds. The
/// player never waits on any of this.
class ListeningSender {
  ListeningSender({
    ListeningQueue queue = const SyncManagerListeningQueue(),
    Future<void> Function(Map<String, dynamic> body)? post,
  }) : _queue = queue,
       _post = post ?? postListeningReport;

  final ListeningQueue _queue;
  final Future<void> Function(Map<String, dynamic> body) _post;
  Future<void> _tail = Future.value();

  /// Whether reports for [episodeId] are still waiting to be sent.
  bool hasUnsent(int episodeId) => _queue.hasQueued(episodeId: episodeId);

  /// Sends [report], or queues it at once when [defer] — for a process about
  /// to end, which can't wait on a request. Answers whether it reached the
  /// server now; false means it was queued or refused.
  Future<bool> send(ListeningReport report, {bool defer = false}) {
    final sent = _tail.then((_) => _deliver(report, defer: defer));
    _tail = sent.then<void>((_) {}, onError: (_) {});
    return sent;
  }

  Future<bool> _deliver(ListeningReport report, {required bool defer}) async {
    if (defer || !_queue.online || _queue.hasQueued()) {
      _queue.enqueue(report);
      return false;
    }
    try {
      await _post(report.toJson());
      return true;
    } on ApiException catch (e) {
      final status = e.statusCode;
      // Never reached the server, the server failing, a sign-in to renew or an
      // address to correct: the queue holds it until each of those is over.
      if (status == 0 ||
          status >= 500 ||
          status == 401 ||
          e is ServerRedirectException) {
        _queue.enqueue(report);
        return false;
      }
      DiagnosticLog.instance.warning(
        'player',
        'Listening report ${report.action.name} for episode '
            '${report.episodeId} refused ($status)',
      );
      return false;
    } catch (e) {
      DiagnosticLog.instance.warning(
        'player',
        'Listening report ${report.action.name} for episode '
            '${report.episodeId} not sent: $e',
      );
      return false;
    }
  }
}
