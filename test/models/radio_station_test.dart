import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:jukebox_core/models/radio.dart';

import '../helpers/radio_fixtures.dart';

void main() {
  group('reading a station', () {
    test('a saved station, as the server lists it', () {
      final s = RadioStation.fromJson({
        'id': 4,
        'remoteUuid': jazzUuid,
        'name': 'Jazz FM',
        'streamUrl': 'http://stream.example/jazz',
        'homepage': 'https://jazz.example',
        'favicon': 'data:image/png;base64,iVBORw0KGgo=',
        'country': 'Netherlands',
        'state': null,
        'language': 'dutch',
        'bitrate': '128',
        'codec': 'MP3',
        'tags': 'jazz,smooth',
        'rawData': jsonEncode({'favicon': 'https://jazz.example/icon.png'}),
        'userId': 'ada',
        'lastUpdated': 1700000000,
        'favorited': 1,
        'groups': ['Morning', '', 3],
      });

      expect(s.id, 4);
      expect(s.saved, isTrue);
      expect(s.remoteUuid, jazzUuid);
      expect(s.bitrate, 128);
      expect(s.favorited, isTrue);
      expect(s.groups, ['Morning']);
      expect(s.picture, startsWith('data:image/png'));
      expect(s.listedFavicon, 'https://jazz.example/icon.png');
      expect(s.image, s.picture, reason: 'the picture leads');
      expect(s.byline, 'Netherlands · dutch');
    });

    test('a search result: no id, its icon from what Radio Browser sent', () {
      final s = RadioStation.fromJson({
        'id': null,
        'remoteUuid': rockUuid,
        'name': 'Rock Antenne',
        'favicon': null,
        'country': '',
        'language': 'german',
        'rawData': jsonEncode({'favicon': 'https://rock.example/logo.png'}),
        'favorited': false,
      });

      expect(s.saved, isFalse);
      expect(s.picture, isNull);
      expect(s.image, 'https://rock.example/logo.png');
      expect(s.byline, 'german');
    });

    test('a listed icon that is no web address is left out', () {
      for (final odd in ['', 'null', 'ftp://x/icon', '/icon.png']) {
        final s = RadioStation.fromJson({
          'remoteUuid': rockUuid,
          'rawData': jsonEncode({'favicon': odd}),
        });
        expect(s.listedFavicon, isNull, reason: odd);
      }
      expect(
        RadioStation.fromJson({
          'remoteUuid': rockUuid,
          'rawData': 'not json',
        }).listedFavicon,
        isNull,
      );
    });

    test('a kept copy reads back the same, without rawData', () {
      final s = RadioStation.fromJson({
        'id': 4,
        'remoteUuid': jazzUuid,
        'name': 'Jazz FM',
        'favicon': 'data:image/png;base64,iVBORw0KGgo=',
        'rawData': jsonEncode({'favicon': 'https://jazz.example/icon.png'}),
        'favorited': true,
        'groups': ['Morning'],
      });
      final json = s.toJson();
      expect(json.containsKey('rawData'), isFalse);
      final back = RadioStation.fromJson(jsonDecode(jsonEncode(json)));
      expect(back.toJson(), json);
      expect(back.listedFavicon, 'https://jazz.example/icon.png');
    });

    test('saving a result sends its fields and its listed icon', () {
      final s = RadioStation.fromJson({
        'remoteUuid': rockUuid,
        'name': 'Rock Antenne',
        'streamUrl': 'http://stream.example/rock',
        'bitrate': 192,
        'rawData': jsonEncode({'favicon': 'https://rock.example/logo.png'}),
      });
      final body = s.toAddJson();
      expect(body['remoteUuid'], rockUuid);
      expect(body['name'], 'Rock Antenne');
      expect(body['streamUrl'], 'http://stream.example/rock');
      expect(body['bitrate'], 192);
      expect(body['favicon'], 'https://rock.example/logo.png');
      expect(body.containsKey('favorited'), isFalse);
    });
  });

  group('ordering', () {
    test('stations go by name, whatever the case', () {
      final sorted = sortStations([
        station(rockUuid, 'rock antenne'),
        station(jazzUuid, 'Jazz FM'),
        station(newsUuid, 'ABC News'),
      ]);
      expect(sorted.map((s) => s.name), [
        'ABC News',
        'Jazz FM',
        'rock antenne',
      ]);
    });

    test('the favourites are the starred ones, by name', () {
      final favorites = favoriteStations([
        station(rockUuid, 'Rock Antenne', favorited: true),
        station(newsUuid, 'News Radio'),
        station(jazzUuid, 'Jazz FM', favorited: true),
      ]);
      expect(favorites.map((s) => s.remoteUuid), [jazzUuid, rockUuid]);
    });

    test('a station starred later takes its place by name', () {
      final stations = savedStations();
      final news = stations.firstWhere((s) => s.remoteUuid == newsUuid);
      final starred = [
        for (final s in stations)
          s.remoteUuid == newsUuid ? news.copyWith(favorited: true) : s,
      ];
      expect(favoriteStations(starred).map((s) => s.name), [
        'Jazz FM',
        'News Radio',
        'Rock Antenne',
      ]);
    });
  });
}
