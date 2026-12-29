import 'package:jukebox_core/models/podcast.dart';
import 'package:jukebox_core/services/api_client.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/services/cache_store.dart';

/// Reads the user's podcasts from the server and keeps the last answer on
/// disk, so the Podcasts section opens at once and offline.
///
/// Cache entries are keyed by account: a later account switcher finds each
/// account's lists apart rather than one account's lists under another.
class PodcastService {
  PodcastService({ApiClient? api, CacheStore? cache})
    : _api = api ?? ApiClient.instance,
      cache = cache ?? CacheStore('podcasts_cache.json');

  static final PodcastService instance = PodcastService();

  final ApiClient _api;
  final CacheStore cache;

  String? get _account {
    final creds = AuthService.instance.credentials;
    if (creds == null) return null;
    return '${creds.loginName}@${creds.serverUrl}';
  }

  String _key(String kind) => '$kind:${_account ?? ''}';

  String _episodesKey(int subscriptionId) =>
      '${_key('episodes')}:$subscriptionId';

  List<PodcastSubscription>? cachedSubscriptions() =>
      cache.getList(_key('subscriptions'), PodcastSubscription.fromJson);

  List<PodcastEpisode>? cachedNextEpisodes() =>
      cache.getList(_key('next'), PodcastEpisode.fromJson);

  List<PodcastEpisode>? cachedEpisodes(int subscriptionId) =>
      cache.getList(_episodesKey(subscriptionId), PodcastEpisode.fromJson);

  Future<List<PodcastSubscription>> fetchSubscriptions() async {
    final subs = await _api
        .get<Map<String, dynamic>, List<PodcastSubscription>>(
          '/podcasts/subscriptions',
          fromJson: (data) => [
            for (final s in (data['subscriptions'] as List?) ?? const [])
              PodcastSubscription.fromJson(s as Map<String, dynamic>),
          ],
        );
    cache.setList(_key('subscriptions'), subs, (s) => s.toJson());
    return subs;
  }

  /// Each podcast's next episode, as the server picks it in that podcast's
  /// order: the one in progress when there is one.
  Future<List<PodcastEpisode>> fetchNextEpisodes() async {
    final episodes = await _api.get<Map<String, dynamic>, List<PodcastEpisode>>(
      '/podcasts/next',
      fromJson: _episodes,
    );
    cache.setList(_key('next'), episodes, (e) => e.toJson());
    return episodes;
  }

  Future<List<PodcastEpisode>> fetchEpisodes(int subscriptionId) async {
    final episodes = await _api.get<Map<String, dynamic>, List<PodcastEpisode>>(
      '/podcasts/subscriptions/$subscriptionId/episodes',
      fromJson: _episodes,
    );
    cache.setList(_episodesKey(subscriptionId), episodes, (e) => e.toJson());
    return episodes;
  }

  /// Saves a podcast's settings on the server, where the web app reads them
  /// too, and answers the podcast as it is now.
  Future<PodcastSubscription> updateSettings(
    int subscriptionId, {
    EpisodeOrder? episodeOrder,
    bool? hidePlayed,
  }) async {
    final updated = await _api.put<Map<String, dynamic>, PodcastSubscription>(
      '/podcasts/subscriptions/$subscriptionId',
      body: {'episodeOrder': ?episodeOrder?.id, 'hidePlayed': ?hidePlayed},
      fromJson: PodcastSubscription.fromJson,
    );
    final subs = cachedSubscriptions();
    if (subs != null) {
      cache.setList(_key('subscriptions'), [
        for (final s in subs) s.id == updated.id ? updated : s,
      ], (s) => s.toJson());
    }
    return updated;
  }

  /// An episode's full show notes, as the feed has them (HTML), or null when
  /// it has none.
  Future<String?> fetchShowNotes(int episodeId) =>
      _api.get<Map<String, dynamic>, String?>(
        '/podcasts/episodes/$episodeId/details',
        fromJson: (data) => data['notes'] as String?,
      );

  static List<PodcastEpisode> _episodes(Map<String, dynamic> data) => [
    for (final e in (data['episodes'] as List?) ?? const [])
      PodcastEpisode.fromJson(e as Map<String, dynamic>),
  ];
}

/// [url] pointed at the signed-in server's address. The server builds cover
/// URLs from the address it was reached at, which behind a proxy or from
/// another network need not be the one this device signed in with.
String? coverUrlOnServer(String? url) {
  if (url == null || url.isEmpty) return null;
  final server = AuthService.instance.credentials?.serverUrl;
  if (server == null) return url;
  final at = url.indexOf('/ocs/v2.php/');
  if (at < 0) return url;
  final base = server.endsWith('/')
      ? server.substring(0, server.length - 1)
      : server;
  return '$base${url.substring(at)}';
}
