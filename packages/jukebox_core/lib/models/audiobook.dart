/// This close to the end a book counts as finished, as the web app judges it:
/// closing credits rarely get played out.
const int kBookFinishedWithinMs = 30000;

/// The longest step forward between two saves of a place in a book that the
/// server reads as listening rather than a seek: chapters a step this long or
/// shorter carries past count as listened.
const int kListenedStepMs = 90000;

/// An audiobook in the user's library, as `GET /audiobooks` lists it.
class Audiobook {
  final int id;
  final String title;
  final String? author;
  final String? narrator;
  final String? series;

  /// The book's place in its series as the files tag it: usually a number
  /// ("2", "2.5"), but free text.
  final String? seriesIndex;

  /// Length of the whole book, in seconds.
  final int duration;
  final bool hasCover;

  /// How far into the book the user is, in milliseconds from its start, or
  /// null when they have never started it.
  final int? progressMs;
  final String? folderPath;

  /// When the place in the book was last saved, from any device, in unix
  /// seconds, or null when it was never started or the server doesn't say.
  final int? progressUpdated;

  /// When the book first appeared in the library, in unix seconds, or null
  /// when that isn't known.
  final int? added;

  const Audiobook({
    required this.id,
    required this.title,
    this.author,
    this.narrator,
    this.series,
    this.seriesIndex,
    this.duration = 0,
    this.hasCover = false,
    this.progressMs,
    this.folderPath,
    this.progressUpdated,
    this.added,
  });

  factory Audiobook.fromJson(Map<String, dynamic> json) => Audiobook(
    id: _int(json['id']) ?? 0,
    title: json['title'] as String? ?? '',
    author: _text(json['author']),
    narrator: _text(json['narrator']),
    series: _text(json['series']),
    seriesIndex: _text(json['seriesIndex']?.toString()),
    duration: _int(json['duration']) ?? 0,
    hasCover: json['hasCover'] == true,
    progressMs: _int(json['progressMs']),
    folderPath: json['folderPath'] as String?,
    progressUpdated: _int(json['progressUpdated']),
    added: _int(json['added']),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'author': author,
    'narrator': narrator,
    'series': series,
    'seriesIndex': seriesIndex,
    'duration': duration,
    'hasCover': hasCover,
    'progressMs': progressMs,
    'folderPath': folderPath,
    'progressUpdated': progressUpdated,
    'added': added,
  };

  int get durationMs => duration * 1000;

  Audiobook copyWith({int? progressMs, int? added}) => Audiobook(
    id: id,
    title: title,
    author: author,
    narrator: narrator,
    series: series,
    seriesIndex: seriesIndex,
    duration: duration,
    hasCover: hasCover,
    progressMs: progressMs ?? this.progressMs,
    folderPath: folderPath,
    progressUpdated: progressUpdated,
    added: added ?? this.added,
  );

  /// Listened to its end, or near enough.
  bool get finished {
    final at = progressMs;
    return at != null &&
        duration > 0 &&
        at >= durationMs - kBookFinishedWithinMs;
  }

  /// Started and not finished.
  bool get inProgress => (progressMs ?? 0) > 0 && !finished;

  /// How far through the book the user is, from 0 to 1, or null when they
  /// never started it or its length is unknown.
  double? get progress {
    final at = progressMs;
    if (at == null || duration <= 0) return null;
    return (at / durationMs).clamp(0.0, 1.0);
  }

  /// Milliseconds left to listen to, or null when the book isn't in progress.
  int? get remainingMs {
    if (!inProgress) return null;
    final left = durationMs - progressMs!;
    return left < 0 ? 0 : left;
  }
}

/// One of a book's audio files, numbered in reading order.
class AudiobookFile {
  final int index;
  final String name;

  const AudiobookFile({required this.index, required this.name});

  factory AudiobookFile.fromJson(Map<String, dynamic> json) => AudiobookFile(
    index: _int(json['index']) ?? 0,
    name: json['name'] as String? ?? '',
  );

  Map<String, dynamic> toJson() => {'index': index, 'name': name};
}

/// A chapter, pointing at the stretch of one of the book's files it covers.
class AudiobookChapter {
  /// The chapter's number in the book, which listened marks refer to.
  final int position;
  final String? title;
  final int fileIndex;

  /// Where the chapter starts within its file, in milliseconds.
  final int startMs;
  final int durationMs;

  const AudiobookChapter({
    required this.position,
    this.title,
    required this.fileIndex,
    required this.startMs,
    required this.durationMs,
  });

