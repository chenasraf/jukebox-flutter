import 'dart:async';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:jukebox_core/services/http_pool.dart';

import 'package:jukebox/downloads/download_transport.dart';

/// Downloads through the app's own HTTP client, which is the one that honours
/// a certificate the user chose to trust. Runs while the app's process does.
///
/// What has come down is kept beside the target as `<target>.part`; after a
/// dropped connection, a pause or an app restart the job asks the server for
/// the rest with a `Range` request instead of starting over.
class HttpDownloadTransport implements DownloadTransport {
  HttpDownloadTransport({
    http.Client Function()? client,
    this.firstByteTimeout = const Duration(minutes: 5),
    this.idleTimeout = const Duration(minutes: 1),
    this.maxAttempts = 6,
    Duration Function(int attempt)? backoff,
  }) : _client = client ?? (() => _pool.client),
       _backoff = backoff ?? _defaultBackoff;

  static final _pool = HttpPool(maxConnectionsPerHost: 2);

  final http.Client Function() _client;
  final Duration Function(int attempt) _backoff;

  /// How long the server may take to start answering. A feed the server
  /// relays from elsewhere starts only once the server has reached it.
  final Duration firstByteTimeout;

  /// How long the bytes may stop before the connection counts as dropped.
  final Duration idleTimeout;

  /// Tries in a row that bring nothing down before the job fails.
  final int maxAttempts;

  final _updates = StreamController<TransportUpdate>.broadcast();
  final Map<String, _Run> _runs = {};

  static Duration _defaultBackoff(int attempt) {
    final seconds = 2 << attempt.clamp(0, 5);
    return Duration(seconds: seconds > 60 ? 60 : seconds);
  }

  static File partialOf(File target) => File('${target.path}.part');

  @override
  Stream<TransportUpdate> get updates => _updates.stream;

  @override
  bool get waitsForWifi => false;

  @override
  bool get persistsJobs => false;

  @override
  Future<Set<String>> restore() async => _runs.keys.toSet();

  @override
  Future<void> setWifiOnly(bool wifiOnly) async {}

  @override
  Future<void> start(DownloadJob job) async {
    if (_runs.containsKey(job.id)) return;
    final run = _Run(job);
    _runs[job.id] = run;
    _updates.add(TransportQueued(job.id));
    unawaited(_drive(run));
  }

  @override
  Future<void> cancel(String jobId, {bool keepPartial = false}) async {
    final run = _runs.remove(jobId);
    if (run == null) return;
    await run.stop();
    await run.writing;
    if (!keepPartial) await _delete(partialOf(run.job.target));
    _updates.add(TransportCanceled(jobId));
  }

  @override
  Future<void> cancelAll() async {
    for (final id in _runs.keys.toList()) {
      await cancel(id);
    }
  }

  Future<void> _drive(_Run run) async {
    var attempt = 0;
    while (!run.stopped) {
      final before = await _length(partialOf(run.job.target));
      try {
        final contentType = await _attempt(run);
        if (run.stopped) return;
        _runs.remove(run.job.id);
        _updates.add(TransportDone(run.job.id, contentType: contentType));
        return;
      } on _Refused catch (e) {
        if (run.stopped) return;
        _runs.remove(run.job.id);
        await _delete(partialOf(run.job.target));
        _updates.add(TransportFailed(run.job.id, e, statusCode: e.statusCode));
        return;
      } catch (e) {
        if (run.stopped) return;
        final after = await _length(partialOf(run.job.target));
        attempt = after > before ? 0 : attempt + 1;
        if (attempt >= maxAttempts) {
          _runs.remove(run.job.id);
          _updates.add(TransportFailed(run.job.id, e));
          return;
        }
        _updates.add(TransportQueued(run.job.id));
        await run.wait(_backoff(attempt));
      }
    }
  }

