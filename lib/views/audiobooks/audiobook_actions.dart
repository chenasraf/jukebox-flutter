import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/audiobook.dart';
import 'package:jukebox_core/models/playlist.dart';

import 'package:jukebox/player/audiobook_kind.dart';
import 'package:jukebox/player/playable.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/services/audiobook_service.dart';
import 'package:jukebox/utils/app_toast.dart';
import 'package:jukebox/views/downloads/book_download_widgets.dart';
import 'package:jukebox/views/player/player_scope.dart';
import 'package:jukebox/views/playlists/add_to_playlist.dart';
import 'package:jukebox/widgets/context_menu.dart';

/// [book]'s files and chapters, which playing it needs and the lists don't
/// carry: as last read when they have been, from the server otherwise.
Future<AudiobookDetails?> _detailsOf(
  Audiobook book,
  AudiobookService service,
) async {
  final cached = service.cachedDetails(book.id);
  if (cached != null) return cached;
  try {
    return await service.fetchDetails(book.id);
  } catch (e) {
    debugPrint('[audiobooks] ${book.id} not read: $e');
    return null;
  }
}

/// [details]' book as the player has it.
Playable bookItem(AudiobookDetails details, AudiobookService service) =>
    bookPlayable(details, cover: service.coverUrl(details.book));

Playable chapterItem(
  AudiobookDetails details,
  int index,
  AudiobookService service,
) => chapterPlayable(details, index, cover: service.coverUrl(details.book));

AudiobookKind? _kindOf(PlayerController player) {
  final kind = player.kinds[PlayableKind.audiobook];
  return kind is AudiobookKind ? kind : null;
}

/// Plays [book]: from [at] into it when given, from the chapter at [chapter]
/// when given, from its top when [fromStart], and otherwise from where the
/// listener left it on any device. A book already playing carries on in the
/// queue it is in.
Future<void> playBook(
  BuildContext context,
  Audiobook book, {
  AudiobookDetails? details,
  AudiobookService? service,
  int? chapter,
  bool fromStart = false,
  Duration? at,
}) async {
  final player = PlayerScope.read(context);
  if (player == null) return;
  final books = service ?? AudiobookService.instance;
  final loaded = details ?? await _detailsOf(book, books);
  if (loaded == null) {
    showAppToast(message: m.audiobooks.bookLoadFailed, kind: ToastKind.error);
    return;
  }
  final item = bookItem(loaded, books);
  final kind = _kindOf(player);
  final Duration? start =
      at ??
      (chapter != null && chapter < item.chapters.length
          ? PlayableTimeline(item).chapterStart(chapter)
          : fromStart
          ? Duration.zero
          : null);
  if (player.current?.key == item.key) {
    if (start != null) {
      await player.seek(start);
    } else if (!player.isPlaying) {
      // Paused here, it may have been listened to further on another device
      // since.
      final resolve = kind?.startAt;
      if (resolve != null) {
        await player.seek(await resolve(item, player.position.value));
      }
    }
    await player.play();
    return;
  }
  if (start != null) kind?.requestStart(item, start);
  await player.playItem(item);
}

/// Plays [book] as a whole from [bookmark]: the book already playing seeks
/// there, a chapter of it playing on its own gives way to the book.
Future<void> playBookmark(
  BuildContext context,
  Audiobook book,
  AudiobookBookmark bookmark, {
  AudiobookDetails? details,
  AudiobookService? service,
}) async {
  final books = service ?? AudiobookService.instance;
  final loaded = details ?? await _detailsOf(book, books);
  if (!context.mounted) return;
  if (loaded == null) {
    showAppToast(message: m.audiobooks.bookLoadFailed, kind: ToastKind.error);
    return;
  }
  final at = bookPositionIn(
    bookItem(loaded, books),
    fileIndex: bookmark.fileIndex,
    positionMs: bookmark.positionMs,
  );
  await playBook(
    context,
    loaded.book,
    details: loaded,
    service: books,
    at: at ?? Duration.zero,
  );
}

Future<void> _queue(
  BuildContext context,
  Audiobook book,
  AudiobookService service, {
  required bool next,
}) async {
  final player = PlayerScope.read(context);
  if (player == null) return;
  final details = await _detailsOf(book, service);
  if (details == null) {
    showAppToast(message: m.audiobooks.bookLoadFailed, kind: ToastKind.error);
    return;
  }
  _enqueue(player, bookItem(details, service), next: next);
}