  factory AudiobookChapter.fromJson(Map<String, dynamic> json) =>
      AudiobookChapter(
        position: _int(json['position']) ?? 0,
        title: _text(json['title']),
        fileIndex: _int(json['fileIndex']) ?? 0,
        startMs: _int(json['startMs']) ?? 0,
        durationMs: _int(json['durationMs']) ?? 0,
      );

  Map<String, dynamic> toJson() => {
    'position': position,
    'title': title,
    'fileIndex': fileIndex,
    'startMs': startMs,
    'durationMs': durationMs,
  };
}

/// Where the user is in a book, saved the way the web app reads it: a file
/// and a position in it.
class AudiobookProgress {
  final int fileIndex;
  final int positionMs;

  /// The same place measured from the start of the book.
  final int bookPositionMs;

  /// When it was saved, in unix seconds.
  final int updated;

  const AudiobookProgress({
    required this.fileIndex,
    required this.positionMs,
    required this.bookPositionMs,
    required this.updated,
  });

  factory AudiobookProgress.fromJson(Map<String, dynamic> json) =>
      AudiobookProgress(
        fileIndex: _int(json['fileIndex']) ?? 0,
        positionMs: _int(json['positionMs']) ?? 0,
        bookPositionMs: _int(json['bookPositionMs']) ?? 0,
        updated: _int(json['updated']) ?? 0,
      );

  Map<String, dynamic> toJson() => {
    'fileIndex': fileIndex,
    'positionMs': positionMs,
    'bookPositionMs': bookPositionMs,
    'updated': updated,
  };
}

/// Whether the user hasn't started a book, has finished it, or is somewhere
/// in one of its chapters.
sealed class BookListeningState {
  const BookListeningState();
}

class BookNotStarted extends BookListeningState {
  const BookNotStarted();
}

class BookFinished extends BookListeningState {
  const BookFinished();
}

class BookStarted extends BookListeningState {
  /// Index into the book's chapter list, not the chapter's [position].
  final int chapterIndex;

  /// How far into that chapter the user is.
  final int chapterOffsetMs;

  const BookStarted({
    required this.chapterIndex,
    required this.chapterOffsetMs,
  });
}

/// One book with its files, chapters, the user's place in it and the chapters
/// they have listened to, as `GET /audiobooks/{id}` answers.
class AudiobookDetails {
  final Audiobook book;
  final List<AudiobookFile> files;

  /// In book order.
  final List<AudiobookChapter> chapters;
  final AudiobookProgress? progress;

  /// The [AudiobookChapter.position]s of the chapters listened to.
  final Set<int> listened;

  const AudiobookDetails({
    required this.book,
    this.files = const [],
    this.chapters = const [],
    this.progress,
    this.listened = const {},
  });

  factory AudiobookDetails.fromJson(Map<String, dynamic> json) =>
      AudiobookDetails(
        book: Audiobook.fromJson(
          (json['book'] as Map?)?.cast<String, dynamic>() ?? const {},
        ),
        files: [
          for (final f in (json['files'] as List?) ?? const [])
            if (f is Map) AudiobookFile.fromJson(f.cast<String, dynamic>()),
        ],
        chapters: [
          for (final c in (json['chapters'] as List?) ?? const [])
            if (c is Map) AudiobookChapter.fromJson(c.cast<String, dynamic>()),
        ],
        progress: json['progress'] is Map
            ? AudiobookProgress.fromJson(
                (json['progress'] as Map).cast<String, dynamic>(),
              )
            : null,
        listened: {
          for (final p in (json['listened'] as List?) ?? const []) ?_int(p),
        },
      );

  Map<String, dynamic> toJson() => {
    'book': book.toJson(),
    'files': [for (final f in files) f.toJson()],
    'chapters': [for (final c in chapters) c.toJson()],
    'progress': progress?.toJson(),
    'listened': listened.toList()..sort(),
  };

  AudiobookDetails copyWith({
    Audiobook? book,
    AudiobookProgress? progress,
    Set<int>? listened,
  }) => AudiobookDetails(
    book: book ?? this.book,
    files: files,
    chapters: chapters,
    progress: progress ?? this.progress,
    listened: listened ?? this.listened,
  );

  bool isListened(AudiobookChapter chapter) =>
      listened.contains(chapter.position);

  /// The index of every file the book plays from, in reading order: those
  /// listed, and any a chapter points at.
  List<int> get fileIndexes => {
    for (final f in files) f.index,
    for (final c in chapters) c.fileIndex,
  }.toList()..sort();

