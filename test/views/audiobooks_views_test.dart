import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:jukebox/player/audiobook_kind.dart';
import 'package:jukebox/player/audiobook_progress.dart';
import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/services/audiobook_service.dart';
import 'package:jukebox/views/audiobooks/audiobook_view.dart';
import 'package:jukebox/views/audiobooks/audiobooks_controller.dart';
import 'package:jukebox/views/audiobooks/audiobooks_section_view.dart';
import 'package:jukebox/views/player/player_scope.dart';
import 'package:jukebox_core/models/audiobook.dart';
import 'package:jukebox_core/models/nav_section.dart';
import 'package:jukebox_core/services/deep_link_service.dart';
import 'package:jukebox_core/services/prefs_service.dart';

import '../helpers/fake_audio_engine.dart';
import '../helpers/test_app.dart';

/// `GET /audiobooks`, as the server sends it: by title.
const _booksJson = '''
{"books": [
  {"id": 1, "title": "Alpha", "author": "Ann", "narrator": null,
   "series": "Saga", "seriesIndex": "10", "duration": 3600, "hasCover": false,
   "progressMs": null, "folderPath": "/a"},
  {"id": 2, "title": "Bravo", "author": "Bob", "narrator": "Nina",
   "series": "Saga", "seriesIndex": "2", "duration": 7200, "hasCover": false,
   "progressMs": 3600000, "folderPath": "/b"},
  {"id": 3, "title": "Charlie", "author": "Ann", "narrator": null,
   "series": null, "seriesIndex": null, "duration": 3600, "hasCover": false,
   "progressMs": 3600000, "folderPath": "/c"}
]}
''';

/// `GET /audiobooks/2`: three chapters across two files, the first listened,
/// the saved place in the second.
const _detailsJson = '''
{"book": {"id": 2, "title": "Bravo", "author": "Bob", "narrator": "Nina",
  "series": "Saga", "seriesIndex": "2", "duration": 7200, "hasCover": false,
  "progressMs": 3600000, "folderPath": "/b"},
 "files": [{"index": 0, "name": "1.mp3"}, {"index": 1, "name": "2.mp3"}],
 "chapters": [
  {"position": 0, "title": "The Start", "fileIndex": 0, "startMs": 0, "durationMs": 2400000},
  {"position": 1, "title": "The Middle", "fileIndex": 1, "startMs": 0, "durationMs": 2400000},
  {"position": 2, "title": null, "fileIndex": 1, "startMs": 2400000, "durationMs": 2400000}
 ],
 "progress": {"fileIndex": 1, "positionMs": 1200000, "bookPositionMs": 3600000, "updated": 1767000000},
 "listened": [0]}
''';

const _bookmarksJson = '''
{"bookmarks": [
  {"id": 4, "fileIndex": 1, "positionMs": 2500000, "note": "Remember this", "created": 1767000000}
]}
''';

/// Answers from the fixtures above, without the network or the disk.
class _FakeAudiobookService extends AudiobookService {
  final bool empty;

  _FakeAudiobookService({this.empty = false});

  @override
  List<Audiobook>? cachedBooks() => null;
  @override
  AudiobookDetails? cachedDetails(int bookId) => null;
  @override
  List<AudiobookBookmark>? cachedBookmarks(int bookId) => null;
  @override
  Map<int, int> lastListened() => const {};
  @override
  String? coverUrl(Audiobook book) => null;

  @override
  Future<List<Audiobook>> fetchBooks() async => empty
      ? const []
      : [
          for (final b in (jsonDecode(_booksJson)['books'] as List))
            Audiobook.fromJson(b as Map<String, dynamic>),
        ];

  @override
  Future<AudiobookDetails> fetchDetails(int bookId) async =>
      AudiobookDetails.fromJson(
        jsonDecode(_detailsJson) as Map<String, dynamic>,
      );

