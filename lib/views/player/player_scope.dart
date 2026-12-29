import 'package:material_ui/material_ui.dart';

import 'package:jukebox/player/player_controller.dart';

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

/// How an episode stands with the player, for marking it in a list.
enum EpisodePlayState { playing, paused }

EpisodePlayState? episodePlayState(BuildContext context, int episodeId) {
  final player = PlayerScope.maybeOf(context);
  if (player == null || player.current?.id != episodeId) return null;
  return player.isPlaying || player.isLoading
      ? EpisodePlayState.playing
      : EpisodePlayState.paused;
}
