import 'package:material_ui/material_ui.dart';

import 'package:jukebox/player/subtitles.dart';
import 'package:jukebox/player/video_engine.dart';
import 'package:jukebox/services/video_service.dart';
import 'package:jukebox_core/models/video.dart';

import 'fake_audio_engine.dart';

/// A video as `GET /video` lists it.
Map<String, dynamic> videoJson(
  int id, {
  String? title,
  String? series,
  int? season,
  int? episode,
  String? episodeTitle,
  int? duration = 1200,
  int? position,
  int? watchedAt,
  String? thumbnail,
  String? path,
  int? year,
}) => {
  'id': id,
  'path': path ?? '/ada/files/Videos/video-$id.mp4',
  'title': title,
  'duration': duration,
  'thumbnail': thumbnail,
  'genre': null,
  'year': year,
  'bitrate': 4000,
  'width': 1920,
  'height': 1080,
  'videoCodec': 'h264',
  'audioCodec': 'aac',
  'framerate': 23.976,
  'userId': 'ada',
  'mtime': 1700000000,
  'favorited': false,
  'series': series,
  'season': season,
  'episode': episode,
  'episodeTitle': episodeTitle,
  'position': position,
  'watchedAt': watchedAt,
};

Video video(
  int id, {
  String? title,
  String? series,
  int? season,
  int? episode,
  String? episodeTitle,
  int? duration = 1200,
  int? position,
  int? watchedAt,
  String? thumbnail,
  int? year,
}) => Video.fromJson(
  videoJson(
    id,
    title: title,
    series: series,
    season: season,
    episode: episode,
    episodeTitle: episodeTitle,
    duration: duration,
    position: position,
    watchedAt: watchedAt,
    thumbnail: thumbnail,
    year: year,
  ),
);

/// A small library: two films, one half watched, one watched; a show of
/// two seasons and a special, one episode under way.
List<Video> sampleLibrary() => [
  video(1, title: 'Holiday', position: 300, watchedAt: 200, year: 2019),
  video(2, title: 'The Lighthouse', watchedAt: 100),
  video(
    10,
    title: 'Pilot',
    series: 'Night Shift',
    season: 1,
    episode: 1,
    episodeTitle: 'Pilot',
  ),
  video(
    11,
    title: 'Second',
    series: 'Night Shift',
    season: 1,
    episode: 2,
    episodeTitle: 'Second',
    position: 600,
    watchedAt: 400,
  ),
  video(
    12,
    title: 'Back',
    series: 'Night Shift',
    season: 2,
    episode: 1,
    episodeTitle: 'Back',
  ),
  video(13, title: 'Behind the scenes', series: 'Night Shift', season: 0),
];

/// A [VideoService] that answers from memory and records what it was
/// asked.
class FakeVideoService extends VideoService {
  FakeVideoService({List<Video>? videos, Map<String, List<Video>>? series})
    : videos = videos ?? sampleLibrary(),
      series = series ?? const {},
      super(cache: MemoryCacheStore());

  List<Video> videos;
  Map<String, List<Video>> series;
  bool failing = false;
  final saves = <(int, int)>[];
  final calls = <String>[];

  @override
  Future<List<Video>> fetchVideos() async {
    calls.add('videos');
    if (failing) throw Exception('offline');
    keepVideos(videos);
    return videos;
  }

  @override
  Future<List<Video>> fetchSeries(String name) async {
    calls.add('series $name');
    if (failing) throw Exception('offline');
    final episodes =
        series[name] ??
        sortEpisodes([
          for (final v in videos)
            if (v.series == name) v,
        ]);
    keepSeries(name, episodes);
    return episodes;
  }

  @override
  Future<Video> fetchVideo(int id) async {
    calls.add('video $id');
    if (failing) throw Exception('offline');
    return videos.firstWhere((v) => v.id == id);
  }

  @override
  Future<int?> saveProgress(int id, int seconds) async {
    saves.add((id, seconds));
    return seconds;
  }
}

/// A picture that stands in for the platform's video surface.
class FakeVideoView implements VideoView {
  FakeVideoView({this.aspectRatio = 16 / 9});

  @override
  final double aspectRatio;

  @override
  Widget build(BuildContext context) =>
      const ColoredBox(key: ValueKey('fake-surface'), color: Colors.teal);
}

/// Subtitle files held in memory.
class FakeSubtitleSource implements SubtitleSource {
  FakeSubtitleSource({this.tracks = const {}, this.texts = const {}});

  final Map<int, List<VideoSubtitle>> tracks;

  /// By `videoId:index`.
  final Map<String, String> texts;
  final asked = <String>[];

  @override
  Future<List<VideoSubtitle>> list(int videoId) async {
    asked.add('list $videoId');
    return tracks[videoId] ?? const [];
  }

  @override
  Future<String> text(int videoId, int index) async {
    asked.add('text $videoId:$index');
    final text = texts['$videoId:$index'];
    if (text == null) throw Exception('missing');
    return text;
  }
}

const englishVtt = '''WEBVTT

1
00:00:01.000 --> 00:00:04.000
Hello <i>there</i>

00:00:05.500 --> 00:00:07.000
Second line
&amp; more
''';