  /// One request for whatever is still missing. Answers the content type once
  /// the file is complete at the target.
  Future<String?> _attempt(_Run run) async {
    final job = run.job;
    final partial = partialOf(job.target);
    final offset = await _length(partial);
    final request = http.Request('GET', job.uri)..headers.addAll(job.headers);
    if (offset > 0) request.headers['Range'] = 'bytes=$offset-';

    final response = await _client().send(request).timeout(firstByteTimeout);
    if (run.stopped) {
      unawaited(response.stream.listen(null).cancel());
      return null;
    }
    final status = response.statusCode;
    final contentType = response.headers['content-type'];

    if (status == 416 && offset > 0) {
      // Nothing past what is already here: the last try ended between the
      // final byte arriving and the file being moved into place.
      await response.stream.drain<void>();
      await _finish(partial, job.target);
      return contentType;
    }
    if (status != 200 && status != 206) {
      await response.stream.drain<void>().catchError((_) {});
      if (status >= 500 || status == 408 || status == 429) {
        throw HttpException('Server answered $status', uri: job.uri);
      }
      throw _Refused(status);
    }

    var resumeAt = 0;
    int? total = response.contentLength;
    if (status == 206) {
      final range = _parseContentRange(response.headers['content-range']);
      if (range == null || range.start != offset) {
        // Not the bytes that were asked for: start over from the top.
        await response.stream.drain<void>().catchError((_) {});
        await _delete(partial);
        throw const HttpException('Unexpected range in the answer');
      }
      resumeAt = offset;
      total = range.total ?? (total == null ? null : offset + total);
    }

    await job.target.parent.create(recursive: true);
    final sink = partial.openWrite(
      mode: resumeAt > 0 ? FileMode.append : FileMode.write,
    );
    var received = resumeAt;
    var reported = received;
    final step = total == null
        ? 256 * 1024
        : (total ~/ 200).clamp(64 * 1024, 4 * 1024 * 1024);
    _updates.add(TransportProgress(job.id, received: received, total: total));
    // A cancel waits on this, so a kept partial holds every byte received
    // before the next start reads its length and appends to it.
    final written = Completer<void>();
    run.writing = written.future;
    try {
      await run.pipe(response.stream.timeout(idleTimeout), (chunk) {
        sink.add(chunk);
        received += chunk.length;
        if (received - reported >= step) {
          reported = received;
          _updates.add(
            TransportProgress(job.id, received: received, total: total),
          );
        }
      });
    } finally {
      try {
        await sink.flush();
        await sink.close();
      } finally {
        written.complete();
      }
    }
    if (run.stopped) return null;
    if (total != null && received < total) {
      throw HttpException('Connection closed at $received of $total bytes');
    }
    _updates.add(TransportProgress(job.id, received: received, total: total));
    await _finish(partial, job.target);
    return contentType;
  }

  static Future<void> _finish(File partial, File target) async {
    if (await target.exists()) await target.delete();
    await partial.rename(target.path);
  }

  static Future<int> _length(File file) async {
    try {
      return await file.exists() ? await file.length() : 0;
    } on FileSystemException {
      return 0;
    }
  }

  static Future<void> _delete(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } on FileSystemException {
      // Already gone, or going with its folder.
    }
  }

  static ({int start, int? total})? _parseContentRange(String? header) {
    if (header == null) return null;
    final match = RegExp(
      r'bytes\s+(\d+)-\d+/(\d+|\*)',
    ).firstMatch(header.trim());
    if (match == null) return null;
    return (
      start: int.parse(match.group(1)!),
      total: int.tryParse(match.group(2)!),
    );
  }
}

/// The server answered and won't serve the file, which trying again won't
/// change.
class _Refused implements Exception {
  final int statusCode;
  const _Refused(this.statusCode);

  @override
  String toString() => 'Download refused ($statusCode)';
}

class _Run {
  _Run(this.job);

  final DownloadJob job;
  bool stopped = false;
  Future<void>? writing;
  StreamSubscription<List<int>>? _subscription;
  Completer<void>? _receiving;
  Completer<void>? _waiting;
  Timer? _timer;

  Future<void> pipe(Stream<List<int>> stream, void Function(List<int>) onData) {
    final done = _receiving = Completer<void>();
    _subscription = stream.listen(
      onData,
      onError: (Object e, StackTrace s) {
        if (!done.isCompleted) done.completeError(e, s);
      },
      onDone: () {
        if (!done.isCompleted) done.complete();
      },
      cancelOnError: true,
    );
    return done.future.whenComplete(() => _subscription = null);
  }

  Future<void> wait(Duration delay) {
    final waiting = _waiting = Completer<void>();
    _timer = Timer(delay, () {
      if (!waiting.isCompleted) waiting.complete();
    });
    return waiting.future;
  }

  Future<void> stop() async {
    stopped = true;
    _timer?.cancel();
    final waiting = _waiting;
    if (waiting != null && !waiting.isCompleted) waiting.complete();
    final receiving = _receiving;
    await _subscription?.cancel();
    if (receiving != null && !receiving.isCompleted) receiving.complete();
  }
}
