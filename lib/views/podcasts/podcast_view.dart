import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/podcast.dart';
import 'package:jukebox_core/utils/html_text.dart';
import 'package:jukebox_core/utils/text_direction.dart';

import 'package:jukebox/services/podcast_service.dart';
import 'package:jukebox/utils/app_toast.dart';
import 'package:jukebox/utils/podcast_format.dart';
import 'package:jukebox/views/downloads/download_widgets.dart';
import 'package:jukebox/views/player/episode_actions.dart';
import 'package:jukebox/views/playlists/add_to_playlist.dart';
import 'package:jukebox/views/player/player_scope.dart';
import 'package:jukebox/views/player/playing_indicator.dart';
import 'package:jukebox/views/podcasts/episode_details_sheet.dart';
import 'package:jukebox/views/podcasts/podcast_controller.dart';
import 'package:jukebox/views/podcasts/podcast_widgets.dart';
import 'package:jukebox/widgets/context_menu.dart';
import 'package:jukebox/widgets/readable_width.dart';

/// A podcast's page: a large cover header over its episodes, with the
/// episode order and the played filter the server keeps for it.
class PodcastView extends StatefulWidget {
  final PodcastSubscription subscription;

  /// Told when the podcast's settings change, so the list it was opened from
  /// shows them without a refetch.
  final ValueChanged<PodcastSubscription>? onChanged;
  final PodcastService? service;

  const PodcastView({
    super.key,
    required this.subscription,
    this.onChanged,
    this.service,
  });

  @override
  State<PodcastView> createState() => _PodcastViewState();
}

class _PodcastViewState extends State<PodcastView> {
  late final PodcastController _controller = PodcastController(
    widget.subscription,
    service: widget.service,
  );

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChanged);
    _controller.load();
  }

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _apply(Future<bool> change) async {
    final saved = await change;
    if (!saved) {
      showAppToast(message: m.podcasts.settingFailed, kind: ToastKind.error);
      return;
    }
    widget.onChanged?.call(_controller.subscription);
  }

  Future<void> _pullToRefresh() async {
    await _controller.refresh();
    if (_controller.failed) {
      showAppToast(
        message: m.podcasts.episodesLoadFailed,
        kind: ToastKind.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final sub = _controller.subscription;
    final episodes = _controller.episodes;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          sub.displayTitle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final gutter = math.max(
            0.0,
            (constraints.maxWidth - kReadableWidth) / 2,
          );
          return RefreshIndicator(
            onRefresh: _pullToRefresh,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: EdgeInsetsDirectional.symmetric(horizontal: gutter),
                  sliver: SliverToBoxAdapter(
                    child: _PodcastHeader(
                      subscription: sub,
                      wide: constraints.maxWidth >= 600,
                    ),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsetsDirectional.symmetric(horizontal: gutter),
                  sliver: SliverToBoxAdapter(
                    child: _ListBar(
                      subscription: sub,
                      count: episodes?.length,
                      onOrder: (order) =>
                          _apply(_controller.setEpisodeOrder(order)),
                      onHidePlayed: (hide) =>
                          _apply(_controller.setHidePlayed(hide)),
                    ),
                  ),
                ),
                ..._episodeSlivers(episodes, gutter),
                SliverPadding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.paddingOf(context).bottom + 16,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  List<Widget> _episodeSlivers(List<PodcastEpisode>? episodes, double gutter) {
    if (episodes == null) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: _controller.failed
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(m.podcasts.episodesLoadFailed),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: _controller.refresh,
                        child: Text(m.common.retry),
                      ),
                    ],
                  )
                : const CircularProgressIndicator(),
          ),
        ),
      ];
    }
    if (episodes.isEmpty) {
      final everyPlayed =
          _controller.subscription.hidePlayed &&
          (_controller.allEpisodes?.isNotEmpty ?? false);
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsetsDirectional.all(32),
            child: Center(
              child: Text(
                everyPlayed
                    ? m.podcasts.allEpisodesPlayed
                    : m.podcasts.noEpisodes,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ),
      ];
    }
    return [
      SliverPadding(
        padding: EdgeInsetsDirectional.symmetric(horizontal: gutter),
        sliver: SliverList.separated(
          itemCount: episodes.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, i) => EpisodeRow(
            episode: episodes[i],
            service: _controller.service,
            onTap: () => PlayerScope.read(context) == null
                ? showEpisodeDetails(
                    context,
                    episodes[i],
                    service: _controller.service,
                  )
                : playEpisode(context, episodes[i]),
            onShowDetails: () => showEpisodeDetails(
              context,
              episodes[i],
              service: _controller.service,
            ),
          ),
        ),
      ),
    ];
  }
}

class _PodcastHeader extends StatefulWidget {
  final PodcastSubscription subscription;
  final bool wide;

  const _PodcastHeader({required this.subscription, required this.wide});

  @override
  State<_PodcastHeader> createState() => _PodcastHeaderState();
}

