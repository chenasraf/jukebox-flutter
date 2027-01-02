import 'package:flutter_test/flutter_test.dart';
import 'package:jukebox_core/models/music.dart';
import 'package:jukebox_core/models/playlist.dart';
import 'package:jukebox_core/models/podcast.dart';
import 'package:jukebox_core/models/radio.dart';
import 'package:jukebox_core/models/video.dart';
import 'package:jukebox_core/models/youtube.dart';

import '../helpers/youtube_fixtures.dart';

void main() {
  group('artists', () {
    const artists = [
      MusicArtist(name: 'beta', trackCount: 3, added: 100),
      MusicArtist(name: 'Alpha', trackCount: 3, added: 300),
      MusicArtist(name: 'Gamma', trackCount: 9, added: 200),
    ];

    test('by name, ignoring case', () {
      expect(sortArtists(artists).map((a) => a.name), [
        'Alpha',
        'beta',
        'Gamma',
      ]);
    });

    test('most tracks first, ties by name', () {
      expect(sortArtists(artists, ArtistSort.mostTracks).map((a) => a.name), [
        'Gamma',
        'Alpha',
        'beta',
      ]);
    });

    test('most recently added first', () {
      expect(
        sortArtists(artists, ArtistSort.recentlyAdded).map((a) => a.name),
        ['Alpha', 'Gamma', 'beta'],
      );
    });

    test('reads the counts, and does without them from an older server', () {
      final artist = MusicArtist.fromJson({
        'name': 'Alpha',
        'trackCount': 4,
        'added': 1700000000,
      });
      expect(artist.trackCount, 4);
      expect(artist.added, 1700000000);
      expect(MusicArtist.fromJson({'name': 'Alpha'}).trackCount, isNull);
    });
  });

  test('genres, most tracks first', () {
    const genres = [
      MusicGenre(name: 'Jazz', trackCount: 2),
      MusicGenre(name: 'Rock', trackCount: 7),
      MusicGenre(name: 'Ambient', trackCount: 2),
    ];
    expect(sortGenres(genres, GenreSort.mostTracks).map((g) => g.name), [
      'Rock',
      'Ambient',
      'Jazz',
    ]);
  });

  test('playlists', () {
    const playlists = [
      PlaylistSummary(id: 1, name: 'Road trip', itemCount: 5, updated: 10),
      PlaylistSummary(id: 2, name: 'chill', itemCount: 20, updated: 5),
      PlaylistSummary(id: 3, name: 'Focus', itemCount: 5, updated: 30),
    ];
    List<int> ids(PlaylistSort sort) =>
        sortPlaylists(playlists, sort).map((p) => p.id).toList();
    expect(ids(PlaylistSort.alphabetical), [2, 3, 1]);
    expect(ids(PlaylistSort.recentlyChanged), [3, 1, 2]);
    expect(ids(PlaylistSort.mostItems), [2, 3, 1]);
  });

  test('stations by country, those with none last, each by name', () {
    const stations = [
      RadioStation(remoteUuid: 'a', name: 'Zulu', country: 'Germany'),
      RadioStation(remoteUuid: 'b', name: 'Nowhere'),
      RadioStation(remoteUuid: 'c', name: 'Alpha', country: 'Germany'),
      RadioStation(remoteUuid: 'd', name: 'Beat', country: 'Austria'),
    ];
    expect(sortStationsBy(stations, StationSort.country).map((s) => s.name), [
      'Beat',
      'Alpha',
      'Zulu',
      'Nowhere',
    ]);
  });

  group('videos', () {
    const videos = [
      Video(id: 1, title: 'Brave', year: 2012, mtime: 300),
      Video(id: 2, title: 'alien', year: 1979, mtime: 100),
      Video(id: 3, path: '/Videos/Coco.mkv', mtime: 200),
    ];

    test('by title, a file without one by its name', () {
      expect(sortVideos(videos, VideoSort.title).map((v) => v.id), [2, 1, 3]);
    });

    test('newest year first, those without a year last', () {
      expect(sortVideos(videos, VideoSort.year).map((v) => v.id), [1, 2, 3]);
    });

    test('a show counts from its newest episode', () {
      const shows = [
        VideoShow(
          name: 'Andor',
          videos: [Video(id: 10, mtime: 50), Video(id: 11, mtime: 400)],
        ),
        VideoShow(name: 'Bluey', videos: [Video(id: 12, mtime: 300)]),
      ];
      expect(sortShows(shows, VideoSort.recentlyAdded).map((s) => s.name), [
        'Andor',
        'Bluey',
      ]);
    });
  });

  test('YouTube, newest by publish date, else when added', () {
    final videos = [
      ytVideo(1, added: 500),
      ytVideo(2, published: 400, added: 900),
      ytVideo(3, published: 600, added: 100),
    ];
    expect(sortYouTubeVideos(videos, YouTubeSort.newest).map((v) => v.id), [
      3,
      1,
      2,
    ]);
    expect(
      sortYouTubeVideos(videos, YouTubeSort.recentlyAdded).map((v) => v.id),
      [2, 1, 3],
    );
  });

  test('podcasts by author, those without one last', () {
    const podcasts = [
      PodcastSubscription(id: 1, title: 'Zed', author: 'Ann'),
      PodcastSubscription(id: 2, title: 'Alpha'),
      PodcastSubscription(id: 3, title: 'Beta', author: 'Ann'),
    ];
    expect(sortPodcasts(podcasts, PodcastSort.author).map((p) => p.id), [
      3,
      1,
      2,
    ]);
  });
}
