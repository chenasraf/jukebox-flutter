import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:jukebox/player/audiobook_kind.dart';
import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/podcast_kind.dart';
import 'package:jukebox/services/audiobook_service.dart';
import 'package:jukebox/views/audiobooks/audiobook_view.dart';
import 'package:jukebox/views/audiobooks/bookmark_widgets.dart';
import 'package:jukebox/views/player/chapter_list.dart';
import 'package:jukebox/views/player/now_playing_view.dart';
import 'package:jukebox/views/player/player_scope.dart';
import 'package:jukebox_core/models/audiobook.dart';
import 'package:jukebox_core/models/podcast.dart';

import '../helpers/fake_audio_engine.dart';
import '../helpers/test_app.dart';

const minute = Duration(minutes: 1);
const ms = 60000;

/// Book 9: two files, the first 30 minutes in chapters of 20 and 10, the
/// second one chapter of 35; the first chapter listened to.
const _details = AudiobookDetails(
  book: Audiobook(id: 9, title: 'The Book', author: 'Ann', duration: 3900),
  files: [
    AudiobookFile(index: 0, name: 'a.mp3'),
    AudiobookFile(index: 1, name: 'b.mp3'),
  ],
  chapters: [
    AudiobookChapter(
      position: 0,
      title: 'Opening',
      fileIndex: 0,
      startMs: 0,
      durationMs: 20 * ms,
    ),
    AudiobookChapter(
      position: 1,
      title: 'Middle',
      fileIndex: 0,
      startMs: 20 * ms,
      durationMs: 10 * ms,
    ),
    AudiobookChapter(
      position: 2,
      title: 'Ending',
      fileIndex: 1,
      startMs: 0,
      durationMs: 35 * ms,
    ),
  ],
  progress: AudiobookProgress(
    fileIndex: 0,
    positionMs: 5 * ms,
    bookPositionMs: 5 * ms,
    updated: 1,
  ),
  listened: {0},
);

/// Five minutes into the second file, in the last chapter.
const _twist = AudiobookBookmark(
  id: 5,
  fileIndex: 1,
  positionMs: 5 * ms,
  note: 'Twist',
);

/// Twenty-five minutes into the first file, in the middle chapter.
const _plain = AudiobookBookmark(id: 6, fileIndex: 0, positionMs: 25 * ms);

/// Book 9 and its bookmarks in memory; every change is noted and shown, as
/// the real service shows them before the server has them.
class _Books extends AudiobookService {
  _Books({List<AudiobookBookmark> bookmarks = const [_twist, _plain]})
    : bookmarks = sortBookmarks(bookmarks),
      super(cache: MemoryCacheStore());

  AudiobookDetails details = _details;
  List<AudiobookBookmark> bookmarks;
  final calls = <String>[];
  final _bookmarksChanged = StreamController<int>.broadcast();
  final _detailsChanged = StreamController<AudiobookDetails>.broadcast();

  @override
  Stream<int> get bookmarkUpdates => _bookmarksChanged.stream;
  @override
  Stream<AudiobookDetails> get updates => _detailsChanged.stream;

  @override
  List<Audiobook>? cachedBooks() => null;
  @override
  AudiobookDetails? cachedDetails(int bookId) => bookId == 9 ? details : null;
  @override
  List<AudiobookBookmark>? cachedBookmarks(int bookId) =>
      bookId == 9 ? bookmarks : null;
  @override
  Map<int, int> lastListened() => const {};
  @override
  String? coverUrl(Audiobook book) => null;
  @override
  Future<AudiobookDetails> fetchDetails(int bookId) async => details;
  @override
  Future<List<AudiobookBookmark>> fetchBookmarks(int bookId) async => bookmarks;

  void _setBookmarks(Iterable<AudiobookBookmark> list) {
    bookmarks = sortBookmarks(list);
    _bookmarksChanged.add(9);
  }

