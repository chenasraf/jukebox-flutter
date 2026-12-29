import 'package:flutter/foundation.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/services/image_bytes_cache.dart';
import 'package:jukebox_core/sync/sync_manager.dart';

/// Disk cache for Nextcloud-served images, shared by the display path and the
/// background prefetcher so proactively downloaded images are the exact files
/// the UI later reads.
///
/// flutter_cache_manager's default store caps at 200 objects and evicts by
/// least-recent use; a library's artwork overruns that quickly and images
/// disappear offline. This store raises the object cap and stale window so
/// prefetched images survive until they're genuinely stale.
class _JukeboxImageCacheManager extends CacheManager with ImageCacheManager {
  _JukeboxImageCacheManager()
    : super(
        Config(
          'jukeboxImageCache',
          stalePeriod: const Duration(days: 180),
          maxNrOfCacheObjects: 3000,
          fileService: ImageBytesCache.fileService,
        ),
      );
}

class ImageCacheService {
  ImageCacheService._();
  static final ImageCacheService instance = ImageCacheService._();

  /// Backing store for both the display widgets and the prefetcher.
  late final ImageCacheManager manager = _JukeboxImageCacheManager();

  /// Hand core's providers this store. Called at boot, before anything draws:
  /// the phone's budget is the one thing about the image path that is the
  /// phone's own.
  void install() => ImageBytesCache.install(() => manager);

  /// Concurrent downloads during a prefetch pass, bounding load on the
  /// connection and the server's preview generator.
  static const _maxConcurrent = 4;

  Map<String, String> get _headers =>
      AuthService.instance.credentials?.basicAuthHeaders ?? const {};

  /// Download [urls] with bounded concurrency, skipping any already on disk and
  /// bailing the moment connectivity drops. Fire-and-forget: runs only while
  /// online and never throws.
  Future<void> prefetch(Iterable<String> urls) async {
    if (!SyncManager.instance.isOnline) return;
    final headers = _headers;
    if (headers.isEmpty) return;

    final queue = urls.toList();
    var next = 0;

    Future<void> worker() async {
      while (next < queue.length) {
        if (!SyncManager.instance.isOnline) return;
        final url = queue[next++];
        try {
          if (await manager.getFileFromCache(url) != null) continue;
          await manager.downloadFile(url, authHeaders: headers);
        } catch (e) {
          debugPrint('[ImageCacheService] prefetch failed for $url: $e');
        }
      }
    }

    await Future.wait([for (var i = 0; i < _maxConcurrent; i++) worker()]);
  }
}
