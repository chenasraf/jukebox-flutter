import 'package:jukebox_core/models/playlist.dart';
import 'package:jukebox_core/models/podcast.dart';
import 'package:jukebox_core/models/youtube.dart';
import 'package:jukebox_core/services/api_client.dart';

import 'package:jukebox/services/playlist_service.dart';
import 'package:jukebox/services/podcast_service.dart';

/// A podcast subscribed to from a shared link, and whether it was one the
/// user already had.
typedef SharedPodcast = ({PodcastSubscription subscription, bool existing});

/// A YouTube video or channel as the server keeps it.
class SharedYouTubeItem {
  final int id;
  final String? title;

  /// The video, as the server answered a save with it; null for a channel.
  final YouTubeVideo? video;

  const SharedYouTubeItem({required this.id, this.title, this.video});

  factory SharedYouTubeItem.fromJson(Map<String, dynamic> json) {
    final video = json['videoId'] is String
        ? YouTubeVideo.fromJson(json)
        : null;
    return SharedYouTubeItem(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String?,
      video: video != null && video.videoId.isNotEmpty ? video : null,
    );
  }
}

/// A playlist things can be added to: the user's own, and not a smart one,
/// which fills itself.
class PlaylistChoice {
  final int id;
  final String name;

  const PlaylistChoice({required this.id, required this.name});
}

/// Turns a link shared from another app into something on the server: a
/// podcast subscription, a saved YouTube video, a followed channel, or a
/// playlist entry.
class SharedLinkService {
  SharedLinkService({
    ApiClient? api,
    PodcastService? podcasts,
    PlaylistService? playlists,
  }) : _api = api ?? ApiClient.instance,
       _podcasts = podcasts ?? PodcastService.instance,
       _playlists = playlists ?? PlaylistService.instance;

  static final SharedLinkService instance = SharedLinkService();

  final ApiClient _api;
  final PodcastService _podcasts;
  final PlaylistService _playlists;

  /// Subscribes to the feed at [url]. A podcast the cached lists already hold
  /// under that address is answered from them, without asking the server.
  Future<SharedPodcast> subscribePodcast(String url) async {
    final known = _podcasts.cachedSubscriptions() ?? const [];
    final cached = known.where((s) => s.url == url).firstOrNull;
    if (cached != null) return (subscription: cached, existing: true);
    final subscription = await _api
        .post<Map<String, dynamic>, PodcastSubscription>(
          '/podcasts/subscriptions',
          body: {'url': url},
          fromJson: (data) => PodcastSubscription.fromJson(
            data['subscription'] as Map<String, dynamic>,
          ),
        );
    return (
      subscription: subscription,
      existing: known.any((s) => s.id == subscription.id),
    );
  }

  /// Saves the YouTube video at [url]; one already saved is answered as is.
  Future<SharedYouTubeItem> saveYouTubeVideo(String url) =>
      _api.post<Map<String, dynamic>, SharedYouTubeItem>(
        '/youtube',
        body: {'url': url},
        fromJson: SharedYouTubeItem.fromJson,
      );

  /// Follows the YouTube channel at [url]; one already followed is answered
  /// as is.
  Future<SharedYouTubeItem> followYouTubeChannel(String url) =>
      _api.post<Map<String, dynamic>, SharedYouTubeItem>(
        '/youtube/channels',
        body: {'url': url},
        fromJson: SharedYouTubeItem.fromJson,
      );

  /// The playlists a saved item can be added to. Playlists shared with the
  /// user are left out: only the owner can add to them.
  Future<List<PlaylistChoice>> fetchPlaylistChoices() async => [
    for (final p in await _playlists.fetchPlaylists())
      if (p.editable) PlaylistChoice(id: p.id, name: p.name),
  ];

  /// Adds a saved YouTube video to the end of [playlistId]. Answers whether
  /// the server took it; it skips anything not in the library.
  Future<bool> addYouTubeVideoToPlaylist(int playlistId, int videoId) async =>
      await _playlists.addItems(playlistId, [
        PlaylistItemRef(PlaylistEntryType.youtube, videoId),
      ]) >
      0;
}
