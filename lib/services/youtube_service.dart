import 'package:flutter/foundation.dart';

import 'package:jukebox_core/models/youtube.dart';
import 'package:jukebox_core/services/api_client.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/services/cache_store.dart';

/// Reads and changes the user's YouTube videos and followed channels on the
/// server, and saves where the user left off in a video there, where the
/// web app reads it too. The last lists read are kept on disk, so the
/// YouTube tab opens at once and offline.
///
/// Cache entries are keyed by account, as the video cache is. Listeners hear
/// of every change to what is kept, for the lists to show it.
class YouTubeService extends ChangeNotifier {
  YouTubeService({ApiClient? api, CacheStore? cache})
    : _api = api ?? ApiClient.instance,
      cache = cache ?? CacheStore('youtube_cache.json');

  static final YouTubeService instance = YouTubeService();

  final ApiClient _api;
  final CacheStore cache;

  String? get _account {
    final creds = AuthService.instance.credentials;
    if (creds == null) return null;
    return '${creds.loginName}@${creds.serverUrl}';
  }

  String get _videosKey => 'youtube_videos:${_account ?? ''}';
  String get _channelsKey => 'youtube_channels:${_account ?? ''}';

  List<YouTubeVideo>? cachedVideos() =>
      cache.getList(_videosKey, YouTubeVideo.fromJson);

  List<YouTubeChannel>? cachedChannels() =>
      cache.getList(_channelsKey, YouTubeChannel.fromJson);

  YouTubeVideo? cachedVideo(int id) =>
      cachedVideos()?.where((v) => v.id == id).firstOrNull;

  @protected
  void keepVideos(List<YouTubeVideo> videos) {
    cache.setList(_videosKey, videos, (v) => v.toJson());
    notifyListeners();
  }

  @protected
  void keepChannels(List<YouTubeChannel> channels) {
    cache.setList(_channelsKey, channels, (c) => c.toJson());
    notifyListeners();
  }

  /// Every video of the user's, the most recently added first.
  Future<List<YouTubeVideo>> fetchVideos() async {
    final videos = await _api.get<Map<String, dynamic>, List<YouTubeVideo>>(
      '/youtube',
      fromJson: _videos,
    );
    keepVideos(videos);
    return videos;
  }

  /// The channels the user follows, by name. Reading them also tells the
  /// server their new-video notifications are seen.
  Future<List<YouTubeChannel>> fetchChannels() async {
    final channels = await _api.get<Map<String, dynamic>, List<YouTubeChannel>>(
      '/youtube/channels',
      fromJson: _channels,
    );
    keepChannels(channels);
    return channels;
  }

  Future<YouTubeVideo> fetchVideo(int id) async {
    final video = await _api.get<Map<String, dynamic>, YouTubeVideo>(
      '/youtube/$id',
      fromJson: YouTubeVideo.fromJson,
    );
    _replace(video);
    return video;
  }

  /// Saves the video at [url] (a watch, youtu.be, shorts, live or embed link,
  /// or a video id). One already saved is answered as is.
  Future<YouTubeVideo> addVideo(String url) async {
    final video = await _api.post<Map<String, dynamic>, YouTubeVideo>(
      '/youtube',
      body: {'url': url},
      fromJson: YouTubeVideo.fromJson,
    );
    final videos = cachedVideos() ?? const [];
    keepVideos([video, ...videos.where((v) => v.id != video.id)]);
    return video;
  }

  /// Follows the channel at [url] (an @handle, /channel/, /c/ or /user/
  /// link, its feed, or a UC… id); its latest videos come in at once. One
  /// already followed is answered as is.
  Future<YouTubeChannel> followChannel(String url) async {
    final channel = await _api.post<Map<String, dynamic>, YouTubeChannel>(
      '/youtube/channels',
      body: {'url': url},
      fromJson: YouTubeChannel.fromJson,
    );
    final channels = [
      ...?cachedChannels()?.where((c) => c.id != channel.id),
      channel,
    ]..sort(_byTitle);
    keepChannels(channels);
    return channel;
  }

