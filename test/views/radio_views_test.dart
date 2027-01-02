import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:jukebox/player/audio_engine.dart';
import 'package:jukebox/player/playable.dart';
import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/radio_kind.dart';
import 'package:jukebox/views/home/home_app_bar_spec.dart';
import 'package:jukebox/views/player/now_playing_view.dart';
import 'package:jukebox/views/player/player_bar.dart';
import 'package:jukebox/views/player/player_dock.dart';
import 'package:jukebox/views/player/player_scope.dart';
import 'package:jukebox/services/radio_service.dart';
import 'package:jukebox/views/radio/radio_controller.dart';
import 'package:jukebox/views/radio/radio_section_view.dart';
import 'package:jukebox/views/radio/radio_widgets.dart';
import 'package:jukebox_core/models/nav_section.dart';
import 'package:jukebox_core/services/deep_link_service.dart';
import 'package:jukebox_core/services/prefs_service.dart';

import '../helpers/fake_audio_engine.dart';
import '../helpers/radio_fixtures.dart';
import '../helpers/test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const secureStorage = MethodChannel(
    'plugins.it_nomads.com/flutter_secure_storage',
  );

  late FakeAudioEngine engine;
  late PlayerController player;

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorage, (call) async => null);
  });

  setUp(() {
    engine = FakeAudioEngine()..loadedDuration = null;
    player = PlayerController(
      engine: engine,
      cache: MemoryCacheStore(),
      kinds: PlayableKinds([
        RadioKind(
          stream: (uuid) => (uri: Uri.parse('https://x/r/$uuid'), headers: {}),
          gone: (_) async => false,
        ),
      ]),
      sleepFade: Duration.zero,
    );
  });

  tearDown(() => player.dispose());

  void phone(WidgetTester tester, {Size size = const Size(400, 900)}) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Widget host(Widget child) =>
      PlayerScope(player: player, child: wrapForTest(child));

  /// The station names in the group headed [header], in order.
  List<String> namesIn(WidgetTester tester, String group) => [
    for (final e
        in find
            .byWidgetPredicate(
              (w) =>
                  w.key is ValueKey<String> &&
                  (w.key! as ValueKey<String>).value.startsWith('$group-'),
            )
            .evaluate())
      ((e.widget.key! as ValueKey<String>).value.substring(group.length + 1)),
  ];

  group('the Radio section', () {
    late FakeRadioService service;
    late RadioController controller;
    late ValueNotifier<HomeAppBarSpec?> appBar;
    late ValueNotifier<DeepLink?> deepLink;

    setUp(() {
      service = FakeRadioService();
      controller = RadioController(service: service);
      appBar = ValueNotifier(null);
      deepLink = ValueNotifier(null);
    });

    tearDown(() => controller.dispose());

    Future<void> pumpSection(
      WidgetTester tester, {
      bool asGrid = true,
      bool playing = false,
    }) async {
      if (!asGrid) {
        addTearDown(() => PrefsService.instance.setRadioAsGrid(true));
        await PrefsService.instance.setRadioAsGrid(false);
      }
      phone(tester);
      await tester.pumpWidget(
        host(
          RadioSectionView(
            scrollController: ScrollController(),
            controller: controller,
            appBarSpec: appBar,
            deepLink: deepLink,
          ),
        ),
      );
      if (!playing) {
        await tester.pumpAndSettle();
        return;
      }
      // Its playing bars never settle.
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    testWidgets('shows the favourites first, then every station', (
      tester,
    ) async {
      await pumpSection(tester, asGrid: false);

      expect(find.text('Favorites'), findsOneWidget);
      expect(find.text('Your stations'), findsOneWidget);
      expect(namesIn(tester, 'favorite'), [jazzUuid, rockUuid]);
      expect(namesIn(tester, 'station'), [jazzUuid, newsUuid, rockUuid]);
      expect(
        tester.getTopLeft(find.text('Favorites')).dy,
        lessThan(tester.getTopLeft(find.text('Your stations')).dy),
      );
      expect(find.text('Netherlands · dutch'), findsWidgets);
      expect(appBar.value?.actions, hasLength(2));
    });

    testWidgets(
      'shows the stations as a grid by default, which plays the one tapped',
      (tester) async {
        addTearDown(() => PrefsService.instance.setRadioAsGrid(true));
        await pumpSection(tester);
        expect(find.byType(StationRow), findsNothing);
        expect(namesIn(tester, 'favorite'), [jazzUuid, rockUuid]);
        expect(namesIn(tester, 'station'), [jazzUuid, newsUuid, rockUuid]);
        final layout = appBar.value!.actions.last as IconButton;
        expect(layout.tooltip, 'Show as list');

        await tester.tap(find.byKey(const ValueKey('station-$newsUuid')));
        await tester.pump();
        expect(player.current?.key, RadioPlayable.keyOf(newsUuid));

        layout.onPressed!();
        await tester.pump();
        await tester.pump();
        expect(find.byType(StationTile), findsNothing);
        expect(find.byType(StationRow), findsWidgets);
      },
    );

    testWidgets('a station a search result names plays', (tester) async {
      deepLink.value = const DeepLink(
        section: NavSection.radio,
        objectType: kStationLinkType,
        objectId: rockUuid,
      );
      phone(tester);
      await tester.pumpWidget(
        host(
          RadioSectionView(
            scrollController: ScrollController(),
            controller: controller,
            deepLink: deepLink,
          ),
        ),
      );
      // Its playing bars never settle.
      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }

      expect(deepLink.value, isNull);
      expect(player.current?.key, RadioPlayable.keyOf(rockUuid));
      expect(player.isPlaying, isTrue);

      deepLink.value = const DeepLink(
        section: NavSection.radio,
        objectType: kStationLinkType,
        objectId: 'not-saved',
      );
      await tester.pump();
      expect(player.current?.key, RadioPlayable.keyOf(rockUuid));
    });

    testWidgets('a tapped station plays live', (tester) async {
      await pumpSection(tester);
      await tester.tap(find.byKey(const ValueKey('station-$newsUuid')));
      await tester.pump();

      expect(player.current?.key, RadioPlayable.keyOf(newsUuid));
      expect(engine.loads.single.uri.toString(), 'https://x/r/$newsUuid');
      expect(player.isPlaying, isTrue);
    });

    testWidgets('the star favourites a station, which joins the favourites', (
      tester,
    ) async {
      await pumpSection(tester, asGrid: false);
      await tester.tap(find.byKey(const ValueKey('star-$newsUuid')).last);
      await tester.pumpAndSettle();

      expect(service.calls, contains('favorite:$newsUuid:true'));
      expect(namesIn(tester, 'favorite'), [jazzUuid, newsUuid, rockUuid]);

      await tester.tap(find.byKey(const ValueKey('star-$jazzUuid')).first);
      await tester.pumpAndSettle();
      expect(service.calls, contains('favorite:$jazzUuid:false'));
      expect(namesIn(tester, 'favorite'), [newsUuid, rockUuid]);
    });

    testWidgets('a favourite the server refuses goes back as it was', (
      tester,
    ) async {
      await pumpSection(tester, asGrid: false);
      service.failing = true;
      await tester.tap(find.byKey(const ValueKey('star-$newsUuid')).last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      expect(namesIn(tester, 'favorite'), [jazzUuid, rockUuid]);
      expect(find.text("Couldn't update your favorites"), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('pulling down reads the stations again', (tester) async {
      await pumpSection(tester);
      service.stations = [...service.stations, station(rockUuid, 'Zed FM')];
      await tester.fling(
        find.text('Your stations'),
        const Offset(0, 400),
        1000,
      );
      await tester.pumpAndSettle();

      expect(service.calls.where((c) => c == 'stations'), hasLength(2));
    });

    testWidgets('with no stations it offers a search', (tester) async {
      service.stations = [];
      await pumpSection(tester);

      expect(find.text('No stations yet'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Search stations'));
      await tester.pump();
      final field = tester.widget<TextField>(
        find.descendant(
          of: find.byKey(const ValueKey('radio-search-field')),
          matching: find.byType(TextField),
        ),
      );
      expect(field.focusNode?.hasFocus, isTrue);
    });

    testWidgets('an unsaved station playing shows above the saved ones, '
        'until it is saved', (tester) async {
      const other = '00000000-0000-0000-0000-00000000000e';
      await player.playItem(
        RadioPlayable(station(other, 'Lofi Beats', id: null)),
      );
      await pumpSection(tester, asGrid: false, playing: true);

      expect(find.text('Now playing'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Now playing')).dy,
        lessThan(tester.getTopLeft(find.text('Favorites')).dy),
      );
      await tester.tap(find.byKey(const ValueKey('now-playing-save-$other')));
      await tester.pump();
      await tester.pump();

      expect(service.calls.where((c) => c == 'add:$other'), hasLength(1));
      expect(find.text('Now playing'), findsNothing);
      expect(namesIn(tester, 'station'), contains(other));
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('a saved station playing gets no Now playing card', (
      tester,
    ) async {
      await player.playItem(RadioPlayable(station(jazzUuid, 'Jazz FM')));
      await pumpSection(tester, playing: true);
      expect(find.text('Now playing'), findsNothing);
    });
  });

  group('station search', () {
    late FakeRadioService service;
    late RadioController controller;
    const other = '00000000-0000-0000-0000-00000000000d';
    final field = find.descendant(
      of: find.byKey(const ValueKey('radio-search-field')),
      matching: find.byType(TextField),
    );

    setUp(() {
      service = FakeRadioService(
        results: [
          station(jazzUuid, 'Smooth Jazz FM', id: null),
          station(other, 'Smooth Jazz 24', id: null),
        ],
      );
      controller = RadioController(service: service);
    });

    tearDown(() => controller.dispose());

    Future<void> pumpSection(WidgetTester tester, {bool asGrid = false}) async {
      addTearDown(() => PrefsService.instance.setRadioAsGrid(true));
      await PrefsService.instance.setRadioAsGrid(asGrid);
      phone(tester);
      await tester.pumpWidget(
        host(
          RadioSectionView(
            scrollController: ScrollController(),
            controller: controller,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> search(WidgetTester tester, String text) async {
      await tester.enterText(field, text);
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
    }

    testWidgets('searches the words typed once typing pauses, in place of '
        'the saved stations until cleared', (tester) async {
      await pumpSection(tester);
      expect(find.text('Your stations'), findsOneWidget);

      await tester.enterText(field, 'smooth');
      await tester.pump(const Duration(milliseconds: 200));
      await search(tester, 'smooth jazz');

      expect(service.calls.where((c) => c.startsWith('search:')), [
        'search:smooth jazz',
      ]);
      expect(namesIn(tester, 'result'), [jazzUuid, other]);
      expect(find.text('Your stations'), findsNothing);

      await tester.tap(find.byTooltip('Clear search'));
      await tester.pump();
      expect(namesIn(tester, 'result'), isEmpty);
      expect(find.text('Your stations'), findsOneWidget);
    });

    testWidgets('a result plays without being saved', (tester) async {
      await pumpSection(tester);
      await search(tester, 'smooth jazz');
      await tester.tap(find.byKey(const ValueKey('result-$other')));
      await tester.pump();

      expect(player.current?.key, RadioPlayable.keyOf(other));
      expect(engine.loads.single.uri.toString(), 'https://x/r/$other');
      expect(service.calls.where((c) => c.startsWith('add:')), isEmpty);
    });

    testWidgets('a saved station shows as the saved copy, with its star; '
        'another can be saved once', (tester) async {
      await pumpSection(tester);
      await search(tester, 'smooth jazz');

      // Jazz FM's id is already among the saved stations, as a favourite.
      expect(find.byKey(const ValueKey('star-$jazzUuid')), findsOneWidget);
      expect(find.byKey(const ValueKey('save-$jazzUuid')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('save-$other')));
      await tester.pump();
      await tester.pump();

      expect(service.calls.where((c) => c == 'add:$other'), hasLength(1));
      expect(controller.isSaved(other), isTrue);
      expect(find.byKey(const ValueKey('star-$other')), findsOneWidget);
      expect(find.byKey(const ValueKey('save-$other')), findsNothing);
      expect(find.text('Added Smooth Jazz 24'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('a result in the grid has a Save button too', (tester) async {
      await pumpSection(tester, asGrid: true);
      await search(tester, 'smooth jazz');

      expect(find.byType(StationTile), findsNWidgets(2));
      expect(find.byKey(const ValueKey('save-$other')), findsOneWidget);
    });

    testWidgets(
      'a result\'s menu queues it, adds it to a playlist or saves it',
      (tester) async {
        await pumpSection(tester);
        await search(tester, 'smooth jazz');
        final context = tester.element(
          find.byKey(const ValueKey('result-$other')),
        );
        final labels = [
          for (final a in unsavedStationMenuActions(
            context,
            station(other, 'Smooth Jazz 24', id: null),
            controller: controller,
          ))
            a.label,
        ];
        expect(labels, [
          'Play next',
          'Add to queue',
          'Add to playlist…',
          'Save station',
        ]);
      },
    );

    testWidgets('a failed search offers to try again', (tester) async {
      await pumpSection(tester);
      service.failing = true;
      await search(tester, 'jazz');

      expect(find.text("Couldn't search for stations"), findsOneWidget);
      service.failing = false;
      await tester.tap(find.text('Retry'));
      await tester.pump();
      expect(find.text('Smooth Jazz 24'), findsOneWidget);
    });
  });

  group('browsing', () {
    late FakeRadioService service;
    late RadioController controller;
    const lofi = '00000000-0000-0000-0000-0000000000f1';
    const kexp = '00000000-0000-0000-0000-0000000000f2';

    setUp(() {
      service = FakeRadioService(
        popular: PopularStations(
          country: 'DE',
          nearby: [station(lofi, 'Lofi Berlin', id: null)],
          worldwide: [
            station(kexp, 'KEXP', id: null),
            station(jazzUuid, 'Jazz FM', id: null),
          ],
        ),
        tagged: {
          'hip hop': [station(lofi, 'Lofi Berlin', id: null)],
        },
      );
      controller = RadioController(service: service);
    });

    tearDown(() => controller.dispose());

    Future<void> pumpSection(WidgetTester tester) async {
      phone(tester, size: const Size(400, 2000));
      await tester.pumpWidget(
        host(
          RadioSectionView(
            scrollController: ScrollController(),
            controller: controller,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('shows popular stations near the listener and worldwide, '
        'then genres, above the saved stations', (tester) async {
      await pumpSection(tester);

      expect(namesIn(tester, 'nearby'), [lofi]);
      expect(namesIn(tester, 'worldwide'), [kexp, jazzUuid]);
      double top(String text) => tester.getTopLeft(find.text(text)).dy;
      expect(top('Popular near you'), lessThan(top('Popular stations')));
      expect(top('Popular stations'), lessThan(top('Genres')));
      expect(top('Genres'), lessThan(top('Favorites')));
      // Jazz FM is saved, and shows as saved; KEXP can be saved.
      expect(find.byKey(const ValueKey('save-$kexp')), findsOneWidget);
      expect(find.byKey(const ValueKey('save-$jazzUuid')), findsNothing);

      await tester.tap(find.byKey(const ValueKey('worldwide-$kexp')));
      await tester.pump();
      expect(player.current?.key, RadioPlayable.keyOf(kexp));
    });

    testWidgets('with no country, there is no row of stations near', (
      tester,
    ) async {
      service.popular = PopularStations(
        worldwide: [station(kexp, 'KEXP', id: null)],
      );
      await pumpSection(tester);
      expect(find.text('Popular near you'), findsNothing);
      expect(find.text('Popular stations'), findsOneWidget);
    });

    testWidgets('popular stations that fail to load offer to try again, '
        'the saved stations shown as ever', (tester) async {
      service.failingPopular = true;
      await pumpSection(tester);

      expect(find.text("Couldn't load popular stations"), findsOneWidget);
      expect(namesIn(tester, 'station'), [jazzUuid, newsUuid, rockUuid]);

      service.failingPopular = false;
      await tester.tap(find.byKey(const ValueKey('radio-popular-retry')));
      await tester.pumpAndSettle();
      expect(find.text("Couldn't load popular stations"), findsNothing);
      expect(namesIn(tester, 'worldwide'), [kexp, jazzUuid]);
    });

    testWidgets('a genre shows its stations under its name, until cleared', (
      tester,
    ) async {
      await pumpSection(tester);
      await tester.tap(find.byKey(const ValueKey('genre-hip hop')));
      await tester.pumpAndSettle();

      expect(service.calls, contains('tag:hip hop'));
      expect(find.text('Hip hop'), findsOneWidget);
      expect(namesIn(tester, 'result'), [lofi]);
      expect(find.text('Your stations'), findsNothing);

      await tester.tap(find.byKey(const ValueKey('radio-genre-clear')));
      await tester.pumpAndSettle();
      expect(namesIn(tester, 'result'), isEmpty);
      expect(find.text('Your stations'), findsOneWidget);
    });

    testWidgets('typing a name replaces the genre', (tester) async {
      service.results = [station(kexp, 'KEXP', id: null)];
      await pumpSection(tester);
      await tester.tap(find.byKey(const ValueKey('genre-jazz')));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.descendant(
          of: find.byKey(const ValueKey('radio-search-field')),
          matching: find.byType(TextField),
        ),
        'kexp',
      );
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      expect(service.calls.last, 'search:kexp');
      expect(find.byKey(const ValueKey('radio-genre-clear')), findsNothing);
      expect(namesIn(tester, 'result'), [kexp]);
    });
  });

  group('the player\'s Save station button', () {
    late FakeRadioService service;
    late RadioController controller;
    const other = '00000000-0000-0000-0000-00000000000e';

    setUp(() async {
      service = FakeRadioService();
      controller = RadioController(service: service);
      await controller.load();
    });

    tearDown(() => controller.dispose());

    Future<void> pumpBar(WidgetTester tester) async {
      await tester.pumpWidget(
        host(
          Builder(
            builder: (context) => SavePlayingStation(
              player: PlayerScope.maybeOf(context)!,
              controller: controller,
            ),
          ),
        ),
      );
      await tester.pump();
    }

    testWidgets('saves the unsaved station playing', (tester) async {
      await player.playItem(
        RadioPlayable(station(other, 'Lofi Beats', id: null)),
      );
      await pumpBar(tester);

      expect(find.byTooltip('Save station'), findsOneWidget);
      await tester.tap(find.byTooltip('Save station'));
      await tester.pump();
      await tester.pump();
      expect(service.calls, contains('add:$other'));
      expect(find.byTooltip('Save station'), findsNothing);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('is not there for a saved station', (tester) async {
      await player.playItem(RadioPlayable(station(jazzUuid, 'Jazz FM')));
      await pumpBar(tester);
      expect(find.byTooltip('Save station'), findsNothing);
    });

    testWidgets('sits in the mini player', (tester) async {
      phone(tester, size: const Size(400, 860));
      await player.playItem(
        RadioPlayable(station(other, 'Lofi Beats', id: null)),
      );
      await tester.pumpWidget(
        host(const PlayerDock(wide: false, child: SizedBox.expand())),
      );
      await tester.pump();
      expect(find.byTooltip('Save station'), findsOneWidget);
    });
  });

  group('the Live indicator', () {
    Future<void> playJazz() async {
      await player.playItem(RadioPlayable(station(jazzUuid, 'Jazz FM')));
      player.setLiveTitle(player.current!, 'Miles Davis - So What');
    }

    testWidgets('takes the seek bar\'s place in Now Playing', (tester) async {
      phone(tester, size: const Size(400, 860));
      await playJazz();
      await tester.pumpWidget(host(const NowPlayingView()));
      await tester.pump();

      expect(find.byKey(const ValueKey('live-indicator')), findsOneWidget);
      expect(find.text('Live'), findsWidgets);
      expect(find.byType(Slider), findsNothing);
      expect(find.textContaining('seconds'), findsNothing);
      expect(find.text('1×'), findsNothing);
      expect(find.text('Jazz FM'), findsWidgets);
      expect(find.text('Miles Davis - So What'), findsWidgets);
    });

    testWidgets('marks the mini player, which has no progress line', (
      tester,
    ) async {
      phone(tester, size: const Size(400, 860));
      await playJazz();
      await tester.pumpWidget(
        host(const PlayerDock(wide: false, child: SizedBox.expand())),
      );
      await tester.pump();

      expect(find.byKey(const ValueKey('live-line')), findsOneWidget);
      expect(find.text('Miles Davis - So What'), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsNothing);
    });

    testWidgets('takes the seek bar\'s place in the desktop bar', (
      tester,
    ) async {
      phone(tester, size: const Size(1280, 800));
      await playJazz();
      await tester.pumpWidget(
        host(const PlayerDock(wide: true, child: SizedBox.expand())),
      );
      await tester.pump();

      final bar = find.byType(PlayerBar);
      expect(
        find.descendant(
          of: bar,
          matching: find.byKey(const ValueKey('live-indicator')),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: bar, matching: find.byType(Slider)),
        findsNothing,
      );
      expect(find.text('Miles Davis - So What'), findsWidgets);
    });

    testWidgets('a station that kept dropping offers Retry', (tester) async {
      phone(tester, size: const Size(400, 860));
      final dead = PlayerController(
        engine: _UnreachableEngine(),
        cache: MemoryCacheStore(),
        kinds: player.kinds,
        sleepFade: Duration.zero,
      );
      addTearDown(dead.dispose);
      await dead.playItem(RadioPlayable(station(jazzUuid, 'Jazz FM')));
      await tester.pumpWidget(
        PlayerScope(player: dead, child: wrapForTest(const NowPlayingView())),
      );
      for (var i = 0; i < kLiveRetries; i++) {
        await tester.pump(const Duration(seconds: 31));
      }

      expect(dead.failed, isTrue);
      expect(find.text('Lost the connection to the station'), findsWidgets);
      await tester.tap(find.byKey(const ValueKey('live-retry')));
      await tester.pump();
      expect(dead.failed, isFalse);
      expect(dead.isLoading, isTrue, reason: 'trying again');

      await dead.pause();
    });

    testWidgets('a station gone from the directory stops, with no Retry', (
      tester,
    ) async {
      phone(tester, size: const Size(400, 860));
      final asked = <String>[];
      final dead = PlayerController(
        engine: _UnreachableEngine(),
        cache: MemoryCacheStore(),
        kinds: PlayableKinds([
          RadioKind(
            stream: (uuid) =>
                (uri: Uri.parse('https://x/r/$uuid'), headers: {}),
            gone: (uuid) async {
              asked.add(uuid);
              return true;
            },
          ),
        ]),
        sleepFade: Duration.zero,
      );
      addTearDown(dead.dispose);
      await dead.playItem(RadioPlayable(station(jazzUuid, 'Jazz FM')));
      await tester.pumpWidget(
        PlayerScope(player: dead, child: wrapForTest(const NowPlayingView())),
      );
      await tester.pump();
      await tester.pump(const Duration(seconds: 2));

      expect(asked, [jazzUuid]);
      expect(dead.failed, isTrue);
      expect(dead.gone, isTrue);
      expect(dead.isLoading, isFalse, reason: 'not trying again');
      expect(find.text("Jazz FM isn't available any more"), findsWidgets);
      expect(find.byKey(const ValueKey('live-retry')), findsNothing);
    });
  });
}

class _UnreachableEngine extends FakeAudioEngine {
  @override
  Future<void> load(
    List<EngineSource> sources, {
    int index = 0,
    Duration start = Duration.zero,
    Playable? item,
  }) async {
    await super.load(sources, index: index, start: start, item: item);
    throw Exception('unreachable');
  }
}
