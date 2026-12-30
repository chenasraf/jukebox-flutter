import 'package:jukebox_core/i18n.dart';

/// What sort of thing plays. The names are the server's: they are the kinds
/// `/stream-links` signs, and `youtube` for a YouTube video, which plays in
/// YouTube's own player and is never signed.
enum PlayableKind {
  podcast,
  audiobook,
  track,
  video,
  radio,
  youtube;

  static PlayableKind? fromName(Object? name) {
    for (final kind in values) {
      if (kind.name == name) return kind;
    }
    return null;
  }
}

/// One file of a [Playable], or the stretch of it the item covers.
class PlayableFile {
  /// What the item's kind streams and signs this file by: the episode's id,
  /// `bookId:fileIndex` for a book's file.
  final String ref;

  /// The whole file's length, when known before it is opened.
  final Duration? duration;

  /// Where in the file the item starts, for an item that is a clip of it.
  final Duration start;

  /// Where in the file the item stops, or null for the file's end.
  final Duration? end;

  const PlayableFile({
    required this.ref,
    this.duration,
    this.start = Duration.zero,
    this.end,
  });

  bool get clipped => start > Duration.zero || end != null;

  Map<String, dynamic> toJson() => {
    'ref': ref,
    'duration_ms': ?duration?.inMilliseconds,
    if (start > Duration.zero) 'start_ms': start.inMilliseconds,
    'end_ms': ?end?.inMilliseconds,
  };

  static PlayableFile? fromJson(Object? json) {
    if (json is! Map) return null;
    final ref = json['ref'];
    if (ref is! String) return null;
    return PlayableFile(
      ref: ref,
      duration: _ms(json['duration_ms']),
      start: _ms(json['start_ms']) ?? Duration.zero,
      end: _ms(json['end_ms']),
    );
  }
}

/// A named stretch of a [Playable], placed within one of its files.
class PlayableChapter {
  final String title;
  final int fileIndex;

  /// Where it starts within its file.
  final Duration start;

  /// Where it ends within its file, or null for where the next chapter (or
  /// the item) begins.
  final Duration? end;

  const PlayableChapter({
    required this.title,
    required this.fileIndex,
    required this.start,
    this.end,
  });

  Map<String, dynamic> toJson() => {
    'title': title,
    'file': fileIndex,
    'start_ms': start.inMilliseconds,
    'end_ms': ?end?.inMilliseconds,
  };

  static PlayableChapter? fromJson(Object? json) {
    if (json is! Map) return null;
    final title = json['title'];
    final file = json['file'];
    final start = _ms(json['start_ms']);
    if (title is! String || file is! int || start == null) return null;
    return PlayableChapter(
      title: title,
      fileIndex: file,
      start: start,
      end: _ms(json['end_ms']),
    );
  }
}

/// Anything the player plays: an episode, a book, one chapter of a book, a
/// track, a video, a station. It is one item to the queue and the controls,
/// however many files it spans.
class Playable {
  final PlayableKind kind;

  /// Stable within [kind], so the same item queued twice is recognised.
  final String id;
  final String? title;
  final String? subtitle;

  /// The cover's address, as the item's lists show it.
  final String? cover;

  /// The whole item's length as its listing gives it, until the files say.
  final Duration? duration;

  /// Played in order, as one.
  final List<PlayableFile> files;
  final List<PlayableChapter> chapters;

  const Playable({
    required this.kind,
    required this.id,
    required this.files,
    this.title,
    this.subtitle,
    this.cover,
    this.duration,
    this.chapters = const [],
  });

  /// Unique across kinds.
  String get key => keyOf(kind, id);

  static String keyOf(PlayableKind kind, String id) => '${kind.name}:$id';

  /// The title to show, never blank.
  String get displayTitle {
    final t = title?.trim();
    if (t != null && t.isNotEmpty) return t;
    return switch (kind) {
      PlayableKind.podcast => m.podcasts.untitledEpisode,
      PlayableKind.track => m.music.untitledTrack,
      _ => '',
    };
  }

  Map<String, dynamic> toJson() => {
    'kind': kind.name,
    'id': id,
    'title': ?title,
    'subtitle': ?subtitle,
    'cover': ?cover,
    'duration_ms': ?duration?.inMilliseconds,
    'files': [for (final f in files) f.toJson()],
    if (chapters.isNotEmpty) 'chapters': [for (final c in chapters) c.toJson()],
  };

