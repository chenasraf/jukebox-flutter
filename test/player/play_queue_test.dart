import 'package:flutter_test/flutter_test.dart';

import 'package:jukebox/player/play_queue.dart';
import 'package:jukebox_core/models/podcast.dart';

PodcastEpisode ep(int id) => PodcastEpisode(id: id, title: 'Episode $id');

List<int> ids(PlayQueue q) => [for (final e in q.items) e.id];

void main() {
  group('PlayQueue', () {
    test('starts empty with nothing current', () {
      final q = PlayQueue();
      expect(q.isEmpty, isTrue);
      expect(q.current, isNull);
      expect(q.currentIndex, -1);
      expect(q.advance(), isNull);
    });

    test('play now replaces everything with the one episode', () {
      final q = PlayQueue([ep(1), ep(2), ep(3)], 1)..playNow(ep(9));
      expect(ids(q), [9]);
      expect(q.current?.id, 9);
    });

    test('play next goes right after the current episode', () {
      final q = PlayQueue([ep(1), ep(2), ep(3)])..playNext(ep(9));
      expect(ids(q), [1, 9, 2, 3]);
      expect(q.current?.id, 1);
    });

    test('play next on an empty queue makes it current', () {
      final q = PlayQueue()..playNext(ep(4));
      expect(ids(q), [4]);
      expect(q.current?.id, 4);
    });

    test(
      'play next moves an episode already waiting instead of copying it',
      () {
        final q = PlayQueue([ep(1), ep(2), ep(3)])..playNext(ep(3));
        expect(ids(q), [1, 3, 2]);
      },
    );

    test('play next of the current episode changes nothing', () {
      final q = PlayQueue([ep(1), ep(2)]);
      expect(q.playNext(ep(1)), isFalse);
      expect(ids(q), [1, 2]);
    });

    test(
      'play next keeps the current episode when moving one from before it',
      () {
        final q = PlayQueue([ep(1), ep(2), ep(3)], 2)..playNext(ep(1));
        expect(ids(q), [2, 3, 1]);
        expect(q.current?.id, 3);
      },
    );

    test('add goes to the end, once', () {
      final q = PlayQueue([ep(1)]);
      expect(q.add(ep(2)), isTrue);
      expect(q.add(ep(2)), isFalse);
      expect(ids(q), [1, 2]);
    });

    test('add on an empty queue makes it current', () {
      final q = PlayQueue()..add(ep(5));
      expect(q.current?.id, 5);
    });

    test('removing before the current episode keeps it current', () {
      final q = PlayQueue([ep(1), ep(2), ep(3)], 2);
      expect(q.removeAt(0), isFalse);
      expect(ids(q), [2, 3]);
      expect(q.current?.id, 3);
    });

    test('removing after the current episode keeps it current', () {
      final q = PlayQueue([ep(1), ep(2), ep(3)]);
      expect(q.removeAt(2), isFalse);
      expect(q.current?.id, 1);
    });

    test('removing the current episode hands over to the next', () {
      final q = PlayQueue([ep(1), ep(2), ep(3)], 1);
      expect(q.removeAt(1), isTrue);
      expect(q.current?.id, 3);
    });

    test('removing the last, current episode falls back to the one before', () {
      final q = PlayQueue([ep(1), ep(2)], 1);
      expect(q.removeAt(1), isTrue);
      expect(q.current?.id, 1);
    });

    test('removing the only episode empties the queue', () {
      final q = PlayQueue([ep(1)]);
      expect(q.removeAt(0), isTrue);
      expect(q.current, isNull);
      expect(q.currentIndex, -1);
    });

    test('reordering keeps the current episode current', () {
      final q = PlayQueue([ep(1), ep(2), ep(3), ep(4)], 1)..move(3, 0);
      expect(ids(q), [4, 1, 2, 3]);
      expect(q.current?.id, 2);
      q.move(2, 3);
      expect(ids(q), [4, 1, 3, 2]);
      expect(q.current?.id, 2);
    });

    test('advance and back step through the queue and stop at its ends', () {
      final q = PlayQueue([ep(1), ep(2)]);
      expect(q.back(), isNull);
      expect(q.advance()?.id, 2);
      expect(q.advance(), isNull);
      expect(q.current?.id, 2);
      expect(q.back()?.id, 1);
    });

    test('up next lists what follows the current episode', () {
      final q = PlayQueue([ep(1), ep(2), ep(3)], 1);
      expect([for (final e in q.upNext) e.id], [3]);
    });

    test('replace drops repeats and keeps the chosen episode current', () {
      final q = PlayQueue()..replace([ep(1), ep(2), ep(1), ep(3)], index: 3);
      expect(ids(q), [1, 2, 3]);
      expect(q.current?.id, 3);
    });

    test('survives a round trip through JSON', () {
      final q = PlayQueue([ep(1), ep(2), ep(3)], 2);
      final back = PlayQueue.fromJson(q.toJson());
      expect(ids(back), [1, 2, 3]);
      expect(back.current?.id, 3);
      expect(back.current?.title, 'Episode 3');
    });
  });
}
