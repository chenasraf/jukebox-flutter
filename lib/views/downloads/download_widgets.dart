import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/podcast.dart';

import 'package:jukebox/downloads/download_manager.dart';
import 'package:jukebox/utils/app_toast.dart';
import 'package:jukebox/views/podcasts/podcast_widgets.dart';
import 'package:jukebox/widgets/context_menu.dart';

/// A size on disk as people read it: "820 KB", "48.3 MB", "1.2 GB".
String formatBytes(int bytes) {
  const kb = 1024;
  const mb = kb * 1024;
  const gb = mb * 1024;
  if (bytes >= gb) {
    return m.downloads.sizeGigabytes(NumberFormat('0.0#').format(bytes / gb));
  }
  if (bytes >= mb) {
    final value = bytes / mb;
    return m.downloads.sizeMegabytes(
      NumberFormat(value >= 100 ? '0' : '0.0').format(value),
    );
  }
  return m.downloads.sizeKilobytes(
    NumberFormat('0').format((bytes / kb).ceil()),
  );
}

/// Draws [builder] with [episodeId]'s download status, again each time it
/// changes. With no downloads on this host the status is always none.
class DownloadStatusBuilder extends StatelessWidget {
  final int episodeId;
  final Widget Function(BuildContext context, DownloadStatus status) builder;

  const DownloadStatusBuilder({
    super.key,
    required this.episodeId,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    final downloads = DownloadManager.maybeInstance;
    if (downloads == null) return builder(context, DownloadStatus.none);
    return ValueListenableBuilder<DownloadStatus>(
      valueListenable: downloads.watch(episodeId),
      builder: (context, status, _) => builder(context, status),
    );
  }
}

/// A small spinner filling as the download goes, indeterminate until its
/// size is known.
class DownloadSpinner extends StatelessWidget {
  final DownloadProgress? progress;
  final double size;

  const DownloadSpinner({super.key, this.progress, this.size = 14});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final downloading = progress?.phase == DownloadPhase.downloading;
    return SizedBox.square(
      dimension: size,
      child: CircularProgressIndicator(
        value: downloading ? progress?.fraction : null,
        strokeWidth: 2,
        color: cs.primary,
        backgroundColor: cs.surfaceContainerHighest,
      ),
    );
  }
}

/// Where an episode stands on this device, as one of the tags in its row:
/// downloaded, on its way with how far, waiting, or failed. Nothing when it
/// was never asked for.
class EpisodeDownloadTag extends StatelessWidget {
  final int episodeId;

  const EpisodeDownloadTag({super.key, required this.episodeId});

  @override
  Widget build(BuildContext context) => DownloadStatusBuilder(
    episodeId: episodeId,
    builder: (context, status) {
      if (status.downloaded) {
        return EpisodeTag(
          icon: Icons.download_done_rounded,
          label: m.downloads.onDevice,
        );
      }
      final progress = status.progress;
      if (progress == null) return const SizedBox.shrink();
      final theme = Theme.of(context);
      final label = switch (progress.phase) {
        DownloadPhase.downloading => switch (progress.fraction) {
          final f? => m.downloads.percent((f * 100).floor()),
          null => m.downloads.inProgress,
        },
        DownloadPhase.queued => m.downloads.queued,
        DownloadPhase.waitingForWifi => m.downloads.waitingForWifi,
        DownloadPhase.failed => m.downloads.failed,
      };
      if (progress.phase == DownloadPhase.failed) {
        return EpisodeTag(icon: Icons.error_outline_rounded, label: label);
      }
      if (progress.phase == DownloadPhase.waitingForWifi) {
        return EpisodeTag(icon: Icons.wifi_rounded, label: label);
      }
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          DownloadSpinner(progress: progress, size: 12),
          const SizedBox(width: 6),
          Text(
            label,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      );
    },
  );
}

/// A round badge for a cover's corner: a tick once the episode is on this
/// device, a filling ring while it comes down.
class CoverDownloadBadge extends StatelessWidget {
  final int episodeId;

  const CoverDownloadBadge({super.key, required this.episodeId});

  @override
  Widget build(BuildContext context) => DownloadStatusBuilder(
    episodeId: episodeId,
    builder: (context, status) {
      if (!status.downloaded && !status.active) return const SizedBox.shrink();
      final cs = Theme.of(context).colorScheme;
      final waiting = status.progress?.phase == DownloadPhase.waitingForWifi;
      return Tooltip(
        message: status.downloaded
            ? m.downloads.onDevice
            : waiting
            ? m.downloads.waitingForWifi
            : m.downloads.inProgress,
        child: Container(
          padding: const EdgeInsetsDirectional.all(4),
          decoration: BoxDecoration(
            color: cs.surface.withValues(alpha: 0.85),
            shape: BoxShape.circle,
          ),
          child: status.downloaded
              ? Icon(Icons.download_done_rounded, size: 16, color: cs.primary)
              : waiting
              ? Icon(Icons.wifi_rounded, size: 16, color: cs.onSurfaceVariant)
              : Padding(
                  padding: const EdgeInsetsDirectional.all(1),
                  child: DownloadSpinner(progress: status.progress),
                ),
        ),
      );
    },
  );
}

