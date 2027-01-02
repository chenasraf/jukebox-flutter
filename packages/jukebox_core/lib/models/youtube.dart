import 'package:jukebox_core/utils/sorting.dart';

/// The server counts a YouTube video watched once a save reaches this share
/// of its length; it then forgets the position, so the end screen needn't
/// play out.
const double kYouTubeWatchedAt = 0.92;

/// A YouTube video the user saved, or one that came in from a channel they
/// follow.
class YouTubeVideo {
  /// The video's id in Jukebox.
  final int id;

  /// YouTube's own id for it, which the embedded player plays.
  final String videoId;
  final String? title;
  final String? channelName;
  final String? channelUrl;
  final String? thumbnail;

  /// In seconds, once known.
  final int? duration;

  /// When it was saved or came in, in unix seconds.
  final int added;

  /// Where the user left off, in seconds; null when never started or
  /// watched to the end.
  final int? position;

  /// When the user's place was last saved, in unix seconds; null for one
  /// never played.
  final int? watchedAt;

  /// The followed channel it came in from, by its id in Jukebox; null for a
  /// video saved on its own.
  final int? channel;

  /// When YouTube published it, in unix seconds.
  final int? published;

  /// Its watch page on YouTube.
  final String url;

  const YouTubeVideo({
    required this.id,
    required this.videoId,
    this.title,
    this.channelName,
    this.channelUrl,
    this.thumbnail,
    this.duration,
    this.added = 0,
    this.position,
    this.watchedAt,
    this.channel,
    this.published,
    String? url,
  }) : url = url ?? 'https://www.youtube.com/watch?v=$videoId';

  factory YouTubeVideo.fromJson(Map<String, dynamic> json) {
    final videoId = _text(json['videoId']) ?? '';
    return YouTubeVideo(
      id: _int(json['id']) ?? 0,
      videoId: videoId,
      title: _text(json['title']),
      channelName: _text(json['channelName']),
      channelUrl: _text(json['channelUrl']),
      thumbnail: _text(json['thumbnail']),
      duration: _int(json['duration']),
      added: _int(json['added']) ?? 0,
      position: _int(json['position']),
      watchedAt: _int(json['watchedAt']),
      channel: _int(json['channel']),
      published: _int(json['published']),
      url: _text(json['url']),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'videoId': videoId,
    'title': ?title,
    'channelName': ?channelName,
    'channelUrl': ?channelUrl,
    'thumbnail': ?thumbnail,
    'duration': ?duration,
    'added': added,
    'position': ?position,
    'watchedAt': ?watchedAt,
    'channel': ?channel,
    'published': ?published,
    'url': url,
  };

  /// The title, else YouTube's id for it.
  String get displayTitle {
    final t = title?.trim();
    return t != null && t.isNotEmpty ? t : videoId;
  }

  /// Came in from a followed channel and never played, as the web marks it.
  bool get isNew => channel != null && watchedAt == null;

  bool get inProgress => (position ?? 0) > 0;

  /// Played, and the server keeps no position for it: watched to the end.
  bool get watched => position == null && watchedAt != null;

  /// How far through it the user is, from 0 to 1, or null when not started
  /// or watched.
  double? get progress {
    final at = position;
    final length = duration;
    if (at == null || at <= 0 || length == null || length <= 0) return null;
    return (at / length).clamp(0.0, 1.0);
  }

  /// The same video at a new [position] (null for watched), saved at [at],
  /// its length as the player last said when it says one.
  YouTubeVideo withPosition(int? position, {int? at, int? duration}) =>
      YouTubeVideo.fromJson({
        ...toJson(),
        'position': position,
        'watchedAt': at ?? watchedAt,
        'duration': duration ?? this.duration,
      });

  @override
  bool operator ==(Object other) =>
      other is YouTubeVideo &&
      other.id == id &&
      other.position == position &&
      other.watchedAt == watchedAt &&
      other.duration == duration &&
      other.title == title;

  @override
  int get hashCode => Object.hash(id, position, watchedAt, duration, title);
}

/// A YouTube channel the user follows.
class YouTubeChannel {
  /// The channel's id in Jukebox.
  final int id;

  /// YouTube's own id for it, the UC… one.
  final String channelId;
  final String? title;
  final String? thumbnail;
  final String url;
  final int added;

