import 'dart:convert';

/// A track in the user's music library, as the server's music endpoints list
/// it. Only what the app shows is kept.
class MusicTrack {
  final int id;

  /// As tagged; files without a title tag carry their file name.
  final String? title;
  final int? trackNumber;
  final int? discNumber;
  final String? artist;
  final String? album;
  final String? albumArtist;

  /// In seconds.
  final int duration;

  /// Where the server serves the track's cover art, or null when it has none.
  final String? albumArt;
  final String? genre;
  final int? year;

  /// When the file last changed, in unix seconds: when it was added, as far as
  /// the server's smart playlists are concerned.
  final int mtime;
  final String? path;

  const MusicTrack({
    required this.id,
    this.title,
    this.trackNumber,
    this.discNumber,
    this.artist,
    this.album,
    this.albumArtist,
    this.duration = 0,
    this.albumArt,
    this.genre,
    this.year,
    this.mtime = 0,
    this.path,
  });

  factory MusicTrack.fromJson(Map<String, dynamic> json) => MusicTrack(
    id: _int(json['id']) ?? 0,
    title: _text(json['title']),
    trackNumber: _positive(json['trackNumber']),
    discNumber: _positive(json['discNumber']),
    artist: _text(json['artist']),
    album: _text(json['album']),
    albumArtist: _text(json['albumArtist']),
    duration: _int(json['duration']) ?? 0,
    albumArt: _text(json['albumArt']),
    genre: _text(json['genre']),
    year: _positive(json['year']),
    mtime: _int(json['mtime']) ?? 0,
    path: _text(json['path']),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'trackNumber': trackNumber,
    'discNumber': discNumber,
    'artist': artist,
    'album': album,
    'albumArtist': albumArtist,
    'duration': duration,
    'albumArt': albumArt,
    'genre': genre,
    'year': year,
    'mtime': mtime,
    'path': path,
  };

  /// The title, or the file's name when the track has none.
  String get displayTitle {
    if (title != null) return title!;
    final p = path;
    if (p == null) return '';
    final name = p.substring(p.lastIndexOf('/') + 1);
    final dot = name.lastIndexOf('.');
    return dot > 0 ? name.substring(0, dot) : name;
  }
}

/// An album: the tracks sharing an album artist and an album name, as
/// `GET /music/albums` groups them. An album page's `GET /music/albums/…`
/// answer has the same shape, and an artist page lists albums without their
/// tracks.
class MusicAlbum {
  /// Empty for tracks without an album tag, which the server groups as one.
  final String album;

  /// Empty when the tracks carry no album artist tag.
  final String albumArtist;
  final int? year;
  final String? cover;
  final String? genre;
  final List<MusicTrack> tracks;

  const MusicAlbum({
    required this.album,
    required this.albumArtist,
    this.year,
    this.cover,
    this.genre,
    this.tracks = const [],
  });

  factory MusicAlbum.fromJson(Map<String, dynamic> json) => MusicAlbum(
    album: (json['album'] as String?) ?? '',
    albumArtist: (json['albumArtist'] as String?) ?? '',
    year: _positive(json['year']),
    cover: _text(json['cover']),
    genre: _text(json['genre']),
    tracks: [
      for (final t in (json['tracks'] as List?) ?? const [])
        MusicTrack.fromJson((t as Map).cast<String, dynamic>()),
    ],
  );

  Map<String, dynamic> toJson() => {
    'album': album,
    'albumArtist': albumArtist,
    'year': year,
    'cover': cover,
    'genre': genre,
    'tracks': [for (final t in tracks) t.toJson()],
  };

  /// Identifies the album the way the server groups it.
  String get key => '$albumArtist|$album';

  /// The album artist, or the first track's artist when there is no album
  /// artist tag. Null when neither is known.
  String? get displayArtist {
    if (albumArtist.isNotEmpty) return albumArtist;
    for (final t in tracks) {
      if (t.artist != null) return t.artist;
    }
    return null;
  }

  /// The album's length, in seconds.
  int get duration => tracks.fold(0, (sum, t) => sum + t.duration);

  /// When the album's newest file was added, in unix seconds.
  int get addedAt =>
      tracks.fold(0, (newest, t) => t.mtime > newest ? t.mtime : newest);

