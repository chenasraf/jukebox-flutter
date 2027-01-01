import 'package:jukebox_core/models/radio.dart';
import 'package:jukebox_core/services/api_client.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/services/cache_store.dart';

/// Reads the user's radio stations from the server, searches Radio Browser
/// through it, and saves, removes and favourites stations there, where the
/// web app reads them too. The last list read is kept on disk, so the Radio
/// section opens at once and offline.
///
/// Cache entries are keyed by account, as the podcast cache is.
class RadioService {
  RadioService({ApiClient? api, CacheStore? cache})
    : _api = api ?? ApiClient.instance,
      cache = cache ?? CacheStore('radio_cache.json');

  static final RadioService instance = RadioService();

  /// How many stations each page of the list asks for.
  static const pageSize = 200;

  final ApiClient _api;
  final CacheStore cache;

  String? get _account {
    final creds = AuthService.instance.credentials;
    if (creds == null) return null;
    return '${creds.loginName}@${creds.serverUrl}';
  }

  String get _stationsKey => 'stations:${_account ?? ''}';

  List<RadioStation>? cachedStations() =>
      cache.getList(_stationsKey, RadioStation.fromJson);

  void _keep(List<RadioStation> stations) =>
      cache.setList(_stationsKey, stations, (s) => s.toJson());

  /// Every saved station, by name. The server pages the list; all pages are
  /// read.
  Future<List<RadioStation>> fetchStations() async {
    final all = <RadioStation>[];
    final seen = <String>{};
    for (var offset = 0; ; offset += pageSize) {
      final page = await _api.get<Map<String, dynamic>, List<RadioStation>>(
        '/radio/stations',
        query: {'offset': '$offset', 'limit': '$pageSize'},
        fromJson: _stations,
      );
      var added = 0;
      for (final station in page) {
        if (seen.add(station.remoteUuid)) {
          all.add(station);
          added++;
        }
      }
      // A server that ignores the offset answers the same page every time.
      if (page.length < pageSize || added == 0) break;
    }
    final sorted = sortStations(all);
    _keep(sorted);
    return sorted;
  }

  /// Radio Browser's stations whose names match [query], several words and
  /// all.
  Future<List<RadioStation>> search(String query) {
    final term = query.trim();
    if (term.isEmpty) return Future.value(const []);
    // One path segment: the words' spaces and any slash are escaped in it.
    return _api.get<Map<String, dynamic>, List<RadioStation>>(
      '/radio/search/${Uri.encodeComponent(term)}',
      fromJson: _stations,
    );
  }

  /// The stations played most, near the listener and worldwide. The country
  /// comes from the listener's Nextcloud locale; with none in it, there is
  /// nothing near.
  Future<PopularStations> fetchPopular() =>
      _api.get<Map<String, dynamic>, PopularStations>(
        '/radio/browse/popular',
        fromJson: (data) => PopularStations(
          country: data['country'] is String ? data['country'] as String : null,
          nearby: _stations({'stations': data['nearby']}),
          worldwide: _stations({'stations': data['worldwide']}),
        ),
      );

  /// Radio Browser's stations carrying [tag], a lowercase tag such as
  /// `hip hop`, most played first.
  Future<List<RadioStation>> byTag(String tag) =>
      _api.get<Map<String, dynamic>, List<RadioStation>>(
        '/radio/browse/tags/${Uri.encodeComponent(tag)}',
        fromJson: _stations,
      );

  /// Saves a station found by [search], answering it as saved.
  Future<RadioStation> add(RadioStation station) async {
    final saved = await _api.post<Map<String, dynamic>, RadioStation>(
      '/radio/stations',
      body: {'station': station.toAddJson()},
      fromJson: _station,
    );
    final kept = saved.listedFavicon == null && station.listedFavicon != null
        ? RadioStation.fromJson({
            ...saved.toJson(),
            'listedFavicon': station.listedFavicon,
          })
        : saved;
    final stations = cachedStations();
    if (stations != null) {
      _keep(
        sortStations([
          for (final s in stations)
            if (s.remoteUuid != kept.remoteUuid) s,
          kept,
        ]),
      );
    }
    return kept;
  }

  Future<void> remove(RadioStation station) async {
    await _api.delete('/radio/stations/${station.remoteUuid}');
    final stations = cachedStations();
    if (stations != null) {
      _keep([
        for (final s in stations)
          if (s.remoteUuid != station.remoteUuid) s,
      ]);
    }
  }

  /// Favourites the station, or takes it out of the favourites, answering it
  /// as it is now.
  Future<RadioStation> setFavorite(RadioStation station, bool favorited) async {
    await _api.put<Map<String, dynamic>, Object?>(
      '/radio/stations/${station.remoteUuid}',
      body: {
        'station': {'favorited': favorited},
      },
      fromJson: (data) => data,
    );
    final updated = station.copyWith(favorited: favorited);
    final stations = cachedStations();
    if (stations != null) {
      _keep([
        for (final s in stations)
          s.remoteUuid == station.remoteUuid
              ? s.copyWith(favorited: favorited)
              : s,
      ]);
    }
    return updated;
  }

  /// The song the station says it is playing ("Artist - Title" as it sends
  /// it), or null when it doesn't say.
  Future<String?> nowPlaying(String remoteUuid) =>
      _api.get<Map<String, dynamic>, String?>(
        '/radio/$remoteUuid/now-playing',
        fromJson: (data) {
          final title = data['title'];
          return title is String && title.trim().isNotEmpty
              ? title.trim()
              : null;
        },
      );

  static RadioStation _station(Map<String, dynamic> data) {
    final station = data['station'];
    if (station is! Map) throw const FormatException('No station');
    return RadioStation.fromJson(station.cast<String, dynamic>());
  }

  static List<RadioStation> _stations(Map<String, dynamic> data) => [
    for (final item in (data['stations'] as List?) ?? const [])
      if (item is Map) RadioStation.fromJson(item.cast<String, dynamic>()),
  ]..removeWhere((s) => s.remoteUuid.isEmpty);
}

/// The stations played most, as `GET /radio/browse/popular` lists them.
class PopularStations {
  /// The listener's country code, such as `DE`, or null when their locale
  /// names none.
  final String? country;
  final List<RadioStation> nearby;
  final List<RadioStation> worldwide;

  const PopularStations({
    this.country,
    this.nearby = const [],
    this.worldwide = const [],
  });
}
