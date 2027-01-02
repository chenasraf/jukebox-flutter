import 'dart:convert';

import 'package:jukebox_core/utils/sorting.dart';

/// A radio station: one of the user's saved stations, or a Radio Browser
/// search result that isn't saved yet.
class RadioStation {
  /// The saved station's row on the server; null for a search result.
  final int? id;

  /// Radio Browser's id for the station, which the server's endpoints go by.
  final String remoteUuid;
  final String name;
  final String? streamUrl;
  final String? homepage;
  final String? country;
  final String? state;
  final String? language;
  final String? tags;
  final String? codec;
  final int? bitrate;

  /// The picture the server found for the station, as a `data:` address.
  final String? picture;

  /// The station's icon as Radio Browser lists it.
  final String? listedFavicon;
  final bool favorited;

  /// The listener's own groups for the station.
  final List<String> groups;

  const RadioStation({
    this.id,
    required this.remoteUuid,
    this.name = '',
    this.streamUrl,
    this.homepage,
    this.country,
    this.state,
    this.language,
    this.tags,
    this.codec,
    this.bitrate,
    this.picture,
    this.listedFavicon,
    this.favorited = false,
    this.groups = const [],
  });

  factory RadioStation.fromJson(Map<String, dynamic> json) {
    final raw = _rawData(json['rawData']);
    return RadioStation(
      id: _int(json['id']),
      remoteUuid: _text(json['remoteUuid']) ?? '',
      name: _text(json['name']) ?? '',
      streamUrl: _text(json['streamUrl']),
      homepage: _text(json['homepage']),
      country: _text(json['country']),
      state: _text(json['state']),
      language: _text(json['language']),
      tags: _text(json['tags']),
      codec: _text(json['codec']),
      bitrate: _int(json['bitrate']),
      picture: _text(json['favicon']),
      // Kept on its own once read, so a copy saved by the app needs no
      // rawData.
      listedFavicon: _web(json['listedFavicon']) ?? _web(raw?['favicon']),
      favorited: _bool(json['favorited']),
      groups: [
        for (final g in (json['groups'] as List?) ?? const [])
          if (g is String && g.isNotEmpty) g,
      ],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': ?id,
    'remoteUuid': remoteUuid,
    'name': name,
    'streamUrl': ?streamUrl,
    'homepage': ?homepage,
    'country': ?country,
    'state': ?state,
    'language': ?language,
    'tags': ?tags,
    'codec': ?codec,
    'bitrate': ?bitrate,
    'favicon': ?picture,
    'listedFavicon': ?listedFavicon,
    'favorited': favorited,
    if (groups.isNotEmpty) 'groups': groups,
  };

  /// What saving a search result sends. The listed icon rides along, so the
  /// saved station keeps it while the server looks for a picture.
  Map<String, dynamic> toAddJson() => {
    'remoteUuid': remoteUuid,
    'name': name,
    'streamUrl': streamUrl ?? '',
    'homepage': homepage,
    'country': country,
    'state': state,
    'language': language,
    'tags': tags,
    'codec': codec,
    'bitrate': bitrate,
    'favicon': listedFavicon,
  };

  /// Saved on the server, rather than only found by a search.
  bool get saved => id != null;

  /// What to show for the station: its picture, else its listed icon.
  String? get image => picture ?? listedFavicon;

  /// Where it broadcasts from and in what language, as far as it says.
  String get byline => [
    country,
    language,
  ].whereType<String>().where((s) => s.trim().isNotEmpty).join(' · ');

  RadioStation copyWith({bool? favorited, int? id, String? picture}) =>
      RadioStation(
        id: id ?? this.id,
        remoteUuid: remoteUuid,
        name: name,
        streamUrl: streamUrl,
        homepage: homepage,
        country: country,
        state: state,
        language: language,
        tags: tags,
        codec: codec,
        bitrate: bitrate,
        picture: picture ?? this.picture,
        listedFavicon: listedFavicon,
        favorited: favorited ?? this.favorited,
        groups: groups,
      );

  static Map<String, dynamic>? _rawData(Object? value) {
    if (value is Map<String, dynamic>) return value;
    if (value is! String || value.isEmpty) return null;
    try {
      final decoded = jsonDecode(value);
      return decoded is Map<String, dynamic> ? decoded : null;
    } on FormatException {
      return null;
    }
  }
}

/// [stations] by name, as the server and the web list them.
List<RadioStation> sortStations(Iterable<RadioStation> stations) =>
    stations.toList()..sort(compareStations);

int compareStations(RadioStation a, RadioStation b) {
  final byName = a.name.toLowerCase().compareTo(b.name.toLowerCase());
  return byName != 0 ? byName : a.remoteUuid.compareTo(b.remoteUuid);
}

/// The favourites among [stations], by name.
List<RadioStation> favoriteStations(Iterable<RadioStation> stations) =>
    sortStations(stations.where((s) => s.favorited));

/// The orders the Radio section lists the user's stations in.
enum StationSort {
  alphabetical,
  country;

  String get id => name;

  static StationSort fromId(String? id) => StationSort.values.firstWhere(
    (s) => s.id == id,
    orElse: () => StationSort.alphabetical,
  );
}

/// [stations] in [sort]: by country, stations with none last, keeps each
/// country's stations by name.
List<RadioStation> sortStationsBy(
  Iterable<RadioStation> stations,
  StationSort sort,
) => switch (sort) {
  StationSort.alphabetical => sortStations(stations),
  StationSort.country => stableSorted(
    sortStations(stations),
    byText((s) => s.country),
  ),
};

String? _text(Object? value) {
  if (value is String) return value.trim().isEmpty ? null : value;
  if (value is num) return '$value';
  return null;
}

/// An address a browser could fetch; Radio Browser lists blanks and odd
/// values too.
String? _web(Object? value) {
  final text = _text(value)?.trim();
  if (text == null) return null;
  final uri = Uri.tryParse(text);
  if (uri == null || !(uri.isScheme('http') || uri.isScheme('https'))) {
    return null;
  }
  return uri.host.isEmpty ? null : text;
}

int? _int(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

bool _bool(Object? value) => switch (value) {
  true || 1 || '1' || 'true' => true,
  _ => false,
};
