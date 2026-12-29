import 'dart:async';

import 'package:flutter/foundation.dart';

enum SleepMode { off, timed, endOfEpisode, endOfChapter }

typedef TimerFactory = Timer Function(Duration duration, void Function() fire);

/// Stops playback after a while, once the item playing ends, or once the
/// chapter playing ends.
class SleepTimer extends ChangeNotifier {
  SleepTimer({
    required this.onFire,
    DateTime Function()? now,
    TimerFactory? createTimer,
  }) : _now = now ?? DateTime.now,
       _createTimer = createTimer ?? Timer.new;

  /// Run when a timed sleep runs out. An end-of-item or end-of-chapter sleep
  /// is asked about through [takeEpisodeEnd] and [takeChapterEnd] instead,
  /// since the player decides what ending is.
  final VoidCallback onFire;
  final DateTime Function() _now;
  final TimerFactory _createTimer;

  SleepMode _mode = SleepMode.off;
  DateTime? _endsAt;
  Timer? _timer;

  SleepMode get mode => _mode;
  bool get isActive => _mode != SleepMode.off;

  /// When a timed sleep runs out, or null for any other mode.
  DateTime? get endsAt => _endsAt;

  /// Time left on a timed sleep, never negative; null for any other mode.
  Duration? get remaining {
    final end = _endsAt;
    if (_mode != SleepMode.timed || end == null) return null;
    final left = end.difference(_now());
    return left.isNegative ? Duration.zero : left;
  }

  void start(Duration after) {
    _timer?.cancel();
    _mode = SleepMode.timed;
    _endsAt = _now().add(after);
    _timer = _createTimer(after, _fire);
    notifyListeners();
  }

  void untilEndOfEpisode() => _untilEnd(SleepMode.endOfEpisode);

  void untilEndOfChapter() => _untilEnd(SleepMode.endOfChapter);

  void _untilEnd(SleepMode mode) {
    _timer?.cancel();
    _timer = null;
    _endsAt = null;
    _mode = mode;
    notifyListeners();
  }

  void cancel() {
    if (_mode == SleepMode.off) return;
    _reset();
    notifyListeners();
  }

  /// Told the item playing just ended. Answers true when playback should
  /// stop there, and turns the timer off, since it has done its job. The end
  /// of an item ends its last chapter too.
  bool takeEpisodeEnd() {
    if (_mode != SleepMode.endOfEpisode && _mode != SleepMode.endOfChapter) {
      return false;
    }
    cancel();
    return true;
  }

  /// Told a chapter just ended with more of the item to come. Answers true
  /// when playback should stop there, turning the timer off.
  bool takeChapterEnd() {
    if (_mode != SleepMode.endOfChapter) return false;
    cancel();
    return true;
  }

  void _fire() {
    _reset();
    notifyListeners();
    onFire();
  }

  void _reset() {
    _timer?.cancel();
    _timer = null;
    _endsAt = null;
    _mode = SleepMode.off;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
