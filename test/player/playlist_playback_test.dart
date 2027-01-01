import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';

import 'package:jukebox/player/audiobook_kind.dart';
import 'package:jukebox/player/playable.dart';
import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/podcast_kind.dart';
import 'package:jukebox/player/shared_playlist_item.dart';
import 'package:jukebox/player/radio_kind.dart';
import 'package:jukebox/player/track_kind.dart';
import 'package:jukebox/player/video_kind.dart';
import 'package:jukebox/player/youtube_kind.dart';
import 'package:jukebox/views/playlists/playlist_playback.dart';
import 'package:jukebox_core/models/playlist.dart';

import '../helpers/fake_audio_engine.dart';
import '../helpers/playlist_fixtures.dart';

List<String> keys(List<Playable> items) => [for (final e in items) e.key];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // The queues below are built as the tests are declared.
  debugYouTubePlaysInApp = true;
  tearDownAll(() => debugYouTubePlaysInApp = null);

  final road = PlaylistDetails.fromJson(roadTripJson());
  final shared = PlaylistDetails.fromJson(sharedJson());
  String? art(String? url) => url == null ? null : 'art:$url';

  group('a playlist as the player queues it', () {
    final queue = PlaylistQueue.of(road.entries, art: art);

    test('plays songs, episodes, videos, chapters, YouTube videos and '
        'stations', () {
      expect(keys(queue.items), [
        'track:5',
        'podcast:40',
        'video:7',
        'audiobook:9/3',
        'youtube:3',
        'radio:uuid-2',
        'track:6',
      ]);
      expect(queue.indexes, [0, 1, 2, 3, 4, 5, 6]);
    });

    test('a YouTube video plays through the YouTube kind', () {
      final video = queue.items[4] as YouTubePlayable;
      expect(video.video.id, 3);
      expect(video.files.single.ref, 'abc');
      expect(video.title, 'A talk');
      expect(video.subtitle, 'Talks');
      expect(video.duration, const Duration(seconds: 60));
      expect(video.shared, isFalse);
    });

    test('where YouTube can\'t play in the app, its videos are skipped', () {
      debugYouTubePlaysInApp = false;
      addTearDown(() => debugYouTubePlaysInApp = true);
      final skipping = PlaylistQueue.of(road.entries, art: art);
      expect(keys(skipping.items), isNot(contains('youtube:3')));
      expect(skipping.indexes, [0, 1, 2, 3, 5, 6]);
      expect(
        skipping.startFor(4),
        4,
        reason: 'the YouTube video gives way to the station',
      );
    });

    test('a YouTube video in someone\'s shared playlist keeps no place', () {
      final entry = PlaylistEntry.fromJson({
        'itemId': 1,
        'type': 'youtube',
        'media': {'id': 8, 'videoId': 'xyz', 'title': 'Theirs', 'shared': true},
      })!;
      final item = entryPlayable(entry)! as YouTubePlayable;
      expect(item.shared, isTrue);
      expect(item.files.single.ref, 'xyz');
    });

    test('a video plays through the video kind', () {
      final video = queue.items[2] as VideoPlayable;
      expect(video.video.id, 7);
      expect(video.title, 'Holiday');
      expect(video.duration, const Duration(seconds: 90));
      expect(video.files.single.ref, '7');
    });

    test('a station plays through the radio kind, by its Radio Browser id', () {
      final station = queue.items[5] as RadioPlayable;
      expect(station.id, 'uuid-2');
      expect(station.title, 'Jazz FM');
      expect(stationOf(station)?.remoteUuid, 'uuid-2');
    });

    test('a song carries its art as this session reaches it', () {
      final track = queue.items[0] as TrackPlayable;
      expect(track.track.title, 'Opening');
      expect(track.cover, startsWith('art:https://cloud.example/'));
      expect(track.files.single.ref, '5');
    });

    test('an episode carries how far the listener got', () {
      final episode = queue.items[1] as EpisodePlayable;
      expect(episode.episode.id, 40);
      expect(episode.episode.position, 300);
      expect(episode.cover, contains('/podcasts/4/cover'));
    });

    test(
      'a chapter is its stretch of the book file, as the book queues it',
      () {
        final chapter = queue.items[3];
        expect(chapter.kind, PlayableKind.audiobook);
        expect(isChapterClip(chapter), isTrue);
        expect(chapter.id, chapterClipId(9, 3));
        final file = chapter.files.single;
        expect(file.ref, bookFileRef(9, 1));
        expect(file.start, const Duration(milliseconds: 120500));
        expect(file.end, const Duration(milliseconds: 720500));
        expect(chapter.subtitle, 'Sea book · Ursula');
      },
    );

    test('a station the user never saved plays by its Radio Browser id', () {
      final entry = PlaylistEntry.fromJson({
        'itemId': 1,
        'type': 'radio',
        'media': {'id': null, 'remoteUuid': 'uuid-9', 'name': 'Lofi Beats'},
      })!;
      final station = entryPlayable(entry) as RadioPlayable;
      expect(station.key, 'radio:uuid-9');
      expect(station.station.saved, isFalse);
    });

    test('a station gone from the directory is left out, the rest keeping '
        'their places', () {
      final gone = PlaylistEntry.fromJson({
        'itemId': 2,
        'type': 'radio',
        'media': {
          'remoteUuid': 'uuid-8',
          'name': 'Gone FM',
          'unavailable': true,
        },
      })!;
      expect(gone.unavailable, isTrue);
      final withGone = PlaylistQueue.of([
        gone,
        road.entries[0],
        road.entries[1],
      ]);
      expect(keys(withGone.items), ['track:5', 'podcast:40']);
      expect(withGone.indexes, [1, 2]);
      expect(withGone.startFor(0), 0);
    });

    test('an entry repeated is queued once, in its first place', () {
      final twice = PlaylistQueue.of([road.entries[0], road.entries[0]]);
      expect(twice.items.length, 1);
      expect(twice.indexes, [0]);
    });

    test(
      'starting from an entry the app skips starts at the next it plays',
      () {
        expect(queue.startFor(0), 0);
        expect(queue.startFor(2), 2);
        expect(queue.startFor(4), 4);
        expect(queue.startFor(99), 0);
      },
    );

    test('a shared playlist plays through the share', () {
      final items = PlaylistQueue.of(shared.entries).items;
      expect(items, everyElement(isA<SharedPlaylistItem>()));
      expect(items[0].kind, PlayableKind.track);
      expect(
        (items[0] as SharedPlaylistItem).streamPath,
        '/playlists/3/media/track/70/stream',
      );
      expect(items[1].kind, PlayableKind.audiobook);
      expect(items[1].files.single.end, const Duration(seconds: 60));
      expect(bookIdOf(items[1]), isNull, reason: 'keeps no book progress');
    });

    test('a shared item streams from its path and reads back the same', () {
      final kinds = PlayableKinds([
        TrackKind(),
      ], (path) => (uri: Uri.parse('https://cloud.example$path'), headers: {}));
      final item = PlaylistQueue.of(shared.entries).items.first;
      expect(
        kinds.locate(item, 0).uri.toString(),
        'https://cloud.example/playlists/3/media/track/70/stream',
      );
      expect(kinds.downloadable(item), isFalse);
      final back = kinds.decode(item.toJson());
      expect(back, isA<SharedPlaylistItem>());
      expect(back?.key, item.key);
      expect(kinds.locate(back!, 0).uri.path, item.files.single.ref);
    });
  });

  group('playing and carrying on', () {
    late FakeAudioEngine engine;
    late PlayerController player;
    late FakePlaylistService service;
    late PlaylistPlayback playback;

    setUp(() {
      engine = FakeAudioEngine();
      player = PlayerController(
        engine: engine,
        cache: MemoryCacheStore(),
        kinds: PlayableKinds([
          PodcastKind(
            stream: (e) => (uri: Uri.parse('https://x/e/${e.id}'), headers: {}),
          ),
          AudiobookKind(
            stream: (b, f) =>
                (uri: Uri.parse('https://x/b/$b/$f'), headers: {}),
          ),
          TrackKind(
            stream: (id) => (uri: Uri.parse('https://x/t/$id'), headers: {}),
          ),
          VideoKind(
            stream: (id) => (uri: Uri.parse('https://x/v/$id'), headers: {}),
          ),
          RadioKind(
            stream: (id) => (uri: Uri.parse('https://x/r/$id'), headers: {}),
          ),
          YouTubeKind(),
        ], (path) => (uri: Uri.parse('https://x$path'), headers: {})),
        random: math.Random(3),
        sleepFade: Duration.zero,
      );
      service = FakePlaylistService();
      playback = PlaylistPlayback.of(player, service: service, art: art);
    });

    tearDown(() async {
      await playback.dispose();
      player.dispose();
    });

    test('Continue starts at the last item played, and notes it', () async {
      await playback.play(road, from: road.resumeIndex);
      await pumpEventQueue();
      expect(player.current?.key, 'video:7');
      expect(service.calls, ['last 1 2']);
      expect(playback.playing, (playlistId: 1, entry: 2));
    });

    test('moving on notes the next item’s place in the playlist', () async {
      await playback.play(road);
      await pumpEventQueue();
      await player.next();
      await pumpEventQueue();
      expect(service.calls, ['last 1 0', 'last 1 1']);
    });

    test('the whole playlist heard to its end starts from the top', () async {
      await playback.play(road, from: 6);
      await pumpEventQueue();
      engine.finish();
      await pumpEventQueue();
      expect(service.calls, ['last 1 6', 'last 1 0']);
    });

    test('nothing is noted on a playlist someone shared', () async {
      await playback.play(shared);
      await pumpEventQueue();
      await player.next();
      await pumpEventQueue();
      expect(player.current?.title, 'Bob chapter');
      expect(
        engine.loads.first.uri.toString(),
        'https://x/playlists/3/media/track/70/stream',
      );
      expect(service.calls, isEmpty);
    });

    test('the same song played from elsewhere is not the playlist’s', () async {
      await playback.play(road);
      await pumpEventQueue();
      service.calls.clear();
      await player.playItem(PlaylistQueue.of(road.entries).items.last);
      await pumpEventQueue();
      expect(service.calls, isEmpty);
      expect(playback.playing, isNull);
    });

    test('shuffle queues everything it plays and turns shuffle on', () async {
      await playback.play(road, shuffle: true);
      expect(player.shuffle, isTrue);
      expect(player.queue.length, 7);
    });

    test('a playlist of nothing the app plays plays nothing', () async {
      debugYouTubePlaysInApp = false;
      addTearDown(() => debugYouTubePlaysInApp = true);
      final youtube = road.copyWith(entries: [road.entries[4]]);
      expect(await playback.play(youtube), isFalse);
      expect(player.current, isNull);
    });
  });
}
