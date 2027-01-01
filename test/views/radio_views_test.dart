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
import 'package:jukebox/views/radio/radio_controller.dart';
import 'package:jukebox/views/radio/radio_search_view.dart';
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

    Future<void> pumpSection(WidgetTester tester, {bool asGrid = true}) async {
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
      await tester.pumpAndSettle();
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
      await tester.tap(find.text('Search stations'));
      await tester.pumpAndSettle();
      expect(find.byType(RadioSearchView), findsOneWidget);
    });
  });

  group('station search', () {
    late FakeRadioService service;
    late RadioController controller;

    setUp(() {
      service = FakeRadioService(
        results: [
          station(jazzUuid, 'Smooth Jazz FM', id: null),
          station(
            '00000000-0000-0000-0000-00000000000d',
            'Smooth Jazz 24',
            id: null,
          ),
        ],
      );
      controller = RadioController(service: service);
    });

    tearDown(() => controller.dispose());

    Future<void> pumpSearch(WidgetTester tester) async {
      phone(tester);
      await controller.load();
      await tester.pumpWidget(host(RadioSearchView(controller: controller)));
      await tester.pump();
    }

    testWidgets('searches the words typed once typing pauses', (tester) async {
      await pumpSearch(tester);
      expect(
        find.text('Search for stations from around the world by name.'),
        findsOneWidget,
      );

      await tester.enterText(
        find.byKey(const ValueKey('radio-search-field')),
        'smooth',
      );
      await tester.pump(const Duration(milliseconds: 200));
      await tester.enterText(
        find.byKey(const ValueKey('radio-search-field')),
        'smooth jazz',
      );
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();

      expect(service.calls.where((c) => c.startsWith('search:')), [
        'search:smooth jazz',
      ]);
      expect(find.text('Smooth Jazz FM'), findsOneWidget);
      expect(find.text('Smooth Jazz 24'), findsOneWidget);
    });

    testWidgets('a saved station shows as saved; another can be added', (
      tester,
    ) async {
      await pumpSearch(tester);
      await tester.enterText(
        find.byKey(const ValueKey('radio-search-field')),
        'smooth jazz',
      );
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();

      // Jazz FM's id is already among the saved stations.
      expect(find.byTooltip('Saved'), findsOneWidget);
      const added = '00000000-0000-0000-0000-00000000000d';
      await tester.tap(find.byKey(const ValueKey('add-$added')));
      await tester.pump();
      await tester.pump();

      expect(service.calls, contains('add:$added'));
      expect(controller.isSaved(added), isTrue);
      expect(find.byTooltip('Saved'), findsNWidgets(2));
      expect(find.text('Added Smooth Jazz 24'), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
    });

    testWidgets('a failed search offers to try again', (tester) async {
      await pumpSearch(tester);
      service.failing = true;
      await tester.enterText(
        find.byKey(const ValueKey('radio-search-field')),
        'jazz',
      );
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();

      expect(find.text("Couldn't search for stations"), findsOneWidget);
      service.failing = false;
      await tester.tap(find.text('Retry'));
      await tester.pump();
      expect(find.text('Smooth Jazz FM'), findsOneWidget);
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
