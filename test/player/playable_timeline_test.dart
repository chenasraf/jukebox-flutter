import 'package:flutter_test/flutter_test.dart';

import 'package:jukebox/player/playable.dart';

import '../helpers/test_playables.dart';

void main() {
  group('PlayableTimeline', () {
    test('lays the files end to end', () {
      final line = PlayableTimeline(book);
      expect(line.total, minute * 50);
      expect(line.offsetOf(1), minute * 30);
      expect(line.locate(minute * 29), (0, minute * 29));
      expect(line.locate(minute * 30), (1, Duration.zero));
      expect(line.locate(minute * 41), (1, minute * 11));
      expect(line.locate(minute * 80), (1, minute * 50));
      expect(line.wholePosition(1, minute * 3), minute * 33);
    });

    test('places chapters on the whole item, one spanning two files', () {
      final line = PlayableTimeline(book);
      expect(
        [for (var i = 0; i < 4; i++) line.chapterStart(i)],
        [Duration.zero, minute * 15, minute * 35, minute * 42],
      );
      expect(line.chapterEnd(1), minute * 35);
      expect(line.chapterEnd(3), minute * 50);
      expect(line.chapterAt(Duration.zero), 0);
      expect(line.chapterAt(minute * 34), 1);
      expect(line.chapterAt(minute * 35), 2);
      expect(line.chapterAt(minute * 49), 3);
    });

    test('an item without chapters has none to be in', () {
      const one = Playable(
        kind: PlayableKind.podcast,
        id: '1',
        duration: Duration(minutes: 40),
        files: [PlayableFile(ref: '1')],
      );
      final line = PlayableTimeline(one);
      expect(line.chapterAt(minute * 10), isNull);
      expect(line.total, minute * 40);
    });

    test('file lengths it lacks are learned from the engine', () {
      const unknown = Playable(
        kind: PlayableKind.audiobook,
        id: '9',
        duration: Duration(minutes: 45),
        files: [
          PlayableFile(ref: '9:0'),
          PlayableFile(ref: '9:1'),
        ],
      );
      final line = PlayableTimeline(unknown);
      expect(line.total, minute * 45, reason: 'the listing until then');
      expect(line.learn(0, minute * 25, clipped: true), isTrue);
      expect(line.learn(0, minute * 25, clipped: true), isFalse);
      expect(line.total, minute * 45);
      line.learn(1, minute * 22, clipped: true);
      expect(line.total, minute * 47);
      expect(line.locate(minute * 26), (1, minute));
    });

    test('a clip is its stretch of the file', () {
      final line = PlayableTimeline(chapterClip);
      expect(line.total, minute * 5);
      expect(line.filePosition(0, minute * 2), minute * 12);
      expect(line.enginePosition(0, minute * 2, clips: true), minute * 2);
      expect(line.enginePosition(0, minute * 2, clips: false), minute * 12);
      expect(line.stretchPosition(0, minute * 13, clips: false), minute * 3);
      expect(line.stretchPosition(0, minute * 9, clips: false), Duration.zero);
      // The whole file's length, as an engine that doesn't clip reports it.
      line.learn(0, minute * 30, clipped: false);
      expect(line.total, minute * 5);
    });

    test('survives a round trip through JSON', () {
      final back = Playable.fromJson(book.toJson())!;
      expect(back.key, book.key);
      expect(back.subtitle, 'An Author');
      expect(back.duration, minute * 50);
      expect(PlayableTimeline(back).chapterStart(3), minute * 42);
      final clip = Playable.fromJson(chapterClip.toJson())!;
      expect(clip.files.single.start, minute * 10);
      expect(clip.files.single.end, minute * 15);
    });
  });
}
