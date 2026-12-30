import 'package:flutter/foundation.dart';

import 'package:jukebox_core/models/video.dart';
import 'package:jukebox_core/services/diagnostic_log.dart';

import 'package:jukebox/services/video_service.dart';

/// The Videos section's videos: painted from the cache first, then read
/// afresh from the server; places saved while they show come in as they
/// are made.
class VideosController extends ChangeNotifier {
  VideosController({VideoService? service})
    : service = service ?? VideoService.instance {
    this.service.addListener(_onSaved);
  }

  final VideoService service;

  List<Video>? _videos;
  VideoLibrary? _library;

  /// Every video, in the server's order; null before anything has loaded.
  List<Video>? get videos => _videos;

  /// [videos] laid out as the section shows them.
  VideoLibrary? get library =>
      _library ??= _videos == null ? null : VideoLibrary.of(_videos!);

  bool _refreshing = false;
  bool get refreshing => _refreshing;

  /// Whether the last refresh failed. Whatever was cached still shows.
  bool _failed = false;
  bool get failed => _failed;

  bool _disposed = false;

  void _set(List<Video>? videos) {
    _videos = videos;
    _library = null;
  }

  Future<void> load() {
    _set(service.cachedVideos() ?? _videos);
    _notify();
    return refresh();
  }

  Future<void> refresh() async {
    if (_refreshing) return;
    _refreshing = true;
    _notify();
    try {
      _set(await service.fetchVideos());
      _failed = false;
    } catch (e) {
      DiagnosticLog.instance.warning('videos', 'Videos not read: $e');
      _failed = true;
    }
    _refreshing = false;
    _notify();
  }

  void _onSaved() {
    final cached = service.cachedVideos();
    if (cached == null) return;
    _set(cached);
    _notify();
  }

  /// The video [id], from the list or else the server.
  Future<Video?> find(int id) async {
    final listed = _videos?.where((v) => v.id == id).firstOrNull;
    if (listed != null) return listed;
    try {
      return await service.fetchVideo(id);
    } catch (e) {
      DiagnosticLog.instance.warning('videos', 'Video $id not read: $e');
      return null;
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    service.removeListener(_onSaved);
    super.dispose();
  }
}

/// One show's episodes: from the cache first, then the server.
class SeriesController extends ChangeNotifier {
  SeriesController({required this.name, VideoService? service})
    : service = service ?? VideoService.instance {
    this.service.addListener(_onSaved);
  }

  final String name;
  final VideoService service;

  List<Video>? _episodes;
  List<Video>? get episodes => _episodes;

  List<VideoSeason> get seasons => groupSeasons(_episodes ?? const []);

  bool _failed = false;
  bool get failed => _failed;
  bool _disposed = false;

  Future<void> load() {
    _episodes = service.cachedSeries(name) ?? _fromList();
    _notify();
    return refresh();
  }

  /// The show's episodes as the whole list has them, before the show's own
  /// list was ever read.
  List<Video>? _fromList() {
    final listed = service.cachedVideos()?.where((v) => v.series == name);
    return listed == null || listed.isEmpty ? null : sortEpisodes([...listed]);
  }

  Future<void> refresh() async {
    try {
      _episodes = await service.fetchSeries(name);
      _failed = false;
    } catch (e) {
      DiagnosticLog.instance.warning('videos', 'Series not read: $e');
      _failed = true;
    }
    _notify();
  }

  void _onSaved() {
    final cached = service.cachedSeries(name);
    if (cached == null) return;
    _episodes = cached;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    service.removeListener(_onSaved);
    super.dispose();
  }
}
