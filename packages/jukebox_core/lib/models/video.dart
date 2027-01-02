import 'dart:convert';

import 'package:jukebox_core/utils/sorting.dart';

/// The server counts a video watched once a save reaches this share of its
/// length; it then forgets the position.
const double kVideoWatchedAt = 0.92;

/// One of the user's videos: a film, a clip, or an episode of a series.
class Video {
  final int id;

  /// Where the file sits in the user's Nextcloud files.
  final String path;
  final String? title;

  /// In seconds.
  final int? duration;

  /// The poster's address on the server, or null when it has none.
  final String? thumbnail;
  final String? genre;
  final int? year;
  final int? width;
  final int? height;

  /// When the file last changed, in unix seconds.
  final int mtime;
  final bool favorited;

  /// The show's name, for an episode of one.
  final String? series;
  final int? season;
  final int? episode;
  final String? episodeTitle;

  /// Where the user left off, in seconds; null when never started or
  /// watched to the end.
  final int? position;

  /// When the user's place was last saved, in unix seconds.
  final int? watchedAt;

  const Video({
    required this.id,
    this.path = '',
    this.title,
    this.duration,
    this.thumbnail,
    this.genre,
    this.year,
    this.width,
    this.height,
    this.mtime = 0,
    this.favorited = false,
    this.series,
    this.season,
    this.episode,
    this.episodeTitle,
    this.position,
    this.watchedAt,
  });

  factory Video.fromJson(Map<String, dynamic> json) => Video(
    id: _int(json['id']) ?? 0,
    path: _text(json['path']) ?? '',
    title: _text(json['title']),
    duration: _int(json['duration']),
    thumbnail: _text(json['thumbnail']),
    genre: _text(json['genre']),
    // The server sends 0 for a file whose year it couldn't read.
    year: switch (_int(json['year'])) {
      final int y when y > 0 => y,
      _ => null,
    },
    width: _int(json['width']),
    height: _int(json['height']),
    mtime: _int(json['mtime']) ?? 0,
    favorited: json['favorited'] == true || json['favorited'] == 1,
    series: _text(json['series']),
    season: _int(json['season']),
    episode: _int(json['episode']),
    episodeTitle: _text(json['episodeTitle']),
    position: _int(json['position']),
    watchedAt: _int(json['watchedAt']),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'path': path,
    'title': ?title,
    'duration': ?duration,
    'thumbnail': ?thumbnail,
    'genre': ?genre,
    'year': ?year,
    'width': ?width,
    'height': ?height,
    'mtime': mtime,
    'favorited': favorited,
    'series': ?series,
    'season': ?season,
    'episode': ?episode,
    'episodeTitle': ?episodeTitle,
    'position': ?position,
    'watchedAt': ?watchedAt,
  };

  /// The file's name without its folder or extension.
  String get fileName {
    final name = path.split('/').last;
    final dot = name.lastIndexOf('.');
    return dot > 0 ? name.substring(0, dot) : name;
  }

  /// The title, else the file's name.
  String get displayTitle {
    final t = title?.trim();
    return t != null && t.isNotEmpty ? t : fileName;
  }

  String get extension {
    final name = path.split('/').last;
    final dot = name.lastIndexOf('.');
    return dot > 0 ? name.substring(dot + 1).toLowerCase() : '';
  }

  /// The type the server streams the file as, which goes by its extension
  /// as the server's does.
  String get mimeType => switch (extension) {
    'mp4' || 'm4v' => 'video/mp4',
    'webm' || 'mkv' => 'video/webm',
    'ogg' || 'ogv' => 'video/ogg',
    'avi' => 'video/x-msvideo',
    'mov' => 'video/quicktime',
    _ => 'video/mp4',
  };

  bool get inProgress => (position ?? 0) > 0;

  /// Watched to the end: the server keeps no position for it, though it was
  /// played.
  bool get watched => position == null && watchedAt != null;

  /// How far through it the user is, from 0 to 1, or null when not started
  /// or watched.
  double? get progress {
    final at = position;
    final length = duration;
    if (at == null || at <= 0 || length == null || length <= 0) return null;
    return (at / length).clamp(0.0, 1.0);
  }

  /// The same video at a new [position] (null for watched), saved at [at].
  Video withPosition(int? position, {int? at}) => Video.fromJson({
    ...toJson(),
    'position': position,
    'watchedAt': at ?? watchedAt,
  });

  @override
  bool operator ==(Object other) =>
      other is Video &&
      other.id == id &&
      other.position == position &&
      other.watchedAt == watchedAt &&
      other.thumbnail == thumbnail &&
      other.title == title;

  @override
  int get hashCode => Object.hash(id, position, watchedAt, thumbnail, title);
}

/// A subtitle file beside a video, served as WebVTT at [url].
class VideoSubtitle {
  final String label;

  /// The language code its file name carries, when it carries one.
  final String? language;
  final String url;

  const VideoSubtitle({required this.label, this.language, required this.url});

  factory VideoSubtitle.fromJson(Map<String, dynamic> json) => VideoSubtitle(
    label: _text(json['label']) ?? '',
    language: _text(json['language']),
    url: _text(json['url']) ?? '',
  );

  static List<VideoSubtitle> listFromJson(Map<String, dynamic> json) => [
    for (final s in (json['subtitles'] as List?) ?? const [])
      if (s is Map) VideoSubtitle.fromJson(s.cast<String, dynamic>()),
  ]..removeWhere((s) => s.url.isEmpty);
}

