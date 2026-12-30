import 'dart:async';

import 'package:flutter/widgets.dart';

import 'package:jukebox_core/models/youtube.dart';
import 'package:jukebox_core/services/diagnostic_log.dart';
import 'package:jukebox_core/utils/platform_info.dart';

import 'package:jukebox/downloads/stream_links.dart';
import 'package:jukebox/player/listening_reporter.dart';
import 'package:jukebox/player/playable.dart';
import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/playback_settings.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/video_kind.dart';

/// Overrides [youTubePlaysInApp] in tests, which run on any host.
@visibleForTesting
bool? debugYouTubePlaysInApp;

/// Whether YouTube videos play inside the app here, in YouTube's embedded
/// player: on Android, iOS and macOS, which have a system web view. Windows
/// and Linux open them in the browser instead.
bool get youTubePlaysInApp =>
    debugYouTubePlaysInApp ??
    (!PlatformInfo.isWatch &&
        (PlatformInfo.isAndroid || PlatformInfo.isIOS || PlatformInfo.isMacOS));

/// A YouTube video as the player has it: one "file", YouTube's id for it,
/// which the embedded player plays. One from someone else's shared playlist
/// keeps no place of the viewer's own, as on the web.
class YouTubePlayable extends Playable {
  YouTubePlayable(this.video, {this.shared = false})
    : super(
        kind: PlayableKind.youtube,
        id: '${video.id}',
        title: video.displayTitle,
        subtitle: video.channelName,
        cover: video.thumbnail,
        duration: (video.duration ?? 0) > 0
            ? Duration(seconds: video.duration!)
            : null,
        files: [PlayableFile(ref: video.videoId)],
      );

  final YouTubeVideo video;
  final bool shared;

  static String keyOf(int id) => Playable.keyOf(PlayableKind.youtube, '$id');

  @override
  Map<String, dynamic> toJson() => {
    ...super.toJson(),
    'youtube': video.toJson(),
    if (shared) 'shared': true,
  };
}

/// The YouTube video [item] is, if it is one.
YouTubeVideo? youTubeOf(Playable? item) =>
    item is YouTubePlayable ? item.video : null;

bool isYouTubeItem(Playable? item) => item?.kind == PlayableKind.youtube;

/// YouTube's id for the video [item] plays, read off the item.
String? youTubeIdOf(Playable? item) {
  if (item == null || !isYouTubeItem(item) || item.files.isEmpty) return null;
  final ref = item.files.first.ref;
  return ref.isEmpty ? null : ref;
}

/// How the player plays YouTube videos: in YouTube's own player, starting
/// where the viewer left off on any device, never downloaded or cast, at the
/// speed YouTube plays them, with where the viewer is saved as the web
/// saves it.
class YouTubeKind extends PlayableKindSupport {
  YouTubeKind({this.startFrom});

  /// Asked where a video opened afresh starts.
  YouTubeStartResolver? startFrom;

  @override
  PlaybackReporter? reporter;

  @override
  PlayableKind get kind => PlayableKind.youtube;

  /// The watch page: the embedded player goes by the item itself, and
  /// nothing streams from here.
  @override
  StreamSource locate(Playable item, int file) => (
    uri: Uri.https('www.youtube.com', '/watch', {'v': item.files[file].ref}),
    headers: const <String, String>{},
  );

  @override
  Future<SignedLink> sign(Playable item, int file) =>
      Future.error(UnsupportedError('YouTube videos have no stream link'));

  @override
  SkipIntervals? skips(SkipSettings settings) => kVideoSkips;

  @override
  bool get adjustableSpeed => false;

  @override
  StartAt? get startAt {
    final resolve = startFrom;
    if (resolve == null) return null;
    return (item, saved) async {
      final video = youTubeOf(item);
      if (video == null || (item as YouTubePlayable).shared) return saved;
      return resolve(video, saved);
    };
  }

  @override
  Playable? decode(Map<String, dynamic> json) {
    final saved = json['youtube'];
    if (saved is! Map<String, dynamic>) return null;
    final video = YouTubeVideo.fromJson(saved);
    if (video.id <= 0 || video.videoId.isEmpty) return null;
    return YouTubePlayable(video, shared: json['shared'] == true);
  }
}

/// The player's calls for YouTube videos, so the YouTube views hand it
/// videos as they have them.
extension PlayerYouTube on PlayerController {
  YouTubeVideo? get currentYouTube => youTubeOf(current);

  bool isCurrentYouTube(int id) => current?.key == YouTubePlayable.keyOf(id);

  Future<void> playYouTube(YouTubeVideo video) =>
      isCurrentYouTube(video.id) ? play() : playItem(YouTubePlayable(video));

  Future<void> playYouTubes(List<YouTubeVideo> videos, {int index = 0}) =>
      playAll([for (final v in videos) YouTubePlayable(v)], index: index);
}

/// Pauses a YouTube video as the app leaves the screen, unless it carries on
/// in a picture-in-picture window: YouTube's embedded player doesn't play
/// in the background.
class YouTubeBackgroundPause with WidgetsBindingObserver {
  YouTubeBackgroundPause({
    required this.player,
    required this.inPip,
    bool observe = true,
  }) {
    if (observe) WidgetsBinding.instance.addObserver(this);
  }

