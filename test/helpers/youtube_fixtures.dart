import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:jukebox/player/youtube_engine.dart';
import 'package:jukebox/services/youtube_service.dart';
import 'package:jukebox_core/models/youtube.dart';

import 'fake_audio_engine.dart';

/// A video as `GET /youtube` lists it.
Map<String, dynamic> youTubeVideoJson(
  int id, {
  String? videoId,
  String? title,
  String? channelName = 'Talks',
  int? duration = 600,
  int added = 1700000000,
  int? position,
  int? watchedAt,
  int? channel,
  int? published,
  String? thumbnail,
}) => {
  'id': id,
  'videoId': videoId ?? 'vid$id'.padRight(11, 'x'),
  'title': title ?? 'Video $id',
  'channelName': channelName,
  'channelUrl': 'https://www.youtube.com/channel/UC$id',
  'thumbnail': thumbnail,
  'duration': duration,
  'added': added,
  'position': position,
  'watchedAt': watchedAt,
  'channel': channel,
  'published': published,
  'url': 'https://www.youtube.com/watch?v=${videoId ?? 'vid$id'}',
};

YouTubeVideo ytVideo(
  int id, {
  String? title,
  int? duration = 600,
  int added = 1700000000,
  int? position,
  int? watchedAt,
  int? channel,
  int? published,
}) => YouTubeVideo.fromJson(
  youTubeVideoJson(
    id,
    title: title,
    duration: duration,
    added: added,
    position: position,
    watchedAt: watchedAt,
    channel: channel,
    published: published,
  ),
);

/// A channel as `GET /youtube/channels` lists it.
Map<String, dynamic> youTubeChannelJson(
  int id, {
  String? title,
  bool notify = false,
  String? lastError,
}) => {
  'id': id,
  'channelId': 'UC${'$id'.padLeft(22, '0')}',
  'title': title ?? 'Channel $id',
  'thumbnail': null,
  'url': 'https://www.youtube.com/channel/UC$id',
  'added': 1700000000,
  'lastChecked': 1700000500,
  'lastError': lastError,
  'notifyNewVideos': notify,
};

YouTubeChannel ytChannel(
  int id, {
  String? title,
  bool notify = false,
  String? lastError,
}) => YouTubeChannel.fromJson(
  youTubeChannelJson(id, title: title, notify: notify, lastError: lastError),
);

/// Saved videos and two channels' worth: one half watched, one watched, two
/// new from channel 1, one new and one watched from channel 2.
List<YouTubeVideo> sampleYouTube() => [
  ytVideo(1, title: 'Saved talk', position: 120, watchedAt: 300),
  ytVideo(2, title: 'Watched talk', watchedAt: 200),
  ytVideo(10, title: 'Older upload', channel: 1, published: 100),
  ytVideo(11, title: 'Newer upload', channel: 1, published: 200),
  ytVideo(20, title: 'Fresh from two', channel: 2, published: 150),
  ytVideo(21, title: 'Seen from two', channel: 2, published: 50, watchedAt: 9),
];

List<YouTubeChannel> sampleChannels() => [
  ytChannel(1, title: 'Alpha talks'),
  ytChannel(2, title: 'Beta clips', notify: true),
];

/// A [YouTubeService] that answers from memory and records what it was
/// asked.
class FakeYouTubeService extends YouTubeService {
  FakeYouTubeService({
    List<YouTubeVideo>? videos,
    List<YouTubeChannel>? channels,
  }) : videos = videos ?? sampleYouTube(),
       channels = channels ?? sampleChannels(),
       super(cache: MemoryCacheStore());

  List<YouTubeVideo> videos;
  List<YouTubeChannel> channels;
  Object? failure;
  int added = 0;
  final calls = <String>[];
  final saves = <(int, int, int?)>[];

  Future<void> _call(String name) async {
    calls.add(name);
    if (failure case final f?) throw f;
  }

  @override
  Future<List<YouTubeVideo>> fetchVideos() async {
    await _call('videos');
    keepVideos(videos);
    return videos;
  }

  @override
  Future<List<YouTubeChannel>> fetchChannels() async {
    await _call('channels');
    keepChannels(channels);
    return channels;
  }

