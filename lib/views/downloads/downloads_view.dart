import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/podcast.dart';

import 'package:jukebox/downloads/download_index.dart';
import 'package:jukebox/downloads/download_manager.dart';
import 'package:jukebox/utils/app_toast.dart';
import 'package:jukebox/utils/podcast_format.dart';
import 'package:jukebox/views/downloads/download_book_rows.dart';
import 'package:jukebox/views/downloads/download_widgets.dart';
import 'package:jukebox/views/player/episode_actions.dart';
import 'package:jukebox/views/playlists/add_to_playlist.dart';
import 'package:jukebox/views/home/section_navigator.dart';
import 'package:jukebox/views/player/player_scope.dart';
import 'package:jukebox/views/podcasts/episode_details_sheet.dart';
import 'package:jukebox/views/podcasts/podcast_widgets.dart';
import 'package:jukebox/widgets/context_menu.dart';
import 'package:jukebox/widgets/readable_width.dart';

/// Opens Downloads inside the section showing, under the player.
Future<void> openDownloads(BuildContext context) => sectionNavigatorOf(
  context,
).push(MaterialPageRoute<void>(builder: (_) => const DownloadsView()));

/// Every episode and book kept on this device and every one on its way, with
/// the room they take. Drawn from the downloads' own index, so it works
/// offline.
class DownloadsView extends StatelessWidget {
  /// The downloads shown; the app's own when not given.
  final DownloadManager? downloads;

  const DownloadsView({super.key, this.downloads});

  Future<void> _removePlayed(
    BuildContext context,
    DownloadManager downloads,
  ) async {
    final count = downloads.playedCount;
    if (count == 0) {
      showAppToast(message: m.downloads.nothingPlayed);
      return;
    }
    if (!await confirmRemovePlayed(context, count)) return;
    await downloads.removePlayed();
  }

  Future<void> _removeAll(
    BuildContext context,
    DownloadManager downloads,
  ) async {
    if (!await confirmRemoveAll(context)) return;
    await downloads.removeAll();
  }

  @override
  Widget build(BuildContext context) {
    final downloads = this.downloads ?? DownloadManager.maybeInstance;
    if (downloads == null) {
      return Scaffold(appBar: AppBar(title: Text(m.downloads.title)));
    }
    return ListenableBuilder(
      listenable: downloads,
      builder: (context, _) {
        final entries = downloads.entries;
        final pending = downloads.pending;
        return Scaffold(
          appBar: AppBar(
            title: Text(m.downloads.title),
            actions: [
              if (!downloads.isEmpty)
                Builder(
                  builder: (anchor) => IconButton(
                    tooltip: m.player.moreActions,
                    icon: const Icon(Icons.more_vert_rounded),
                    onPressed: () => showContextMenuBelow(anchor, [
                      ContextMenuAction(
                        icon: Icons.playlist_remove_rounded,
                        label: m.downloads.deletePlayed,
                        onSelected: () => _removePlayed(context, downloads),
                      ),
                      ContextMenuAction(
                        icon: Icons.delete_sweep_outlined,
                        label: m.downloads.deleteAll,
                        destructive: true,
                        onSelected: () => _removeAll(context, downloads),
                      ),
                    ]),
                  ),
                ),
            ],
          ),
          body: downloads.isEmpty
              ? const _Empty()
              : _List(downloads: downloads, entries: entries, pending: pending),
        );
      },
    );
  }
}

class _List extends StatelessWidget {
  final DownloadManager downloads;
  final List<DownloadEntry> entries;
  final List<PodcastEpisode> pending;

