import 'dart:async';

import 'package:background_downloader/background_downloader.dart';
import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/services/diagnostic_log.dart';
import 'package:jukebox_core/utils/platform_info.dart';

import 'package:jukebox/downloads/download_transport.dart';

/// Downloads through the platform's own transfer service — URLSession's
/// background sessions on iOS, WorkManager on Android — so a download keeps
/// going with the app in the background or closed, and waits for Wi-Fi there
/// too.
///
/// The platform keeps each task on disk, headers and all, so it is only ever
/// handed signed stream links that need no sign-in.
class NativeDownloadTransport implements DownloadTransport {
  NativeDownloadTransport({FileDownloader? downloader})
    : _downloader = downloader ?? FileDownloader();

  static const group = 'episodes';

  final FileDownloader _downloader;
  final _updates = StreamController<TransportUpdate>.broadcast();
  Future<void>? _started;
  bool? _wifiOnly;

  @override
  Stream<TransportUpdate> get updates => _updates.stream;

  @override
  bool get waitsForWifi => true;

  @override
  bool get persistsJobs => true;

  Future<void> _ensureStarted() => _started ??= _start();

  Future<void> _start() async {
    _downloader.updates.listen(_onUpdate);
    await _downloader.configure(
      // The server relays a remote feed's file as it fetches it, so its first
      // byte can be a long while coming.
      globalConfig: [(Config.requestTimeout, const Duration(minutes: 5))],
      androidConfig: [
        // Past WorkManager's nine minutes, and more likely to survive the
        // app being in the background; needs the running notification.
        (Config.runInForeground, Config.always),
        // An episode can outgrow the cache quota Android grants, and a temp
        // file there may be cleared mid-download.
        (Config.useCacheDir, Config.never),
      ],
      iOSConfig: [(Config.excludeFromCloudBackup, Config.always)],
    );
    if (PlatformInfo.isAndroid) {
      _downloader.configureNotificationForGroup(
        group,
        running: TaskNotification(
          m.downloads.notificationRunning,
          '{displayName}',
        ),
        progressBar: true,
      );
    }
    // Reports downloads that finished while the app wasn't running, and
    // reattaches to the ones still going.
    await _downloader.start(autoCleanDatabase: true);
  }

  void _onUpdate(TaskUpdate update) {
    final task = update.task;
    if (task.group != group) return;
    final id = task.taskId;
    switch (update) {
      case TaskStatusUpdate(:final status):
        switch (status) {
          case TaskStatus.enqueued ||
              TaskStatus.waitingToRetry ||
              TaskStatus.paused:
            _updates.add(TransportQueued(id));
          case TaskStatus.running:
            _updates.add(TransportProgress(id, received: 0));
          case TaskStatus.complete:
            _updates.add(
              TransportDone(
                id,
                contentType:
                    update.responseHeaders?['content-type'] ?? update.mimeType,
              ),
            );
          case TaskStatus.notFound:
            _updates.add(TransportFailed(id, 'Not found', statusCode: 404));
          case TaskStatus.failed:
            _updates.add(
              TransportFailed(
                id,
                update.exception?.description ?? 'Failed',
                statusCode: switch (update.exception) {
                  TaskHttpException(:final httpResponseCode) =>
                    httpResponseCode,
                  _ => update.responseStatusCode,
                },
              ),
            );
          case TaskStatus.canceled:
            _updates.add(TransportCanceled(id));
        }
      case TaskProgressUpdate(:final progress, :final expectedFileSize):
        if (progress < 0 || progress > 1) return;
        final total = expectedFileSize > 0 ? expectedFileSize : null;
        _updates.add(
          TransportProgress(
            id,
            received: total == null ? 0 : (progress * total).round(),
            total: total,
          ),
        );
    }
  }

  @override
  Future<Set<String>> restore() async {
    await _ensureStarted();
    final tasks = await _downloader.allTasks(group: group);
    return {for (final t in tasks) t.taskId};
  }

  @override
  Future<void> start(DownloadJob job) async {
    await _ensureStarted();
    final (base, directory, filename) = await Task.split(
      filePath: job.target.path,
    );
    final task = DownloadTask(
      taskId: job.id,
      url: job.uri.toString(),
      headers: job.headers,
      baseDirectory: base,
      directory: directory,
      filename: filename,
      group: group,
      updates: Updates.statusAndProgress,
      retries: 5,
      displayName: job.displayName,
      transferHints: {TransferHint.largeFile},
    );
    final enqueued = await _downloader.enqueue(task);
    if (!enqueued) {
      DiagnosticLog.instance.warning('downloads', 'Not enqueued: ${job.id}');
      _updates.add(TransportFailed(job.id, 'Not enqueued'));
    }
  }

  @override
  Future<void> cancel(String jobId, {bool keepPartial = false}) async {
    await _ensureStarted();
    await _downloader.cancelTaskWithId(jobId);
  }

  @override
  Future<void> cancelAll() async {
    await _ensureStarted();
    final tasks = await _downloader.allTasks(group: group);
    if (tasks.isEmpty) return;
    await _downloader.cancelAll(tasks: tasks);
  }

  @override
  Future<void> setWifiOnly(bool wifiOnly) async {
    await _ensureStarted();
    if (_wifiOnly == wifiOnly) return;
    _wifiOnly = wifiOnly;
    final wanted = wifiOnly ? RequireWiFi.forAllTasks : RequireWiFi.forNoTasks;
    // Persisted on the native side; setting it again reschedules every task.
    if (await _downloader.getRequireWiFiSetting() == wanted) return;
    await _downloader.requireWiFi(wanted, rescheduleRunningTasks: true);
  }
}
