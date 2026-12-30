import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/video.dart';
import 'package:jukebox_core/services/deep_link_service.dart';

import 'package:jukebox/utils/app_toast.dart';
import 'package:jukebox/views/home/home_app_bar_spec.dart';
import 'package:jukebox/views/music/music_widgets.dart';
import 'package:jukebox/views/videos/series_view.dart';
import 'package:jukebox/views/videos/video_widgets.dart';
import 'package:jukebox/views/videos/videos_controller.dart';

/// A [DeepLink] to a video, by its id, which plays it.
const kVideoLinkType = 'video';

/// A [DeepLink] to a show's page, by its name.
const kSeriesLinkType = 'series';

/// The Videos section: what to continue watching, then the shows, then
/// every other video, as on the web.
class VideosSectionView extends StatefulWidget {
  final ScrollController scrollController;
  final ValueNotifier<Future<void> Function()?>? refreshHolder;
  final ValueNotifier<HomeAppBarSpec?>? appBarSpec;

  /// A video to play or a show to open once the section shows, such as a
  /// search result. Cleared once handled.
  final ValueNotifier<DeepLink?>? deepLink;
  final VideosController? controller;

  const VideosSectionView({
    super.key,
    required this.scrollController,
    this.refreshHolder,
    this.appBarSpec,
    this.deepLink,
    this.controller,
  });

  @override
  State<VideosSectionView> createState() => _VideosSectionViewState();
}

class _VideosSectionViewState extends State<VideosSectionView> {
  late final VideosController _controller =
      widget.controller ?? VideosController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChanged);
    _controller.load();
    widget.deepLink?.addListener(_followLink);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.refreshHolder?.value = _controller.refresh;
      _offerAppBar();
      _followLink();
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    widget.deepLink?.removeListener(_followLink);
    if (widget.refreshHolder?.value == _controller.refresh) {
      widget.refreshHolder?.value = null;
    }
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  void _offerAppBar() {
    widget.appBarSpec?.value = HomeAppBarSpec(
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
    }
  }

  void _openShow(String name) =>
      SeriesView.open(context, name: name, service: _controller.service);

  Future<void> _pullToRefresh() async {
    await _controller.refresh();
    if (_controller.failed) {
      showAppToast(message: m.videos.loadFailed, kind: ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final library = _controller.library;
    if (library == null) {
      if (_controller.failed) {
        return MusicMessage(
          icon: Icons.cloud_off_outlined,
          title: m.videos.loadFailed,
          action: TextButton(
            onPressed: _controller.refresh,
            child: Text(m.common.retry),
          ),
        );
      }
      return const Center(child: CircularProgressIndicator());
    }
    final bottom = MediaQuery.paddingOf(context).bottom;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 600;
        final tileWidth = wide ? 260.0 : 200.0;
        return RefreshIndicator(
          onRefresh: _pullToRefresh,
          child: CustomScrollView(
            key: const PageStorageKey('videos'),
            controller: widget.scrollController,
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
                if (library.shows.isNotEmpty) ...[
                  MusicHeader(title: m.videos.shows),
                  VideoGrid(
                    count: library.shows.length,
                    tileWidth: tileWidth,
                    builder: (context, i) {
                      final show = library.shows[i];
                      return ShowTile(
                        show: show,
                        onTap: () => _openShow(show.name),
                      );
                    },
                  ),
                ],
                if (library.others.isNotEmpty) ...[
                  if (library.shows.isNotEmpty)
                    MusicHeader(title: m.videos.otherVideos),
                  if (library.shows.isEmpty && library.continueWatching.isEmpty)
                    const SliverPadding(padding: EdgeInsets.only(top: 16)),
                  VideoGrid(
                    count: library.others.length,
                    tileWidth: tileWidth,
                    builder: (context, i) => VideoTile(
                      video: library.others[i],
                      onTap: () =>
                          playVideos(context, library.others, index: i),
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