  MusicAlbum copyWith({List<MusicTrack>? tracks}) => MusicAlbum(
    album: album,
    albumArtist: albumArtist,
    year: year,
    cover: cover,
    genre: genre,
    tracks: tracks ?? this.tracks,
  );
}

/// An artist, as `GET /music/artists` lists them: the album artist, or the
/// track artist for tracks without one.
class MusicArtist {
  final String name;
  final String? cover;
  final String? genre;

  /// How many tracks the artist has; null from a server that doesn't say.
  final int? trackCount;

  /// When the artist's newest file last changed, in unix seconds; null from
  /// a server that doesn't say.
  final int? added;

  const MusicArtist({
    required this.name,
    this.cover,
    this.genre,
    this.trackCount,
    this.added,
  });

  factory MusicArtist.fromJson(Map<String, dynamic> json) => MusicArtist(
    name: (json['name'] as String?) ?? '',
    cover: _text(json['cover']),
    genre: _text(json['genre']),
    trackCount: _int(json['trackCount']),
    added: _int(json['added']),
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'cover': cover,
    'genre': genre,
    'trackCount': trackCount,
    'added': added,
  };
}

/// An artist's page, from `GET /music/artists/{slug}`: the albums they made or
/// appear on, and every track of theirs.
class MusicArtistDetails {
  final MusicArtist artist;
  final List<MusicAlbum> albums;
  final List<MusicTrack> tracks;

  const MusicArtistDetails({
    required this.artist,
    this.albums = const [],
    this.tracks = const [],
  });

  factory MusicArtistDetails.fromJson(Map<String, dynamic> json) =>
      MusicArtistDetails(
        artist: MusicArtist.fromJson(json),
        albums: [
          for (final a in (json['albums'] as List?) ?? const [])
            MusicAlbum.fromJson((a as Map).cast<String, dynamic>()),
        ],
        tracks: [
          for (final t in (json['tracks'] as List?) ?? const [])
            MusicTrack.fromJson((t as Map).cast<String, dynamic>()),
        ],
      );

  Map<String, dynamic> toJson() => {
    ...artist.toJson(),
    'albums': [for (final a in albums) a.toJson()],
    'tracks': [for (final t in tracks) t.toJson()],
  };
}

/// A genre, as `GET /music/genres` lists them. A track tagged with several
/// genres counts towards each.
class MusicGenre {
  final String name;
  final int trackCount;
  final String? cover;

  const MusicGenre({required this.name, this.trackCount = 0, this.cover});

  factory MusicGenre.fromJson(Map<String, dynamic> json) => MusicGenre(
    name: (json['name'] as String?) ?? '',
    trackCount: _int(json['trackCount']) ?? 0,
    cover: _text(json['cover']),
  );

  Map<String, dynamic> toJson() => {
    'name': name,
    'trackCount': trackCount,
    'cover': cover,
  };
}

/// A genre's page, from `GET /music/genres/{slug}`: its tracks. The server
/// lists no albums for a genre; [albums] gathers them from the tracks.
class MusicGenreDetails {
  final String name;
  final List<MusicTrack> tracks;

  const MusicGenreDetails({required this.name, this.tracks = const []});

  factory MusicGenreDetails.fromJson(Map<String, dynamic> json) =>
      MusicGenreDetails(
        name: (json['name'] as String?) ?? '',
        tracks: [
          for (final t in (json['tracks'] as List?) ?? const [])
            MusicTrack.fromJson((t as Map).cast<String, dynamic>()),
        ],
      );

  Map<String, dynamic> toJson() => {
    'name': name,
    'tracks': [for (final t in tracks) t.toJson()],
  };

  List<MusicAlbum> get albums => albumsOfTracks(tracks);
}

/// [tracks] grouped into albums the way the server groups its album list, in
/// the order each album first appears, each album's tracks in album order.
List<MusicAlbum> albumsOfTracks(Iterable<MusicTrack> tracks) {
  final byKey = <String, List<MusicTrack>>{};
  for (final t in tracks) {
    byKey
        .putIfAbsent('${t.albumArtist ?? ''}|${t.album ?? ''}', () => [])
        .add(t);
  }
  return [
    for (final list in byKey.values.map(sortInAlbum))
      MusicAlbum(
        album: list.first.album ?? '',
        albumArtist: list.first.albumArtist ?? '',
        year: list.first.year,
        cover: list.map((t) => t.albumArt).nonNulls.firstOrNull,
        genre: list.first.genre,
        tracks: list,
      ),
  ];
}

