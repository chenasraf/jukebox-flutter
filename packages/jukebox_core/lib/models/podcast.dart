import 'package:jukebox_core/utils/sorting.dart';

/// The orders the Podcasts section lists subscriptions in.
enum PodcastSort {
  title,
  author;

  String get id => name;

  static PodcastSort fromId(String? id) => PodcastSort.values.firstWhere(
    (s) => s.id == id,
    orElse: () => PodcastSort.title,
  );
}

List<PodcastSubscription> sortPodcasts(
  Iterable<PodcastSubscription> podcasts,
  PodcastSort sort,
) {
  final byTitle = byText<PodcastSubscription>((p) => p.displayTitle);
  return stableSorted(podcasts, switch (sort) {
    PodcastSort.title => byTitle,
    PodcastSort.author => thenBy([byText((p) => p.author), byTitle]),
  });
}

/// The order a podcast's episodes are listed and played in.
enum EpisodeOrder {
  newest,
  oldest;

  String get id => name;

  static EpisodeOrder fromId(String? id) =>
      id == 'oldest' ? EpisodeOrder.oldest : EpisodeOrder.newest;
}

/// A podcast the user is subscribed to, as `GET /podcasts/subscriptions`
/// returns it.
class PodcastSubscription {
  final int id;
  final String? title;
  final String? author;
  final String? description;
  final String? url;

  /// Absolute URL of the cover, served by Jukebox behind the session's auth.
  /// Carries a version of the image, so a changed cover is a new URL.
  final String? image;
  final EpisodeOrder episodeOrder;
  final bool favorited;
  final bool hidePlayed;
  final String? lastFetchError;
  final List<String> groups;

  const PodcastSubscription({
    required this.id,
    this.title,
    this.author,
    this.description,
    this.url,
    this.image,
    this.episodeOrder = EpisodeOrder.newest,
    this.favorited = false,
    this.hidePlayed = false,
    this.lastFetchError,
    this.groups = const [],
  });

  /// The title, falling back to the feed address while the server has yet to
  /// read the feed.
  String get displayTitle {
    final t = title?.trim();
    if (t != null && t.isNotEmpty) return t;
    return url ?? '';
  }

  factory PodcastSubscription.fromJson(Map<String, dynamic> json) =>
      PodcastSubscription(
        id: _int(json['id']) ?? 0,
        title: json['title'] as String?,
        author: json['author'] as String?,
        description: json['description'] as String?,
        url: json['url'] as String?,
        image: json['image'] as String?,
        episodeOrder: EpisodeOrder.fromId(json['episode_order'] as String?),
        favorited: json['favorited'] == true,
        hidePlayed: json['hide_played'] == true,
        lastFetchError: json['last_fetch_error'] as String?,
        groups: [
          for (final g in (json['groups'] as List?) ?? const [])
            if (g is String) g,
        ],
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'author': author,
    'description': description,
    'url': url,
    'image': image,
    'episode_order': episodeOrder.id,
    'favorited': favorited,
    'hide_played': hidePlayed,
    'last_fetch_error': lastFetchError,
    'groups': groups,
  };

  PodcastSubscription copyWith({
    EpisodeOrder? episodeOrder,
    bool? hidePlayed,
  }) => PodcastSubscription(
    id: id,
    title: title,
    author: author,
    description: description,
    url: url,
    image: image,
    episodeOrder: episodeOrder ?? this.episodeOrder,
    favorited: favorited,
    hidePlayed: hidePlayed ?? this.hidePlayed,
    lastFetchError: lastFetchError,
    groups: groups,
  );
}

/// One episode of a podcast, with the user's progress through it.
class PodcastEpisode {
  final int id;

  /// The feed's own id for the episode, which the server files listening
  /// under and hands on to gpodder.
  final String? guid;
  final int? subscriptionId;
  final String? title;
  final DateTime? pubDate;

  /// Length in seconds, when the feed gives one.
  final int? duration;

  /// A plain-text summary of the show notes; the full notes come separately.
  final String? description;

  /// The podcast's cover, the same URL as its subscription's.
  final String? image;
  final String? podcastTitle;

  /// Whether the user has finished the episode, by the server's measure.
  final bool played;

  /// Seconds into the episode the user's latest play reached.
  final int? position;

  /// When the user's latest play happened, in unix seconds.
  final int? lastPlayedAt;

  /// Whether the server keeps a copy in the user's podcast folder.
  final bool downloaded;

