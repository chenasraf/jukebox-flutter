import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/podcast.dart';
import 'package:jukebox_core/services/deep_link_service.dart';
import 'package:jukebox_core/services/prefs_service.dart';

import 'package:jukebox/downloads/download_index.dart';
import 'package:jukebox/downloads/download_manager.dart';
import 'package:jukebox/services/podcast_service.dart';
import 'package:jukebox/utils/app_toast.dart';
import 'package:jukebox/utils/podcast_format.dart';
import 'package:jukebox/views/downloads/download_widgets.dart';
import 'package:jukebox/views/downloads/downloads_view.dart';
import 'package:jukebox/views/home/home_app_bar_spec.dart';
import 'package:jukebox/views/player/episode_actions.dart';
import 'package:jukebox/views/playlists/add_to_playlist.dart';
import 'package:jukebox/views/player/player_scope.dart';
import 'package:jukebox/views/player/playing_indicator.dart';
import 'package:jukebox/views/podcasts/episode_details_sheet.dart';
import 'package:jukebox/widgets/context_menu.dart';
import 'package:jukebox/views/podcasts/podcast_view.dart';
import 'package:jukebox/views/podcasts/podcast_widgets.dart';
import 'package:jukebox/views/podcasts/podcasts_controller.dart';
import 'package:jukebox/widgets/readable_width.dart';
import 'package:jukebox/widgets/sort_picker.dart';

/// The object type of a notification about one podcast, its object id the
/// subscription's.
const kPodcastLinkType = 'podcast';

/// The Podcasts section: episodes to continue across the top, then every
/// podcast the user subscribes to, as a grid of covers or a list.
class PodcastsSectionView extends StatefulWidget {
  final ScrollController scrollController;
  final ValueNotifier<Future<void> Function()?>? refreshHolder;
  final ValueNotifier<HomeAppBarSpec?>? appBarSpec;
  final PodcastsController? controller;

  /// A notification's link into the section: a podcast's opens its page,
  /// once the subscriptions are known. Cleared once handled.
  final ValueNotifier<DeepLink?>? deepLink;

  const PodcastsSectionView({
    super.key,
    required this.scrollController,
    this.refreshHolder,
    this.appBarSpec,
    this.controller,
    this.deepLink,
  });

  @override
  State<PodcastsSectionView> createState() => _PodcastsSectionViewState();
}

class _PodcastsSectionViewState extends State<PodcastsSectionView> {
  late final PodcastsController _controller =
      widget.controller ?? PodcastsController();

