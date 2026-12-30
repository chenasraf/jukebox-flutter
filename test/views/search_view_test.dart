import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:jukebox/services/search_service.dart';
import 'package:jukebox/views/audiobooks/audiobooks_section_view.dart';
import 'package:jukebox/views/music/music_section_view.dart';
import 'package:jukebox/views/podcasts/podcasts_section_view.dart';
import 'package:jukebox/views/radio/radio_section_view.dart';
import 'package:jukebox/views/search/search_actions.dart';
import 'package:jukebox/views/search/search_controller.dart';
import 'package:jukebox/views/search/search_shortcuts.dart';
import 'package:jukebox/views/search/search_view.dart';
import 'package:jukebox_core/models/music.dart';
import 'package:jukebox_core/models/nav_section.dart';
import 'package:jukebox_core/models/search.dart';
import 'package:jukebox_core/services/deep_link_service.dart';

import '../helpers/fake_audio_engine.dart';
import '../helpers/test_app.dart';

class FakeSearchService extends SearchService {
  FakeSearchService([this.results = const []])
    : super(cache: MemoryCacheStore());

  List<SearchResult> results;
  bool failing = false;
  final calls = <({String query, Set<SearchKind> kinds})>[];

  /// Answers wait on this while it is set.
  Completer<void>? hold;

  @override
  Future<List<SearchResult>> search(
    String query,
    Set<SearchKind> selected,
  ) async {
    calls.add((query: query, kinds: {...selected}));
    final wait = hold;
    final answer = results;
    if (wait != null) await wait.future;
    if (failing) throw Exception('offline');
    return answer;
  }
}

class FakeOpener implements SearchOpener {
  FakeOpener({this.hidden = const {}, this.trackPlays = true});

  final Set<NavSection> hidden;
  final bool trackPlays;
  final links = <DeepLink>[];
  final tracks = <SearchTrackTarget>[];
  final videos = <SearchVideoTarget>[];
  final web = <String>[];

  @override
  bool showsSection(NavSection section) => !hidden.contains(section);

  @override
  void openInSection(DeepLink link) => links.add(link);

  @override
  Future<bool> playTrack(BuildContext context, SearchTrackTarget track) async {
    tracks.add(track);
    return trackPlays;
  }

  @override
  Future<bool> playVideo(BuildContext context, SearchVideoTarget video) async {
    videos.add(video);
    return true;
  }

  @override
  Future<void> openOnWeb(String path) async => web.add(path);
}

final _artist = musicSlug('Miles Davis');
final _album = musicSlug('Kind of Blue');

final _results = [
  SearchResult(
    type: 'track',
    id: '42',
    title: 'Blue in Green',
    subtitle: 'Miles Davis · Kind of Blue',
    path: '/albums/$_artist/$_album',
  ),
  SearchResult(
    type: 'album',
    id: 'Miles Davis|Kind of Blue',
    title: 'Kind of Blue',
    subtitle: 'Miles Davis',
    path: '/albums/$_artist/$_album',
  ),
  SearchResult(
    type: 'artist',
    id: 'Miles Davis',
    title: 'Miles Davis',
    path: '/artists/$_artist',
  ),
  const SearchResult(
    type: 'podcast',
    id: '3',
    title: 'Blue Podcast',
    path: '/podcasts/3',
  ),
  const SearchResult(
    type: 'episode',
    id: '99',
    title: 'Feeling blue',
    subtitle: 'Blue Podcast',
    path: '/podcasts/3',
  ),
  const SearchResult(
    type: 'audiobook',
    id: '5',
    title: 'Blue Book',
    path: '/audiobooks/5',
  ),
  const SearchResult(
    type: 'video',
    id: '8',
    title: 'Blue video',
    path: '/videos/8',
  ),
  const SearchResult(
    type: 'radio',
    id: 'uuid-1',
    title: 'Blue FM',
    path: '/radio',
  ),
];