/// How artist, album and genre names travel in the server's URLs: URL-safe
/// base64 of their UTF-8, unpadded.
String musicSlug(String name) =>
    base64Url.encode(utf8.encode(name)).replaceAll('=', '');

/// The name [slug] stands for; null when it isn't a [musicSlug].
String? decodeMusicSlug(String slug) {
  try {
    return utf8.decode(base64Url.decode(base64Url.normalize(slug)));
  } on FormatException {
    return null;
  }
}

// -- Tabs and sorting --

/// The tabs across the top of the Music section.
enum MusicTab {
  albums,
  artists,
  tracks,
  genres;

  String get id => name;

  static MusicTab fromId(String? id) => MusicTab.values.firstWhere(
    (t) => t.id == id,
    orElse: () => MusicTab.albums,
  );
}

/// The orders the Albums tab lists albums in.
enum AlbumSort {
  title,
  artist,

  /// Newest first.
  year,

  /// Newest first.
  recentlyAdded;

  String get id => name;

  static AlbumSort fromId(String? id) => AlbumSort.values.firstWhere(
    (s) => s.id == id,
    orElse: () => AlbumSort.title,
  );
}

/// The orders the Tracks tab lists tracks in.
enum TrackSort {
  title,
  artist,
  album;

  String get id => name;

  static TrackSort fromId(String? id) => TrackSort.values.firstWhere(
    (s) => s.id == id,
    orElse: () => TrackSort.title,
  );
}

List<MusicAlbum> sortAlbums(Iterable<MusicAlbum> albums, AlbumSort sort) {
  int byTitle(MusicAlbum a, MusicAlbum b) {
    final t = _compareNullsLast(a.album, b.album);
    return t != 0 ? t : _compareNullsLast(a.displayArtist, b.displayArtist);
  }

  int byArtist(MusicAlbum a, MusicAlbum b) {
    final byName = _compareNullsLast(a.displayArtist, b.displayArtist);
    if (byName != 0) return byName;
    // An artist's albums in the order they came out
    final byYear = (a.year ?? 1 << 30).compareTo(b.year ?? 1 << 30);
    return byYear != 0 ? byYear : _compareNullsLast(a.album, b.album);
  }

  return _stableSorted(albums.toList(), switch (sort) {
    AlbumSort.title => byTitle,
    AlbumSort.artist => byArtist,
    AlbumSort.year => (a, b) {
      final byYear = (b.year ?? -1).compareTo(a.year ?? -1);
      return byYear != 0 ? byYear : byTitle(a, b);
    },
    AlbumSort.recentlyAdded => (a, b) {
      final byAdded = b.addedAt.compareTo(a.addedAt);
      return byAdded != 0 ? byAdded : byTitle(a, b);
    },
  });
}

List<MusicTrack> sortTracks(Iterable<MusicTrack> tracks, TrackSort sort) {
  int byTitle(MusicTrack a, MusicTrack b) =>
      _compareText(a.displayTitle, b.displayTitle);

  return _stableSorted(tracks.toList(), switch (sort) {
    TrackSort.title => (a, b) {
      final t = byTitle(a, b);
      return t != 0 ? t : _compareNullsLast(a.artist, b.artist);
    },
    TrackSort.artist => (a, b) {
      final byArtist = _compareNullsLast(a.artist, b.artist);
      if (byArtist != 0) return byArtist;
      final byAlbum = _compareNullsLast(a.album, b.album);
      return byAlbum != 0 ? byAlbum : _compareInAlbum(a, b);
    },
    TrackSort.album => (a, b) {
      final byAlbum = _compareNullsLast(a.album, b.album);
      if (byAlbum != 0) return byAlbum;
      final byArtist = _compareText(a.albumArtist ?? '', b.albumArtist ?? '');
      return byArtist != 0 ? byArtist : _compareInAlbum(a, b);
    },
  });
}

/// The orders the Artists tab lists artists in.
enum ArtistSort {
  alphabetical,

  /// Most first.
  mostTracks,

  /// Newest first.
  recentlyAdded;

  String get id => name;

  static ArtistSort fromId(String? id) => ArtistSort.values.firstWhere(
    (s) => s.id == id,
    orElse: () => ArtistSort.alphabetical,
  );
}

