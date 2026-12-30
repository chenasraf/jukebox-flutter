import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:jukebox_core/models/video.dart';
import 'package:jukebox_core/services/diagnostic_log.dart';

/// One line (or a few) of a subtitle file, shown from [start] to [end].
class SubtitleCue {
  final Duration start;
  final Duration end;
  final String text;

  const SubtitleCue(this.start, this.end, this.text);

  bool covers(Duration at) => at >= start && at < end;
}

final _timing = RegExp(
  r'^\s*((?:\d+:)?\d{1,2}:\d{2}[.,]\d{1,3})\s+-->\s+((?:\d+:)?\d{1,2}:\d{2}[.,]\d{1,3})',
);
final _tag = RegExp(r'<[^>]*>');

Duration? _time(String text) {
  final parts = text.replaceAll(',', '.').split(':');
  if (parts.length < 2 || parts.length > 3) return null;
  final hours = parts.length == 3 ? int.tryParse(parts[0]) : 0;
  final minutes = int.tryParse(parts[parts.length - 2]);
  final secs = parts.last.split('.');
  final seconds = int.tryParse(secs[0]);
  final ms = secs.length > 1
      ? int.tryParse(secs[1].padRight(3, '0').substring(0, 3))
      : 0;
  if (hours == null || minutes == null || seconds == null || ms == null) {
    return null;
  }
  return Duration(
    hours: hours,
    minutes: minutes,
    seconds: seconds,
    milliseconds: ms,
  );
}

String _unescape(String text) => text
    .replaceAll('&lt;', '<')
    .replaceAll('&gt;', '>')
    .replaceAll('&nbsp;', ' ')
    .replaceAll('&amp;', '&');

/// The cues of a WebVTT file, in order of their start, their styling tags
/// left out. Blocks it can't read are skipped rather than failing the file.
List<SubtitleCue> parseWebVtt(String source) {
  final lines = source
      .replaceAll('\r\n', '\n')
      .replaceAll('\r', '\n')
      .split('\n');
  final cues = <SubtitleCue>[];
  var i = 0;
  while (i < lines.length) {
    final match = _timing.firstMatch(lines[i]);
    if (match == null) {
      i++;
      continue;
    }
    final start = _time(match.group(1)!);
    final end = _time(match.group(2)!);
    i++;
    final text = <String>[];
    while (i < lines.length && lines[i].trim().isNotEmpty) {
      if (_timing.hasMatch(lines[i])) break;
      text.add(_unescape(lines[i].replaceAll(_tag, '')).trim());
      i++;
    }
    final body = text.where((t) => t.isNotEmpty).join('\n');
    if (start != null && end != null && end > start && body.isNotEmpty) {
      cues.add(SubtitleCue(start, end, body));
    }
  }
  cues.sort((a, b) => a.start.compareTo(b.start));
  return cues;
}

/// What shows at [at] among [cues]: every cue covering it, one under the
/// other.
String? subtitleTextAt(List<SubtitleCue> cues, Duration at) {
  final shown = [
    for (final c in cues)
      if (c.covers(at)) c.text,
  ];
  return shown.isEmpty ? null : shown.join('\n');
}

/// Reads one video's subtitle files from the server.
abstract class SubtitleSource {
  Future<List<VideoSubtitle>> list(int videoId);

  /// The WebVTT of track [index] of [list]'s answer.
  Future<String> text(int videoId, int index);
}

/// The subtitles of the video playing: the tracks beside it, which of them
/// shows (none until the viewer picks one, as on the web), and its cues.
class SubtitleController extends ChangeNotifier {
  SubtitleController({required this.source});

  static SubtitleController? _instance;

  /// The app's, once installed.
  static SubtitleController? get maybeInstance => _instance;
  static void install(SubtitleController controller) => _instance = controller;

  final SubtitleSource source;

  /// Keeps to the video [player] has current, from now on.
  void follow(Listenable player, int? Function() currentVideo) {
    void sync() => unawaited(showVideo(currentVideo()));
    player.addListener(sync);
    sync();
  }

  int? _videoId;
  List<VideoSubtitle> _tracks = const [];
  int? _selected;
  List<SubtitleCue> _cues = const [];
  bool _loading = false;

  /// Bumped by every change of video or track, so an answer about an
  /// earlier one is dropped.
  int _round = 0;

  int? get videoId => _videoId;
  List<VideoSubtitle> get tracks => _tracks;

  /// The track showing, by its place in [tracks]; null for none.
  int? get selected => _selected;
  List<SubtitleCue> get cues => _cues;
  bool get loading => _loading;

  /// Moves on to video [id], or to none; its tracks are read, none showing.
  Future<void> showVideo(int? id) async {
    if (id == _videoId) return;
    final round = ++_round;
    _videoId = id;
    _tracks = const [];
    _selected = null;
    _cues = const [];
    _loading = false;
    notifyListeners();
    if (id == null) return;
    try {
      final tracks = await source.list(id);
      if (round != _round) return;
      _tracks = tracks;
      notifyListeners();
    } catch (e) {
      DiagnosticLog.instance.info('video', 'Subtitles of $id not read: $e');
    }
  }

  /// Shows track [index] of [tracks], or none when null.
  Future<void> select(int? index) async {
    final id = _videoId;
    if (index == _selected) return;
    final round = ++_round;
    if (id == null || index == null || index < 0 || index >= _tracks.length) {
      _selected = null;
      _cues = const [];
      _loading = false;
      notifyListeners();
      return;
    }
    _selected = index;
    _cues = const [];
    _loading = true;
    notifyListeners();
    try {
      final text = await source.text(id, index);
      if (round != _round) return;
      _cues = parseWebVtt(text);
    } catch (e) {
      if (round != _round) return;
      DiagnosticLog.instance.info('video', 'Subtitle $index not read: $e');
      _selected = null;
    }
    _loading = false;
    notifyListeners();
  }

  String? textAt(Duration at) => subtitleTextAt(_cues, at);
}
