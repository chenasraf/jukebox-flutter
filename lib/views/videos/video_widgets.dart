import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/playlist.dart';
import 'package:jukebox_core/models/video.dart';
import 'package:jukebox_core/utils/text_direction.dart';

import 'package:jukebox/player/playable.dart';
import 'package:jukebox/player/player_view_model.dart';
import 'package:jukebox/player/video_kind.dart';
import 'package:jukebox/utils/app_toast.dart';
import 'package:jukebox/views/player/player_dock.dart';
import 'package:jukebox/views/player/player_scope.dart';
import 'package:jukebox/views/player/video_area.dart';
import 'package:jukebox/views/playlists/add_to_playlist.dart';
import 'package:jukebox/views/podcasts/podcast_widgets.dart';
import 'package:jukebox/widgets/context_menu.dart';

/// Plays [videos] from the one at [index], in place of whatever was queued,
/// and brings the player up to watch it in. The one already playing goes on
/// rather than starting over.
Future<void> playVideos(
  BuildContext context,
  List<Video> videos, {
  int index = 0,
}) async {
  final player = PlayerScope.read(context);
  if (player == null || videos.isEmpty) return;
  final video = videos[index];
  youTubeCornerDismissed.value = null;
  if (player.isCurrentVideo(video.id)) {
    await player.play();
  } else if (videos.length == 1) {
    await player.playVideo(video);
  } else {
    await player.playVideos(videos, index: index);
  }
  showNowPlaying();
}

/// The "Episode 3 · Title" an episode is listed as in its show, or the
/// video's own title.
String episodeListTitle(Video video) {
  final number = video.episode;
  if (number == null) return video.displayTitle;
  final title = video.episodeTitle?.trim();
  if (title != null && title.isNotEmpty) {
    return m.videos.episodeTitle(number, title);
  }
  return m.videos.episodeNumber(number);
}

/// "2 seasons · 14 episodes".
String showSummary(VideoShow show) => [
  m.videos.seasonCount(show.seasonCount),
  m.videos.episodeCount(show.videos.length),
].join(' · ');

/// A video's menu: play, play next, add to the queue or a playlist.
List<ContextMenuAction> videoMenuActions(BuildContext context, Video video) {
  final player = PlayerScope.read(context);
  return [
    if (player != null) ...[
      ContextMenuAction(
        icon: Icons.play_arrow_rounded,
        label: m.player.play,
        onSelected: () => playVideos(context, [video]),
      ),
      ContextMenuAction(
        icon: Icons.playlist_play_rounded,
        label: m.player.playNext,
        onSelected: () {
          player.playNext(VideoPlayable(video));
          showAppToast(message: m.player.playingNext);
        },
      ),
      ContextMenuAction(
        icon: Icons.playlist_add_rounded,
        label: m.player.addToQueue,
        onSelected: () {
          final before = player.queue.length;
          player.addToQueue(VideoPlayable(video));
          showAppToast(
            message: player.queue.length == before
                ? m.player.alreadyQueued
                : m.player.addedToQueue,
          );
        },
      ),
    ],
    addToPlaylistAction(
      context,
      () => [PlaylistItemRef(PlaylistEntryType.video, video.id)],
    ),
  ];
}

/// How far through [video] the user is, following the player while it
/// plays: null for one not started or watched.
class _LiveProgress extends StatelessWidget {
  final Video video;
  final Widget Function(BuildContext context, double? progress) builder;

  const _LiveProgress({required this.video, required this.builder});

  @override
  Widget build(BuildContext context) {
    final player = PlayerScope.maybeOf(context);
    final length = video.duration;
    if (player == null ||
        !player.isCurrentVideo(video.id) ||
        length == null ||
        length <= 0) {
      return builder(context, video.progress);
    }
    return ValueListenableBuilder<Duration>(
      valueListenable: player.position,
      builder: (context, at, _) {
        final seconds = at.inSeconds;
        return builder(
          context,
          seconds <= 0 ? video.progress : (seconds / length).clamp(0.0, 1.0),
        );
      },
    );
  }
}

/// A video's 16:9 poster, its length in the corner, how far through it the
/// user is along its foot, and a mark once it's been watched.
class VideoPoster extends StatelessWidget {
  final Video video;
  final double radius;