  /// The link the lists were last read again for, so a podcast missing from
  /// them is looked for once before the link is dropped.
  DeepLink? _refreshedFor;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChanged);
    DownloadManager.maybeInstance?.addListener(_onDownloadsChanged);
    PrefsService.instance.addListener(_offerAppBar);
    widget.deepLink?.addListener(_followLink);
    _controller.load();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.refreshHolder?.value = _controller.refresh;
      _offerAppBar();
      _followLink();
    });
  }

  @override
  void dispose() {
    widget.deepLink?.removeListener(_followLink);
    _controller.removeListener(_onChanged);
    DownloadManager.maybeInstance?.removeListener(_onDownloadsChanged);
    PrefsService.instance.removeListener(_offerAppBar);
    if (widget.refreshHolder?.value == _controller.refresh) {
      widget.refreshHolder?.value = null;
    }
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
    _followLink();
  }

  void _followLink() {
    final holder = widget.deepLink;
    final link = holder?.value;
    if (holder == null || link == null || !mounted) return;
    if (link.objectType != kPodcastLinkType) {
      holder.value = null;
      return;
    }
    final subs = _controller.subscriptions;
    final id = int.tryParse(link.objectId ?? '');
    final match = subs?.where((s) => s.id == id).firstOrNull;
    if (match != null) {
      holder.value = null;
      _openPodcast(match);
    } else if (subs != null && !_controller.refreshing) {
      if (!identical(_refreshedFor, link)) {
        // Subscribed to a moment ago, from a shared link, and not in the
        // lists this section read before that.
        _refreshedFor = link;
        _controller.refresh();
        return;
      }
      // Unsubscribed since the notification was sent.
      holder.value = null;
    }
  }

  /// Only matters while the lists couldn't be read, when the downloads are
  /// all this section has to show.
  void _onDownloadsChanged() {
    if (_controller.subscriptions == null && _controller.failed) _onChanged();
  }

  static const _sortPref = 'podcasts';

  void _offerAppBar() {
    final holder = widget.appBarSpec;
    if (holder == null || !mounted) return;
    final grid = PrefsService.instance.podcastsAsGrid;
    holder.value = HomeAppBarSpec(
      actions: [
        SortButton(
          key: const ValueKey('podcasts-sort'),
          options: [
            (key: PodcastSort.title.id, label: m.common.sortTitle),
            (key: PodcastSort.author.id, label: m.common.sortAuthor),
          ],
          selected: PodcastSort.fromId(
            PrefsService.instance.sortPref(_sortPref),
          ).id,
          onSorted: (id) => PrefsService.instance.setSortPref(_sortPref, id),
        ),
        if (DownloadManager.maybeInstance != null)
          IconButton(
            tooltip: m.downloads.title,
            icon: const Icon(Icons.download_for_offline_outlined),
            onPressed: () => openDownloads(context),
          ),
        IconButton(
          tooltip: grid ? m.podcasts.showAsList : m.podcasts.showAsGrid,
          icon: Icon(
            grid ? Icons.view_list_outlined : Icons.grid_view_outlined,
          ),
          onPressed: () => PrefsService.instance.setPodcastsAsGrid(!grid),
        ),
      ],
    );
  }

  Future<void> _pullToRefresh() async {
    await _controller.refresh();
    if (_controller.failed) {
      showAppToast(message: m.podcasts.loadFailed, kind: ToastKind.error);
    }
  }

  void _openPodcast(PodcastSubscription subscription) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PodcastView(
          subscription: subscription,
          onChanged: _controller.replace,
          service: _controller.service,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sort = PodcastSort.fromId(
      context.select<PrefsService, String?>((p) => p.sortPref(_sortPref)),
    );
    final loaded = _controller.subscriptions;
    final subs = loaded == null ? null : sortPodcasts(loaded, sort);
    if (subs == null) {
      final downloaded = DownloadManager.maybeInstance?.entries ?? const [];
      if (_controller.failed && downloaded.isNotEmpty) {
        return _DownloadedOnly(
          entries: downloaded,
          scrollController: widget.scrollController,
          service: _controller.service,
          onRefresh: _pullToRefresh,
          onRetry: _controller.refresh,
        );
      }
      if (_controller.failed) {
        return _Message(
          icon: Icons.cloud_off_outlined,
          title: m.podcasts.loadFailed,
          action: TextButton(
            onPressed: _controller.refresh,
            child: Text(m.common.retry),
          ),
        );
      }
      return const Center(child: CircularProgressIndicator());
    }

    final grid = context.select<PrefsService, bool>((p) => p.podcastsAsGrid);
    final bottom = MediaQuery.paddingOf(context).bottom;
    final continueEpisodes = _controller.continueEpisodes;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final wide = width >= 600;
        // A list's rows stay readable on a wide window; a grid keeps the
        // whole width and grows columns instead.
        final listGutter = math.max(16.0, (width - kReadableWidth) / 2);

        return RefreshIndicator(
          onRefresh: _pullToRefresh,
          child: CustomScrollView(
            controller: widget.scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              if (continueEpisodes.isNotEmpty) ...[
                _Header(title: m.podcasts.continueListening),
                SliverToBoxAdapter(
                  child: _ContinueRow(
                    episodes: continueEpisodes,
                    cardWidth: wide ? 176 : 148,
                    service: _controller.service,
                  ),
                ),
              ],
              if (subs.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _Message(
                    icon: Icons.podcasts,
                    title: m.podcasts.emptyTitle,
                    body: m.podcasts.emptyBody,
                  ),
                )
              else ...[
                _Header(
                  title: m.podcasts.subscriptions,
                  start: grid ? 16 : listGutter,
                ),
                if (grid)
                  SliverPadding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      horizontal: 16,
                    ),
                    sliver: SliverLayoutBuilder(
                      // The first frame can come before the window has a width
                      builder: (context, constraints) =>
                          constraints.crossAxisExtent <= 0
                          ? const SliverToBoxAdapter()
                          : SliverGrid(
                              gridDelegate:
                                  SliverGridDelegateWithMaxCrossAxisExtent(
                                    maxCrossAxisExtent: wide ? 200 : 180,
                                    mainAxisSpacing: 16,
                                    crossAxisSpacing: 16,
                                    mainAxisExtent: _SubscriptionTile.extentFor(
                                      context,
                                      crossAxisExtent:
                                          constraints.crossAxisExtent,
                                      maxTileWidth: wide ? 200 : 180,
                                      spacing: 16,
                                    ),
                                  ),
                              delegate: SliverChildBuilderDelegate(
                                (context, i) => _SubscriptionTile(
                                  subscription: subs[i],
                                  onTap: () => _openPodcast(subs[i]),
                                ),
                                childCount: subs.length,
                              ),
                            ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: EdgeInsetsDirectional.symmetric(
                      horizontal: listGutter - 16,
                    ),
                    sliver: SliverList.builder(
                      itemCount: subs.length,
                      itemBuilder: (context, i) => _SubscriptionRow(
                        subscription: subs[i],
                        onTap: () => _openPodcast(subs[i]),
                      ),
                    ),
                  ),
              ],
              SliverPadding(padding: EdgeInsets.only(bottom: bottom + 16)),
            ],
          ),
        );
      },
    );
  }
}

