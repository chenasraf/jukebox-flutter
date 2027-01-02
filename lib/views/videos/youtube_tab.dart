import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/youtube.dart';
import 'package:jukebox_core/services/prefs_service.dart';

import 'package:jukebox/utils/app_toast.dart';
import 'package:jukebox/views/music/music_widgets.dart';
import 'package:jukebox/views/videos/video_widgets.dart';
import 'package:jukebox/views/videos/youtube_channels_view.dart';
import 'package:jukebox/views/videos/youtube_controller.dart';
import 'package:jukebox/views/videos/youtube_widgets.dart';
import 'package:jukebox/widgets/sort_picker.dart';

/// The YouTube tab, as on the web: the channels the user follows, what to
/// continue watching, then every video, newest first.
class YouTubeTab extends StatefulWidget {
  final YouTubeController controller;
  final ScrollController scrollController;

  const YouTubeTab({
    super.key,
    required this.controller,
    required this.scrollController,
  });

  @override
  State<YouTubeTab> createState() => _YouTubeTabState();
}

class _YouTubeTabState extends State<YouTubeTab> {
  YouTubeController get _controller => widget.controller;

  static const _sortPref = 'youtube';

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _pullToRefresh() async {
    await _controller.refresh();
    if (_controller.failed) {
      showAppToast(message: m.youtube.loadFailed, kind: ToastKind.error);
    }
  }

  Future<void> _add() async {
    final result = await showYouTubeAddDialog(context, _controller);
    if (result != null) announceYouTubeAdded(result);
  }

  Future<void> _remove(YouTubeVideo video) =>
      tryYouTube(() => _controller.remove(video), m.youtube.removeFailed);

  @override
  Widget build(BuildContext context) {
    final library = _controller.library;
    if (library == null) {
      if (_controller.failed) {
        return MusicMessage(
          icon: Icons.cloud_off_outlined,
          title: m.youtube.loadFailed,
          action: TextButton(
            onPressed: _controller.refresh,
            child: Text(m.common.retry),
          ),
        );
      }
      return const Center(child: CircularProgressIndicator());
    }
    final sort = YouTubeSort.fromId(
      context.select<PrefsService, String?>((p) => p.sortPref(_sortPref)),
    );
    final videos = sortYouTubeVideos(library.videos, sort);
    final bottom = MediaQuery.paddingOf(context).bottom;
    final channels = _controller.channels;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 600;
        final cardWidth = wide ? 260.0 : 220.0;
        return RefreshIndicator(
          onRefresh: _pullToRefresh,
          child: CustomScrollView(
            key: const PageStorageKey('youtube'),
            controller: widget.scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: _ChannelStrip(
                  controller: _controller,
                  channels: channels,
                  onAdd: _add,
                ),
              ),
              if (library.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: MusicMessage(
                    icon: Icons.smart_display_outlined,
                    title: m.youtube.emptyTitle,
                    body: m.youtube.emptyBody,
                    action: FilledButton.icon(
                      key: const ValueKey('youtube-empty-add'),
                      onPressed: _add,
                      icon: const Icon(Icons.add_link_rounded),
                      label: Text(m.youtube.add),
                    ),
                  ),
                )
              else ...[
                if (library.continueWatching.isNotEmpty) ...[
                  MusicHeader(title: m.videos.continueWatching),
                  SliverToBoxAdapter(
                    child: SizedBox(
                      height: VideoTile.extentFor(context, cardWidth),
                      child: ListView.separated(
                        key: const ValueKey('youtube-continue'),
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsetsDirectional.symmetric(
                          horizontal: 16,
                        ),
                        itemCount: library.continueWatching.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (context, i) {
                          final video = library.continueWatching[i];
                          return SizedBox(
                            width: cardWidth,
                            child: YouTubeTile(
                              key: ValueKey('yt-continue-${video.id}'),
                              video: video,
                              onTap: () => playYouTubeVideos(context, [video]),
                              onRemove: _remove,
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ],
                MusicHeader(title: m.youtube.allVideos),
                SliverPadding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 8),
                  sliver: SliverToBoxAdapter(
                    child: Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: SortChip(
                        options: [
                          (
                            key: YouTubeSort.newest.id,
                            label: m.common.sortNewest,
                          ),
                          (
                            key: YouTubeSort.recentlyAdded.id,
                            label: m.common.sortRecentlyAdded,
                          ),
                          (
                            key: YouTubeSort.title.id,
                            label: m.common.sortTitle,
                          ),
                          (
                            key: YouTubeSort.channel.id,
                            label: m.common.sortChannel,
                          ),
                        ],
                        selected: sort.id,
                        onSorted: (id) =>
                            PrefsService.instance.setSortPref(_sortPref, id),
                      ),
                    ),
                  ),
                ),
                VideoGrid(
                  count: videos.length,
                  tileWidth: wide ? 260 : 200,
                  builder: (context, i) => YouTubeTile(
                    video: videos[i],
                    onTap: () => playYouTubeVideos(context, videos, index: i),
                    onRemove: _remove,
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

/// The channels followed, as chips that open each one's videos, with their
/// new videos counted; and the way to add a video or a channel.
class _ChannelStrip extends StatelessWidget {
  final YouTubeController controller;
  final List<YouTubeChannel> channels;
  final VoidCallback onAdd;

  const _ChannelStrip({
    required this.controller,
    required this.channels,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SizedBox(
      height: 56,
      // A handful of channels: built at once, so each is there to find.
      child: SingleChildScrollView(
        key: const ValueKey('youtube-channel-strip'),
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 8),
        child: Row(
          children: [
            ActionChip(
              key: const ValueKey('youtube-add'),
              avatar: const Icon(Icons.add_link_rounded, size: 18),
              label: Text(m.youtube.add),
              onPressed: onAdd,
            ),
            const SizedBox(width: 8),
            ActionChip(
              key: const ValueKey('youtube-channels'),
              avatar: const Icon(Icons.subscriptions_outlined, size: 18),
              label: Text(m.youtube.channels),
              onPressed: () => YouTubeChannelsView.open(context, controller),
            ),
            for (final channel in channels) ...[
              const SizedBox(width: 8),
              ActionChip(
                key: ValueKey('channel-chip-${channel.id}'),
                avatar: YouTubeChannelAvatar(channel: channel, radius: 10),
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(channel.displayTitle),
                    if (controller.newCount(channel.id) case final fresh
                        when fresh > 0) ...[
                      const SizedBox(width: 6),
                      Badge(
                        label: Text('$fresh'),
                        backgroundColor: cs.primary,
                        textColor: cs.onPrimary,
                      ),
                    ],
                  ],
                ),
                onPressed: () =>
                    YouTubeChannelView.open(context, controller, channel.id),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
