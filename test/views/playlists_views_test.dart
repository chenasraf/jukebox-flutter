import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:jukebox/player/audiobook_kind.dart';
import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/podcast_kind.dart';
import 'package:jukebox/player/radio_kind.dart';
import 'package:jukebox/player/track_kind.dart';
import 'package:jukebox/player/video_kind.dart';
import 'package:jukebox/player/youtube_kind.dart';
import 'package:jukebox/views/player/player_scope.dart';
import 'package:jukebox/views/playlists/add_to_playlist.dart';
import 'package:jukebox/views/playlists/playlist_playback.dart';
import 'package:jukebox/views/playlists/playlist_view.dart';
import 'package:jukebox/views/playlists/playlist_widgets.dart';
import 'package:jukebox/views/playlists/playlists_controller.dart';
import 'package:jukebox/views/playlists/playlists_section_view.dart';
import 'package:jukebox/widgets/context_menu.dart';
import 'package:jukebox_core/models/playlist.dart';
import 'package:jukebox_core/services/auth_service.dart';

import '../helpers/fake_audio_engine.dart';
import '../helpers/playlist_fixtures.dart';
import '../helpers/test_app.dart';

class _EmptyPlaylists extends FakePlaylistService {
  @override
  Future<List<PlaylistSummary>> fetchPlaylists() async {
    calls.add('list');
    return const [];
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  debugYouTubePlaysInApp = true;
  tearDownAll(() => debugYouTubePlaysInApp = null);

  const secureStorage = MethodChannel(
    'plugins.it_nomads.com/flutter_secure_storage',
  );

  late FakeAudioEngine engine;
  late PlayerController player;

  setUpAll(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorage, (call) async => null);
    await AuthService.instance.adoptCredentials(
      NextcloudCredentials(
        serverUrl: 'https://cloud.example',
        loginName: 'ada',
        appPassword: 'secret',
      ),
    );
  });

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
          stream: (b, f) => (uri: Uri.parse('https://x/b/$b/$f'), headers: {}),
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
  });

  tearDown(() => player.dispose());

  void phone(WidgetTester tester) {
    tester.view.physicalSize = const Size(400, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<FakePlaylistService> pumpSection(
    WidgetTester tester, {
    FakePlaylistService? service,
  }) async {
    phone(tester);
    final fake = service ?? FakePlaylistService();
    final controller = PlaylistsController(service: fake, readCovers: false);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      wrapForTest(
        PlaylistsSectionView(
          scrollController: ScrollController(),
          controller: controller,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return fake;
  }

  Future<FakePlaylistService> pumpPage(
    WidgetTester tester,
    int id, {
    bool withPlayer = true,
    void Function(FakePlaylistService service)? prepare,
  }) async {
    phone(tester);
    final service = FakePlaylistService();
    prepare?.call(service);
    final summary = PlaylistDetails.fromJson(service.details[id]!).playlist;
    final page = wrapForTest(PlaylistView(playlist: summary, service: service));
    await tester.pumpWidget(
      withPlayer ? PlayerScope(player: player, child: page) : page,
    );
    await tester.pumpAndSettle();
    // Each page's playback notes go to its own fake.
    PlaylistPlayback.of(player, service: service, art: (url) => null);
    return service;
  }

  Future<void> openMenuOf(WidgetTester tester, String title) async {
    final row = find.ancestor(
      of: find.text(title),
      matching: find.byType(PlaylistEntryRow),
    );
    await tester.tap(
      find.descendant(of: row, matching: find.byType(ContextMenuButton)),
    );
    await tester.pumpAndSettle();
  }

  // Settling around a live toast runs out its clock, and with it an Undo.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  // Typing reaches the field's listeners; the next frame shows it.
  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byKey(const ValueKey('playlist-text')), text);
    await tester.pump();
  }

  group('section', () {
    final roadTripMenu = find.descendant(
      of: find.byKey(const ValueKey('playlist-1')),
      matching: find.byType(ContextMenuButton),
    );

    testWidgets('lists your playlists, then the ones shared with you', (
      tester,
    ) async {
      final service = await pumpSection(tester);

      expect(service.calls, ['list']);
      expect(find.text('Your playlists'), findsOneWidget);
      expect(find.text('Shared with you'), findsOneWidget);
      expect(find.text('Road trip'), findsOneWidget);
      expect(find.text('7 items'), findsOneWidget);
      expect(find.text('For the long drive'), findsOneWidget);
      expect(find.text('Smart playlist · 12 items'), findsOneWidget);
      expect(find.text('Shared by Bob · 2 items'), findsOneWidget);
      expect(find.byType(PlaylistMosaic), findsNWidgets(3));
      expect(
        tester.getTopLeft(find.text('Fresh rock')).dy,
        lessThan(tester.getTopLeft(find.text('Shared with you')).dy),
      );
      expect(
        tester.getTopLeft(find.text('Shared with you')).dy,
        lessThan(tester.getTopLeft(find.text('Bob’s mix')).dy),
      );
    });

    testWidgets('a shared playlist has no menu; your own can be renamed', (
      tester,
    ) async {
      final service = await pumpSection(tester);
      expect(find.byType(ContextMenuButton), findsNWidgets(2));

      await tester.tap(roadTripMenu);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rename'));
      await tester.pumpAndSettle();
      await type(tester, 'Night drive');
      await tester.tap(find.text('Save'));
      await settle(tester);

      expect(service.calls.last, 'update 1 Night drive|');
    });

    testWidgets('deleting asks first', (tester) async {
      final service = await pumpSection(tester);
      await tester.tap(roadTripMenu);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete playlist'));
      await tester.pumpAndSettle();

      expect(find.text('Delete “Road trip”?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(service.calls, ['list']);

      await tester.tap(roadTripMenu);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete playlist'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await settle(tester);
      expect(service.calls.last, 'delete 1');
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('with no playlists, offers to make one', (tester) async {
      final service = await pumpSection(tester, service: _EmptyPlaylists());

      expect(find.text('No playlists yet'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'New playlist'));
      await tester.pumpAndSettle();
      await type(tester, 'Mix');
      await tester.tap(find.text('Create'));
      await settle(tester);

      expect(service.calls, contains('create Mix []'));
      expect(find.byType(PlaylistView), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
    });
  });

  testWidgets('a mosaic shows four covers once there are four', (tester) async {
    await tester.pumpWidget(
      wrapForTest(
        const SizedBox(
          width: 100,
          child: PlaylistMosaic(
            covers: ['https://a', 'https://b', 'https://c', 'https://d'],
          ),
        ),
      ),
    );
    expect(find.byType(PlaylistImage), findsNWidgets(4));

    await tester.pumpWidget(
      wrapForTest(
        const SizedBox(
          width: 100,
          child: PlaylistMosaic(covers: ['https://a', 'https://b']),
        ),
      ),
    );
    expect(find.byType(PlaylistImage), findsOneWidget);
  });

  group('page', () {
    testWidgets('shows every kind, with badges, progress and notes', (
      tester,
    ) async {
      await pumpPage(tester, 1);

      for (final title in [
        'Opening',
        'Episode forty',
        'Holiday',
        'The storm',
        'A talk',
        'Jazz FM',
        'Closing',
      ]) {
        expect(find.text(title), findsOneWidget);
      }
      expect(find.byType(PlaylistEntryCover), findsNWidgets(7));
      expect(find.byTooltip('Audiobook chapter'), findsOneWidget);
      expect(find.byTooltip('Radio station'), findsOneWidget);
      expect(find.textContaining('Plays on the web'), findsNothing);
      expect(find.textContaining('Played · Sea book'), findsOneWidget);
      expect(find.textContaining('15 min left'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      expect(find.text('7 items'), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
      expect(find.text('From the start'), findsOneWidget);
      expect(find.byIcon(Icons.drag_handle_rounded), findsNWidgets(7));
    });

    testWidgets('Continue carries on from the last item played', (
      tester,
    ) async {
      final service = await pumpPage(tester, 1);
      await tester.tap(find.byKey(const ValueKey('playlist-play')));
      await tester.pumpAndSettle();

      expect(player.current?.title, 'Holiday');
      expect(player.queue.length, 7);
      expect(service.calls.last, 'last 1 2');
    });

    testWidgets('a tapped item plays the playlist from it', (tester) async {
      await pumpPage(tester, 1);
      await tester.tap(find.text('Closing'));
      await tester.pumpAndSettle();
      expect(player.current?.title, 'Closing');
    });

    testWidgets('a station gone from the directory is dimmed, says so, and '
        'is left out of playing', (tester) async {
      await pumpPage(
        tester,
        1,
        prepare: (service) => (service.details[1]!['items'] as List).insert(0, {
          'itemId': 99,
          'type': 'radio',
          'media': {
            'id': null,
            'remoteUuid': 'uuid-gone',
            'name': 'Gone FM',
            'unavailable': true,
          },
        }),
      );
      expect(find.textContaining('No longer available'), findsOneWidget);
      await tester.tap(find.text('Gone FM'));
      await tester.pump();
      expect(player.current, isNull);

      await tester.tap(find.text('Closing'));
      await tester.pumpAndSettle();
      expect(player.current?.title, 'Closing');
      expect(
        player.queue.map((e) => e.key),
        isNot(contains('radio:uuid-gone')),
      );
    });

    testWidgets('a YouTube video plays the playlist from it', (tester) async {
      await pumpPage(tester, 1);
      await tester.tap(find.text('A talk'));
      await tester.pumpAndSettle();
      expect(player.current?.key, 'youtube:3');
      expect(player.queue.length, 7);
    });

    testWidgets('where YouTube can’t play in the app, its video says it '
        'opens in the browser and plays nothing', (tester) async {
      debugYouTubePlaysInApp = false;
      addTearDown(() => debugYouTubePlaysInApp = true);
      await pumpPage(tester, 1);
      expect(find.textContaining('Plays on the web'), findsOneWidget);
      await tester.tap(find.text('A talk'));
      await tester.pump();
      expect(player.current, isNull);
      expect(
        find.text('YouTube videos open in your browser on this computer'),
        findsOneWidget,
      );
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets(
      'a removed item comes back with Undo, never reaching the server',
      (tester) async {
        final service = await pumpPage(tester, 1);
        await openMenuOf(tester, 'Opening');
        await tester.tap(find.text('Remove from playlist'));
        await settle(tester);

        expect(find.text('Opening'), findsNothing);
        expect(find.text('Removed from the playlist'), findsOneWidget);
        await tester.tap(find.text('Undo'));
        await tester.pump();
        expect(find.text('Opening'), findsOneWidget);

        await tester.pump(const Duration(seconds: 7));
        expect(service.calls.where((c) => c.startsWith('remove')), isEmpty);
      },
    );

    testWidgets('a removal left alone goes to the server', (tester) async {
      final service = await pumpPage(tester, 1);
      await openMenuOf(tester, 'Opening');
      await tester.tap(find.text('Remove from playlist'));
      await settle(tester);
      expect(service.calls.where((c) => c.startsWith('remove')), isEmpty);
      await tester.pump(const Duration(seconds: 7));

      expect(service.calls, contains('remove 1 11'));
      expect(find.text('Opening'), findsNothing);
    });

    testWidgets('dragging an item saves the new order', (tester) async {
      final service = await pumpPage(tester, 1);
      final handle = find.byIcon(Icons.drag_handle_rounded).first;
      final gesture = await tester.startGesture(tester.getCenter(handle));
      await tester.pump(const Duration(milliseconds: 50));
      final rowHeight = tester
          .getSize(find.byType(PlaylistEntryRow).first)
          .height;
      // Past the next row's middle, short of the one after.
      for (var i = 0; i < 4; i++) {
        await gesture.moveBy(Offset(0, rowHeight * 0.3));
        await tester.pump();
      }
      await gesture.up();
      await tester.pumpAndSettle();

      expect(service.calls.last, 'order 1 [12, 11, 13, 14, 15, 16, 17]');
      expect(
        tester.getTopLeft(find.text('Episode forty')).dy,
        lessThan(tester.getTopLeft(find.text('Opening')).dy),
      );
    });

    testWidgets('a shared playlist plays but can’t be changed', (tester) async {
      await pumpPage(tester, 3);

      expect(find.text('Shared by Bob · 2 items'), findsOneWidget);
      expect(find.byKey(const ValueKey('read-only-note')), findsOneWidget);
      expect(find.byKey(const ValueKey('playlist-menu')), findsNothing);
      expect(find.byIcon(Icons.drag_handle_rounded), findsNothing);
      await openMenuOf(tester, 'Bob song');
      expect(find.text('Remove from playlist'), findsNothing);
      expect(find.text('Add to playlist…'), findsNothing);
      expect(find.text('Play next'), findsOneWidget);
      await tester.tapAt(Offset.zero);
      await tester.pumpAndSettle();

      // Continue: Bob last played the second.
      await tester.tap(find.byKey(const ValueKey('playlist-play')));
      await tester.pumpAndSettle();
      expect(player.current?.title, 'Bob chapter');
      expect(
        engine.loads.last.uri.toString(),
        'https://x/playlists/3/media/chapter/8%3A0/stream',
      );
    });

    testWidgets('a smart playlist plays, its rules left to the web', (
      tester,
    ) async {
      await pumpPage(tester, 2);

      expect(find.byKey(const ValueKey('smart-note')), findsOneWidget);
      expect(
        find.text('Its rules choose what it holds. Edit rules on the web.'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.drag_handle_rounded), findsNothing);
      expect(find.byKey(const ValueKey('playlist-menu')), findsOneWidget);
      await openMenuOf(tester, 'Riff');
      expect(find.text('Remove from playlist'), findsNothing);
      await tester.tapAt(Offset.zero);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const ValueKey('playlist-play')));
      await tester.pumpAndSettle();
      expect(player.current?.title, 'Riff');
    });
  });

  group('picker', () {
    testWidgets('offers only playlists that take items, and adds to one', (
      tester,
    ) async {
      final service = await pumpPage(tester, 1);
      await openMenuOf(tester, 'Opening');
      await tester.tap(find.text('Add to playlist…'));
      await tester.pumpAndSettle();

      expect(find.byType(PlaylistPickerSheet), findsOneWidget);
      expect(find.byKey(const ValueKey('picker-1')), findsOneWidget);
      expect(find.byKey(const ValueKey('picker-2')), findsNothing);
      expect(find.byKey(const ValueKey('picker-3')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('picker-1')));
      await settle(tester);

      expect(service.calls, contains('add 1 [track:5]'));
      expect(find.text('Added 1 item to “Road trip”'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('New playlist makes one holding the item', (tester) async {
      final service = await pumpPage(tester, 1);
      await openMenuOf(tester, 'Episode forty');
      await tester.tap(find.text('Add to playlist…'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('picker-new')));
      await tester.pumpAndSettle();
      await type(tester, 'Commute');
      await tester.tap(find.text('Create'));
      await settle(tester);

      expect(service.calls, contains('create Commute [podcast:40]'));
      expect(find.text('Added 1 item to “Commute”'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
    });
  });
}
