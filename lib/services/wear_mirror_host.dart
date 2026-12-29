import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:jukebox_core/services/wear_link_service.dart';
import 'package:jukebox_core/services/wear_mirror_service.dart';
import 'package:jukebox_core/sync/sync_manager.dart';

/// Where one mirrored entity comes from: the key a watch's scope report names
/// it under, and the fetch that produces its rows for that key.
class MirrorSource {
  final MirrorEntity entity;

  /// The key [entity] is mirrored under for [report], or null when the watch
  /// is not showing it.
  final int? Function(MirrorScopeReport report) keyOf;

  /// The rows for [key], fetched on the watch's behalf. Throws on a failed
  /// fetch, which sends nothing rather than something empty.
  final Future<List<Map<String, dynamic>>> Function(int key) fetch;

  const MirrorSource({
    required this.entity,
    required this.keyOf,
    required this.fetch,
  });
}

/// The phone's half of the mirror: it fetches what the watch is showing and
/// pushes it across the link.
///
/// It runs only while the phone's process is alive. There is no listener
/// service and no headless isolate, because a cache store rewrites its whole
/// file per mutation and serialises writes within one isolate only — two
/// isolates on one cache file clobber each other silently, in exactly the
/// files the offline goal rests on. When the phone is dead the watch polls for
/// itself, which it can do over the same link the mirror would have used.
class WearMirrorHost {
  WearMirrorHost._();

  static final WearMirrorHost instance = WearMirrorHost._();

  final _link = WearLinkService.instance;
  final _mirror = WearMirrorService.instance;

  StreamSubscription<WearLinkMessage>? _messages;
  StreamSubscription<SyncOpApplied>? _applied;

  /// What each watch says it is showing. Per node, since a phone can be paired
  /// with more than one.
  final _scopes = <String, MirrorScopeReport>{};

  /// The watch this phone has signed in, and the only one it mirrors to.
  ///
  /// Set by the pairing host, which owns the pairing: the mirror is told
  /// rather than asking, as it already is about scope, and the dependency runs
  /// the wrong way for it to ask. A watch that missed its unpair reports a
  /// scope on its next wake, and answering it would push the account back
  /// onto a device that is no longer ours.
  String? pairedNode;

  /// Paths waiting to be sent, and to whom. A batch across thirty items marks
  /// one path thirty times and sends one snapshot.
  final _pending = <String, Set<MirrorScope>>{};
  Timer? _coalesce;

  /// Long enough that a batch operation lands as one snapshot, short enough
  /// that a single change still feels pushed rather than polled.
  static const _coalesceWindow = Duration(milliseconds: 800);

  /// A debounce alone can be starved: a queue draining thirty ops over a
  /// minute would reset the window on every one and never send anything. Past
  /// this, the next mark sends instead of waiting.
  static const _coalesceCeiling = Duration(seconds: 4);

  DateTime? _markedAt;

  final _sources = <MirrorEntity, MirrorSource>{};

  /// Mirror [source]'s entity to a watch whose scope names it.
  void registerSource(MirrorSource source) => _sources[source.entity] = source;

  @visibleForTesting
  void unregisterSource(MirrorEntity entity) => _sources.remove(entity);

  Future<void> init() async {
    if (_messages != null) return;
    if (!await _link.isAvailable()) return;
    _messages = _link.messages.listen(_onMessage);
    // A drained write is the phone's own change to a mirrored scope, which is
    // the trigger that keeps a watch in a pocket current without asking.
    _applied = SyncManager.instance.onApplied.listen((_) => nudge());
  }

  Future<void> dispose() async {
    await _messages?.cancel();
    await _applied?.cancel();
    _messages = null;
    _applied = null;
    forget();
  }

  /// Forget every watch's scope without dropping the link, so a sign-out stops
  /// this phone fetching for a watch whose credentials just died. The
  /// subscription stays: a watch still paired reports again on its next wake.
  void forget() {
    _coalesce?.cancel();
    _coalesce = null;
    _markedAt = null;
    _pending.clear();
    _scopes.clear();
  }

  /// Re-push what a watch is showing, after the phone learned something new.
  void nudge() {
    for (final entry in _scopes.entries) {
      _mark(entry.key, entry.value);
    }
    _schedule();
  }

  void _onMessage(WearLinkMessage message) {
    final nodeId = message.nodeId;
    if (nodeId == null || nodeId != pairedNode) return;
    switch (message.path) {
      case WearMirrorService.scopeReportPath:
      case WearMirrorService.mirrorRequestPath:
        final report = MirrorScopeReport.fromJson(message.data);
        // A request may arrive carrying nothing useful — a watch with nothing
        // open. The last good report is a better answer than none.
        final scope = report.isEmpty ? _scopes[nodeId] : report;
        if (scope == null || scope.isEmpty) return;
        _scopes[nodeId] = scope;
        _mark(nodeId, scope);
        _schedule();
    }
  }

  /// Every path one scope needs.
  void _mark(String nodeId, MirrorScopeReport report) {
    final scopes = <MirrorScope>{
      for (final source in _sources.values)
        if (source.keyOf(report) case final key?)
          (entity: source.entity, key: key),
    };
    if (scopes.isEmpty) return;
    _pending.putIfAbsent(nodeId, () => {}).addAll(scopes);
  }

  void _schedule() {
    if (_pending.isEmpty) return;
    final since = _markedAt;
    if (since != null && DateTime.now().difference(since) >= _coalesceCeiling) {
      unawaited(_flush());
      return;
    }
    _markedAt ??= DateTime.now();
    _coalesce?.cancel();
    _coalesce = Timer(_coalesceWindow, () => unawaited(_flush()));
  }

  Future<void> _flush() async {
    _coalesce?.cancel();
    _coalesce = null;
    _markedAt = null;
    final work = Map.of(_pending);
    _pending.clear();
    for (final entry in work.entries) {
      if (!_scopes.containsKey(entry.key)) continue;
      for (final scope in entry.value) {
        await _send(entry.key, scope);
      }
    }
  }

  Future<void> _send(String nodeId, MirrorScope scope) async {
    final rows = await _rowsFor(scope);
    if (rows == null) return;
    await _link.stream(
      _mirror.pathFor(scope.entity, scope.key),
      _mirror.snapshot(rows, capturedAt: DateTime.now()),
      nodeId: nodeId,
    );
  }

  /// What is queued for one watch, before any of it has been fetched.
  @visibleForTesting
  Set<MirrorScope> debugPendingFor(String nodeId) =>
      _pending[nodeId] ?? const {};

  /// Send what is queued now, without waiting out the coalescing window.
  @visibleForTesting
  Future<void> debugFlush() => _flush();

  /// Fetch on the watch's behalf — including for something the phone is not
  /// showing, which is the point: a phone that never opened it holds nothing
  /// to send. It spends the good radio to spare the small battery, and warms
  /// its own cache doing it.
  ///
  /// Null on a failed leg: a snapshot that could not be fetched is one the
  /// watch fetches for itself, so nothing is sent rather than something empty.
  Future<List<Map<String, dynamic>>?> _rowsFor(MirrorScope scope) async {
    final source = _sources[scope.entity];
    if (source == null) return null;
    try {
      return await source.fetch(scope.key);
    } catch (_) {
      return null;
    }
  }
}
