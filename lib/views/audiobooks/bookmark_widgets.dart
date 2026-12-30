import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/audiobook.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/sync/sync_manager.dart';
import 'package:jukebox_core/utils/text_direction.dart';

import 'package:jukebox/player/audiobook_kind.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/services/audiobook_service.dart';
import 'package:jukebox/utils/app_toast.dart';
import 'package:jukebox/utils/audiobook_format.dart';
import 'package:jukebox/views/audiobooks/audiobook_actions.dart';
import 'package:jukebox/widgets/context_menu.dart';

/// Asks for a bookmark's note, starting from [initial]. Answers what was
/// typed, blank for no note, or null when cancelled.
Future<String?> askBookmarkNote(
  BuildContext context, {
  required String title,
  required String confirm,
  String? initial,
}) => showDialog<String>(
  context: context,
  builder: (_) =>
      _NoteDialog(title: title, confirm: confirm, initial: initial ?? ''),
);

class _NoteDialog extends StatefulWidget {
  final String title;
  final String confirm;
  final String initial;

  const _NoteDialog({
    required this.title,
    required this.confirm,
    required this.initial,
  });

  @override
  State<_NoteDialog> createState() => _NoteDialogState();
}

class _NoteDialogState extends State<_NoteDialog> {
  late final TextEditingController _text = TextEditingController(
    text: widget.initial,
  );

  @override
  void initState() {
    super.initState();
    _text.addListener(_onChanged);
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _onChanged() => setState(() {});

  void _save() => Navigator.of(context).pop(_text.text);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        controller: _text,
        // Typing a note is optional, so the keyboard stays down for a
        // bookmark saved with a single tap; an edit is there to type.
        autofocus: widget.initial.isNotEmpty,
        textDirection: detectTextDirection(_text.text),
        minLines: 1,
        maxLines: 4,
        maxLength: 2000,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _save(),
        decoration: InputDecoration(
          labelText: m.audiobooks.bookmarkNote,
          hintText: m.audiobooks.bookmarkNoteHint,
          counterText: '',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(m.common.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(widget.confirm)),
      ],
    );
  }
}

/// Bookmarks the spot the player is at in the book playing, after asking
/// for an optional note.
Future<void> bookmarkHere(
  BuildContext context,
  PlayerController player, {
  AudiobookService? service,
}) async {
  // Taken when asked, not once the note is in: the book plays on meanwhile.
  final place = player.bookPlace;
  if (place == null) return;
  final note = await askBookmarkNote(
    context,
    title: m.audiobooks.addBookmark,
    confirm: m.audiobooks.saveBookmark,
  );
  if (note == null) return;
  (service ?? AudiobookService.instance).addBookmark(
    place.bookId,
    fileIndex: place.fileIndex,
    positionMs: place.positionMs,
    note: note,
  );
  showAppToast(message: m.audiobooks.bookmarkAdded, kind: ToastKind.success);
}

/// Bookmarks the spot playing, for a book or a chapter of one; nothing for
/// anything else.
class BookmarkButton extends StatelessWidget {
  final PlayerController player;
  final AudiobookService? service;
  final Color? color;

  const BookmarkButton({
    super.key,
    required this.player,
    this.service,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    if (player.currentBookId == null) return const SizedBox.shrink();
    return IconButton(
      tooltip: m.audiobooks.addBookmark,
      color: color,
      onPressed: () => bookmarkHere(context, player, service: service),
      icon: const Icon(Icons.bookmark_add_outlined),
    );
  }
}

/// Edit note and Delete for [bookmark] in book [bookId]. Deleting offers to
/// undo.
List<ContextMenuAction> bookmarkMenuActions(
  BuildContext context,
  int bookId,
  AudiobookBookmark bookmark, {
  AudiobookService? service,
}) {
  final books = service ?? AudiobookService.instance;
  return [
    ContextMenuAction(
      icon: Icons.edit_note_rounded,
      label: m.audiobooks.editNote,
      onSelected: () async {
        final note = await askBookmarkNote(
          context,
          title: m.audiobooks.editNote,
          confirm: m.audiobooks.saveNote,
          initial: bookmark.note,
        );
        if (note == null) return;
        books.editBookmarkNote(bookId, bookmark, note);
      },
    ),
    ContextMenuAction(
      icon: Icons.delete_outline_rounded,
      label: m.audiobooks.deleteBookmark,
      destructive: true,
      onSelected: () {
        books.deleteBookmark(bookId, bookmark);
        showUndoToast(
          message: m.audiobooks.bookmarkDeleted,
          undoLabel: m.common.undo,
          onUndo: () async => books.restoreBookmark(bookId, bookmark),
        );
      },
    ),
  ];
}

/// One bookmark: the chapter it's in, where in the file, and its note. A tap
/// plays the book from it, when [onTap] is given.
class BookmarkTile extends StatelessWidget {
  final AudiobookDetails? details;
  final int bookId;
  final AudiobookBookmark bookmark;
  final AudiobookService? service;
  final VoidCallback? onTap;

