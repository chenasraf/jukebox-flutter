import 'package:flutter_test/flutter_test.dart';
import 'package:jukebox_core/models/lyrics.dart';

TrackLyrics timed(List<int> ms) => TrackLyrics.fromJson({
  'source': 'file',
  'synced': true,
  'lines': [
    for (var i = 0; i < ms.length; i++) {'time': ms[i], 'text': 'Line $i'},
  ],
});

void main() {
  group('parsing', () {
    test('reads timed lines, their times in milliseconds', () {
      final lyrics = TrackLyrics.fromJson({
        'source': 'file',
        'synced': true,
        'lines': [
          {'time': 1500, 'text': 'First'},
          {'time': 64250, 'text': ''},
        ],
      });
      expect(lyrics.source, LyricsSource.file);
      expect(lyrics.synced, isTrue);
      expect(lyrics.lines.map((l) => l.text), ['First', '']);
      expect(lyrics.lines.first.time, const Duration(milliseconds: 1500));
      expect(
        lyrics.lines.last.time,
        const Duration(seconds: 64, milliseconds: 250),
      );
    });

    test('reads plain lines without times', () {
      final lyrics = TrackLyrics.fromJson({
        'source': 'embedded',
        'synced': false,
        'lines': [
          {'time': null, 'text': 'Verse'},
          {'time': null, 'text': ''},
          {'time': null, 'text': 'Chorus'},
        ],
      });
      expect(lyrics.source, LyricsSource.embedded);
      expect(lyrics.synced, isFalse);
      expect(lyrics.lines.map((l) => l.text), ['Verse', '', 'Chorus']);
      expect(lyrics.lines.every((l) => l.time == null), isTrue);
    });

    test('puts timed lines in time order, keeping ties as sent', () {
      final lyrics = TrackLyrics.fromJson({
        'synced': true,
        'lines': [
          {'time': 3000, 'text': 'c'},
          {'time': 1000, 'text': 'a'},
          {'time': 1000, 'text': 'b'},
        ],
      });
      expect(lyrics.lines.map((l) => l.text), ['a', 'b', 'c']);
    });

    test('reads lyrics claiming times with a line missing one as plain', () {
      final lyrics = TrackLyrics.fromJson({
        'synced': true,
        'lines': [
          {'time': 1000, 'text': 'a'},
          {'time': null, 'text': 'b'},
        ],
      });
      expect(lyrics.synced, isFalse);
    });
  });

  group('the line at a position', () {
    final lyrics = timed([1000, 2000, 2000, 5000, 9000]);

    test('is none before the first line starts', () {
      expect(lyrics.lineAt(Duration.zero), isNull);
      expect(lyrics.lineAt(const Duration(milliseconds: 999)), isNull);
    });

    test('is the last line started', () {
      expect(lyrics.lineAt(const Duration(milliseconds: 1000)), 0);
      expect(lyrics.lineAt(const Duration(milliseconds: 1999)), 0);
      expect(lyrics.lineAt(const Duration(milliseconds: 2000)), 2);
      expect(lyrics.lineAt(const Duration(milliseconds: 4999)), 2);
      expect(lyrics.lineAt(const Duration(milliseconds: 5000)), 3);
    });

    test('stays on the last line after it', () {
      expect(lyrics.lineAt(const Duration(seconds: 9)), 4);
      expect(lyrics.lineAt(const Duration(hours: 1)), 4);
    });

    test('finds every line of long lyrics', () {
      final long = timed([for (var i = 0; i < 500; i++) i * 1000]);
      for (var i = 0; i < 500; i++) {
        expect(long.lineAt(Duration(milliseconds: i * 1000 + 500)), i);
      }
    });

    test('is none for plain lyrics', () {
      const plain = TrackLyrics(synced: false, lines: [LyricsLine(text: 'a')]);
      expect(plain.lineAt(const Duration(seconds: 3)), isNull);
    });
  });
}
