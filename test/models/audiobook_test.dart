import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:jukebox/utils/audiobook_format.dart';
import 'package:jukebox_core/models/audiobook.dart';

Audiobook _book(
  int id,
  String title, {
  String? author,
  String? series,
  String? seriesIndex,
  int duration = 3600,
  int? progressMs,
}) => Audiobook(
  id: id,
  title: title,
  author: author,
  series: series,
  seriesIndex: seriesIndex,
  duration: duration,
  progressMs: progressMs,
);

/// `GET /audiobooks/7`: two files, the second holding two chapters.
const _detailsJson = '''
{"book": {"id": 7, "title": "The Long Road", "author": "Ann Author",
  "narrator": "Ned Narrator", "series": "Roads", "seriesIndex": "2",
  "duration": 5400, "hasCover": true, "progressMs": 2400000,
  "folderPath": "/ada/files/Audiobooks/The Long Road"},
 "files": [{"index": 0, "name": "part1.mp3"}, {"index": 1, "name": "part2.m4b"}],
 "chapters": [
  {"position": 0, "title": "Opening", "fileIndex": 0, "startMs": 0, "durationMs": 1800000},
  {"position": 1, "title": null, "fileIndex": 1, "startMs": 0, "durationMs": 1800000},
  {"position": 2, "title": "Ending", "fileIndex": 1, "startMs": 1800000, "durationMs": 1800000}
 ],
 "progress": {"fileIndex": 1, "positionMs": 600000, "bookPositionMs": 2400000, "updated": 1767000000},
 "listened": [0]}
''';

AudiobookDetails _details([String json = _detailsJson]) =>
    AudiobookDetails.fromJson(jsonDecode(json) as Map<String, dynamic>);

