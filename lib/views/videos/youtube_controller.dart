import 'package:flutter/foundation.dart';

import 'package:jukebox_core/models/youtube.dart';
import 'package:jukebox_core/services/diagnostic_log.dart';

import 'package:jukebox/services/youtube_service.dart';
import 'package:jukebox/views/share/shared_link_kind.dart';
import 'package:jukebox/views/videos/youtube_link.dart';

/// What adding a link to the YouTube tab came to.
sealed class YouTubeAddResult {
  const YouTubeAddResult();
}

class YouTubeVideoAdded extends YouTubeAddResult {
  final YouTubeVideo video;
  const YouTubeVideoAdded(this.video);
}

class YouTubeChannelFollowed extends YouTubeAddResult {
  final YouTubeChannel channel;
  const YouTubeChannelFollowed(this.channel);
}

/// The YouTube tab's videos and channels: painted from the cache first,
/// then read afresh from the server, and changed there by what the tab
/// offers.
class YouTubeController extends ChangeNotifier {
  YouTubeController({YouTubeService? service})
    : service = service ?? YouTubeService.instance {
    this.service.addListener(_onKept);
  }

  final YouTubeService service;

  List<YouTubeVideo>? _videos;
  List<YouTubeChannel>? _channels;
  YouTubeLibrary? _library;

  /// Every video, the most recently added first; null before anything has
  /// loaded.
  List<YouTubeVideo>? get videos => _videos;

  List<YouTubeChannel> get channels => _channels ?? const [];

  YouTubeLibrary? get library =>
      _library ??= _videos == null ? null : YouTubeLibrary.of(_videos!);

  bool _refreshing = false;
  bool get refreshing => _refreshing;

  bool _checking = false;

  /// Whether the channels are being checked for new videos now.
  bool get checking => _checking;

  /// Whether the last refresh failed. Whatever was cached still shows.
  bool _failed = false;
  bool get failed => _failed;

  bool _disposed = false;

  void _set({List<YouTubeVideo>? videos, List<YouTubeChannel>? channels}) {
    if (videos != null) {
      _videos = videos;
      _library = null;
    }
    if (channels != null) _channels = channels;
  }

  Future<void> load() {
    _set(videos: service.cachedVideos(), channels: service.cachedChannels());
    _notify();
    return refresh();
  }

  Future<void> refresh() async {
    if (_refreshing) return;
    _refreshing = true;
    _notify();
    try {
      final (videos, channels) = await (
        service.fetchVideos(),
        service.fetchChannels(),
      ).wait;
      _set(videos: videos, channels: channels);
      _failed = false;
    } catch (e) {
      DiagnosticLog.instance.warning('youtube', 'YouTube not read: $e');
      _failed = true;
    }
    _refreshing = false;
    _notify();
  }

  void _onKept() {
    _set(videos: service.cachedVideos(), channels: service.cachedChannels());
    _notify();
  }

  /// The channel [id], as last read.
  YouTubeChannel? channel(int id) =>
      channels.where((c) => c.id == id).firstOrNull;

  /// The videos that came in from channel [id], newest first.
  List<YouTubeVideo> videosOf(int id) => channelVideos(_videos ?? const [], id);

  int newCount(int channelId) => newVideoCount(_videos ?? const [], channelId);

  /// Adds the video or follows the channel [text] links to. Throws an
  /// [ArgumentError] for text that names neither, and what the server said
  /// when it refused.
  Future<YouTubeAddResult> add(String text) async {
    final url = text.trim();
    switch (classifyYouTubeInput(url)) {
      case SharedLinkKind.youtubeChannel:
        final channel = await service.followChannel(url);
        // Its latest videos came in with it.
        await _rereadVideos();
        return YouTubeChannelFollowed(channel);
      case SharedLinkKind.youtubeVideo:
        return YouTubeVideoAdded(await service.addVideo(url));
      default:
        throw ArgumentError.value(url, 'url', 'not a YouTube video or channel');
    }
  }

  /// Checks the channels for new videos, then reads everything again.
  /// Answers how many came in.
  Future<int> checkChannels() async {
    _checking = true;
    _notify();
    try {
      final added = await service.refreshChannels();
      await refresh();
      return added;
    } finally {
      _checking = false;
      _notify();
    }
  }

  Future<void> setNotify(YouTubeChannel channel, bool notify) async {
    final before = _channels;
    // Shown at once, put back should the server refuse.
    _set(
      channels: [
        for (final c in channels) c.id == channel.id ? c.withNotify(notify) : c,
      ],
    );
    _notify();
    try {
      await service.setNotify(channel.id, notify);
    } catch (_) {
      _channels = before;
      _notify();
      rethrow;
    }
  }

  Future<void> unfollow(YouTubeChannel channel) async {
    await service.unfollow(channel.id);
    await _rereadVideos();
  }

  Future<void> remove(YouTubeVideo video) => service.removeVideo(video.id);

  Future<void> _rereadVideos() async {
    try {
      await service.fetchVideos();
    } catch (e) {
      DiagnosticLog.instance.warning('youtube', 'YouTube videos not read: $e');
    }
  }

  /// The video [id], from the list or else the server.
  Future<YouTubeVideo?> find(int id) async {
    final listed = _videos?.where((v) => v.id == id).firstOrNull;
    if (listed != null) return listed;
    try {
      return await service.fetchVideo(id);
    } catch (e) {
      DiagnosticLog.instance.warning('youtube', 'Video $id not read: $e');
      return null;
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    service.removeListener(_onKept);
    super.dispose();
  }
}