  const BookmarkTile({
    super.key,
    required this.details,
    required this.bookId,
    required this.bookmark,
    this.service,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final info = details;
    final index = info?.chapterIndexAt(bookmark.fileIndex, bookmark.positionMs);
    final note = bookmark.note;
    final time = formatClock(bookmark.positionMs);
    List<ContextMenuAction> actions() =>
        bookmarkMenuActions(context, bookId, bookmark, service: service);
    return ContextMenuArea(
      actions: actions,
      child: ListTile(
        onTap: onTap,
        contentPadding: ContextMenuButton.tilePadding,
        leading: const Icon(Icons.bookmark_outline),
        title: Text(
          info == null || index == null ? time : bookChapterTitle(info, index),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: note == null
            ? null
            : Text(note, textDirection: detectTextDirection(note)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (info != null && index != null)
              Text(
                time,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ContextMenuButton(actions: actions),
          ],
        ),
      ),
    );
  }
}

/// The bookmarks of the book playing, as Now Playing's tab shows them: a tap
/// plays the book from one.
class BookmarkList extends StatefulWidget {
  final PlayerController player;
  final AudiobookService? service;

  /// Builds the bookmarks as a sliver, for a scroll view it shares with more.
  final bool sliver;

  const BookmarkList({super.key, required this.player, this.service})
    : sliver = false;

  const BookmarkList.sliver({super.key, required this.player, this.service})
    : sliver = true;

  @override
  State<BookmarkList> createState() => _BookmarkListState();
}

class _BookmarkListState extends State<BookmarkList> {
  late final AudiobookService _service =
      widget.service ?? AudiobookService.instance;
  final List<StreamSubscription<Object>> _subscriptions = [];

  /// The book whose bookmarks were last read from the server.
  int? _read;

  @override
  void initState() {
    super.initState();
    _subscriptions
      ..add(_service.bookmarkUpdates.listen(_onChanged))
      ..add(_service.updates.listen((d) => _onChanged(d.book.id)));
  }

  @override
  void dispose() {
    for (final s in _subscriptions) {
      unawaited(s.cancel());
    }
    super.dispose();
  }

  void _onChanged(int bookId) {
    if (mounted && bookId == widget.player.currentBookId) setState(() {});
  }

  /// Reads the book's bookmarks afresh once per book, as the page lists
  /// them only as last read.
  void _readOnce(int bookId) {
    if (_read == bookId) return;
    _read = bookId;
    if (!AuthService.instance.isLoggedIn || !SyncManager.instance.isOnline) {
      return;
    }
    unawaited(
      _service
          .fetchBookmarks(bookId)
          .then<void>(
            (_) {},
            onError: (Object e) => debugPrint('[BookmarkList] $e'),
          ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.player,
      builder: (context, _) {
        final bookId = widget.player.currentBookId;
        final List<Widget> rows;
        if (bookId == null) {
          rows = const [];
        } else {
          _readOnce(bookId);
          final details = _service.cachedDetails(bookId);
          final bookmarks = _service.cachedBookmarks(bookId) ?? const [];
          rows = bookmarks.isEmpty
              ? [_Empty(key: const ValueKey('no-bookmarks'))]
              : [
                  for (final b in bookmarks)
                    BookmarkTile(
                      key: ValueKey('bookmark-${b.id}'),
                      details: details,
                      bookId: bookId,
                      bookmark: b,
                      service: _service,
                      onTap: details == null
                          ? null
                          : () => playBookmark(
                              context,
                              details.book,
                              b,
                              details: details,
                              service: _service,
                            ),
                    ),
                ];
        }
        if (widget.sliver) return SliverList.list(children: rows);
        return ListView(children: rows);
      },
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(24, 24, 24, 24),
      child: Text(
        m.audiobooks.noBookmarks,
        textAlign: TextAlign.center,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