  /// [positionMs] into file [fileIndex], measured from the start of the book
  /// the way the server measures it: each file as long as its chapters.
  int bookPositionOf(int fileIndex, int positionMs) {
    var before = 0;
    for (final c in chapters) {
      if (c.fileIndex < fileIndex) before += c.durationMs;
    }
    return before + positionMs;
  }

  /// The file and the position in it that lie [bookPositionMs] from the start
  /// of the book; the reverse of [bookPositionOf]. A place past the end lands
  /// at the end of the last file.
  ({int fileIndex, int positionMs}) placeAt(int bookPositionMs) {
    final lengths = <int, int>{};
    for (final c in chapters) {
      lengths[c.fileIndex] = (lengths[c.fileIndex] ?? 0) + c.durationMs;
    }
    final at = bookPositionMs < 0 ? 0 : bookPositionMs;
    final indexes = lengths.keys.toList()..sort();
    if (indexes.isEmpty) return (fileIndex: 0, positionMs: at);
    var offset = 0;
    for (final index in indexes) {
      final length = lengths[index]!;
      if (at < offset + length) {
        return (fileIndex: index, positionMs: at - offset);
      }
      offset += length;
    }
    final last = indexes.last;
    return (fileIndex: last, positionMs: lengths[last]!);
  }

  /// Where chapter [index] ends, measured from the start of the book.
  int chapterEndMs(int index) {
    final c = chapters[index];
    return bookPositionOf(c.fileIndex, c.startMs + c.durationMs);
  }

  /// The [AudiobookChapter.position]s of the chapters a listener moving from
  /// [fromBookMs] to [toBookMs] played to their end, as the server judges a
  /// step between two saves: forward, by [kListenedStepMs] at most, past the
  /// chapter's end. In book order.
  List<int> chaptersPlayedThrough(int fromBookMs, int toBookMs) {
    if (toBookMs <= fromBookMs || toBookMs - fromBookMs > kListenedStepMs) {
      return const [];
    }
    return [
      for (var i = 0; i < chapters.length; i++)
        if (chapterEndMs(i) > fromBookMs && chapterEndMs(i) <= toBookMs)
          chapters[i].position,
    ];
  }

  /// These details once chapter [position] is marked [listened] (with every
  /// chapter before it, when [upToHere]), as the server marks it: a chapter
  /// marked listened also moves a place before its end to its end. [now] is
  /// in unix seconds.
  AudiobookDetails withListenedMark(
    int position, {
    required bool listened,
    bool upToHere = false,
    required int now,
  }) {
    final index = chapters.indexWhere((c) => c.position == position);
    if (index < 0) return this;
    if (!listened) {
      return copyWith(listened: {...this.listened}..remove(position));
    }
    final marked = {
      ...this.listened,
      if (upToHere)
        for (final c in chapters)
          if (c.position <= position) c.position,
      position,
    };
    final end = chapterEndMs(index);
    final at = progress;
    if (at != null && at.bookPositionMs >= end) {
      return copyWith(listened: marked);
    }
    final chapter = chapters[index];
    return copyWith(
      listened: marked,
      book: book.copyWith(progressMs: end),
      progress: AudiobookProgress(
        fileIndex: chapter.fileIndex,
        positionMs: chapter.startMs + chapter.durationMs,
        bookPositionMs: end,
        updated: now,
      ),
    );
  }

  /// Where the user is in the book, as the web app works it out from the
  /// saved progress.
  BookListeningState get listeningState {
    final at = progress;
    if (at == null) return const BookNotStarted();
    if (book.duration > 0 &&
        at.bookPositionMs >= book.durationMs - kBookFinishedWithinMs) {
      return const BookFinished();
    }
    final index = chapterIndexAt(at.fileIndex, at.positionMs);
    if (index == null) return const BookNotStarted();
    return BookStarted(
      chapterIndex: index,
      chapterOffsetMs: at.positionMs - chapters[index].startMs,
    );
  }

  /// The chapter holding [positionMs] into file [fileIndex]: the last one of
  /// that file starting at or before it, or the file's first chapter for a
  /// position ahead of them all. Null when no chapter is in that file.
  int? chapterIndexAt(int fileIndex, int positionMs) {
    int? found;
    for (var i = 0; i < chapters.length; i++) {
      final c = chapters[i];
      if (c.fileIndex != fileIndex) continue;
      if (found == null || c.startMs <= positionMs) found = i;
      if (c.startMs > positionMs) break;
    }
    return found;
  }
}

