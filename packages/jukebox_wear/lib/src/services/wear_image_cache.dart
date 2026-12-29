import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:jukebox_core/services/image_bytes_cache.dart';

/// The watch's own store of preview bytes.
///
/// The phone's budget is actively wrong here: thousands of objects kept for
/// months. On a watch that is a library downloaded over a Bluetooth-proxied
/// link, paid on every launch.
///
/// So the watch keeps only what the wearer actually looked at, and there is no
/// prefetcher. A page asks for what it is about to draw, and whatever that
/// leaves behind is what survives going offline.
class WearImageCache extends CacheManager with ImageCacheManager {
  WearImageCache._()
    : super(
        Config(
          'jukeboxWearImageCache',
          stalePeriod: const Duration(days: 30),
          maxNrOfCacheObjects: 200,
          fileService: ImageBytesCache.fileService,
        ),
      );

  static final WearImageCache instance = WearImageCache._();

  static void install() => ImageBytesCache.install(() => instance);
}
