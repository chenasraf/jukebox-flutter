import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/podcast.dart';
import 'package:jukebox_core/utils/html_text.dart';
import 'package:jukebox_core/utils/text_direction.dart';

import 'package:jukebox/downloads/download_manager.dart';
import 'package:jukebox/services/podcast_service.dart';
import 'package:jukebox/utils/podcast_format.dart';
import 'package:jukebox/views/downloads/download_widgets.dart';
import 'package:jukebox/views/player/episode_actions.dart';
import 'package:jukebox/views/podcasts/podcast_widgets.dart';
import 'package:jukebox/widgets/adaptive_panel.dart';
import 'package:jukebox/widgets/linkified_text.dart';

/// Opens [episode]'s details and full show notes: a sheet on a phone, a
/// dialog on a wide window.
Future<void> showEpisodeDetails(
  BuildContext context,
  PodcastEpisode episode, {
  PodcastService? service,
}) {
  return showSheetOrDialog<void>(
    context,
    maxWidth: 560,
    maxHeight: 680,
    builder: (_) => EpisodeDetails(episode: episode, service: service),
  );
}

class EpisodeDetails extends StatefulWidget {
  final PodcastEpisode episode;
  final PodcastService? service;

  /// Off where the details sit inside the player, which has its own.
  final bool showPlaybackButtons;

  /// Off where the details sit inside a scroll view of their own.
  final bool scrolls;

  const EpisodeDetails({
    super.key,
    required this.episode,
    this.service,
    this.showPlaybackButtons = true,
    this.scrolls = true,
  });

  @override
  State<EpisodeDetails> createState() => _EpisodeDetailsState();
}

class _EpisodeDetailsState extends State<EpisodeDetails> {
  late final Future<String?> _notes =
      (widget.service ?? PodcastService.instance)
          .fetchShowNotes(widget.episode.id)
          .then((html) => html == null ? null : htmlToPlainText(html));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final episode = widget.episode;
    final progress = episode.progress;
    final timeLeft = formatTimeLeft(episode);
    final meta = [
      if (episode.pubDate != null) formatEpisodeDate(episode.pubDate!),
      if (episode.duration != null && episode.duration! > 0)
        formatListeningTime(episode.duration!),
    ].join(' · ');
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: cs.onSurfaceVariant,
    );

    return _MaybeScrolling(
      scrolls: widget.scrolls,
      padding: const EdgeInsetsDirectional.fromSTEB(24, 8, 24, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 72,
                child: PodcastCover(
                  url: episode.image,
                  radius: 8,
                  iconSize: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      episode.title ?? m.podcasts.untitledEpisode,
                      style: theme.textTheme.titleMedium,
                    ),
                    if (episode.podcastTitle != null) ...[
                      const SizedBox(height: 4),
                      Text(episode.podcastTitle!, style: muted),
                    ],
                    if (meta.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(meta, style: theme.textTheme.bodySmall),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (episode.played || episode.downloaded) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                if (episode.played)
                  EpisodeTag(
                    icon: Icons.check_circle_outline,
                    label: m.podcasts.played,
                  ),
                if (episode.downloaded)
                  EpisodeTag(
                    icon: Icons.cloud_done_outlined,
                    label: m.podcasts.downloaded,
                  ),
              ],
            ),
          ],
          if (widget.showPlaybackButtons) ...[
            const SizedBox(height: 16),
            EpisodePlaybackButtons(
              episode: episode,
              onDone: () => Navigator.of(context).maybePop(),
            ),
          ],
          if (DownloadManager.maybeInstance != null) ...[
            SizedBox(height: widget.showPlaybackButtons ? 8 : 16),
            EpisodeDownloadButton(episode: episode),
          ],
          if (progress != null) ...[
            const SizedBox(height: 16),
            EpisodeProgressBar(value: progress),
            if (timeLeft != null) ...[
              const SizedBox(height: 6),
              Text(timeLeft, style: theme.textTheme.bodySmall),
            ],
          ],
          const SizedBox(height: 20),
          Text(m.podcasts.showNotes, style: theme.textTheme.titleSmall),
          const SizedBox(height: 8),
          FutureBuilder<String?>(
            future: _notes,
            builder: (context, snapshot) {
              if (snapshot.connectionState != ConnectionState.done) {
                // The summary that came with the list reads while the full
                // notes are on their way.
                final summary = episode.description;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (summary != null && summary.isNotEmpty) ...[
                      Text(summary, style: theme.textTheme.bodyMedium),
                      const SizedBox(height: 12),
                    ],
                    const LinearProgressIndicator(),
                  ],
                );
              }
              if (snapshot.hasError) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (episode.description?.isNotEmpty == true) ...[
                      Text(
                        episode.description!,
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 12),
                    ],
                    Text(m.podcasts.notesLoadFailed, style: muted),
                  ],
                );
              }
              final notes = snapshot.data;
              if (notes == null || notes.isEmpty) {
                return Text(m.podcasts.noShowNotes, style: muted);
              }
              // Notes are in the podcast's language, which needn't run the
              // way the app does.
              return Directionality(
                textDirection: detectTextDirection(notes),
                child: SizedBox(
                  width: double.infinity,
                  child: LinkifiedText(
                    notes,
                    style: theme.textTheme.bodyMedium,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _MaybeScrolling extends StatelessWidget {
  final bool scrolls;
  final EdgeInsetsGeometry padding;
  final Widget child;

  const _MaybeScrolling({
    required this.scrolls,
    required this.padding,
    required this.child,
  });

  @override
  Widget build(BuildContext context) => scrolls
      ? SingleChildScrollView(padding: padding, child: child)
      : Padding(padding: padding, child: child);
}