void main() {
  group('parsing', () {
    test('reads a book from the list', () {
      final book = Audiobook.fromJson({
        'id': 3,
        'title': 'Dune',
        'author': 'Frank Herbert',
        'narrator': null,
        'series': 'Dune',
        'seriesIndex': '1',
        'duration': 7200,
        'hasCover': false,
        'progressMs': 1800000,
        'folderPath': '/ada/files/Books/Dune',
      });
      expect(book.id, 3);
      expect(book.narrator, isNull);
      expect(book.durationMs, 7200000);
      expect(book.inProgress, isTrue);
      expect(book.progress, 0.25);
      expect(book.remainingMs, 5400000);
      expect(Audiobook.fromJson(book.toJson()).seriesIndex, '1');
    });

    test('reads when a book was last listened to and added', () {
      final book = Audiobook.fromJson({
        'id': 1,
        'title': 'A',
        'progressUpdated': 1767000000,
        'added': 1700000000,
      });
      expect(book.progressUpdated, 1767000000);
      expect(book.added, 1700000000);
      final again = Audiobook.fromJson(book.toJson());
      expect(again.progressUpdated, 1767000000);
      expect(again.added, 1700000000);
      expect(book.copyWith(progressMs: 5).added, 1700000000);

      final unknown = Audiobook.fromJson({
        'id': 2,
        'title': 'B',
        'progressUpdated': null,
        'added': null,
      });
      expect(unknown.progressUpdated, isNull);
      expect(unknown.added, isNull);

      final older = Audiobook.fromJson({'id': 3, 'title': 'C'});
      expect(older.progressUpdated, isNull);
      expect(older.added, isNull);
    });

    test('a book read afresh keeps when the list says it arrived', () {
      const listed = Audiobook(id: 1, title: 'A', added: 100);
      const fresh = Audiobook(id: 1, title: 'A', progressMs: 5);
      expect(withListedArrival(fresh, listed).added, 100);
      expect(withListedArrival(fresh, listed).progressMs, 5);
      const told = Audiobook(id: 1, title: 'A', added: 200);
      expect(withListedArrival(told, listed).added, 200);
    });

    test('reads a book with its chapters, progress and listened marks', () {
      final details = _details();
      expect(details.book.narrator, 'Ned Narrator');
      expect(details.files.map((f) => f.name), ['part1.mp3', 'part2.m4b']);
      expect(details.chapters, hasLength(3));
      expect(details.chapters[1].title, isNull);
      expect(details.chapters[2].startMs, 1800000);
      expect(details.progress?.updated, 1767000000);
      expect(details.isListened(details.chapters[0]), isTrue);
      expect(details.isListened(details.chapters[1]), isFalse);

      final again = AudiobookDetails.fromJson(details.toJson());
      expect(again.chapters.last.title, 'Ending');
      expect(again.listened, {0});
      expect(again.progress?.positionMs, 600000);
    });

    test('reads a book never started', () {
      final details = _details(
        '{"book": {"id": 1, "title": "New", "duration": 60, '
        '"progressMs": null}, "files": [], "chapters": [], '
        '"progress": null, "listened": []}',
      );
      expect(details.progress, isNull);
      expect(details.listeningState, isA<BookNotStarted>());
      expect(details.book.progress, isNull);
    });

    test('reads bookmarks', () {
      final b = AudiobookBookmark.fromJson({
        'id': 5,
        'fileIndex': 1,
        'positionMs': 1900000,
        'note': 'Great line',
        'created': 1767000000,
      });
      expect(b.fileIndex, 1);
      expect(b.note, 'Great line');
      expect(AudiobookBookmark.fromJson(b.toJson()).positionMs, 1900000);
      expect(
        AudiobookBookmark.fromJson({
          'id': 6,
          'fileIndex': 0,
          'positionMs': 0,
          'note': null,
          'created': 0,
        }).note,
        isNull,
      );
    });
  });

  group('listening state', () {
    test('finds the chapter the saved place is in', () {
      final state = _details().listeningState as BookStarted;
      // File 1 at 10 min: the second chapter, which starts that file.
      expect(state.chapterIndex, 1);
      expect(state.chapterOffsetMs, 600000);
    });

    test('a place past a chapter start in the same file moves on to it', () {
      final details = _details();
      expect(details.chapterIndexAt(1, 1800000), 2);
      expect(details.chapterIndexAt(1, 2000000), 2);
      expect(details.chapterIndexAt(0, 5), 0);
      expect(details.chapterIndexAt(4, 0), isNull);
    });

    test('within 30 seconds of the end is finished', () {
      final json = _detailsJson.replaceFirst(
        '"bookPositionMs": 2400000',
        '"bookPositionMs": 5380000',
      );
      expect(_details(json).listeningState, isA<BookFinished>());
    });

    test('a book in progress, finished and not started', () {
      expect(_book(1, 'A', progressMs: 10).inProgress, isTrue);
      expect(_book(1, 'A', progressMs: 3590000).finished, isTrue);
      expect(_book(1, 'A', progressMs: 3590000).inProgress, isFalse);
      expect(_book(1, 'A', progressMs: 0).inProgress, isFalse);
      expect(_book(1, 'A').inProgress, isFalse);
    });
  });

  group('time left', () {
    test('says how long is left of a book in progress', () {
      expect(
        formatBookTimeLeft(_book(1, 'A', progressMs: 600000)),
        '50 min left',
      );
      expect(
        formatBookTimeLeft(_book(1, 'A', duration: 36000, progressMs: 1)),
        '10 h left',
      );
    });

    test('says nothing for a book not started or finished', () {
      expect(formatBookTimeLeft(_book(1, 'A')), isNull);
      expect(formatBookTimeLeft(_book(1, 'A', progressMs: 3600000)), isNull);
    });

    test('clock times', () {
      expect(formatClock(0), '0:00');
      expect(formatClock(245000), '4:05');
      expect(formatClock(3729000), '1:02:09');
    });
  });

  group('continue row', () {
    final books = [
      _book(1, 'Not started'),
      _book(2, 'Older', progressMs: 100),
      _book(3, 'Finished', progressMs: 3600000),
      _book(4, 'Newer', progressMs: 200),
      _book(5, 'Unknown time', progressMs: 300),
    ];

    test('holds the books in progress, most recently listened first', () {
      final picked = selectContinueBooks(
        books,
        lastListened: {2: 100, 4: 200, 3: 999},
      );
      expect(picked.map((b) => b.id), [4, 2, 5]);
    });

    test('keeps the order it was given without listening times', () {
      expect(selectContinueBooks(books).map((b) => b.id), [2, 4, 5]);
    });
  });

  group('sorting', () {
    final books = [
      _book(1, 'banana', author: 'Zed', progressMs: 5),
      _book(2, 'Apple', author: 'Amy', series: 'S', seriesIndex: '2'),
      _book(3, 'cherry'),
      _book(4, 'Date', author: 'Amy', series: 'S', seriesIndex: '1'),
      _book(5, 'Elder', progressMs: 9),
    ];

    test('by title, ignoring case', () {
      expect(sortAudiobooks(books, AudiobookSort.title).map((b) => b.id), [
        2,
        1,
        3,
        4,
        5,
      ]);
    });

    test('by author, then series order, books without one last', () {
      expect(sortAudiobooks(books, AudiobookSort.author).map((b) => b.id), [
        4,
        2,
        1,
        3,
        5,
      ]);
    });

    test('by recently listened, then started, then title', () {
      expect(
        sortAudiobooks(
          books,
          AudiobookSort.recentlyListened,
          lastListened: {5: 10},
        ).map((b) => b.id),
        [5, 1, 2, 3, 4],
      );
    });

    test('by recently added, books not known to have arrived last', () {
      const added = [
        Audiobook(id: 1, title: 'Zulu'),
        Audiobook(id: 2, title: 'Older', added: 100),
        Audiobook(id: 3, title: 'Alpha'),
        Audiobook(id: 4, title: 'Newest', added: 300),
        Audiobook(id: 5, title: 'Beta', added: 200),
        Audiobook(id: 6, title: 'Also newest', added: 300),
      ];
      expect(
        sortAudiobooks(added, AudiobookSort.recentlyAdded).map((b) => b.id),
        [6, 4, 5, 2, 3, 1],
      );
    });

    test('reads a stored sort back, defaulting to recently listened', () {
      expect(AudiobookSort.fromId('author'), AudiobookSort.author);
      expect(
        AudiobookSort.fromId(AudiobookSort.recentlyAdded.id),
        AudiobookSort.recentlyAdded,
      );
      expect(AudiobookSort.fromId(null), AudiobookSort.recentlyListened);
      expect(AudiobookSort.fromId('nope'), AudiobookSort.recentlyListened);
    });
  });

  group('series', () {
    test('orders series numbers as numbers', () {
      final sorted = ['10', '2', null, '2.5', '1', 'Prequel']
        ..sort(compareSeriesIndex);
      expect(sorted, ['1', '2', '2.5', '10', 'Prequel', null]);
    });

    test('groups each series in order, the rest last', () {
      final groups = groupBySeries([
        _book(1, 'Third', series: 'Wheel', seriesIndex: '10'),
        _book(2, 'Alone'),
        _book(3, 'First', series: 'Wheel', seriesIndex: '2'),
        _book(4, 'Other', series: 'Arc', seriesIndex: '1'),
        _book(5, 'Half', series: 'Wheel', seriesIndex: '2.5'),
      ]);
      expect(groups.map((g) => g.name), ['Arc', 'Wheel', null]);
      expect(groups[1].books.map((b) => b.id), [3, 5, 1]);
      expect(groups.last.books.single.id, 2);
    });
  });

  group('author filter', () {
    final books = [
      _book(1, 'A', author: 'Zed'),
      _book(2, 'B', author: 'amy'),
      _book(3, 'C'),
      _book(4, 'D', author: 'Zed'),
    ];

    test('lists each author once, alphabetically', () {
      expect(audiobookAuthors(books), ['amy', 'Zed']);
    });

    test('keeps one author\'s books, or all of them', () {
      expect(filterByAuthor(books, 'Zed').map((b) => b.id), [1, 4]);
      expect(filterByAuthor(books, null), hasLength(4));
    });
  });
}