  @override
  AudiobookBookmark addBookmark(
    int bookId, {
    required int fileIndex,
    required int positionMs,
    String? note,
  }) {
    calls.add('add $bookId $fileIndex $positionMs "${note ?? ''}"');
    final b = AudiobookBookmark(
      id: -1,
      fileIndex: fileIndex,
      positionMs: positionMs,
    ).withNote(note);
    _setBookmarks([...bookmarks, b]);
    return b;
  }

  @override
  void editBookmarkNote(int bookId, AudiobookBookmark bookmark, String? note) {
    calls.add('edit ${bookmark.id} "$note"');
    _setBookmarks([
      for (final b in bookmarks) b.id == bookmark.id ? b.withNote(note) : b,
    ]);
  }

  @override
  void deleteBookmark(int bookId, AudiobookBookmark bookmark) {
    calls.add('delete ${bookmark.id}');
    _setBookmarks([
      for (final b in bookmarks)
        if (b.id != bookmark.id) b,
    ]);
  }

  @override
  AudiobookBookmark restoreBookmark(int bookId, AudiobookBookmark bookmark) {
    calls.add('restore ${bookmark.id}');
    _setBookmarks([...bookmarks, bookmark]);
    return bookmark;
  }

  @override
  void markListened(
    int bookId,
    int position, {
    required bool listened,
    bool upToHere = false,
  }) {
    calls.add('mark $position $listened $upToHere');
    details = details.withListenedMark(
      position,
      listened: listened,
      upToHere: upToHere,
      now: 2,
    );
    _detailsChanged.add(details);
  }
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Lets a toast run its course, so no timer outlives the test.
Future<void> outlastToasts(WidgetTester tester) async {
  await tester.pump(const Duration(seconds: 7));
  await tester.pump(const Duration(seconds: 1));
}

/// [what] in the row showing [text]: the last such row, since a bookmark's
/// row above the chapters shows its chapter's title too.
Finder _inTile(String text, Finder what) => find.descendant(
  of: find.ancestor(of: find.text(text), matching: find.byType(ListTile)).last,
  matching: what,
);

void main() {
  late FakeAudioEngine engine;
  late PlayerController player;
  late _Books books;

  setUp(() {
    engine = FakeAudioEngine()..loadedDuration = null;
    player = PlayerController(
      engine: engine,
      cache: MemoryCacheStore(),
      kinds: PlayableKinds([
        PodcastKind(
          stream: (e) => (uri: Uri.parse('https://x/${e.id}'), headers: {}),
        ),
        AudiobookKind(
          stream: (b, f) => (uri: Uri.parse('https://x/$b/$f'), headers: {}),
        ),
      ]),
      sleepFade: Duration.zero,
    );
    books = _Books();
  });

  tearDown(() => player.dispose());

  void tall(WidgetTester tester) {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  group('the book page', () {
    Future<void> pumpBook(WidgetTester tester, {bool withPlayer = true}) async {
      tall(tester);
      final page = wrapForTest(
        AudiobookView(book: _details.book, service: books),
      );
      await tester.pumpWidget(
        withPlayer ? PlayerScope(player: player, child: page) : page,
      );
      await settle(tester);
    }

    testWidgets('lists the bookmarks in book order, by chapter', (
      tester,
    ) async {
      await pumpBook(tester);
      final rows = tester
          .widgetList<BookmarkTile>(find.byType(BookmarkTile))
          .map((t) => t.bookmark.id);
      expect(rows, [6, 5]);
      expect(_inTile('Twist', find.text('Ending')), findsOneWidget);
      expect(_inTile('Twist', find.text('5:00')), findsOneWidget);
    });

    testWidgets('a bookmark tapped plays the book from its spot', (
      tester,
    ) async {
      await pumpBook(tester);
      await tester.tap(find.text('Twist'));
      await settle(tester);

      expect(player.current?.key, 'audiobook:9');
      expect(player.position.value, minute * 35);
      expect(player.isPlaying, isTrue);
      expect(engine.loads.last.index, 1);
      expect(engine.loads.last.start, minute * 5);
    });

    testWidgets('a bookmark\'s menu edits its note', (tester) async {
      await pumpBook(tester);
      await tester.tap(_inTile('Twist', find.byTooltip('More')));
      await settle(tester);
      await tester.tap(find.text('Edit note'));
      await settle(tester);

      final field = find.byType(TextField);
      expect(tester.widget<TextField>(field).controller?.text, 'Twist');
      await tester.enterText(field, 'Plot twist');
      await tester.tap(find.text('Save'));
      await settle(tester);

      expect(books.calls, ['edit 5 "Plot twist"']);
      expect(find.text('Plot twist'), findsOneWidget);
    });

    testWidgets('a bookmark deleted can be brought back', (tester) async {
      await pumpBook(tester);
      await tester.tap(_inTile('Twist', find.byTooltip('More')));
      await settle(tester);
      await tester.tap(find.text('Delete bookmark'));
      await settle(tester);

      expect(find.text('Twist'), findsNothing);
      expect(find.text('Bookmark deleted'), findsOneWidget);
      await tester.tap(find.text('Undo'));
      await settle(tester);

      expect(books.calls, ['delete 5', 'restore 5']);
      expect(find.text('Twist'), findsOneWidget);
      await outlastToasts(tester);
    });

    testWidgets('a chapter\'s menu marks it listened, up to it, or not', (
      tester,
    ) async {
      await pumpBook(tester);
      await tester.tap(_inTile('Middle', find.byTooltip('More')));
      await settle(tester);
      expect(find.text('Mark as listened'), findsOneWidget);
      expect(find.text('Mark as not listened'), findsNothing);
      await tester.tap(find.text('Mark as listened up to here'));
      await settle(tester);

      expect(books.calls, ['mark 1 true true']);
      expect(books.details.listened, {0, 1});
      // Marked listened, the chapter moved the place to its end.
      expect(find.text('Middle, at 10:00'), findsOneWidget);

      await tester.tap(_inTile('Opening', find.byTooltip('More')));
      await settle(tester);
      expect(find.text('Mark as listened'), findsNothing);
      await tester.tap(find.text('Mark as not listened'));
      await settle(tester);

      expect(books.calls.last, 'mark 0 false false');
      expect(_inTile('Opening', find.byIcon(Icons.check)), findsNothing);
    });

    testWidgets('marks chapters without a player, which queues nothing', (
      tester,
    ) async {
      await pumpBook(tester, withPlayer: false);
      await tester.tap(_inTile('Ending', find.byTooltip('More')));
      await settle(tester);
      expect(find.text('Add to queue'), findsNothing);
      await tester.tap(find.text('Mark as listened'));
      await settle(tester);
      expect(books.calls, ['mark 2 true false']);
    });
  });

  group('Now Playing', () {
    Widget host(Widget child) =>
        PlayerScope(player: player, child: wrapForTest(child));

    Future<void> open(WidgetTester tester) async {
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(host(NowPlayingView(books: books)));
      await tester.pump();
    }

    testWidgets('has a Bookmarks tab beside Chapters for a book', (
      tester,
    ) async {
      await player.playItem(bookPlayable(_details));
      await open(tester);
      final tabs = tester.widgetList<Tab>(find.byType(Tab)).map((t) => t.text);
      expect(tabs, ['Queue', 'Chapters', 'Bookmarks', 'Info']);

      await tester.tap(find.text('Bookmarks'));
      await settle(tester);
      expect(find.byType(BookmarkList), findsOneWidget);
      expect(find.text('Twist'), findsOneWidget);
    });

    testWidgets('bookmarks the spot playing, with a note or none', (
      tester,
    ) async {
      await player.playItem(bookPlayable(_details));
      await player.seek(minute * 35);
      await player.pause();
      await open(tester);

      await tester.tap(find.byTooltip('Bookmark this spot'));
      await settle(tester);
      await tester.tap(find.text('Add bookmark'));
      await settle(tester);
      expect(books.calls, ['add 9 1 300000 ""']);
      expect(find.text('Bookmark added'), findsOneWidget);

      await player.seek(minute * 25);
      await tester.tap(find.byTooltip('Bookmark this spot'));
      await settle(tester);
      await tester.enterText(find.byType(TextField), 'Halfway');
      await tester.tap(find.text('Add bookmark'));
      await settle(tester);
      expect(books.calls.last, 'add 9 0 1500000 "Halfway"');
      await outlastToasts(tester);
    });

    testWidgets('bookmarks a chapter playing on its own in its book', (
      tester,
    ) async {
      await player.playItem(chapterPlayable(_details, 1));
      await player.seek(minute * 4);
      await player.pause();
      await open(tester);

      await tester.tap(find.byTooltip('Bookmark this spot'));
      await settle(tester);
      await tester.tap(find.text('Cancel'));
      await settle(tester);
      expect(books.calls, isEmpty);

      await tester.tap(find.byTooltip('Bookmark this spot'));
      await settle(tester);
      await tester.tap(find.text('Add bookmark'));
      await settle(tester);
      expect(books.calls, ['add 9 0 1440000 ""']);
      await outlastToasts(tester);
    });

    testWidgets('an episode has no bookmarks', (tester) async {
      await player.playEpisode(
        const PodcastEpisode(id: 1, title: 'Episode', duration: 600),
      );
      await open(tester);
      expect(find.byTooltip('Bookmark this spot'), findsNothing);
      expect(find.text('Bookmarks'), findsNothing);
    });
  });

  group('the bookmark list', () {
    Future<void> show(WidgetTester tester) async {
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        PlayerScope(
          player: player,
          child: wrapForTest(BookmarkList(player: player, service: books)),
        ),
      );
      await tester.pump();
    }

    testWidgets('a tap plays the book from the bookmark', (tester) async {
      await player.playItem(bookPlayable(_details));
      await player.pause();
      await show(tester);

      await tester.tap(find.text('Twist'));
      await settle(tester);
      expect(player.position.value, minute * 35);
      expect(player.isPlaying, isTrue);
    });

    testWidgets('a chapter playing on its own gives way to its book', (
      tester,
    ) async {
      await player.playItem(chapterPlayable(_details, 1));
      await show(tester);

      await tester.tap(find.text('Twist'));
      await settle(tester);
      expect(player.current?.key, 'audiobook:9');
      expect(player.position.value, minute * 35);
    });

    testWidgets('follows changes, and says when there are none', (
      tester,
    ) async {
      await player.playItem(bookPlayable(_details));
      await show(tester);
      expect(find.byType(BookmarkTile), findsNWidgets(2));

      books.deleteBookmark(9, _twist);
      books.deleteBookmark(9, _plain);
      await settle(tester);
      expect(find.byType(BookmarkTile), findsNothing);
      expect(find.text('No bookmarks in this book.'), findsOneWidget);

      books.addBookmark(9, fileIndex: 0, positionMs: 1000, note: 'Fresh');
      await settle(tester);
      expect(find.text('Fresh'), findsOneWidget);
    });
  });

  group('the Chapters tab', () {
    testWidgets('each chapter\'s menu marks it', (tester) async {
      tester.view.physicalSize = const Size(400, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await player.playItem(bookPlayable(_details));
      await tester.pumpWidget(
        PlayerScope(
          player: player,
          child: wrapForTest(ChapterList(player: player, service: books)),
        ),
      );
      await tester.pump();

      await tester.tap(_inTile('Middle', find.byTooltip('More')));
      await settle(tester);
      await tester.tap(find.text('Mark as listened'));
      await settle(tester);
      expect(books.calls, ['mark 1 true false']);
      expect(_inTile('Middle', find.byIcon(Icons.check)), findsOneWidget);

      await tester.tap(_inTile('Ending', find.byTooltip('More')));
      await settle(tester);
      await tester.tap(find.text('Mark as listened up to here'));
      await settle(tester);
      expect(books.calls.last, 'mark 2 true true');

      await tester.tap(_inTile('Opening', find.byTooltip('More')));
      await settle(tester);
      await tester.tap(find.text('Mark as not listened'));
      await settle(tester);
      expect(books.calls.last, 'mark 0 false false');
      expect(_inTile('Opening', find.byIcon(Icons.check)), findsNothing);
    });
  });
}
