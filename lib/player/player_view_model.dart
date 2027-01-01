import 'package:jukebox_core/i18n.dart';

import 'package:jukebox/player/playable.dart';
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
/// from the player's state and where in the item it is.
class PlayerViewModel {
  final Playable? item;
  final String title;
  final String subtitle;
  final String? coverUrl;
  final bool playing;
  final bool loading;
  final bool failed;

  /// Whether it failed because the live item is gone for good.
  final bool gone;

  /// Into the whole item.
  final Duration position;
  final Duration? duration;

  /// The chapter playing, for an item with chapters, with where in it.
  final PlayableChapter? chapter;
  final Duration? chapterPosition;
  final Duration? chapterDuration;
  final bool canPrevious;
  final bool canNext;
  final double speed;

  /// Whether the speed is the listener's to pick, for the item playing.
  final bool speedAdjustable;

  /// Whether the item is a live broadcast, which shows that it is live in
  /// place of a seek bar and times.
  final bool live;

  /// How far the skip buttons jump, or null when the item has none.
  final SkipIntervals? skips;
  final bool shuffle;
  final bool repeat;
  final SleepMode sleepMode;
  final Duration? sleepRemaining;

  /// Whether the seek bar and its times cover the whole item even when it
  /// has chapters.
  final bool wholeItem;

  const PlayerViewModel._({
    required this.item,
    required this.title,
    required this.subtitle,
    required this.coverUrl,
    required this.playing,
    required this.loading,
    required this.failed,
    required this.gone,
    required this.position,
    required this.duration,
    required this.chapter,
    required this.chapterPosition,
    required this.chapterDuration,
    required this.canPrevious,
    required this.canNext,
    required this.speed,
    required this.speedAdjustable,
    required this.live,
    required this.skips,
    required this.shuffle,
    required this.repeat,
    required this.sleepMode,
    required this.sleepRemaining,
    required this.wholeItem,
  });

  factory PlayerViewModel.from({
    required Playable? item,
    required bool playing,
    required bool loading,
    required bool failed,
    bool gone = false,
    required Duration position,
    required Duration? duration,
    required bool hasPrevious,
    required bool hasNext,
    required double speed,
    required SkipIntervals? skips,
    bool speedAdjustable = true,
    bool live = false,
    String? liveTitle,
    bool shuffle = false,
    bool repeat = false,
    PlayableChapter? chapter,
    Duration? chapterPosition,
    Duration? chapterDuration,
    SleepMode sleepMode = SleepMode.off,
    Duration? sleepRemaining,
    bool wholeItem = false,
  }) {
    final known = duration != null && duration > Duration.zero
        ? duration
        : null;
    var at = position.isNegative ? Duration.zero : position;
    if (known != null && at > known) at = known;
    final chapterTitle = chapter?.title.trim() ?? '';
    final itemTitle = item?.displayTitle ?? '';
    final onAir = liveTitle?.trim() ?? '';
    // A broadcast's song, when it says, beneath the station.
    final byline = live && onAir.isNotEmpty
        ? onAir
        : item?.subtitle?.trim() ?? '';
    return PlayerViewModel._(
      item: item,
      // In an item with chapters the chapter leads, the item and whoever made
      // it going beneath.
      title: chapterTitle.isNotEmpty ? chapterTitle : itemTitle,
      subtitle: chapterTitle.isEmpty
          ? byline
          : [itemTitle, byline].where((s) => s.isNotEmpty).join(' · '),
      coverUrl: item?.cover,
      playing: playing && !failed,
      loading: loading && !failed,
      failed: failed,
      gone: failed && gone,
      position: at,
      duration: known,
      chapter: chapter,
      chapterPosition: chapter == null ? null : chapterPosition,
      chapterDuration: chapter == null ? null : chapterDuration,
      // A restart of the item is always on offer once it has begun, except
      // for a broadcast, which has no start to go back to.
      canPrevious:
          item != null && (hasPrevious || (!live && at > Duration.zero)),
      canNext: hasNext,
      speed: speed,
      speedAdjustable: speedAdjustable,
      live: live,
      skips: skips,
      shuffle: shuffle,
      repeat: repeat,
      sleepMode: sleepMode,
      sleepRemaining: sleepMode == SleepMode.timed ? sleepRemaining : null,
      wholeItem: wholeItem,
    );
  }

