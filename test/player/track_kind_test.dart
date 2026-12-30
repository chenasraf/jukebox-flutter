import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:jukebox/player/playable.dart';
import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/playback_settings.dart';
import 'package:jukebox/player/podcast_kind.dart';
import 'package:jukebox/player/track_kind.dart';
import 'package:jukebox_core/models/music.dart';
import 'package:jukebox_core/models/podcast.dart';
import 'package:jukebox_core/services/auth_service.dart';

const track = MusicTrack(
  id: 12,
  title: 'Opening',
  trackNumber: 1,
  artist: 'Ada',
  album: 'Alpha',
  albumArtist: 'Ada Band',
  duration: 200,
  albumArt:
      'https://cloud.example/ocs/v2.php/apps/jukebox/api/music/tracks/12/art?v=1',
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a track is one file, streamed and signed by its id', () {
    final item = TrackPlayable(track, cover: 'https://art.example/12');
    expect(item.kind, PlayableKind.track);
    expect(item.kind.name, 'track', reason: 'the kind /stream-links signs');
    expect(item.id, '12');
    expect(item.key, TrackPlayable.keyOf(12));
    expect(item.title, 'Opening');
    expect(item.subtitle, 'Ada');
    expect(item.cover, 'https://art.example/12');
    expect(item.duration, const Duration(seconds: 200));
    expect(item.files.single.ref, '12');
    expect(item.files.single.clipped, isFalse);
    expect(trackOf(item), same(track));
  });

  test('without a cover of its own it shows the track art', () {
    expect(TrackPlayable(track).cover, track.albumArt);
  });

  test('a track without a title shows its file name, or Untitled', () {
    const named = MusicTrack(id: 1, path: '/ada/files/Music/song.flac');
    expect(TrackPlayable(named).displayTitle, 'song');
    expect(TrackPlayable(const MusicTrack(id: 2)).displayTitle, 'Untitled');
  });

  test('it streams through the given locator, by track id', () {
    final asked = <int>[];
    final kind = TrackKind(
      stream: (id) {
        asked.add(id);
        return (
          uri: Uri.parse('https://cloud.example/t/$id'),
          headers: const {'Authorization': 'Basic abc'},
        );
      },
    );
    final source = kind.locate(TrackPlayable(track), 0);
    expect(asked, [12]);
    expect(source.uri.toString(), 'https://cloud.example/t/12');
    expect(source.headers['Authorization'], 'Basic abc');
  });

  test('the stream is the server endpoint, signed in as the account', () async {
    const secureStorage = MethodChannel(
      'plugins.it_nomads.com/flutter_secure_storage',
    );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorage, (call) async => null);
    await AuthService.instance.adoptCredentials(
      const NextcloudCredentials(
        serverUrl: 'https://cloud.example/nc',
        loginName: 'ada',
        appPassword: 'secret',
      ),
    );
    final source = serverTrackStream(12);
    expect(
      source.uri.toString(),
      'https://cloud.example/nc/ocs/v2.php/apps/jukebox/api/music/tracks/12/stream',
    );
    expect(source.headers['Authorization'], startsWith('Basic '));
  });

  test('music has no skips or speed, plays gapless and reports nothing', () {
    final kind = TrackKind();
    expect(kind.skips(SkipSettings.defaults), isNull);
    expect(kind.adjustableSpeed, isFalse);
    expect(kind.gapless, isTrue);
    expect(kind.reporter, isNull);
    expect(kind.startAt, isNull, reason: 'a track starts from its top');
    expect(kind.downloadable(TrackPlayable(track)), isFalse);

    final kinds = PlayableKinds([PodcastKind(), kind]);
    final item = TrackPlayable(track);
    expect(kinds.skips(item, SkipSettings.defaults), isNull);
    expect(kinds.adjustableSpeed(item), isFalse);
    expect(kinds.gapless(item), isTrue);
    expect(
      kinds.gapless(EpisodePlayable(const PodcastEpisode(id: 1, title: 'E'))),
      isFalse,
    );
  });

  test('a saved track reads back as the same track', () {
    final kinds = PlayableKinds([TrackKind()]);
    final saved = TrackPlayable(track, cover: 'https://art.example/12');
    final read = kinds.decode(saved.toJson())!;
    expect(read, isA<TrackPlayable>());
    expect(read.key, saved.key);
    expect(read.cover, 'https://art.example/12');
    expect(trackOf(read)?.album, 'Alpha');
    expect(trackOf(read)?.albumArtist, 'Ada Band');
  });
}