  /// The generic part of a saved item, which is all a kind with nothing of
  /// its own to keep needs.
  static Playable? fromJson(Map<String, dynamic> json) {
    final kind = PlayableKind.fromName(json['kind']);
    final id = json['id'];
    if (kind == null || id is! String) return null;
    final files = [
      for (final f in (json['files'] as List?) ?? const [])
        ?PlayableFile.fromJson(f),
    ];
    if (files.isEmpty) return null;
    return Playable(
      kind: kind,
      id: id,
      title: json['title'] as String?,
      subtitle: json['subtitle'] as String?,
      cover: json['cover'] as String?,
      duration: _ms(json['duration_ms']),
      files: files,
      chapters: [
        for (final c in (json['chapters'] as List?) ?? const [])
          ?PlayableChapter.fromJson(c),
      ],
    );
  }
}

Duration? _ms(Object? value) =>
    value is num ? Duration(milliseconds: value.toInt()) : null;

/// Where things are in a [Playable] played as one: the item's whole length
/// laid out as its files' stretches end to end, and its chapters on that.
///
/// The player works in whole-item positions; an engine works in a file and a
/// position within it. File lengths the item doesn't give are learned from
/// the engine as each file opens.
class PlayableTimeline {
  PlayableTimeline(this.item);

  final Playable item;
  final Map<int, Duration> _learned = {};

  int get fileCount => item.files.length;

  /// Notes the engine's [length] for file [index]: the clip's own when the
  /// engine [clipped] it, the whole file's otherwise. Answers whether that
  /// changed anything.
  bool learn(int index, Duration? length, {required bool clipped}) {
    if (length == null || length <= Duration.zero) return false;
    if (index < 0 || index >= fileCount) return false;
    final segment = clipped ? length : _within(item.files[index], length);
    if (_learned[index] == segment) return false;
    _learned[index] = segment;
    return true;
  }

  static Duration _within(PlayableFile file, Duration fileLength) {
    final end = file.end == null || file.end! > fileLength
        ? fileLength
        : file.end!;
    final length = end - file.start;
    return length.isNegative ? Duration.zero : length;
  }

  /// How long file [index]'s stretch of the item is, when known.
  Duration? lengthOf(int index) {
    final learned = _learned[index];
    if (learned != null) return learned;
    final file = item.files[index];
    if (file.end != null) return file.end! - file.start;
    if (file.duration != null) return _within(file, file.duration!);
    return fileCount == 1 ? item.duration : null;
  }

  /// Where file [index]'s stretch begins in the item.
  Duration offsetOf(int index) {
    var at = Duration.zero;
    for (var i = 0; i < index && i < fileCount; i++) {
      at += lengthOf(i) ?? Duration.zero;
    }
    return at;
  }

  /// The whole item's length: its files' once each is known, the listing's
  /// figure until then.
  Duration? get total {
    var sum = Duration.zero;
    for (var i = 0; i < fileCount; i++) {
      final length = lengthOf(i);
      if (length == null) return item.duration;
      sum += length;
    }
    return sum > Duration.zero ? sum : item.duration;
  }

  /// The file a whole-item position falls in, and how far into its stretch.
  (int, Duration) locate(Duration whole) {
    if (whole.isNegative) whole = Duration.zero;
    var offset = Duration.zero;
    for (var i = 0; i < fileCount; i++) {
      final length = lengthOf(i);
      if (length == null || whole < offset + length || i == fileCount - 1) {
        return (i, whole - offset);
      }
      offset += length;
    }
    return (0, whole);
  }

  Duration wholePosition(int file, Duration inStretch) =>
      offsetOf(file) + (inStretch.isNegative ? Duration.zero : inStretch);

  /// Where in the file itself a point of its stretch lies.
  Duration filePosition(int file, Duration inStretch) =>
      item.files[file].start + inStretch;

  /// What an engine is told for a point of a file's stretch: the same when
  /// it [clips] the file itself, the position in the whole file otherwise.
  Duration enginePosition(
    int file,
    Duration inStretch, {
    required bool clips,
  }) => clips ? inStretch : filePosition(file, inStretch);

  /// The reverse of [enginePosition].
  Duration stretchPosition(int file, Duration engine, {required bool clips}) {
    final at = clips ? engine : engine - item.files[file].start;
    return at.isNegative ? Duration.zero : at;
  }

  Duration chapterStart(int index) {
    final chapter = item.chapters[index];
    return wholePosition(
      chapter.fileIndex,
      chapter.start - item.files[chapter.fileIndex].start,
    );
  }

  Duration? chapterEnd(int index) {
    final chapter = item.chapters[index];
    final end = chapter.end;
    if (end != null) {
      return wholePosition(
        chapter.fileIndex,
        end - item.files[chapter.fileIndex].start,
      );
    }
    return index + 1 < item.chapters.length ? chapterStart(index + 1) : total;
  }

  /// The chapter playing at [whole], or null for an item without chapters.
  int? chapterAt(Duration whole) {
    if (item.chapters.isEmpty) return null;
    var found = 0;
    for (var i = 0; i < item.chapters.length; i++) {
      if (chapterStart(i) <= whole) found = i;
    }
    return found;
  }
}
