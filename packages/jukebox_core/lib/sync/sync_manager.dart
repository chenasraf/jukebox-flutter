import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:jukebox_core/services/api_client.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/services/cache_store.dart';
import 'package:jukebox_core/services/diagnostic_log.dart';
import 'package:jukebox_core/sync/id_remap.dart';
import 'package:jukebox_core/sync/sync_executor.dart';
import 'package:jukebox_core/sync/sync_ids.dart';
import 'package:jukebox_core/sync/sync_op.dart';
import 'package:jukebox_core/sync/sync_queue.dart';

enum SyncStatus { idle, syncing, offline, error }

/// Emitted on the [SyncManager.onApplied] stream after each successful op,
/// so controllers can swap a temp record for the canonical server one.
class SyncOpApplied {
  final SyncOp op;
  final Object? entity;
  final int? boundRealId;

  const SyncOpApplied(this.op, this.entity, this.boundRealId);
}

/// Emitted when an op is dropped — either rejected by the conflict
/// resolver, exhausted retries, or rejected by a 4xx that isn't worth
/// retrying. Controllers can use this to refresh their view from the
/// server.
class SyncOpSkipped {
  final SyncOp op;
  final String reason;

  /// The status of the response that dropped the op, when one did.
  final int? statusCode;

  /// What the server said about it, when it said anything readable.
  final String? serverMessage;

  const SyncOpSkipped(
    this.op,
    this.reason, {
    this.statusCode,
    this.serverMessage,
  });

  /// Whether the user loses something they did not expect to. A conflict and
  /// a vanished record are the server settling a race the user was part of; an
  /// orphan follows from a drop already reported. Everything else is a change
  /// that silently never happened.
  bool get isUnexpected =>
      reason != 'conflict' && reason != 'gone' && reason != 'orphaned';
}

class SyncManager {
  SyncManager._();
  static final SyncManager instance = SyncManager._();

  /// Both stores are queue-class: they hold what the user asked for, which
  /// nothing can rebuild. A debounce here would trade a change for half a
  /// second of write traffic.
  final SyncQueue _queue = SyncQueue(
    CacheStore('sync_queue.json', durability: CacheDurability.queue),
  );
  final IdRemap _remap = IdRemap(
    CacheStore('sync_id_remap.json', durability: CacheDurability.queue),
  );
  final SyncExecutor _executor = SyncExecutor();

  /// Route [entity]'s ops to [handler]. An op whose entity has no handler is
  /// dropped when it reaches the head of the queue.
  void registerHandler(SyncEntity entity, SyncHandler handler) =>
      _executor.register(entity, handler);

  @visibleForTesting
  void unregisterHandler(SyncEntity entity) => _executor.unregister(entity);

  final ValueNotifier<SyncStatus> status = ValueNotifier(SyncStatus.idle);
  final ValueNotifier<int> pendingCount = ValueNotifier(0);

  /// True when the queue holds work from an offline period — an op enqueued
  /// while disconnected or a queue persisted from a previous session — or
  /// work a flush stopped short of for longer than [stallGrace]. Drives the
  /// user-avatar sync indicator (a single-op flush while online does not flip
  /// it). Cleared once the queue fully drains.
  final ValueNotifier<bool> hasBacklog = ValueNotifier(false);

  /// How long work may wait behind a stopped flush before the indicator
  /// shows it. Long enough that a hold the next attempt clears never flashes.
  @visibleForTesting
  static Duration stallGrace = const Duration(seconds: 10);
  Timer? _stallTimer;

  void _watchForStall() {
    if (_queue.isEmpty) {
      _stallTimer?.cancel();
      _stallTimer = null;
      return;
    }
    _stallTimer ??= Timer(stallGrace, () {
      _stallTimer = null;
      if (!_queue.isEmpty) hasBacklog.value = true;
    });
  }

  final _appliedController = StreamController<SyncOpApplied>.broadcast();
  Stream<SyncOpApplied> get onApplied => _appliedController.stream;

  final _skippedController = StreamController<SyncOpSkipped>.broadcast();
  Stream<SyncOpSkipped> get onSkipped => _skippedController.stream;

  final _reconnectController = StreamController<void>.broadcast();

  /// Fires when connectivity transitions from offline back to online. Lets
  /// cache-first controllers re-warm the offline snapshots they couldn't fetch
  /// while disconnected — e.g. lists whose items were never pre-cached because
  /// the app was used offline from a fresh install.
  Stream<void> get onReconnect => _reconnectController.stream;

