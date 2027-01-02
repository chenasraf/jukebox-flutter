import 'package:jukebox_core/utils/sorting.dart';

/// The orders the Playlists section lists playlists in.
enum PlaylistSort {
  alphabetical,

  /// The most recently changed first.
  recentlyChanged,

  /// The most items first.
  mostItems;

  String get id => name;

  static PlaylistSort fromId(String? id) => PlaylistSort.values.firstWhere(
    (s) => s.id == id,
    orElse: () => PlaylistSort.alphabetical,
  );
}

List<PlaylistSummary> sortPlaylists(
  Iterable<PlaylistSummary> playlists,
  PlaylistSort sort,
) {
  final byName = byText<PlaylistSummary>((p) => p.name);
  return stableSorted(playlists, switch (sort) {
    PlaylistSort.alphabetical => byName,
    PlaylistSort.recentlyChanged => thenBy([
      byNumber((p) => p.updated, descending: true),
      byName,
    ]),
    PlaylistSort.mostItems => thenBy([
      byNumber((p) => p.itemCount, descending: true),
      byName,
    ]),
  });
}

/// A playlist as the server lists it: the user's own, or one shared with
/// them, with how many items it holds.
class PlaylistSummary {
  final int id;
  final String name;
  final String? description;

  /// How many items it holds; for a smart playlist, how many its rules pick
  /// out.
  final int itemCount;

  /// When it last changed, in unix seconds.
  final int updated;

  /// The item last played, to carry on from.
  final int lastIndex;

  /// A smart playlist's rules, which fill it; null for a playlist of chosen
  /// items.
  final Map<String, dynamic>? rules;

  /// Whether someone else owns it and shared it with the user.
  final bool shared;
  final String? ownerName;

  const PlaylistSummary({
    required this.id,
    required this.name,
    this.description,
    this.itemCount = 0,
    this.updated = 0,
    this.lastIndex = 0,
    this.rules,
    this.shared = false,
    this.ownerName,
  });

  bool get smart => rules != null;

  /// Whether things can be added to it, removed from it and moved in it: the
  /// user's own, and not filled by rules.
  bool get editable => !shared && !smart;

  factory PlaylistSummary.fromJson(Map<String, dynamic> json) =>
      PlaylistSummary(
        id: _int(json['id']) ?? 0,
        name: (json['name'] as String?) ?? '',
        description: _text(json['description']),
        itemCount: _int(json['items']) ?? 0,
        updated: _int(json['updated']) ?? 0,
        lastIndex: _int(json['lastIndex']) ?? 0,
        rules: json['rules'] is Map
            ? Map<String, dynamic>.from(json['rules'] as Map)
            : null,
        shared: json['shared'] == true,
        ownerName: _text(json['ownerName']),
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'items': itemCount,
    'updated': updated,
    'lastIndex': lastIndex,
    'rules': rules,
    'shared': shared,
    'ownerName': ownerName,
  };

  PlaylistSummary copyWith({int? itemCount, int? lastIndex}) => PlaylistSummary(
    id: id,
    name: name,
    description: description,
    itemCount: itemCount ?? this.itemCount,
    updated: updated,
    lastIndex: lastIndex ?? this.lastIndex,
    rules: rules,
    shared: shared,
    ownerName: ownerName,
  );
}

/// What a playlist entry holds. The names are the server's.
enum PlaylistEntryType {
  track,
  podcast,
  video,
  youtube,
  radio,
  chapter;

  static PlaylistEntryType? fromName(Object? name) {
    for (final type in values) {
      if (type.name == name) return type;
    }
    return null;
  }
}

/// One entry of a playlist: what it holds, and the media as the server
/// resolved it, keyed as that kind's own endpoints key it.
class PlaylistEntry {
  /// The entry's id within the playlist; 0 in a smart playlist, whose entries
  /// aren't stored.
  final int itemId;
  final PlaylistEntryType type;
  final Map<String, dynamic> media;

  const PlaylistEntry({
    required this.itemId,
    required this.type,
    required this.media,
  });

