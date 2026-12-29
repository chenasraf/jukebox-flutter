import 'package:flutter_test/flutter_test.dart';

import 'package:jukebox/player/playback_settings.dart';
import 'package:jukebox/player/player_view_model.dart';
import 'package:jukebox/player/podcast_kind.dart';
import 'package:jukebox/player/sleep_timer.dart';
import 'package:jukebox_core/models/podcast.dart';

const _episode = PodcastEpisode(
  id: 7,
  title: 'The Long One',
  podcastTitle: 'A Show',
  image: 'https://cloud.example/cover.png',
  duration: 5400,
);

PlayerViewModel view({
  PodcastEpisode? episode = _episode,
  bool playing = false,
  bool loading = false,
  bool failed = false,
  Duration position = Duration.zero,
  Duration? duration = const Duration(minutes: 90),
  bool hasPrevious = false,
  bool hasNext = false,
  double speed = 1,
  SleepMode sleepMode = SleepMode.off,
  Duration? sleepRemaining,
}) => PlayerViewModel.from(
  item: episode == null ? null : EpisodePlayable(episode),
  playing: playing,
  loading: loading,
  failed: failed,
  position: position,
  duration: duration,
  hasPrevious: hasPrevious,
  hasNext: hasNext,
  speed: speed,
  skips: const SkipIntervals(back: 10, forward: 45),
  sleepMode: sleepMode,
  sleepRemaining: sleepRemaining,
);

void main() {
  test('formatClock reads minutes, and hours from an hour up', () {
    expect(formatClock(Duration.zero), '0:00');
    expect(formatClock(const Duration(seconds: 65)), '1:05');
    expect(
      formatClock(const Duration(hours: 1, minutes: 2, seconds: 3)),
      '1:02:03',
    );
    expect(formatClock(const Duration(seconds: -4)), '0:00');
  });

  test('formatSpeed drops a trailing zero', () {
    expect(formatSpeed(1), '1×');
    expect(formatSpeed(1.5), '1.5×');
    expect(formatSpeed(0.75), '0.75×');
  });

  test('shows the episode and its podcast', () {
    final v = view();
    expect(v.hasItem, isTrue);
    expect(v.title, 'The Long One');
    expect(v.subtitle, 'A Show');
    expect(v.coverUrl, 'https://cloud.example/cover.png');
  });

  test('an untitled episode reads as one', () {
    final v = view(episode: const PodcastEpisode(id: 1, title: '  '));
    expect(v.title, 'Untitled episode');
    expect(v.subtitle, '');
  });

  test('nothing queued is an empty view', () {
    final v = view(episode: null);
    expect(v.hasItem, isFalse);
    expect(v.title, '');
    expect(v.canPrevious, isFalse);
  });

  test('progress, elapsed and remaining follow the position', () {
    final v = view(position: const Duration(minutes: 30));
    expect(v.progress, closeTo(1 / 3, 1e-9));
    expect(v.elapsedLabel, '30:00');
    expect(v.remainingLabel, '-1:00:00');
  });

  test('an unknown length leaves progress and time left blank', () {
    final v = view(duration: null, position: const Duration(seconds: 42));
    expect(v.progress, isNull);
    expect(v.elapsedLabel, '0:42');
    expect(v.remainingLabel, '');
  });

  test('a position past the end is held at the end', () {
    final v = view(position: const Duration(hours: 3));
    expect(v.progress, 1);
    expect(v.position, const Duration(minutes: 90));
  });

  test('a failure is neither playing nor loading', () {
    final v = view(playing: true, loading: true, failed: true);
    expect(v.failed, isTrue);
    expect(v.playing, isFalse);
    expect(v.loading, isFalse);
  });

  test('previous restarts a begun episode even first in the queue', () {
    expect(view().canPrevious, isFalse);
    expect(view(position: const Duration(seconds: 5)).canPrevious, isTrue);
    expect(view(hasPrevious: true).canPrevious, isTrue);
    expect(view(hasNext: true).canNext, isTrue);
  });

  test('carries the skip intervals and speed', () {
    final v = view(speed: 1.25);
    expect(v.skips.back, 10);
    expect(v.skips.forward, 45);
    expect(v.speedLabel, '1.25×');
  });

  test('the sleep label shows the time left or the episode end', () {
    expect(view().sleepLabel, isNull);
    expect(view().sleepActive, isFalse);
    final timed = view(
      sleepMode: SleepMode.timed,
      sleepRemaining: const Duration(minutes: 12, seconds: 5),
    );
    expect(timed.sleepActive, isTrue);
    expect(timed.sleepLabel, '12:05');
    expect(view(sleepMode: SleepMode.endOfEpisode).sleepLabel, 'End');
  });
}