Future<bool> _confirm(
  BuildContext context, {
  required String title,
  required String body,
  required String action,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(m.common.cancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.error,
            foregroundColor: Theme.of(context).colorScheme.onError,
          ),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(action),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}

/// Asks before deleting one download.
Future<bool> confirmRemoveDownload(BuildContext context) => _confirm(
  context,
  title: m.downloads.deleteOneTitle,
  body: m.downloads.deleteOneBody,
  action: m.downloads.delete,
);

/// Asks before deleting a book's download.
Future<bool> confirmRemoveBookDownload(BuildContext context) => _confirm(
  context,
  title: m.downloads.deleteOneTitle,
  body: m.downloads.deleteBookBody,
  action: m.downloads.delete,
);

Future<bool> confirmRemovePlayed(BuildContext context, int count) => _confirm(
  context,
  title: m.downloads.deletePlayedTitle,
  body: m.downloads.deletePlayedBody(count),
  action: m.downloads.delete,
);

Future<bool> confirmRemoveAll(BuildContext context) => _confirm(
  context,
  title: m.downloads.deleteAllTitle,
  body: m.downloads.deleteAllBody,
  action: m.downloads.deleteAll,
);

void startDownload(PodcastEpisode episode) {
  final downloads = DownloadManager.maybeInstance;
  if (downloads == null) return;
  downloads.download(episode);
  showAppToast(message: m.downloads.started);
}

Future<void> removeDownload(BuildContext context, int episodeId) async {
  final downloads = DownloadManager.maybeInstance;
  if (downloads == null) return;
  if (!await confirmRemoveDownload(context)) return;
  await downloads.remove(episodeId);
  showAppToast(message: m.downloads.removed);
}

/// The menu entry that fits [episode]'s download now: download it, stop it
/// coming, or delete it. Null on a host without downloads.
ContextMenuAction? downloadMenuAction(
  BuildContext context,
  PodcastEpisode episode,
) {
  final downloads = DownloadManager.maybeInstance;
  if (downloads == null) return null;
  final status = downloads.statusOf(episode.id);
  if (status.downloaded) {
    return ContextMenuAction(
      icon: Icons.delete_outline_rounded,
      label: m.downloads.removeDownload,
      destructive: true,
      onSelected: () => removeDownload(context, episode.id),
    );
  }
  if (status.active) {
    return ContextMenuAction(
      icon: Icons.close_rounded,
      label: m.downloads.cancelDownload,
      onSelected: () => downloads.cancel(episode.id),
    );
  }
  return ContextMenuAction(
    icon: Icons.download_rounded,
    label: status.failed ? m.downloads.retryDownload : m.downloads.download,
    onSelected: () => startDownload(episode),
  );
}

/// Download, cancel or delete as a button, for an episode's details.
class EpisodeDownloadButton extends StatelessWidget {
  final PodcastEpisode episode;

  const EpisodeDownloadButton({super.key, required this.episode});

  @override
  Widget build(BuildContext context) {
    final downloads = DownloadManager.maybeInstance;
    if (downloads == null) return const SizedBox.shrink();
    return DownloadStatusBuilder(
      episodeId: episode.id,
      builder: (context, status) {
        if (status.downloaded) {
          return OutlinedButton.icon(
            onPressed: () => removeDownload(context, episode.id),
            icon: const Icon(Icons.delete_outline_rounded),
            label: Text(m.downloads.removeDownload),
          );
        }
        if (status.active) {
          final progress = status.progress;
          final fraction = progress?.fraction;
          final state = switch (progress?.phase) {
            DownloadPhase.waitingForWifi => m.downloads.waitingForWifi,
            DownloadPhase.downloading when fraction != null =>
              m.downloads.percent((fraction * 100).floor()),
            _ => null,
          };
          return OutlinedButton.icon(
            onPressed: () => downloads.cancel(episode.id),
            icon: progress?.phase == DownloadPhase.waitingForWifi
                ? const Icon(Icons.wifi_rounded)
                : DownloadSpinner(progress: progress, size: 18),
            label: Text(
              state == null
                  ? m.downloads.cancelDownload
                  : '${m.downloads.cancelDownload} · $state',
            ),
          );
        }
        return OutlinedButton.icon(
          onPressed: () => startDownload(episode),
          icon: const Icon(Icons.download_rounded),
          label: Text(
            status.failed ? m.downloads.retryDownload : m.downloads.download,
          ),
        );
      },
    );
  }
}
