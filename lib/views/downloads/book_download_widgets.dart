import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/audiobook.dart';

import 'package:jukebox/downloads/download_manager.dart';
import 'package:jukebox/services/audiobook_service.dart';
import 'package:jukebox/utils/app_toast.dart';
import 'package:jukebox/views/downloads/download_widgets.dart';
import 'package:jukebox/widgets/context_menu.dart';

/// Draws [builder] with book [bookId]'s download status, again each time it
/// changes. With no downloads on this host the status is always none.
class BookDownloadStatusBuilder extends StatelessWidget {
  final int bookId;
  final Widget Function(BuildContext context, BookDownloadStatus status)
  builder;

  /// The downloads followed; the app's own when not given.
  final DownloadManager? downloads;

  const BookDownloadStatusBuilder({
    super.key,
    required this.bookId,
    required this.builder,
    this.downloads,
  });

  @override
  Widget build(BuildContext context) {
    final downloads = this.downloads ?? DownloadManager.maybeInstance;
    if (downloads == null) return builder(context, BookDownloadStatus.none);
    return ValueListenableBuilder<BookDownloadStatus>(
      valueListenable: downloads.watchBook(bookId),
      builder: (context, status, _) => builder(context, status),
    );
  }
}

/// [status]' overall progress as the episodes' spinner draws it.
DownloadProgress bookSpinnerProgress(BookDownloadStatus status) {
  final fraction = status.fraction;
  return DownloadProgress(
    status.phase ?? DownloadPhase.queued,
    received: fraction == null ? 0 : (fraction * 1000).round(),
    total: fraction == null ? null : 1000,
  );
}

/// A book's download as a short label: how far it got, waiting, or how many
/// files failed.
String bookDownloadLabel(BookDownloadStatus status) {
  if (status.downloaded) return m.downloads.onDevice;
  if (status.failed) return m.downloads.filesFailed(status.failedCount);
  final fraction = status.fraction;
  return switch (status.phase) {
    DownloadPhase.waitingForWifi => m.downloads.waitingForWifi,
    DownloadPhase.downloading when fraction != null => m.downloads.percent(
      (fraction * 100).floor(),
    ),
    DownloadPhase.downloading => m.downloads.inProgress,
    _ =>
      fraction != null && fraction > 0
          ? m.downloads.percent((fraction * 100).floor())
          : m.downloads.queued,
  };
}

/// A round badge for a book cover's corner: a tick once the whole book is on
/// this device, a filling ring while it comes down.
class BookCoverDownloadBadge extends StatelessWidget {
  final int bookId;

  const BookCoverDownloadBadge({super.key, required this.bookId});

  @override
  Widget build(BuildContext context) => BookDownloadStatusBuilder(
    bookId: bookId,
    builder: (context, status) {
      if (!status.downloaded && !status.active) return const SizedBox.shrink();
      final cs = Theme.of(context).colorScheme;
      return Tooltip(
        message: bookDownloadLabel(status),
        child: Container(
          padding: const EdgeInsetsDirectional.all(4),
          decoration: BoxDecoration(
            color: cs.surface.withValues(alpha: 0.85),
            shape: BoxShape.circle,
          ),
          child: status.downloaded
              ? Icon(Icons.download_done_rounded, size: 16, color: cs.primary)
              : Padding(
                  padding: const EdgeInsetsDirectional.all(1),
                  child: DownloadSpinner(progress: bookSpinnerProgress(status)),
                ),
        ),
      );
    },
  );
}

/// [bookId]'s details, which downloading it needs: as last read, or from the
/// server.
Future<AudiobookDetails?> _detailsFor(
  int bookId,
  AudiobookService service,
) async {
  final cached = service.cachedDetails(bookId);
  if (cached != null) return cached;
  try {
    return await service.fetchDetails(bookId);
  } catch (e) {
    debugPrint('[downloads] book $bookId not read: $e');
    return null;
  }
}

