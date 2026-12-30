import 'package:flutter_test/flutter_test.dart';
import 'package:jukebox_core/models/video.dart';
import 'package:jukebox/player/video_kind.dart';

import '../helpers/video_fixtures.dart';

void main() {
  group('a video', () {
    test('reads the server\'s fields, its times in seconds', () {
      final v = Video.fromJson(
        videoJson(
          4,
          title: 'Pilot',
          series: 'Night Shift',
          season: 1,
          episode: 2,
          episodeTitle: 'The call',
          duration: 1500,
          position: 120,
          watchedAt: 1700000100,
          thumbnail:
              'https://cloud.example/ocs/v2.php/apps/jukebox/api/video/4/poster?v=abc',
          year: 2020,
        ),
      );
      expect(v.id, 4);
      expect(v.title, 'Pilot');
      expect(v.series, 'Night Shift');
      expect(v.season, 1);
      expect(v.episode, 2);
      expect(v.episodeTitle, 'The call');
      expect(v.duration, 1500);
      expect(v.position, 120);
      expect(v.watchedAt, 1700000100);
      expect(v.thumbnail, contains('/video/4/poster'));
      expect(v.year, 2020);
      expect(v.width, 1920);
      expect(Video.fromJson(v.toJson()), v);
    });

    test('a year of 0 is no year', () {
      final v = Video.fromJson({'id': 1, 'path': '/a/b.mp4', 'year': 0});
      expect(v.year, isNull);
      expect(videoByline(v), isNull);
    });

    test('falls back on its file name for a title', () {
      final v = Video.fromJson({
        'id': 1,
        'path': '/ada/files/Films/My Film.mkv',
      });
      expect(v.displayTitle, 'My Film');
      expect(v.mimeType, 'video/webm', reason: 'as the server serves mkv');
      expect(
        Video.fromJson({'id': 1, 'path': '/a/b.mov'}).mimeType,
        'video/quicktime',
      );
      expect(
        Video.fromJson({'id': 1, 'path': '/a/b.mp4'}).mimeType,
        'video/mp4',
      );
    });

    test('is under way, watched or not started by its position', () {
      final started = video(1, duration: 1000, position: 250, watchedAt: 5);
      expect(started.inProgress, isTrue);
      expect(started.watched, isFalse);
      expect(started.progress, 0.25);

      final watched = video(2, watchedAt: 5);
      expect(watched.watched, isTrue);
      expect(watched.progress, isNull);

      final fresh = video(3);
      expect(fresh.watched, isFalse);
      expect(fresh.inProgress, isFalse);
      expect(fresh.progress, isNull);

      expect(video(4, duration: null, position: 30).progress, isNull);
    });

    test('takes a new position, null for watched', () {
      final v = video(1, position: 10, watchedAt: 1);
      expect(v.withPosition(500, at: 9).position, 500);
      expect(v.withPosition(500, at: 9).watchedAt, 9);
      final done = v.withPosition(null, at: 10);
      expect(done.position, isNull);
      expect(done.watched, isTrue);
    });
  });

  test('subtitles read label, language and address, the order kept', () {
    final subs = VideoSubtitle.listFromJson({
      'subtitles': [
        {'label': 'EN', 'language': 'en', 'url': 'https://x/subtitles/0'},
        {
          'label': 'Subtitles',
          'language': null,
          'url': 'https://x/subtitles/1',
        },
        {'label': 'Broken', 'language': 'fr', 'url': ''},
      ],
    });
    expect(subs.map((s) => s.label), ['EN', 'Subtitles']);
    expect(subs.first.language, 'en');
    expect(subs.last.language, isNull);
    expect(VideoSubtitle.listFromJson({}), isEmpty);
  });

  group('the library', () {
    test('continues the started videos, last watched first, up to 12', () {
      final library = VideoLibrary.of(sampleLibrary());
      expect(library.continueWatching.map((v) => v.id), [11, 1]);

      final many = VideoLibrary.of([
        for (var i = 1; i <= 15; i++) video(i, position: 10, watchedAt: i),
      ]);
      expect(many.continueWatching, hasLength(12));
      expect(many.continueWatching.first.id, 15);
    });

    test('groups episodes into shows by name, the rest kept in order', () {
      final library = VideoLibrary.of([
        video(1, title: 'B film'),
        video(5, series: 'zebra', season: 1, episode: 1),
        video(2, title: 'A film'),
        video(6, series: 'Alpha', season: 2, episode: 1),
        video(7, series: 'Alpha', season: 1, episode: 3),
      ]);
      expect(library.shows.map((s) => s.name), ['Alpha', 'zebra']);
      expect(library.shows.first.videos.map((v) => v.id), [7, 6]);
      expect(library.others.map((v) => v.id), [1, 2]);
      expect(library.isEmpty, isFalse);
      expect(VideoLibrary.of(const []).isEmpty, isTrue);
    });

    test('a show counts its seasons and takes the first poster it has', () {
      final show = VideoShow(
        name: 'Night Shift',
        videos: [
          video(1, series: 'Night Shift', season: 1),
          video(2, series: 'Night Shift', season: 1, thumbnail: 'p2'),
          video(3, series: 'Night Shift', season: 2, thumbnail: 'p3'),
          video(4, series: 'Night Shift'),
        ],
      );
      expect(show.seasonCount, 3, reason: 'no season counts as one');
      expect(show.poster, 'p2');
    });
  });

  group('seasons', () {
    test('runs of one season each, no season or 0 as the specials', () {
      final seasons = groupSeasons(
        sortEpisodes([
          video(3, series: 'S', season: 2, episode: 1),
          video(1, series: 'S', season: 1, episode: 2),
          video(2, series: 'S', season: 1, episode: 1),
          video(4, series: 'S', season: 0, episode: 1),
        ]),
      );
      expect(seasons.map((s) => s.number), [0, 1, 2]);
      expect(seasons.first.specials, isTrue);
      expect(seasons[1].episodes.map((v) => v.id), [2, 1]);
      expect(seasons[1].specials, isFalse);
    });

    test('episodes sort by season, episode, then file', () {
      final sorted = sortEpisodes([
        Video.fromJson({'id': 2, 'path': '/b.mp4', 'season': 1}),
        Video.fromJson({'id': 1, 'path': '/a.mp4', 'season': 1}),
        Video.fromJson({'id': 3, 'path': '/c.mp4'}),
      ]);
      expect(sorted.map((v) => v.id), [3, 1, 2]);
    });
  });

  test('a series is addressed by its name in URL-safe base64, unpadded', () {
    expect(videoSeriesSlug('Night Shift'), 'TmlnaHQgU2hpZnQ');
    expect(videoSeriesSlug('Ä?>'), isNot(contains('=')));
    expect(videoSeriesSlug('??>'), 'Pz8-');
  });
}
