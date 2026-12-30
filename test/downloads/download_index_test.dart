import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:jukebox/downloads/download_files.dart';
import 'package:jukebox/downloads/download_index.dart';

import '../helpers/fake_downloads.dart';

DownloadEntry entry(
  int id, {
  int size = 100,
  DateTime? at,
  bool played = false,
}) => DownloadEntry(
  episodeId: id,
  fileName: '$id.mp3',
  size: size,
  downloadedAt: at ?? DateTime.utc(2026, 12, id),
  episode: downloadEpisode(id, played: played),
);

void main() {
  late Directory root;

  setUp(() => root = Directory.systemTemp.createTempSync('download_index'));
  tearDown(() => root.deleteSync(recursive: true));

  test('adds and removes entries, newest download first', () {
    final index = DownloadIndex(Directory('${root.path}/a'));
    index
      ..put(entry(1, at: DateTime.utc(2026, 12, 1)))
      ..put(entry(2, at: DateTime.utc(2026, 12, 5)));
    expect(index.entries.map((e) => e.episodeId), [2, 1]);
    expect(index.contains(1), isTrue);

    expect(index.remove(1)?.episodeId, 1);
    expect(index.contains(1), isFalse);
    expect(index.remove(1), isNull);
  });

  test('persists entries and pending episodes across loads', () async {
    final dir = Directory('${root.path}/a');
    final index = DownloadIndex(dir)
      ..put(entry(1, size: 2048))
      ..addPending(downloadEpisode(9));
    await index.flush();

    final reread = DownloadIndex(dir);
    await reread.load();
    final kept = reread[1]!;
    expect(kept.size, 2048);
    expect(kept.fileName, '1.mp3');
    expect(kept.episode.title, 'Episode 1');
    expect(kept.episode.guid, 'guid-1');
    expect(kept.downloadedAt, DateTime.utc(2026, 12, 1));
    expect(reread.pending.single.id, 9);
  });

  test('finishing a pending episode takes it off the pending list', () {
    final index = DownloadIndex(Directory('${root.path}/a'))
      ..addPending(downloadEpisode(3));
    index.put(entry(3));
    expect(index.pending, isEmpty);
    expect(index.contains(3), isTrue);
  });

  test('each account keeps an index of its own', () async {
    final ada = DownloadIndex(
      Directory('${root.path}/${accountFolderName('ada@https://one.example')}'),
    )..put(entry(1));
    final bob = DownloadIndex(
      Directory('${root.path}/${accountFolderName('bob@https://one.example')}'),
    )..put(entry(2));
    await Future.wait([ada.flush(), bob.flush()]);

    final adaAgain = DownloadIndex(ada.directory);
    final bobAgain = DownloadIndex(bob.directory);
    await Future.wait([adaAgain.load(), bobAgain.load()]);
    expect(adaAgain.entries.map((e) => e.episodeId), [1]);
    expect(bobAgain.entries.map((e) => e.episodeId), [2]);
  });

  test('account folders are safe names, apart for similar keys', () {
    final a = accountFolderName('ada@https://cloud.example/nc');
    final b = accountFolderName('ada@https:__cloud.example_nc');
    expect(a, isNot(contains('/')));
    expect(a, isNot(contains(':')));
    expect(a, isNot(b));
    expect(accountFolderName('ada@https://cloud.example/nc'), a);
  });

  test('totals the bytes on disk', () {
    final index = DownloadIndex(Directory('${root.path}/a'))
      ..put(entry(1, size: 1000))
      ..put(entry(2, size: 2500));
    expect(index.totalBytes, 3500);
  });

  test('takes fresher copies of downloaded episodes only', () {
    final index = DownloadIndex(Directory('${root.path}/a'))..put(entry(1));
    final changed = index.updateEpisodes([
      downloadEpisode(1, played: true),
      downloadEpisode(2, played: true),
    ]);
    expect(changed, isTrue);
    expect(index[1]!.episode.played, isTrue);
    expect(index.contains(2), isFalse);
  });

  test('persists books with their snapshot and each file\'s state', () async {
    final dir = Directory('${root.path}/a');
    final details = downloadBookDetails(4, files: 2, progressMs: 120000);
    final index = DownloadIndex(dir)
      ..put(entry(1, size: 100))
      ..putBook(
        BookDownload.requested(
          details,
          at: DateTime.utc(2026, 12, 30),
          coverUrl: 'https://cloud.example/books/4/cover',
        ).withFile(0, 'book-4-0.mp3', 700),
      );
    expect(index.totalBytes, 800);
    await index.flush();

    final reread = DownloadIndex(dir);
    await reread.load();
    final book = reread.book(4)!;
    expect(book.complete, isFalse);
    expect(book.missing, [1]);
    expect(book.files[0]!.fileName, 'book-4-0.mp3');
    expect(book.size, 700);
    expect(book.requestedAt, DateTime.utc(2026, 12, 30));
    expect(book.coverUrl, 'https://cloud.example/books/4/cover');
    expect(book.book.progressMs, 120000);
    expect(book.details.chapters.map((c) => c.title), [
      'Chapter 1',
      'Chapter 2',
    ]);
    expect(reread.totalBytes, 800);

    reread.removeBook(4);
    await reread.flush();
    final again = DownloadIndex(dir);
    await again.load();
    expect(again.books, isEmpty);
    expect(again.entries.single.episodeId, 1);
  });

  test('an unreadable index reads as empty', () async {
    final dir = Directory('${root.path}/a')..createSync();
    File('${dir.path}/index.json').writeAsStringSync('{not json');
    final index = DownloadIndex(dir);
    await index.load();
    expect(index.entries, isEmpty);
  });
}