void _enqueue(PlayerController player, Playable item, {required bool next}) {
  if (next) {
    player.playNext(item);
    showAppToast(message: m.player.playingNext);
    return;
  }
  final queued = player.queue.any((e) => e.key == item.key);
  player.addToQueue(item);
  showAppToast(
    message: queued ? m.player.alreadyQueued : m.player.addedToQueue,
  );
}

/// Play, Play next and Add to queue for a book's card (only with a player
/// here), then adding it to a playlist and its download.
List<ContextMenuAction> bookMenuActions(
  BuildContext context,
  Audiobook book, {
  AudiobookService? service,
}) {
  final books = service ?? AudiobookService.instance;
  final download = bookDownloadMenuAction(context, book.id, service: books);
  // A playlist holds chapters, so the whole book goes in as all of them.
  final toPlaylist = addToPlaylistAction(context, () async {
    final details = await _detailsOf(book, books);
    if (details == null) {
      showAppToast(message: m.audiobooks.bookLoadFailed, kind: ToastKind.error);
      return null;
    }
    return [
      for (final c in details.chapters)
        PlaylistItemRef.chapter(book.id, c.position),
    ];
  });
  if (PlayerScope.read(context) == null) return [toPlaylist, ?download];
  return [
    ContextMenuAction(
      icon: Icons.play_arrow_rounded,
      label: m.player.play,
      onSelected: () => unawaited(playBook(context, book, service: books)),
    ),
    ContextMenuAction(
      icon: Icons.playlist_play_rounded,
      label: m.player.playNext,
      onSelected: () => unawaited(_queue(context, book, books, next: true)),
    ),
    ContextMenuAction(
      icon: Icons.playlist_add_rounded,
      label: m.player.addToQueue,
      onSelected: () => unawaited(_queue(context, book, books, next: false)),
    ),
    toPlaylist,
    ?download,
  ];
}

/// Play next and Add to queue for one chapter of a book, which queue that
/// chapter alone (only with a player here), then adding it to a playlist
/// and its listened marks.
List<ContextMenuAction> chapterMenuActions(
  BuildContext context,
  AudiobookDetails details,
  int index, {
  AudiobookService? service,
}) {
  final player = PlayerScope.read(context);
  final books = service ?? AudiobookService.instance;
  return [
    if (player != null) ...[
      ContextMenuAction(
        icon: Icons.playlist_play_rounded,
        label: m.player.playNext,
        onSelected: () =>
            _enqueue(player, chapterItem(details, index, books), next: true),
      ),
      ContextMenuAction(
        icon: Icons.playlist_add_rounded,
        label: m.player.addToQueue,
        onSelected: () =>
            _enqueue(player, chapterItem(details, index, books), next: false),
      ),
    ],
    addToPlaylistAction(
      context,
      () => [
        PlaylistItemRef.chapter(
          details.book.id,
          details.chapters[index].position,
        ),
      ],
    ),
    ...chapterListenedActions(details, index, service: books),
  ];
}

/// Mark as listened or not, and Mark as listened up to here, for chapter
/// [index] of [details]' book, as the web offers them.
List<ContextMenuAction> chapterListenedActions(
  AudiobookDetails details,
  int index, {
  AudiobookService? service,
}) {
  final chapter = details.chapters[index];
  return chapterMarkActions(
    details.book.id,
    chapter.position,
    listened: details.isListened(chapter),
    service: service,
  );
}

/// The listened marks for chapter [position] of book [bookId]: those that
/// change it from [listened], or all of them when that isn't known.
List<ContextMenuAction> chapterMarkActions(
  int bookId,
  int position, {
  bool? listened,
  AudiobookService? service,
}) {
  final books = service ?? AudiobookService.instance;
  return [
    if (listened != true)
      ContextMenuAction(
        icon: Icons.check_rounded,
        label: m.audiobooks.markListened,
        onSelected: () => books.markListened(bookId, position, listened: true),
      ),
    ContextMenuAction(
      icon: Icons.done_all_rounded,
      label: m.audiobooks.markListenedUpToHere,
      onSelected: () =>
          books.markListened(bookId, position, listened: true, upToHere: true),
    ),
    if (listened != false)
      ContextMenuAction(
        icon: Icons.undo_rounded,
        label: m.audiobooks.markNotListened,
        onSelected: () => books.markListened(bookId, position, listened: false),
      ),
  ];
}