SearchResult _ofType(String type) => _results.firstWhere((r) => r.type == type);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const secureStorage = MethodChannel(
    'plugins.it_nomads.com/flutter_secure_storage',
  );

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorage, (call) async => null);
  });

  group('LibrarySearchController', () {
    testWidgets('searches once typing pauses', (tester) async {
      final service = FakeSearchService(_results);
      final c = LibrarySearchController(service: service);
      addTearDown(c.dispose);

      c.setQuery('b');
      c.setQuery('bl');
      await tester.pump(const Duration(milliseconds: 200));
      c.setQuery('blu');
      await tester.pump(const Duration(milliseconds: 299));
      expect(service.calls, isEmpty);
      await tester.pump(const Duration(milliseconds: 1));
      expect(service.calls.map((c) => c.query), ['blu']);
      await tester.pump();
      expect(c.results, _results);
      expect(c.loading, isFalse);
    });

    testWidgets('does not search fewer than two characters', (tester) async {
      final service = FakeSearchService(_results);
      final c = LibrarySearchController(service: service);
      addTearDown(c.dispose);

      c.setQuery(' b ');
      await tester.pump(const Duration(seconds: 1));
      expect(service.calls, isEmpty);
      expect(c.hasQuery, isFalse);
    });

    testWidgets('clearing the query drops the results', (tester) async {
      final c = LibrarySearchController(service: FakeSearchService(_results));
      addTearDown(c.dispose);
      c.setQuery('blue');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();
      expect(c.results, isNotEmpty);
      c.setQuery('');
      expect(c.results, isNull);
    });

    testWidgets('picking a kind searches again at once', (tester) async {
      final service = FakeSearchService(_results);
      final c = LibrarySearchController(
        service: service,
        initialKind: SearchKind.music,
      );
      addTearDown(c.dispose);
      expect(c.kinds, {SearchKind.music});

      c.setQuery('blue');
      await tester.pump(const Duration(milliseconds: 300));
      c.toggleKind(SearchKind.podcasts);
      c.toggleKind(SearchKind.music);
      expect(service.calls.map((c) => c.kinds), [
        {SearchKind.music},
        {SearchKind.music, SearchKind.podcasts},
        {SearchKind.podcasts},
      ]);
      await tester.pump();
    });

    testWidgets('an answer to an older search is dropped', (tester) async {
      final service = FakeSearchService([_results.first]);
      final c = LibrarySearchController(service: service);
      addTearDown(c.dispose);

      final slow = service.hold = Completer<void>();
      c.setQuery('old');
      await tester.pump(const Duration(milliseconds: 300));
      service
        ..hold = null
        ..results = [_results.last];
      c.setQuery('new');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();
      slow.complete();
      await tester.pump();
      expect(c.results, [_results.last]);
    });

    testWidgets('a failed search can be retried', (tester) async {
      final service = FakeSearchService(_results)..failing = true;
      final c = LibrarySearchController(service: service);
      addTearDown(c.dispose);
      c.setQuery('blue');
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();
      expect(c.failed, isTrue);
      service.failing = false;
      await c.retry();
      expect(c.failed, isFalse);
      expect(c.results, _results);
    });

    test('remembers a search that led somewhere', () {
      final service = FakeSearchService();
      final c = LibrarySearchController(service: service);
      addTearDown(c.dispose);
      c.setQuery('blue');
      c.rememberQuery();
      expect(c.recents, ['blue']);
      expect(service.recentSearches(), ['blue']);
      c.forgetRecent('blue');
      expect(c.recents, isEmpty);
    });
  });

  group('opening a result', () {
    Future<FakeOpener> open(
      WidgetTester tester,
      SearchResult result, {
      Set<NavSection> hidden = const {},
      bool trackPlays = true,
      VoidCallback? close,
    }) async {
      final opener = FakeOpener(hidden: hidden, trackPlays: trackPlays);
      late BuildContext context;
      await tester.pumpWidget(
        wrapForTest(
          Builder(
            builder: (c) {
              context = c;
              return const SizedBox();
            },
          ),
        ),
      );
      await openSearchResult(
        context,
        result,
        opener: opener,
        close: close ?? () {},
      );
      return opener;
    }

    testWidgets('a track plays, and search closes', (tester) async {
      var closed = 0;
      final opener = await open(
        tester,
        _ofType('track'),
        close: () => closed++,
      );
      expect(opener.tracks.single.trackId, 42);
      expect(opener.tracks.single.album, 'Kind of Blue');
      expect(closed, 1);
    });

    testWidgets('a track that cannot play leaves search open', (tester) async {
      var closed = 0;
      await open(
        tester,
        _ofType('track'),
        trackPlays: false,
        close: () => closed++,
      );
      expect(closed, 0);
    });

    testWidgets('a track plays with Music hidden', (tester) async {
      final opener = await open(
        tester,
        _ofType('track'),
        hidden: {NavSection.music},
      );
      expect(opener.tracks, hasLength(1));
      expect(opener.web, isEmpty);
    });

    testWidgets('an album opens in Music', (tester) async {
      var closed = 0;
      final opener = await open(
        tester,
        _ofType('album'),
        close: () => closed++,
      );
      final link = opener.links.single;
      expect(link.section, NavSection.music);
      expect(link.objectType, kAlbumLinkType);
      final album = albumOfLinkId(link.objectId)!;
      expect(album.albumArtist, 'Miles Davis');
      expect(album.album, 'Kind of Blue');
      expect(closed, 1);
    });

    testWidgets('an artist opens in Music', (tester) async {
      final link = (await open(tester, _ofType('artist'))).links.single;
      expect(link.section, NavSection.music);
      expect(link.objectType, kArtistLinkType);
      expect(link.objectId, 'Miles Davis');
    });

    testWidgets('a podcast and an episode open the podcast', (tester) async {
      for (final type in ['podcast', 'episode']) {
        final link = (await open(tester, _ofType(type))).links.single;
        expect(link.section, NavSection.podcasts);
        expect(link.objectType, kPodcastLinkType);
        expect(link.objectId, '3');
      }
    });

    testWidgets('an audiobook opens in Audiobooks', (tester) async {
      final link = (await open(tester, _ofType('audiobook'))).links.single;
      expect(link.section, NavSection.audiobooks);
      expect(link.objectType, kAudiobookLinkType);
      expect(link.objectId, '5');
    });

    testWidgets('a station plays in Radio, and search closes', (tester) async {
      var closed = 0;
      final result = _ofType('radio');
      final opener = await open(tester, result, close: () => closed++);
      final link = opener.links.single;
      expect(link.section, NavSection.radio);
      expect(link.objectType, kStationLinkType);
      expect(link.objectId, result.id);
      expect(opener.web, isEmpty);
      expect(closed, 1);
    });

    testWidgets('a station with Radio hidden opens on the web', (tester) async {
      final opener = await open(
        tester,
        _ofType('radio'),
        hidden: {NavSection.radio},
      );
      expect(opener.links, isEmpty);
      expect(opener.web, [_ofType('radio').path]);
    });

    testWidgets('a video plays in the app, and search closes', (tester) async {
      var closed = 0;
      final opener = await open(
        tester,
        _ofType('video'),
        close: () => closed++,
      );
      expect(opener.videos.single.videoId, 8);
      expect(opener.web, isEmpty);
      expect(opener.links, isEmpty);
      expect(closed, 1);
    });

    testWidgets('a video plays with Videos hidden', (tester) async {
      final opener = await open(
        tester,
        _ofType('video'),
        hidden: {NavSection.videos},
      );
      expect(opener.videos, hasLength(1));
      expect(opener.web, isEmpty);
    });

    testWidgets('a page in a hidden section opens on the web', (tester) async {
      final opener = await open(
        tester,
        _ofType('audiobook'),
        hidden: {NavSection.audiobooks},
      );
      expect(opener.links, isEmpty);
      expect(opener.web, ['/audiobooks/5']);
    });
  });

  group('SearchView', () {
    Future<(FakeSearchService, FakeOpener)> pumpSearch(
      WidgetTester tester, {
      SearchKind? initialKind,
      List<String> recents = const [],
    }) async {
      final service = FakeSearchService(_results);
      for (final q in recents.reversed) {
        service.remember(q);
      }
      final opener = FakeOpener();
      final controller = LibrarySearchController(
        service: service,
        initialKind: initialKind,
      );
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        wrapForTest(SearchView(controller: controller, opener: opener)),
      );
      return (service, opener);
    }

    Future<void> type(WidgetTester tester, String text) async {
      await tester.enterText(find.byKey(const ValueKey('search-field')), text);
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();
    }

    FilterChip chip(WidgetTester tester, SearchKind kind) => tester
        .widget<FilterChip>(find.byKey(ValueKey('search-kind-${kind.name}')));

    testWidgets('shows a chip per kind the server searches', (tester) async {
      await pumpSearch(tester);
      for (final label in [
        'Music',
        'Videos',
        'Podcasts',
        'Audiobooks',
        'Radio',
      ]) {
        expect(find.widgetWithText(FilterChip, label), findsOneWidget);
      }
      expect(find.widgetWithText(FilterChip, 'Playlists'), findsNothing);
    });

    testWidgets('starts on the section\'s kind', (tester) async {
      await pumpSearch(tester, initialKind: SearchKind.podcasts);
      expect(chip(tester, SearchKind.podcasts).selected, isTrue);
      expect(chip(tester, SearchKind.music).selected, isFalse);
    });

    testWidgets('chips narrow and widen the search', (tester) async {
      final (service, _) = await pumpSearch(
        tester,
        initialKind: SearchKind.music,
      );
      await type(tester, 'blue');
      await tester.tap(find.byKey(const ValueKey('search-kind-radio')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('search-kind-music')));
      await tester.pump();
      await tester.tap(find.byKey(const ValueKey('search-kind-radio')));
      await tester.pump();
      expect(service.calls.map((c) => searchTypesParam(c.kinds)), [
        'track,album,artist',
        'track,album,artist,radio',
        'radio',
        '',
      ]);
      expect(chip(tester, SearchKind.radio).selected, isFalse);
    });

    testWidgets('groups results by type under headings', (tester) async {
      await tester.binding.setSurfaceSize(const Size(500, 2000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await pumpSearch(tester);
      await type(tester, 'blue');
      final headings = [
        'Tracks',
        'Albums',
        'Artists',
        'Podcasts',
        'Podcast episodes',
        'Audiobooks',
        'Videos',
        'Radio stations',
      ];
      final tops = [
        for (final h in headings)
          tester
              .getTopLeft(
                find.descendant(
                  of: find.byKey(const ValueKey('search-results')),
                  matching: find.text(h),
                ),
              )
              .dy,
      ];
      expect(tops, orderedEquals([...tops]..sort()));
      expect(find.text('Blue in Green'), findsOneWidget);
      expect(find.text('Miles Davis · Kind of Blue'), findsOneWidget);
      // Videos and stations play in the app; nothing opens on the web.
      expect(find.byIcon(Icons.open_in_new), findsNothing);
    });

    testWidgets('says when nothing matches', (tester) async {
      final (service, _) = await pumpSearch(tester);
      service.results = const [];
      await type(tester, 'zzz');
      expect(
        find.textContaining('Nothing in your library matches'),
        findsOneWidget,
      );
    });

    testWidgets('tapping a result opens it and remembers the search', (
      tester,
    ) async {
      final (service, opener) = await pumpSearch(tester);
      await type(tester, 'blue');
      await tester.tap(find.text('Kind of Blue'));
      await tester.pump();
      expect(opener.links.single.objectType, kAlbumLinkType);
      expect(service.recentSearches(), ['blue']);
    });

    testWidgets('shows recent searches while empty, and reuses one', (
      tester,
    ) async {
      final (service, _) = await pumpSearch(
        tester,
        recents: ['miles', 'coltrane'],
      );
      expect(find.text('Recent searches'), findsOneWidget);
      expect(find.text('miles'), findsOneWidget);
      await tester.tap(find.text('coltrane'));
      await tester.pump(const Duration(milliseconds: 300));
      await tester.pump();
      expect(service.calls.single.query, 'coltrane');
      expect(find.text('Blue in Green'), findsOneWidget);
    });

    testWidgets('a recent search can be removed', (tester) async {
      final (service, _) = await pumpSearch(tester, recents: ['miles']);
      await tester.tap(find.byTooltip('Remove from recent searches'));
      await tester.pump();
      expect(find.text('miles'), findsNothing);
      expect(service.recentSearches(), isEmpty);
    });

    testWidgets('asks for more without recent searches', (tester) async {
      await pumpSearch(tester);
      expect(
        find.text('Type at least two characters to search.'),
        findsOneWidget,
      );
    });
  });

  testWidgets('Cmd+K and Ctrl+K open search', (tester) async {
    var opened = 0;
    await tester.pumpWidget(
      wrapForTest(
        SearchShortcuts(onSearch: () => opened++, child: const SizedBox()),
      ),
    );
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyK);
    expect(opened, 2);
  });
}