  /// Ceiling on delivery attempts for a single op. Past this we treat the op
  /// as poison and dead-letter it (drop + emit skipped) rather than retry it
  /// forever — an endlessly-failing head op would otherwise block every op
  /// queued behind it, so changes made after it never sync.
  static const _maxAttempts = 8;

  bool _online = true;
  bool _flushing = false;
  Timer? _retryTimer;
  bool _initialized = false;
  _ResumeDrain? _resumeDrain;

  /// Consecutive flushes that ended without reaching the server. Paces the
  /// re-attempt and nothing else — it is not a retry budget, because a server
  /// that said nothing has said nothing about the change, so no number of
  /// these may add up to dropping one.
  int _offlineAttempt = 0;

  /// Whether the server answered the last request that reached it. Not a
  /// reading of the network interface: a Bluetooth-proxied watch reports no
  /// interface while the server is perfectly reachable, and a phone on a
  /// captive Wi-Fi reports one while nothing answers.
  bool get isOnline => _online;

  Future<void> init() async {
    if (_initialized) return;
    _initialized = true;
    _resumeDrain ??= _ResumeDrain(this);
    AuthService.instance.serverRedirect.addListener(_onRedirectChanged);
    // main() awaits this on the pre-first-frame path, so a corrupt or
    // version-incompatible on-disk queue must degrade to empty rather than
    // throw — an unhandled error here aborts main() before runApp() and
    // freezes the splash.
    try {
      await Future.wait([_queue.load(), _remap.load()]);
    } catch (e) {
      _log.error('sync', 'Failed to load persisted sync state', e);
      await _queue.clear();
      await _remap.clear();
    }
    SyncIds.seedTempIds(
      _queue.all().map((o) => o.tempEntityId).whereType<int>(),
    );
    pendingCount.value = _queue.length;
    if (!_queue.isEmpty) {
      hasBacklog.value = true;
      _log.info('sync', 'Loaded ${_queue.length} queued change(s)');
    }
    status.value = _queue.isEmpty
        ? (_online ? SyncStatus.idle : SyncStatus.offline)
        : (_online ? SyncStatus.syncing : SyncStatus.offline);
    if (_online && !_queue.isEmpty) {
      unawaited(flushNow());
    }
  }

  /// The outcome of a real request, reported by [ApiClient]: true when the
  /// server answered — whatever it answered with — and false when the request
  /// never reached it.
  ///
  /// This is the whole definition of online. Anything the platform says about
  /// interfaces is a hint that arrives through [reportInterfaceAvailable].
  void setOnline(bool online) {
    final wasOnline = _online;
    _online = online;
    if (online != wasOnline) {
      _log.info(
        'sync',
        '${online ? 'Server reachable' : 'Server unreachable'}, '
            '${_queue.length} queued',
      );
    }
    if (online) _offlineAttempt = 0;
    if (!online) {
      // Any unsynced work now becomes a backlog once we reconnect.
      if (!_queue.isEmpty) hasBacklog.value = true;
      status.value = SyncStatus.offline;
    } else if (!wasOnline) {
      if (!_queue.isEmpty) hasBacklog.value = true;
      // A fresh online session gets a full retry budget: only *consecutive*
      // online failures should count toward dead-lettering, so attempts spent
      // before we dropped offline don't erode a still-syncable op.
      _queue.resetAttempts();
      unawaited(flushNow());
      if (_reconnectController.hasListener) _reconnectController.add(null);
    } else if (_queue.isEmpty) {
      status.value = SyncStatus.idle;
    }
  }

  /// A queue held on a redirect has nothing scheduled to wake it, so the
  /// address being corrected — however it was — is what resumes it.
  void _onRedirectChanged() {
    if (AuthService.instance.serverRedirect.value != null) return;
    if (_queue.isEmpty) return;
    unawaited(flushNow());
  }

  /// A network interface came back. Purely an accelerator: it never decides
  /// whether the app is online, it only saves the queue from waiting out a
  /// backoff for a link that is demonstrably up again. The request it kicks
  /// off is what settles [isOnline].
  void reportInterfaceAvailable() {
    if (_queue.isEmpty) return;
    _queue.resetAttempts();
    _offlineAttempt = 0;
    unawaited(flushNow());
  }