  /// When its feed was last read, in unix seconds.
  final int? lastChecked;

  /// Why its feed couldn't be read the last time, if it couldn't.
  final String? lastError;

  /// Whether the user hears of its new videos.
  final bool notifyNewVideos;

  const YouTubeChannel({
    required this.id,
    required this.channelId,
    this.title,
    this.thumbnail,
    this.url = '',
    this.added = 0,
    this.lastChecked,
    this.lastError,
    this.notifyNewVideos = false,
  });

  factory YouTubeChannel.fromJson(Map<String, dynamic> json) => YouTubeChannel(
    id: _int(json['id']) ?? 0,
    channelId: _text(json['channelId']) ?? '',
    title: _text(json['title']),
    thumbnail: _text(json['thumbnail']),
    url: _text(json['url']) ?? '',
    added: _int(json['added']) ?? 0,
    lastChecked: _int(json['lastChecked']),
    lastError: _text(json['lastError']),
    notifyNewVideos:
        json['notifyNewVideos'] == true || json['notifyNewVideos'] == 1,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'channelId': channelId,
    'title': ?title,
    'thumbnail': ?thumbnail,
    'url': url,
    'added': added,
    'lastChecked': ?lastChecked,
    'lastError': ?lastError,
    'notifyNewVideos': notifyNewVideos,
  };

  /// The title, else YouTube's id for it.
  String get displayTitle {
    final t = title?.trim();
    return t != null && t.isNotEmpty ? t : channelId;
  }

  YouTubeChannel withNotify(bool notify) =>
      YouTubeChannel.fromJson({...toJson(), 'notifyNewVideos': notify});
}

/// The YouTube tab as the web lays it out: what to continue, then every
/// video, newest first.
class YouTubeLibrary {
  final List<YouTubeVideo> continueWatching;

  /// In the server's order: the most recently added first.
  final List<YouTubeVideo> videos;

  const YouTubeLibrary({required this.continueWatching, required this.videos});

  /// The most videos the continue row holds.
  static const continueLimit = 12;

  factory YouTubeLibrary.of(List<YouTubeVideo> videos) => YouTubeLibrary(
    continueWatching:
        (videos.where((v) => v.inProgress).toList()
              ..sort((a, b) => (b.watchedAt ?? 0).compareTo(a.watchedAt ?? 0)))
            .take(continueLimit)
            .toList(),
    videos: videos,
  );

  bool get isEmpty => videos.isEmpty;
}

/// The videos that came in from channel [channelId], newest published first.
List<YouTubeVideo> channelVideos(List<YouTubeVideo> videos, int channelId) =>
    videos.where((v) => v.channel == channelId).toList()
      ..sort((a, b) => (b.published ?? 0).compareTo(a.published ?? 0));

/// The orders the YouTube tab lists videos in.
enum YouTubeSort {
  /// By when YouTube published it, else when it was added; newest first.
  newest,
  recentlyAdded,
  title,
  channel;

  String get id => name;

  static YouTubeSort fromId(String? id) => YouTubeSort.values.firstWhere(
    (s) => s.id == id,
    orElse: () => YouTubeSort.newest,
  );
}

List<YouTubeVideo> sortYouTubeVideos(
  Iterable<YouTubeVideo> videos,
  YouTubeSort sort,
) {
  final newest = thenBy<YouTubeVideo>([
    byNumber((v) => v.published ?? v.added, descending: true),
    byNumber((v) => v.id, descending: true),
  ]);
  return stableSorted(videos, switch (sort) {
    YouTubeSort.newest => newest,
    YouTubeSort.recentlyAdded => thenBy([
      byNumber((v) => v.added, descending: true),
      byNumber((v) => v.id, descending: true),
    ]),
    YouTubeSort.title => thenBy([byText((v) => v.displayTitle), newest]),
    YouTubeSort.channel => thenBy([byText((v) => v.channelName), newest]),
  });
}

/// How many of channel [channelId]'s videos are new to the user.
int newVideoCount(List<YouTubeVideo> videos, int channelId) =>
    videos.where((v) => v.channel == channelId && v.isNew).length;

int? _int(Object? value) => switch (value) {
  final int i => i,
  final num n => n.toInt(),
  final String s => int.tryParse(s),
  _ => null,
};

String? _text(Object? value) =>
    value is String && value.trim().isNotEmpty ? value : null;
