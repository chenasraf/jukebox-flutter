import 'package:jukebox_core/services/api_client.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/services/cache_store.dart';

/// How far the skip buttons jump for podcasts, in seconds, as the user set it
/// in Jukebox's settings on the server.
class SkipIntervals {
  final int back;
  final int forward;

  const SkipIntervals({required this.back, required this.forward});

  static const defaults = SkipIntervals(back: 15, forward: 30);

  /// The lengths the web settings offer. Anything else the server holds is
  /// read as unset, so a stray value can't make a button jump by an hour.
  static const allowed = [5, 10, 15, 30, 45, 60];

  /// The podcast intervals from `GET /settings`, each falling back to its
  /// default when absent or not one of [allowed].
  factory SkipIntervals.fromSettings(Map<String, dynamic> settings) =>
      SkipIntervals(
        back: _seconds(settings['podcast_skip_back']) ?? defaults.back,
        forward: _seconds(settings['podcast_skip_forward']) ?? defaults.forward,
      );

  static int? _seconds(Object? value) {
    final n = switch (value) {
      int i => i,
      num n => n.toInt(),
      String s => int.tryParse(s.trim()),
      _ => null,
    };
    return n != null && allowed.contains(n) ? n : null;
  }

  Map<String, dynamic> toJson() => {
    'podcast_skip_back': back,
    'podcast_skip_forward': forward,
  };

  @override
  bool operator ==(Object other) =>
      other is SkipIntervals && other.back == back && other.forward == forward;

  @override
  int get hashCode => Object.hash(back, forward);
}

/// Where the queue, position, speed and skip intervals are kept on this
/// device, per account.
final CacheStore playerCache = CacheStore('player_cache.json');

/// The account key every player cache entry is filed under, so a later
/// account switcher finds each account's queue apart.
String? playerAccountKey() {
  final creds = AuthService.instance.credentials;
  if (creds == null) return null;
  return '${creds.loginName}@${creds.serverUrl}';
}

/// Reads the playback settings the web settings dialog writes, keeping the
/// last answer so the skip buttons know their lengths offline.
class PlaybackSettingsService {
  PlaybackSettingsService({ApiClient? api, required this.cache})
    : _api = api ?? ApiClient.instance;

  final ApiClient _api;
  final CacheStore cache;

  String get _key => 'settings:${playerAccountKey() ?? ''}';

  SkipIntervals cachedSkipIntervals() {
    final saved = cache.getObject(_key);
    return saved == null
        ? SkipIntervals.defaults
        : SkipIntervals.fromSettings(saved);
  }

  Future<SkipIntervals> fetchSkipIntervals() async {
    final intervals = await _api.get<Map<String, dynamic>, SkipIntervals>(
      '/settings',
      fromJson: SkipIntervals.fromSettings,
    );
    cache.set(_key, intervals.toJson());
    return intervals;
  }
}
