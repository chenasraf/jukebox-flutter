import 'package:jukebox/services/playlist_service.dart';
import 'package:jukebox_core/models/playlist.dart';
import 'package:jukebox_core/services/cache_store.dart';

/// `GET /playlists`: two of the listener's own (one smart), then one shared.
Map<String, dynamic> playlistsJson() => {
  'playlists': [
    {
      'id': 1,
      'name': 'Road trip',
      'description': 'For the long drive',
      'items': 7,
      'updated': 1700000000,
      'lastIndex': 2,
      'rules': null,
      'shared': false,
      'ownerName': null,
    },
    {
      'id': 2,
      'name': 'Fresh rock',
      'description': null,
      'items': 12,
      'updated': 1700000100,
      'lastIndex': 0,
      'rules': {'type': 'track', 'genre': 'rock', 'sort': 'newest'},
      'shared': false,
      'ownerName': null,
    },
    {
      'id': 3,
      'name': 'Bob’s mix',
      'description': null,
      'items': 2,
      'updated': 1700000200,
      'lastIndex': 1,
      'rules': null,
      'shared': true,
      'ownerName': 'Bob',
    },
  ],
};

Map<String, dynamic> trackMedia(int id, {String? title}) => {
  'id': id,
  'path': '/Music/$id.mp3',
  'title': title ?? 'Song $id',
  'artist': 'Ada',
  'album': 'Alpha',
  'albumArtist': 'Ada',
  'duration': 200,
  'albumArt':
      'https://cloud.example/ocs/v2.php/apps/jukebox/api/music/tracks/$id/art?v=abc',
  'mtime': 0,
};

/// `GET /playlists/1`: one of every kind, in the order the web shows them.
Map<String, dynamic> roadTripJson({int lastIndex = 2}) => {
  'playlist': {
    ...(playlistsJson()['playlists'] as List).first as Map<String, dynamic>,
    'lastIndex': lastIndex,
  },
  'items': [
    {'itemId': 11, 'type': 'track', 'media': trackMedia(5, title: 'Opening')},
    {
      'itemId': 12,
      'type': 'podcast',
      'media': {
        'id': 40,
        'subscription_id': 4,
        'title': 'Episode forty',
        'guid': 'g-40',
        'pub_date': '2026-01-02T00:00:00+00:00',
        'duration': 1200,
        'image':
            'https://cloud.example/ocs/v2.php/apps/jukebox/api/podcasts/4/cover',
        'played': false,
        'elapsed': 300,
      },
    },
    {
      'itemId': 13,
      'type': 'video',
      'media': {'id': 7, 'title': 'Holiday', 'duration': 90, 'thumbnail': null},
    },
    {
      'itemId': 14,
      'type': 'chapter',
      'media': {
        'id': '9:3',
        'bookId': 9,
        'cover':
            'https://cloud.example/ocs/v2.php/apps/jukebox/api/audiobooks/9/cover',
        'position': 3,
        'fileIndex': 1,
        'title': 'The storm',
        'artist': 'Ursula',
        'album': 'Sea book',
        'path': '/Books/sea/2.mp3',
        'duration': 600,
        'startAt': 120.5,
        'endAt': 720.5,
        'played': true,
        'elapsed': null,
      },
    },
    {
      'itemId': 15,
      'type': 'youtube',
      'media': {
        'id': 3,
        'videoId': 'abc',
        'title': 'A talk',
        'channelName': 'Talks',
        'thumbnail': null,
        'duration': 60,
      },
    },
    {
      'itemId': 16,
      'type': 'radio',
      'media': {
        'id': 2,
        'remoteUuid': 'uuid-2',
        'name': 'Jazz FM',
        'country': 'NL',
        'favicon': null,
      },
    },
    {'itemId': 17, 'type': 'track', 'media': trackMedia(6, title: 'Closing')},
    {
      'itemId': 18,
      'type': 'hologram',
      'media': {'id': 1},
    },
  ],
};

/// `GET /playlists/3`: Bob's, with its items set to play through the share.
Map<String, dynamic> sharedJson() => {
  'playlist': (playlistsJson()['playlists'] as List)[2],
  'items': [
    {
      'itemId': 31,
      'type': 'track',
      'media': {
        ...trackMedia(70, title: 'Bob song'),
        'shared': true,
        'streamPath': '/playlists/3/media/track/70/stream',
      },
    },
    {
      'itemId': 32,
      'type': 'chapter',
      'media': {
        'id': '8:0',
        'bookId': 8,
        'position': 0,
        'fileIndex': 0,
        'title': 'Bob chapter',
        'album': 'Bob book',
        'duration': 60,
        'startAt': 0,
        'endAt': 60,
        'shared': true,
        'streamPath': '/playlists/3/media/chapter/8%3A0/stream',
      },
    },
  ],
};

/// `GET /playlists/2`: what the rules pick out, entries with no stored id.
Map<String, dynamic> smartJson() => {
  'playlist': (playlistsJson()['playlists'] as List)[1],
  'items': [
    {'itemId': 0, 'type': 'track', 'media': trackMedia(21, title: 'Riff')},
    {'itemId': 0, 'type': 'track', 'media': trackMedia(22, title: 'Solo')},
  ],
};

/// A [PlaylistService] answering from the fixtures, recording each call.
class FakePlaylistService extends PlaylistService {
  FakePlaylistService({this.failing = false})
    : super(cache: CacheStore('fake_playlists_cache.json'));

  final bool failing;
  final calls = <String>[];
  final Map<int, Map<String, dynamic>> details = {
    1: roadTripJson(),
    2: smartJson(),
    3: sharedJson(),
  };

  Future<T> _answer<T>(String call, T Function() value) async {
    calls.add(call);
    if (failing) throw Exception('offline');
    return value();
  }

  @override
  List<PlaylistSummary>? cachedPlaylists() => null;

  @override
  PlaylistDetails? cachedPlaylist(int id) => null;

  @override
  void rememberEntries(int id, List<PlaylistEntry> entries) {}

  @override
  Future<List<PlaylistSummary>> fetchPlaylists() => _answer('list', () {
    return [
      for (final p in playlistsJson()['playlists'] as List)
        PlaylistSummary.fromJson(p as Map<String, dynamic>),
    ];
  });

  @override
  Future<PlaylistDetails> fetchPlaylist(int id) =>
      _answer('get $id', () => PlaylistDetails.fromJson(details[id]!));

  @override
  Future<PlaylistSummary> create(
    String name, {
    List<PlaylistItemRef> items = const [],
  }) => _answer(
    'create $name ${[for (final i in items) '${i.type.name}:${i.id}']}',
    () => PlaylistSummary(id: 9, name: name, itemCount: items.length),
  );

  @override
  Future<PlaylistSummary> update(int id, {String? name, String? description}) =>
      _answer(
        'update $id ${name ?? ''}|${description ?? ''}',
        () => PlaylistSummary(id: id, name: name ?? 'Road trip'),
      );

  @override
  Future<void> saveLastIndex(int id, int index) =>
      _answer('last $id $index', () {});

  @override
  Future<void> delete(int id) => _answer('delete $id', () {});

  @override
  Future<int> addItems(int id, List<PlaylistItemRef> items) => _answer(
    'add $id ${[for (final i in items) '${i.type.name}:${i.id}']}',
    () => items.length,
  );

  @override
  Future<void> removeItem(int id, int itemId) =>
      _answer('remove $id $itemId', () {});

  @override
  Future<void> reorder(int id, List<int> itemIds) =>
      _answer('order $id $itemIds', () {});
}