class _PodcastHeaderState extends State<_PodcastHeader> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final sub = widget.subscription;
    final description = sub.description == null
        ? ''
        : htmlToPlainText(sub.description!);
    final author = sub.author;

    final titleBlock = Column(
      crossAxisAlignment: widget.wide
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Text(
          sub.displayTitle,
          style: theme.textTheme.headlineSmall,
          textAlign: widget.wide ? TextAlign.start : TextAlign.center,
        ),
        if (author != null && author.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            author,
            style: theme.textTheme.titleSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: widget.wide ? TextAlign.start : TextAlign.center,
          ),
        ],
      ],
    );

    final cover = SizedBox(
      width: widget.wide ? 200 : 180,
      child: PodcastCover(url: sub.image, radius: 16, iconSize: 64),
    );

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                cover,
                const SizedBox(width: 24),
                Expanded(child: titleBlock),
              ],
            )
          else ...[
            Center(child: cover),
            const SizedBox(height: 16),
            titleBlock,
          ],
          if (description.isNotEmpty) ...[
            const SizedBox(height: 16),
            Directionality(
              textDirection: detectTextDirection(description),
              child: Text(
                description,
                maxLines: _expanded ? null : 3,
                overflow: _expanded ? null : TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium,
              ),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () => setState(() => _expanded = !_expanded),
                child: Text(
                  _expanded ? m.podcasts.showLess : m.podcasts.showMore,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The row above the episodes: how many there are, and the order and played
/// filter they are listed with.
class _ListBar extends StatelessWidget {
  final PodcastSubscription subscription;
  final int? count;
  final ValueChanged<EpisodeOrder> onOrder;
  final ValueChanged<bool> onHidePlayed;

  const _ListBar({
    required this.subscription,
    required this.count,
    required this.onOrder,
    required this.onHidePlayed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          if (count != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: Text(
                m.podcasts.episodeCount(count!),
                style: theme.textTheme.titleSmall,
              ),
            ),
          ChoiceChip(
            label: Text(m.podcasts.newestFirst),
            selected: subscription.episodeOrder == EpisodeOrder.newest,
            onSelected: (picked) {
              if (picked) onOrder(EpisodeOrder.newest);
            },
          ),
          ChoiceChip(
            label: Text(m.podcasts.oldestFirst),
            selected: subscription.episodeOrder == EpisodeOrder.oldest,
            onSelected: (picked) {
              if (picked) onOrder(EpisodeOrder.oldest);
            },
          ),
          FilterChip(
            label: Text(m.podcasts.hidePlayed),
            selected: subscription.hidePlayed,
            onSelected: onHidePlayed,
          ),
        ],
      ),
    );
  }
}

/// One episode in a podcast's list: its title, date and length, whether it's
/// played, saved on the server or downloaded to this device, and for one in
/// progress a bar along the bottom with the time left.
class EpisodeRow extends StatelessWidget {
  final PodcastEpisode episode;
  final VoidCallback onTap;

  /// Opens the episode's details, offered in its menu.
  final VoidCallback? onShowDetails;

  /// Where played marks are made.
  final PodcastService? service;

  const EpisodeRow({
    super.key,
    required this.episode,
    required this.onTap,
    this.onShowDetails,
    this.service,
  });

  List<ContextMenuAction> _actions(
    BuildContext context,
    PodcastEpisode episode,
  ) => episodeMenuActions(
    context,
    episode,
    service: service,
    more: [
      episodeToPlaylistAction(context, episode.id),
      if (onShowDetails != null)
        ContextMenuAction(
          icon: Icons.info_outline_rounded,
          label: m.player.details,
          onSelected: onShowDetails!,
        ),
    ],
  );

  @override
  Widget build(BuildContext context) =>
      LiveEpisode(episode: episode, builder: _build);

  Widget _build(BuildContext context, PodcastEpisode episode) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final playState = episodePlayState(context, episode.id);
    final progress = episode.progress;
    final timeLeft = formatTimeLeft(episode);
    final duration = episode.duration;
    final meta = [
      if (episode.pubDate != null) formatEpisodeDate(episode.pubDate!),
      if (timeLeft != null)
        timeLeft
      else if (duration != null && duration > 0)
        formatListeningTime(duration),
    ].join(' · ');
    final summary = episode.description;

    final content = Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (playState != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(top: 2, end: 8),
                  child: PlayingBars(
                    paused: playState == EpisodePlayState.paused,
                    size: 14,
                    color: cs.primary,
                  ),
                ),
              Expanded(
                child: Text(
                  episode.title ?? m.podcasts.untitledEpisode,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: playState != null ? cs.primary : null,
                  ),
                ),
              ),
              if (PlayerScope.read(context) != null)
                Builder(
                  builder: (anchor) => SizedBox(
                    width: 32,
                    height: 24,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      iconSize: 20,
                      tooltip: m.player.moreActions,
                      onPressed: () => showContextMenuBelow(
                        anchor,
                        _actions(context, episode),
                      ),
                      icon: const Icon(Icons.more_vert_rounded),
                    ),
                  ),
                ),
            ],
          ),
          if (summary != null && summary.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              summary,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: cs.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: 6),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (meta.isNotEmpty)
                Text(
                  meta,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: cs.onSurfaceVariant,
                  ),
                ),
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
              EpisodeDownloadTag(episodeId: episode.id),
            ],
          ),
        ],
      ),
    );

    return ContextMenuArea(
      actions: () => _actions(context, episode),
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: [
            Opacity(
              opacity: episode.played && playState == null ? 0.55 : 1,
              child: content,
            ),
            if (progress != null)
              PositionedDirectional(
                start: 16,
                end: 16,
                bottom: 4,
                child: EpisodeProgressBar(value: progress, height: 3),
              ),
          ],
        ),
      ),
    );
  }
}
