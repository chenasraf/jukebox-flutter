import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:jukebox/cast/cast_client.dart';
import 'package:jukebox/cast/cast_engine.dart';
import 'package:jukebox/cast/cast_session.dart';
import 'package:jukebox/downloads/stream_links.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/podcast_kind.dart';
import 'package:jukebox/views/player/cast_button.dart';
import 'package:jukebox_core/models/podcast.dart';

import '../helpers/fake_audio_engine.dart';
import '../helpers/fake_cast.dart';
import '../helpers/test_app.dart';

const tv = CastDevice(id: 'tv', name: 'Living Room TV', model: 'Chromecast');

void main() {
  late FakeCastClient client;
  late PlayerController player;
  late CastSession session;
  Object? signFailure;

  CastSession build({bool youTube = false}) => CastSession(
    client: client,
    player: player,
    isYouTube: (_) => youTube,
    createEngine: () => CastEngine(
      client: client,
      sign: (e, _) async {
        final failure = signFailure;
        if (failure != null) throw failure;
        return SignedLink(
          Uri.parse('https://cloud.home.lan/s/${e.id}'),
          DateTime.now().add(const Duration(hours: 6)),
        );
      },
    ),
  );

  setUp(() {
    signFailure = null;
    client = FakeCastClient();
    player = PlayerController(
      engine: FakeAudioEngine(),
      cache: MemoryCacheStore(),
      kinds: podcastKinds(
        (e) => (uri: Uri.parse('https://x/${e.id}'), headers: const {}),
      ),
    );
    session = build();
  });

  tearDown(() {
    session.dispose();
    player.dispose();
  });

  String? tooltip(WidgetTester tester) =>
      tester.widget<IconButton>(find.byType(IconButton)).tooltip;

  group('cast button', () {
    testWidgets('shows nothing where the app cannot cast', (tester) async {
      await tester.pumpWidget(wrapForTest(const CastButton()));
      expect(find.byType(IconButton), findsNothing);
    });

    testWidgets('dimmed while no devices are found, then ready', (
      tester,
    ) async {
      await tester.pumpWidget(wrapForTest(CastButton(session: session)));
      expect(client.starts, 1, reason: 'showing it starts looking');
      expect(tooltip(tester), 'Looking for devices on your network…');
      expect(find.byIcon(Icons.cast_rounded), findsOneWidget);

      client.found([tv]);
      await tester.pump();
      expect(tooltip(tester), 'Cast');
    });

    testWidgets('connecting, then connected', (tester) async {
      client.found([tv]);
      await tester.pumpWidget(wrapForTest(CastButton(session: session)));
      await session.connect(tv);
      await tester.pump();
      expect(tooltip(tester), 'Connecting to Living Room TV');
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      client.session(CastConnection.connected, device: tv);
      await tester.pump();
      expect(tooltip(tester), 'Casting to Living Room TV');
      expect(find.byIcon(Icons.cast_connected_rounded), findsOneWidget);
    });

    testWidgets('disabled with the reason for a YouTube item', (tester) async {
      session.dispose();
      session = build(youTube: true);
      player.queueEpisode(const PodcastEpisode(id: 1, title: 'A video'));
      await tester.pumpWidget(wrapForTest(CastButton(session: session)));
      final button = tester.widget<IconButton>(find.byType(IconButton));
      expect(button.onPressed, isNull);
      expect(button.tooltip, "YouTube videos can't be cast");
    });
  });

  group('picker', () {
    Future<void> pumpPicker(WidgetTester tester) => tester.pumpWidget(
      wrapForTest(CastPicker(session: session, serverHost: 'cloud.home.lan')),
    );

    testWidgets('lists devices and says what casting needs', (tester) async {
      client.found([tv]);
      await pumpPicker(tester);
      expect(find.text('Living Room TV'), findsOneWidget);
      expect(
        find.textContaining('cloud.home.lan needs to be reachable'),
        findsOneWidget,
      );

      await tester.tap(find.text('Living Room TV'));
      await tester.pump();
      expect(session.phase, CastPhase.connecting);
      client.session(CastConnection.connected, device: tv);
      await tester.pump();
    });

    testWidgets('offers to stop while casting', (tester) async {
      client.found([tv]);
      await session.connect(tv);
      client.session(CastConnection.connected, device: tv);
      await pumpPicker(tester);
      expect(find.text('Casting to Living Room TV'), findsOneWidget);
      await tester.tap(find.text('Stop casting'));
      await tester.pump();
      expect(client.disconnects, 1);
    });

    Future<void> failCast(WidgetTester tester) async {
      player.queueEpisode(const PodcastEpisode(id: 1, title: 'One'));
      client.found([tv]);
      await pumpPicker(tester);
      await tester.runAsync(() async {
        await session.connect(tv);
        client.session(CastConnection.connected, device: tv);
        await session.settled;
        await player.play();
      });
      await tester.pump();
    }

    testWidgets('a server too old', (tester) async {
      signFailure = const StreamLinksUnavailable(404);
      await failCast(tester);
      expect(find.text("Can't start casting"), findsOneWidget);
      expect(find.textContaining('too old to cast'), findsOneWidget);
    });

    testWidgets('a link the server could not give', (tester) async {
      signFailure = Exception('offline');
      await failCast(tester);
      expect(find.textContaining("Couldn't get a link"), findsOneWidget);
    });

    testWidgets('a TV that cannot reach the server', (tester) async {
      client.receiverLoads = false;
      await failCast(tester);
      expect(
        find.textContaining("probably can't reach cloud.home.lan"),
        findsOneWidget,
      );
    });

    testWidgets('a dropped session', (tester) async {
      client.found([tv]);
      await pumpPicker(tester);
      await tester.runAsync(() async {
        await session.connect(tv);
        client.session(CastConnection.connected, device: tv);
        await session.settled;
        client.session(CastConnection.disconnected);
        await session.settled;
      });
      await tester.pump();
      expect(
        find.textContaining('connection to the TV was lost'),
        findsOneWidget,
      );
    });
  });
}
