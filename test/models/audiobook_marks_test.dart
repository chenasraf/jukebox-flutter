import 'package:flutter_test/flutter_test.dart';

import 'package:jukebox/player/audiobook_kind.dart';
import 'package:jukebox_core/models/audiobook.dart';

const minute = 60000;

/// Two files: the first 30 minutes in chapters of 20 and 10, the second one
/// chapter of 35.
const details = AudiobookDetails(
  book: Audiobook(id: 9, title: 'Book', duration: 3900),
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
      durationMs: 20 * minute,
    ),
    AudiobookChapter(
      position: 1,
      title: 'Middle',
      fileIndex: 0,
      startMs: 20 * minute,
      durationMs: 10 * minute,
    ),
    AudiobookChapter(
      position: 2,
      title: 'Ending',
      fileIndex: 1,
      startMs: 0,
      durationMs: 35 * minute,
    ),
  ],
  progress: AudiobookProgress(
    fileIndex: 0,
    positionMs: 5 * minute,
    bookPositionMs: 5 * minute,
    updated: 100,
  ),
);

void main() {
  group('a place in the book', () {
    test('from a file and a position in it, as the server measures', () {
      expect(details.bookPositionOf(0, 25 * minute), 25 * minute);
      expect(details.bookPositionOf(1, 5 * minute), 35 * minute);
    });

    test('back to a file and a position in it', () {
      expect(details.placeAt(25 * minute), (
        fileIndex: 0,
        positionMs: 25 * minute,
      ));
      expect(details.placeAt(30 * minute), (fileIndex: 1, positionMs: 0));
      expect(details.placeAt(35 * minute), (
        fileIndex: 1,
        positionMs: 5 * minute,
      ));
      expect(details.placeAt(99 * minute), (
        fileIndex: 1,
        positionMs: 35 * minute,
      ));
      expect(details.placeAt(-5), (fileIndex: 0, positionMs: 0));
    });

    test('round trips for every place in the book', () {
      for (var at = 0; at < 65 * minute; at += 7 * minute + 13) {
        final place = details.placeAt(at);
        expect(details.bookPositionOf(place.fileIndex, place.positionMs), at);
      }
    });

    test('in a book item and back, the book whole', () {
      final book = bookPlayable(details);
      expect(
        bookPositionIn(book, fileIndex: 1, positionMs: 5 * minute),
        const Duration(minutes: 35),
      );
      expect(bookPlaceIn(book, const Duration(minutes: 35)), (
        bookId: 9,
        fileIndex: 1,
        positionMs: 5 * minute,
      ));
      expect(bookPlaceIn(book, const Duration(minutes: 25)), (
        bookId: 9,
        fileIndex: 0,
        positionMs: 25 * minute,
      ));
      expect(bookPositionIn(book, fileIndex: 7, positionMs: 0), isNull);
    });

    test('in a chapter played on its own, as a place in its file', () {
      final middle = chapterPlayable(details, 1);
      expect(bookPlaceIn(middle, const Duration(minutes: 4)), (
        bookId: 9,
        fileIndex: 0,
        positionMs: 24 * minute,
      ));
      expect(
        bookPositionIn(middle, fileIndex: 0, positionMs: 24 * minute),
        const Duration(minutes: 4),
      );
    });
  });

  group('chapters played through', () {
    test('those whose end a short step forward passes', () {
      expect(
        details.chaptersPlayedThrough(19 * minute + 50000, 20 * minute + 5000),
        [0],
      );
      expect(
        details.chaptersPlayedThrough(29 * minute + 50000, 30 * minute + 5000),
        [1],
      );
    });

    test('none for a step back, nor for one long enough to be a seek', () {
      expect(details.chaptersPlayedThrough(21 * minute, 19 * minute), isEmpty);
      expect(details.chaptersPlayedThrough(5 * minute, 25 * minute), isEmpty);
      expect(
        details.chaptersPlayedThrough(19 * minute, 19 * minute + 90001),
        isEmpty,
      );
      expect(details.chaptersPlayedThrough(18 * minute + 30000, 20 * minute), [
        0,
      ]);
    });
  });

  group('a listened mark', () {
    test('marks the chapter and moves a place before its end to it', () {
      final marked = details.withListenedMark(1, listened: true, now: 500);
      expect(marked.listened, {1});
      expect(marked.progress?.fileIndex, 0);
      expect(marked.progress?.positionMs, 30 * minute);
      expect(marked.progress?.bookPositionMs, 30 * minute);
      expect(marked.progress?.updated, 500);
      expect(marked.book.progressMs, 30 * minute);
    });

    test('leaves a place past the chapter where it is', () {
      final marked = details
          .withListenedMark(2, listened: true, now: 1)
          .withListenedMark(0, listened: true, now: 2);
      expect(marked.listened, {0, 2});
      expect(marked.progress?.bookPositionMs, 65 * minute);
      expect(marked.progress?.updated, 1);
    });

    test('up to here marks every chapter before it too', () {
      final marked = details.withListenedMark(
        1,
        listened: true,
        upToHere: true,
        now: 1,
      );
      expect(marked.listened, {0, 1});
    });

    test('not listened takes the mark off and leaves the place', () {
      final marked = details
          .withListenedMark(1, listened: true, upToHere: true, now: 1)
          .withListenedMark(0, listened: false, now: 2);
      expect(marked.listened, {1});
      expect(marked.progress?.bookPositionMs, 30 * minute);
    });
  });

  test('bookmarks sort in book order', () {
    const a = AudiobookBookmark(id: 1, fileIndex: 1, positionMs: 0);
    const b = AudiobookBookmark(id: 2, fileIndex: 0, positionMs: 900);
    const c = AudiobookBookmark(id: 3, fileIndex: 0, positionMs: 100);
    expect(sortBookmarks([a, b, c]).map((x) => x.id), [3, 2, 1]);
  });

  test('a note is trimmed, and a blank one is none', () {
    const b = AudiobookBookmark(id: 1, fileIndex: 0, positionMs: 0, note: 'x');
    expect(b.withNote('  Twist ').note, 'Twist');
    expect(b.withNote('   ').note, isNull);
    expect(b.withNote(null).note, isNull);
  });
}
