import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

/// How open the phone's player is: 0 is the mini player resting above the
/// navigation, 1 is Now Playing over the whole screen, and the values between
/// follow the finger while it is dragged.
class PlayerSheetController extends ChangeNotifier
    implements ValueListenable<double> {
  PlayerSheetController({required TickerProvider vsync})
    : _motion = AnimationController(vsync: vsync) {
    _motion.addListener(notifyListeners);
  }

  final AnimationController _motion;

  /// A release faster than this, in logical pixels a second, settles the way
  /// it was flung, wherever the player was let go.
  static const double flingVelocity = 700;

  static final SpringDescription _spring = SpringDescription.withDampingRatio(
    mass: 1,
    stiffness: 420,
    ratio: 1,
  );

  /// How far the player's top edge travels between closed and open, which a
  /// drag of the finger is measured against.
  double travel = 600;

  /// Set from the platform's reduced-motion setting: the player then fades
  /// open and closed quickly instead of springing.
  bool reduceMotion = false;

  int _run = 0;

  @override
  double get value => _motion.value;

  bool get isClosed => value <= 0;
  bool get isOpen => value >= 1;

  /// Moves the player with a finger that travelled [dy] down the screen.
  void dragBy(double dy) {
    _run++;
    _motion.stop();
    if (travel <= 0) return;
    _motion.value = (value - dy / travel).clamp(0.0, 1.0);
  }

  /// Lets go of a drag released at [velocity] (logical pixels a second,
  /// positive downwards): a fling decides by its direction, a slow release by
  /// how far open the player is.
  void settle(double velocity) {
    final double target;
    if (velocity.abs() >= flingVelocity) {
      target = velocity < 0 ? 1 : 0;
    } else {
      target = value >= 0.5 ? 1 : 0;
    }
    _go(target, velocity: travel > 0 ? -velocity / travel : 0);
  }

  void open() => _go(1);

  void close() => _go(0);

  void jumpTo(double to) {
    _run++;
    _motion.stop();
    _motion.value = to.clamp(0.0, 1.0);
  }

  void _go(double target, {double velocity = 0}) {
    final run = ++_run;
    if (value == target) return;
    final TickerFuture motion;
    if (reduceMotion) {
      motion = _motion.animateTo(
        target,
        duration: const Duration(milliseconds: 150),
        curve: Curves.linear,
      );
    } else {
      motion = _motion.animateWith(
        SpringSimulation(
          _spring,
          value,
          target,
          velocity,
          tolerance: const Tolerance(distance: 0.001, velocity: 0.05),
        ),
      );
    }
    // A spring comes to rest within its tolerance of the target, not on it;
    // the player has to land exactly open or closed for the art to settle.
    motion.then((_) {
      if (run == _run) _motion.value = target;
    });
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }
}

/// Where the cover and the title sit in the mini player, in Now Playing and
/// in its compact bar, so they can be carried from one to the other while the
/// player opens.
class PlayerSheetAnchors {
  final miniCover = GlobalKey(debugLabel: 'mini cover');
  final miniTitle = GlobalKey(debugLabel: 'mini title');
  final fullCover = GlobalKey(debugLabel: 'full cover');
  final fullTitle = GlobalKey(debugLabel: 'full title');
  final compactCover = GlobalKey(debugLabel: 'compact cover');
  final compactTitle = GlobalKey(debugLabel: 'compact title');
}

/// The phone's player sheet, for the mini player and Now Playing under it.
/// Absent where Now Playing stands on its own.
class PlayerSheetScope extends InheritedWidget {
  final PlayerSheetController sheet;
  final PlayerSheetAnchors anchors;

  const PlayerSheetScope({
    super.key,
    required this.sheet,
    required this.anchors,
    required super.child,
  });

  static PlayerSheetScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PlayerSheetScope>();

  @override
  bool updateShouldNotify(PlayerSheetScope oldWidget) =>
      oldWidget.sheet != sheet || oldWidget.anchors != anchors;
}

/// Whether the cover and title are being carried between their spots, in
/// which case the copies in Now Playing stay hidden.
bool playerSheetGliding(PlayerSheetController sheet) =>
    !sheet.reduceMotion && sheet.value < 1;

/// A spot the cover or title lands in once Now Playing is open. Hidden while
/// the travelling copy is on its way, so the two never show at once.
class PlayerSheetGlideTarget extends StatelessWidget {
  final GlobalKey Function(PlayerSheetAnchors anchors) anchor;
  final Widget child;

  const PlayerSheetGlideTarget({
    super.key,
    required this.anchor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final scope = PlayerSheetScope.maybeOf(context);
    if (scope == null) return child;
    return KeyedSubtree(
      key: anchor(scope.anchors),
      child: AnimatedBuilder(
        animation: scope.sheet,
        builder: (context, child) => Opacity(
          opacity: playerSheetGliding(scope.sheet) ? 0 : 1,
          child: child,
        ),
        child: child,
      ),
    );
  }
}

/// Slides [child] down out of view and fades it as the player opens, by
/// [distance] once it is fully open, bringing it back as the player closes.
class PlayerSheetSlideAway extends StatelessWidget {
  final ValueListenable<double> sheet;
  final double distance;
  final Widget child;

  const PlayerSheetSlideAway({
    super.key,
    required this.sheet,
    required this.distance,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: sheet,
      child: child,
      builder: (context, t, child) {
        if (t <= 0) return child!;
        return IgnorePointer(
          child: Opacity(
            opacity: (1 - t).clamp(0.0, 1.0),
            child: Transform.translate(
              offset: Offset(0, distance * t),
              child: child,
            ),
          ),
        );
      },
    );
  }
}

/// Scrolls Now Playing inside the sheet. A drag down while the content is at
/// its top moves the sheet instead, closing it with the finger, and while the
/// sheet is not fully open every drag moves the sheet. Letting go settles the
/// sheet by the release's speed and direction.
class PlayerSheetScrollController extends ScrollController {
  final PlayerSheetController sheet;

  PlayerSheetScrollController(this.sheet);

  @override
  ScrollPosition createScrollPosition(
    ScrollPhysics physics,
    ScrollContext context,
    ScrollPosition? oldPosition,
  ) => _SheetScrollPosition(
    sheet: sheet,
    physics: physics,
    context: context,
    oldPosition: oldPosition,
  );
}

class _SheetScrollPosition extends ScrollPositionWithSingleContext {
  final PlayerSheetController sheet;
  bool _movingSheet = false;

  _SheetScrollPosition({
    required this.sheet,
    required super.physics,
    required super.context,
    super.oldPosition,
  });

  @override
  void applyUserOffset(double delta) {
    // Back fully open with the finger still going up: the content scrolls on
    // from there in the same drag.
    if (_movingSheet && sheet.isOpen && delta < 0) _movingSheet = false;
    final pullingDownAtTop = delta > 0 && pixels <= minScrollExtent;
    if (_movingSheet || pullingDownAtTop || !sheet.isOpen) {
      _movingSheet = true;
      sheet.dragBy(delta);
      return;
    }
    super.applyUserOffset(delta);
  }

  @override
  void goBallistic(double velocity) {
    if (!_movingSheet) {
      super.goBallistic(velocity);
      return;
    }
    _movingSheet = false;
    // A scroll velocity counts content moving up; the sheet's counts the
    // finger moving down.
    sheet.settle(-velocity);
    super.goBallistic(0);
  }
}
