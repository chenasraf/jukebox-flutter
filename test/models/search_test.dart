import 'package:flutter_test/flutter_test.dart';
import 'package:jukebox_core/models/music.dart';
import 'package:jukebox_core/models/nav_section.dart';
import 'package:jukebox_core/models/search.dart';

SearchResult result(
  String type,
  String id, {
  String path = '',
  String? subtitle,
}) => SearchResult(
  type: type,
  id: id,
  title: '$type $id',
  subtitle: subtitle,
  path: path,
);

void main() {
  group('SearchResult.fromJson', () {
    test('reads every field the server sends', () {
      final r = SearchResult.fromJson({
        'type': 'track',
        'id': '42',
        'title': 'Blue in Green',
        'subtitle': 'Miles Davis · Kind of Blue',
        'path': '/albums/TWlsZXM/S2luZA',
      });
      expect(r.type, 'track');
      expect(r.id, '42');
      expect(r.title, 'Blue in Green');
      expect(r.subtitle, 'Miles Davis · Kind of Blue');
      expect(r.path, '/albums/TWlsZXM/S2luZA');
      expect(r.kind, SearchKind.music);
    });

    test('takes a missing or blank subtitle as none', () {
      expect(
        SearchResult.fromJson({
          'type': 'artist',
          'id': 'x',
          'title': 'x',
          'subtitle': null,
          'path': '/artists/eA',
        }).subtitle,
        isNull,
      );
      expect(
        SearchResult.fromJson({'type': 'video', 'subtitle': ' '}).subtitle,
        isNull,
      );
    });

    test('reads a numeric id as text', () {
      expect(SearchResult.fromJson({'type': 'podcast', 'id': 7}).id, '7');
    });
  });

  group('kinds', () {
    test('map each server type to its chip', () {
      expect(
        {for (final t in kSearchTypes) t: SearchKind.ofType(t)},
        {
          'track': SearchKind.music,
          'album': SearchKind.music,
          'artist': SearchKind.music,
          'podcast': SearchKind.podcasts,
          'episode': SearchKind.podcasts,
          'audiobook': SearchKind.audiobooks,
          'video': SearchKind.videos,
          'radio': SearchKind.radio,
        },
      );
    });

    test('have a chip only for kinds the server searches', () {
      expect(
        SearchKind.values.expand((k) => k.types).toSet(),
        kSearchTypes.toSet(),
      );
      expect(SearchKind.ofType('playlist'), isNull);
    });

    test('a section starts on its own kind; Playlists on none', () {
      expect(SearchKind.forSection(NavSection.music), SearchKind.music);
      expect(SearchKind.forSection(NavSection.podcasts), SearchKind.podcasts);
      expect(
        SearchKind.forSection(NavSection.audiobooks),
        SearchKind.audiobooks,
      );
      expect(SearchKind.forSection(NavSection.playlists), isNull);
    });
  });

  group('all or none means everything', () {
    test('none picked searches everything', () {
      expect(searchesEverything({}), isTrue);
      expect(searchTypesParam({}), '');
      expect(searchLimit({}), 8);
    });

    test('every kind picked searches everything', () {
      final all = SearchKind.values.toSet();
      expect(searchesEverything(all), isTrue);
      expect(searchTypesParam(all), '');
      expect(searchLimit(all), 8);
    });

    test('one kind narrows to its types, with more of each', () {
      expect(searchTypesParam({SearchKind.music}), 'track,album,artist');
      expect(searchTypesParam({SearchKind.podcasts}), 'podcast,episode');
      expect(searchLimit({SearchKind.music}), 30);
    });

    test('a few kinds narrow to their types in the server order', () {
      expect(
        searchTypesParam({SearchKind.radio, SearchKind.audiobooks}),
        'audiobook,radio',
      );
      expect(
        searchTypesParam(SearchKind.values.toSet()..remove(SearchKind.videos)),
        'track,album,artist,podcast,episode,audiobook,radio',
      );
    });
  });

  test('groups results by type in the order they came', () {
    final groups = groupSearchResults([
      result('track', '1'),
      result('track', '2'),
      result('album', 'a'),
      result('episode', '9'),
    ]);
    expect(groups.map((g) => g.type), ['track', 'album', 'episode']);
    expect(groups.first.results.map((r) => r.id), ['1', '2']);
  });

  group('SearchTarget', () {
    final artist = musicSlug('Miles Davis');
    final album = musicSlug('Kind of Blue');

    test('a track plays, from its album', () {
      final t = SearchTarget.of(
        result('track', '42', path: '/albums/$artist/$album'),
      );
      expect(t, isA<SearchTrackTarget>());
      t as SearchTrackTarget;
      expect(t.trackId, 42);
      expect(t.albumArtist, 'Miles Davis');
      expect(t.album, 'Kind of Blue');
    });

    test('an album and an artist open their pages', () {
      final a = SearchTarget.of(
        result(
          'album',
          'Miles Davis|Kind of Blue',
          path: '/albums/$artist/$album',
        ),
      );
      expect(a, isA<SearchAlbumTarget>());
      expect((a as SearchAlbumTarget).album, 'Kind of Blue');
      final b = SearchTarget.of(
        result('artist', 'Miles Davis', path: '/artists/$artist'),
      );
      expect((b as SearchArtistTarget).name, 'Miles Davis');
    });

    test('names outside ASCII survive the slug', () {
      final name = musicSlug('אריק איינשטיין');
      final t = SearchTarget.of(result('artist', 'x', path: '/artists/$name'));
      expect((t as SearchArtistTarget).name, 'אריק איינשטיין');
    });

    test('a podcast, and an episode, open the podcast', () {
      final p = SearchTarget.of(result('podcast', '3', path: '/podcasts/3'));
      expect((p as SearchPodcastTarget).subscriptionId, 3);
      final e = SearchTarget.of(result('episode', '99', path: '/podcasts/3'));
      expect((e as SearchPodcastTarget).subscriptionId, 3);
    });

    test('an audiobook opens its page', () {
      final b = SearchTarget.of(
        result('audiobook', '5', path: '/audiobooks/5'),
      );
      expect((b as SearchAudiobookTarget).bookId, 5);
    });

    test('a station is read by its id, the path naming none', () {
      final s = SearchTarget.of(result('radio', 'uuid-1', path: '/radio'));
      expect((s as SearchStationTarget).remoteUuid, 'uuid-1');
    });

    test('a video is read by its id', () {
      final v = SearchTarget.of(result('video', '7', path: '/videos/7'));
      expect((v as SearchVideoTarget).videoId, 7);
    });

    test('id-less videos and stations and unknown kinds open on the web', () {
      for (final r in [
        result('video', 'x', path: '/videos/x'),
        result('radio', '', path: '/radio'),
        result('playlist', '1', path: '/playlists/1'),
      ]) {
        final t = SearchTarget.of(r);
        expect(t, isA<SearchWebTarget>());
        expect((t as SearchWebTarget).path, r.path);
      }
    });

    test('a path it cannot read opens on the web', () {
      expect(
        SearchTarget.of(result('album', 'x', path: '/albums/only-one')),
        isA<SearchWebTarget>(),
      );
      expect(
        SearchTarget.of(result('track', 'nan', path: '/albums/$artist/$album')),
        isA<SearchWebTarget>(),
      );
    });
  });

  test('decodeMusicSlug undoes musicSlug and rejects what is not one', () {
    for (final name in ['', 'a', 'AC/DC', 'Sigur Rós', 'Björk?']) {
      expect(decodeMusicSlug(musicSlug(name)), name);
    }
    expect(decodeMusicSlug('***'), isNull);
  });
}