  @override
  Future<YouTubeVideo> fetchVideo(int id) async {
    await _call('video $id');
    return videos.firstWhere((v) => v.id == id);
  }

  @override
  Future<YouTubeVideo> addVideo(String url) async {
    await _call('add $url');
    final video = ytVideo(99, title: 'Added one');
    videos = [video, ...videos];
    keepVideos(videos);
    return video;
  }

  @override
  Future<YouTubeChannel> followChannel(String url) async {
    await _call('follow $url');
    final channel = ytChannel(3, title: 'Gamma');
    channels = [...channels, channel];
    videos = [...videos, ytVideo(30, title: 'From gamma', channel: 3)];
    keepChannels(channels);
    return channel;
  }

  @override
  Future<YouTubeChannel> setNotify(int id, bool notify) async {
    await _call('notify $id $notify');
    channels = [
      for (final c in channels) c.id == id ? c.withNotify(notify) : c,
    ];
    keepChannels(channels);
    return channels.firstWhere((c) => c.id == id);
  }

  @override
  Future<void> unfollow(int id) async {
    await _call('unfollow $id');
    channels = [
      for (final c in channels)
        if (c.id != id) c,
    ];
    videos = [
      for (final v in videos)
        if (v.channel != id) v,
    ];
    keepChannels(channels);
  }

  @override
  Future<int> refreshChannels() async {
    await _call('refresh');
    return added;
  }

  @override
  Future<void> removeVideo(int id) async {
    await _call('remove $id');
    videos = [
      for (final v in videos)
        if (v.id != id) v,
    ];
    keepVideos(videos);
  }

  @override
  Future<int?> saveProgress(int id, int seconds, {int? duration}) async {
    saves.add((id, seconds, duration));
    return seconds;
  }
}

/// YouTube's player as a script would see it: it records the calls the
/// engine makes, and the test sends back what the page would report.
class FakeYouTubeBridge implements YouTubeBridge {
  final calls = <String>[];
  final _signals = StreamController<YouTubeSignal>.broadcast(sync: true);
  bool disposed = false;

  void send(YouTubeSignal signal) => _signals.add(signal);

  void state(int state, {double? at, double? duration}) => send(
    YouTubeSignal(
      YouTubeSignalKind.state,
      state: state,
      at: at == null ? null : Duration(milliseconds: (at * 1000).round()),
      duration: duration == null
          ? null
          : Duration(milliseconds: (duration * 1000).round()),
    ),
  );

  void time(double at, {double? duration}) => send(
    YouTubeSignal(
      YouTubeSignalKind.time,
      at: Duration(milliseconds: (at * 1000).round()),
      duration: duration == null
          ? null
          : Duration(milliseconds: (duration * 1000).round()),
    ),
  );

  @override
  Stream<YouTubeSignal> get signals => _signals.stream;

  @override
  Future<void> open(
    String videoId, {
    required Duration start,
    bool play = false,
  }) async =>
      calls.add('open $videoId ${start.inSeconds}${play ? ' play' : ''}');

  @override
  Future<void> play() async => calls.add('play');

  @override
  Future<void> pause() async => calls.add('pause');

  @override
  Future<void> seek(Duration to) async => calls.add('seek ${to.inSeconds}');

  @override
  Future<void> setVolume(double volume) async => calls.add('volume $volume');

  /// How many times the page was put on screen afresh: a real page gets a
  /// new platform view each time, which hides it for a moment.
  int mounts = 0;

  @override
  Widget build(BuildContext context) => _FakePage(this);

  @override
  Future<void> dispose() async {
    disposed = true;
    await _signals.close();
  }
}

class _FakePage extends StatefulWidget {
  final FakeYouTubeBridge bridge;

  const _FakePage(this.bridge);

  @override
  State<_FakePage> createState() => _FakePageState();
}

class _FakePageState extends State<_FakePage> {
  @override
  void initState() {
    super.initState();
    widget.bridge.mounts++;
  }

  @override
  Widget build(BuildContext context) =>
      const ColoredBox(key: ValueKey('fake-youtube-page'), color: Colors.red);
}
