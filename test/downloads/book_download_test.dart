import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:jukebox/downloads/download_manager.dart';
import 'package:jukebox/downloads/download_transport.dart';
import 'package:jukebox/downloads/stream_links.dart';
import 'package:jukebox_core/models/audiobook.dart';

import '../helpers/fake_downloads.dart';

void main() {
  late Directory root;
  late FakeTransport transport;
  final built = <DownloadManager>[];

  setUp(() {
    root = Directory.systemTemp.createTempSync('book_download');
    transport = FakeTransport();
  });
  tearDown(() async {
    for (final manager in built) {
      await pumpEventQueue();
      await manager.flush();
      manager.dispose();
    }
    built.clear();
    root.deleteSync(recursive: true);
  });

  Future<DownloadManager> loaded({
    FakeGate? gate,
    String? Function()? account,
    CoverFetcher? fetchCover,
    BookLinkSigner? signBookLink,
    FakeTransport? fallback,
  }) async {
    final manager = buildDownloads(
      root: root,
      transport: transport,
      gate: gate,
      account: account,
      fetchCover: fetchCover,
      signBookLink: signBookLink,
      fallback: fallback,
      now: () => DateTime.utc(2026, 12, 30),
    );
    built.add(manager);
    await manager.load();
    return manager;
  }

  Future<void> waitFor(bool Function() done) async {
    for (var i = 0; i < 200 && !done(); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    expect(done(), isTrue);
  }

  DownloadJob jobFor(int book, int file, {FakeTransport? on}) =>
      (on ?? transport).started.lastWhere(
        (j) => j.id.endsWith('-book-$book-$file'),
      );

  bool fileDone(DownloadManager manager, int book, int file) =>
      manager.book(book)?.files[file]?.done ?? false;

  Future<void> finishFile(
    DownloadManager manager,
    int book,
    int file, {
    int size = 100,
    FakeTransport? on,
  }) async {
    (on ?? transport).finish(
      jobFor(book, file, on: on),
      List.filled(size, 1),
      contentType: 'audio/mpeg',
    );
    await waitFor(() => fileDone(manager, book, file));
  }

  test('a book comes down whole, its progress across all its files', () async {
    final manager = await loaded();
    await manager.downloadBook(downloadBookDetails(4));

    // The app's own client takes two files at a time.
    expect(transport.started.map((j) => j.id), [
      endsWith('-book-4-0'),
      endsWith('-book-4-1'),
    ]);
    final first = transport.started.first;
    expect(first.uri.toString(), 'https://cloud.example/books/4/0');
    expect(first.headers['Authorization'], 'Basic abc');
    expect(first.displayName, 'The Book · 1/3');
    expect(manager.bookStatusOf(4).active, isTrue);
    expect(manager.bookStatusOf(4).fraction, 0);

    // Sizes unknown: by files, each as far as it got.
    transport.progress(first, 50, 100);
    expect(manager.bookStatusOf(4).phase, DownloadPhase.downloading);
    expect(manager.bookStatusOf(4).fraction, closeTo(0.5 / 3, 1e-9));
    expect(manager.bookStatusOf(4).files[0]?.fraction, 0.5);

    await finishFile(manager, 4, 0);
    await waitFor(() => transport.started.length == 3);
    expect(transport.started.last.id, endsWith('-book-4-2'));

    // Every size known: by bytes.
    transport.progress(jobFor(4, 1), 100, 300);
    transport.progress(jobFor(4, 2), 0, 200);
    expect(manager.bookStatusOf(4).fraction, closeTo(200 / 600, 1e-9));
    expect(manager.isBookDownloaded(4), isFalse);
    expect(manager.pendingBooks.single.bookId, 4);

    await finishFile(manager, 4, 1, size: 300);
    await finishFile(manager, 4, 2, size: 200);

    expect(manager.isBookDownloaded(4), isTrue);
    expect(manager.bookStatusOf(4).downloaded, isTrue);
    expect(manager.bookStatusOf(4).fraction, 1);
    expect(manager.books.single.downloadedAt, DateTime.utc(2026, 12, 30));
    expect(manager.pendingBooks, isEmpty);
    final file = manager.bookFile(4, 1)!;
    expect(file.path, endsWith('/book-4-1.mp3'));
    expect(file.lengthSync(), 300);
    expect(manager.totalBytes, 600);
  });

  test(
    'a failed file is tried again on its own once the rest are down',
    () async {
      final manager = await loaded();
      await manager.downloadBook(downloadBookDetails(4));
      transport.fail(jobFor(4, 0), statusCode: 404);
      await waitFor(() => transport.started.length == 3);

      expect(manager.bookStatusOf(4).failedCount, 1);
      // The other files are still coming.
      expect(manager.bookStatusOf(4).active, isTrue);

      await finishFile(manager, 4, 1);
      await finishFile(manager, 4, 2);
      final status = manager.bookStatusOf(4);
      expect(status.failed, isTrue);
      expect(status.downloaded, isFalse);
      expect(status.phase, DownloadPhase.failed);

      manager.retryBook(4);
      await waitFor(() => transport.started.length == 4);
      expect(transport.started.last.id, endsWith('-book-4-0'));
      expect(manager.bookStatusOf(4).failed, isFalse);
      await finishFile(manager, 4, 0);
      expect(manager.isBookDownloaded(4), isTrue);
    },
  );

  test('losing Wi-Fi pauses its files, keeping what came down, and they '
      'carry on once it is back', () async {
    final gate = FakeGate();
    final manager = await loaded(gate: gate);
    await manager.downloadBook(downloadBookDetails(4, files: 2));
    transport.progress(jobFor(4, 0), 50, 100);

    gate.set(false);
    await pumpEventQueue();
    expect(transport.canceled, [
      (id: jobFor(4, 0).id, keepPartial: true),
      (id: jobFor(4, 1).id, keepPartial: true),
    ]);
    expect(manager.bookStatusOf(4).phase, DownloadPhase.waitingForWifi);

    gate.set(true);
    await waitFor(() => transport.started.length == 4);
    expect(transport.started.skip(2).map((j) => j.id), [
      endsWith('-book-4-0'),
      endsWith('-book-4-1'),
    ]);
  });

  test('a book off Wi-Fi waits, and starts once Wi-Fi is back', () async {
    final gate = FakeGate(wifi: false);
    final manager = await loaded(gate: gate);
    await manager.downloadBook(downloadBookDetails(4, files: 2));
    await pumpEventQueue();
    expect(transport.started, isEmpty);
    expect(manager.bookStatusOf(4).phase, DownloadPhase.waitingForWifi);

    gate.set(true);
    await waitFor(() => transport.started.length == 2);
  });

  test('the next load picks up only the files not yet down', () async {
    final first = await loaded();
    await first.downloadBook(downloadBookDetails(4));
    await finishFile(first, 4, 0);
    await first.flush();
    transport.started.clear();

    final second = await loaded();
    await second.resumed;
    await waitFor(() => transport.started.length == 2);
    expect(transport.started.map((j) => j.id), [
      endsWith('-book-4-1'),
      endsWith('-book-4-2'),
    ]);
    expect(second.book(4)!.doneCount, 1);
    expect(second.bookFile(4, 0), isNotNull);
  });

  test('a file the transport still carries is followed, and one finished '
      'while the app was away is kept', () async {
    final first = await loaded();
    await first.downloadBook(downloadBookDetails(4, files: 2));
    await first.flush();
    final carried = jobFor(4, 0);
    jobFor(4, 1).target.writeAsBytesSync(List.filled(40, 1));
    transport
      ..carried = {carried.id}
      ..started.clear();

    final second = await loaded();
    await second.resumed;
    await waitFor(() => fileDone(second, 4, 1));
    expect(transport.started, isEmpty);
    expect(second.bookStatusOf(4).files[0]?.phase, DownloadPhase.queued);
  });

  group('given to the platform\'s downloader', () {
    late FakeTransport inApp;

    setUp(() {
      transport = FakeTransport(waitsForWifi: true, persistsJobs: true);
      inApp = FakeTransport();
    });

    SignedLink link(String name) => SignedLink(
      Uri.parse(
        'https://cloud.example/ocs/v2.php/apps/jukebox/api/stream-links/$name',
      ),
      DateTime.utc(2026, 12, 30, 18),
    );

    test('every file gets a fresh signed link of its own and no sign-in, all '
        'at once', () async {
      final asked = <String>[];
      final manager = await loaded(
        fallback: inApp,
        signBookLink: (book, file) async {
          asked.add('$book:$file');
          return link('t${asked.length}');
        },
      );
      await manager.downloadBook(downloadBookDetails(4));
      await waitFor(() => transport.started.length == 3);

      expect(asked, ['4:0', '4:1', '4:2']);
      for (var i = 0; i < 3; i++) {
        final job = jobFor(4, i);
        expect(job.uri, link('t${i + 1}').uri);
        expect(job.headers, isEmpty);
      }
      expect(inApp.started, isEmpty);
    });

    test('an expired link is swapped for a fresh one for that file', () async {
      var n = 0;
      final manager = await loaded(
        fallback: inApp,
        signBookLink: (book, file) async => link('t${++n}'),
      );
      await manager.downloadBook(downloadBookDetails(4, files: 2));
      await waitFor(() => transport.started.length == 2);
      transport.fail(jobFor(4, 1), statusCode: 401);
      await waitFor(() => transport.started.length == 3);

      expect(transport.started.last.id, endsWith('-book-4-1'));
      expect(transport.started.last.uri, link('t3').uri);
      expect(transport.started.last.headers, isEmpty);
      expect(manager.bookStatusOf(4).failedCount, 0);
    });

    test(
      'a server without signed links downloads the book in the app',
      () async {
        final manager = await loaded(
          fallback: inApp,
          signBookLink: (book, file) async =>
              throw const StreamLinksUnavailable(404),
        );
        await manager.downloadBook(downloadBookDetails(4, files: 2));
        await waitFor(() => inApp.started.length == 2);
        expect(transport.started, isEmpty);
        expect(inApp.started.first.headers['Authorization'], 'Basic abc');
      },
    );
  });

  test('removing a book stops its files and deletes what came down', () async {
    final manager = await loaded();
    await manager.downloadBook(downloadBookDetails(4));
    await finishFile(manager, 4, 0);
    await waitFor(() => transport.started.length == 3);
    final kept = manager.bookFile(4, 0)!;
    transport.progress(jobFor(4, 1), 10, 100);

    await manager.removeBook(4);
    await pumpEventQueue();

    expect(
      transport.canceled.map((c) => c.id),
      containsAll([jobFor(4, 1).id, jobFor(4, 2).id]),
    );
    expect(kept.existsSync(), isFalse);
    expect(manager.book(4), isNull);
    expect(manager.pendingBooks, isEmpty);
    expect(manager.bookStatusOf(4).record, isNull);
    expect(manager.totalBytes, 0);
    expect(transport.started, hasLength(3));
  });

  test('a book still queued for its turn never starts once removed', () async {
    final manager = await loaded();
    await manager.downloadBook(downloadBookDetails(4, files: 4));
    expect(transport.started, hasLength(2));
    await manager.removeBook(4);
    await pumpEventQueue();
    expect(transport.started, hasLength(2));
  });

  test('books belong to the account signed in, kept in its index', () async {
    var account = 'ada@https://cloud.example';
    final manager = await loaded(account: () => account);
    await manager.downloadBook(downloadBookDetails(4, files: 1));
    await finishFile(manager, 4, 0);
    await manager.flush();

    account = 'bob@https://cloud.example';
    await manager.load();
    expect(manager.books, isEmpty);
    expect(manager.bookFile(4, 0), isNull);

    account = 'ada@https://cloud.example';
    await manager.load();
    final book = manager.books.single;
    expect(book.bookId, 4);
    expect(book.details.chapters.single.title, 'Chapter 1');
    expect(manager.bookFile(4, 0), isNotNull);
  });

  test('signing out deletes the account\'s books', () async {
    final manager = await loaded();
    await manager.downloadBook(downloadBookDetails(4, files: 1));
    await finishFile(manager, 4, 0);
    final folder = manager.bookFile(4, 0)!.parent;
    await manager.downloadBook(downloadBookDetails(5, files: 2));

    await manager.clearAccount();
    expect(folder.existsSync(), isFalse);
    expect(manager.books, isEmpty);
    expect(manager.pendingBooks, isEmpty);
    expect(manager.bookStatusOf(5).record, isNull);
  });

  test('keeps the cover with the book, so it shows offline', () async {
    const cover = 'https://cloud.example/books/4/cover';
    final asked = <String>[];
    final manager = await loaded(
      fetchCover: (url) async {
        asked.add(url);
        return [9, 9];
      },
    );
    await manager.downloadBook(
      downloadBookDetails(4, files: 1),
      coverUrl: cover,
    );
    await finishFile(manager, 4, 0);
    await waitFor(() => manager.coverFile(cover) != null);

    expect(asked, [cover]);
    expect(manager.bookCoverFile(4)!.readAsBytesSync(), [9, 9]);
    final file = manager.coverFile(cover)!;
    await manager.removeBook(4);
    expect(file.existsSync(), isFalse);
  });

  test('deleting played and finished takes finished books too', () async {
    final manager = await loaded();
    await manager.downloadBook(
      downloadBookDetails(4, files: 1, progressMs: 600000),
    );
    await finishFile(manager, 4, 0);
    await manager.downloadBook(downloadBookDetails(5, files: 1));
    await finishFile(manager, 5, 0);

    expect(manager.playedCount, 1);
    expect(await manager.removePlayed(), 1);
    expect(manager.books.map((b) => b.bookId), [5]);
  });

  test('a fresher copy of the book moves its place, not its files', () async {
    final manager = await loaded();
    await manager.downloadBook(downloadBookDetails(4, files: 2));
    final fresher = AudiobookDetails(
      book: downloadBookDetails(4).book.copyWith(progressMs: 700000),
      files: const [AudiobookFile(index: 0, name: 'all.mp3')],
      progress: const AudiobookProgress(
        fileIndex: 1,
        positionMs: 100000,
        bookPositionMs: 700000,
        updated: 1767000000,
      ),
      listened: const {0},
    );
    manager.refreshBook(fresher);

    final kept = manager.book(4)!.details;
    expect(kept.files.map((f) => f.name), ['part0.mp3', 'part1.mp3']);
    expect(kept.chapters, hasLength(2));
    expect(kept.book.progressMs, 700000);
    expect(kept.progress?.fileIndex, 1);
    expect(kept.listened, {0});
  });
}