  /// Turns notifications of channel [id]'s new videos on or off.
  Future<YouTubeChannel> setNotify(int id, bool notify) async {
    final channel = await _api.put<Map<String, dynamic>, YouTubeChannel>(
      '/youtube/channels/$id',
      body: {'notifyNewVideos': notify},
      fromJson: YouTubeChannel.fromJson,
    );
    final channels = cachedChannels();
    if (channels != null) {
      keepChannels([for (final c in channels) c.id == id ? channel : c]);
    }
    return channel;
  }

  /// Stops following channel [id]. Its videos go too, except those in a
  /// playlist, so the videos are read again afterwards.
  Future<void> unfollow(int id) async {
    await _api.delete('/youtube/channels/$id');
    final channels = cachedChannels();
    if (channels != null) {
      keepChannels([
        for (final c in channels)
          if (c.id != id) c,
      ]);
    }
  }

  /// Checks every followed channel for new videos now. Answers how many
  /// came in.
  Future<int> refreshChannels() => _api.post<Map<String, dynamic>, int>(
    '/youtube/channels/refresh',
    fromJson: (data) => (data['added'] as num?)?.toInt() ?? 0,
  );

  /// Removes video [id] from Jukebox and from the playlists it's in.
  Future<void> removeVideo(int id) async {
    await _api.delete('/youtube/$id');
    final videos = cachedVideos();
    if (videos != null) {
      keepVideos([
        for (final v in videos)
          if (v.id != id) v,
      ]);
    }
  }

  /// Saves [seconds] into video [id] as where the user left off, with its
  /// [duration] as the player gives it. Answers the position the server
  /// keeps: null once it counts the video watched.
  Future<int?> saveProgress(int id, int seconds, {int? duration}) async {
    final kept = await _api.put<Map<String, dynamic>, int?>(
      '/youtube/$id/progress',
      body: {
        'position': seconds < 0 ? 0 : seconds,
        if (duration != null && duration > 0) 'duration': duration,
      },
      fromJson: (data) {
        final p = data['position'];
        return p is num ? p.toInt() : null;
      },
    );
    recordProgress(id, kept, duration: duration);
    return kept;
  }

  /// Notes [position] as video [id]'s place in what is kept, so the lists
  /// show it before they are read again.
  void recordProgress(int id, int? position, {int? duration, DateTime? at}) {
    final seconds = (at ?? DateTime.now()).millisecondsSinceEpoch ~/ 1000;
    final videos = cachedVideos();
    if (videos == null || !videos.any((v) => v.id == id)) return;
    keepVideos([
      for (final v in videos)
        v.id == id
            ? v.withPosition(
                position,
                at: seconds,
                duration: duration != null && duration > 0 ? duration : null,
              )
            : v,
    ]);
  }

  void _replace(YouTubeVideo video) {
    final videos = cachedVideos();
    if (videos == null || !videos.any((v) => v.id == video.id)) return;
    keepVideos([for (final v in videos) v.id == video.id ? video : v]);
  }

  static int _byTitle(YouTubeChannel a, YouTubeChannel b) =>
      a.displayTitle.toLowerCase().compareTo(b.displayTitle.toLowerCase());

  static List<YouTubeVideo> _videos(Map<String, dynamic> data) => [
    for (final item in (data['videos'] as List?) ?? const [])
      if (item is Map) YouTubeVideo.fromJson(item.cast<String, dynamic>()),
  ]..removeWhere((v) => v.id <= 0 || v.videoId.isEmpty);

  static List<YouTubeChannel> _channels(Map<String, dynamic> data) => [
    for (final item in (data['channels'] as List?) ?? const [])
      if (item is Map) YouTubeChannel.fromJson(item.cast<String, dynamic>()),
  ]..removeWhere((c) => c.id <= 0);
}
