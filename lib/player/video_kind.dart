import 'dart:async';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/video.dart';
import 'package:jukebox_core/services/api_client.dart';
import 'package:jukebox_core/services/cache_store.dart';
import 'package:jukebox_core/services/diagnostic_log.dart';

import 'package:jukebox/player/listening_reporter.dart';
import 'package:jukebox/player/playable.dart';
import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/playback_settings.dart';
import 'package:jukebox/player/player_controller.dart';

/// Where a video streams from, with the headers that sign it in.
typedef VideoStream = StreamSource Function(int videoId);

StreamSource serverVideoStream(int videoId) {
  final api = ApiClient.instance;
  return (
    uri: api.buildUri('/video/$videoId/stream'),
    headers: api.authHeaders,
  );
}

/// "S1 E2" for an episode numbered both ways, "E2" or "S1" for one numbered
/// one way; null otherwise.
String? episodeCode(Video video) {
  final s = video.season;
  final e = video.episode;
  if (s != null && e != null) return m.videos.seasonEpisode(s, e);
  if (e != null) return m.videos.episodeShort(e);
  if (s != null) return m.videos.seasonShort(s);
  return null;
}

/// What goes under a video's title: its show and episode, or its year.
String? videoByline(Video video) {
  final series = video.series;
  if (series != null) {
    return [series, ?episodeCode(video)].join(' · ');
  }
  return video.year?.toString();
}

/// The title a video shows under: an episode's own title when it has one.
String videoTitle(Video video) {
  final episode = video.episodeTitle?.trim();
  if (video.series != null && episode != null && episode.isNotEmpty) {
    return episode;
  }
  return video.displayTitle;
}

/// A video as the player has it: one file, streamed and signed by the
/// video's id, its cover the video's poster.
class VideoPlayable extends Playable {
  VideoPlayable(this.video)
    : super(
        kind: PlayableKind.video,
        id: '${video.id}',
        title: videoTitle(video),
        subtitle: videoByline(video),
        cover: video.thumbnail,
        duration: (video.duration ?? 0) > 0
            ? Duration(seconds: video.duration!)
            : null,
        files: [
          PlayableFile(
            ref: '${video.id}',
            duration: (video.duration ?? 0) > 0
                ? Duration(seconds: video.duration!)
                : null,
          ),
        ],
      );

  final Video video;

  static String keyOf(int videoId) =>
      Playable.keyOf(PlayableKind.video, '$videoId');

  @override
  Map<String, dynamic> toJson() => {...super.toJson(), 'video': video.toJson()};
}

/// The video [item] is, if it is one.
Video? videoOf(Playable? item) => item is VideoPlayable ? item.video : null;

/// Whether [item] plays as a video: one of the user's, one heard through
/// someone's shared playlist, or a YouTube video.
bool isVideoItem(Playable? item) =>
    item?.kind == PlayableKind.video || item?.kind == PlayableKind.youtube;

/// How far the skip buttons jump in a video, as the web's arrow keys do.
const kVideoSkips = SkipIntervals(back: 10, forward: 10);

/// How the player plays videos: from the server's stream, starting where
/// the user left off on any device; skips of ten seconds; played as
/// recorded, as on the web; where the user is saved as the web player
/// saves it.
class VideoKind extends PlayableKindSupport {
  VideoKind({VideoStream stream = serverVideoStream, this.startFrom})
    : _stream = stream;

  final VideoStream _stream;

  /// Asked where a video opened afresh starts.
  VideoStartResolver? startFrom;

  @override
  PlaybackReporter? reporter;

  @override
  PlayableKind get kind => PlayableKind.video;

  @override
  StreamSource locate(Playable item, int file) {
    final id = int.tryParse(item.files[file].ref);
    if (id == null) throw ArgumentError('${item.key} is no video');
    return _stream(id);
  }

  @override
  SkipIntervals? skips(SkipSettings settings) => kVideoSkips;

  @override
  bool get adjustableSpeed => false;

  @override
  StartAt? get startAt {
    final resolve = startFrom;
    if (resolve == null) return null;
    return (item, saved) async {
      // A video watched through someone's shared playlist keeps no place of
      // the viewer's own.
      final video = videoOf(item);
      return video == null ? saved : resolve(video, saved);
    };
  }

  @override
  Playable? decode(Map<String, dynamic> json) {
    final saved = json['video'];
    if (saved is! Map<String, dynamic>) return null;
    final video = Video.fromJson(saved);
    return video.id > 0 ? VideoPlayable(video) : null;
  }
}

/// The player's calls for videos, so video views hand it videos as they have
/// them.
extension PlayerVideos on PlayerController {
  Video? get currentVideo => videoOf(current);

  bool isCurrentVideo(int videoId) =>
      current?.key == VideoPlayable.keyOf(videoId);

  Future<void> playVideo(Video video) =>
      isCurrentVideo(video.id) ? play() : playItem(VideoPlayable(video));

  Future<void> playVideos(List<Video> videos, {int index = 0}) =>
      playAll([for (final v in videos) VideoPlayable(v)], index: index);
}

/// A place in a video as this device last knew it.
class VideoPlace {
  /// In seconds; null once watched to the end.
  final int? position;

  /// When it was noted, in unix seconds.
  final int at;

  const VideoPlace({required this.position, required this.at});
}

/// The last place this device saved in each video, per account, kept on
/// disk so a video opened while the server can't be asked picks up where
/// it was left here.
class VideoPositionLog {
  VideoPositionLog({required this.cache, this.name = 'video_positions'});