  /// Clears the queue and id-remap. Called at logout.
  Future<void> reset() async {
    _retryTimer?.cancel();
    _retryTimer = null;
    _stallTimer?.cancel();
    _stallTimer = null;
    _offlineAttempt = 0;
    await _queue.clear();
    await _remap.clear();
    pendingCount.value = 0;
    hasBacklog.value = false;
    status.value = SyncStatus.idle;
  }

  Future<void> dispose() async {
    _retryTimer?.cancel();
    _retryTimer = null;
    _stallTimer?.cancel();
    _stallTimer = null;
    await _appliedController.close();
    await _skippedController.close();
    await _reconnectController.close();
  }

  // -- Public op helpers --

  /// Mint a fresh temp id for an optimistic create.
  int newTempId() => SyncIds.newTempEntityId();

  /// The sort order each [entity] record under [parentId] takes from the
  /// latest still-queued reorder, keyed by both its real id (once bound) and
  /// its temp id. Empty when no reorder is queued.
  ///
  /// Read when the records are fetched, so a fetch that lands before the
  /// queue drains cannot put back the order the user just dragged away from.
  Map<int, int> pendingSortOrders(SyncEntity entity, {int? parentId}) {
    SyncOp? latest;
    for (final raw in _queue.all()) {
      if (raw.entity == entity &&
          raw.op == SyncOpKind.reorder &&
          raw.parentId == parentId) {
        latest = raw;
      }
    }
    if (latest == null) return const {};
    final out = <int, int>{};
    final raw = (latest.body['order'] as List? ?? const []).cast<Map>();
    final rewritten =
        (_remap.rewrite(latest).body['order'] as List? ?? const []).cast<Map>();
    for (final order in [raw, rewritten]) {
      for (final e in order) {
        out[e['id'] as int] = e['sortOrder'] as int;
      }
    }
    return out;
  }

  /// Whether any [entity] op is still waiting to reach the server — for the
  /// record [entityId] alone when given.
  bool hasQueued(SyncEntity entity, {int? entityId}) => _queue.all().any(
    (o) =>
        o.entity == entity &&
        (entityId == null || o.effectiveEntityId == entityId),
  );

  /// The [entity] ops still waiting, oldest first, with every temp id whose
  /// create has reached the server already swapped for the real one. Read
  /// when records are fetched, so a fetch that lands before the queue drains
  /// can lay the changes still on their way over what the server says.
  List<SyncOp> queued(SyncEntity entity) => [
    for (final op in _queue.all())
      if (op.entity == entity) _remap.rewrite(op),
  ];

  /// The real id the create behind [tempId] got, once it has reached the
  /// server.
  int? resolvedId(SyncEntity entity, int tempId) =>
      _remap.resolve(entity, tempId);

  /// Every op waiting, oldest first, exactly as enqueued.
  @visibleForTesting
  List<SyncOp> get queuedOps => _queue.all();

  /// Enqueue an op. Returns immediately. If online, kicks the flush loop.
  void enqueue(SyncOp op) {
    _queue.enqueue(op);
    pendingCount.value = _queue.length;
    _log.info('sync', 'Queued ${_describe(op)}, ${_queue.length} queued');
    if (_online) {
      unawaited(flushNow());
      return;
    }
    hasBacklog.value = true;
    status.value = SyncStatus.offline;
    // Join the re-attempt already running, and start one when there is none —
    // the first change made offline is what gives the loop something to carry.
    // An enqueue says nothing about the link, so it neither shortens the wait
    // nor extends it.
    if (_retryTimer == null) _scheduleOfflineRetry();
  }

