import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';

import 'package:jukebox/player/audiobook_kind.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/player_view_model.dart';
import 'package:jukebox/player/podcast_kind.dart';
import 'package:jukebox/player/track_kind.dart';
import 'package:jukebox/player/video_kind.dart';
import 'package:jukebox/services/lyrics_service.dart';
import 'package:jukebox/views/player/cover_colors.dart';
import 'package:jukebox/views/player/lyrics_view.dart';
import 'package:jukebox_core/models/podcast.dart';
import 'package:jukebox_core/utils/platform_info.dart';
import 'package:jukebox/views/audiobooks/bookmark_widgets.dart';
import 'package:jukebox/views/player/cast_button.dart';
import 'package:jukebox/views/player/chapter_list.dart';
import 'package:jukebox/views/player/player_controls.dart';
import 'package:jukebox/views/player/playing_info.dart';
import 'package:jukebox/views/player/queue_list.dart';
import 'package:jukebox/views/player/video_area.dart';
import 'package:jukebox/views/player/volume_control.dart';
import 'package:jukebox/views/podcasts/episode_details_sheet.dart';
import 'package:jukebox/views/podcasts/podcast_widgets.dart';
import 'package:jukebox/views/radio/radio_widgets.dart';
import 'package:jukebox/views/videos/video_page.dart';

/// Which side panel tab is showing, and how wide the panel is, shared by
/// every screen with a player bar so the panel stays as the user left it.
class PlayerPanelState {
  PlayerPanelState._();

  static final ValueNotifier<PlayerPanelTab?> open = ValueNotifier(null);
  static final ValueNotifier<double> width = ValueNotifier(360);

  static const double minWidth = 280;
  static const double maxWidth = 560;

  static void toggle(PlayerPanelTab tab) =>
      open.value = open.value == tab ? null : tab;
}

enum PlayerPanelTab { queue, chapters, bookmarks, lyrics, info }

/// Height of the player bar.
const double kPlayerBarHeight = 84;

/// The wide-window player, a full-width bar along the foot of the window:
/// what's playing at the start, the transport and seek bar in the middle,
/// speed, sleep timer and the Queue and Info panel at the end.
class PlayerBar extends StatelessWidget {
  const PlayerBar({super.key});

