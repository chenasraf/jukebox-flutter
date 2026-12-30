import 'dart:async';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/widgets.dart';
import 'package:just_audio_media_kit/just_audio_media_kit.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/video.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/services/diagnostic_log.dart';
import 'package:jukebox_core/sync/sync_manager.dart';
import 'package:jukebox_core/sync/sync_op.dart';
import 'package:jukebox_core/utils/platform_info.dart';

import 'package:jukebox/downloads/download_manager.dart';
import 'package:jukebox/player/audio_engine.dart';
import 'package:jukebox/player/audiobook_kind.dart';
import 'package:jukebox/player/audiobook_progress.dart';
import 'package:jukebox/player/listening_report.dart';
import 'package:jukebox/player/listening_reporter.dart';
import 'package:jukebox/player/listening_sync.dart';
import 'package:jukebox/player/playable.dart';
import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/playback_settings.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/podcast_kind.dart';
import 'package:jukebox/player/radio_kind.dart';
import 'package:jukebox/player/start_position.dart';
import 'package:jukebox/player/picture_in_picture.dart';
import 'package:jukebox/player/subtitles.dart';
import 'package:jukebox/player/track_kind.dart';
import 'package:jukebox/player/video_engine.dart';
import 'package:jukebox/player/video_kind.dart';
import 'package:jukebox/player/youtube_engine.dart';
import 'package:jukebox/player/youtube_kind.dart';
import 'package:jukebox/player/youtube_web_bridge.dart';
import 'package:jukebox/services/audiobook_service.dart';
import 'package:jukebox/services/podcast_service.dart';
import 'package:jukebox/services/radio_service.dart';
import 'package:jukebox/services/video_service.dart';
import 'package:jukebox/services/youtube_service.dart';
import 'package:jukebox/utils/cover_source.dart';

/// Carries the player to the system: the lock screen and media notification,
/// headset and Bluetooth buttons, Control Center and the Now Playing widget on
/// Apple platforms, MPRIS on Linux and the media overlay on Windows.
class JukeboxAudioHandler extends BaseAudioHandler with SeekHandler {
  JukeboxAudioHandler(this.player) {
    player.addListener(_publish);
    _publish();
  }

  final PlayerController player;
  String? _publishedKey;
  String? _publishedChapter;
  String? _publishedLive;
  List<String> _publishedQueue = const [];

  /// What the system shows for [item]; with [chapter] its title leads, the
  /// item's own going beneath. A broadcast's [liveTitle], the song on now,
  /// goes beneath its name.
  static MediaItem mediaItemFor(
    Playable item,
    Duration? duration, {
    PlayableChapter? chapter,
    String? liveTitle,
  }) {
    final kept =
        dataCoverFile(item.cover) ??
        DownloadManager.maybeInstance?.coverFile(item.cover);
    final art = kept == null ? coverUrlOnServer(item.cover) : null;
    final web = art == null || art.startsWith('data:') ? null : art;
    final track = trackOf(item);
    final byline = liveTitle ?? item.subtitle;
    return MediaItem(
      id: item.key,
      title: chapter?.title ?? item.displayTitle,
      album: track != null
          ? track.album
          : chapter == null
          ? item.subtitle
          : item.displayTitle,
      artist: track != null ? track.artist ?? track.albumArtist : byline,
      duration: duration,
      artUri: kept?.uri ?? (web == null ? null : Uri.tryParse(web)),
      artHeaders: web == null ? null : coverHeaders(web),
    );
  }

  void _publish() {
    final current = player.current;
    final keys = [for (final e in player.queue) e.key];
    if (!_sameIds(keys, _publishedQueue)) {
      _publishedQueue = keys;
      queue.add([for (final e in player.queue) mediaItemFor(e, null)]);
    }
    if (current == null) {
      if (_publishedKey != null) mediaItem.add(null);
      _publishedKey = null;
      _publishedChapter = null;
      _publishedLive = null;
    } else {
      final chapter = player.chapter;
      final live = player.isLive;
      final liveTitle = live ? player.liveTitle : null;
      final item = mediaItemFor(
        current,
        live ? null : player.duration,
        chapter: chapter,
        liveTitle: liveTitle,
      );
      if (_publishedKey != current.key ||
          _publishedChapter != chapter?.title ||
          _publishedLive != liveTitle ||
          mediaItem.value?.duration != item.duration) {
        mediaItem.add(item);
      }
      _publishedKey = current.key;
      _publishedChapter = chapter?.title;
      _publishedLive = liveTitle;
    }
    playbackState.add(stateFor(player));
  }