/// The section with no lists to show — never read, and the server out of
/// reach — but episodes on this device to listen to.
class _DownloadedOnly extends StatelessWidget {
  final List<DownloadEntry> entries;
  final ScrollController scrollController;
  final PodcastService service;
  final Future<void> Function() onRefresh;
  final VoidCallback onRetry;

  const _DownloadedOnly({
    required this.entries,
    required this.scrollController,
    required this.service,
    required this.onRefresh,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottom = MediaQuery.paddingOf(context).bottom;
    return LayoutBuilder(
      builder: (context, constraints) {
        final gutter = math.max(
          0.0,
          (constraints.maxWidth - kReadableWidth) / 2,
        );
        return RefreshIndicator(
          onRefresh: onRefresh,
          child: CustomScrollView(
            controller: scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: EdgeInsetsDirectional.fromSTEB(
                  gutter + 16,
                  12,
                  gutter + 8,
                  0,
                ),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      Icon(
                        Icons.cloud_off_outlined,
                        size: 20,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          m.podcasts.loadFailed,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: onRetry,
                        child: Text(m.common.retry),
                      ),
                    ],
                  ),
                ),
              ),
              _Header(title: m.downloads.offlineDownloads, start: gutter + 16),
              SliverPadding(
                padding: EdgeInsetsDirectional.symmetric(horizontal: gutter),
                sliver: SliverList.separated(
                  itemCount: entries.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final episode = entries[i].episode;
                    void details() =>
                        showEpisodeDetails(context, episode, service: service);
                    return EpisodeRow(
                      episode: episode,
                      onTap: () => PlayerScope.read(context) == null
                          ? details()
                          : playEpisode(context, episode),
                      onShowDetails: details,
                    );
                  },
                ),
              ),
              SliverPadding(padding: EdgeInsets.only(bottom: bottom + 16)),
            ],
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  final String title;
  final double start;

  const _Header({required this.title, this.start = 16});

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: EdgeInsetsDirectional.fromSTEB(start, 16, 16, 8),
      sliver: SliverToBoxAdapter(
        child: Text(title, style: Theme.of(context).textTheme.titleMedium),
      ),
    );
  }
}

class _ContinueRow extends StatelessWidget {
  final List<PodcastEpisode> episodes;
  final double cardWidth;
  final PodcastService service;

  const _ContinueRow({
    required this.episodes,
    required this.cardWidth,
    required this.service,
  });

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    return SizedBox(
      // The cover, then two lines of text, the bar and the time left, all
      // growing with the user's text size.
      height: cardWidth + 92 * textScale,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
        itemCount: episodes.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, i) => _ContinueCard(
          episode: episodes[i],
          width: cardWidth,
          service: service,
        ),
      ),
    );
  }
}

class _ContinueCard extends StatelessWidget {
  final PodcastEpisode episode;
  final double width;
  final PodcastService service;

  const _ContinueCard({
    required this.episode,
    required this.width,
    required this.service,
  });

