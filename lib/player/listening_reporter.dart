import 'dart:async';
import 'dart:math';

import 'package:jukebox_core/models/podcast.dart';
import 'package:jukebox_core/services/cache_store.dart';
import 'package:jukebox_core/services/diagnostic_log.dart';

import 'package:jukebox/player/listening_report.dart';
import 'package:jukebox/player/listening_sync.dart';
import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/podcast_kind.dart';

typedef PeriodicTimerFactory =
    Timer Function(Duration period, void Function(Timer timer) tick);

/// The `device` this install reports listening as, made once and kept.
String listeningDeviceId(CacheStore cache, {Random? random}) {
  const key = 'listening_device';
  final saved = cache.get<String>(key);
  if (saved != null && saved.isNotEmpty) return saved;
  final r = random ?? Random.secure();
  final hex = [
    for (var i = 0; i < 4; i++)
      r.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ].join();
  final id = 'app-$hex';
  cache.set(key, id);
  return id;
}

/// Tells the server where the listener is in podcast episodes, the way the
/// web player does: a `play` or `resume` when an episode starts, a `pause`
/// when it stops or another takes its place, a `complete` when it plays to
/// its end, and a `progress` every [interval] while it plays, which the
/// server passes on to gpodder for phone apps.
class ListeningReporter implements PlaybackReporter {
  ListeningReporter({
    required PlayerController player,
    required ListeningSender sender,
    required ListeningLog log,
    required this.device,
    this.interval = const Duration(seconds: 5),
    String? Function(PodcastEpisode episode)? guidOf,
    this.onRecorded,
    this.onDelivered,
    DateTime Function()? now,
    PeriodicTimerFactory? every,
  }) : _player = player,
       _sender = sender,
       _log = log,
       _guidOf = guidOf ?? ((e) => e.guid),
       _now = now ?? DateTime.now,
       _every = every ?? Timer.periodic;

  final PlayerController _player;
  final ListeningSender _sender;
  final ListeningLog _log;
  final String? Function(PodcastEpisode episode) _guidOf;
  final DateTime Function() _now;
  final PeriodicTimerFactory _every;

  /// The `device` reports go out as, read per report since the store that
  /// keeps it loads only once an account signs in.
  final String Function() device;
  final Duration interval;

  /// Every report as it is made, for showing the listening locally before
  /// the server has it.
  final void Function(PodcastEpisode episode, ListeningReport report)?
  onRecorded;

  /// A `pause` or `complete` the server took at once, so lists drawn from
  /// the server can be read again.
  final void Function(ListeningReport report)? onDelivered;

  Timer? _ticker;

  /// The episode playing since its last `play` or `resume`, until it stops.
  PodcastEpisode? _active;

  @override
  void onEvent(PlayerEvent event) {
    final episode = episodeOf(event.item);
    if (episode == null) return;
    switch (event.kind) {
      case PlayerEventKind.started:
        _active = episode;
        _report(
          episode,
          event.position > Duration.zero
              ? ListeningAction.resume
              : ListeningAction.play,
          event.position,
        );
        _ticker?.cancel();
        _ticker = _every(interval, (_) => _tick());
      case PlayerEventKind.paused:
        if (_active?.id != episode.id) return;
        _stop();
        _report(episode, ListeningAction.pause, event.position);
      case PlayerEventKind.completed:
        _stop();
        _report(episode, ListeningAction.complete, event.position);
      case PlayerEventKind.seeked:
        break;
    }
  }

  void _stop() {
    _active = null;
    _ticker?.cancel();
    _ticker = null;
  }

  void _tick() {
    final episode = _active;
    if (episode == null) return;
    if (!_player.isPlaying || _player.isLoading) return;
    if (!_player.isCurrentEpisode(episode.id)) return;
    final at = _player.position.value;
    if (at <= Duration.zero) return;
    _report(episode, ListeningAction.progress, at);
  }

  /// The process is ending: an episode still playing is noted as paused
  /// where it is, queued rather than sent since nothing can wait on a
  /// request now.
  @override
  void onAppExit() {
    final episode = _active;
    if (episode == null) return;
    _stop();
    _report(
      episode,
      ListeningAction.pause,
      _player.position.value,
      defer: true,
    );
  }

  void _report(
    PodcastEpisode episode,
    ListeningAction action,
    Duration at, {
    bool defer = false,
  }) {
    final guid = _guidOf(episode);
    final total = _player.isCurrentEpisode(episode.id)
        ? _player.duration
        : (episode.duration != null
              ? Duration(seconds: episode.duration!)
              : null);
    final report = ListeningReport(
      episodeId: episode.id,
      guid: guid ?? '',
      action: action,
      timestamp: _now().millisecondsSinceEpoch ~/ 1000,
      position: at.inSeconds,
      total: total != null && total > Duration.zero ? total.inSeconds : null,
      device: device(),
    );
    _log.record(report);
    onRecorded?.call(episode, report);
    if (guid == null || guid.isEmpty) {
      // The server files listening by the feed's id, which a queued copy
      // without one, and no cached list to find it in, can't give.
      DiagnosticLog.instance.info(
        'player',
        'Episode ${episode.id} has no guid; ${action.name} kept on device',
      );
      return;
    }
    unawaited(
      _sender.send(report, defer: defer).then((sent) {
        if (sent &&
            (action == ListeningAction.pause ||
                action == ListeningAction.complete)) {
          onDelivered?.call(report);
        }
      }),
    );
  }

  void dispose() => _stop();
}