  /// Force a flush attempt. Safe to call concurrently.
  Future<void> flushNow() async {
    if (_flushing) return;
    if (_queue.isEmpty) {
      status.value = _online ? SyncStatus.idle : SyncStatus.offline;
      return;
    }
    _flushing = true;
    status.value = SyncStatus.syncing;
    try {
      _queue.merge();
      pendingCount.value = _queue.length;

      while (!_queue.isEmpty) {
        final raw = _queue.peek()!;
        final op = _remap.rewrite(raw);
        final orphans = _unresolvedRefs(op);
        if (orphans.isNotEmpty) {
          // The queue flushes in order and every create binds its real id
          // before it leaves, so a temp id still unresolved at the head names
          // a create that is gone — rejected, or its binding lost. Nothing
          // can resolve it now, and holding here would stop every change
          // queued behind it.
          _releaseOrphan(op, orphans);
          continue;
        }
        try {
          final result = await _executor.execute(op);
          int? bound;
          if (op.op == SyncOpKind.create && op.tempEntityId != null) {
            final realId = result.serverId;
            if (realId != null) {
              _remap.bind(op.entity, op.tempEntityId!, realId);
              bound = realId;
              final rewritten = _queue
                  .all()
                  .map((q) => q.uuid == op.uuid ? q : _remap.rewrite(q))
                  .toList();
              _queue.replaceAll(rewritten);
            }
          }
          _queue.pop(op.uuid);
          pendingCount.value = _queue.length;
          _log.info('sync', 'Sent ${_describe(op)}');
          _appliedController.add(SyncOpApplied(op, result.entity, bound));
        } on UnsupportedSyncOpException {
          _deadLetter(op, 'unsupported');
          continue;
        } on ApiException catch (e) {
          if (e.statusCode == 409) {
            _deadLetter(op, 'conflict');
            continue;
          }
          if (e.statusCode == 404 &&
              (op.op == SyncOpKind.update ||
                  op.op == SyncOpKind.delete ||
                  op.op == SyncOpKind.toggle ||
                  op.op == SyncOpKind.restore ||
                  op.op == SyncOpKind.permanentDelete ||
                  op.op == SyncOpKind.archive ||
                  op.op == SyncOpKind.unarchive)) {
            _deadLetter(op, 'gone');
            continue;
          }
          if (e is ServerRedirectException) {
            // The saved server address points somewhere the server moved
            // away from. The op is well-formed and lands once the address is
            // corrected, which waiting cannot do — so, like a 401, it holds
            // without spending budget until the user acts on the notice.
            _log.warning(
              'sync',
              'Holding ${_describe(op)}: server redirected (${e.statusCode}) '
                  'to ${e.location ?? 'nowhere'}, ${_queue.length} queued',
            );
            status.value = SyncStatus.error;
            return;
          }
          if (e.statusCode == 401) {
            // A credential problem, not a data problem: the op is well-formed
            // and the record is there, so it would land the moment a valid
            // password returns. Phone and watch share one app password, so a
            // logout on either revokes it — dropping here would delete the
            // other device's unsynced changes in silence. No retry budget
            // spent and no re-attempt scheduled: a password is not something
            // waiting longer produces, so this waits for a new credential.
            _log.warning(
              'sync',
              'Holding ${_describe(op)}: sign-in rejected, '
                  '${_queue.length} queued',
            );
            // An error, not "syncing": nothing is in flight, and the sync
            // indicator reads it together with [AuthService.isUnauthorized] to
            // ask for a sign-in instead.
            status.value = SyncStatus.error;
            return;
          }
          if (e.statusCode >= 400 && e.statusCode < 500) {
            _deadLetter(
              op,
              'http_${e.statusCode}',
              statusCode: e.statusCode,
              serverMessage: e.serverMessage,
            );
            continue;
          }
          if (e.statusCode == 0) {
            // The request never reached the server — an [OfflineException], a
            // timeout, or a certificate this device has not accepted. The op's
            // retry budget goes unspent and the flush resumes from this same
            // head op, on the queue's own clock.
            _log.info(
              'sync',
              'Holding ${_describe(op)}: server unreachable, '
                  '${_queue.length} queued',
            );
            _holdForOffline();
            return;
          }
          if (_onRetryableFailure(op, e)) continue;
          return;
        } catch (e) {
          if (_onRetryableFailure(op, e)) continue;
          return;
        }
      }
      status.value = _online ? SyncStatus.idle : SyncStatus.offline;
      hasBacklog.value = false;
    } finally {
      _flushing = false;
      _watchForStall();
    }
  }

  /// Every temp id a rewritten [op] still references, keyed by the entity
  /// whose create would resolve it. An op is dispatchable only once this is
  /// empty: the server knows none of these ids.
  List<(SyncEntity, int)> _unresolvedRefs(SyncOp op) {
    final refs = <(SyncEntity, int)>[];
    void add(SyncEntity entity, Object? id) {
      if (id is int && id < 0) refs.add((entity, id));
    }

    if (op.op != SyncOpKind.create && op.entityId == null) {
      add(op.entity, op.tempEntityId);
    }
    if (op.op == SyncOpKind.reorder) {
      for (final entry in (op.body['order'] as List? ?? const [])) {
        if (entry is Map) add(op.entity, entry['id']);
      }
    }
    return refs;
  }

