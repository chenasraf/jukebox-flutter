import 'dart:io';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/audiobook.dart';
import 'package:jukebox_core/services/api_client.dart';

import 'package:jukebox/downloads/stream_links.dart';
import 'package:jukebox/player/playable.dart';
import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/playback_settings.dart';
import 'package:jukebox/player/player_controller.dart';

/// Where file [fileIndex] of book [bookId] streams from on the server.
typedef BookStream = StreamSource Function(int bookId, int fileIndex);

StreamSource serverBookStream(int bookId, int fileIndex) {
  final api = ApiClient.instance;
  return (
    uri: api.buildUri('/audiobooks/$bookId/files/$fileIndex/stream'),
    headers: api.authHeaders,
  );
}

/// The ref a book's file streams and signs by: `bookId:fileIndex`.
String bookFileRef(int bookId, int fileIndex) => '$bookId:$fileIndex';

/// The book and file a [bookFileRef] names, or null for anything else.
({int bookId, int fileIndex})? parseBookFileRef(String ref) {
  final parts = ref.split(':');
  if (parts.length != 2) return null;
  final book = int.tryParse(parts[0]);
  final file = int.tryParse(parts[1]);
  if (book == null || file == null) return null;
  return (bookId: book, fileIndex: file);
}

/// The id of a single chapter played on its own, apart from its book's.
String chapterClipId(int bookId, int chapterPosition) =>
    '$bookId/$chapterPosition';

/// Whether [item] is one chapter of a book rather than the whole book.
bool isChapterClip(Playable item) =>
    item.kind == PlayableKind.audiobook && item.id.contains('/');

/// The book an audiobook item belongs to, the whole book or a chapter of it.
int? bookIdOf(Playable? item) {
  if (item == null || item.kind != PlayableKind.audiobook) return null;
  return int.tryParse(item.id.split('/').first);
}

/// A chapter's title, or its number in the book when it has none.
String bookChapterTitle(AudiobookDetails details, int index) =>
    details.chapters[index].title ?? m.audiobooks.chapterNumber(index + 1);

/// How long each of the book's files plays, from the chapters in it: the
/// server measures files the same way, so a position saved near a file's end
/// lands where it reads it.
Map<int, Duration> _fileLengths(AudiobookDetails details) {
  final lengths = <int, int>{};
  for (final c in details.chapters) {
    lengths[c.fileIndex] = (lengths[c.fileIndex] ?? 0) + c.durationMs;
  }
  return {
    for (final e in lengths.entries)
      if (e.value > 0) e.key: Duration(milliseconds: e.value),
  };
}

/// [details]' book as one item: every file in order, with their lengths and
/// the book's chapters placed in them.
Playable bookPlayable(AudiobookDetails details, {String? cover}) {
  final book = details.book;
  final lengths = _fileLengths(details);
  final indexes = details.fileIndexes;
  final place = {for (var i = 0; i < indexes.length; i++) indexes[i]: i};
  return Playable(
    kind: PlayableKind.audiobook,
    id: '${book.id}',
    title: book.title,
    subtitle: book.author,
    cover: cover,
    duration: book.duration > 0 ? Duration(seconds: book.duration) : null,
    files: [
      for (final index in indexes)
        PlayableFile(
          ref: bookFileRef(book.id, index),
          duration: lengths[index],
        ),
    ],
    chapters: [
      for (var i = 0; i < details.chapters.length; i++)
        PlayableChapter(
          title: bookChapterTitle(details, i),
          fileIndex: place[details.chapters[i].fileIndex] ?? 0,
          start: Duration(milliseconds: details.chapters[i].startMs),
          end: details.chapters[i].durationMs > 0
              ? Duration(
                  milliseconds:
                      details.chapters[i].startMs +
                      details.chapters[i].durationMs,
                )
              : null,
        ),
    ],
  );
}

/// Chapter [index] of [details]' book on its own: the stretch of its file it
/// covers, which saves its place to the book as it plays.
Playable chapterPlayable(AudiobookDetails details, int index, {String? cover}) {
  final book = details.book;
  final chapter = details.chapters[index];
  final author = book.author;
  return Playable(
    kind: PlayableKind.audiobook,
    id: chapterClipId(book.id, chapter.position),
    title: bookChapterTitle(details, index),
    subtitle: author == null ? book.title : '${book.title} · $author',
    cover: cover,
    duration: chapter.durationMs > 0
        ? Duration(milliseconds: chapter.durationMs)
        : null,
    files: [
      PlayableFile(
        ref: bookFileRef(book.id, chapter.fileIndex),
        duration: _fileLengths(details)[chapter.fileIndex],
        start: Duration(milliseconds: chapter.startMs),
        end: chapter.durationMs > 0
            ? Duration(milliseconds: chapter.startMs + chapter.durationMs)
            : null,
      ),
    ],
  );
}