  @override
  Future<List<AudiobookBookmark>> fetchBookmarks(int bookId) async => [
    for (final b in (jsonDecode(_bookmarksJson)['bookmarks'] as List))
      AudiobookBookmark.fromJson(b as Map<String, dynamic>),
  ];
}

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
    await PrefsService.instance.setAudiobooksBySeries(false);
    await PrefsService.instance.setAudiobooksSort('recentlyListened');
  });

  Future<void> pumpSection(WidgetTester tester, _FakeAudiobookService service) {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final controller = AudiobooksController(service: service);
    addTearDown(controller.dispose);
    return tester.pumpWidget(
      wrapForTest(
        AudiobooksSectionView(
          scrollController: ScrollController(),
          controller: controller,
        ),
      ),
    );
  }

  testWidgets('a link to a book opens its page once the books are known', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final controller = AudiobooksController(service: _FakeAudiobookService());
    addTearDown(controller.dispose);
    final link = ValueNotifier<DeepLink?>(
      const DeepLink(
        section: NavSection.audiobooks,
        objectType: kAudiobookLinkType,
        objectId: '2',
      ),
    );
    addTearDown(link.dispose);
    await tester.pumpWidget(
      wrapForTest(
        AudiobooksSectionView(
          scrollController: ScrollController(),
          controller: controller,
          deepLink: link,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AudiobookView), findsOneWidget);
    expect(link.value, isNull);
  });

  testWidgets('the section shows the books in progress, then the grid', (
    tester,
  ) async {
    await pumpSection(tester, _FakeAudiobookService());
    await tester.pumpAndSettle();

    expect(find.text('Continue listening'), findsOneWidget);
    expect(find.text('Library'), findsOneWidget);
    // In both the continue row and the grid; Charlie is finished, so only
    // in the grid.
    expect(find.text('Bravo'), findsNWidgets(2));
    expect(find.text('Charlie'), findsOneWidget);
    expect(find.text('Alpha'), findsOneWidget);
    expect(find.text('1 h left'), findsNWidgets(2));
    expect(find.text('Finished'), findsOneWidget);

    // Recently listened: the started books by title, then the rest.
    final bravo = tester.getTopLeft(find.text('Bravo').last);
    final alpha = tester.getTopLeft(find.text('Alpha'));
    expect(bravo.dx < alpha.dx || bravo.dy < alpha.dy, isTrue);
  });

  testWidgets('the series view groups each series in series order', (
    tester,
  ) async {
    await PrefsService.instance.setAudiobooksBySeries(true);
    await pumpSection(tester, _FakeAudiobookService());
    await tester.pumpAndSettle();

    expect(find.text('Saga'), findsOneWidget);
    expect(find.text('Not in a series'), findsOneWidget);
    // Book 2 before book 10.
    final bravo = tester.getTopLeft(find.text('Bravo').last);
    final alpha = tester.getTopLeft(find.text('Alpha'));
    expect(bravo.dx < alpha.dx || bravo.dy < alpha.dy, isTrue);
    expect(
      tester.getTopLeft(find.text('Not in a series')).dy,
      greaterThan(alpha.dy),
    );
  });

  testWidgets('the author filter keeps one author\'s books', (tester) async {
    await pumpSection(tester, _FakeAudiobookService());
    await tester.pumpAndSettle();

    await tester.tap(find.text('All authors'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bob').last);
    await tester.pumpAndSettle();

    expect(find.text('Alpha'), findsNothing);
    expect(find.text('Charlie'), findsNothing);
    // The continue row isn't filtered.
    expect(find.text('Bravo'), findsNWidgets(2));
  });

  testWidgets('the sort picked is remembered', (tester) async {
    await pumpSection(tester, _FakeAudiobookService());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Recently listened'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Title'));
    await tester.pumpAndSettle();

    expect(PrefsService.instance.audiobooksSort, 'title');
    final alpha = tester.getTopLeft(find.text('Alpha'));
    final bravo = tester.getTopLeft(find.text('Bravo').last);
    expect(alpha.dx < bravo.dx || alpha.dy < bravo.dy, isTrue);
  });

  testWidgets('an empty library says where books come from', (tester) async {
    await pumpSection(tester, _FakeAudiobookService(empty: true));
    await tester.pumpAndSettle();

    expect(find.text('No audiobooks yet'), findsOneWidget);
  });

  testWidgets('the book page shows chapters, place and bookmarks', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final service = _FakeAudiobookService();
    final book = (await service.fetchBooks())[1];
    await tester.pumpWidget(
      wrapForTest(AudiobookView(book: book, service: service)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Narrated by Nina'), findsOneWidget);
    expect(find.text('Saga #2'), findsOneWidget);
    expect(find.text('2 h'), findsOneWidget);
    expect(find.text('1 h left'), findsOneWidget);
    expect(find.text('The Middle, at 20:00'), findsOneWidget);

    final button = tester.widget<FilledButton>(
      find.ancestor(
        of: find.text('Continue'),
        matching: find.byWidgetPredicate((w) => w is FilledButton),
      ),
    );
    expect(button.onPressed, isNull);

    expect(find.text('3 chapters'), findsOneWidget);
    expect(find.text('The Start'), findsOneWidget);
    expect(find.text('Chapter 3'), findsWidgets);
    final listened = tester.widget<Icon>(find.byIcon(Icons.check));
    expect(listened.semanticLabel, 'Listened');
    final here = tester.widget<Icon>(find.byIcon(Icons.play_circle_outline));
    expect(here.semanticLabel, 'Where you are');
    expect(
      find.ancestor(
        of: find.byIcon(Icons.check),
        matching: find.widgetWithText(ListTile, 'The Start'),
      ),
      findsOneWidget,
    );
    final middle = tester.widget<ListTile>(
      find.ancestor(
        of: find.text('The Middle'),
        matching: find.byType(ListTile),
      ),
    );
    expect(middle.selected, isTrue);

    expect(find.text('Bookmarks'), findsOneWidget);
    expect(find.text('Remember this'), findsOneWidget);
    // At 41:40 into the second file: the third chapter.
    expect(find.text('41:40'), findsOneWidget);
  });

  group('listening', () {
    const minute = Duration(minutes: 1);
    late FakeAudioEngine engine;
    late PlayerController player;

    setUp(() {
      engine = FakeAudioEngine()..loadedDuration = null;
      player = PlayerController(
        engine: engine,
        cache: MemoryCacheStore(),
        kinds: PlayableKinds([
          AudiobookKind(
            stream: (b, f) => (uri: Uri.parse('https://x/$b/$f'), headers: {}),
            // Where the server has the listener: 20 minutes into the second
            // file, after the first file's 40.
            startFrom: (item, saved) async =>
                bookStartPosition(item, fileIndex: 1, positionMs: 1200000),
          ),
        ]),
      );
    });

    tearDown(() => player.dispose());

    Future<void> pumpBook(WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final service = _FakeAudiobookService();
      final book = (await service.fetchBooks())[1];
      await tester.pumpWidget(
        PlayerScope(
          player: player,
          child: wrapForTest(AudiobookView(book: book, service: service)),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('Continue plays the book from where it was left', (
      tester,
    ) async {
      await pumpBook(tester);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      expect(player.current?.key, 'audiobook:2');
      expect(player.current?.files.map((f) => f.ref), ['2:0', '2:1']);
      expect(player.position.value, minute * 60);
      expect(engine.loads.single.index, 1);
      expect(engine.loads.single.start, minute * 20);
      expect(find.text('Pause'), findsOneWidget);

      await tester.tap(find.text('Pause'));
      await tester.pumpAndSettle();
      expect(player.isPlaying, isFalse);
      expect(find.text('Continue'), findsOneWidget);
    });

    testWidgets('a chapter tapped plays the book from its start', (
      tester,
    ) async {
      await pumpBook(tester);
      await tester.tap(find.text('The Middle'));
      await tester.pumpAndSettle();

      expect(player.current?.key, 'audiobook:2');
      expect(player.position.value, minute * 40);
      expect(player.chapterIndex, 1);
      expect(player.isPlaying, isTrue);
    });

    testWidgets('a chapter\'s menu queues that chapter alone', (tester) async {
      await pumpBook(tester);
      final row = find.widgetWithText(ListTile, 'The Middle');
      await tester.tap(
        find.descendant(of: row, matching: find.byTooltip('More')),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add to queue'));
      await tester.pumpAndSettle();

      final clip = player.queue.single;
      expect(clip.id, '2/1');
      expect(clip.title, 'The Middle');
      expect(clip.files.single.ref, '2:1');
      expect(clip.files.single.start, Duration.zero);
      expect(clip.files.single.end, minute * 40);
    });

    testWidgets('a book card\'s menu plays or queues the book', (tester) async {
      tester.view.physicalSize = const Size(800, 2400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final controller = AudiobooksController(service: _FakeAudiobookService());
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        PlayerScope(
          player: player,
          child: wrapForTest(
            AudiobooksSectionView(
              scrollController: ScrollController(),
              controller: controller,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // The continue row's card.
      await tester.longPress(find.text('Bravo').first);
      await tester.pumpAndSettle();
      expect(find.text('Play'), findsOneWidget);
      expect(find.text('Play next'), findsOneWidget);
      await tester.tap(find.text('Add to queue'));
      await tester.pumpAndSettle();
      expect(player.queue.single.key, 'audiobook:2');
      expect(player.isPlaying, isFalse);

      await tester.longPress(find.text('Bravo').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Play'));
      await tester.pumpAndSettle();
      expect(player.isPlaying, isTrue);
      expect(player.position.value, minute * 60);
    });
  });
}
