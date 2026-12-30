import 'package:flutter/foundation.dart';

import 'package:jukebox/player/playable.dart';

/// How far a swipe on Now Playing's cover has carried it towards the
/// previous or next item, so the title, colours and backdrop follow the
/// finger before the move is made.
class CoverSwipe extends ChangeNotifier {
  Playable? _toward;
  double _t = 0;

  /// The item being swiped in; null at rest.
  Playable? get toward => _toward;

  /// From 0, at rest on the current item, to 1, settled on [toward].
  double get t => _t;

  void update(Playable? toward, double t) {
    final clamped = toward == null ? 0.0 : t.clamp(0.0, 1.0);
    final next = clamped == 0 ? null : toward;
    if (identical(next, _toward) && clamped == _t) return;
    _toward = next;
    _t = clamped;
    notifyListeners();
  }
}
