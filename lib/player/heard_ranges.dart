/// The stretches of an episode that actually played, built from the
/// engine's position as it ticks.
///
/// A stream that drops can jump straight to its end and report it finished,
/// though nothing near the end was heard; counted as complete it reaches
/// phone apps as played. The platform players report no played ranges of
/// their own, so they are rebuilt here: two position readings belong to one
/// stretch when the position moved forward no further than the time between
/// them allows at the playing speed, with [slack] for timer jitter. A jump
/// past that — a seek, or a drop to the end — starts a new stretch.
class HeardRanges {
  HeardRanges({this.slack = const Duration(milliseconds: 1500)});

  /// How far ahead of the clock a reading may run and still continue the
  /// stretch it follows.
  final Duration slack;

  /// How close to the end a stretch must reach to count as having heard it.
  static const endMargin = Duration(seconds: 3);

  /// How long a stretch that reaches the end must be, so a jump that lands
  /// a moment before the end doesn't count as listening to it.
  static const minRun = Duration(seconds: 2);

  final List<(Duration, Duration)> _ranges = [];
  Duration? _lastAt;
  DateTime? _lastWall;

  List<(Duration, Duration)> get ranges => List.unmodifiable(_ranges);

  void reset() {
    _ranges.clear();
    _lastAt = null;
    _lastWall = null;
  }

  /// Notes the engine reading [at], read at [wall] while playing at [speed].
  void sample(Duration at, DateTime wall, {double speed = 1}) {
    final lastAt = _lastAt;
    final lastWall = _lastWall;
    _lastAt = at;
    _lastWall = wall;
    if (lastAt != null && lastWall != null && _ranges.isNotEmpty) {
      final moved = at - lastAt;
      final elapsed = wall.difference(lastWall);
      final allowed = elapsed * speed + slack;
      if (!moved.isNegative && moved <= allowed) {
        final (start, _) = _ranges.last;
        _ranges[_ranges.length - 1] = (start, at);
        return;
      }
    }
    _ranges.add((at, at));
  }

  /// Notes that playback stopped, so the next reading starts a new stretch
  /// rather than bridging the pause.
  void pause() {
    _lastAt = null;
    _lastWall = null;
  }

  /// Whether a stream reported finished at [total] without its end having
  /// been heard. Nothing heard at all says nothing either way.
  bool endedEarly(Duration total) {
    if (_ranges.isEmpty || total <= Duration.zero) return false;
    for (final (start, end) in _ranges) {
      if (end >= total - endMargin && end - start >= minRun) return false;
    }
    return true;
  }

  /// The furthest point heard short of the end, where an episode that
  /// [endedEarly] stops instead.
  Duration furthestBefore(Duration total) {
    var reached = Duration.zero;
    for (final (_, end) in _ranges) {
      if (end < total - endMargin && end > reached) reached = end;
    }
    return reached;
  }
}