/// A place the user marked in a book.
class AudiobookBookmark {
  final int id;
  final int fileIndex;

  /// Position within the file, in milliseconds.
  final int positionMs;
  final String? note;

  /// When it was made, in unix seconds.
  final int created;

  const AudiobookBookmark({
    required this.id,
    required this.fileIndex,
    required this.positionMs,
    this.note,
    this.created = 0,
  });

  factory AudiobookBookmark.fromJson(Map<String, dynamic> json) =>
      AudiobookBookmark(
        id: _int(json['id']) ?? 0,
        fileIndex: _int(json['fileIndex']) ?? 0,
        positionMs: _int(json['positionMs']) ?? 0,
        note: _text(json['note']),
        created: _int(json['created']) ?? 0,
      );

  Map<String, dynamic> toJson() => {
    'id': id,
    'fileIndex': fileIndex,
    'positionMs': positionMs,
    'note': note,
    'created': created,
  };

  /// A bookmark made on this device that hasn't reached the server yet, and
  /// so goes by a temporary id.
  bool get pending => id < 0;

  AudiobookBookmark copyWith({int? id, String? note, int? created}) =>
      AudiobookBookmark(
        id: id ?? this.id,
        fileIndex: fileIndex,
        positionMs: positionMs,
        note: note ?? this.note,
        created: created ?? this.created,
      );

  /// The same bookmark with [note] as typed: trimmed, and none when blank.
  AudiobookBookmark withNote(String? note) => AudiobookBookmark(
    id: id,
    fileIndex: fileIndex,
    positionMs: positionMs,
    note: _text(note),
    created: created,
  );
}

/// [bookmarks] in book order, as the server lists them.
List<AudiobookBookmark> sortBookmarks(Iterable<AudiobookBookmark> bookmarks) {
  final list = bookmarks.toList();
  final indexed = [for (var i = 0; i < list.length; i++) (i, list[i])];
  indexed.sort((a, b) {
    final byFile = a.$2.fileIndex.compareTo(b.$2.fileIndex);
    if (byFile != 0) return byFile;
    final byPosition = a.$2.positionMs.compareTo(b.$2.positionMs);
    return byPosition != 0 ? byPosition : a.$1.compareTo(b.$1);
  });
  return [for (final e in indexed) e.$2];
}

int? _int(Object? v) => switch (v) {
  int i => i,
  num n => n.toInt(),
  String s => int.tryParse(s),
  _ => null,
};

String? _text(Object? v) {
  if (v is! String) return null;
  final t = v.trim();
  return t.isEmpty ? null : t;
}

/// The orders the Audiobooks section lists books in.
enum AudiobookSort {
  recentlyListened,
  title,
  author,
  recentlyAdded;

  String get id => name;

  static AudiobookSort fromId(String? id) => AudiobookSort.values.firstWhere(
    (s) => s.id == id,
    orElse: () => AudiobookSort.recentlyListened,
  );
}

/// Books to offer for continuing: started and not finished, the most recently
/// listened to first. [lastListened] maps a book's id to when its progress
/// was last saved; books it doesn't know keep the order they came in, after
/// the ones it does.
List<Audiobook> selectContinueBooks(
  Iterable<Audiobook> books, {
  Map<int, int> lastListened = const {},
}) {
  final picked = books.where((b) => b.inProgress).toList();
  return _stableSorted(
    picked,
    (a, b) => (lastListened[b.id] ?? 0).compareTo(lastListened[a.id] ?? 0),
  );
}