/// A show: the user's videos that name it as their series.
class VideoShow {
  final String name;

  /// In the server's order: by season, then episode, then file.
  final List<Video> videos;

  const VideoShow({required this.name, required this.videos});

  /// The poster of its first episode that has one.
  String? get poster =>
      videos.where((v) => v.thumbnail != null).firstOrNull?.thumbnail;

  /// How many seasons it has, episodes with no season counting as one.
  int get seasonCount => {for (final v in videos) v.season}.length;

  String get slug => videoSeriesSlug(name);
}

/// One season of a show: its episodes, in order. Season 0, or episodes with
/// no season, are the specials.
class VideoSeason {
  final int number;
  final List<Video> episodes;

  const VideoSeason({required this.number, required this.episodes});

  bool get specials => number <= 0;
}

/// The Videos section's library as the web lays it out: what to continue,
/// the shows, and every other video.
class VideoLibrary {
  final List<Video> continueWatching;
  final List<VideoShow> shows;
  final List<Video> others;

  const VideoLibrary({
    required this.continueWatching,
    required this.shows,
    required this.others,
  });

  /// The most videos the continue row holds.
  static const continueLimit = 12;

  factory VideoLibrary.of(List<Video> videos) {
    final started = videos.where((v) => v.inProgress).toList()
      ..sort((a, b) => (b.watchedAt ?? 0).compareTo(a.watchedAt ?? 0));
    final byShow = <String, List<Video>>{};
    final others = <Video>[];
    for (final v in videos) {
      final series = v.series;
      if (series == null) {
        others.add(v);
      } else {
        (byShow[series] ??= []).add(v);
      }
    }
    final names = byShow.keys.toList()
      ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
    return VideoLibrary(
      continueWatching: started.take(continueLimit).toList(),
      shows: [
        for (final name in names)
          VideoShow(name: name, videos: sortEpisodes(byShow[name]!)),
      ],
      others: others,
    );
  }

  bool get isEmpty => shows.isEmpty && others.isEmpty;
}

/// The orders the Videos section lists its shows and other videos in.
enum VideoSort {
  title,

  /// Newest first; a show counts from its newest episode.
  recentlyAdded,

  /// Newest first; a show counts from its latest episode's year.
  year;

  String get id => name;

  static VideoSort fromId(String? id) => VideoSort.values.firstWhere(
    (s) => s.id == id,
    orElse: () => VideoSort.title,
  );
}

typedef _VideoOrder = ({String title, int added, int? year});

Compare<_VideoOrder> _videoCompare(VideoSort sort) {
  final byTitle = byText<_VideoOrder>((o) => o.title);
  return switch (sort) {
    VideoSort.title => byTitle,
    VideoSort.recentlyAdded => thenBy([
      byNumber((o) => o.added, descending: true),
      byTitle,
    ]),
    VideoSort.year => thenBy([
      byNumber((o) => o.year, descending: true),
      byTitle,
    ]),
  };
}

List<Video> sortVideos(Iterable<Video> videos, VideoSort sort) {
  final compare = _videoCompare(sort);
  _VideoOrder order(Video v) =>
      (title: v.displayTitle, added: v.mtime, year: v.year);
  return stableSorted(videos, (a, b) => compare(order(a), order(b)));
}

List<VideoShow> sortShows(Iterable<VideoShow> shows, VideoSort sort) {
  final compare = _videoCompare(sort);
  _VideoOrder order(VideoShow s) {
    final years = [for (final v in s.videos) ?v.year];
    return (
      title: s.name,
      added: s.videos.fold(
        0,
        (newest, v) => v.mtime > newest ? v.mtime : newest,
      ),
      year: years.isEmpty ? null : years.reduce((a, b) => a > b ? a : b),
    );
  }

  return stableSorted(shows, (a, b) => compare(order(a), order(b)));
}

/// [episodes] by season, then episode, then file, as the server orders a
/// series; those missing a number go first, as the specials do.
List<Video> sortEpisodes(List<Video> episodes) => [...episodes]
  ..sort((a, b) {
    final season = (a.season ?? -1).compareTo(b.season ?? -1);
    if (season != 0) return season;
    final episode = (a.episode ?? -1).compareTo(b.episode ?? -1);
    if (episode != 0) return episode;
    return a.path.compareTo(b.path);
  });

/// [episodes], kept in their order, in runs of one season each; a missing
/// season counts as the specials.
List<VideoSeason> groupSeasons(List<Video> episodes) {
  final seasons = <VideoSeason>[];
  for (final v in episodes) {
    final number = v.season ?? 0;
    final last = seasons.lastOrNull;
    if (last != null && last.number == number) {
      last.episodes.add(v);
    } else {
      seasons.add(VideoSeason(number: number, episodes: [v]));
    }
  }
  return seasons;
}

/// How the server names a series in its address: the name's UTF-8 in
/// URL-safe base64, unpadded.
String videoSeriesSlug(String name) =>
    base64Url.encode(utf8.encode(name)).replaceAll('=', '');

int? _int(Object? value) => switch (value) {
  final int i => i,
  final num n => n.toInt(),
  final String s => int.tryParse(s),
  _ => null,
};

String? _text(Object? value) =>
    value is String && value.trim().isNotEmpty ? value : null;
