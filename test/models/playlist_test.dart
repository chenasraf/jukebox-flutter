import 'package:flutter_test/flutter_test.dart';
import 'package:jukebox_core/models/playlist.dart';

import '../helpers/playlist_fixtures.dart';

void main() {
  group('summaries', () {
    final list = [
      for (final p in playlistsJson()['playlists'] as List)
        PlaylistSummary.fromJson(p as Map<String, dynamic>),
    ];

    test('read every field the server sends', () {
      final road = list[0];
      expect(road.id, 1);
      expect(road.name, 'Road trip');
      expect(road.description, 'For the long drive');
      expect(road.itemCount, 7);
      expect(road.updated, 1700000000);
      expect(road.lastIndex, 2);
      expect(road.smart, isFalse);
      expect(road.shared, isFalse);
      expect(road.editable, isTrue);
    });

    test('a smart playlist keeps its rules and takes no items', () {
      final smart = list[1];
      expect(smart.smart, isTrue);
      expect(smart.rules?['genre'], 'rock');
      expect(smart.editable, isFalse);
    });

    test('a shared playlist names its owner and is read-only', () {
      final shared = list[2];
      expect(shared.shared, isTrue);
      expect(shared.ownerName, 'Bob');
      expect(shared.editable, isFalse);
    });

    test('round-trip through the cache form', () {
      for (final p in list) {
        final back = PlaylistSummary.fromJson(p.toJson());
        expect(back.toJson(), p.toJson());
      }
    });
  });

  group('details', () {
    final details = PlaylistDetails.fromJson(roadTripJson());

    test('keep entries of every kind in order, dropping unknown types', () {
      expect(
        [for (final e in details.entries) e.type],
        [
          PlaylistEntryType.track,
          PlaylistEntryType.podcast,
          PlaylistEntryType.video,
          PlaylistEntryType.chapter,
          PlaylistEntryType.youtube,
          PlaylistEntryType.radio,
          PlaylistEntryType.track,
        ],
      );
      expect(
        [for (final e in details.entries) e.itemId],
        [11, 12, 13, 14, 15, 16, 17],
      );
    });

    test('read each kind’s title, cover and id as the server keys them', () {
      final [track, episode, video, chapter, youtube, radio, _] =
          details.entries;
      expect(track.title, 'Opening');
      expect(track.cover, contains('/music/tracks/5/art'));
      expect(episode.cover, contains('/podcasts/4/cover'));
      expect(video.cover, isNull);
      expect(chapter.cover, contains('/audiobooks/9/cover'));
      expect(radio.title, 'Jazz FM');
      expect(track.ref, const PlaylistItemRef(PlaylistEntryType.track, 5));
      expect(chapter.ref, PlaylistItemRef.chapter(9, 3));
      expect(radio.ref?.id, 'uuid-2');
      expect(youtube.ref?.id, 3);
    });

    test('episodes and chapters say whether they were played, and how far', () {
      final episode = details.entries[1];
      final chapter = details.entries[3];
      expect(episode.played, isFalse);
      expect(episode.elapsedSeconds, 300);
      expect(chapter.played, isTrue);
      expect(chapter.elapsedSeconds, isNull);
    });

    test('carry on from the last index while the playlist reaches it', () {
      expect(details.resumeIndex, 2);
      expect(
        PlaylistDetails.fromJson(roadTripJson(lastIndex: 0)).resumeIndex,
        0,
      );
      expect(
        PlaylistDetails.fromJson(roadTripJson(lastIndex: 50)).resumeIndex,
        0,
      );
    });

    test('shared entries carry the share’s stream', () {
      final shared = PlaylistDetails.fromJson(sharedJson());
      expect(shared.entries.first.viaShare, isTrue);
      expect(
        shared.entries.first.streamPath,
        '/playlists/3/media/track/70/stream',
      );
    });

    test('round-trip through the cache form', () {
      final back = PlaylistDetails.fromJson(details.toJson());
      expect(back.toJson(), details.toJson());
    });
  });
}
