import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/widgets.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/podcast.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/services/diagnostic_log.dart';
import 'package:jukebox_core/sync/sync_manager.dart';
import 'package:jukebox_core/sync/sync_op.dart';
import 'package:jukebox_core/utils/platform_info.dart';

import 'package:jukebox/downloads/download_manager.dart';
import 'package:jukebox/player/audio_engine.dart';
import 'package:jukebox/player/listening_report.dart';
import 'package:jukebox/player/listening_reporter.dart';
import 'package:jukebox/player/listening_sync.dart';
import 'package:jukebox/player/playback_settings.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/start_position.dart';
import 'package:jukebox/services/podcast_service.dart';

/// Carries the player to the system: the lock screen and media notification,
/// headset and Bluetooth buttons, Control Center and the Now Playing widget on
/// Apple platforms, MPRIS on Linux and the media overlay on Windows.
class JukeboxAudioHandler extends BaseAudioHandler with SeekHandler {
  JukeboxAudioHandler(this.player) {
    player.addListener(_publish);
    _publish();
  }

  final PlayerController player;
  int? _publishedId;
  List<int> _publishedQueue = const [];

  static MediaItem mediaItemFor(PodcastEpisode episode, Duration? duration) {
    final kept = DownloadManager.maybeInstance?.coverFile(episode.image);
    final art = kept == null ? coverUrlOnServer(episode.image) : null;
    return MediaItem(
      id: '${episode.id}',
      title: episode.title ?? m.podcasts.untitledEpisode,
      album: episode.podcastTitle,
      artist: episode.podcastTitle,
      duration: duration,
      artUri: kept?.uri ?? (art == null ? null : Uri.tryParse(art)),
      artHeaders: art == null
          ? null
          : AuthService.instance.credentials?.basicAuthHeaders,
    );
  }

  void _publish() {
    final episode = player.current;
    final ids = [for (final e in player.queue) e.id];
    if (!_sameIds(ids, _publishedQueue)) {
      _publishedQueue = ids;
      queue.add([for (final e in player.queue) mediaItemFor(e, null)]);
    }
    if (episode == null) {
      if (_publishedId != null) mediaItem.add(null);
      _publishedId = null;
    } else {
      final item = mediaItemFor(episode, player.duration);
      if (_publishedId != episode.id ||
          mediaItem.value?.duration != item.duration) {
        mediaItem.add(item);
      }
      _publishedId = episode.id;
    }
    playbackState.add(stateFor(player));
  }