/// The orders the Genres tab lists genres in.
enum GenreSort {
  alphabetical,

  /// Most first.
  mostTracks;

  String get id => name;

  static GenreSort fromId(String? id) => GenreSort.values.firstWhere(
    (s) => s.id == id,
    orElse: () => GenreSort.alphabetical,
  );
}

List<MusicArtist> sortArtists(
  Iterable<MusicArtist> artists, [
  ArtistSort sort = ArtistSort.alphabetical,
]) {
  int byName(MusicArtist a, MusicArtist b) => _compareText(a.name, b.name);
  return _stableSorted(artists.toList(), switch (sort) {
    ArtistSort.alphabetical => byName,
    ArtistSort.mostTracks => (a, b) {
      final c = (b.trackCount ?? 0).compareTo(a.trackCount ?? 0);
      return c != 0 ? c : byName(a, b);
    },
    ArtistSort.recentlyAdded => (a, b) {
      final c = (b.added ?? 0).compareTo(a.added ?? 0);
      return c != 0 ? c : byName(a, b);
    },
  });
}

List<MusicGenre> sortGenres(
  Iterable<MusicGenre> genres, [
  GenreSort sort = GenreSort.alphabetical,
]) {
  int byName(MusicGenre a, MusicGenre b) => _compareText(a.name, b.name);
  return _stableSorted(genres.toList(), switch (sort) {
    GenreSort.alphabetical => byName,
    GenreSort.mostTracks => (a, b) {
      final c = b.trackCount.compareTo(a.trackCount);
      return c != 0 ? c : byName(a, b);
    },
  });
}

/// [tracks] in album order: by disc, then track number, then title. Untagged
/// discs count as the first and untagged tracks go last, as the server orders
/// an album.
List<MusicTrack> sortInAlbum(Iterable<MusicTrack> tracks) =>
    _stableSorted(tracks.toList(), _compareInAlbum);

/// One disc of an album and its tracks.
typedef MusicDisc = ({int number, List<MusicTrack> tracks});

/// [tracks] split by disc, in album order.
List<MusicDisc> groupByDisc(Iterable<MusicTrack> tracks) {
  final discs = <int, List<MusicTrack>>{};
  for (final t in sortInAlbum(tracks)) {
    discs.putIfAbsent(t.discNumber ?? 1, () => []).add(t);
  }
  return [for (final e in discs.entries) (number: e.key, tracks: e.value)];
}

int _compareInAlbum(MusicTrack a, MusicTrack b) {
  final byDisc = (a.discNumber ?? 1).compareTo(b.discNumber ?? 1);
  if (byDisc != 0) return byDisc;
  final byNumber = (a.trackNumber ?? 1 << 30).compareTo(
    b.trackNumber ?? 1 << 30,
  );
  return byNumber != 0
      ? byNumber
      : _compareText(a.displayTitle, b.displayTitle);
}

int _compareText(String a, String b) {
  final folded = a.toLowerCase().compareTo(b.toLowerCase());
  return folded != 0 ? folded : a.compareTo(b);
}

/// Unknown names (null or empty) go after every known one.
int _compareNullsLast(String? a, String? b) {
  final x = (a == null || a.isEmpty) ? null : a;
  final y = (b == null || b.isEmpty) ? null : b;
  if (x == null || y == null) {
    return x == null ? (y == null ? 0 : 1) : -1;
  }
  return _compareText(x, y);
}

// List.sort isn't stable, and items that compare equal must keep the order
// they came in rather than shuffle between refreshes.
List<T> _stableSorted<T>(List<T> list, int Function(T a, T b) compare) {
  final indexed = [for (var i = 0; i < list.length; i++) (i, list[i])];
  indexed.sort((a, b) {
    final c = compare(a.$2, b.$2);
    return c != 0 ? c : a.$1.compareTo(b.$1);
  });
  return [for (final e in indexed) e.$2];
}

int? _int(Object? v) => switch (v) {
  int i => i,
  num n => n.toInt(),
  String s => int.tryParse(s),
  _ => null,
};

/// A missing year arrives as 0, and nothing is numbered 0.
int? _positive(Object? v) {
  final n = _int(v);
  return n == null || n <= 0 ? null : n;
}

String? _text(Object? v) {
  if (v is! String) return null;
  final t = v.trim();
  return t.isEmpty ? null : t;
}