  @override
  Widget build(BuildContext context) =>
      LiveEpisode(episode: episode, builder: _build);

  Widget _build(BuildContext context, PodcastEpisode episode) {
    final theme = Theme.of(context);
    final progress = episode.progress;
    final timeLeft = formatTimeLeft(episode);
    void details() => showEpisodeDetails(context, episode, service: service);
    return SizedBox(
      width: width,
      child: ContextMenuArea(
        actions: () => episodeMenuActions(
          context,
          episode,
          service: service,
          more: [
            episodeToPlaylistAction(context, episode.id),
            ContextMenuAction(
              icon: Icons.info_outline_rounded,
              label: m.player.details,
              onSelected: details,
            ),
          ],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => PlayerScope.read(context) == null
              ? details()
              : playEpisode(context, episode),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  PlayStateOverlay(
                    episodeId: episode.id,
                    iconSize: width / 5,
                    child: PodcastCover(url: episode.image),
                  ),
                  PositionedDirectional(
                    top: 6,
                    end: 6,
                    child: CoverDownloadBadge(episodeId: episode.id),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                episode.title ?? m.podcasts.untitledEpisode,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall,
              ),
              Text(
                episode.podcastTitle ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              if (progress != null) EpisodeProgressBar(value: progress),
              if (timeLeft != null) ...[
                const SizedBox(height: 4),
                Text(
                  timeLeft,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SubscriptionTile extends StatelessWidget {
  final PodcastSubscription subscription;
  final VoidCallback onTap;

  const _SubscriptionTile({required this.subscription, required this.onTap});

  static const _titleGap = 8.0;

  /// A tile's height: its square cover, as wide as the grid makes the column,
  /// plus two lines of title at the current text size. A fixed aspect ratio
  /// comes out short or tall depending on the column width and text scale.
  static double extentFor(
    BuildContext context, {
    required double crossAxisExtent,
    required double maxTileWidth,
    required double spacing,
  }) {
    // The columns SliverGridDelegateWithMaxCrossAxisExtent lays out
    final columns = (crossAxisExtent / (maxTileWidth + spacing)).ceil().clamp(
      1,
      1 << 20,
    );
    final tileWidth = (crossAxisExtent - spacing * (columns - 1)) / columns;
    final title = TextPainter(
      text: TextSpan(
        text: 'A\nA',
        style: Theme.of(context).textTheme.titleSmall,
      ),
      maxLines: 2,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final height = tileWidth + _titleGap + title.height;
    title.dispose();
    return height.ceilToDouble();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              PodcastCover(url: subscription.image),
              if (subscription.favorited)
                PositionedDirectional(top: 6, end: 6, child: _FavoriteBadge()),
            ],
          ),
          const SizedBox(height: _titleGap),
          Text(
            subscription.displayTitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall,
          ),
        ],
      ),
    );
  }
}

class _FavoriteBadge extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Tooltip(
      message: m.podcasts.favorite,
      child: Container(
        padding: const EdgeInsetsDirectional.all(4),
        decoration: BoxDecoration(
          color: cs.surface.withValues(alpha: 0.85),
          shape: BoxShape.circle,
        ),
        child: Icon(Icons.star_rounded, size: 18, color: cs.primary),
      ),
    );
  }
}

class _SubscriptionRow extends StatelessWidget {
  final PodcastSubscription subscription;
  final VoidCallback onTap;

  const _SubscriptionRow({required this.subscription, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final author = subscription.author;
    return ListTile(
      onTap: onTap,
      leading: SizedBox(
        width: 56,
        child: PodcastCover(url: subscription.image, radius: 8, iconSize: 24),
      ),
      title: Text(
        subscription.displayTitle,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: author == null || author.isEmpty
          ? null
          : Text(author, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: subscription.favorited
          ? Tooltip(
              message: m.podcasts.favorite,
              child: Icon(
                Icons.star_rounded,
                color: Theme.of(context).colorScheme.primary,
              ),
            )
          : null,
    );
  }
}

class _Message extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? body;
  final Widget? action;

  const _Message({
    required this.icon,
    required this.title,
    this.body,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            if (body != null) ...[
              const SizedBox(height: 8),
              Text(
                body!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}
