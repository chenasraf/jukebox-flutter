import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/utils/platform_info.dart';
import 'package:jukebox_core/utils/text_direction.dart';

import 'package:jukebox/player/playable.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/video_kind.dart';
import 'package:jukebox/player/youtube_kind.dart';
import 'package:jukebox/utils/podcast_format.dart';
import 'package:jukebox/views/home/section_navigator.dart';
import 'package:jukebox/views/player/player_scope.dart';
import 'package:jukebox/views/player/video_area.dart';
import 'package:jukebox/views/podcasts/podcast_widgets.dart';
import 'package:jukebox/views/videos/series_view.dart';

/// The desktop's page for the video playing, and whether it is on screen:
/// while it is, the side panel and the corner player leave the video to it.
class VideoPages {
  VideoPages._();

  /// Whether the video plays on its own page here. Elsewhere it plays in
  /// Now Playing, or at the head of the side panel.
  static bool get enabled => PlatformInfo.isDesktop;

  /// Whether the page is on screen: on top of its section, and its section
  /// the one showing.
  static final ValueNotifier<bool> showing = ValueNotifier(false);

  static _VideoPageState? _page;

  /// Brings the page up in the section showing. There is only ever one: an
  /// open one in another section moves here.
  static void open(BuildContext context) {
    final navigator = sectionNavigatorOf(context);
    final page = _page;
    final route = page != null && page.mounted
        ? ModalRoute.of(page.context)
        : null;
    if (page != null && route != null) {
      final own = Navigator.of(page.context);
      if (identical(own, navigator)) {
        navigator.popUntil((r) => r == route);
        return;
      }
      own.removeRoute(route);
    }
    navigator.push(MaterialPageRoute<void>(builder: (_) => const VideoPage()));
  }
}

/// The video playing, large, with what it is beneath: its title, its show
/// and episode, and the rest of what is known about it. It closes itself
/// once no video is playing.
class VideoPage extends StatefulWidget {
  final PlayerController? player;

  const VideoPage({super.key, this.player});

  @override
  State<VideoPage> createState() => _VideoPageState();
}

class _VideoPageState extends State<VideoPage> {
  PlayerController? _player;
  SectionNavigatorScope? _scope;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    VideoPages._page = this;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final player = widget.player ?? PlayerScope.maybeOf(context);
    if (!identical(player, _player)) {
      _player?.removeListener(_onPlayer);
      _player = player?..addListener(_onPlayer);
    }
    final scope = SectionNavigatorScope.maybeOf(context);
    if (!identical(scope, _scope)) {
      _scope?.showing?.removeListener(_onSection);
      _scope = scope?..showing?.addListener(_onSection);
    }
  }

  @override
  void dispose() {
    _player?.removeListener(_onPlayer);
    _scope?.showing?.removeListener(_onSection);
    if (identical(VideoPages._page, this)) {
      VideoPages._page = null;
      _afterFrame(() {
        if (VideoPages._page == null) VideoPages.showing.value = false;
      });
    }
    super.dispose();
  }

  void _onSection() {
    if (mounted) setState(() {});
  }

  void _onPlayer() {
    if (!mounted) return;
    if (isVideoItem(_player?.current)) {
      setState(() {});
      return;
    }
    final route = ModalRoute.of(context);
    if (route == null) return;
    if (route.isCurrent) {
      Navigator.of(context).pop();
    } else {
      Navigator.of(context).removeRoute(route);
    }
  }

  /// Whether this page is the one in front: its route on top of its
  /// navigator, and that navigator the section showing.
  bool _onScreen() {
    if (!(ModalRoute.of(context)?.isCurrent ?? false)) return false;
    final showing = _scope?.showing;
    if (showing == null) return true;
    return identical(showing.value?.currentState, Navigator.of(context));
  }

  void _report(bool visible) => _afterFrame(() {
    if (identical(VideoPages._page, this)) VideoPages.showing.value = visible;
  });

  // The panel and corner player listen, and can't rebuild mid-build.
  static void _afterFrame(VoidCallback callback) {
    SchedulerBinding.instance.addPostFrameCallback((_) => callback());
    SchedulerBinding.instance.ensureVisualUpdate();
  }

  @override
  Widget build(BuildContext context) {
    final visible = _onScreen();
    if (visible != _visible) {
      _visible = visible;
      _report(visible);
    }
    final player = _player;
    final item = player?.current;
    if (player == null || item == null || !isVideoItem(item)) {
      return const Scaffold(body: SizedBox.shrink());
    }
    return Scaffold(
      appBar: AppBar(),
      body: LayoutBuilder(
        builder: (context, box) {
          const gutter = 24.0;
          // Wide enough to fill the page, short enough to leave the title
          // in view beneath it.
          final width = math.max(
            240.0,
            math.min(
              box.maxWidth - gutter * 2,
              (box.maxHeight - 160) * kVideoAspect,
            ),
          );
          return SingleChildScrollView(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: gutter,
              vertical: 16,
            ),
            child: Center(
              child: SizedBox(
                width: width,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Hidden in another section, it leaves the picture to
                    // the side panel or the corner, YouTube's above all,
                    // which can be in only one place.
                    if (visible)
                      VideoArea(player: player, width: width, radius: 12)
                    else
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: PodcastCover.ofKind(
                          item.kind,
                          url: item.cover,
                          radius: 0,
                          iconSize: 64,
                          aspectRatio: kVideoAspect,
                        ),
                      ),
                    const SizedBox(height: 16),
                    VideoDetails(item: item),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// What is known about a video, under it on its page: title, show and
/// episode (the show opening its page), channel, genre, year and length.
class VideoDetails extends StatelessWidget {
  final Playable item;

  const VideoDetails({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final video = videoOf(item);
    final youTube = youTubeOf(item);
    final series = video?.series;
    final code = video == null ? null : episodeCode(video);
    final seconds = item.duration?.inSeconds ?? 0;
    final facts = [
      ?video?.genre,
      if (video?.year != null) '${video!.year}',
      if (seconds > 0) formatListeningTime(seconds),
    ];
    final byline = series == null
        ? (youTube?.channelName ?? item.subtitle)
        : null;
    final title = item.title ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.headlineSmall,
          textDirection: detectTextDirection(title),
        ),
        const SizedBox(height: 4),
        if (series != null)
          Row(
            children: [
              Flexible(
                child: InkWell(
                  borderRadius: BorderRadius.circular(4),
                  onTap: () => SeriesView.open(context, name: series),
                  child: Text(
                    series,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              ),
              if (code != null) ...[
                const SizedBox(width: 8),
                Text(code, style: muted),
              ],
            ],
          )
        else if (byline != null && byline.isNotEmpty)
          Text(byline, style: theme.textTheme.titleMedium),
        if (facts.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(facts.join(' · '), style: muted),
        ],
      ],
    );
  }
}