  static bool _sameIds(List<String> a, List<String> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  /// The playback state the system shows for [player].
  static PlaybackState stateFor(PlayerController player) {
    final playing = player.isPlaying;
    final skips = player.skipIntervals != null;
    return PlaybackState(
      controls: [
        MediaControl.skipToPrevious,
        if (skips) MediaControl.rewind,
        if (playing) MediaControl.pause else MediaControl.play,
        if (skips) MediaControl.fastForward,
        MediaControl.skipToNext,
      ],
      androidCompactActionIndices: skips ? const [1, 2, 3] : const [0, 1, 2],
      systemActions: {
        // A broadcast has nowhere to move to.
        if (!player.isLive) MediaAction.seek,
        if (skips) ...const [MediaAction.seekForward, MediaAction.seekBackward],
        if (player.speedAdjustable) MediaAction.setSpeed,
        MediaAction.setShuffleMode,
        MediaAction.setRepeatMode,
      },
      shuffleMode: player.shuffle
          ? AudioServiceShuffleMode.all
          : AudioServiceShuffleMode.none,
      repeatMode: player.repeat
          ? AudioServiceRepeatMode.all
          : AudioServiceRepeatMode.none,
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
  Future<void> setShuffleMode(AudioServiceShuffleMode shuffleMode) async =>
      player.setShuffle(shuffleMode != AudioServiceShuffleMode.none);

  @override
  Future<void> setRepeatMode(AudioServiceRepeatMode repeatMode) async =>
      player.setRepeat(repeatMode != AudioServiceRepeatMode.none);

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
  final podcasts = PodcastKind(
    downloaded: (id) => DownloadManager.maybeInstance?.localFile(id),
  );
  final books = AudiobookKind(
    downloaded: (bookId, fileIndex) =>
        DownloadManager.maybeInstance?.bookFile(bookId, fileIndex),
    speeds: BookSpeeds(cache: playerCache),
  );
  final videos = VideoKind();
  final youTube = YouTubeKind();
  final youTubeEngine = YouTubeEngine(bridge: WebYouTubeBridge.new);
  final player =
      PlayerController(
          engine: RoutingEngine(
            audio: RoutingEngine(
              audio: JustAudioEngine(),
              video: platformVideoEngine(),
            ),
            video: youTubeEngine,
            playsAsVideo: isYouTubeItem,
          ),
          cache: playerCache,
          kinds: PlayableKinds([
            podcasts,
            books,
            TrackKind(),
            RadioKind(),
            videos,
            youTube,
          ]),
        )
        ..beforeFirstPlay = beforeFirstPlay
        ..restore();
  PlayerController.install(player);
  youTubeEngine.onPlayRequest = player.play;
  RadioNowPlaying(player: player, fetch: RadioService.instance.nowPlaying);
  _reportListening(player, podcasts);
  final bookProgress = _saveBookProgress(player, books);
  final videoProgress = _saveVideoProgress(player, videos);
  final youTubeProgress = _saveYouTubeProgress(player, youTube);
  if (PlatformInfo.isMobile) {
    YouTubeBackgroundPause(
      player: player,
      inPip: () => PictureInPicture.maybeInstance?.active ?? false,
    );
  }
  SubtitleController.install(
    SubtitleController(source: VideoSubtitleSource())
      ..follow(player, () => player.currentVideo?.id),
  );
  PictureInPicture.install(
    PictureInPicture(player: player, platform: platformPip()),
  );
  _ExitWatch(
    PlaybackReporting(events: player.events, kinds: player.kinds),
    onBackground: () {
      bookProgress.onAppBackground();
      videoProgress.onAppBackground();
      youTubeProgress.onAppBackground();
    },
  );
  if (AuthService.instance.isLoggedIn) unawaited(player.refreshSettings());
  unawaited(_connectSystem(player));
  return player;
}

/// Starts episodes where the listener left them on any device, and keeps the
/// server — and phone apps through gpodder — told where they are.
void _reportListening(PlayerController player, PodcastKind kind) {
  final podcasts = PodcastService.instance;
  final log = ListeningLog(cache: playerCache);
  final sender = ListeningSender();
  kind.startFrom = StartPositionResolver(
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
  kind.reporter = reporter;
}

/// Starts books where the listener left them on any device, and keeps the
/// server told where they are, which is also how it marks chapters listened.
BookProgressReporter _saveBookProgress(
  PlayerController player,
  AudiobookKind kind,
) {
  final books = AudiobookService.instance;
  final log = BookPositionLog(cache: playerCache);
  final sender = BookProgressSender(
    onStepUnseen: (from, to) => books.markPlayedThrough(
      to.bookId,
      fromFile: from.fileIndex,
      fromMs: from.positionMs,
      toFile: to.fileIndex,
      toMs: to.positionMs,
    ),
  );
  final resolver = BookStartResolver(
    log: log,
    hasUnsent: sender.hasUnsent,
    fetch: books.fetchDetails,
    cached: (id) => books.cachedDetails(id)?.progress,
  );
  kind.startFrom = resolver.call;
  void reread(int bookId) {
    if (!SyncManager.instance.isOnline) return;
    unawaited(
      books
          .fetchDetails(bookId)
          .then<void>(
            (_) {},
            onError: (Object e) {
              DiagnosticLog.instance.info(
                'player',
                'Book $bookId not reread: $e',
              );
            },
          ),
    );
  }

  final reporter = BookProgressReporter(
    player: player,
    sender: sender,
    log: log,
    onDelivered: reread,
  );
  SyncManager.instance.onApplied.listen((applied) {
    final op = applied.op;
    final id = op.entityId;
    if (op.entity == audiobookProgressEntity && id != null) reread(id);
  });
  kind.reporter = reporter;
  return reporter;
}

/// Starts videos where the viewer left them on any device, and keeps the
/// server told where they are, which is also how it marks them watched.
VideoProgressReporter _saveVideoProgress(
  PlayerController player,
  VideoKind kind,
) {
  final service = VideoService.instance;
  final log = VideoPositionLog(cache: playerCache);
  kind.startFrom = VideoStartResolver(
    fetch: service.fetchVideo,
    log: log,
    cached: service.cachedVideo,
  );
  final reporter = VideoProgressReporter(
    player: player,
    save: service.saveProgress,
    log: log,
    onSaved: service.recordProgress,
  );
  kind.reporter = reporter;
  return reporter;
}

/// Starts YouTube videos where the viewer left them on any device, and keeps
/// the server told where they are, which is also how it marks them watched.
YouTubeProgressReporter _saveYouTubeProgress(
  PlayerController player,
  YouTubeKind kind,
) {
  final service = YouTubeService.instance;
  final log = VideoPositionLog(cache: playerCache, name: 'youtube_positions');
  kind.startFrom = YouTubeStartResolver(
    fetch: service.fetchVideo,
    log: log,
    cached: service.cachedVideo,
  );
  final reporter = YouTubeProgressReporter(
    player: player,
    save: (id, seconds, duration) =>
        service.saveProgress(id, seconds, duration: duration),
    log: log,
  );
  kind.reporter = reporter;
  return reporter;
}

/// The subtitles of the server's videos.
class VideoSubtitleSource implements SubtitleSource {
  @override
  Future<List<VideoSubtitle>> list(int videoId) =>
      VideoService.instance.fetchSubtitles(videoId);

  @override
  Future<String> text(int videoId, int index) =>
      VideoService.instance.fetchSubtitleText(videoId, index);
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
  for (final item in player.queue) {
    final episode = episodeOf(item);
    if (episode?.id == episodeId) return episode!.subscriptionId;
  }
  return null;
}

/// Notes an item still playing as paused when the process ends, so the next
/// device to open it starts there rather than at the last progress.
class _ExitWatch with WidgetsBindingObserver {
  _ExitWatch(this._reporter, {required this.onBackground}) {
    WidgetsBinding.instance.addObserver(this);
  }

  final PlaybackReporting _reporter;

  /// The app left the foreground, after which the system may end it at any
  /// time without a word.
  final VoidCallback onBackground;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) onBackground();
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
  final skips = player.skipIntervals ?? SkipIntervals.defaults;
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
        rewindInterval: Duration(seconds: skips.back),
        fastForwardInterval: Duration(seconds: skips.forward),
      ),
    );
  } catch (e) {
    // The app plays on without system controls rather than not starting.
    DiagnosticLog.instance.warning('player', 'System controls not set: $e');
  }
}