  const VideoPoster({super.key, required this.video, this.radius = 12});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final length = video.duration;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Stack(
        children: [
          PodcastCover.ofKind(
            PlayableKind.video,
            url: video.thumbnail,
            radius: 0,
            iconSize: 40,
            aspectRatio: kVideoAspect,
          ),
          if (length != null && length > 0)
            PositionedDirectional(
              end: 6,
              bottom: 8,
              child: _Badge(text: formatClock(Duration(seconds: length))),
            ),
          if (video.watched)
            PositionedDirectional(
              top: 6,
              end: 6,
              child: Tooltip(
                message: m.videos.watched,
                child: CircleAvatar(
                  key: ValueKey('watched-${video.id}'),
                  radius: 12,
                  backgroundColor: cs.primary,
                  child: Icon(
                    Icons.check_rounded,
                    size: 16,
                    color: cs.onPrimary,
                  ),
                ),
              ),
            ),
          PositionedDirectional(
            start: 0,
            end: 0,
            bottom: 0,
            child: _LiveProgress(
              video: video,
              builder: (context, progress) => progress == null
                  ? const SizedBox.shrink()
                  : LinearProgressIndicator(
                      key: ValueKey('progress-${video.id}'),
                      value: progress,
                      minHeight: 4,
                      color: cs.primary,
                      backgroundColor: Colors.black38,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String text;

  const _Badge({required this.text});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.black.withValues(alpha: 0.7),
      borderRadius: BorderRadius.circular(4),
    ),
    child: Padding(
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: 4,
        vertical: 1,
      ),
      child: Text(
        text,
        style: Theme.of(
          context,
        ).textTheme.labelSmall?.copyWith(color: Colors.white),
      ),
    ),
  );
}

/// A video in a grid: poster, title and what it belongs to.
class VideoTile extends StatelessWidget {
  final Video video;
  final VoidCallback onTap;

  /// Whether it is listed in its show, by its episode, rather than on its
  /// own.
  final bool asEpisode;

  const VideoTile({
    super.key,
    required this.video,
    required this.onTap,
    this.asEpisode = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = asEpisode ? episodeListTitle(video) : videoTitle(video);
    final byline = asEpisode ? video.year?.toString() : videoByline(video);
    return ContextMenuArea(
      actions: () => videoMenuActions(context, video),
      child: InkWell(
        key: ValueKey('video-${video.id}'),
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            VideoPoster(video: video),
            const SizedBox(height: 8),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textDirection: detectTextDirection(title),
              style: theme.textTheme.titleSmall,
            ),
            if (byline != null)
              Text(
                byline,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// A tile's height in a grid column [width] wide, at the current text
  /// size: the poster, two lines of title and a byline.
  static double extentFor(BuildContext context, double width) {
    final textTheme = Theme.of(context).textTheme;
    double heightOf(String text, TextStyle? style, int lines) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        maxLines: lines,
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final height = painter.height;
      painter.dispose();
      return height;
    }

    return (width / kVideoAspect +
            8 +
            heightOf('A\nA', textTheme.titleSmall, 2) +
            heightOf('A', textTheme.bodySmall, 1))
        .ceilToDouble();
  }
}

/// A show in a grid: its poster, name, and how many seasons and episodes.
class ShowTile extends StatelessWidget {
  final VideoShow show;
  final VoidCallback onTap;

  const ShowTile({super.key, required this.show, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      key: ValueKey('show-${show.name}'),
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: PodcastCover(
              url: show.poster,
              radius: 0,
              icon: Icons.live_tv_outlined,
              aspectRatio: kVideoAspect,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            show.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textDirection: detectTextDirection(show.name),
            style: theme.textTheme.titleSmall,
          ),
          Text(
            showSummary(show),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Tiles in a grid of columns at most [tileWidth] wide, each [extent] tall
/// for its column width.
class VideoGrid extends StatelessWidget {
  final int count;
  final double tileWidth;
  final Widget Function(BuildContext context, int index) builder;

  const VideoGrid({
    super.key,
    required this.count,
    required this.tileWidth,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
    sliver: SliverLayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.crossAxisExtent;
        if (width <= 0) return const SliverToBoxAdapter();
        const spacing = 16.0;
        final columns = (width / (tileWidth + spacing)).ceil().clamp(
          1,
          1 << 20,
        );
        final column = (width - spacing * (columns - 1)) / columns;
        return SliverGrid(
          gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: tileWidth,
            mainAxisSpacing: spacing,
            crossAxisSpacing: spacing,
            mainAxisExtent: VideoTile.extentFor(context, column),
          ),
          delegate: SliverChildBuilderDelegate(builder, childCount: count),
        );
      },
    ),
  );
}