  /// The view of [player] at [position].
  factory PlayerViewModel.of(PlayerController player, Duration position) {
    final line = player.timeline;
    final chapterIndex = line?.chapterAt(position);
    final chapterStart = chapterIndex == null
        ? null
        : line!.chapterStart(chapterIndex);
    final chapterEnd = chapterIndex == null
        ? null
        : line!.chapterEnd(chapterIndex);
    return PlayerViewModel.from(
      item: player.current,
      playing: player.isPlaying,
      loading: player.isLoading,
      failed: player.failed,
      gone: player.gone,
      position: position,
      duration: player.duration,
      hasPrevious: player.hasPrevious,
      hasNext: player.canGoNext,
      speed: player.speed,
      skips: player.skipIntervals,
      speedAdjustable: player.speedAdjustable,
      live: player.isLive,
      liveTitle: player.liveTitle,
      shuffle: player.shuffle,
      repeat: player.repeat,
      chapter: chapterIndex == null ? null : player.chapters[chapterIndex],
      chapterPosition: chapterStart == null ? null : position - chapterStart,
      chapterDuration: chapterStart == null || chapterEnd == null
          ? null
          : chapterEnd - chapterStart,
      sleepMode: player.sleepTimer.mode,
      sleepRemaining: player.sleepTimer.remaining,
      wholeItem: player.seekWholeItem,
    );
  }

  bool get hasItem => item != null;

  /// What to say once playing has failed.
  String get failedMessage => gone
      ? m.player.liveGone(item?.displayTitle ?? '')
      : live
      ? m.player.liveFailed
      : m.player.playFailed;

  /// Whether the seek bar covers the chapter playing rather than the whole
  /// item: for an item with chapters, unless set to the whole item.
  bool get coversChapter {
    final length = chapterDuration;
    return !wholeItem &&
        chapterPosition != null &&
        length != null &&
        length > Duration.zero;
  }

  /// Where in the whole item the seek bar begins.
  Duration get barStart =>
      coversChapter ? position - chapterPosition! : Duration.zero;

  /// How long a stretch the seek bar spans, or null while that is unknown.
  Duration? get barLength => coversChapter ? chapterDuration : duration;

  Duration get _barPosition {
    final at = coversChapter ? chapterPosition! : position;
    final length = barLength;
    if (at.isNegative) return Duration.zero;
    return length != null && at > length ? length : at;
  }

  /// How far through the seek bar's stretch, from 0 to 1, or null while its
  /// length is unknown.
  double? get progress {
    final total = barLength;
    if (total == null) return null;
    return (_barPosition.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0);
  }

  /// How far through the whole item, from 0 to 1, or null while the length
  /// is unknown.
  double? get wholeProgress {
    final total = duration;
    if (total == null) return null;
    return (position.inMilliseconds / total.inMilliseconds).clamp(0.0, 1.0);
  }

  /// What is left of the whole item, or null while the length is unknown.
  Duration? get wholeRemaining {
    final total = duration;
    if (total == null) return null;
    final left = total - position;
    return left.isNegative ? Duration.zero : left;
  }

  String get elapsedLabel => formatClock(_barPosition);

  /// Time left in the seek bar's stretch, as `-m:ss`, or empty while its
  /// length is unknown.
  String get remainingLabel {
    final total = barLength;
    if (total == null) return '';
    return '-${formatClock(total - _barPosition)}';
  }

  String get speedLabel => formatSpeed(speed);

  bool get sleepActive => sleepMode != SleepMode.off;

  /// What the sleep button says while a timer runs: the minutes left, or that
  /// it stops at the end of the item or chapter.
  String? get sleepLabel => switch (sleepMode) {
    SleepMode.off => null,
    SleepMode.endOfEpisode ||
    SleepMode.endOfChapter => m.player.sleepEndOfEpisodeShort,
    SleepMode.timed => formatClock(sleepRemaining ?? Duration.zero),
  };
}
