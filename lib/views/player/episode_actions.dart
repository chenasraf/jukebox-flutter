import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/podcast.dart';

import 'package:jukebox/player/podcast_kind.dart';
import 'package:jukebox/services/podcast_service.dart';
import 'package:jukebox/utils/app_toast.dart';
import 'package:jukebox/views/downloads/download_widgets.dart';
import 'package:jukebox/views/player/player_scope.dart';
import 'package:jukebox/widgets/context_menu.dart';

/// Plays [episode] at once, in place of whatever was queued.
void playEpisode(BuildContext context, PodcastEpisode episode) {
  PlayerScope.read(context)?.playEpisode(episode);
}

void playEpisodeNext(BuildContext context, PodcastEpisode episode) {
  final player = PlayerScope.read(context);
  if (player == null) return;
  player.playEpisodeNext(episode);
  showAppToast(message: m.player.playingNext);
}

void addEpisodeToQueue(BuildContext context, PodcastEpisode episode) {
  final player = PlayerScope.read(context);
  if (player == null) return;
  final queued = player.isEpisodeQueued(episode.id);
  player.queueEpisode(episode);
  showAppToast(
    message: queued ? m.player.alreadyQueued : m.player.addedToQueue,
  );
}

/// Mark as played or unplayed, and Mark as played up to here, for [episode],
/// as the web offers them.
List<ContextMenuAction> episodePlayedActions(
  PodcastEpisode episode, {
  PodcastService? service,
}) {
  final podcasts = service ?? PodcastService.instance;
  return [
    if (!episode.played)
      ContextMenuAction(
        icon: Icons.check_rounded,
        label: m.podcasts.markPlayed,
        onSelected: () => podcasts.markPlayed(episode, played: true),
      ),
    ContextMenuAction(
      icon: Icons.done_all_rounded,
      label: m.podcasts.markPlayedUpToHere,
      onSelected: () =>
          podcasts.markPlayed(episode, played: true, upToHere: true),
    ),
    // Also offered partway through, as the way to start an episode over and
    // take it out of Continue listening.
    if (episode.played || (episode.position ?? 0) > 0)
      ContextMenuAction(
        icon: Icons.undo_rounded,
        label: m.podcasts.markUnplayed,
        onSelected: () => podcasts.markPlayed(episode, played: false),
      ),
  ];
}

/// The playback entries of an episode's menu, then downloading it, followed
/// by [more] and the played marks. Without a player here only the download
/// entry, [more] and the played marks.
List<ContextMenuAction> episodeMenuActions(
  BuildContext context,
  PodcastEpisode episode, {
  List<ContextMenuAction> more = const [],
  PodcastService? service,
}) {
  final download = downloadMenuAction(context, episode);
  final played = episodePlayedActions(episode, service: service);
  if (PlayerScope.read(context) == null) {
    return [?download, ...more, ...played];
  }
  return [
    ContextMenuAction(
      icon: Icons.play_arrow_rounded,
      label: m.player.play,
      onSelected: () => playEpisode(context, episode),
    ),
    ContextMenuAction(
      icon: Icons.playlist_play_rounded,
      label: m.player.playNext,
      onSelected: () => playEpisodeNext(context, episode),
    ),
    ContextMenuAction(
      icon: Icons.playlist_add_rounded,
      label: m.player.addToQueue,
      onSelected: () => addEpisodeToQueue(context, episode),
    ),
    ?download,
    ...more,
    ...played,
  ];
}

/// Play, Play next and Add to queue as a row of buttons, for the episode's
/// details.
class EpisodePlaybackButtons extends StatelessWidget {
  final PodcastEpisode episode;

  /// Run after a button has done its work, such as closing the sheet the
  /// buttons sit in.
  final VoidCallback? onDone;

  const EpisodePlaybackButtons({super.key, required this.episode, this.onDone});

  @override
  Widget build(BuildContext context) {
    final player = PlayerScope.maybeOf(context);
    if (player == null) return const SizedBox.shrink();
    final isCurrent = player.isCurrentEpisode(episode.id);
    void run(void Function(BuildContext, PodcastEpisode) action) {
      action(context, episode);
      onDone?.call();
    }

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        FilledButton.icon(
          onPressed: isCurrent && player.isPlaying
              ? null
              : () {
                  if (!isCurrent) return run(playEpisode);
                  player.play();
                  onDone?.call();
                },
          icon: const Icon(Icons.play_arrow_rounded),
          label: Text(isCurrent ? m.player.resume : m.player.play),
        ),
        if (!isCurrent) ...[
          OutlinedButton.icon(
            onPressed: () => run(playEpisodeNext),
            icon: const Icon(Icons.playlist_play_rounded),
            label: Text(m.player.playNext),
          ),
          OutlinedButton.icon(
            onPressed: () => run(addEpisodeToQueue),
            icon: const Icon(Icons.playlist_add_rounded),
            label: Text(m.player.addToQueue),
          ),
        ],
      ],
    );
  }
}