  /// Null for an entry of a type this app doesn't know.
  static PlaylistEntry? fromJson(Map<String, dynamic> json) {
    final type = PlaylistEntryType.fromName(json['type']);
    final media = json['media'];
    if (type == null || media is! Map) return null;
    return PlaylistEntry(
      itemId: _int(json['itemId']) ?? 0,
      type: type,
      media: Map<String, dynamic>.from(media),
    );
  }

  Map<String, dynamic> toJson() => {
    'itemId': itemId,
    'type': type.name,
    'media': media,
  };

  /// The id the server knows the media by when it is added to a playlist: a
  /// station's Radio Browser UUID, a chapter's `bookId:position`, the media's
  /// id otherwise.
  Object? get mediaId =>
      type == PlaylistEntryType.radio ? media['remoteUuid'] : media['id'];

  PlaylistItemRef? get ref {
    final id = mediaId;
    if (id is! String && id is! int) return null;
    return PlaylistItemRef(type, id!);
  }

  String? get title => _text(media['title']) ?? _text(media['name']);
  int? get durationSeconds => _int(media['duration']);

  /// The picture each kind keeps under its own name.
  String? get cover {
    for (final key in const [
      'albumArt',
      'thumbnail',
      'image',
      'favicon',
      'cover',
    ]) {
      final value = _text(media[key]);
      if (value != null) return value;
    }
    return null;
  }

  /// Whether an episode or chapter was played through.
  bool get played => media['played'] == true;

  /// How far into an episode or chapter the listener got, in seconds, for one
  /// started and not finished.
  int? get elapsedSeconds => played ? null : _positive(media['elapsed']);

  /// Where the shared playlist's share streams this entry from, for a
  /// playlist someone else owns.
  String? get streamPath => _text(media['streamPath']);

  bool get viaShare => media['shared'] == true;

  /// Whether the media is gone: a station Radio Browser stopped listing,
  /// kept as it was added.
  bool get unavailable => media['unavailable'] == true;
}

/// A playlist and what it holds now.
class PlaylistDetails {
  final PlaylistSummary playlist;
  final List<PlaylistEntry> entries;

  const PlaylistDetails({required this.playlist, this.entries = const []});

  factory PlaylistDetails.fromJson(Map<String, dynamic> json) =>
      PlaylistDetails(
        playlist: PlaylistSummary.fromJson(
          (json['playlist'] as Map?)?.cast<String, dynamic>() ?? const {},
        ),
        entries: [
          for (final e in (json['items'] as List?) ?? const [])
            if (e is Map<String, dynamic>) ?PlaylistEntry.fromJson(e),
        ],
      );

  Map<String, dynamic> toJson() => {
    'playlist': playlist.toJson(),
    'items': [for (final e in entries) e.toJson()],
  };

  /// Where Continue carries on from: the item last played, when the playlist
  /// still reaches that far and it isn't the first.
  int get resumeIndex {
    final last = playlist.lastIndex;
    return last > 0 && last < entries.length ? last : 0;
  }

  PlaylistDetails copyWith({
    PlaylistSummary? playlist,
    List<PlaylistEntry>? entries,
  }) => PlaylistDetails(
    playlist: playlist ?? this.playlist,
    entries: entries ?? this.entries,
  );
}

/// Something to put in a playlist, as the server takes it: a type and the id
/// it knows the media by.
class PlaylistItemRef {
  final PlaylistEntryType type;
  final Object id;

  const PlaylistItemRef(this.type, this.id);

  /// Chapter [position] of book [bookId].
  factory PlaylistItemRef.chapter(int bookId, int position) =>
      PlaylistItemRef(PlaylistEntryType.chapter, '$bookId:$position');

  Map<String, dynamic> toJson() => {'type': type.name, 'id': id};

  @override
  bool operator ==(Object other) =>
      other is PlaylistItemRef && other.type == type && other.id == id;

  @override
  int get hashCode => Object.hash(type, id);
}

int? _int(Object? v) => switch (v) {
  int i => i,
  num n => n.toInt(),
  String s => int.tryParse(s),
  _ => null,
};

int? _positive(Object? v) {
  final n = _int(v);
  return n == null || n <= 0 ? null : n;
}

String? _text(Object? v) {
  if (v is! String) return null;
  final t = v.trim();
  return t.isEmpty ? null : t;
}
