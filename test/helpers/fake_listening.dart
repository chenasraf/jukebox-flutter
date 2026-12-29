import 'dart:async';

import 'package:jukebox/player/listening_report.dart';
import 'package:jukebox/player/listening_sync.dart';

/// A [ListeningQueue] held in memory, online or not as a test sets it.
class FakeListeningQueue implements ListeningQueue {
  @override
  bool online = true;

  final queued = <ListeningReport>[];

  @override
  bool hasQueued({int? episodeId}) =>
      queued.any((r) => episodeId == null || r.episodeId == episodeId);

  @override
  void enqueue(ListeningReport report) => queued.add(report);
}

/// A periodic timer a test fires by hand.
class ManualTimer implements Timer {
  ManualTimer(this._tick);

  final void Function(Timer timer) _tick;
  bool _active = true;
  int _fired = 0;

  void fire() {
    if (!_active) return;
    _fired++;
    _tick(this);
  }

  @override
  void cancel() => _active = false;

  @override
  bool get isActive => _active;

  @override
  int get tick => _fired;
}
