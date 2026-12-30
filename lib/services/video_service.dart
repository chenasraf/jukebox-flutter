import 'dart:convert';

import 'package:flutter/foundation.dart';

import 'package:jukebox_core/models/video.dart';
import 'package:jukebox_core/services/api_client.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/services/cache_store.dart';

/// Reads the user's videos, a series' episodes and a video's subtitles from
/// the server, and saves where the user left off in a video there, where the
/// web app reads it too. The last lists read are kept on disk, so the Videos
/// section opens at once and offline.
///
/// Cache entries are keyed by account, as the podcast cache is. Listeners
/// hear of each place saved, for the lists to show it.
class VideoService extends ChangeNotifier {
  VideoService({ApiClient? api, CacheStore? cache})
    : _api = api ?? ApiClient.instance,
      cache = cache ?? CacheStore('video_cache.json');

  static final VideoService instance = VideoService();

  final ApiClient _api;
  final CacheStore cache;

  String? get _account {
    final creds = AuthService.instance.credentials;
    if (creds == null) return null;
    return '${creds.loginName}@${creds.serverUrl}';
  }

  String get _videosKey => 'videos:${_account ?? ''}';
  String _seriesKey(String name) => 'series:${_account ?? ''}:$name';

  List<Video>? cachedVideos() => cache.getList(_videosKey, Video.fromJson);

  List<Video>? cachedSeries(String name) =>
      cache.getList(_seriesKey(name), Video.fromJson);

  /// Keeps [videos] as the list read last.
  @protected
  void keepVideos(List<Video> videos) =>
      cache.setList(_videosKey, videos, (v) => v.toJson());

  /// Keeps [videos] as series [name]'s episodes read last.
  @protected
  void keepSeries(String name, List<Video> videos) =>
      cache.setList(_seriesKey(name), videos, (v) => v.toJson());

  /// The video as the lists last had it, if any does.
  Video? cachedVideo(int id) =>
      cachedVideos()?.where((v) => v.id == id).firstOrNull;

  /// Every video of the user's, in the server's order.
  Future<List<Video>> fetchVideos() async {
    final videos = await _api.get<Map<String, dynamic>, List<Video>>(
      '/video',
      fromJson: _videos,
    );
    keepVideos(videos);
    return videos;
  }

  /// The episodes of the series [name], by season and episode.
  Future<List<Video>> fetchSeries(String name) async {
    final videos = await _api.get<Map<String, dynamic>, List<Video>>(
      '/video/series/${videoSeriesSlug(name)}',
      fromJson: _videos,
    );
    keepSeries(name, videos);
    return videos;
  }

  Future<Video> fetchVideo(int id) async {
    final video = await _api.get<Map<String, dynamic>, Video>(
      '/video/$id',
      fromJson: Video.fromJson,
    );
    _remember(video);
    return video;
  }

  Future<List<VideoSubtitle>> fetchSubtitles(int id) =>
      _api.get<Map<String, dynamic>, List<VideoSubtitle>>(
        '/video/$id/subtitles',
        fromJson: VideoSubtitle.listFromJson,
      );

  /// The WebVTT of subtitle [index] of video [id], in the order
  /// [fetchSubtitles] lists them. The server turns SRT into WebVTT.
  Future<String> fetchSubtitleText(int id, int index) async {
    final response = await _api.download('/video/$id/subtitles/$index');
    return utf8.decode(response.bodyBytes, allowMalformed: true);
  }

  /// Saves [seconds] into video [id] as where the user left off; 0 starts it
  /// over. Answers the position the server keeps, null once it counts the
  /// video watched.
  Future<int?> saveProgress(int id, int seconds) async {
    final kept = await _api.put<Map<String, dynamic>, int?>(
      '/video/$id/progress',
      body: {'position': seconds < 0 ? 0 : seconds},
      fromJson: (data) {
        final p = data['position'];
        return p is num ? p.toInt() : null;
      },
    );
    recordProgress(id, kept);
    return kept;
  }

  /// Notes [position] as video [id]'s place in what is kept, so the lists
  /// show it before they are read again.
  void recordProgress(int id, int? position, {DateTime? at}) {
    final seconds = (at ?? DateTime.now()).millisecondsSinceEpoch ~/ 1000;
    Video change(Video v) =>
        v.id == id ? v.withPosition(position, at: seconds) : v;
    final videos = cachedVideos();
    if (videos != null && videos.any((v) => v.id == id)) {
      keepVideos([for (final v in videos) change(v)]);
      final series = videos.firstWhere((v) => v.id == id).series;
      if (series != null) {
        final episodes = cachedSeries(series);
        if (episodes != null) {
          keepSeries(series, [for (final v in episodes) change(v)]);
        }
      }
    }
    notifyListeners();
  }

  void _remember(Video video) {
    final videos = cachedVideos();
    if (videos == null || !videos.any((v) => v.id == video.id)) return;
    keepVideos([for (final v in videos) v.id == video.id ? video : v]);
  }

  static List<Video> _videos(Map<String, dynamic> data) => [
    for (final item in (data['videos'] as List?) ?? const [])
      if (item is Map) Video.fromJson(item.cast<String, dynamic>()),
  ]..removeWhere((v) => v.id <= 0);
}