/// Starts bringing [details]' book down, or what's missing of it.
void startBookDownload(AudiobookDetails details, {AudiobookService? service}) {
  final downloads = DownloadManager.maybeInstance;
  if (downloads == null) return;
  final books = service ?? AudiobookService.instance;
  unawaited(
    downloads.downloadBook(details, coverUrl: books.coverUrl(details.book)),
  );
  showAppToast(message: m.downloads.started);
}

Future<void> removeBookDownload(BuildContext context, int bookId) async {
  final downloads = DownloadManager.maybeInstance;
  if (downloads == null) return;
  if (!await confirmRemoveBookDownload(context)) return;
  await downloads.removeBook(bookId);
  showAppToast(message: m.downloads.removed);
}

/// The menu entry that fits book [bookId]'s download now: download it, try
/// it again, stop it coming, or delete it. Null on a host without downloads.
ContextMenuAction? bookDownloadMenuAction(
  BuildContext context,
  int bookId, {
  AudiobookService? service,
}) {
  final downloads = DownloadManager.maybeInstance;
  if (downloads == null) return null;
  final books = service ?? AudiobookService.instance;
  final status = downloads.bookStatusOf(bookId);
  if (status.downloaded) {
    return ContextMenuAction(
      icon: Icons.delete_outline_rounded,
      label: m.downloads.removeDownload,
      destructive: true,
      onSelected: () => removeBookDownload(context, bookId),
    );
  }
  if (status.active) {
    return ContextMenuAction(
      icon: Icons.close_rounded,
      label: m.downloads.cancelDownload,
      onSelected: () => downloads.removeBook(bookId),
    );
  }
  return ContextMenuAction(
    icon: Icons.download_rounded,
    label: status.failed ? m.downloads.retryDownload : m.downloads.download,
    onSelected: () async {
      if (status.failed) {
        downloads.retryBook(bookId);
        showAppToast(message: m.downloads.started);
        return;
      }
      final details = await _detailsFor(bookId, books);
      if (details == null) {
        showAppToast(
          message: m.audiobooks.bookLoadFailed,
          kind: ToastKind.error,
        );
        return;
      }
      startBookDownload(details, service: books);
    },
  );
}

/// Download, cancel with how far it got, try again, or delete as a button,
/// for a book's page. Disabled until [details] are in.
class BookDownloadButton extends StatelessWidget {
  final int bookId;
  final AudiobookDetails? details;
  final AudiobookService? service;

  const BookDownloadButton({
    super.key,
    required this.bookId,
    required this.details,
    this.service,
  });

  @override
  Widget build(BuildContext context) {
    final downloads = DownloadManager.maybeInstance;
    if (downloads == null) return const SizedBox.shrink();
    return BookDownloadStatusBuilder(
      bookId: bookId,
      builder: (context, status) {
        if (status.downloaded) {
          return OutlinedButton.icon(
            onPressed: () => removeBookDownload(context, bookId),
            icon: const Icon(Icons.delete_outline_rounded),
            label: Text(m.downloads.removeDownload),
          );
        }
        if (status.active) {
          final fraction = status.fraction;
          return OutlinedButton.icon(
            onPressed: () => downloads.removeBook(bookId),
            icon: DownloadSpinner(
              progress: bookSpinnerProgress(status),
              size: 18,
            ),
            label: Text(
              fraction != null && fraction > 0
                  ? '${m.downloads.cancelDownload} · '
                        '${m.downloads.percent((fraction * 100).floor())}'
                  : m.downloads.cancelDownload,
            ),
          );
        }
        if (status.failed) {
          return OutlinedButton.icon(
            onPressed: () => downloads.retryBook(bookId),
            icon: const Icon(Icons.refresh_rounded),
            label: Text(m.downloads.retryDownload),
          );
        }
        final loaded = details;
        return OutlinedButton.icon(
          onPressed: loaded == null
              ? null
              : () => startBookDownload(loaded, service: service),
          icon: const Icon(Icons.download_rounded),
          label: Text(m.downloads.download),
        );
      },
    );
  }
}
