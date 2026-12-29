import 'package:jukebox_core/models/podcast.dart';

/// What plays, in order, and which of it is playing.
///
/// An episode is queued at most once: queueing one that is already waiting
/// moves it rather than listing it twice, so removing or reordering never has
/// to ask which copy was meant.
class PlayQueue {
  PlayQueue([List<PodcastEpisode> items = const [], int index = 0]) {
    replace(items, index: index);
  }

  final List<PodcastEpisode> _items = [];
  int _index = -1;

  List<PodcastEpisode> get items => List.unmodifiable(_items);
  int get length => _items.length;
  bool get isEmpty => _items.isEmpty;

  /// Position of [current] in [items], or -1 when the queue is empty.
  int get currentIndex => _index;
  PodcastEpisode? get current => _index < 0 ? null : _items[_index];

  /// The episodes after the current one.
  List<PodcastEpisode> get upNext =>
      _index < 0 ? const [] : List.unmodifiable(_items.sublist(_index + 1));

  bool get hasNext => _index >= 0 && _index < _items.length - 1;
  bool get hasPrevious => _index > 0;

  int _indexOf(PodcastEpisode episode) =>
      _items.indexWhere((e) => e.id == episode.id);

  /// Replaces everything with [episode] alone.
  void playNow(PodcastEpisode episode) => replace([episode]);

  /// Replaces everything with [episodes], the one at [index] current. A
  /// repeated episode keeps its first place.
  void replace(List<PodcastEpisode> episodes, {int index = 0}) {
    final keep = index.clamp(0, episodes.isEmpty ? 0 : episodes.length - 1);
    final currentId = episodes.isEmpty ? null : episodes[keep].id;
    final seen = <int>{};
    _items
      ..clear()
      ..addAll(episodes.where((e) => seen.add(e.id)));
    _index = _items.isEmpty ? -1 : _items.indexWhere((e) => e.id == currentId);
  }

  /// Puts [episode] right after the current one. Answers false when it is the
  /// current one, which has nowhere to move.
  bool playNext(PodcastEpisode episode) {
    if (current?.id == episode.id) return false;
    _take(episode);
    if (_index < 0) {
      _items.add(episode);
      _index = 0;
    } else {
      _items.insert(_index + 1, episode);
    }
    return true;
  }

  /// Puts [episode] at the end. Answers false when it is already queued.
  bool add(PodcastEpisode episode) {
    if (_indexOf(episode) >= 0) return false;
    _items.add(episode);
    if (_index < 0) _index = 0;
    return true;
  }

  /// Takes [episode] out wherever it is waiting, keeping the current one.
  void _take(PodcastEpisode episode) {
    final at = _indexOf(episode);
    if (at < 0 || at == _index) return;
    _items.removeAt(at);
    if (at < _index) _index--;
  }

  /// Removes the episode at [index]. Answers true when that was the current
  /// one, whose place the next episode takes (or the previous, at the end).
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

  /// Moves the episode at [from] so it ends up at [to], the current one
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

  /// Steps to the next episode and answers it, or null at the end.
  PodcastEpisode? advance() {
    if (!hasNext) return null;
    _index++;
    return current;
  }

  /// Steps to the previous episode and answers it, or null at the start.
  PodcastEpisode? back() {
    if (!hasPrevious) return null;
    _index--;
    return current;
  }

  /// Makes the episode at [index] the current one.
  PodcastEpisode? jumpTo(int index) {
    if (index < 0 || index >= _items.length) return null;
    _index = index;
    return current;
  }

  /// Puts a fresher copy of an episode in place of the one queued, keeping
  /// its position in the queue.
  void refresh(PodcastEpisode episode) {
    final at = _indexOf(episode);
    if (at >= 0) _items[at] = episode;
  }

  void clear() {
    _items.clear();
    _index = -1;
  }

  Map<String, dynamic> toJson() => {
    'items': [for (final e in _items) e.toJson()],
    'index': _index,
  };

  factory PlayQueue.fromJson(Map<String, dynamic> json) {
    final items = [
      for (final e in (json['items'] as List?) ?? const [])
        if (e is Map<String, dynamic>) PodcastEpisode.fromJson(e),
    ];
    final index = json['index'];
    return PlayQueue(items, index is int ? index : 0);
  }
}