/// [books] in [sort].
///
/// Recently listened goes by [lastListened] where it knows the book, then
/// books with any progress before those never started, each by title.
/// Recently added puts the newest first, and books whose arrival isn't known
/// last, by title.
List<Audiobook> sortAudiobooks(
  Iterable<Audiobook> books,
  AudiobookSort sort, {
  Map<int, int> lastListened = const {},
}) {
  final list = books.toList();
  return switch (sort) {
    AudiobookSort.title => _stableSorted(list, _byTitle),
    AudiobookSort.author => _stableSorted(list, (a, b) {
      final byAuthor = _compareNullsLast(a.author, b.author);
      if (byAuthor != 0) return byAuthor;
      final bySeries = _compareNullsLast(a.series, b.series);
      if (bySeries != 0) return bySeries;
      final byIndex = compareSeriesIndex(a.seriesIndex, b.seriesIndex);
      return byIndex != 0 ? byIndex : _byTitle(a, b);
    }),
    AudiobookSort.recentlyListened => _stableSorted(list, (a, b) {
      final byRecency = (lastListened[b.id] ?? 0).compareTo(
        lastListened[a.id] ?? 0,
      );
      if (byRecency != 0) return byRecency;
      final aStarted = a.progressMs != null ? 0 : 1;
      final bStarted = b.progressMs != null ? 0 : 1;
      if (aStarted != bStarted) return aStarted - bStarted;
      return _byTitle(a, b);
    }),
    AudiobookSort.recentlyAdded => _stableSorted(list, (a, b) {
      final aAdded = a.added;
      final bAdded = b.added;
      if (aAdded != bAdded) {
        if (aAdded == null) return 1;
        if (bAdded == null) return -1;
        return bAdded.compareTo(aAdded);
      }
      return _byTitle(a, b);
    }),
  };
}

/// [book] as read afresh, keeping when [listed] says it arrived: details kept
/// from before the server told it, or along with a download, don't know.
Audiobook withListedArrival(Audiobook book, Audiobook listed) =>
    book.added == null && listed.added != null
    ? book.copyWith(added: listed.added)
    : book;

/// A series and its books in series order, or the books in no series when
/// [name] is null.
typedef AudiobookSeriesGroup = ({String? name, List<Audiobook> books});

/// Each series' books together, ordered by their place in it; the series by
/// name, and the books in no series last.
List<AudiobookSeriesGroup> groupBySeries(Iterable<Audiobook> books) {
  final bySeries = <String, List<Audiobook>>{};
  final standalone = <Audiobook>[];
  for (final b in books) {
    final s = b.series;
    if (s == null) {
      standalone.add(b);
    } else {
      bySeries.putIfAbsent(s, () => []).add(b);
    }
  }
  final names = bySeries.keys.toList()..sort(_compareText);
  return [
    for (final name in names)
      (
        name: name,
        books: _stableSorted(bySeries[name]!, (a, b) {
          final byIndex = compareSeriesIndex(a.seriesIndex, b.seriesIndex);
          return byIndex != 0 ? byIndex : _byTitle(a, b);
        }),
      ),
    if (standalone.isNotEmpty)
      (name: null, books: _stableSorted(standalone, _byTitle)),
  ];
}

/// Orders series indexes as numbers where both read as one ("2" before
/// "10", "2.5" between "2" and "3"), numbers before text, and books with no
/// index last.
int compareSeriesIndex(String? a, String? b) {
  if (a == null || b == null) {
    return a == null ? (b == null ? 0 : 1) : -1;
  }
  final na = double.tryParse(a.replaceAll(',', '.'));
  final nb = double.tryParse(b.replaceAll(',', '.'));
  if (na != null && nb != null) return na.compareTo(nb);
  if (na != null) return -1;
  if (nb != null) return 1;
  return _compareText(a, b);
}

/// The authors of [books], each once, in alphabetical order.
List<String> audiobookAuthors(Iterable<Audiobook> books) =>
    {for (final b in books) ?b.author}.toList()..sort(_compareText);

/// The books by [author], or every book when [author] is null.
List<Audiobook> filterByAuthor(Iterable<Audiobook> books, String? author) =>
    author == null
    ? books.toList()
    : books.where((b) => b.author == author).toList();

int _byTitle(Audiobook a, Audiobook b) {
  final byTitle = _compareText(a.title, b.title);
  return byTitle != 0 ? byTitle : a.id.compareTo(b.id);
}

int _compareText(String a, String b) {
  final folded = a.toLowerCase().compareTo(b.toLowerCase());
  return folded != 0 ? folded : a.compareTo(b);
}

int _compareNullsLast(String? a, String? b) {
  if (a == null || b == null) {
    return a == null ? (b == null ? 0 : 1) : -1;
  }
  return _compareText(a, b);
}

// List.sort isn't stable, and books that compare equal must keep the order
// they came in rather than shuffle between refreshes.
List<Audiobook> _stableSorted(
  List<Audiobook> list,
  int Function(Audiobook a, Audiobook b) compare,
) {
  final indexed = [for (var i = 0; i < list.length; i++) (i, list[i])];
  indexed.sort((a, b) {
    final c = compare(a.$2, b.$2);
    return c != 0 ? c : a.$1.compareTo(b.$1);
  });
  return [for (final e in indexed) e.$2];
}