  static bool _sameIds(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  /// The playback state the system shows for [player].
  static PlaybackState stateFor(PlayerController player) {
    final playing = player.isPlaying;
    return PlaybackState(
      controls: [
        MediaControl.skipToPrevious,
        MediaControl.rewind,
        if (playing) MediaControl.pause else MediaControl.play,
        MediaControl.fastForward,
        MediaControl.skipToNext,
      ],
      androidCompactActionIndices: const [1, 2, 3],
      systemActions: const {
        MediaAction.seek,
        MediaAction.seekForward,
        MediaAction.seekBackward,
        MediaAction.setSpeed,
      },
      processingState: player.current == null
          ? AudioProcessingState.idle
          : player.failed
          ? AudioProcessingState.error
          : switch (player.status) {
              EngineStatus.idle => AudioProcessingState.ready,
              EngineStatus.loading => AudioProcessingState.loading,
              EngineStatus.buffering => AudioProcessingState.buffering,
              EngineStatus.ready => AudioProcessingState.ready,
              EngineStatus.completed => AudioProcessingState.completed,
            },
      playing: playing,
      updatePosition: player.position.value,
      bufferedPosition: player.buffered.value,
      speed: player.speed,
      queueIndex: player.current == null ? null : player.currentIndex,
    );
  }

  @override
  Future<void> play() => player.play();

  @override
  Future<void> pause() => player.pause();

  @override
  Future<void> seek(Duration position) => player.seek(position);

  @override
  Future<void> rewind() => player.skipBack();

  @override
  Future<void> fastForward() => player.skipForward();

  @override
  Future<void> skipToNext() => player.next();

  @override
  Future<void> skipToPrevious() => player.previous();

  @override
  Future<void> skipToQueueItem(int index) => player.jumpTo(index);

  @override
  Future<void> setSpeed(double speed) => player.setSpeed(speed);

  @override
  Future<void> stop() async {
    await player.pause();
    await super.stop();
  }

  @override
  Future<void> onTaskRemoved() async {
    // Swiping the app away while paused leaves nothing to come back to; while
    // playing, the episode carries on.
    if (!player.isPlaying) await stop();
  }
}

/// Builds the player, putting back what this account left queued, and hands
/// it to the system in the background. Once per process, on every host but
/// the watch, after the account's caches have loaded.
PlayerController initPlayback({Future<void> Function()? beforeFirstPlay}) {
  if (PlatformInfo.isWindows || PlatformInfo.isLinux) {
    JustAudioMediaKit.ensureInitialized();
  }
  final player =
      PlayerController(
          engine: JustAudioEngine(),
          cache: playerCache,
          locate: preferDownloaded(
            (id) => DownloadManager.maybeInstance?.localFile(id),
          ),
        )
        ..beforeFirstPlay = beforeFirstPlay
        ..restore();
  PlayerController.install(player);
  _reportListening(player);
  if (AuthService.instance.isLoggedIn) unawaited(player.refreshSettings());
  unawaited(_connectSystem(player));
  return player;
}

/// Starts episodes where the listener left them on any device, and keeps the
/// server — and phone apps through gpodder — told where they are.
void _reportListening(PlayerController player) {
  final podcasts = PodcastService.instance;
  final log = ListeningLog(cache: playerCache);
  final sender = ListeningSender();
  player.startAt = StartPositionResolver(
    log: log,
    hasUnsent: sender.hasUnsent,
  ).call;
  final reporter = ListeningReporter(
    player: player,
    sender: sender,
    log: log,
    device: () => listeningDeviceId(playerCache),
    guidOf: (e) =>
        e.guid ??
        podcasts.cachedEpisode(e)?.guid ??
        DownloadManager.maybeInstance?.entry(e.id)?.episode.guid,
    onRecorded: (episode, report) {
      final position = report.action == ListeningAction.complete
          ? (report.total ?? report.position)
          : report.position;
      final played = report.action == ListeningAction.complete;
      podcasts.recordListening(
        episode,
        position: position,
        played: played,
        at: report.timestamp,
      );
      DownloadManager.maybeInstance?.recordListening(
        episode,
        position: position,
        played: played,
        at: report.timestamp,
      );
    },
    onDelivered: (report) => _reachedServer(podcasts, player, report),
  );
  SyncManager.instance.onApplied.listen((applied) {
    final op = applied.op;
    if (op.entity != listeningEntity || op.op != SyncOpKind.event) return;
    final action = op.body['action'];
    if (action != ListeningAction.pause.name &&
        action != ListeningAction.complete.name) {
      return;
    }
    final id = op.entityId;
    if (id == null) return;
    podcasts.listeningReachedServer(
      id,
      subscriptionId: _subscriptionOf(player, id),
    );
  });
  _ExitWatch(reporter);
}

void _reachedServer(
  PodcastService podcasts,
  PlayerController player,
  ListeningReport report,
) => podcasts.listeningReachedServer(
  report.episodeId,
  subscriptionId: _subscriptionOf(player, report.episodeId),
);

int? _subscriptionOf(PlayerController player, int episodeId) {
  for (final e in player.queue) {
    if (e.id == episodeId) return e.subscriptionId;
  }
  return null;
}

/// Notes an episode still playing as paused when the process ends, so the
/// next device to open it starts there rather than at the last progress.
class _ExitWatch with WidgetsBindingObserver {
  _ExitWatch(this._reporter) {
    WidgetsBinding.instance.addObserver(this);
  }

  final ListeningReporter _reporter;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.detached) _reporter.onAppExit();
  }
}

Future<void> _connectSystem(PlayerController player) async {
  try {
    final session = await AudioSession.instance;
    // Spoken audio: the playback category on iOS keeps it going with the
    // screen locked, and other apps' speech pauses it rather than mixing in.
    await session.configure(const AudioSessionConfiguration.speech());
  } catch (e) {
    DiagnosticLog.instance.warning('player', 'Audio session not set: $e');
  }
  try {
    await AudioService.init(
      builder: () => JukeboxAudioHandler(player),
      config: AudioServiceConfig(
        androidNotificationChannelId: 'dev.casraf.jukebox.playback',
        androidNotificationChannelName: m.player.notificationChannel,
        androidNotificationIcon: 'drawable/ic_stat_notification',
        // Kept in the foreground while paused: Android 12 and later refuse to
        // bring a service back to the foreground from the background, which
        // is where a headset's play button finds it.
        androidStopForegroundOnPause: false,
        rewindInterval: Duration(seconds: player.skipIntervals.back),
        fastForwardInterval: Duration(seconds: player.skipIntervals.forward),
      ),
    );
  } catch (e) {
    // The app plays on without system controls rather than not starting.
    DiagnosticLog.instance.warning('player', 'System controls not set: $e');
  }
}
