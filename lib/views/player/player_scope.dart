import 'package:jukebox_core/models/podcast.dart';
import 'package:material_ui/material_ui.dart';

import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/podcast_kind.dart';

/// Hands the app's player to the widgets under it. Optional by design: a view
/// built without one (a test, a host with no playback) simply offers no
/// playback.
class PlayerScope extends InheritedNotifier<PlayerController> {
  const PlayerScope({
    super.key,
    required PlayerController player,
    required super.child,
  }) : super(notifier: player);

  /// The player, rebuilding [context] when its state changes.
  static PlayerController? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PlayerScope>()?.notifier;

  /// The player without depending on it, for callbacks.
  static PlayerController? read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<PlayerScope>()?.notifier;
}

/// Builds with [episode] as far as the player has it: while it is the
/// player's episode, its position follows the playing, so the bar and the
/// time left move along with it.
class LiveEpisode extends StatelessWidget {
  final PodcastEpisode episode;
  final Widget Function(BuildContext context, PodcastEpisode episode) builder;

  const LiveEpisode({super.key, required this.episode, required this.builder});

  @override
  Widget build(BuildContext context) {
    final player = PlayerScope.maybeOf(context);
    if (player == null || !player.isCurrentEpisode(episode.id)) {
      return builder(context, episode);
    }
    return ValueListenableBuilder<Duration>(
      valueListenable: player.position,
      builder: (context, at, _) {
        final seconds = at.inSeconds;
        return builder(
          context,
          seconds > 0
              ? episode.copyWith(position: seconds, played: false)
              : episode,
        );
      },
    );
  }
}

/// How an item stands with the player, for marking it in a list.
enum EpisodePlayState { playing, paused }

/// How the item with [itemKey] (a [Playable.key]) stands with the player.
EpisodePlayState? playState(BuildContext context, String itemKey) {
  final player = PlayerScope.maybeOf(context);
  if (player == null || player.current?.key != itemKey) return null;
  return player.isPlaying || player.isLoading
      ? EpisodePlayState.playing
      : EpisodePlayState.paused;
}

EpisodePlayState? episodePlayState(BuildContext context, int episodeId) =>
    playState(context, EpisodePlayable.keyOf(episodeId));
