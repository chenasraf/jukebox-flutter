import 'package:jukebox_core/models/music.dart';
import 'package:jukebox_core/models/nav_section.dart';

/// One match from the server's library search: a track, album, artist,
/// podcast, episode, audiobook, video or radio station, with the path of its
/// page in the web app.
class SearchResult {
  /// The server's name for what was found, such as `track` or `episode`.
  final String type;
  final String id;
  final String title;
  final String? subtitle;
  final String path;

  const SearchResult({
    required this.type,
    required this.id,
    required this.title,
    this.subtitle,
    required this.path,
  });

  factory SearchResult.fromJson(Map<String, dynamic> json) => SearchResult(
    type: (json['type'] as String?) ?? '',
    id: '${json['id'] ?? ''}',
    title: (json['title'] as String?) ?? '',
    subtitle: switch (json['subtitle']) {
      final String s when s.trim().isNotEmpty => s,
      _ => null,
    },
    path: (json['path'] as String?) ?? '',
  );

  /// The chip that narrows the search to this result's kind, if any does.
  SearchKind? get kind => SearchKind.ofType(type);

  @override
  bool operator ==(Object other) =>
      other is SearchResult && other.type == type && other.id == id;

  @override
  int get hashCode => Object.hash(type, id);
}

/// The kinds of thing a search can be narrowed to, one chip each, in the
/// order the chips show.
enum SearchKind {
  music({'track', 'album', 'artist'}),
  videos({'video'}),
  podcasts({'podcast', 'episode'}),
  audiobooks({'audiobook'}),
  radio({'radio'});

  /// The server's result types this kind covers.
  final Set<String> types;

  const SearchKind(this.types);

  static SearchKind? ofType(String type) =>
      values.where((k) => k.types.contains(type)).firstOrNull;

  /// The kind a search opened from [section] starts on; none for a section
  /// holding no one kind, such as Playlists.
  static SearchKind? forSection(NavSection section) => switch (section.id) {
    'music' => music,
    'videos' => videos,
    'podcasts' => podcasts,
    'audiobooks' => audiobooks,
    'radio' => radio,
    _ => null,
  };
}

/// Every result type the server searches, in the order it returns them.
const kSearchTypes = [
  'track',
  'album',
  'artist',
  'podcast',
  'episode',
  'audiobook',
  'video',
  'radio',
];

/// Whether [selected] means searching everything: every kind and none both
/// do.
bool searchesEverything(Set<SearchKind> selected) =>
    selected.isEmpty || selected.containsAll(SearchKind.values);

/// The server's `types` parameter for [selected]: empty for everything.
String searchTypesParam(Set<SearchKind> selected) {
  if (searchesEverything(selected)) return '';
  return [
    for (final type in kSearchTypes)
      if (selected.any((k) => k.types.contains(type))) type,
  ].join(',');
}

/// How many results of each type to ask for: a few of each across
/// everything, more once narrowed, as the web app does.
int searchLimit(Set<SearchKind> selected) =>
    searchesEverything(selected) ? 8 : 30;

/// Results of one type, under one heading.
typedef SearchGroup = ({String type, List<SearchResult> results});

/// [results] grouped by type, the groups in the order their first result
/// came in, which is the server's.
List<SearchGroup> groupSearchResults(Iterable<SearchResult> results) {
  final byType = <String, List<SearchResult>>{};
  for (final r in results) {
    (byType[r.type] ??= []).add(r);
  }
  return [for (final e in byType.entries) (type: e.key, results: e.value)];
}

/// What opening a result leads to in the app.
sealed class SearchTarget {
  const SearchTarget();

  /// Reads [result]'s type, id and path. Anything the app has no page for,
  /// or a path it can't read, is opened on the web.
  factory SearchTarget.of(SearchResult result) =>
      _parse(result) ?? SearchWebTarget(result.path);

  static SearchTarget? _parse(SearchResult r) {
    final segments = Uri.tryParse(r.path)?.pathSegments ?? const <String>[];
    (String, String)? album() {
      if (segments.length != 3 || segments[0] != 'albums') return null;
      final artist = decodeMusicSlug(segments[1]);
      final name = decodeMusicSlug(segments[2]);
      return artist == null || name == null ? null : (artist, name);
    }

    int? podcastId() => segments.length == 2 && segments[0] == 'podcasts'
        ? int.tryParse(segments[1])
        : null;

    switch (r.type) {
      case 'track':
        final id = int.tryParse(r.id);
        final a = album();
        if (id == null || a == null) return null;
        return SearchTrackTarget(id, albumArtist: a.$1, album: a.$2);
      case 'album':
        final a = album();
        return a == null ? null : SearchAlbumTarget(a.$1, a.$2);
      case 'artist':
        if (segments.length != 2 || segments[0] != 'artists') return null;
        final name = decodeMusicSlug(segments[1]);
        return name == null ? null : SearchArtistTarget(name);
      case 'podcast':
      case 'episode':
        final id = podcastId();
        return id == null ? null : SearchPodcastTarget(id);
      case 'audiobook':
        final id = int.tryParse(r.id);
        return id == null ? null : SearchAudiobookTarget(id);
      case 'video':
        final id = int.tryParse(r.id);
        return id == null ? null : SearchVideoTarget(id);
      case 'radio':
        // The web's path names no station; the id is its Radio Browser id.
        final uuid = r.id.trim();
        return uuid.isEmpty ? null : SearchStationTarget(uuid);
    }
    return null;
  }
}

/// A track plays; its album is where it lives.
class SearchTrackTarget extends SearchTarget {
  final int trackId;
  final String albumArtist;
  final String album;

  const SearchTrackTarget(
    this.trackId, {
    required this.albumArtist,
    required this.album,
  });
}

class SearchAlbumTarget extends SearchTarget {
  final String albumArtist;
  final String album;

  const SearchAlbumTarget(this.albumArtist, this.album);
}

class SearchArtistTarget extends SearchTarget {
  final String name;

  const SearchArtistTarget(this.name);
}

/// A podcast's page, which an episode opens too.
class SearchPodcastTarget extends SearchTarget {
  final int subscriptionId;

  const SearchPodcastTarget(this.subscriptionId);
}

class SearchAudiobookTarget extends SearchTarget {
  final int bookId;

  const SearchAudiobookTarget(this.bookId);
}

/// A saved radio station, by its Radio Browser id.
class SearchStationTarget extends SearchTarget {
  final String remoteUuid;

  const SearchStationTarget(this.remoteUuid);
}

/// A video plays.
class SearchVideoTarget extends SearchTarget {
  final int videoId;

  const SearchVideoTarget(this.videoId);
}

/// Opened in the web app, at [path] under it.
class SearchWebTarget extends SearchTarget {
  final String path;

  const SearchWebTarget(this.path);
}