  /// Unblock a head op whose temp references can never resolve: treat each as
  /// a create that died, which drops or strips every op naming it. The head
  /// goes with them when it cannot survive the loss.
  void _releaseOrphan(SyncOp op, List<(SyncEntity, int)> orphans) {
    _log.warning(
      'sync',
      'Releasing ${_describe(op)}: unresolvable temp ids '
          '${orphans.map((r) => '${r.$1.name} ${r.$2}').join(', ')}',
    );
    for (final (entity, tempId) in orphans) {
      _cascadeDeadCreate(entity, tempId);
    }
    final head = _queue.peek();
    if (head != null &&
        head.uuid == op.uuid &&
        _unresolvedRefs(_remap.rewrite(head)).isNotEmpty) {
      _queue.pop(op.uuid);
    }
    pendingCount.value = _queue.length;
    if (!_queue.all().any((o) => o.uuid == op.uuid)) {
      _skippedController.add(SyncOpSkipped(op, 'orphaned'));
    }
  }

  /// React to a transient/server-side failure on the head op. Retries with
  /// backoff until [_maxAttempts], then dead-letters so the queue keeps
  /// draining instead of wedging behind it forever.
  ///
  /// Returns true when dead-lettered (caller should `continue` onto the next
  /// op), false when a retry was scheduled (caller should stop and wait).
  bool _onRetryableFailure(SyncOp op, Object failure) {
    final error = failure.toString();
    final attempt = op.attemptCount + 1;
    if (attempt >= _maxAttempts) {
      _deadLetter(
        op,
        'exhausted',
        detail: 'after $attempt attempts: ${_short(error)}',
        statusCode: failure is ApiException ? failure.statusCode : null,
        serverMessage: failure is ApiException ? failure.serverMessage : null,
      );
      return true;
    }
    _queue.update(op.copyWith(attemptCount: attempt, lastError: error));
    status.value = SyncStatus.error;
    final delay = _backoff(attempt);
    _log.warning(
      'sync',
      'Retrying ${_describe(op)} in ${delay.inSeconds}s '
          '(attempt $attempt): ${_short(error)}',
    );
    _armRetry(delay);
    return false;
  }

  /// The flush stopped without reaching the server, and the queue re-attempts
  /// on its own from here.
  ///
  /// Nothing outside it reliably will. An interface reading cannot — a
  /// Bluetooth-proxied watch reports no interface for the whole time it is
  /// reaching the server, so there is no return to act on — and the reads that
  /// would otherwise settle [isOnline] are a refresh interval the wearer is
  /// free to turn off. A queue waiting on one of those holds a change until
  /// the app is next reopened, with a dot saying so and nothing to act on.
  void _holdForOffline() {
    status.value = _online ? SyncStatus.syncing : SyncStatus.offline;
    _scheduleOfflineRetry();
  }

  /// Re-attempt after a growing delay, charged to [_offlineAttempt] rather
  /// than to any op: the attempt is spent finding out whether the server is
  /// there, which is not the head op's fault and must never dead-letter it.
  ///
  /// A queue with no session behind it is left where it is. There is nowhere to
  /// send it, and an attempt made anyway fails on the missing credential rather
  /// than on the network — which *is* charged to the op, so a watch waiting to
  /// be signed in again would have its changes worn away instead. The
  /// request that follows the new credential is what starts this up again.
  void _scheduleOfflineRetry() {
    if (_queue.isEmpty) return;
    if (AuthService.instance.credentials == null) return;
    _offlineAttempt++;
    _armRetry(_backoff(_offlineAttempt));
  }

  /// Arm the single retry channel. Unconditional once it fires: a request is
  /// the only thing that can discover the link is back, so a retry that
  /// declined to make one while offline would be waiting for itself.
  void _armRetry(Duration delay) {
    _retryTimer?.cancel();
    _retryTimer = Timer(delay, () {
      _retryTimer = null;
      unawaited(flushNow());
    });
  }

  /// Drop [op] from the queue and, when it was an optimistic create, reconcile
  /// the ops queued behind it. Same-record follow-ups (update/delete on a row
  /// that now never existed) are dropped, and the dead temp id leaves any
  /// reorder naming it. A dangling temp reference would otherwise re-wedge the
  /// queue, since the flush loop holds any op still pointing at an unresolved
  /// temp id.
  void _deadLetter(
    SyncOp op,
    String reason, {
    String? detail,
    int? statusCode,
    String? serverMessage,
  }) {
    final notes = [
      reason,
      ?detail,
      if (serverMessage != null) 'server said: ${_short(serverMessage)}',
    ];
    _log.warning('sync', 'Dropped ${_describe(op)} (${notes.join(', ')})');
    _queue.pop(op.uuid);
    if (op.op == SyncOpKind.create && op.tempEntityId != null) {
      _cascadeDeadCreate(op.entity, op.tempEntityId!);
    }
    pendingCount.value = _queue.length;
    _skippedController.add(
      SyncOpSkipped(
        op,
        reason,
        statusCode: statusCode,
        serverMessage: serverMessage,
      ),
    );
  }

