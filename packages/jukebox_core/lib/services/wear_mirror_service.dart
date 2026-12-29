import 'package:flutter/foundation.dart';
import 'package:jukebox_core/services/cache_store.dart';

/// One kind of mirrored payload, named by a wire string that stays stable
/// across releases: it is half of a path two app versions may have to agree on
/// across the link. Each kind registers how it lands with
/// [WearMirrorService.registerLander].
extension type const MirrorEntity(String wire) {}

/// Where one mirrored payload belongs.
typedef MirrorScope = ({MirrorEntity entity, int key});

/// Writes one landed snapshot's [rows] for [key] into the cache the receiving
/// device's own fetch would have filled. Returns false for rows it refuses.
typedef MirrorLander = bool Function(int key, List<Map<String, dynamic>> rows);

/// What the watch is showing, as the phone hears it: the id of each scope it
/// has open, by name.
///
/// Scope authority flips once: the phone seeds it at pairing, and the watch
/// reports it from then on. Mirroring the phone's own scope instead would be
/// wrong precisely when the two legitimately differ, and accelerating the
/// wrong screen is worse than not accelerating.
class MirrorScopeReport {
  final Map<String, int> scopes;

  const MirrorScopeReport([this.scopes = const {}]);

  factory MirrorScopeReport.fromJson(Map<String, dynamic> json) =>
      MirrorScopeReport({
        for (final MapEntry(:key, :value) in json.entries)
          if (value is int) key: value,
      });

  Map<String, dynamic> toJson() => Map<String, dynamic>.of(scopes);

  /// Nothing open yet, which is why the phone sends nothing rather than
  /// guessing.
  bool get isEmpty => scopes.isEmpty;

  int? operator [](String scope) => scopes[scope];

  @override
  bool operator ==(Object other) =>
      other is MirrorScopeReport && mapEquals(other.scopes, scopes);

  @override
  int get hashCode => Object.hashAllUnordered(
    scopes.entries.map((e) => Object.hash(e.key, e.value)),
  );
}

/// The phone→watch mirror's shared half: the paths a snapshot travels under,
/// and the cache setter each one lands on.
///
/// A snapshot is the complete payload for one scope, model-shaped — the same
/// rows the receiving device's own fetch would have written, so landing one is
/// indistinguishable from having fetched it. That is what makes them
/// idempotent, order-free and safe to replay after an interrupted transfer.
///
/// The mirror is an accelerator and never a correctness precondition: a watch
/// that receives the seed and no snapshot after it is fully correct, only
/// slower and hungrier on battery.
class WearMirrorService extends ChangeNotifier {
  WearMirrorService._();

  static final WearMirrorService instance = WearMirrorService._();

  /// When each path last landed. Its own store rather than a field, because a
  /// watch process dies constantly and an in-memory answer would read as "no
  /// snapshot ever arrived" on every launch.
  final cache = CacheStore('mirror_cache.json');

  static const _prefix = '/mirror';
  static const _capturedAtPrefix = 'capturedAt';
  static const _newestKey = 'newestCapturedAt';

  /// The watch telling the phone what to mirror. Small control traffic, so it
  /// rides [WearLinkService.send] rather than a channel.
  static const scopeReportPath = '/watch/scope';

  /// The watch asking for the snapshots its scope needs, sent on wake. Being
  /// asked twice costs one duplicate snapshot, which lands idempotently.
  static const mirrorRequestPath = '/watch/mirror-request';

  /// The wire key for the payload rows. Short because a snapshot is the
  /// largest thing that crosses the link.
  static const rowsKey = 'rows';
  static const capturedAtKey = 'capturedAt';

  final Map<MirrorEntity, MirrorLander> _landers = {};

  /// Accept snapshots of [entity], written by [lander].
  void registerLander(MirrorEntity entity, MirrorLander lander) {
    _landers[entity] = lander;
  }

  @visibleForTesting
  void unregisterLander(MirrorEntity entity) => _landers.remove(entity);

  String pathFor(MirrorEntity entity, int key) =>
      '$_prefix/${entity.wire}/$key';

  /// The scope [path] addresses, or null when it is not a mirror path at all —
  /// the link is one transport shared by every feature layered on it, so
  /// credential and control traffic arrives here too.
  MirrorScope? scopeOf(String path) {
    if (!path.startsWith('$_prefix/')) return null;
    final parts = path.substring(_prefix.length + 1).split('/');
    if (parts.length != 2 || parts[0].isEmpty) return null;
    final key = int.tryParse(parts[1]);
    if (key == null) return null;
    return (entity: MirrorEntity(parts[0]), key: key);
  }

  /// Wrap already-serialized rows as a snapshot. The caller holds the models
  /// and knows their type; what belongs here is the envelope both ends agree
  /// on.
  Map<String, dynamic> snapshot(
    List<Map<String, dynamic>> rows, {
    required DateTime capturedAt,
  }) => {capturedAtKey: capturedAt.millisecondsSinceEpoch, rowsKey: rows};

  /// Land a snapshot through the lander registered for its entity, so the
  /// mirror introduces no second store and no precedence rule at any read
  /// site. Returns false for a payload this build cannot place, which a newer
  /// sender's unknown entity is.
  bool land(String path, Map<String, dynamic> payload) {
    final scope = scopeOf(path);
    if (scope == null) return false;
    final lander = _landers[scope.entity];
    if (lander == null) return false;
    final raw = payload[rowsKey];
    if (raw is! List) return false;
    final rows = <Map<String, dynamic>>[
      for (final row in raw)
        if (row is Map) Map<String, dynamic>.from(row),
    ];
    if (rows.length != raw.length) return false;
    if (!lander(scope.key, rows)) return false;

    _recordCapture(path, payload[capturedAtKey]);
    notifyListeners();
    return true;
  }

  /// When the snapshot at [path] was taken on the sending device — the sync
  /// detail the account page reads. A missing value means nothing has ever
  /// landed there, not that it landed long ago.
  DateTime? capturedAt(MirrorEntity entity, int key) {
    final stamp = cache.get<int>('$_capturedAtPrefix:${pathFor(entity, key)}');
    return stamp == null ? null : DateTime.fromMillisecondsSinceEpoch(stamp);
  }

  /// The most recent arrival of any kind: what "last mirrored" means to a
  /// wearer, who has no reason to think in scopes.
  DateTime? get lastCapturedAt {
    final stamp = cache.get<int>(_newestKey);
    return stamp == null ? null : DateTime.fromMillisecondsSinceEpoch(stamp);
  }

  /// Snapshots arrive out of order across scopes — a fetch on the phone's
  /// behalf can be older than one it already held — so the newest is tracked
  /// as it lands rather than derived by scanning afterwards.
  void _recordCapture(String path, Object? stamp) {
    if (stamp is! int) return;
    cache.set('$_capturedAtPrefix:$path', stamp);
    final newest = cache.get<int>(_newestKey);
    if (newest == null || stamp > newest) cache.set(_newestKey, stamp);
  }

  /// Forget every arrival record. Sign-out clears the caches these timestamps
  /// describe, so leaving them would date a snapshot that no longer exists.
  Future<void> clear() => cache.clear();
}
