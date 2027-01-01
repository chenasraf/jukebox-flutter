import 'package:flutter_test/flutter_test.dart';

import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/radio_kind.dart';
import 'package:jukebox/player/track_kind.dart';
import 'package:jukebox/views/player/playing_info.dart';
import 'package:jukebox_core/models/music.dart';
import 'package:jukebox_core/models/radio.dart';

import '../helpers/fake_audio_engine.dart';
import '../helpers/test_app.dart';

void main() {
  late PlayerController player;

  setUp(() {
    player = PlayerController(
      engine: FakeAudioEngine(),
      cache: MemoryCacheStore(),
      kinds: PlayableKinds([
        TrackKind(
          stream: (id) => (uri: Uri.parse('https://x/t/$id'), headers: {}),
        ),
        RadioKind(
          stream: (id) => (uri: Uri.parse('https://x/r/$id'), headers: {}),
        ),
      ]),
    );
  });

  tearDown(() => player.dispose());

  testWidgets('shows a track\'s artist, album, year and genre', (tester) async {
    await player.playItem(
      TrackPlayable(
        const MusicTrack(
          id: 1,
          title: 'Blue Hour',
          artist: 'Evening Colors',
          album: 'Dusk',
          year: 2019,
          genre: 'Ambient',
          duration: 245,
        ),
      ),
    );
    await tester.pumpWidget(wrapForTest(PlayingInfo(player: player)));

    expect(find.text('Blue Hour'), findsOneWidget);
    expect(find.text('Evening Colors'), findsOneWidget);
    expect(find.text('Dusk'), findsOneWidget);
    expect(find.text('2019 · Ambient'), findsOneWidget);
    expect(find.text('4 min'), findsOneWidget);
  });

  testWidgets('shows a station\'s country, language and tags', (tester) async {
    await player.playItem(
      RadioPlayable(
        const RadioStation(
          remoteUuid: 'fip',
          name: 'FIP',
          country: 'France',
          language: 'french',
          tags: 'jazz,eclectic, ',
        ),
      ),
    );
    await tester.pumpWidget(wrapForTest(PlayingInfo(player: player)));

    expect(find.text('FIP'), findsOneWidget);
    expect(find.text('France · french'), findsOneWidget);
    expect(find.text('jazz, eclectic'), findsOneWidget);
  });
}
