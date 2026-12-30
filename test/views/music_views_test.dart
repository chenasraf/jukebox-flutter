import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:jukebox/views/music/album_view.dart';
import 'package:jukebox/views/music/artist_view.dart';
import 'package:jukebox/views/music/genre_view.dart';
import 'package:jukebox/views/music/music_controller.dart';
import 'package:jukebox/views/music/music_section_view.dart';
import 'package:jukebox_core/models/music.dart';
import 'package:jukebox_core/models/nav_section.dart';
import 'package:jukebox_core/services/deep_link_service.dart';
import 'package:jukebox_core/services/prefs_service.dart';

import '../helpers/music_fixtures.dart';
import '../helpers/test_app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const secureStorage = MethodChannel(
    'plugins.it_nomads.com/flutter_secure_storage',
  );

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorage, (call) async => null);
  });

  tearDown(() async {
    final prefs = PrefsService.instance;
    await prefs.setMusicPref(MusicPrefs.tab, MusicTab.albums.id);
    await prefs.setMusicPref(MusicPrefs.albumsSort, AlbumSort.title.id);
    await prefs.setMusicPref(MusicPrefs.tracksSort, TrackSort.title.id);
    for (final tab in MusicTab.values) {
      await prefs.setMusicPref(
        MusicPrefs.grid(tab),
        '${tab == MusicTab.albums || tab == MusicTab.artists}',
      );
    }
  });

  void phone(WidgetTester tester, {Size size = const Size(400, 1600)}) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  Future<FakeMusicService> pumpSection(
    WidgetTester tester, {
    FakeMusicService? service,
  }) async {
    phone(tester);
    final fake = service ?? FakeMusicService();
    final controller = MusicController(service: fake);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      wrapForTest(
        MusicSectionView(
          scrollController: ScrollController(),
          controller: controller,
        ),
      ),
    );
    await tester.pumpAndSettle();
    return fake;
  }

  group('section', () {
    testWidgets('opens on Albums, loading only the tab showing', (
      tester,
    ) async {
      final service = await pumpSection(tester);

      for (final tab in ['Albums', 'Artists', 'Tracks', 'Genres']) {
        expect(find.widgetWithText(Tab, tab), findsOneWidget);
      }
      expect(find.text('Alpha'), findsOneWidget);
      expect(find.text('Bravo'), findsOneWidget);
      expect(find.text('Unknown album'), findsOneWidget);
      expect(service.calls, ['albums']);
    });

    testWidgets('a swipe moves to the next tab, which is remembered', (
      tester,
    ) async {
      final service = await pumpSection(tester);

      await tester.fling(find.text('Alpha'), const Offset(-300, 0), 1000);
      await tester.pumpAndSettle();

      expect(find.text('Ada'), findsOneWidget);
      expect(find.text('Bob'), findsOneWidget);
      expect(service.calls, ['albums', 'artists']);
      expect(PrefsService.instance.musicPref(MusicPrefs.tab), 'artists');
    });

    testWidgets('opens on the tab used last', (tester) async {
      await PrefsService.instance.setMusicPref(MusicPrefs.tab, 'genres');
      final service = await pumpSection(tester);

      expect(service.calls, ['genres']);
      expect(find.text('Jazz'), findsOneWidget);
      expect(find.text('3 tracks'), findsOneWidget);
    });

    testWidgets('the Tracks tab lists every track, in the sort picked', (
      tester,
    ) async {
      await pumpSection(tester);
      await tester.tap(find.widgetWithText(Tab, 'Tracks'));
      await tester.pumpAndSettle();

      expect(find.text('Opening'), findsOneWidget);
      expect(find.text('Blue'), findsOneWidget);
      // Untitled: its file's name.
      expect(find.text('5'), findsOneWidget);
      expect(find.text('3:20'), findsNWidgets(5));
      expect(
        tester.getTopLeft(find.text('Blue')).dy,
        lessThan(tester.getTopLeft(find.text('Opening')).dy),
      );

      await tester.tap(find.text('Title'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Artist').last);
      await tester.pumpAndSettle();

      expect(PrefsService.instance.musicPref(MusicPrefs.tracksSort), 'artist');
      expect(
        tester.getTopLeft(find.text('Opening')).dy,
        lessThan(tester.getTopLeft(find.text('Blue')).dy),
      );
    });

    testWidgets('each tab keeps its own sort and layout', (tester) async {
      await PrefsService.instance.setMusicPref(
        MusicPrefs.albumsSort,
        AlbumSort.year.id,
      );
      await PrefsService.instance.setMusicPref(
        MusicPrefs.grid(MusicTab.albums),
        'false',
      );
      await pumpSection(tester);

      expect(find.byType(ListTile), findsNWidgets(3));
      expect(find.text('Year'), findsOneWidget);
      // Bravo (2010) before Alpha (2001).
      expect(
        tester.getTopLeft(find.text('Bravo')).dy,
        lessThan(tester.getTopLeft(find.text('Alpha')).dy),
      );
      expect(find.text('Bob · 2010'), findsOneWidget);

      await tester.tap(find.widgetWithText(Tab, 'Tracks'));
      await tester.pumpAndSettle();
      expect(find.text('Title'), findsOneWidget);
    });

    testWidgets('an empty library says where music comes from', (tester) async {
      await pumpSection(tester, service: FakeMusicService(empty: true));
      expect(find.text('No music yet'), findsOneWidget);
    });

    testWidgets('a library that can\'t be read offers to retry', (
      tester,
    ) async {
      await pumpSection(tester, service: FakeMusicService(failing: true));
      expect(find.text("Couldn't load your music"), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('an album opens its page', (tester) async {
      await pumpSection(tester);
      await tester.tap(find.text('Alpha'));
      await tester.pumpAndSettle();

      expect(find.byType(AlbumView), findsOneWidget);
      expect(find.text('Opening'), findsOneWidget);
    });

    Future<void> follow(WidgetTester tester, DeepLink deepLink) async {
      phone(tester);
      final controller = MusicController(service: FakeMusicService());
      addTearDown(controller.dispose);
      final link = ValueNotifier<DeepLink?>(deepLink);
      addTearDown(link.dispose);
      await tester.pumpWidget(
        wrapForTest(
          MusicSectionView(
            scrollController: ScrollController(),
            controller: controller,
            deepLink: link,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(link.value, isNull);
    }

    testWidgets('a link to an album opens its page', (tester) async {
      await follow(
        tester,
        DeepLink(
          section: NavSection.music,
          objectType: kAlbumLinkType,
          objectId: albumLinkId('Ada', 'Alpha'),
        ),
      );
      expect(find.byType(AlbumView), findsOneWidget);
      expect(find.text('Opening'), findsOneWidget);
    });

    testWidgets('a link to an artist opens their page', (tester) async {
      await follow(
        tester,
        const DeepLink(
          section: NavSection.music,
          objectType: kArtistLinkType,
          objectId: 'Ada',
        ),
      );
      expect(find.byType(ArtistView), findsOneWidget);
    });
  });

  group('pages', () {
    Future<FakeMusicService> pumpPage(
      WidgetTester tester,
      Widget Function(FakeMusicService service) page, {
      Size size = const Size(400, 1600),
    }) async {
      phone(tester, size: size);
      final service = FakeMusicService();
      await tester.pumpWidget(wrapForTest(page(service)));
      await tester.pumpAndSettle();
      return service;
    }

    testWidgets('an album lists its tracks under a heading per disc', (
      tester,
    ) async {
      await pumpPage(
        tester,
        (service) => AlbumView(
          album: const MusicAlbum(album: 'Alpha', albumArtist: 'Ada'),
          service: service,
        ),
      );

      expect(find.text('Alpha'), findsWidgets);
      expect(find.text('Ada'), findsOneWidget);
      expect(find.text('2001 · 3 tracks · 10 min'), findsOneWidget);
      expect(find.text('Disc 1'), findsOneWidget);
      expect(find.text('Disc 2'), findsOneWidget);
      final opening = tester.getTopLeft(find.text('Opening')).dy;
      final second = tester.getTopLeft(find.text('Second')).dy;
      final disc2 = tester.getTopLeft(find.text('Disc 2')).dy;
      final encore = tester.getTopLeft(find.text('Encore')).dy;
      expect(opening, lessThan(second));
      expect(second, lessThan(disc2));
      expect(disc2, lessThan(encore));
    });

    testWidgets('an album on one disc has no disc headings', (tester) async {
      await pumpPage(
        tester,
        (service) => AlbumView(
          album: const MusicAlbum(album: 'Bravo', albumArtist: 'Bob'),
          service: service,
        ),
      );

      expect(find.text('Blue'), findsOneWidget);
      expect(find.textContaining('Disc'), findsNothing);
      expect(find.text('2010 · 1 track · 3 min'), findsOneWidget);
    });

    testWidgets('an album\'s artist opens their page', (tester) async {
      await pumpPage(
        tester,
        (service) => AlbumView(
          album: const MusicAlbum(album: 'Alpha', albumArtist: 'Ada'),
          service: service,
        ),
      );
      await tester.tap(find.text('Ada'));
      await tester.pumpAndSettle();

      expect(find.byType(ArtistView), findsOneWidget);
    });

    testWidgets('an artist shows their albums and their tracks', (
      tester,
    ) async {
      final service = await pumpPage(
        tester,
        (service) => ArtistView(name: 'Ada', service: service),
      );

      expect(service.calls, ['artist:Ada']);
      expect(find.text('Rock'), findsOneWidget);
      expect(find.text('Albums'), findsOneWidget);
      expect(find.text('Tracks'), findsOneWidget);
      // Newest first.
      expect(
        tester.getTopLeft(find.text('Bravo').first).dx,
        lessThan(tester.getTopLeft(find.text('Alpha').first).dx),
      );
      expect(find.text('Guest Spot'), findsOneWidget);
      expect(find.text('Opening'), findsOneWidget);
      expect(find.text('Second'), findsOneWidget);

      await tester.tap(find.text('Bravo').first);
      await tester.pumpAndSettle();
      expect(find.byType(AlbumView), findsOneWidget);
      expect(service.calls.last, 'album:Bob|Bravo');
    });

    testWidgets('a genre shows its albums and tracks', (tester) async {
      final service = await pumpPage(
        tester,
        (service) => GenreView(
          genre: const MusicGenre(name: 'Rock', trackCount: 3),
          service: service,
        ),
      );

      expect(service.calls, ['genre:Rock']);
      expect(find.text('3 tracks'), findsOneWidget);
      expect(find.text('Albums'), findsOneWidget);
      expect(find.text('Alpha'), findsOneWidget);
      expect(find.text('Encore'), findsOneWidget);
    });

    testWidgets('pages lay out beside their cover on a wide window, in RTL', (
      tester,
    ) async {
      phone(tester, size: const Size(1200, 1200));
      final service = FakeMusicService();
      await tester.pumpWidget(
        wrapForTest(
          Directionality(
            textDirection: TextDirection.rtl,
            child: AlbumView(
              album: const MusicAlbum(album: 'Alpha', albumArtist: 'Ada'),
              service: service,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // The cover sits at the start, which is the right in RTL.
      final cover = tester.getCenter(find.byIcon(Icons.album_outlined));
      final artist = tester.getCenter(find.text('Ada'));
      expect(cover.dx, greaterThan(artist.dx));
      expect(tester.takeException(), isNull);
    });
  });
}
