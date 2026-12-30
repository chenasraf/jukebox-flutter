/// Where a track's lyrics came from: an `.lrc` file beside it, or its tags.
enum LyricsSource { file, embedded }

/// One line of lyrics, with when it starts when the lyrics are timed.
class LyricsLine {
  final Duration? time;
  final String text;

  const LyricsLine({this.time, required this.text});

  factory LyricsLine.fromJson(Map<String, dynamic> json) {
    final ms = json['time'];
    return LyricsLine(
      time: ms is num ? Duration(milliseconds: ms.toInt()) : null,
      text: (json['text'] as String?) ?? '',
    );
  }
}

/// A track's lyrics as `GET /music/tracks/{id}/lyrics` answers them.
class TrackLyrics {
  final LyricsSource source;

  /// Whether every line carries the time it starts at.
  final bool synced;
  final List<LyricsLine> lines;

  const TrackLyrics({
    this.source = LyricsSource.embedded,
    required this.synced,
    required this.lines,
  });

  factory TrackLyrics.fromJson(Map<String, dynamic> json) {
    final lines = [
      for (final l in (json['lines'] as List?) ?? const [])
        LyricsLine.fromJson((l as Map).cast<String, dynamic>()),
    ];
    final synced =
        json['synced'] == true &&
        lines.isNotEmpty &&
        lines.every((l) => l.time != null);
    if (synced) {
      // [lineAt] searches by time, so the lines have to be in time order.
      _sortStable(lines, (a, b) => a.time!.compareTo(b.time!));
    }
    return TrackLyrics(
      source: json['source'] == 'file'
          ? LyricsSource.file
          : LyricsSource.embedded,
      synced: synced,
      lines: lines,
    );
  }

  /// The line being sung at [position]: the last one starting at or before
  /// it. Null before the first line starts, and for lyrics without times.
  int? lineAt(Duration position) {
    if (!synced || lines.isEmpty) return null;
    var low = 0;
    var high = lines.length - 1;
    int? found;
    while (low <= high) {
      final mid = (low + high) >> 1;
      if (lines[mid].time! <= position) {
        found = mid;
        low = mid + 1;
      } else {
        high = mid - 1;
      }
    }
    return found;
  }
}

/// An insertion sort: unlike [List.sort] it is stable, so lines sharing a
/// time keep the server's order. Lyrics arrive sorted, so it is one pass.
void _sortStable<T>(List<T> list, int Function(T a, T b) compare) {
  for (var i = 1; i < list.length; i++) {
    final item = list[i];
    var j = i - 1;
    while (j >= 0 && compare(list[j], item) > 0) {
      list[j + 1] = list[j];
      j--;
    }
    list[j + 1] = item;
  }
}
