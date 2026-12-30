import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:jukebox_core/models/music.dart';

import '../helpers/music_fixtures.dart';

List<T> _parse<T>(
  String json,
  String key,
  T Function(Map<String, dynamic>) fromJson,
) => [
  for (final item in (jsonDecode(json)[key] as List))
    fromJson(item as Map<String, dynamic>),
];

void main() {
  group('parsing', () {
    test('a track keeps what the app shows', () {
      final track = MusicTrack.fromJson(
        trackJson(7, title: 'Seven', trackNumber: 3, discNumber: 2),
      );
      expect(track.id, 7);
      expect(track.title, 'Seven');
      expect(track.trackNumber, 3);
      expect(track.discNumber, 2);
      expect(track.artist, 'Ada');
      expect(track.album, 'Alpha');
      expect(track.albumArtist, 'Ada');
      expect(track.duration, 200);
      expect(track.genre, 'Rock');
      expect(track.year, 2001);
      expect(track.mtime, 1700000000);
      expect(track.albumArt, endsWith('/music/tracks/7/art?v=abc7'));
      expect(MusicTrack.fromJson(track.toJson()).toJson(), track.toJson());
    });

    test('a track with blank tags reads them as unknown', () {
      final track = MusicTrack.fromJson(
        trackJson(
          5,
          untitled: true,
          artist: '',
          album: '',
          albumArtist: '',
          year: 0,
          art: false,
        )..['trackNumber'] = 0,
      );
      expect(track.title, isNull);
      expect(track.displayTitle, '5');
      expect(track.artist, isNull);
      expect(track.album, isNull);
      expect(track.year, isNull);
      expect(track.trackNumber, isNull);
      expect(track.albumArt, isNull);
    });

    test('the albums list carries each album with its tracks', () {
      final albums = _parse(albumsJson, 'albums', MusicAlbum.fromJson);
      expect(albums.map((a) => a.album), ['Alpha', 'Bravo', '']);
      final alpha = albums.first;
      expect(alpha.key, 'Ada|Alpha');
      expect(alpha.year, 2001);
      expect(alpha.cover, endsWith('/tracks/1/art?v=abc1'));
      expect(alpha.tracks.map((t) => t.id), [1, 2, 3]);
      expect(alpha.duration, 600);
      expect(alpha.addedAt, 1700000000);
      expect(albums.last.year, isNull);
      expect(albums.last.displayArtist, isNull);
      expect(MusicAlbum.fromJson(alpha.toJson()).toJson(), alpha.toJson());
    });

    test('an album with no album artist goes by its tracks\' artist', () {
      final album = MusicAlbum.fromJson({
        'album': 'Mix',
        'albumArtist': '',
        'tracks': [trackJson(1, albumArtist: '', artist: 'Cy')],
      });
      expect(album.displayArtist, 'Cy');
    });

    test('an album page reads as an album', () {
      final details = MusicAlbum.fromJson(
        (jsonDecode(albumsJson)['albums'] as List).first
            as Map<String, dynamic>,
      );
      expect(details.album, 'Alpha');
      expect(details.tracks.length, 3);
    });

    test('artists and genres', () {
      final artists = _parse(artistsJson, 'artists', MusicArtist.fromJson);
      expect(artists.map((a) => a.name), ['Ada', 'Bob']);
      expect(artists.last.cover, isNull);
      expect(artists.first.genre, 'Rock');

      final genres = _parse(genresJson, 'genres', MusicGenre.fromJson);
      expect(genres.map((g) => (g.name, g.trackCount)), [
        ('Jazz', 1),
        ('Rock', 3),
      ]);
    });

    test('an artist page carries albums without tracks, and tracks', () {
      final details = MusicArtistDetails.fromJson(
        jsonDecode(artistJson) as Map<String, dynamic>,
      );
      expect(details.artist.name, 'Ada');
      expect(details.albums.map((a) => a.key), ['Ada|Alpha', 'Bob|Bravo']);
      expect(details.albums.first.tracks, isEmpty);
      expect(details.tracks.map((t) => t.id), [1, 6, 2]);
      expect(
        MusicArtistDetails.fromJson(details.toJson()).toJson(),
        details.toJson(),
      );
    });

    test('a genre page gathers its tracks\' albums', () {
      final details = MusicGenreDetails.fromJson(
        jsonDecode(genreJson) as Map<String, dynamic>,
      );
      expect(details.name, 'Rock');
      final albums = details.albums;
      expect(albums.single.key, 'Ada|Alpha');
      // In album order, whatever order the genre listed them in.
      expect(albums.single.tracks.map((t) => t.id), [1, 2, 3]);
      expect(albums.single.cover, endsWith('/tracks/1/art?v=abc1'));
    });
  });

  test('names travel as unpadded URL-safe base64, as the web makes them', () {
    expect(musicSlug('Ada'), 'QWRh');
    expect(musicSlug('AC/DC?'), 'QUMvREM_');
    expect(musicSlug('Sigur Rós'), 'U2lndXIgUsOzcw');
  });

  group('sorting', () {
    final albums = _parse(albumsJson, 'albums', MusicAlbum.fromJson);
    final tracks = _parse(tracksJson, 'tracks', MusicTrack.fromJson);

    test('albums by title put the unnamed one last', () {
      expect(sortAlbums(albums, AlbumSort.title).map((a) => a.album), [
        'Alpha',
        'Bravo',
        '',
      ]);
    });

    test('albums by artist, then year', () {
      final extra = MusicAlbum(
        album: 'Aardvark',
        albumArtist: 'Bob',
        year: 1999,
      );
      expect(
        sortAlbums([...albums, extra], AlbumSort.artist).map((a) => a.album),
        ['Alpha', 'Aardvark', 'Bravo', ''],
      );
    });

    test('albums by year, newest first, unknown years last', () {
      expect(sortAlbums(albums, AlbumSort.year).map((a) => a.album), [
        'Bravo',
        'Alpha',
        '',
      ]);
    });

    test('albums by recently added, newest file first', () {
      expect(sortAlbums(albums, AlbumSort.recentlyAdded).map((a) => a.album), [
        '',
        'Alpha',
        'Bravo',
      ]);
    });

    test('tracks by title, artist or album', () {
      expect(sortTracks(tracks, TrackSort.title).map((t) => t.id), [
        5, // "5", the file name
        4, // Blue
        3, // Encore
        1, // Opening
        2, // Second
      ]);
      expect(sortTracks(tracks, TrackSort.artist).map((t) => t.id), [
        1,
        2,
        3,
        4,
        5,
      ]);
      expect(sortTracks(tracks, TrackSort.album).map((t) => t.id), [
        1,
        2,
        3,
        4,
        5,
      ]);
    });

    test('artists and genres by name, ignoring case', () {
      final artists = [
        const MusicArtist(name: 'bob'),
        const MusicArtist(name: 'Ada'),
      ];
      expect(sortArtists(artists).map((a) => a.name), ['Ada', 'bob']);
      final genres = [
        const MusicGenre(name: 'rock'),
        const MusicGenre(name: 'Jazz'),
      ];
      expect(sortGenres(genres).map((g) => g.name), ['Jazz', 'rock']);
    });

    test(
      'the ids of the sorts and tabs read back, unknown ones as the first',
      () {
        for (final s in AlbumSort.values) {
          expect(AlbumSort.fromId(s.id), s);
        }
        for (final s in TrackSort.values) {
          expect(TrackSort.fromId(s.id), s);
        }
        for (final t in MusicTab.values) {
          expect(MusicTab.fromId(t.id), t);
        }
        expect(AlbumSort.fromId('nope'), AlbumSort.title);
        expect(MusicTab.fromId(null), MusicTab.albums);
      },
    );
  });

  group('discs', () {
    MusicTrack t(int id, int? disc, int? number) => MusicTrack(
      id: id,
      title: 'T$id',
      discNumber: disc,
      trackNumber: number,
    );

    test('tracks group by disc, in track order', () {
      final discs = groupByDisc([t(1, 2, 1), t(2, 1, 2), t(3, 1, 1)]);
      expect(discs.map((d) => d.number), [1, 2]);
      expect(discs.first.tracks.map((x) => x.id), [3, 2]);
      expect(discs.last.tracks.map((x) => x.id), [1]);
    });

    test('an untagged disc is the first, untagged tracks go last', () {
      final discs = groupByDisc([t(1, null, null), t(2, 1, 2), t(3, 2, 1)]);
      expect(discs.map((d) => d.number), [1, 2]);
      expect(discs.first.tracks.map((x) => x.id), [2, 1]);
    });

    test('an album on one disc is one group', () {
      expect(groupByDisc([t(1, null, 1), t(2, null, 2)]).length, 1);
    });
  });
}