  final PlayerController player;

  /// Whether the app shows in a picture-in-picture window now.
  final bool Function() inPip;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // A picture-in-picture window keeps the app inactive, not hidden.
    if (state != AppLifecycleState.hidden &&
        state != AppLifecycleState.paused) {
      return;
    }
    if (!isYouTubeItem(player.current) || !player.isPlaying || inPip()) return;
    unawaited(player.pause());
  }

  void dispose() => WidgetsBinding.instance.removeObserver(this);
}

/// The position the server keeps for a save at [seconds] into a video of
/// [duration] seconds: none at the top, or once it counts as watched.
int? keptYouTubePosition(int seconds, int? duration) {
  if (seconds <= 0) return null;
  if (duration != null &&
      duration > 0 &&
      seconds >= duration * kYouTubeWatchedAt) {
    return null;
  }
  return seconds;
}

/// Where a YouTube video starts: where the server says the viewer left off
/// on any device, or the top. When the server can't say in time, the newer
/// of what this device saved and what the list last said.
class YouTubeStartResolver {
  YouTubeStartResolver({
    required Future<YouTubeVideo> Function(int id) fetch,
    required this.log,
    YouTubeVideo? Function(int id)? cached,
    this.timeout = const Duration(seconds: 4),
  }) : _fetch = fetch,
       _cached = cached ?? ((_) => null);

  final Future<YouTubeVideo> Function(int id) _fetch;
  final VideoPositionLog log;
  final YouTubeVideo? Function(int id) _cached;
  final Duration timeout;

  Future<Duration> call(YouTubeVideo video, Duration saved) async {
    try {
      final fresh = await _fetch(video.id).timeout(timeout);
      return Duration(seconds: fresh.position ?? 0);
    } catch (e) {
      DiagnosticLog.instance.info(
        'player',
        'Start of YouTube video ${video.id} from this device: $e',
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

/// Saves where the viewer is in YouTube videos as the web does: every
/// [interval] while one plays, and whenever it pauses, ends, or the app
/// goes to the background or ends, with the length YouTube's player gives.
///
/// The viewer can pause or play in YouTube's own controls, which the player
/// doesn't hear of as events, so it follows the player's state as well.
class YouTubeProgressReporter implements PlaybackReporter {
  YouTubeProgressReporter({
    required PlayerController player,
    required Future<int?> Function(int id, int seconds, int? duration) save,
    required VideoPositionLog log,
    this.interval = const Duration(seconds: 15),
    DateTime Function()? now,
    PeriodicTimerFactory? every,
  }) : _player = player,
       _save = save,
       _log = log,
       _now = now ?? DateTime.now,
       _every = every ?? Timer.periodic {
    _player.addListener(_onPlayer);
  }

  final PlayerController _player;
  final Future<int?> Function(int id, int seconds, int? duration) _save;
  final VideoPositionLog _log;
  final DateTime Function() _now;
  final PeriodicTimerFactory _every;
  final Duration interval;

  Timer? _ticker;
  Playable? _active;
  (String, int)? _lastSent;
  Future<void> _tail = Future.value();

  bool get _playingYouTube =>
      isYouTubeItem(_player.current) && _player.isPlaying && !_player.isLoading;

  void _onPlayer() {
    final current = _player.current;
    if (_playingYouTube) {
      if (_active?.key != current!.key || _ticker == null) _start(current);
      return;
    }
    final active = _active;
    if (active == null || _player.isLoading) return;
    // Paused in YouTube's own controls, or stopped some other way.
    _stop();
    if (current?.key == active.key) _send(active, _player.position.value);
  }

  void _start(Playable item) {
    _active = item;
    _ticker?.cancel();
    _ticker = _every(interval, (_) => _tick());
  }

  @override
  void onEvent(PlayerEvent event) {
    switch (event.kind) {
      case PlayerEventKind.started:
        _start(event.item);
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

  void _tick() {
    final item = _active;
    if (item == null || !_playingYouTube || _player.current?.key != item.key) {
      return;
    }
    _send(item, _player.position.value);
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
    final video = youTubeOf(item);
    if (video == null || (item as YouTubePlayable).shared) return;
    final seconds = at.isNegative ? 0 : at.inSeconds;
    // A pause heard both as an event and from the player's state saves once.
    if (_lastSent == (item.key, seconds)) return;
    _lastSent = (item.key, seconds);
    final length = _player.current?.key == item.key
        ? _player.duration?.inSeconds
        : null;
    final duration = (length ?? 0) > 0 ? length : video.duration;
    final now = _now().millisecondsSinceEpoch ~/ 1000;
    _log.record(video.id, keptYouTubePosition(seconds, duration), now);
    final sent = _tail.then((_) => _save(video.id, seconds, duration));
    _tail = sent.then<void>(
      (_) {},
      onError: (Object e) {
        DiagnosticLog.instance.warning(
          'player',
          'Place in YouTube video ${video.id} not saved: $e',
        );
      },
    );
  }

  void dispose() {
    _stop();
    _player.removeListener(_onPlayer);
  }
}