  @override
  Widget build(BuildContext context) {
    return PlayerViewBuilder(
      builder: (context, player, view) => CoverTheme(
        coverUrl: view.coverUrl,
        child: Builder(
          builder: (context) {
            final cs = Theme.of(context).colorScheme;
            return Material(
              color: cs.surfaceContainer,
              child: SafeArea(
                top: false,
                child: SizedBox(
                  height: kPlayerBarHeight,
                  child: Column(
                    children: [
                      const Divider(height: 1),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsetsDirectional.symmetric(
                            horizontal: 12,
                          ),
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final side = (constraints.maxWidth * 0.28).clamp(
                                180.0,
                                340.0,
                              );
                              return Row(
                                children: [
                                  SizedBox(
                                    width: side,
                                    child: _NowPlayingSummary(view: view),
                                  ),
                                  Expanded(
                                    child: _Centre(player: player, view: view),
                                  ),
                                  SizedBox(
                                    width: side,
                                    child: _Extras(player: player, view: view),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _NowPlayingSummary extends StatelessWidget {
  final PlayerViewModel view;

  const _NowPlayingSummary({required this.view});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => VideoPages.enabled && isVideoItem(view.item)
          ? VideoPages.open(context)
          : PlayerPanelState.toggle(PlayerPanelTab.info),
      child: Row(
        children: [
          SizedBox(
            width: 56,
            child: PodcastCover.ofKind(
              view.item?.kind,
              url: view.coverUrl,
              radius: 8,
              iconSize: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  view.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall,
                ),
                Text(
                  view.failed ? view.failedMessage : view.subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: view.failed
                        ? theme.colorScheme.error
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Centre extends StatelessWidget {
  final PlayerController player;
  final PlayerViewModel view;

  const _Centre({required this.player, required this.view});

  @override
  Widget build(BuildContext context) {
    final skips = view.skips;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            height: 44,
            child: FittedBox(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ShuffleButton(player: player, view: view),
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
                      size: 24,
                    ),
                  PlayPauseButton(
                    player: player,
                    view: view,
                    size: 40,
                    filled: true,
                  ),
                  if (skips != null)
                    SkipButton(
                      forward: true,
                      seconds: skips.forward,
                      onPressed: player.skipForward,
                      size: 24,
                    ),
                  IconButton(
                    tooltip: m.player.next,
                    onPressed: view.canNext ? player.next : null,
                    icon: const Icon(Icons.skip_next_rounded),
                  ),
                  RepeatButton(player: player, view: view),
                ],
              ),
            ),
          ),
          SizedBox(
            height: 24,
            child: PlayerSeekBar(player: player, inline: true),
          ),
        ],
      ),
    );
  }
}

class _Extras extends StatelessWidget {
  final PlayerController player;
  final PlayerViewModel view;

  const _Extras({required this.player, required this.view});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<PlayerPanelTab?>(
      valueListenable: PlayerPanelState.open,
      builder: (context, open, _) => Align(
        alignment: AlignmentDirectional.centerEnd,
        child: FittedBox(
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CastButton(),
              if (view.speedAdjustable) SpeedButton(player: player, view: view),
              if (isVideoItem(view.item)) const SubtitlesButton(),
              PlayerViewBuilder(
                followPosition: view.sleepActive,
                builder: (context, player, live) =>
                    SleepTimerButton(player: player, view: live),
              ),
              BookmarkButton(player: player),
              SavePlayingStation(player: player),
              IconButton(
                tooltip: m.player.queue,
                isSelected: open == PlayerPanelTab.queue,
                onPressed: () => PlayerPanelState.toggle(PlayerPanelTab.queue),
                icon: const Icon(Icons.queue_music_rounded),
              ),
              if (player.chapters.isNotEmpty)
                IconButton(
                  tooltip: m.audiobooks.chapters,
                  isSelected: open == PlayerPanelTab.chapters,
                  onPressed: () =>
                      PlayerPanelState.toggle(PlayerPanelTab.chapters),
                  icon: const Icon(Icons.format_list_numbered_rounded),
                ),
              if (player.currentBookId != null)
                IconButton(
                  tooltip: m.audiobooks.bookmarks,
                  isSelected: open == PlayerPanelTab.bookmarks,
                  onPressed: () =>
                      PlayerPanelState.toggle(PlayerPanelTab.bookmarks),
                  icon: const Icon(Icons.bookmarks_outlined),
                ),
              if (player.currentTrack != null)
                IconButton(
                  tooltip: m.player.lyrics,
                  isSelected: open == PlayerPanelTab.lyrics,
                  onPressed: () =>
                      PlayerPanelState.toggle(PlayerPanelTab.lyrics),
                  icon: const Icon(Icons.lyrics_outlined),
                ),
              IconButton(
                tooltip: m.player.info,
                isSelected: open == PlayerPanelTab.info,
                onPressed: () => PlayerPanelState.toggle(PlayerPanelTab.info),
                icon: const Icon(Icons.info_outline_rounded),
              ),
              // Phones and tablets have volume keys of their own.
              if (PlatformInfo.isDesktop) VolumeControl(player: player),
            ],
          ),
        ),
      ),
    );
  }
}

/// The Queue and Info panel beside the content on a wide window, resized by
/// dragging its edge.
class PlayerSidePanel extends StatelessWidget {
  final PlayerController player;
  final PlayerPanelTab tab;

  /// Where a track's lyrics come from.
  final LyricsService? lyrics;

  const PlayerSidePanel({
    super.key,
    required this.player,
    required this.tab,
    this.lyrics,
  });

  @override
  Widget build(BuildContext context) {
    final episode = player.currentEpisode;
    return CoverTheme(
      coverUrl: player.current?.cover,
      child: Builder(builder: (context) => _panel(context, episode)),
    );
  }

  Widget _panel(BuildContext context, PodcastEpisode? episode) {
    final theme = Theme.of(context);
    final chaptered = player.chapters.isNotEmpty;
    final book = player.currentBookId != null;
    final track = player.currentTrack != null;
    // Left open on chapters, bookmarks or lyrics when an item without any
    // comes on.
    final tab =
        (this.tab == PlayerPanelTab.chapters && !chaptered) ||
            (this.tab == PlayerPanelTab.bookmarks && !book) ||
            (this.tab == PlayerPanelTab.lyrics && !track)
        ? PlayerPanelTab.queue
        : this.tab;
    return ValueListenableBuilder<double>(
      valueListenable: PlayerPanelState.width,
      builder: (context, width, _) => SizedBox(
        width: width,
        child: Row(
          children: [
            MouseRegion(
              cursor: SystemMouseCursors.resizeLeftRight,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragUpdate: (d) {
                  // The panel sits at the end, so dragging its edge towards
                  // the start widens it, whichever way the text runs.
                  final rtl = Directionality.of(context) == TextDirection.rtl;
                  final delta = rtl ? d.delta.dx : -d.delta.dx;
                  PlayerPanelState.width.value = (width + delta).clamp(
                    PlayerPanelState.minWidth,
                    PlayerPanelState.maxWidth,
                  );
                },
                child: Semantics(
                  label: m.player.resizePanel,
                  child: const SizedBox(
                    width: 8,
                    child: VerticalDivider(width: 1, thickness: 1),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Material(
                color: theme.colorScheme.surfaceContainerLow,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // A wide window has no Now Playing: the video plays at
                    // the head of the panel, unless its own page shows it.
                    if (isVideoItem(player.current))
                      ValueListenableBuilder<bool>(
                        valueListenable: VideoPages.showing,
                        builder: (context, onPage, _) => onPage
                            ? const SizedBox.shrink()
                            : Padding(
                                padding: const EdgeInsetsDirectional.fromSTEB(
                                  8,
                                  8,
                                  8,
                                  4,
                                ),
                                child: LayoutBuilder(
                                  builder: (context, box) => VideoArea(
                                    player: player,
                                    width: box.maxWidth,
                                    radius: 12,
                                  ),
                                ),
                              ),
                      ),
                    Padding(
                      padding: const EdgeInsetsDirectional.fromSTEB(8, 4, 4, 0),
                      child: Row(
                        children: [
                          Expanded(
                            child: SegmentedButton<PlayerPanelTab>(
                              showSelectedIcon: false,
                              segments: [
                                ButtonSegment(
                                  value: PlayerPanelTab.queue,
                                  label: Text(m.player.queue),
                                ),
                                if (chaptered)
                                  ButtonSegment(
                                    value: PlayerPanelTab.chapters,
                                    label: Text(m.audiobooks.chapters),
                                  ),
                                if (book)
                                  ButtonSegment(
                                    value: PlayerPanelTab.bookmarks,
                                    label: Text(m.audiobooks.bookmarks),
                                  ),
                                if (track)
                                  ButtonSegment(
                                    value: PlayerPanelTab.lyrics,
                                    label: Text(m.player.lyrics),
                                  ),
                                ButtonSegment(
                                  value: PlayerPanelTab.info,
                                  label: Text(m.player.info),
                                ),
                              ],
                              selected: {tab},
                              onSelectionChanged: (s) =>
                                  PlayerPanelState.open.value = s.first,
                            ),
                          ),
                          IconButton(
                            tooltip: m.player.close,
                            onPressed: () => PlayerPanelState.open.value = null,
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: switch (tab) {
                        PlayerPanelTab.queue => QueueList(player: player),
                        PlayerPanelTab.chapters => ChapterList(player: player),
                        PlayerPanelTab.bookmarks => BookmarkList(
                          player: player,
                        ),
                        PlayerPanelTab.lyrics => LyricsView(
                          player: player,
                          service: lyrics,
                        ),
                        PlayerPanelTab.info =>
                          episode == null
                              ? SingleChildScrollView(
                                  child: PlayingInfo(player: player),
                                )
                              : EpisodeDetails(
                                  key: ValueKey(episode.id),
                                  episode: episode,
                                  showPlaybackButtons: false,
                                ),
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
