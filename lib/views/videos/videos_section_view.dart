import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/video.dart';
import 'package:jukebox_core/services/deep_link_service.dart';
import 'package:jukebox_core/services/prefs_service.dart';

import 'package:jukebox/utils/app_toast.dart';
import 'package:jukebox/views/home/home_app_bar_spec.dart';
import 'package:jukebox/views/music/music_widgets.dart';
import 'package:jukebox/views/videos/series_view.dart';
import 'package:jukebox/views/videos/video_widgets.dart';
import 'package:jukebox/views/videos/videos_controller.dart';
import 'package:jukebox/views/videos/youtube_channels_view.dart';
import 'package:jukebox/views/videos/youtube_controller.dart';
import 'package:jukebox/views/videos/youtube_tab.dart';
import 'package:jukebox/views/videos/youtube_widgets.dart';
import 'package:jukebox/widgets/sort_picker.dart';

/// A [DeepLink] to a video, by its id, which plays it.
const kVideoLinkType = 'video';

/// A [DeepLink] to a show's page, by its name.
const kSeriesLinkType = 'series';

/// A [DeepLink] to a YouTube video, by its id in Jukebox, which plays it.
const kYouTubeLinkType = 'youtube';

/// The Videos section's tabs, by the id the last one shown is kept under.
enum VideosTab {
  videos('videos'),
  youTube('youtube');

  const VideosTab(this.id);

  final String id;

  static VideosTab fromId(String? id) =>
      values.where((t) => t.id == id).firstOrNull ?? videos;
}

/// The Videos section: swipeable Videos and YouTube tabs, the last one used
/// showing again on the next visit. Videos holds what to continue watching,
/// then the shows, then every other video, as on the web; YouTube the
/// user's YouTube videos and channels.
class VideosSectionView extends StatefulWidget {
  final ScrollController scrollController;
  final ValueNotifier<Future<void> Function()?>? refreshHolder;
  final ValueNotifier<HomeAppBarSpec?>? appBarSpec;

  /// A video to play or a show to open once the section shows, such as a
  /// search result. Cleared once handled.
  final ValueNotifier<DeepLink?>? deepLink;
  final VideosController? controller;
  final YouTubeController? youTube;

  const VideosSectionView({
    super.key,
    required this.scrollController,
    this.refreshHolder,
    this.appBarSpec,
    this.deepLink,
    this.controller,
    this.youTube,
  });

  @override
  State<VideosSectionView> createState() => _VideosSectionViewState();
}

