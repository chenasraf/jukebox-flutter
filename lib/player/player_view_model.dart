import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/podcast.dart';

import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/playback_settings.dart';
import 'package:jukebox/player/sleep_timer.dart';

/// `m:ss`, or `h:mm:ss` from an hour up.
String formatClock(Duration d) {
  final total = d.isNegative ? 0 : d.inSeconds;
  final h = total ~/ 3600;
  final m = (total % 3600) ~/ 60;
  final s = total % 60;
  String two(int n) => n.toString().padLeft(2, '0');
  return h > 0 ? '$h:${two(m)}:${two(s)}' : '$m:${two(s)}';
}

/// `1.5×`, without a trailing zero.
String formatSpeed(double speed) {
  final text = speed == speed.roundToDouble()
      ? speed.toStringAsFixed(0)
      : speed.toString();
  return '$text×';
}

/// What the mini player, the player bar and Now Playing show, worked out
/// from the player's state and where in the episode it is.
class PlayerViewModel {
  final PodcastEpisode? episode;
  final String title;
  final String subtitle;
  final String? coverUrl;
  final bool playing;
  final bool loading;
  final bool failed;
  final Duration position;
  final Duration? duration;
  final bool canPrevious;
  final bool canNext;
  final double speed;
  final SkipIntervals skips;
  final SleepMode sleepMode;
  final Duration? sleepRemaining;

  const PlayerViewModel._({
    required this.episode,
    required this.title,
    required this.subtitle,
    required this.coverUrl,
    required this.playing,
    required this.loading,
    required this.failed,
    required this.position,
    required this.duration,
    required this.canPrevious,
    required this.canNext,
    required this.speed,
    required this.skips,
    required this.sleepMode,
    required this.sleepRemaining,
  });

  factory PlayerViewModel.from({
    required PodcastEpisode? episode,
    required bool playing,
    required bool loading,
    required bool failed,
    required Duration position,
    required Duration? duration,
    required bool hasPrevious,
    required bool hasNext,
    required double speed,
    required SkipIntervals skips,
    SleepMode sleepMode = SleepMode.off,
    Duration? sleepRemaining,
  }) {
    final known = duration != null && duration > Duration.zero
        ? duration
        : null;
    var at = position.isNegative ? Duration.zero : position;
    if (known != null && at > known) at = known;
    return PlayerViewModel._(
      episode: episode,
      title: episode == null
          ? ''
          : (episode.title?.trim().isNotEmpty ?? false)
          ? episode.title!.trim()
          : m.podcasts.untitledEpisode,
      subtitle: episode?.podcastTitle ?? '',
      coverUrl: episode?.image,
      playing: playing && !failed,
      loading: loading && !failed,
      failed: failed,
      position: at,
      duration: known,
      // A restart of the episode is always on offer once it has begun.
      canPrevious: episode != null && (hasPrevious || at > Duration.zero),
      canNext: hasNext,
      speed: speed,
      skips: skips,
      sleepMode: sleepMode,
      sleepRemaining: sleepMode == SleepMode.timed ? sleepRemaining : null,
    );
  }

  /// The view of [player] at [position].
  factory PlayerViewModel.of(PlayerController player, Duration position) =>
      PlayerViewModel.from(
        episode: player.current,
        playing: player.isPlaying,
        loading: player.isLoading,
        failed: player.failed,
        position: position,
        duration: player.duration,
        hasPrevious: player.hasPrevious,
        hasNext: player.hasNext,
        speed: player.speed,
        skips: player.skipIntervals,
        sleepMode: player.sleepTimer.mode,
        sleepRemaining: player.sleepTimer.remaining,
      );

  bool get hasEpisode => episode != null;

  /// How far through, from 0 to 1, or null while the length is unknown.
  double? get progress {
    final total = duration;
    if (total == null) return null;
    return (position.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0);
  }

  String get elapsedLabel => formatClock(position);

  /// Time left, as `-m:ss`, or empty while the length is unknown.
  String get remainingLabel {
    final total = duration;
    if (total == null) return '';
    return '-${formatClock(total - position)}';
  }

  String get speedLabel => formatSpeed(speed);

  bool get sleepActive => sleepMode != SleepMode.off;

  /// What the sleep button says while a timer runs: the minutes left, or that
  /// it stops at the end of the episode.
  String? get sleepLabel => switch (sleepMode) {
    SleepMode.off => null,
    SleepMode.endOfEpisode => m.player.sleepEndOfEpisodeShort,
    SleepMode.timed => formatClock(sleepRemaining ?? Duration.zero),
  };
}
