import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:jukebox/downloads/download_manager.dart';
import 'package:jukebox/downloads/download_transport.dart';
import 'package:jukebox/services/audiobook_service.dart';
import 'package:jukebox/views/audiobooks/audiobook_view.dart';
import 'package:jukebox/views/audiobooks/audiobooks_controller.dart';
import 'package:jukebox/views/audiobooks/audiobooks_section_view.dart';
import 'package:jukebox/views/downloads/book_download_widgets.dart';
import 'package:jukebox/views/downloads/downloads_view.dart';
import 'package:jukebox_core/models/audiobook.dart';

import '../helpers/fake_downloads.dart';
import '../helpers/test_app.dart';

/// Answers from [details] without the network or the disk, or fails every
/// read when [offline].
class _FakeBooks extends AudiobookService {
  final List<AudiobookDetails> details;
  final bool offline;

  _FakeBooks({this.details = const [], this.offline = false});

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
  Future<List<Audiobook>> fetchBooks() async {
    if (offline) throw const SocketException('offline');
    return [for (final d in details) d.book];
  }

  @override
  Future<AudiobookDetails> fetchDetails(int bookId) async {
    if (offline) throw const SocketException('offline');
    return details.firstWhere((d) => d.book.id == bookId);
  }

  @override
  Future<List<AudiobookBookmark>> fetchBookmarks(int bookId) async {
    if (offline) throw const SocketException('offline');
    return const [];
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const secureStorage = MethodChannel(
    'plugins.it_nomads.com/flutter_secure_storage',
  );

  late Directory root;
  late FakeTransport transport;
  late DownloadManager downloads;

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorage, (call) async => null);
  });

  setUp(() {
    root = Directory.systemTemp.createTempSync('book_downloads_view');
    transport = FakeTransport();
    downloads = buildDownloads(root: root, transport: transport);
    DownloadManager.install(downloads);
  });

  tearDown(() {
    downloads.dispose();
    root.deleteSync(recursive: true);
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 20; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
    }
  }

  DownloadJob jobFor(int book, int file) =>
      transport.started.lastWhere((j) => j.id.endsWith('-book-$book-$file'));

  Future<void> waitFor(bool Function() done) async {
    for (var i = 0; i < 200 && !done(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  }

  /// Downloads every file of [details]' book, [size] bytes each.
  Future<void> downloadWhole(
    WidgetTester tester,
    AudiobookDetails details, {
    int size = 1024,
  }) => tester.runAsync(() async {
    await downloads.downloadBook(details);
    final id = details.book.id;
    for (final i in details.fileIndexes) {
      await waitFor(
        () => transport.started.any((j) => j.id.endsWith('-book-$id-$i')),
      );
      transport.finish(jobFor(id, i), List.filled(size, 0));
      await waitFor(() => downloads.book(id)?.files[i]?.done ?? false);
    }
  });

  testWidgets('Downloads lists books whole and on their way, each file '
      'coming down, and counts them in the room taken', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(downloads.load);
    await downloadWhole(
      tester,
      downloadBookDetails(4, files: 2, title: 'Whole Book'),
      size: 1536 * 1024,
    );
    await tester.runAsync(
      () =>
          downloads.downloadBook(downloadBookDetails(5, title: 'Coming Book')),
    );
    transport.progress(jobFor(5, 0), 30, 100);
    transport.progress(jobFor(5, 1), 50, 100);

    await tester.pumpWidget(wrapForTest(const DownloadsView()));
    await tester.pump();

    expect(find.text('3.0 MB used on this device'), findsOneWidget);
    expect(find.text('Downloading'), findsOneWidget);
    expect(find.text('On this device'), findsOneWidget);

    expect(find.text('Whole Book'), findsOneWidget);
    expect(find.text('3.0 MB'), findsOneWidget);

    expect(find.text('Coming Book'), findsOneWidget);
    // The third file's size isn't known yet: by files, 30 + 50 + 0 of 300.
    expect(find.text('26% · 0 of 3 files'), findsOneWidget);
    expect(find.text('part0.mp3'), findsOneWidget);
    expect(find.text('30%'), findsOneWidget);
    expect(find.text('part1.mp3'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
    expect(find.text('An Author'), findsNWidgets(2));
    await settle(tester);
  });

  testWidgets('deleting a book asks first, then frees its room', (
    tester,
  ) async {
    await tester.runAsync(downloads.load);
    await downloadWhole(tester, downloadBookDetails(4, files: 1));

    await tester.pumpWidget(wrapForTest(const DownloadsView()));
    await tester.pump();
    await tester.tap(find.byTooltip('Remove download'));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'The book stays on your server, and you can download it again.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.runAsync(() => waitFor(() => downloads.isEmpty));
    await tester.pumpAndSettle();
    expect(downloads.books, isEmpty);
    expect(find.text('No downloads'), findsOneWidget);
    await settle(tester);
    // The toast's time on screen.
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('a book card\'s badge fills while the book comes down, then '
      'ticks', (tester) async {
    await tester.runAsync(downloads.load);
    await tester.pumpWidget(
      wrapForTest(const BookCoverDownloadBadge(bookId: 4)),
    );
    expect(find.byType(CircularProgressIndicator), findsNothing);

    await tester.runAsync(
      () => downloads.downloadBook(downloadBookDetails(4, files: 2)),
    );
    transport.progress(jobFor(4, 0), 50, 100);
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await downloadWhole(tester, downloadBookDetails(4, files: 2));
    await tester.pump();
    expect(find.byIcon(Icons.download_done_rounded), findsOneWidget);
    await settle(tester);
  });

  testWidgets('the book page downloads the book next to Play, with progress '
      'and a way to stop it', (tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.runAsync(downloads.load);
    final details = downloadBookDetails(4);
    final service = _FakeBooks(details: [details]);
    await tester.pumpWidget(
      wrapForTest(AudiobookView(book: details.book, service: service)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Download'));
    await tester.pump();
    await tester.runAsync(() => waitFor(() => transport.started.length == 2));
    transport.progress(jobFor(4, 0), 100, 100);
    transport.progress(jobFor(4, 1), 50, 100);
    await tester.pump();
    expect(downloads.pendingBooks.single.bookId, 4);
    expect(find.text('Cancel download · 50%'), findsOneWidget);

    await tester.tap(find.text('Cancel download · 50%'));
    await tester.runAsync(() => waitFor(() => downloads.book(4) == null));
    await tester.pump();
    expect(find.text('Download'), findsOneWidget);
    await settle(tester);
    // The toast's time on screen.
    await tester.pump(const Duration(seconds: 5));
  });

  group('offline', () {
    Future<void> pumpSection(
      WidgetTester tester,
      List<Audiobook> downloaded,
    ) async {
      tester.view.physicalSize = const Size(800, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final controller = AudiobooksController(
        service: _FakeBooks(offline: true),
        downloaded: () => downloaded,
      );
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        wrapForTest(
          AudiobooksSectionView(
            scrollController: ScrollController(),
            controller: controller,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('with nothing cached the section shows the downloaded books', (
      tester,
    ) async {
      await pumpSection(tester, [
        downloadBookDetails(4, title: 'Kept Book').book,
        downloadBookDetails(5, title: 'Another Kept').book,
      ]);
      expect(find.text('Your downloads'), findsOneWidget);
      expect(find.text('Kept Book'), findsOneWidget);
      expect(find.text('Another Kept'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets('with nothing downloaded either it says so', (tester) async {
      await pumpSection(tester, const []);
      expect(find.text('Your downloads'), findsNothing);
      expect(find.byIcon(Icons.cloud_off_outlined), findsOneWidget);
    });
  });
}
