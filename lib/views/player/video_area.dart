import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:window_manager/window_manager.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/utils/platform_info.dart';

import 'package:jukebox/player/picture_in_picture.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/player_view_model.dart';
import 'package:jukebox/player/subtitles.dart';
import 'package:jukebox/player/video_engine.dart';
import 'package:jukebox/player/video_kind.dart';
import 'package:jukebox/player/youtube_engine.dart';
import 'package:jukebox/player/youtube_kind.dart';
import 'package:jukebox/views/player/player_controls.dart';
import 'package:jukebox/views/podcasts/podcast_widgets.dart';
import 'package:jukebox/widgets/sort_picker.dart';

/// Where a video's picture sits: always 16:9, the picture letterboxed in it.
const double kVideoAspect = 16 / 9;

/// What going fullscreen changes about the device, apart from the page
/// itself, so a fake can stand in for it in tests.
abstract class FullscreenSystem {
  /// Turns a phone on its side, hides the system's bars; a desktop window
  /// fills the screen.
  Future<void> enter({required bool phone});

  /// Puts back what [enter] changed.
  Future<void> exit({required bool phone});
}

class PlatformFullscreenSystem implements FullscreenSystem {
  const PlatformFullscreenSystem();

  @override
  Future<void> enter({required bool phone}) async {
    if (PlatformInfo.isDesktopHost) {
      await windowManager.setFullScreen(true);
      return;
    }
    if (phone) {
      await SystemChrome.setPreferredOrientations(const [
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
    }
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  Future<void> exit({required bool phone}) async {
    if (PlatformInfo.isDesktopHost) {
      await windowManager.setFullScreen(false);
      return;
    }
    await SystemChrome.setPreferredOrientations(const []);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }
}

/// Whether the video is showing fullscreen, and the way in and out.
class VideoFullscreen extends ChangeNotifier {
  VideoFullscreen({this.system = const PlatformFullscreenSystem()});

  static final VideoFullscreen instance = VideoFullscreen();

  final FullscreenSystem system;
  bool _active = false;
  bool _phone = false;

  bool get active => _active;

  /// Opens the fullscreen video over the app, turning a phone (a screen
  /// narrower than a tablet's) on its side. It closes with back, its close
  /// button, or the video leaving the player.
  Future<void> open(
    BuildContext context, {
    required PlayerController player,
    VideoOutput? output,
    SubtitleController? subtitles,
  }) async {
    if (_active) return;
    _active = true;
    _phone = MediaQuery.sizeOf(context).shortestSide < 600;
    notifyListeners();
    unawaited(system.enter(phone: _phone));
    await Navigator.of(context, rootNavigator: true).push(
      PageRouteBuilder<void>(
        opaque: true,
        pageBuilder: (_, _, _) => VideoFullscreenPage(
          player: player,
          output: output,
          subtitles: subtitles,
        ),
        transitionsBuilder: (_, animation, _, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
    _active = false;
    notifyListeners();
    await system.exit(phone: _phone);
  }
}

/// The video's picture: what the engine draws once it plays here, the
/// poster until then (or while it plays on a TV), with the subtitles
/// chosen over it.
class VideoPicture extends StatelessWidget {
  final PlayerController player;
  final VideoOutput? output;
  final SubtitleController? subtitles;

  /// Size of the subtitles' text.
  final double subtitleSize;

  const VideoPicture({
    super.key,
    required this.player,
    this.output,
    this.subtitles,
    this.subtitleSize = 16,
  });

  @override
  Widget build(BuildContext context) {
    final out = output ?? VideoOutput.instance;
    return ColoredBox(
      color: Colors.black,
      child: ListenableBuilder(
        listenable: Listenable.merge([out, player]),
        builder: (context, _) {
          final view = out.value;
          final local = identical(player.engine, player.localEngine);
          final item = player.current;
          final showing = view != null && local && isVideoItem(item);
          return Stack(
            fit: StackFit.expand,
            children: [
              if (showing)
                Center(
                  child: AspectRatio(
                    aspectRatio: view.aspectRatio,
                    child: KeyedSubtree(
                      key: const ValueKey('video-surface'),
                      child: view.build(context),
                    ),
                  ),
                )
              else
                PodcastCover.ofKind(
                  item?.kind,
                  url: item?.cover,
                  radius: 0,
                  iconSize: 64,
                  aspectRatio: kVideoAspect,
                ),
              if (showing)
                SubtitleOverlay(
                  player: player,
                  subtitles: subtitles,
                  fontSize: subtitleSize,
                ),
              if (player.isLoading)
                const Center(child: CircularProgressIndicator()),
            ],
          );
        },
      ),
    );
  }
}

/// The subtitle line for where the video is, along its foot.
class SubtitleOverlay extends StatelessWidget {
  final PlayerController player;
  final SubtitleController? subtitles;
  final double fontSize;

  const SubtitleOverlay({
    super.key,
    required this.player,
    this.subtitles,
    this.fontSize = 16,
  });

  @override
  Widget build(BuildContext context) {
    final controller = subtitles ?? SubtitleController.maybeInstance;
    if (controller == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: Listenable.merge([controller, player.position]),
      builder: (context, _) {
        final text = controller.textAt(player.position.value);
        if (text == null) return const SizedBox.shrink();
        return PositionedDirectional(
          start: 12,
          end: 12,
          bottom: fontSize,
          child: Center(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.6),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Padding(
                padding: const EdgeInsetsDirectional.symmetric(
                  horizontal: 8,
                  vertical: 2,
                ),
                child: Text(
                  text,
                  key: const ValueKey('subtitle-text'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: fontSize,
                    height: 1.3,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The video in the player: 16:9, [width] across. A tap plays or pauses it,
/// as on the web; a double tap, or the corner button, shows it fullscreen.
class VideoArea extends StatelessWidget {
  final PlayerController player;
  final double width;
  final double radius;
  final VideoOutput? output;
  final SubtitleController? subtitles;
  final VideoFullscreen? fullscreen;

  const VideoArea({
    super.key,
    required this.player,
    required this.width,
    this.radius = 16,
    this.output,
    this.subtitles,
    this.fullscreen,
  });

  @override
  Widget build(BuildContext context) {
    final full = fullscreen ?? VideoFullscreen.instance;
    void openFull() => full.open(
      context,
      player: player,
      output: output,
      subtitles: subtitles,
    );
    final picture = VideoPicture(
      player: player,
      output: output,
      subtitles: subtitles,
    );
    return SizedBox(
      key: const ValueKey('video-area'),
      width: width,
      child: AspectRatio(
        aspectRatio: kVideoAspect,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // YouTube's player has controls of its own, which need the
              // taps.
              if (isYouTubeItem(player.current))
                picture
              else
                GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: player.togglePlay,
                  onDoubleTap: openFull,
                  child: picture,
                ),
              PositionedDirectional(
                end: 4,
                bottom: 4,
                child: IconButton(
                  key: const ValueKey('video-fullscreen'),
                  tooltip: m.videos.fullscreen,
                  onPressed: openFull,
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black45,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.fullscreen_rounded),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Picks which subtitles show, or none.
class SubtitlesButton extends StatelessWidget {
  final SubtitleController? subtitles;
  final Color? color;

  const SubtitlesButton({super.key, this.subtitles, this.color});

  @override
  Widget build(BuildContext context) {
    final controller = subtitles ?? SubtitleController.maybeInstance;
    if (controller == null) return const SizedBox.shrink();
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final tracks = controller.tracks;
        if (tracks.isEmpty) return const SizedBox.shrink();
        final on = controller.selected != null;
        return Builder(
          builder: (anchor) => IconButton(
            key: const ValueKey('subtitles-button'),
            tooltip: m.videos.subtitles,
            isSelected: on,
            color: color,
            onPressed: () async {
              final picked = await showSortPicker(
                anchor,
                title: m.videos.subtitles,
                options: [
                  (key: '', label: m.videos.subtitlesOff),
                  for (var i = 0; i < tracks.length; i++)
                    (key: '$i', label: tracks[i].label),
                ],
                selected: '${controller.selected ?? ''}',
              );
              if (picked == null) return;
              await controller.select(int.tryParse(picked));
            },
            icon: const Icon(Icons.closed_caption_off_outlined),
            selectedIcon: const Icon(Icons.closed_caption_rounded),
          ),
        );
      },
    );
  }
}

/// The video over the whole screen, black around it. A tap shows or hides
/// the controls over it; back, or their close button, leaves.
class VideoFullscreenPage extends StatefulWidget {
  final PlayerController player;
  final VideoOutput? output;
  final SubtitleController? subtitles;

  const VideoFullscreenPage({
    super.key,
    required this.player,
    this.output,
    this.subtitles,
  });

  @override
  State<VideoFullscreenPage> createState() => _VideoFullscreenPageState();
}

class _VideoFullscreenPageState extends State<VideoFullscreenPage> {
  bool _controls = true;
  Timer? _hide;

  @override
  void initState() {
    super.initState();
    widget.player.addListener(_onPlayer);
    _scheduleHide();
  }

  @override
  void dispose() {
    widget.player.removeListener(_onPlayer);
    _hide?.cancel();
    super.dispose();
  }

  /// Leaves once no video is playing any more.
  void _onPlayer() {
    if (!mounted) return;
    if (!isVideoItem(widget.player.current)) {
      Navigator.of(context).maybePop();
      return;
    }
    setState(() {});
  }

  /// YouTube's player draws its own controls and takes the taps, so the
  /// page's own stay up, kept to the way out.
  bool get _youTube => isYouTubeItem(widget.player.current);

  void _scheduleHide() {
    _hide?.cancel();
    if (_youTube) return;
    _hide = Timer(const Duration(seconds: 3), () {
      if (mounted && widget.player.isPlaying) setState(() => _controls = false);
    });
  }

  void _toggleControls() {
    setState(() => _controls = !_controls);
    if (_controls) _scheduleHide();
  }

  @override
  Widget build(BuildContext context) {
    final player = widget.player;
    final theme = Theme.of(context);
    final dark = ThemeData(
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: theme.colorScheme.primary,
        brightness: Brightness.dark,
      ),
    );
    if (_youTube) {
      return Theme(
        data: dark,
        child: Scaffold(
          key: const ValueKey('video-fullscreen-page'),
          backgroundColor: Colors.black,
          body: Stack(
            fit: StackFit.expand,
            children: [
              YouTubePlacePriority(
                priority: YouTubePlacePriority.fullscreen,
                child: VideoPicture(player: player, output: widget.output),
              ),
              SafeArea(
                child: Align(
                  alignment: AlignmentDirectional.topStart,
                  child: IconButton(
                    key: const ValueKey('video-fullscreen-exit'),
                    tooltip: m.videos.exitFullscreen,
                    onPressed: () => Navigator.of(context).maybePop(),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black45,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.fullscreen_exit_rounded),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return Theme(
      data: dark,
      child: Scaffold(
        key: const ValueKey('video-fullscreen-page'),
        backgroundColor: Colors.black,
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _toggleControls,
          child: Stack(
            fit: StackFit.expand,
            children: [
              VideoPicture(
                player: player,
                output: widget.output,
                subtitles: widget.subtitles,
                subtitleSize: 22,
              ),
              AnimatedOpacity(
                opacity: _controls ? 1 : 0,
                duration: const Duration(milliseconds: 200),
                child: IgnorePointer(
                  ignoring: !_controls,
                  child: _FullscreenControls(
                    player: player,
                    subtitles: widget.subtitles,
                    onInteract: _scheduleHide,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FullscreenControls extends StatelessWidget {
  final PlayerController player;
  final SubtitleController? subtitles;
  final VoidCallback onInteract;

  const _FullscreenControls({
    required this.player,
    required this.subtitles,
    required this.onInteract,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.black54, Colors.transparent, Colors.black87],
          stops: [0, 0.4, 1],
        ),
      ),
      child: SafeArea(
        child: Listener(
          onPointerDown: (_) => onInteract(),
          child: PlayerViewBuilder(
            builder: (context, player, view) => Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      key: const ValueKey('video-fullscreen-exit'),
                      tooltip: m.videos.exitFullscreen,
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(Icons.fullscreen_exit_rounded),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        view.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    SubtitlesButton(subtitles: subtitles),
                  ],
                ),
                const Spacer(),
                _FullscreenTransport(player: player, view: view, accent: cs),
                Padding(
                  padding: const EdgeInsetsDirectional.symmetric(horizontal: 8),
                  child: PlayerSeekBar(player: player, color: cs.primary),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FullscreenTransport extends StatelessWidget {
  final PlayerController player;
  final PlayerViewModel view;
  final ColorScheme accent;

  const _FullscreenTransport({
    required this.player,
    required this.view,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final skips = view.skips;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          tooltip: m.player.previous,
          onPressed: view.canPrevious ? player.previous : null,
          icon: const Icon(Icons.skip_previous_rounded),
        ),
        if (skips != null)
          SkipButton(
            forward: false,
            seconds: skips.back,
            onPressed: player.skipBack,
            size: 28,
          ),
        PlayPauseButton(player: player, view: view, size: 56, filled: true),
        if (skips != null)
          SkipButton(
            forward: true,
            seconds: skips.forward,
            onPressed: player.skipForward,
            size: 28,
          ),
        IconButton(
          tooltip: m.player.next,
          onPressed: view.canNext ? player.next : null,
          icon: const Icon(Icons.skip_next_rounded),
        ),
      ],
    );
  }
}

/// The video alone, filling the app: what a picture-in-picture window
/// shows.
class PipVideo extends StatelessWidget {
  final PlayerController player;
  final VideoOutput? output;
  final SubtitleController? subtitles;

  const PipVideo({
    super.key,
    required this.player,
    this.output,
    this.subtitles,
  });

  @override
  Widget build(BuildContext context) => YouTubePlacePriority(
    priority: YouTubePlacePriority.pictureInPicture,
    child: VideoPicture(
      key: const ValueKey('pip-video'),
      player: player,
      output: output,
      subtitles: subtitles,
      subtitleSize: 11,
    ),
  );
}

/// The video closed from the corner player, by its queue key: it stays out
/// of the corner until another video plays.
final ValueNotifier<String?> youTubeCornerDismissed = ValueNotifier(null);

/// A YouTube video playing while neither Now Playing nor the side panel
/// shows it, in a small player in the corner, as on the web: YouTube's
/// player is never played unseen. Closing it pauses the video.
///
/// With [libraryVideos], the user's own videos go in the corner too, for a
/// window where they play on a page of their own and would otherwise play
/// on unseen once the user leaves it.
class YouTubeCornerPlayer extends StatelessWidget {
  final PlayerController player;
  final VideoOutput? output;
  final bool libraryVideos;

  const YouTubeCornerPlayer({
    super.key,
    required this.player,
    this.output,
    this.libraryVideos = false,
  });

  /// Whether there is a video for the corner, not closed from here: a
  /// YouTube one whose player has been made, or with [libraryVideos], one of
  /// the user's playing here.
  static bool wanted(
    PlayerController player,
    VideoOutput output, {
    bool libraryVideos = false,
  }) {
    final view = output.value;
    final current = player.current;
    if (current == null || youTubeCornerDismissed.value == current.key) {
      return false;
    }
    if (isYouTubeItem(current)) {
      return view is YouTubeVideoView && view.engine.bridge != null;
    }
    return libraryVideos &&
        isVideoItem(current) &&
        view != null &&
        identical(player.engine, player.localEngine);
  }

  @override
  Widget build(BuildContext context) {
    final out = output ?? VideoOutput.instance;
    return ValueListenableBuilder<VideoView?>(
      valueListenable: out,
      builder: (context, view, _) => ListenableBuilder(
        listenable: Listenable.merge([
          player,
          youTubeCornerDismissed,
          // Its player is made by a play the queue may not hear of.
          if (view is YouTubeVideoView) view.engine,
        ]),
        builder: (context, _) => _build(context, out),
      ),
    );
  }

  Widget _build(BuildContext context, VideoOutput out) {
    if (!wanted(player, out, libraryVideos: libraryVideos)) {
      return const SizedBox.shrink();
    }
    final width = math.min(320.0, MediaQuery.sizeOf(context).width * 0.6);
    return Material(
      key: const ValueKey('youtube-corner'),
      elevation: 6,
      color: Colors.black,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: width,
        height: width / kVideoAspect,
        child: Stack(
          fit: StackFit.expand,
          children: [
            VideoPicture(player: player, output: out),
            PositionedDirectional(
              top: 2,
              end: 2,
              child: IconButton(
                key: const ValueKey('youtube-corner-close'),
                tooltip: m.youtube.closePlayer,
                visualDensity: VisualDensity.compact,
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black54,
                  foregroundColor: Colors.white,
                ),
                onPressed: () {
                  youTubeCornerDismissed.value = player.current?.key;
                  player.pause();
                },
                icon: const Icon(Icons.close_rounded, size: 18),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The app, or the video alone while the app is shrunk into a
/// picture-in-picture window.
class PipLayout extends StatelessWidget {
  final Widget child;
  final PictureInPicture? pip;
  final VideoOutput? output;
  final SubtitleController? subtitles;

  const PipLayout({
    super.key,
    required this.child,
    this.pip,
    this.output,
    this.subtitles,
  });

  @override
  Widget build(BuildContext context) {
    final window = pip ?? PictureInPicture.maybeInstance;
    if (window == null) return child;
    return ListenableBuilder(
      listenable: window,
      child: child,
      builder: (context, child) => Stack(
        fit: StackFit.expand,
        children: [
          // Kept, so the app is as it was once the window opens out again.
          Offstage(offstage: window.active, child: child),
          if (window.active)
            PipVideo(
              player: window.player,
              output: output,
              subtitles: subtitles,
            ),
        ],
      ),
    );
  }
}
