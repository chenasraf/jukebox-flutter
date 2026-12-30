import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/audiobook.dart';

import 'package:jukebox/downloads/download_index.dart';
import 'package:jukebox/downloads/download_manager.dart';
import 'package:jukebox/services/audiobook_service.dart';
import 'package:jukebox/utils/audiobook_format.dart';
import 'package:jukebox/views/audiobooks/audiobook_actions.dart';
import 'package:jukebox/views/audiobooks/audiobook_view.dart';
import 'package:jukebox/views/audiobooks/audiobook_widgets.dart';
import 'package:jukebox/views/downloads/book_download_widgets.dart';
import 'package:jukebox/views/downloads/download_widgets.dart';
import 'package:jukebox/views/podcasts/podcast_widgets.dart';
import 'package:jukebox/widgets/context_menu.dart';

class _BookThumb extends StatelessWidget {
  final Audiobook book;
  final AudiobookService service;

  const _BookThumb({required this.book, required this.service});

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 56,
    child: BookCover(book: book, service: service, radius: 8, iconSize: 24),
  );
}

/// What a book's file is called in a list: its name, or its number in the
/// book when it has none.
String _fileLabel(BookDownload record, int fileIndex) {
  final named = record.details.files
      .where((f) => f.index == fileIndex)
      .firstOrNull
      ?.name;
  if (named != null && named.isNotEmpty) return named;
  final place = record.files.keys.toList().indexOf(fileIndex);
  return m.downloads.fileNumber(place + 1);
}

/// A book on its way in Downloads: how far the whole of it got, how many
/// files are down, and each file coming down or failed with how far it got.
class PendingBookRow extends StatelessWidget {
  final DownloadManager downloads;
  final BookDownload record;
  final AudiobookService? service;

  const PendingBookRow({
    super.key,
    required this.downloads,
    required this.record,
    this.service,
  });

  @override
  Widget build(BuildContext context) => BookDownloadStatusBuilder(
    bookId: record.bookId,
    downloads: downloads,
    builder: _build,
  );

  Widget _build(BuildContext context, BookDownloadStatus status) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final current = status.record ?? record;
    final book = current.book;
    final showing = [
      for (final e in status.files.entries)
        if (e.value.phase == DownloadPhase.downloading ||
            e.value.phase == DownloadPhase.failed)
          e,
    ]..sort((a, b) => a.key.compareTo(b.key));
    return ListTile(
      leading: _BookThumb(
        book: book,
        service: service ?? AudiobookService.instance,
      ),
      title: Text(book.title, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (book.author != null)
            Text(
              book.author!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: muted,
            ),
          Text(
            [
              bookDownloadLabel(status),
              m.downloads.filesDone(current.doneCount, current.files.length),
            ].join(' · '),
            style: muted,
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: status.fraction,
              minHeight: 4,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
            ),
          ),
          for (final e in showing)
            Padding(
              padding: const EdgeInsetsDirectional.only(top: 4),
              child: Row(
                children: [
                  if (e.value.phase == DownloadPhase.failed)
                    Icon(
                      Icons.error_outline_rounded,
                      size: 12,
                      color: theme.colorScheme.error,
                    )
                  else
                    DownloadSpinner(progress: e.value, size: 12),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _fileLabel(current, e.key),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: muted,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(switch (e.value.phase) {
                    DownloadPhase.failed => m.downloads.failed,
                    _ => switch (e.value.fraction) {
                      final f? => m.downloads.percent((f * 100).floor()),
                      null => m.downloads.inProgress,
                    },
                  }, style: muted),
                ],
              ),
            ),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (status.failed)
            IconButton(
              tooltip: m.downloads.retryDownload,
              icon: const Icon(Icons.refresh_rounded),
              onPressed: () => downloads.retryBook(record.bookId),
            ),
          IconButton(
            tooltip: m.downloads.cancelDownload,
            icon: const Icon(Icons.close_rounded),
            onPressed: () => downloads.removeBook(record.bookId),
          ),
        ],
      ),
    );
  }
}

/// A whole book on this device in Downloads: the room it takes and how far
/// through it the listener is.
class DownloadedBookRow extends StatelessWidget {
  final DownloadManager downloads;
  final BookDownload record;
  final AudiobookService? service;

  const DownloadedBookRow({
    super.key,
    required this.downloads,
    required this.record,
    this.service,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final books = service ?? AudiobookService.instance;
    final book = record.book;
    final progress = book.progress;
    final meta = [
      formatBytes(record.size),
      if (book.finished) m.audiobooks.finished else ?formatBookTimeLeft(book),
    ].join(' · ');
    return ContextMenuArea(
      actions: () => bookMenuActions(context, book, service: books),
      child: ListTile(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => AudiobookView(book: book, service: books),
          ),
        ),
        leading: Opacity(
          opacity: book.finished ? 0.55 : 1,
          child: _BookThumb(book: book, service: books),
        ),
        title: Text(book.title, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (book.author != null)
              Text(
                book.author!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: muted,
              ),
            Text(meta, style: muted),
            if (progress != null && !book.finished) ...[
              const SizedBox(height: 6),
              EpisodeProgressBar(value: progress, height: 3),
            ],
          ],
        ),
        trailing: IconButton(
          tooltip: m.downloads.removeDownload,
          icon: const Icon(Icons.delete_outline_rounded),
          onPressed: () => removeBookDownload(context, record.bookId),
        ),
      ),
    );
  }
}