  const PodcastEpisode({
    required this.id,
    this.guid,
    this.subscriptionId,
    this.title,
    this.pubDate,
    this.duration,
    this.description,
    this.image,
    this.podcastTitle,
    this.played = false,
    this.position,
    this.lastPlayedAt,
    this.downloaded = false,
  });

  factory PodcastEpisode.fromJson(Map<String, dynamic> json) => PodcastEpisode(
    id: _int(json['id']) ?? 0,
    guid: json['guid'] as String?,
    subscriptionId: _int(json['subscription_id']),
    title: json['title'] as String?,
    pubDate: DateTime.tryParse(json['pub_date'] as String? ?? ''),
    duration: _int(json['duration']),
    description: json['description'] as String?,
    image: json['image'] as String?,
    podcastTitle: json['podcast_title'] as String?,
    played: json['played'] == true,
    position: _int(json['position']),
    lastPlayedAt: _int(json['last_played_at']),
    downloaded: json['downloaded'] == true,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'guid': guid,
    'subscription_id': subscriptionId,
    'title': title,
    'pub_date': pubDate?.toIso8601String(),
    'duration': duration,
    'description': description,
    'image': image,
    'podcast_title': podcastTitle,
    'played': played,
    'position': position,
    'last_played_at': lastPlayedAt,
    'downloaded': downloaded,
  };

  PodcastEpisode copyWith({bool? played, int? position, int? lastPlayedAt}) =>
      PodcastEpisode(
        id: id,
        guid: guid,
        subscriptionId: subscriptionId,
        title: title,
        pubDate: pubDate,
        duration: duration,
        description: description,
        image: image,
        podcastTitle: podcastTitle,
        played: played ?? this.played,
        position: position ?? this.position,
        lastPlayedAt: lastPlayedAt ?? this.lastPlayedAt,
        downloaded: downloaded,
      );

  /// Started and not finished. An episode marked unplayed has position 0, so
  /// it reads as not started rather than in progress.
  bool get inProgress => !played && (position ?? 0) > 0;

  /// How far through the episode the user is, from 0 to 1, or null when the
  /// episode isn't in progress or its length is unknown.
  double? get progress {
    final total = duration;
    if (!inProgress || total == null || total <= 0) return null;
    return (position! / total).clamp(0.0, 1.0);
  }

  /// Seconds left to listen to, or null when the episode isn't in progress or
  /// its length is unknown.
  int? get remainingSeconds {
    final total = duration;
    if (!inProgress || total == null || total <= 0) return null;
    final left = total - position!;
    return left < 0 ? 0 : left;
  }
}

int? _int(Object? v) => switch (v) {
  int i => i,
  num n => n.toInt(),
  String s => int.tryParse(s),
  _ => null,
};

/// Episodes to offer for continuing: started and not finished, the most
/// recently listened to first.
List<PodcastEpisode> selectContinueEpisodes(Iterable<PodcastEpisode> episodes) {
  final picked = episodes.where((e) => e.inProgress).toList();
  final indexed = [for (var i = 0; i < picked.length; i++) (i, picked[i])];
  indexed.sort((a, b) {
    final byActivity = (b.$2.lastPlayedAt ?? 0).compareTo(
      a.$2.lastPlayedAt ?? 0,
    );
    return byActivity != 0 ? byActivity : a.$1.compareTo(b.$1);
  });
  return [for (final e in indexed) e.$2];
}

/// Favourites first, each group keeping the order the server gave.
List<PodcastSubscription> sortSubscriptions(
  Iterable<PodcastSubscription> subscriptions,
) {
  final list = subscriptions.toList();
  return [
    ...list.where((s) => s.favorited),
    ...list.where((s) => !s.favorited),
  ];
}

/// [episodes] in [order] by publication date, the undated ones last for
/// newest-first and first for oldest-first, as the server sorts them.
List<PodcastEpisode> orderEpisodes(
  Iterable<PodcastEpisode> episodes,
  EpisodeOrder order,
) {
  final list = episodes.toList();
  int stamp(PodcastEpisode e) => e.pubDate?.millisecondsSinceEpoch ?? 0;
  // List.sort isn't stable, and episodes sharing a date must keep the order
  // the server gave them rather than shuffle between refreshes.
  final indexed = [for (var i = 0; i < list.length; i++) (i, list[i])];
  indexed.sort((a, b) {
    final byDate = order == EpisodeOrder.newest
        ? stamp(b.$2).compareTo(stamp(a.$2))
        : stamp(a.$2).compareTo(stamp(b.$2));
    return byDate != 0 ? byDate : a.$1.compareTo(b.$1);
  });
  return [for (final e in indexed) e.$2];
}