  const _List({
    required this.downloads,
    required this.entries,
    required this.pending,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final books = downloads.books;
    final pendingBooks = downloads.pendingBooks;
    return LayoutBuilder(
      builder: (context, constraints) {
        final gutter = math.max(
          0.0,
          (constraints.maxWidth - kReadableWidth) / 2,
        );
        return ListView(
          padding: EdgeInsetsDirectional.fromSTEB(
            gutter,
            8,
            gutter,
            MediaQuery.paddingOf(context).bottom + 16,
          ),
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 8),
              child: Text(
                m.downloads.storageUsed(formatBytes(downloads.totalBytes)),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            if (pending.isNotEmpty || pendingBooks.isNotEmpty) ...[
              _SectionTitle(m.downloads.inProgress),
              for (final book in pendingBooks)
                PendingBookRow(downloads: downloads, record: book),
              for (final episode in pending)
                _PendingRow(downloads: downloads, episode: episode),
            ],
            if (entries.isNotEmpty || books.isNotEmpty) ...[
              _SectionTitle(m.downloads.onThisDevice),
              for (final book in books)
                DownloadedBookRow(downloads: downloads, record: book),
              for (final entry in entries)
                _DownloadedRow(downloads: downloads, entry: entry),
            ],
          ],
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 4),
    child: Text(title, style: Theme.of(context).textTheme.titleMedium),
  );
}

class _Cover extends StatelessWidget {
  final String? url;
  const _Cover(this.url);

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 56,
    child: PodcastCover(url: url, radius: 8, iconSize: 24),
  );
}

class _PendingRow extends StatelessWidget {
  final DownloadManager downloads;
  final PodcastEpisode episode;

  const _PendingRow({required this.downloads, required this.episode});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = downloads.progressOf(episode.id);
    final fraction = progress?.phase == DownloadPhase.downloading
        ? progress?.fraction
        : null;
    return ListTile(
      leading: _Cover(episode.image),
      title: Text(
        episode.title ?? m.podcasts.untitledEpisode,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          EpisodeDownloadTag(episodeId: episode.id),
          if (progress?.phase == DownloadPhase.downloading) ...[
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: fraction,
                minHeight: 4,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
          ],
        ],
      ),
      trailing: IconButton(
        tooltip: progress?.phase == DownloadPhase.failed
            ? m.downloads.retryDownload
            : m.downloads.cancelDownload,
        icon: Icon(
          progress?.phase == DownloadPhase.failed
              ? Icons.refresh_rounded
              : Icons.close_rounded,
        ),
        onPressed: () => progress?.phase == DownloadPhase.failed
            ? downloads.download(episode)
            : downloads.cancel(episode.id),
      ),
    );
  }
}

class _DownloadedRow extends StatelessWidget {
  final DownloadManager downloads;
  final DownloadEntry entry;

  const _DownloadedRow({required this.downloads, required this.entry});

  @override
  Widget build(BuildContext context) =>
      LiveEpisode(episode: entry.episode, builder: _build);

  Widget _build(BuildContext context, PodcastEpisode episode) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final timeLeft = formatTimeLeft(episode);
    final progress = episode.progress;
    final meta = [
      formatBytes(entry.size),
      if (episode.played) m.podcasts.played else ?timeLeft,
    ].join(' · ');
    void details() => showEpisodeDetails(context, episode);

    return ContextMenuArea(
      actions: () => episodeMenuActions(
        context,
        episode,
        more: [
          episodeToPlaylistAction(context, episode.id),
          ContextMenuAction(
            icon: Icons.info_outline_rounded,
            label: m.player.details,
            onSelected: details,
          ),
        ],
      ),
      child: ListTile(
        onTap: () => PlayerScope.read(context) == null
            ? details()
            : playEpisode(context, episode),
        leading: Opacity(
          opacity: episode.played ? 0.55 : 1,
          child: _Cover(episode.image),
        ),
        title: Text(
          episode.title ?? m.podcasts.untitledEpisode,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (episode.podcastTitle != null)
              Text(
                episode.podcastTitle!,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: muted,
              ),
            Text(meta, style: muted),
            if (progress != null) ...[
              const SizedBox(height: 6),
              EpisodeProgressBar(value: progress, height: 3),
            ],
          ],
        ),
        trailing: IconButton(
          tooltip: m.downloads.removeDownload,
          icon: const Icon(Icons.delete_outline_rounded),
          onPressed: () => removeDownload(context, entry.episodeId),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.download_for_offline_outlined,
              size: 64,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 16),
            Text(
              m.downloads.emptyTitle,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              m.downloads.emptyBody,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
