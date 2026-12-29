import 'package:jukebox/player/playable.dart';

/// What plays, in order, and which of it is playing.
///
/// An item is queued at most once: queueing one that is already waiting
/// moves it rather than listing it twice, so removing or reordering never has
/// to ask which copy was meant.
class PlayQueue {
  PlayQueue([List<Playable> items = const [], int index = 0]) {
    replace(items, index: index);
  }

  final List<Playable> _items = [];
  int _index = -1;

  List<Playable> get items => List.unmodifiable(_items);
  int get length => _items.length;
  bool get isEmpty => _items.isEmpty;

  /// Position of [current] in [items], or -1 when the queue is empty.
  int get currentIndex => _index;
  Playable? get current => _index < 0 ? null : _items[_index];

  /// The items after the current one.
  List<Playable> get upNext =>
      _index < 0 ? const [] : List.unmodifiable(_items.sublist(_index + 1));

  bool get hasNext => _index >= 0 && _index < _items.length - 1;
  bool get hasPrevious => _index > 0;

  int _indexOf(Playable item) => _items.indexWhere((e) => e.key == item.key);

  /// Replaces everything with [item] alone.
  void playNow(Playable item) => replace([item]);

  /// Replaces everything with [items], the one at [index] current. A
  /// repeated item keeps its first place.
  void replace(List<Playable> items, {int index = 0}) {
    final keep = index.clamp(0, items.isEmpty ? 0 : items.length - 1);
    final currentKey = items.isEmpty ? null : items[keep].key;
    final seen = <String>{};
    _items
      ..clear()
      ..addAll(items.where((e) => seen.add(e.key)));
    _index = _items.isEmpty
        ? -1
        : _items.indexWhere((e) => e.key == currentKey);
  }

  /// Puts [item] right after the current one. Answers false when it is the
  /// current one, which has nowhere to move.
  bool playNext(Playable item) {
    if (current?.key == item.key) return false;
    _take(item);
    if (_index < 0) {
      _items.add(item);
      _index = 0;
    } else {
      _items.insert(_index + 1, item);
    }
    return true;
  }

  /// Puts [item] at the end. Answers false when it is already queued.
  bool add(Playable item) {
    if (_indexOf(item) >= 0) return false;
    _items.add(item);
    if (_index < 0) _index = 0;
    return true;
  }

  /// Takes [item] out wherever it is waiting, keeping the current one.
  void _take(Playable item) {
    final at = _indexOf(item);
    if (at < 0 || at == _index) return;
    _items.removeAt(at);
    if (at < _index) _index--;
  }

  /// Removes the item at [index]. Answers true when that was the current
  /// one, whose place the next item takes (or the previous, at the end).
  bool removeAt(int index) {
    if (index < 0 || index >= _items.length) return false;
    _items.removeAt(index);
    if (_items.isEmpty) {
      _index = -1;
      return true;
    }
    if (index < _index) {
      _index--;
      return false;
    }
    if (index == _index) {
      if (_index >= _items.length) _index = _items.length - 1;
      return true;
    }
    return false;
  }

  /// Moves the item at [from] so it ends up at [to], the current one
  /// staying current wherever it lands.
  void move(int from, int to) {
    if (from < 0 || from >= _items.length) return;
    final target = to.clamp(0, _items.length - 1);
    if (from == target) return;
    final playing = current;
    final item = _items.removeAt(from);
    _items.insert(target, item);
    if (playing != null) _index = _indexOf(playing);
  }

  /// Steps to the next item and answers it, or null at the end.
  Playable? advance() {
    if (!hasNext) return null;
    _index++;
    return current;
  }

  /// Steps to the previous item and answers it, or null at the start.
  Playable? back() {
    if (!hasPrevious) return null;
    _index--;
    return current;
  }

  /// Makes the item at [index] the current one.
  Playable? jumpTo(int index) {
    if (index < 0 || index >= _items.length) return null;
    _index = index;
    return current;
  }

  /// Puts a fresher copy of an item in place of the one queued, keeping its
  /// position in the queue.
  void refresh(Playable item) {
    final at = _indexOf(item);
    if (at >= 0) _items[at] = item;
  }

  void clear() {
    _items.clear();
    _index = -1;
  }

  Map<String, dynamic> toJson() => {
    'items': [for (final e in _items) e.toJson()],
    'index': _index,
  };

  /// Reads a saved queue back, each item through [decode]; one it can't read
  /// is left out.
  factory PlayQueue.fromJson(
    Map<String, dynamic> json, {
    required Playable? Function(Object? json) decode,
  }) {
    final saved = (json['items'] as List?) ?? const [];
    final index = json['index'];
    final wanted = index is int ? index : 0;
    var current = wanted;
    final items = <Playable>[];
    for (var i = 0; i < saved.length; i++) {
      final item = decode(saved[i]);
      if (item == null) {
        if (i < wanted) current--;
        continue;
      }
      items.add(item);
    }
    return PlayQueue(items, current < 0 ? 0 : current);
  }
}
