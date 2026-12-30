import 'dart:async';
import 'dart:io';

import 'package:jukebox/downloads/download_manager.dart';
import 'package:jukebox/downloads/download_transport.dart';
import 'package:jukebox/downloads/network_gate.dart';
import 'package:jukebox/downloads/stream_links.dart';
import 'package:jukebox_core/models/audiobook.dart';
import 'package:jukebox_core/models/podcast.dart';

/// A [DownloadTransport] that moves nothing: it records the jobs it's given
/// and reports whatever a test pushes through it.
class FakeTransport implements DownloadTransport {
  FakeTransport({this.waitsForWifi = false, this.persistsJobs = false});

  final _updates = StreamController<TransportUpdate>.broadcast(sync: true);
  final started = <DownloadJob>[];
  final canceled = <({String id, bool keepPartial})>[];
  final wifiOnlySettings = <bool>[];
  Set<String> carried = {};

  @override
  final bool waitsForWifi;

  @override
  final bool persistsJobs;

  @override
  Stream<TransportUpdate> get updates => _updates.stream;

  @override
  Future<Set<String>> restore() async => carried;

  @override
  Future<void> start(DownloadJob job) async {
    started.add(job);
    _updates.add(TransportQueued(job.id));
  }

  @override
  Future<void> cancel(String jobId, {bool keepPartial = false}) async {
    canceled.add((id: jobId, keepPartial: keepPartial));
    _updates.add(TransportCanceled(jobId));
  }

  @override
  Future<void> cancelAll() async {
    for (final job in started) {
      await cancel(job.id);
    }
  }

  @override
  Future<void> setWifiOnly(bool wifiOnly) async =>
      wifiOnlySettings.add(wifiOnly);

  void progress(DownloadJob job, int received, int total) =>
      _updates.add(TransportProgress(job.id, received: received, total: total));

  /// Writes [bytes] where the job was to put them and reports it done.
  void finish(DownloadJob job, List<int> bytes, {String? contentType}) {
    job.target.parent.createSync(recursive: true);
    job.target.writeAsBytesSync(bytes);
    _updates.add(TransportDone(job.id, contentType: contentType));
  }

  void fail(DownloadJob job, {int? statusCode}) =>
      _updates.add(TransportFailed(job.id, 'refused', statusCode: statusCode));
}

class FakeGate implements NetworkGate {
  FakeGate({this.applies = true, this.wifi = true});

  @override
  bool applies;
  bool wifi;
  final _changes = StreamController<bool>.broadcast(sync: true);

  @override
  Future<bool> onWifi() async => wifi;

  @override
  Stream<bool> get wifiChanges => _changes.stream;

  void set(bool onWifi) {
    wifi = onWifi;
    _changes.add(onWifi);
  }
}

PodcastEpisode downloadEpisode(
  int id, {
  bool played = false,
  int? position,
  String? image,
}) => PodcastEpisode(
  id: id,
  guid: 'guid-$id',
  subscriptionId: 7,
  title: 'Episode $id',
  podcastTitle: 'The Show',
  duration: 3600,
  played: played,
  position: position,
  image: image,
);

/// Book [id] with [files] files of one chapter each, ten minutes apiece,
/// [progressMs] into it.
AudiobookDetails downloadBookDetails(
  int id, {
  int files = 3,
  int? progressMs,
  String title = 'The Book',
}) => AudiobookDetails(
  book: Audiobook(
    id: id,
    title: title,
    author: 'An Author',
    duration: files * 600,
    progressMs: progressMs,
  ),
  files: [
    for (var i = 0; i < files; i++) AudiobookFile(index: i, name: 'part$i.mp3'),
  ],
  chapters: [
    for (var i = 0; i < files; i++)
      AudiobookChapter(
        position: i,
        title: 'Chapter ${i + 1}',
        fileIndex: i,
        startMs: 0,
        durationMs: 600000,
      ),
  ],
);

DownloadManager buildDownloads({
  required Directory root,
  required FakeTransport transport,
  String? Function()? account,
  FakeGate? gate,
  bool Function()? overMobileData,
  CoverFetcher? fetchCover,
  DateTime Function()? now,
  FakeTransport? fallback,
  StreamLinkSigner? signLink,
  BookLinkSigner? signBookLink,
}) => DownloadManager(
  root: () async => root,
  transport: () => transport,
  fallbackTransport: fallback == null ? null : () => fallback,
  signLink: signLink,
  signBookLink: signBookLink,
  account: account ?? () => 'ada@https://cloud.example',
  source: (e) => (
    uri: Uri.parse('https://cloud.example/stream/${e.id}'),
    headers: const {'Authorization': 'Basic abc'},
  ),
  bookSource: (book, file) => (
    uri: Uri.parse('https://cloud.example/books/$book/$file'),
    headers: const {'Authorization': 'Basic abc'},
  ),
  gate: gate ?? FakeGate(applies: false),
  overMobileData: overMobileData,
  fetchCover: fetchCover,
  now: now,
);
