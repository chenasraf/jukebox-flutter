import 'dart:async';

import 'package:flutter_test/flutter_test.dart';

import 'package:jukebox/player/sleep_timer.dart';

/// A timer that fires only when a test says so.
class _ManualTimer implements Timer {
  _ManualTimer(this.duration, this._fire);

  final Duration duration;
  final void Function() _fire;
  bool _active = true;

  void fire() {
    if (!_active) return;
    _active = false;
    _fire();
  }

  @override
  void cancel() => _active = false;

  @override
  bool get isActive => _active;

  @override
  int get tick => 0;
}

void main() {
  late DateTime now;
  late List<_ManualTimer> timers;
  late int fired;
  late SleepTimer timer;

  setUp(() {
    now = DateTime(2026, 12, 29, 22);
    timers = [];
    fired = 0;
    timer = SleepTimer(
      onFire: () => fired++,
      now: () => now,
      createTimer: (duration, fire) {
        final t = _ManualTimer(duration, fire);
        timers.add(t);
        return t;
      },
    );
  });

  test('starts off', () {
    expect(timer.mode, SleepMode.off);
    expect(timer.isActive, isFalse);
    expect(timer.remaining, isNull);
    expect(timer.takeEpisodeEnd(), isFalse);
  });

  test('a timed sleep counts down and fires once', () {
    timer.start(const Duration(minutes: 15));
    expect(timer.mode, SleepMode.timed);
    expect(timers.single.duration, const Duration(minutes: 15));
    expect(timer.remaining, const Duration(minutes: 15));

    now = now.add(const Duration(minutes: 10));
    expect(timer.remaining, const Duration(minutes: 5));

    timers.single.fire();
    expect(fired, 1);
    expect(timer.mode, SleepMode.off);
    expect(timer.remaining, isNull);
  });

  test('remaining never goes negative', () {
    timer.start(const Duration(minutes: 1));
    now = now.add(const Duration(minutes: 5));
    expect(timer.remaining, Duration.zero);
  });

  test('starting again replaces the running timer', () {
    timer.start(const Duration(minutes: 5));
    timer.start(const Duration(minutes: 30));
    expect(timers.first.isActive, isFalse);
    timers.first.fire();
    expect(fired, 0);
    expect(timer.remaining, const Duration(minutes: 30));
  });

  test('cancelling stops it firing', () {
    timer.start(const Duration(minutes: 5));
    timer.cancel();
    timers.single.fire();
    expect(fired, 0);
    expect(timer.mode, SleepMode.off);
  });

  test('end of episode stops at the next episode end, then turns off', () {
    timer.untilEndOfEpisode();
    expect(timer.mode, SleepMode.endOfEpisode);
    expect(timer.remaining, isNull);
    expect(timer.takeEpisodeEnd(), isTrue);
    expect(timer.mode, SleepMode.off);
    expect(timer.takeEpisodeEnd(), isFalse);
    expect(fired, 0);
  });

  test('end of episode replaces a timed sleep', () {
    timer.start(const Duration(minutes: 5));
    timer.untilEndOfEpisode();
    timers.single.fire();
    expect(fired, 0);
    expect(timer.mode, SleepMode.endOfEpisode);
  });

  test('a timed sleep does not stop at an episode end', () {
    timer.start(const Duration(minutes: 5));
    expect(timer.takeEpisodeEnd(), isFalse);
    expect(timer.mode, SleepMode.timed);
  });

  test('tells listeners about each change', () {
    var changes = 0;
    timer.addListener(() => changes++);
    timer.start(const Duration(minutes: 5));
    timer.untilEndOfEpisode();
    timer.cancel();
    timer.cancel();
    expect(changes, 3);
  });
}