class _VideosSectionViewState extends State<VideosSectionView>
    with SingleTickerProviderStateMixin {
  late final VideosController _controller =
      widget.controller ?? VideosController();

  YouTubeController? _ownYouTube;

  /// Made and read the first time the YouTube tab, or a link to one of its
  /// videos, needs it.
  YouTubeController get _youTube =>
      widget.youTube ?? (_ownYouTube ??= YouTubeController()..load());

  bool _youTubeLoaded = false;

  late final TabController _tabs = TabController(
    length: VideosTab.values.length,
    vsync: this,
    initialIndex: VideosTab.fromId(PrefsService.instance.videosTab).index,
  );

  // Each tab scrolls on its own; the shell's controller, which it scrolls
  // back to the top, goes to the tab showing.
  final _tabScrollers = [for (final _ in VideosTab.values) ScrollController()];

  VideosTab get _tab => VideosTab.values[_tabs.index];

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChanged);
    _controller.load();
    _tabs.addListener(_onTabChanged);
    widget.deepLink?.addListener(_followLink);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.refreshHolder?.value = _refresh;
      _offerAppBar();
      _followLink();
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    _tabs.removeListener(_onTabChanged);
    if (_youTubeLoaded) _youTube.removeListener(_onYouTubeChanged);
    widget.deepLink?.removeListener(_followLink);
    if (widget.refreshHolder?.value == _refresh) {
      widget.refreshHolder?.value = null;
    }
    _tabs.dispose();
    for (final s in _tabScrollers) {
      s.dispose();
    }
    if (widget.controller == null) _controller.dispose();
    _ownYouTube?.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  void _onTabChanged() {
    if (_tabs.indexIsChanging) return;
    PrefsService.instance.setVideosTab(_tab.id);
    _offerAppBar();
    if (mounted) setState(() {});
  }

  /// Follows the YouTube controller, whose channels decide the app bar.
  YouTubeController _watchYouTube() {
    final youTube = _youTube;
    if (!_youTubeLoaded) {
      _youTubeLoaded = true;
      if (widget.youTube != null) youTube.load();
      youTube.addListener(_onYouTubeChanged);
    }
    return youTube;
  }

  void _onYouTubeChanged() => _offerAppBar();

  Future<void> _refresh() => _tab == VideosTab.youTube
      ? _watchYouTube().refresh()
      : _controller.refresh();

  void _offerAppBar() {
    final holder = widget.appBarSpec;
    if (holder == null || !mounted) return;
    if (_tab == VideosTab.youTube) {
      final youTube = _watchYouTube();
      holder.value = HomeAppBarSpec(
        actions: [
          if (youTube.channels.isNotEmpty)
            IconButton(
              key: const ValueKey('youtube-check'),
              tooltip: m.youtube.checkChannels,
              onPressed: youTube.checking
                  ? null
                  : () => checkYouTubeChannels(youTube),
              icon: const Icon(Icons.refresh_rounded),
            ),
          IconButton(
            key: const ValueKey('youtube-about'),
            tooltip: m.youtube.about,
            onPressed: () => showYouTubeAbout(context),
            icon: const Icon(Icons.info_outline_rounded),
          ),
        ],
      );
      return;
    }
    holder.value = HomeAppBarSpec(
      actions: [
        IconButton(
          key: const ValueKey('videos-play-all'),
          tooltip: m.videos.playAll,
          icon: const Icon(Icons.play_circle_outline_rounded),
          onPressed: () {
            final videos = _controller.videos;
            if (videos != null && videos.isNotEmpty) {
              playVideos(context, videos);
            }
          },
        ),
      ],
    );
  }

  Future<void> _followLink() async {
    final holder = widget.deepLink;
    final link = holder?.value;
    if (holder == null || link == null || !mounted) return;
    holder.value = null;
    switch (link.objectType) {
      case kVideoLinkType:
        final id = int.tryParse(link.objectId ?? '');
        if (id == null) return;
        final video = await _controller.find(id);
        if (!mounted) return;
        if (video == null) {
          showAppToast(message: m.videos.playFailed, kind: ToastKind.error);
          return;
        }
        await playVideos(context, [video]);
      case kSeriesLinkType:
        final name = link.objectId;
        if (name != null && name.isNotEmpty) _openShow(name);
      case kYouTubeLinkType:
        final id = int.tryParse(link.objectId ?? '');
        if (id == null) return;
        final video = await _watchYouTube().find(id);
        if (!mounted) return;
        if (video == null) {
          showAppToast(message: m.youtube.errorOther, kind: ToastKind.error);
          return;
        }
        await playYouTubeVideos(context, [video]);
    }
  }

  void _openShow(String name) =>
      SeriesView.open(context, name: name, service: _controller.service);

  String _label(VideosTab tab) => switch (tab) {
    VideosTab.videos => m.videos.tabVideos,
    VideosTab.youTube => m.videos.tabYouTube,
  };

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 600;
    return Column(
      children: [
        TabBar(
          controller: _tabs,
          isScrollable: wide,
          tabAlignment: wide ? TabAlignment.start : TabAlignment.fill,
          tabs: [for (final tab in VideosTab.values) Tab(text: _label(tab))],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: [
              for (final tab in VideosTab.values)
                _KeepAlive(
                  child: switch (tab) {
                    VideosTab.videos => _VideosTabView(
                      controller: _controller,
                      scrollController: _scrollerFor(tab),
                      onOpenShow: _openShow,
                    ),
                    // Built, and its videos read, once it first shows.
                    VideosTab.youTube => Builder(
                      builder: (context) => YouTubeTab(
                        controller: _watchYouTube(),
                        scrollController: _scrollerFor(tab),
                      ),
                    ),
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }

  ScrollController _scrollerFor(VideosTab tab) =>
      tab == _tab ? widget.scrollController : _tabScrollers[tab.index];
}

/// The Videos tab: what to continue watching, then the shows, then every
/// other video, as on the web.
class _VideosTabView extends StatelessWidget {
  final VideosController controller;
  final ScrollController scrollController;
  final void Function(String name) onOpenShow;

  const _VideosTabView({
    required this.controller,
    required this.scrollController,
    required this.onOpenShow,
  });

  static const _sortPref = 'videos';

  Future<void> _pullToRefresh() async {
    await controller.refresh();
    if (controller.failed) {
      showAppToast(message: m.videos.loadFailed, kind: ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final library = controller.library;
    if (library == null) {
      if (controller.failed) {
        return MusicMessage(
          icon: Icons.cloud_off_outlined,
          title: m.videos.loadFailed,
          action: TextButton(
            onPressed: controller.refresh,
            child: Text(m.common.retry),
          ),
        );
      }
      return const Center(child: CircularProgressIndicator());
    }
    final sort = VideoSort.fromId(
      context.select<PrefsService, String?>((p) => p.sortPref(_sortPref)),
    );
    final shows = sortShows(library.shows, sort);
    final others = sortVideos(library.others, sort);
    final bottom = MediaQuery.paddingOf(context).bottom;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 600;
        final tileWidth = wide ? 260.0 : 200.0;
        return RefreshIndicator(
          onRefresh: _pullToRefresh,
          child: CustomScrollView(
            key: const PageStorageKey('videos'),
            controller: scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              if (library.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: MusicMessage(
                    icon: Icons.movie_outlined,
                    title: m.videos.emptyTitle,
                    body: m.videos.emptyBody,
                  ),
                )
              else ...[
                if (library.continueWatching.isNotEmpty) ...[
                  MusicHeader(title: m.videos.continueWatching),
                  SliverToBoxAdapter(
                    child: _ContinueRow(
                      videos: library.continueWatching,
                      cardWidth: wide ? 260 : 220,
                    ),
                  ),
                ],
                SliverPadding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 0),
                  sliver: SliverToBoxAdapter(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: SortChip(
                        options: [
                          (key: VideoSort.title.id, label: m.common.sortTitle),
                          (
                            key: VideoSort.recentlyAdded.id,
                            label: m.common.sortRecentlyAdded,
                          ),
                          (key: VideoSort.year.id, label: m.common.sortYear),
                        ],
                        selected: sort.id,
                        onSorted: (id) =>
                            PrefsService.instance.setSortPref(_sortPref, id),
                      ),
                    ),
                  ),
                ),
                if (shows.isNotEmpty) ...[
                  MusicHeader(title: m.videos.shows),
                  VideoGrid(
                    count: shows.length,
                    tileWidth: tileWidth,
                    builder: (context, i) {
                      final show = shows[i];
                      return ShowTile(
                        show: show,
                        onTap: () => onOpenShow(show.name),
                      );
                    },
                  ),
                ],
                if (others.isNotEmpty) ...[
                  if (shows.isNotEmpty)
                    MusicHeader(title: m.videos.otherVideos)
                  else
                    const SliverPadding(padding: EdgeInsets.only(top: 16)),
                  VideoGrid(
                    count: others.length,
                    tileWidth: tileWidth,
                    builder: (context, i) => VideoTile(
                      video: others[i],
                      onTap: () => playVideos(context, others, index: i),
                    ),
                  ),
                ],
              ],
              SliverPadding(padding: EdgeInsets.only(bottom: bottom + 16)),
            ],
          ),
        );
      },
    );
  }
}

class _ContinueRow extends StatelessWidget {
  final List<Video> videos;
  final double cardWidth;

  const _ContinueRow({required this.videos, required this.cardWidth});

  @override
  Widget build(BuildContext context) {
    final height = VideoTile.extentFor(context, cardWidth);
    return SizedBox(
      height: height,
      child: ListView.separated(
        key: const ValueKey('videos-continue'),
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
        itemCount: videos.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, i) => SizedBox(
          width: cardWidth,
          child: VideoTile(
            key: ValueKey('continue-${videos[i].id}'),
            video: videos[i],
            onTap: () => playVideos(context, [videos[i]]),
          ),
        ),
      ),
    );
  }
}

/// Keeps a tab's list, and where it was scrolled to, while another tab shows.
class _KeepAlive extends StatefulWidget {
  final Widget child;

  const _KeepAlive({required this.child});

  @override
  State<_KeepAlive> createState() => _KeepAliveState();
}

class _KeepAliveState extends State<_KeepAlive>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