/// How the player plays audiobooks: each file from its download when this
/// device has one, otherwise from the server's stream by its
/// `bookId:fileIndex`, signed by the same for a receiver; skips by the
/// audiobook intervals; starts where the book was left; saves the place in
/// the book as it plays; and keeps a speed per book.
class AudiobookKind extends PlayableKindSupport {
  AudiobookKind({
    BookStream stream = serverBookStream,
    File? Function(int bookId, int fileIndex)? downloaded,
    Future<SignedLink> Function(String kind, String item) sign = signStreamLink,
    this.startFrom,
    this.reporter,
    this.speeds,
  }) : _stream = stream,
       _downloaded = downloaded,
       _sign = sign;

  final BookStream _stream;
  final File? Function(int bookId, int fileIndex)? _downloaded;
  final Future<SignedLink> Function(String kind, String item) _sign;

  @override
  Future<SignedLink> sign(Playable item, int file) =>
      _sign(kind.name, item.files[file].ref);

  /// Asked where a book opened afresh starts.
  StartAt? startFrom;

  final Map<String, Duration> _requested = {};

  /// Opens [item] at [at] the next time it starts afresh, in place of asking
  /// [startFrom]: a chapter picked from the book's list, or the book from
  /// its top again.
  void requestStart(Playable item, Duration at) => _requested[item.key] = at;

  @override
  StartAt? get startAt => (item, saved) async {
    final asked = _requested.remove(item.key);
    if (asked != null) return asked;
    final resolve = startFrom;
    return resolve == null ? saved : resolve(item, saved);
  };

  @override
  PlaybackReporter? reporter;

  @override
  SpeedMemory? speeds;

  @override
  PlayableKind get kind => PlayableKind.audiobook;

  @override
  StreamSource locate(Playable item, int file) {
    final ref = parseBookFileRef(item.files[file].ref);
    if (ref == null) throw ArgumentError('${item.key} is no book file');
    final kept = _downloaded?.call(ref.bookId, ref.fileIndex);
    if (kept != null) return (uri: kept.uri, headers: const <String, String>{});
    return _stream(ref.bookId, ref.fileIndex);
  }

  @override
  SkipIntervals skips(SkipSettings settings) => settings.audiobook;

  @override
  bool downloadable(Playable item) => true;
}

/// A place in a book: a file of it, and a position within that file.
typedef BookPlaceRef = ({int bookId, int fileIndex, int positionMs});

/// Where in [item] — a book, or a chapter of one — the place [positionMs]
/// into book file [fileIndex] lies, measured from the item's start; null
/// when the item doesn't hold that file.
Duration? bookPositionIn(
  Playable item, {
  required int fileIndex,
  required int positionMs,
}) {
  final file = item.files.indexWhere(
    (f) => parseBookFileRef(f.ref)?.fileIndex == fileIndex,
  );
  if (file < 0) return null;
  return PlayableTimeline(item).wholePosition(
    file,
    Duration(milliseconds: positionMs) - item.files[file].start,
  );
}

/// The book file and the position within it that lie [whole] into [item],
/// read on [line] (the item's own when not given); the reverse of
/// [bookPositionIn]. Null for an item that is no book.
BookPlaceRef? bookPlaceIn(
  Playable item,
  Duration whole, {
  PlayableTimeline? line,
}) {
  if (item.files.isEmpty) return null;
  final timeline = line ?? PlayableTimeline(item);
  final (file, within) = timeline.locate(whole);
  final ref = parseBookFileRef(item.files[file].ref);
  if (ref == null) return null;
  final at = timeline.filePosition(file, within);
  return (
    bookId: ref.bookId,
    fileIndex: ref.fileIndex,
    positionMs: at.isNegative ? 0 : at.inMilliseconds,
  );
}

/// The player's calls for books.
extension PlayerAudiobooks on PlayerController {
  /// The book playing, whole or one chapter of it.
  int? get currentBookId => bookIdOf(current);

  /// Where the player is in the book playing, whole or one chapter of it, or
  /// null when no book plays.
  BookPlaceRef? get bookPlace {
    final item = current;
    if (item == null || bookIdOf(item) == null) return null;
    return bookPlaceIn(item, position.value, line: timeline);
  }

  /// Whether [bookId] is the item playing as a whole book.
  bool isCurrentBook(int bookId) {
    final item = current;
    return item != null && !isChapterClip(item) && bookIdOf(item) == bookId;
  }

  bool isBookQueued(int bookId) =>
      queue.any((item) => !isChapterClip(item) && bookIdOf(item) == bookId);
}