  /// Put dropped ops back on the queue with a fresh retry budget, for a user
  /// who has fixed whatever refused them. Anything that was queued behind a
  /// dropped create and went with it stays gone.
  void requeue(Iterable<SyncOp> ops) {
    for (final op in ops) {
      _queue.enqueue(op.copyWith(attemptCount: 0));
    }
    pendingCount.value = _queue.length;
    if (_online) {
      unawaited(flushNow());
    } else if (_retryTimer == null) {
      _scheduleOfflineRetry();
    }
  }

  DiagnosticLog get _log => DiagnosticLog.instance;

  /// What kind of change an op is, and which: never what it says, since its
  /// body holds what the user typed.
  static String _describe(SyncOp op) {
    final id = op.uuid.length > 8 ? op.uuid.substring(0, 8) : op.uuid;
    return '${op.entity.name}.${op.op.name} $id';
  }

  /// A server error can carry a whole HTML page.
  static String _short(String error) =>
      error.length > 200 ? '${error.substring(0, 200)}…' : error;

  void _cascadeDeadCreate(SyncEntity entity, int tempId) {
    final rebuilt = <SyncOp>[];
    for (final o in _queue.all()) {
      // A follow-up addressing the never-created row itself can never land.
      // (Reorder ops carry the id in their body instead, so they fall through
      // to reference-stripping below.)
      if (o.entity == entity &&
          o.op != SyncOpKind.reorder &&
          (o.tempEntityId == tempId || o.effectiveEntityId == tempId)) {
        continue;
      }
      final kept = _stripDeadReference(o, entity, tempId);
      if (kept != null) rebuilt.add(kept);
    }
    _queue.replaceAll(rebuilt);
  }

  /// Returns [o] with any reference to the dead ([entity], [tempId]) removed,
  /// or null when the op cannot survive without it and must be dropped.
  SyncOp? _stripDeadReference(SyncOp o, SyncEntity entity, int tempId) {
    if (o.op == SyncOpKind.reorder && o.entity == entity) {
      return _pruneReorder(o, tempId);
    }
    return o;
  }

  /// Drops the dead id from a reorder op's `order` list, returning null when
  /// nothing remains to reorder.
  SyncOp? _pruneReorder(SyncOp o, int deadId) {
    final order = (o.body['order'] as List?)?.cast<Map>();
    if (order == null) return o;
    final kept = order.where((e) => e['id'] != deadId).toList();
    if (kept.isEmpty) return null;
    return o.copyWith(body: Map<String, dynamic>.of(o.body)..['order'] = kept);
  }

  Duration _backoff(int attempt) {
    const base = Duration(seconds: 1);
    const cap = Duration(minutes: 5);
    final ms = base.inMilliseconds * (1 << (attempt - 1).clamp(0, 8));
    final clamped = ms > cap.inMilliseconds ? cap.inMilliseconds : ms;
    return Duration(milliseconds: clamped);
  }

  // -- Test hooks --

  @visibleForTesting
  SyncQueue get queueForTest => _queue;
  @visibleForTesting
  IdRemap get remapForTest => _remap;

  /// Drives the poison-op path directly (the real trigger is exhausting
  /// retries mid-flush, which needs a live server to fail against).
  @visibleForTesting
  void deadLetterForTest(SyncOp op) => _deadLetter(op, 'exhausted');
}

/// Retries the queue when the app comes back to the foreground.
///
/// The drain itself is event-driven and deliberately keeps running while the
/// app is backgrounded — the bad case is a change made just before the wearer
/// drops their wrist and walks out of range. What a resume adds is the
/// one moment the app is certain something may have changed underneath it:
/// a backoff timer that fired against a dead link has left the queue waiting
/// out an interval that no longer describes anything.
class _ResumeDrain with WidgetsBindingObserver {
  final SyncManager _manager;

  _ResumeDrain(this._manager) {
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    unawaited(_manager.flushNow());
  }
}
