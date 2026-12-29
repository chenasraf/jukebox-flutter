import 'package:jukebox_core/services/cache_store.dart';
import 'package:jukebox_core/sync/sync_ids.dart';
import 'package:jukebox_core/sync/sync_op.dart';

import 'package:jukebox/player/playback_settings.dart';

/// What the sync queue files listening reports under.
const listeningEntity = SyncEntity('podcastListening');

/// What the listener did, in the server's words.
enum ListeningAction { play, resume, pause, complete, progress }

/// One `POST /podcasts/track`: where in an episode the listener was, and
/// what they did there.
class ListeningReport {
  final int episodeId;
  final String guid;
  final ListeningAction action;

  /// When it happened, in unix seconds. The server orders listening by this,
  /// so a report sent late still lands in its place.
  final int timestamp;

  /// Seconds into the episode.
  final int position;

  /// The episode's length in seconds, when known.
  final int? total;

  /// Which install reported it. The server folds a `progress` report into
  /// the latest play of the same device, so it stays the same for the
  /// install's lifetime.
  final String device;

  const ListeningReport({
    required this.episodeId,
    required this.guid,
    required this.action,
    required this.timestamp,
    required this.position,
    this.total,
    required this.device,
  });

  Map<String, dynamic> toJson() => {
    'id': episodeId,
    'guid': guid,
    'action': action.name,
    'timestamp': timestamp,
    'position': position,
    'total': ?total,
    'device': device,
  };

  /// The report as a queued op: a `progress` only says where the episode is
  /// and is superseded by the next one, everything else is kept as it
  /// happened.
  SyncOp toSyncOp({DateTime? now}) => SyncOp(
    uuid: SyncIds.newOpUuid(),
    entity: listeningEntity,
    op: action == ListeningAction.progress
        ? SyncOpKind.snapshot
        : SyncOpKind.event,
    entityId: episodeId,
    body: toJson(),
    createdAt: (now ?? DateTime.now()).millisecondsSinceEpoch,
  );
}

/// Where this device last knew an episode to be.
class LocalPosition {
  /// Seconds into the episode.
  final int position;
  final bool played;

  /// Length in seconds, when known.
  final int? total;

  /// When it was noted, in unix seconds.
  final int at;

  const LocalPosition({
    required this.position,
    this.played = false,
    this.total,
    required this.at,
  });

  Map<String, dynamic> toJson() => {
    'position': position,
    'played': played,
    'total': ?total,
    'at': at,
  };

  static LocalPosition? fromJson(Object? json) {
    if (json is! Map) return null;
    final position = json['position'];
    final at = json['at'];
    if (position is! int || at is! int) return null;
    final total = json['total'];
    return LocalPosition(
      position: position,
      played: json['played'] == true,
      total: total is int ? total : null,
      at: at,
    );
  }
}

/// The last position this device reported for each episode, per account,
/// kept on disk so an episode started offline picks up where it was left.
class ListeningLog {
  ListeningLog({required this.cache});

  final CacheStore cache;

  /// Enough for every episode in recent use; the oldest go first past it.
  static const _limit = 300;

  String get _key => 'listening:${playerAccountKey() ?? ''}';

  Map<String, dynamic> get _entries => cache.getObject(_key) ?? const {};

  LocalPosition? operator [](int episodeId) =>
      LocalPosition.fromJson(_entries['$episodeId']);

  void record(ListeningReport report) {
    final entries = Map<String, dynamic>.of(_entries);
    final played = report.action == ListeningAction.complete;
    entries.remove('${report.episodeId}');
    entries['${report.episodeId}'] = LocalPosition(
      position: played ? (report.total ?? report.position) : report.position,
      played: played,
      total: report.total,
      at: report.timestamp,
    ).toJson();
    while (entries.length > _limit) {
      entries.remove(entries.keys.first);
    }
    cache.set(_key, entries);
  }
}
