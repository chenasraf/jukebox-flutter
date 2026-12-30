import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/video.dart';
import 'package:jukebox_core/utils/text_direction.dart';

import 'package:jukebox/services/video_service.dart';
import 'package:jukebox/utils/app_toast.dart';
import 'package:jukebox/views/music/music_widgets.dart';
import 'package:jukebox/views/player/video_area.dart';
import 'package:jukebox/views/podcasts/podcast_widgets.dart';
import 'package:jukebox/views/videos/video_widgets.dart';
import 'package:jukebox/views/videos/videos_controller.dart';
import 'package:jukebox/widgets/readable_width.dart';

/// A show's page: its poster and name over its episodes, season by season,
/// each season playable on its own.
class SeriesView extends StatefulWidget {
  final String name;
  final SeriesController? controller;
  final VideoService? service;

  const SeriesView({
    super.key,
    required this.name,
    this.controller,
    this.service,
  });

  static Future<void> open(
    BuildContext context, {
    required String name,
    VideoService? service,
  }) => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => SeriesView(name: name, service: service),
    ),
  );

  @override
  State<SeriesView> createState() => _SeriesViewState();
}

class _SeriesViewState extends State<SeriesView> {
  late final SeriesController _controller =
      widget.controller ??
      SeriesController(name: widget.name, service: widget.service);

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChanged);
    _controller.load();
  }

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _pullToRefresh() async {
    await _controller.refresh();
    if (_controller.failed) {
      showAppToast(message: m.videos.seriesLoadFailed, kind: ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final episodes = _controller.episodes;
    return Scaffold(
      appBar: AppBar(title: Text(widget.name)),
      body: episodes == null
          ? _controller.failed
                ? MusicMessage(
                    icon: Icons.cloud_off_outlined,
                    title: m.videos.seriesLoadFailed,
                    action: TextButton(
                      onPressed: _controller.refresh,
                      child: Text(m.common.retry),
                    ),
                  )
                : const Center(child: CircularProgressIndicator())
          : _body(context, episodes),
    );
  }

  Widget _body(BuildContext context, List<Video> episodes) {
    final theme = Theme.of(context);
    final show = VideoShow(name: widget.name, videos: episodes);
    final seasons = _controller.seasons;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 600;
        return RefreshIndicator(
          onRefresh: _pullToRefresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 0),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: kReadableWidth,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: PodcastCover(
                              url: show.poster,
                              radius: 0,
                              icon: Icons.live_tv_outlined,
                              iconSize: 64,
                              aspectRatio: kVideoAspect,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            show.name,
                            textDirection: detectTextDirection(show.name),
                            style: theme.textTheme.headlineSmall,
                          ),
                          Text(
                            showSummary(show),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: 8),
                          FilledButton.icon(
                            key: const ValueKey('series-play-all'),
                            onPressed: episodes.isEmpty
                                ? null
                                : () => playVideos(context, episodes),
                            icon: const Icon(Icons.play_arrow_rounded),
                            label: Text(m.videos.playAll),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              for (final season in seasons) ...[
                SliverPadding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 24, 8, 8),
                  sliver: SliverToBoxAdapter(
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                season.specials
                                    ? m.videos.specials
                                    : m.videos.season(season.number),
                                style: theme.textTheme.titleMedium,
                              ),
                              Text(
                                m.videos.episodeCount(season.episodes.length),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        TextButton.icon(
                          key: ValueKey('play-season-${season.number}'),
                          onPressed: () => playVideos(context, season.episodes),
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: Text(m.videos.playSeason),
                        ),
                      ],
                    ),
                  ),
                ),
                VideoGrid(
                  count: season.episodes.length,
                  tileWidth: wide ? 260 : 200,
                  builder: (context, i) => VideoTile(
                    video: season.episodes[i],
                    asEpisode: true,
                    onTap: () => playVideos(context, season.episodes, index: i),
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
