import 'dart:io';

/// One file to bring down: from [uri] with [headers], to [target].
class DownloadJob {
  /// Unique among the jobs a transport carries.
  final String id;
  final Uri uri;
  final Map<String, String> headers;
  final File target;

  /// Shown in a system notification while it downloads, where there is one.
  final String displayName;

  const DownloadJob({
    required this.id,
    required this.uri,
    required this.headers,
    required this.target,
    this.displayName = '',
  });
}

sealed class TransportUpdate {
  final String jobId;
  const TransportUpdate(this.jobId);
}

/// Waiting its turn, or for a network the transport will run it on.
class TransportQueued extends TransportUpdate {
  const TransportQueued(super.jobId);
}

class TransportProgress extends TransportUpdate {
  final int received;

  /// The whole file's size, when the server said.
  final int? total;

  const TransportProgress(super.jobId, {required this.received, this.total});

  double? get fraction {
    final t = total;
    if (t == null || t <= 0) return null;
    return (received / t).clamp(0.0, 1.0);
  }
}

/// The file is complete at the job's target.
class TransportDone extends TransportUpdate {
  final String? contentType;
  const TransportDone(super.jobId, {this.contentType});
}

class TransportFailed extends TransportUpdate {
  final Object error;

  /// The server's answer when it refused, such as 404 or 401.
  final int? statusCode;

  const TransportFailed(super.jobId, this.error, {this.statusCode});
}

class TransportCanceled extends TransportUpdate {
  const TransportCanceled(super.jobId);
}

/// What actually moves bytes: the platform's background transfer service on
/// a phone, or the app's own HTTP client.
abstract class DownloadTransport {
  Stream<TransportUpdate> get updates;

  /// Whether it keeps jobs on disk outside the app, where the app's sign-in
  /// mustn't go; such a transport is only given signed links that need none.
  bool get persistsJobs;

  /// Whether it holds a job until Wi-Fi by itself once told [setWifiOnly],
  /// including while the app is in the background. One that doesn't is
  /// held back by its caller instead.
  bool get waitsForWifi;

  /// Picks up what it carried from before the app last stopped, and answers
  /// the ids of the jobs it is still carrying.
  Future<Set<String>> restore();

  Future<void> start(DownloadJob job);

  /// Stops [jobId]. With [keepPartial] what has come down so far stays, so
  /// starting the job again carries on from there.
  Future<void> cancel(String jobId, {bool keepPartial = false});

  Future<void> cancelAll();

  Future<void> setWifiOnly(bool wifiOnly);
}