  final CacheStore cache;

  /// What the log is kept under, one per kind of video, since their ids
  /// overlap.
  final String name;

  static const _limit = 200;

  String get _key => '$name:${playerAccountKey() ?? ''}';

  Map<String, dynamic> get _entries => cache.getObject(_key) ?? const {};

  VideoPlace? operator [](int videoId) {
    final entry = _entries['$videoId'];
    if (entry is! Map) return null;
    final at = entry['at'];
    if (at is! int) return null;
    final position = entry['s'];
    return VideoPlace(position: position is int ? position : null, at: at);
  }

  void record(int videoId, int? position, int at) {
    final entries = Map<String, dynamic>.of(_entries)..remove('$videoId');
    entries['$videoId'] = {'s': position, 'at': at};
    while (entries.length > _limit) {
      entries.remove(entries.keys.first);
    }
    cache.set(_key, entries);
  }
}

/// The position the server keeps for a save at [seconds] into a video of
/// [duration] seconds: none once it counts as watched.
int? keptVideoPosition(int seconds, int? duration) {
  if (seconds <= 0) return null;
  if (duration != null &&
      duration > 0 &&
      seconds >= duration * kVideoWatchedAt) {
    return null;
  }
  return seconds;
}

/// Where a video starts: where the server says the user left off on any
/// device, or the top for one not started or watched to the end. When the
/// server can't say in time, the newer of what this device saved and what
/// the list last said.
class VideoStartResolver {
  VideoStartResolver({
    required Future<Video> Function(int videoId) fetch,
    required this.log,
    Video? Function(int videoId)? cached,
    this.timeout = const Duration(seconds: 4),
  }) : _fetch = fetch,
       _cached = cached ?? ((_) => null);

  final Future<Video> Function(int videoId) _fetch;
  final VideoPositionLog log;
  final Video? Function(int videoId) _cached;
  final Duration timeout;

  Future<Duration> call(Video video, Duration saved) async {
    try {
      final fresh = await _fetch(video.id).timeout(timeout);
      return Duration(seconds: fresh.position ?? 0);
    } catch (e) {
      DiagnosticLog.instance.info(
        'player',
        'Start of video ${video.id} from this device: $e',
      );
    }
    final logged = log[video.id];
    final listed = _cached(video.id) ?? video;
    final listedAt = listed.watchedAt ?? 0;
    final seconds = logged != null && logged.at >= listedAt
        ? logged.position
        : listed.position;
    return Duration(seconds: seconds ?? 0);
  }
}

/// Saves where the viewer is in videos as the web player does: every
/// [interval] while one plays, and whenever it pauses, ends, or the app
/// goes to the background or ends. One played to its end saves its whole
/// length, which the server counts as watched.
class VideoProgressReporter implements PlaybackReporter {
  VideoProgressReporter({
    required PlayerController player,
    required Future<int?> Function(int videoId, int seconds) save,
    required VideoPositionLog log,
    this.interval = const Duration(seconds: 15),
    this.onSaved,
    DateTime Function()? now,
    PeriodicTimerFactory? every,
  }) : _player = player,
       _save = save,
       _log = log,
       _now = now ?? DateTime.now,
       _every = every ?? Timer.periodic;

  final PlayerController _player;
  final Future<int?> Function(int videoId, int seconds) _save;
  final VideoPositionLog _log;
  final DateTime Function() _now;
  final PeriodicTimerFactory _every;
  final Duration interval;

  /// A save made, with the position it leaves the video at (null for
  /// watched), for the lists to show.
  final void Function(int videoId, int? position)? onSaved;

  Timer? _ticker;
  Playable? _active;
  Future<void> _tail = Future.value();

  @override
  void onEvent(PlayerEvent event) {
    switch (event.kind) {
      case PlayerEventKind.started:
        _active = event.item;
        _ticker?.cancel();
        _ticker = _every(interval, (_) => _tick());
      case PlayerEventKind.paused:
        if (_active?.key == event.item.key) _stop();
        _send(event.item, event.position);
      case PlayerEventKind.seeked:
        break;
      case PlayerEventKind.completed:
        _stop();
        _send(event.item, event.position);
    }
  }

  void _stop() {
    _active = null;
    _ticker?.cancel();
    _ticker = null;
  }

  bool get _playingActive {
    final item = _active;
    return item != null &&
        _player.isPlaying &&
        !_player.isLoading &&
        _player.current?.key == item.key;
  }

  void _tick() {
    if (!_playingActive) return;
    _send(_active!, _player.position.value);
  }

  /// The app went to the background: a video playing saves its place, in
  /// case the system ends the process without warning.
  void onAppBackground() => _tick();

  @override
  void onAppExit() {
    final item = _active;
    if (item == null) return;
    _stop();
    if (_player.current?.key != item.key) return;
    _send(item, _player.position.value);
  }

  void _send(Playable item, Duration at) {
    final video = videoOf(item);
    if (video == null) return;
    final seconds = at.isNegative ? 0 : at.inSeconds;
    final now = _now().millisecondsSinceEpoch ~/ 1000;
    final kept = keptVideoPosition(seconds, video.duration);
    _log.record(video.id, kept, now);
    onSaved?.call(video.id, kept);
    final sent = _tail.then((_) => _save(video.id, seconds));
    _tail = sent.then<void>(
      (_) {},
      onError: (Object e) {
        DiagnosticLog.instance.warning(
          'player',
          'Place in video ${video.id} not saved: $e',
        );
      },
    );
  }

  void dispose() => _stop();
}
