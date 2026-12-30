import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';

import 'package:jukebox/player/play_order.dart';
import 'package:jukebox/player/play_queue.dart';
import 'package:jukebox/player/playable.dart';

Playable item(int id) => Playable(
  kind: PlayableKind.track,
  id: '$id',
  files: [PlayableFile(ref: '$id')],
);

void main() {
  /// Moves [queue] on to what [order] has upcoming, as the player does.
  bool step(PlayOrder order, PlayQueue queue) {
    final to = order.upcomingIndex(queue);
    if (to == null) return false;
    order.advancing(queue);
    queue.jumpTo(to);
    order.sync(queue);
    return true;
  }

  test('a shuffled round plays each item once, whatever the dice', () {
    for (var seed = 0; seed < 50; seed++) {
      final queue = PlayQueue([for (var i = 0; i < 8; i++) item(i)]);
      final order = PlayOrder(random: math.Random(seed))
        ..setShuffle(true, queue)
        ..sync(queue);
      final played = [queue.current!.key];
      while (step(order, queue)) {
        played.add(queue.current!.key);
      }
      expect(played.toSet(), hasLength(8), reason: 'seed $seed');
      expect(played, hasLength(8), reason: 'seed $seed');
    }
  });

  test('on repeat, every round plays each item once', () {
    for (var seed = 0; seed < 20; seed++) {
      final queue = PlayQueue([for (var i = 0; i < 5; i++) item(i)]);
      final order = PlayOrder(random: math.Random(seed))
        ..setShuffle(true, queue)
        ..setRepeat(true, queue)
        ..sync(queue);
      final played = [queue.current!.key];
      for (var i = 0; i < 14; i++) {
        expect(step(order, queue), isTrue);
        played.add(queue.current!.key);
      }
      for (var round = 0; round < 3; round++) {
        final slice = played.sublist(round * 5, round * 5 + 5);
        expect(slice.toSet(), hasLength(5), reason: 'seed $seed round $round');
      }
    }
  });

  test('a lone item on shuffle and repeat plays again', () {
    final queue = PlayQueue([item(1)]);
    final order = PlayOrder(random: math.Random(1))
      ..setShuffle(true, queue)
      ..setRepeat(true, queue)
      ..sync(queue);
    expect(order.upcomingIndex(queue), 0);
  });

  test('an item removed is never planned, and a new one can be', () {
    final queue = PlayQueue([item(1), item(2)]);
    final order = PlayOrder(random: math.Random(3))
      ..setShuffle(true, queue)
      ..sync(queue);
    expect(order.upcomingIndex(queue), 1);
    queue.removeAt(1);
    order.sync(queue);
    expect(order.upcomingIndex(queue), isNull);
    queue.add(item(3));
    order.sync(queue);
    expect(queue.items[order.upcomingIndex(queue)!].id, '3');
  });

  test('peeking at previous leaves shuffle history as it was', () {
    final queue = PlayQueue([for (var i = 0; i < 4; i++) item(i)]);
    final order = PlayOrder(random: math.Random(5))
      ..setShuffle(true, queue)
      ..sync(queue);
    final first = queue.current!.key;
    step(order, queue);
    step(order, queue);
    final second = order.peekPreviousIndex(queue);
    expect(order.peekPreviousIndex(queue), second);
    expect(order.previousIndex(queue), second);
    queue.jumpTo(second!);
    order.sync(queue, back: true);
    expect(queue.items[order.peekPreviousIndex(queue)!].key, first);
  });
}
