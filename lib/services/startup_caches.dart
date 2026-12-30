import 'package:jukebox_core/services/cache_store.dart';

import 'package:jukebox/player/playback_settings.dart';
import 'package:jukebox/services/audiobook_service.dart';
import 'package:jukebox/services/music_service.dart';
import 'package:jukebox/services/playlist_service.dart';
import 'package:jukebox/services/podcast_service.dart';
import 'package:jukebox/services/radio_service.dart';
import 'package:jukebox/services/search_service.dart';
import 'package:jukebox/services/video_service.dart';
import 'package:jukebox/services/youtube_service.dart';

final List<CacheStore> _startupCaches = [
  PodcastService.instance.cache,
  AudiobookService.instance.cache,
  MusicService.instance.cache,
  RadioService.instance.cache,
  VideoService.instance.cache,
  YouTubeService.instance.cache,
  PlaylistService.instance.cache,
  SearchService.instance.cache,
  playerCache,
];

/// The service caches the app reads from disk before its first frame. A
/// [CacheStore] holds nothing until it is loaded, so a cache missing here reads
/// empty after every cold start: whatever it saved only shows up again once a
/// sync refetches it, and never while offline.
List<CacheStore> get startupCaches => List.unmodifiable(_startupCaches);

/// Add [cache] to [startupCaches]. Registering one twice keeps one entry.
void registerStartupCache(CacheStore cache) {
  if (!_startupCaches.contains(cache)) _startupCaches.add(cache);
}

Future<void> loadStartupCaches() =>
    Future.wait([for (final cache in startupCaches) cache.load()]);

/// Sign-out wipes the same set, so the next account on this device never
/// starts from the previous one's data.
Future<void> clearStartupCaches() =>
    Future.wait([for (final cache in startupCaches) cache.clear()]);
