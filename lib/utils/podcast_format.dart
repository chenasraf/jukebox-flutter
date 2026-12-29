import 'package:intl/intl.dart';
import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/podcast.dart';

/// A length of time in hours and minutes, rounded to the minute ("1 h 5 min",
/// "45 min").
String formatListeningTime(int seconds) {
  if (seconds < 60) return m.podcasts.durationUnderMinute;
  final totalMinutes = (seconds / 60).round();
  final hours = totalMinutes ~/ 60;
  final minutes = totalMinutes % 60;
  if (hours == 0) return m.podcasts.durationMinutes(minutes);
  if (minutes == 0) return m.podcasts.durationHours(hours);
  return m.podcasts.durationHoursMinutes(hours, minutes);
}

/// "X left" for an episode in progress, or null when there is nothing to say:
/// not started, finished, or of unknown length.
String? formatTimeLeft(PodcastEpisode episode) {
  final left = episode.remainingSeconds;
  if (left == null) return null;
  return m.podcasts.timeLeft(formatListeningTime(left));
}

/// The day an episode came out, with the year only when it isn't this year.
String formatEpisodeDate(DateTime date, {DateTime? now}) {
  final local = date.toLocal();
  final current = now ?? DateTime.now();
  return local.year == current.year
      ? DateFormat.MMMd().format(local)
      : DateFormat.yMMMd().format(local);
}
