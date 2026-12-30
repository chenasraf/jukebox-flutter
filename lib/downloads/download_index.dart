import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:jukebox_core/models/audiobook.dart';
import 'package:jukebox_core/models/podcast.dart';

/// An episode kept on this device: where its file is, how big, when it came
/// down, and the episode as it was then, so it lists and plays with no
/// connection.
class DownloadEntry {
  final int episodeId;

  /// The audio file's name inside the account's downloads folder.
  final String fileName;
  final int size;
  final DateTime downloadedAt;
  final PodcastEpisode episode;

  /// The cover's file name inside the account's covers folder, once fetched.
  final String? coverFileName;

  const DownloadEntry({
    required this.episodeId,
    required this.fileName,
    required this.size,
    required this.downloadedAt,
    required this.episode,
    this.coverFileName,
  });

  DownloadEntry copyWith({PodcastEpisode? episode, String? coverFileName}) =>
      DownloadEntry(
        episodeId: episodeId,
        fileName: fileName,
        size: size,
        downloadedAt: downloadedAt,
        episode: episode ?? this.episode,
        coverFileName: coverFileName ?? this.coverFileName,
      );

  factory DownloadEntry.fromJson(Map<String, dynamic> json) => DownloadEntry(
    episodeId: (json['episode_id'] as num).toInt(),
    fileName: json['file'] as String,
    size: (json['size'] as num?)?.toInt() ?? 0,
    downloadedAt:
        DateTime.tryParse(json['downloaded_at'] as String? ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
    episode: PodcastEpisode.fromJson(json['episode'] as Map<String, dynamic>),
    coverFileName: json['cover'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'episode_id': episodeId,
    'file': fileName,
    'size': size,
    'downloaded_at': downloadedAt.toUtc().toIso8601String(),
    'episode': episode.toJson(),
    'cover': coverFileName,
  };
}

/// One of a downloaded book's files: its name in the account's downloads
/// folder and size once it is down, nothing before.
class BookFileDownload {
  final int index;
  final String? fileName;
  final int size;

  const BookFileDownload({required this.index, this.fileName, this.size = 0});

  bool get done => fileName != null;

  factory BookFileDownload.fromJson(Map<String, dynamic> json) =>
      BookFileDownload(
        index: (json['index'] as num).toInt(),
        fileName: json['file'] as String?,
        size: (json['size'] as num?)?.toInt() ?? 0,
      );

  Map<String, dynamic> toJson() => {
    'index': index,
    'file': fileName,
    'size': size,
  };
}

/// A book asked for on this device: the book as it was then, with its files,
/// chapters and place, so it lists and plays with no connection, and where
/// each of its files stands.
class BookDownload {
  final AudiobookDetails details;

  /// By file index, in reading order.
  final Map<int, BookFileDownload> files;
  final DateTime requestedAt;

  /// When its last file came down; null until then.
  final DateTime? downloadedAt;

  /// Where its cover is served, which the kept cover is found by.
  final String? coverUrl;

  /// The cover's file name inside the account's covers folder, once fetched.
  final String? coverFileName;

  const BookDownload({
    required this.details,
    required this.files,
    required this.requestedAt,
    this.downloadedAt,
    this.coverUrl,
    this.coverFileName,
  });

  /// [details]' book with none of its files down yet.
  factory BookDownload.requested(
    AudiobookDetails details, {
    required DateTime at,
    String? coverUrl,
  }) => BookDownload(
    details: details,
    files: {for (final i in details.fileIndexes) i: BookFileDownload(index: i)},
    requestedAt: at,
    coverUrl: coverUrl,
  );

  int get bookId => details.book.id;
  Audiobook get book => details.book;

  /// Every file is down.
  bool get complete => files.values.every((f) => f.done);

  int get doneCount => files.values.where((f) => f.done).length;

  /// The bytes its files that are down take.
  int get size => files.values.fold(0, (sum, f) => sum + f.size);

  /// The files still to come, in reading order.
  List<int> get missing => [
    for (final f in files.values)
      if (!f.done) f.index,
  ];

  BookDownload copyWith({
    AudiobookDetails? details,
    Map<int, BookFileDownload>? files,
    DateTime? downloadedAt,
    String? coverFileName,
  }) => BookDownload(
    details: details ?? this.details,
    files: files ?? this.files,
    requestedAt: requestedAt,
    downloadedAt: downloadedAt ?? this.downloadedAt,
    coverUrl: coverUrl,
    coverFileName: coverFileName ?? this.coverFileName,
  );

  /// This book with file [index] down as [fileName], [size] bytes.
  BookDownload withFile(int index, String fileName, int size) => copyWith(
    files: {
      ...files,
      index: BookFileDownload(index: index, fileName: fileName, size: size),
    },
  );

  factory BookDownload.fromJson(Map<String, dynamic> json) {
    final files = [
      for (final f in (json['files'] as List?) ?? const [])
        BookFileDownload.fromJson(f as Map<String, dynamic>),
    ]..sort((a, b) => a.index.compareTo(b.index));
    return BookDownload(
      details: AudiobookDetails.fromJson(
        json['details'] as Map<String, dynamic>,
      ),
      files: {for (final f in files) f.index: f},
      requestedAt:
          DateTime.tryParse(json['requested_at'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0, isUtc: true),
      downloadedAt: DateTime.tryParse(json['downloaded_at'] as String? ?? ''),
      coverUrl: json['cover_url'] as String?,
      coverFileName: json['cover'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'details': details.toJson(),
    'files': [for (final f in files.values) f.toJson()],
    'requested_at': requestedAt.toUtc().toIso8601String(),
    'downloaded_at': downloadedAt?.toUtc().toIso8601String(),
    'cover_url': coverUrl,
    'cover': coverFileName,
  };
}

/// One account's downloads on this device, kept in `index.json` in the
/// account's folder: the finished ones, and the ones asked for that haven't
/// finished, so those carry on after the app is closed and opened again.
class DownloadIndex {
  DownloadIndex(this.directory);

  /// The account's folder, which holds the audio files, the covers and the
  /// index itself.
  final Directory directory;

  final Map<int, DownloadEntry> _entries = {};
  final Map<int, PodcastEpisode> _pending = {};
  final Map<int, BookDownload> _books = {};
  Future<void> _writing = Future.value();

  File get _file => File('${directory.path}/index.json');

  Directory get coversDirectory => Directory('${directory.path}/covers');

  /// Newest download first.
  List<DownloadEntry> get entries {
    final list = _entries.values.toList()
      ..sort((a, b) => b.downloadedAt.compareTo(a.downloadedAt));
    return list;
  }

  DownloadEntry? operator [](int episodeId) => _entries[episodeId];

  bool contains(int episodeId) => _entries.containsKey(episodeId);

  bool get isEmpty => _entries.isEmpty;

  /// The bytes every kept file takes: episodes, and books' files that are
  /// down, finished books or not.
  int get totalBytes =>
      _entries.values.fold(0, (sum, e) => sum + e.size) +
      _books.values.fold(0, (sum, b) => sum + b.size);

  /// Every book asked for, finished or not, the most recently asked for
  /// first.
  List<BookDownload> get books {
    final list = _books.values.toList()
      ..sort((a, b) => b.requestedAt.compareTo(a.requestedAt));
    return list;
  }

  BookDownload? book(int bookId) => _books[bookId];

  void putBook(BookDownload book) {
    _books[book.bookId] = book;
    _save();
  }

  BookDownload? removeBook(int bookId) {
    final removed = _books.remove(bookId);
    if (removed != null) _save();
    return removed;
  }

  File fileOfBook(BookFileDownload file) =>
      File('${directory.path}/${file.fileName}');

  File? coverOfBook(BookDownload book) {
    final name = book.coverFileName;
    return name == null ? null : File('${coversDirectory.path}/$name');
  }

  /// Whether any episode or book still keeps the cover file [name].
  bool coverInUse(String name) =>
      _entries.values.any((e) => e.coverFileName == name) ||
      _books.values.any((b) => b.coverFileName == name);

  /// Episodes asked for and not yet down, in the order they were asked for.
  List<PodcastEpisode> get pending => List.unmodifiable(_pending.values);

  bool isPending(int episodeId) => _pending.containsKey(episodeId);

  File fileOf(DownloadEntry entry) =>
      File('${directory.path}/${entry.fileName}');

  File? coverOf(DownloadEntry entry) {
    final name = entry.coverFileName;
    return name == null ? null : File('${coversDirectory.path}/$name');
  }

  Future<void> load() async {
    _entries.clear();
    _pending.clear();
    _books.clear();
    try {
      if (!await _file.exists()) return;
      final json =
          jsonDecode(await _file.readAsString()) as Map<String, dynamic>;
      for (final e in (json['entries'] as List?) ?? const []) {
        final entry = DownloadEntry.fromJson(e as Map<String, dynamic>);
        _entries[entry.episodeId] = entry;
      }
      for (final e in (json['pending'] as List?) ?? const []) {
        final episode = PodcastEpisode.fromJson(e as Map<String, dynamic>);
        _pending[episode.id] = episode;
      }
      for (final b in (json['books'] as List?) ?? const []) {
        final book = BookDownload.fromJson(b as Map<String, dynamic>);
        _books[book.bookId] = book;
      }
    } catch (e) {
      debugPrint('[DownloadIndex] Not read: $e');
    }
  }

  void put(DownloadEntry entry) {
    _entries[entry.episodeId] = entry;
    _pending.remove(entry.episodeId);
    _save();
  }

  DownloadEntry? remove(int episodeId) {
    final removed = _entries.remove(episodeId);
    final wasPending = _pending.remove(episodeId) != null;
    if (removed != null || wasPending) _save();
    return removed;
  }

  void addPending(PodcastEpisode episode) {
    _pending[episode.id] = episode;
    _save();
  }

  void removePending(int episodeId) {
    if (_pending.remove(episodeId) != null) _save();
  }

  /// Puts fresher copies of episodes in place of the snapshots kept, for
  /// whichever of them are downloaded. Answers whether any changed.
  bool updateEpisodes(Iterable<PodcastEpisode> episodes) {
    var changed = false;
    for (final e in episodes) {
      final entry = _entries[e.id];
      if (entry == null) continue;
      _entries[e.id] = entry.copyWith(episode: e);
      changed = true;
    }
    if (changed) _save();
    return changed;
  }

  void clear() {
    _entries.clear();
    _pending.clear();
    _books.clear();
  }

  /// Completes once every change so far is on disk.
  Future<void> flush() => _writing;

  void _save() {
    final snapshot = jsonEncode({
      'version': 1,
      'entries': [for (final e in _entries.values) e.toJson()],
      'pending': [for (final e in _pending.values) e.toJson()],
      'books': [for (final b in _books.values) b.toJson()],
    });
    _writing = _writing.then((_) => _write(snapshot));
  }

  Future<void> _write(String contents) async {
    try {
      await directory.create(recursive: true);
      // Written aside and moved over, so a process killed mid-write leaves
      // the last whole index rather than half of one.
      final temp = File('${_file.path}.tmp');
      await temp.writeAsString(contents, flush: true);
      await temp.rename(_file.path);
    } catch (e) {
      debugPrint('[DownloadIndex] Not saved: $e');
    }
  }
}
