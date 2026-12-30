import 'dart:math' as math;

import 'package:jukebox/player/play_queue.dart';

/// The order the queue plays in: as listed, or shuffled, and whether it
/// starts over once everything has played.
///
/// Shuffle plays the queue in a random order without reordering it: each item
/// once a round, the next one picked ahead of time so it can be opened before
/// the current one ends. Previous retraces the order things played in. Repeat
/// starts over once everything has played: from the top, or with a new round.
class PlayOrder {
  PlayOrder({math.Random? random}) : _random = random ?? math.Random();

  final math.Random _random;

  bool _shuffle = false;
  bool _repeat = false;

  /// Played this round, by key.
  final Set<String> _played = {};

  /// The order they played in, for previous.
  final List<String> _history = [];

  /// What shuffle plays next, picked ahead.
  String? _planned;

  /// The current item the last [sync] saw.
  String? _seen;

  bool get shuffle => _shuffle;
  bool get repeat => _repeat;

  /// Turns shuffle on or off. Turned on partway, what has played so far
  /// counts as played this round, so it doesn't come round again.
  void setShuffle(bool on, PlayQueue queue) {
    _shuffle = on;
    _played.clear();
    _history.clear();
    if (on) {
      final items = queue.items;
      for (var i = 0; i <= queue.currentIndex && i < items.length; i++) {
        _played.add(items[i].key);
      }
      final current = queue.current;
      if (current != null) _history.add(current.key);
    }
    _seen = queue.current?.key;
    _plan(queue);
  }

  void setRepeat(bool on, PlayQueue queue) {
    _repeat = on;
    _plan(queue);
  }

  /// A new queue: a new round, nothing played yet.
  void reset() {
    _played.clear();
    _history.clear();
    _planned = null;
    _seen = null;
  }

  /// Catches up with [queue]: an item that became current counts as played
  /// this round, and goes on the history unless previous brought it back
  /// ([back]); anything removed is forgotten; and what plays next is picked
  /// again when it changed or went.
  void sync(PlayQueue queue, {bool back = false}) {
    final present = {for (final item in queue.items) item.key};
    _played.retainWhere(present.contains);
    _history.retainWhere(present.contains);
    final current = queue.current?.key;
    if (current != _seen) {
      _seen = current;
      if (_shuffle && current != null) {
        _played.add(current);
        if (!back) _history.add(current);
      }
      _plan(queue);
    } else if (_planned == null || !present.contains(_planned)) {
      _plan(queue);
    }
  }

  List<String> _unplayed(PlayQueue queue) {
    final current = queue.current?.key;
    return [
      for (final item in queue.items)
        if (item.key != current && !_played.contains(item.key)) item.key,
    ];
  }

  void _plan(PlayQueue queue) {
    if (!_shuffle) {
      _planned = null;
      return;
    }
    var candidates = _unplayed(queue);
    // A new round can begin with anything but what's playing, unless that's
    // all there is.
    if (candidates.isEmpty && _repeat) {
      final current = queue.current?.key;
      candidates = [
        for (final item in queue.items)
          if (item.key != current) item.key,
      ];
      if (candidates.isEmpty) {
        candidates = [for (final item in queue.items) item.key];
      }
    }
    _planned = candidates.isEmpty
        ? null
        : candidates[_random.nextInt(candidates.length)];
  }

  /// Where in [queue] the item played after the current one is, or null when
  /// nothing comes after it.
  int? upcomingIndex(PlayQueue queue) {
    if (queue.isEmpty || queue.currentIndex < 0) return null;
    if (_shuffle) {
      final planned = _planned;
      if (planned == null) return null;
      final at = queue.items.indexWhere((e) => e.key == planned);
      return at < 0 ? null : at;
    }
    if (queue.currentIndex + 1 < queue.length) return queue.currentIndex + 1;
    return _repeat ? 0 : null;
  }

  /// Moving on to the upcoming item: when everything has played this round,
  /// it begins a new one.
  void advancing(PlayQueue queue) {
    if (_shuffle && _repeat && _unplayed(queue).isEmpty) {
      _played.clear();
      _history.clear();
    }
  }

  /// Whether previous has an earlier item to go back to.
  bool hasPrevious(PlayQueue queue) =>
      _shuffle ? _history.length > 1 : queue.hasPrevious;

  /// Where in [queue] previous goes back to, stepping back through the
  /// history when shuffled; null when there is nothing earlier.
  int? previousIndex(PlayQueue queue) {
    final at = peekPreviousIndex(queue);
    if (_shuffle && _history.length >= 2) _history.removeLast();
    return at;
  }

  /// Where [previousIndex] would go back to, without stepping back.
  int? peekPreviousIndex(PlayQueue queue) {
    if (!_shuffle) return queue.hasPrevious ? queue.currentIndex - 1 : null;
    if (_history.length < 2) return null;
    final earlier = _history[_history.length - 2];
    final at = queue.items.indexWhere((e) => e.key == earlier);
    return at < 0 ? null : at;
  }
}
