import 'package:flutter_test/flutter_test.dart';

import 'package:jukebox/player/heard_ranges.dart';

void main() {
  final t0 = DateTime.utc(2026, 1, 1, 12);
  const total = Duration(minutes: 60);

  /// Plays from [from] to [to] in quarter-second readings at [speed].
  DateTime play(
    HeardRanges heard,
    Duration from,
    Duration to,
    DateTime start, {
    double speed = 1,
  }) {
    var at = from;
    var wall = start;
    const tick = Duration(milliseconds: 250);
    while (at <= to) {
      heard.sample(at, wall, speed: speed);
      at += tick * speed;
      wall = wall.add(tick);
    }
    return wall;
  }

  test('playing through to the end is finishing it', () {
    final heard = HeardRanges();
    play(heard, const Duration(minutes: 59), total, t0);
    expect(heard.endedEarly(total), isFalse);
  });

  test('a jump from the middle straight to the end ended early', () {
    final heard = HeardRanges();
    final wall = play(heard, Duration.zero, const Duration(minutes: 12), t0);
    heard.sample(total, wall.add(const Duration(milliseconds: 250)));
    expect(heard.endedEarly(total), isTrue);
    expect(
      heard.furthestBefore(total).inSeconds,
      const Duration(minutes: 12).inSeconds,
    );
  });

  test('a seek near the end that then plays out is finishing it', () {
    final heard = HeardRanges();
    final wall = play(heard, Duration.zero, const Duration(minutes: 5), t0);
    play(heard, total - const Duration(seconds: 20), total, wall);
    expect(heard.endedEarly(total), isFalse);
  });

  test('readings far apart in time still bridge at fast speeds', () {
    final heard = HeardRanges();
    // A reading every two seconds, as when the app is held back.
    var wall = t0;
    for (var s = 3000; s <= 3600; s += 6) {
      heard.sample(Duration(seconds: s), wall, speed: 3);
      wall = wall.add(const Duration(seconds: 2));
    }
    expect(heard.ranges, hasLength(1));
    expect(heard.endedEarly(total), isFalse);
  });

  test('nothing heard says nothing about the end', () {
    expect(HeardRanges().endedEarly(total), isFalse);
  });

  test('a pause starts a new stretch rather than bridging it', () {
    final heard = HeardRanges();
    final wall = play(heard, Duration.zero, const Duration(seconds: 10), t0);
    heard.pause();
    heard.sample(
      const Duration(seconds: 10),
      wall.add(const Duration(minutes: 5)),
    );
    expect(heard.ranges, hasLength(2));
  });
}
