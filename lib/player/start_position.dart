import 'dart:async';

import 'package:jukebox_core/models/podcast.dart';
import 'package:jukebox_core/services/api_client.dart';
import 'package:jukebox_core/services/diagnostic_log.dart';

import 'package:jukebox/player/listening_report.dart';

/// How far through an episode counts as having finished it, as the server
/// measures it.
const finishedAt = 0.98;

bool _finished(int position, int? total) =>
    total != null && total > 0 && position >= total * finishedAt;

/// Where an episode that is opened afresh starts, in seconds.
///
/// The server's answer wins when there is one: it has every device's
/// listening, gpodder's included, and the podcast's intro skip for an
/// episode not yet started. Without it, the last position this device knew.
/// Either way an episode already finished starts again from the top rather
/// than at its last seconds.
int chooseStartPosition({int? server, LocalPosition? local, int? duration}) {
  final total = local?.total ?? duration;
  if (server != null) return _finished(server, total) ? 0 : server;
  if (local == null || local.played) return 0;
  return _finished(local.position, total) ? 0 : local.position;
}

/// The newest of what this device knows about where [episode] is: its own
/// last report, the position the player kept for it ([saved]), or the
/// episode as the server last listed it.
LocalPosition? localPosition(
  PodcastEpisode episode, {
  LocalPosition? logged,
  Duration saved = Duration.zero,
}) {
  final listed = episode.position != null || episode.played
      ? LocalPosition(
          position: episode.position ?? 0,
          played: episode.played,
          total: episode.duration,
          at: episode.lastPlayedAt ?? 0,
        )
      : null;
  if (logged != null && (listed == null || logged.at >= listed.at)) {
    return logged;
  }
  if (saved > Duration.zero) {
    return LocalPosition(
      position: saved.inSeconds,
      total: episode.duration,
      at: 0,
    );
  }
  return listed;
}

/// Asks the server where an episode starts, and falls back on what this
/// device knows when the server can't say in time or is behind.
class StartPositionResolver {
  StartPositionResolver({
    required this.log,
    required this.hasUnsent,
    Future<int?> Function(int episodeId)? fetch,
    this.timeout = const Duration(seconds: 4),
  }) : _fetch = fetch ?? fetchServerPosition;

  final ListeningLog log;

  /// Whether reports for an episode are still waiting to be sent. The server
  /// is then behind this device and is not asked.
  final bool Function(int episodeId) hasUnsent;
  final Future<int?> Function(int episodeId) _fetch;

  /// How long an episode waits on the server before starting from what this
  /// device knows. Starting is held for it, so it stays short.
  final Duration timeout;

  Future<Duration> call(PodcastEpisode episode, Duration saved) async {
    final local = localPosition(episode, logged: log[episode.id], saved: saved);
    int? server;
    if (!hasUnsent(episode.id)) {
      try {
        server = await _fetch(episode.id).timeout(timeout);
      } catch (e) {
        DiagnosticLog.instance.info(
          'player',
          'Start of episode ${episode.id} from this device: $e',
        );
      }
    }
    final seconds = chooseStartPosition(
      server: server,
      local: local,
      duration: episode.duration,
    );
    return Duration(seconds: seconds);
  }
}

/// `GET /podcasts/episodes/{id}/position`: where the server would resume
/// the episode, having first pulled in what phone apps synced to gpodder.
Future<int?> fetchServerPosition(int episodeId) =>
    ApiClient.instance.get<Map<String, dynamic>, int?>(
      '/podcasts/episodes/$episodeId/position',
      fromJson: (data) => switch (data['position']) {
        int i => i,
        num n => n.toInt(),
        _ => null,
      },
    );
