import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/audiobook.dart';

import 'package:jukebox/utils/podcast_format.dart';

/// "X left" for a book in progress, or null when there is nothing to say:
/// not started, or finished.
String? formatBookTimeLeft(Audiobook book) {
  final left = book.remainingMs;
  if (left == null) return null;
  return m.podcasts.timeLeft(formatListeningTime(left ~/ 1000));
}

/// A point or length in a recording as a clock reads it: "4:05", "1:02:09".
String formatClock(int ms) {
  final total = (ms < 0 ? 0 : ms) ~/ 1000;
  final hours = total ~/ 3600;
  final minutes = (total % 3600) ~/ 60;
  final seconds = (total % 60).toString().padLeft(2, '0');
  if (hours == 0) return '$minutes:$seconds';
  return '$hours:${minutes.toString().padLeft(2, '0')}:$seconds';
}

/// "Series #n", or the series alone when the book has no number in it.
String? formatSeries(Audiobook book) {
  final series = book.series;
  if (series == null) return null;
  final index = book.seriesIndex;
  return index == null ? series : m.audiobooks.seriesNumber(series, index);
}

/// A chapter's title, or its number in the book when it has none.
String chapterTitle(AudiobookDetails details, int index) =>
    details.chapters[index].title ?? m.audiobooks.chapterNumber(index + 1);
