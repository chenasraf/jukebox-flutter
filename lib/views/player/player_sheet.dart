import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

import 'package:jukebox/views/player/cover_swipe.dart';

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

  /// A swipe on Now Playing's cover, which the sheet's own colours and
  /// backdrop follow too.
  final coverSwipe = CoverSwipe();

  /// A release faster than this, in logical pixels a second, settles the way
  /// it was flung, wherever the player was let go. A thumb flicking the player
  /// often slows down just as it lifts, so this is kept low.
  static const double flingVelocity = 150;

  /// A slower release still carries on the way the drag went once it has
  /// moved the player this much of its travel: a short, deliberate push opens
  /// or closes it instead of falling back.
  static const double commitDistance = 0.1;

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

  // Where the player was when the drag being followed began, and which way
  // the finger last moved: a drag pulled back the other way isn't a push
  double? _dragOrigin;
  double _lastDy = 0;

  @override
  double get value => _motion.value;

  bool get isClosed => value <= 0;
  bool get isOpen => value >= 1;

  /// Moves the player with a finger that travelled [dy] down the screen.
  void dragBy(double dy) {
    _run++;
    _motion.stop();
    _dragOrigin ??= value;
    if (dy != 0) _lastDy = dy;
    if (travel <= 0) return;
    _motion.value = (value - dy / travel).clamp(0.0, 1.0);
  }

  /// Lets go of a drag released at [velocity] (logical pixels a second,
  /// positive downwards): a fling decides by its direction; a slower release
  /// by the way the drag moved the player, once it moved it far enough; a
  /// barely moved one by how far open the player is.
  void settle(double velocity) {
    final origin = _dragOrigin ?? value;
    _dragOrigin = null;
    final moved = value - origin;
    // Finger moving up opens: the last movement has to agree with the push
    final stillPushing = moved > 0 ? _lastDy < 0 : _lastDy > 0;
    _lastDy = 0;
    final double target;
    if (velocity.abs() >= flingVelocity) {
      target = velocity < 0 ? 1 : 0;
    } else if (moved.abs() >= commitDistance && stillPushing) {
      target = moved > 0 ? 1 : 0;
    } else {
      target = value >= 0.5 ? 1 : 0;
    }
    _go(target, velocity: travel > 0 ? -velocity / travel : 0);
  }

  void open() => _go(1);

  void close() => _go(0);

  void jumpTo(double to) {
    _run++;
    _dragOrigin = null;
    _motion.stop();
    _motion.value = to.clamp(0.0, 1.0);
  }

  void _go(double target, {double velocity = 0}) {
    final run = ++_run;
    _dragOrigin = null;
    if (value == target) {
      _motion.stop();
      return;
    }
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
    coverSwipe.dispose();
    super.dispose();
  }
}

/// How far a release has to have travelled for its speed to count as a
/// flick. A quick flick of the thumb covers less than the touch slop within
/// the stretch its speed is measured over, which by default makes it no flick
/// at all, and the sheet would fall back to where it started.
const double kSheetFlingDistance = 2;

/// Moves [sheet] with vertical drags on [child], a flick counting however
/// short it is.
class PlayerSheetDragArea extends StatefulWidget {
  final PlayerSheetController sheet;
  final GestureDragStartCallback? onStart;
  final Widget child;

  const PlayerSheetDragArea({
    super.key,
    required this.sheet,
    this.onStart,
    required this.child,
  });

  @override
  State<PlayerSheetDragArea> createState() => _PlayerSheetDragAreaState();
}

class _PlayerSheetDragAreaState extends State<PlayerSheetDragArea> {
  // A tap that wins over the drag cancels it too, and must not settle a
  // sheet the tap is opening.
  bool _dragging = false;

  void _end(double velocity) {
    if (!_dragging) return;
    _dragging = false;
    widget.sheet.settle(velocity);
  }

  @override
  Widget build(BuildContext context) {
    return RawGestureDetector(
      gestures: {
        VerticalDragGestureRecognizer:
            GestureRecognizerFactoryWithHandlers<VerticalDragGestureRecognizer>(
              () => VerticalDragGestureRecognizer(debugOwner: this),
              (drag) {
                drag
                  ..minFlingDistance = kSheetFlingDistance
                  // Counted from where the finger landed, so the touch slop
                  // doesn't swallow most of a short flick
                  ..dragStartBehavior = DragStartBehavior.down
                  ..onStart = ((d) {
                    _dragging = true;
                    widget.onStart?.call(d);
                  })
                  ..onUpdate = ((d) => widget.sheet.dragBy(d.delta.dy))
                  ..onEnd = ((d) => _end(d.velocity.pixelsPerSecond.dy))
                  ..onCancel = (() => _end(0));
              },
            ),
      },
      child: widget.child,
    );
  }
}

/// Where one layout of the player shows its cover, title and subtitle.
class GlideSpots {
  final GlobalKey background;
  final GlobalKey cover;
  final GlobalKey title;
  final GlobalKey subtitle;
  final GlobalKey play;
  final GlobalKey progress;
  final GlobalKey elapsed;
  final GlobalKey remaining;
  final GlobalKey previous;
  final GlobalKey next;
  final GlobalKey skipBack;
  final GlobalKey skipForward;

  GlideSpots(String name)
    : background = GlobalKey(debugLabel: '$name background'),
      cover = GlobalKey(debugLabel: '$name cover'),
      title = GlobalKey(debugLabel: '$name title'),
      subtitle = GlobalKey(debugLabel: '$name subtitle'),
      play = GlobalKey(debugLabel: '$name play'),
      progress = GlobalKey(debugLabel: '$name progress'),
      elapsed = GlobalKey(debugLabel: '$name elapsed'),
      remaining = GlobalKey(debugLabel: '$name remaining'),
      previous = GlobalKey(debugLabel: '$name previous'),
      next = GlobalKey(debugLabel: '$name next'),
      skipBack = GlobalKey(debugLabel: '$name skip back'),
      skipForward = GlobalKey(debugLabel: '$name skip forward');
}

/// Where the cover and the title sit in the mini player, in Now Playing and
/// in its compact bar, so they can be carried from one to the other while the
/// player opens or Now Playing collapses.
class PlayerSheetAnchors {
  final mini = GlideSpots('mini');
  final full = GlideSpots('full');
  final compact = GlideSpots('compact');
}

/// The spots under it register in [anchors]; with [hidden] they stay empty,
/// for a travelling copy drawn over them.
class PlayerGlideScope extends InheritedWidget {
  final PlayerSheetAnchors anchors;
  final bool hidden;

  /// Spots left showing while the rest are [hidden]: ones with nothing to
  /// travel to, which fade with the controls around them instead.
  final Set<GlobalKey> keep;

  const PlayerGlideScope({
    super.key,
    required this.anchors,
    this.hidden = false,
    this.keep = const {},
    required super.child,
  });

  static PlayerGlideScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<PlayerGlideScope>();

  @override
  bool updateShouldNotify(PlayerGlideScope oldWidget) =>
      oldWidget.anchors != anchors ||
      oldWidget.hidden != hidden ||
      !setEquals(oldWidget.keep, keep);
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

/// A spot in Now Playing the cover, title or subtitle lands in. Hidden while
/// a travelling copy is on its way to or from it, so the two never show at
/// once.
class PlayerSheetGlideTarget extends StatelessWidget {
  /// The spot it registers as; none where the key sits further in.
  final GlobalKey Function(PlayerSheetAnchors anchors)? anchor;

  /// Whether it travels from the mini player as the sheet opens. Off for a
  /// control the mini player hasn't got, which fades in with the rest.
  final bool sheetGlides;

  final Widget child;

  const PlayerSheetGlideTarget({
    super.key,
    this.anchor,
    this.sheetGlides = true,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final glide = PlayerGlideScope.maybeOf(context);
    if (glide == null) return child;
    final key = anchor?.call(glide.anchors);
    final hidden = glide.hidden && !glide.keep.contains(key);
    final sheet = sheetGlides ? PlayerSheetScope.maybeOf(context)?.sheet : null;
    Widget hide(bool hidden, Widget child) =>
        Opacity(opacity: hidden ? 0 : 1, child: child);
    return KeyedSubtree(
      key: key,
      child: sheet == null
          ? hide(hidden, child)
          : AnimatedBuilder(
              animation: sheet,
              builder: (context, child) =>
                  hide(hidden || playerSheetGliding(sheet), child!),
              child: child,
            ),
    );
  }
}

/// One thing a [GlideLayer] carries between two spots. A [size]d one is
/// drawn that wide and scaled to the spot (a cover); one without is laid
/// out at the width its spots allow, its own child already styled part way
/// between the two (a line of text).
class GlideItem {
  final GlobalKey from;
  final GlobalKey to;
  final double? size;
  final Widget child;

  /// Added to where [from] and [to] are found, for a spot that is carried
  /// off its resting place while the copy travels.
  final Offset fromShift;
  final Offset toShift;

  /// The width over height of a [size]d one at either spot, for one that
  /// changes shape on the way: a video's 16:9 picture going to a square
  /// cover.
  final double fromAspect;
  final double toAspect;

  const GlideItem({
    required this.from,
    required this.to,
    required this.child,
    this.size,
    this.fromShift = Offset.zero,
    this.toShift = Offset.zero,
    this.fromAspect = 1,
    this.toAspect = 1,
  });
}

/// The corner radius a cover drawn at [drawnAt] and scaled down to its
/// travelling size needs for its corners to come out between [from]'s and
/// [to]'s, each a radius at a size.
double scaledCoverRadius({
  required (double, double) from,
  required (double, double) to,
  required double t,
  required double drawnAt,
}) => lerpDouble(from.$1, to.$1, t)! * drawnAt / lerpDouble(from.$2, to.$2, t)!;

/// A line of the title [t] of the way from the way one spot sets it to the
/// way the other does: the size and colour blend, and the line count and
/// alignment switch at the midpoint.
class GlideText extends StatelessWidget {
  final String text;
  final TextStyle? from;
  final TextStyle? to;
  final double t;
  final int fromLines;
  final int toLines;
  final bool fromCentered;
  final bool toCentered;

  const GlideText(
    this.text, {
    super.key,
    required this.from,
    required this.to,
    required this.t,
    this.fromLines = 1,
    this.toLines = 1,
    this.fromCentered = false,
    this.toCentered = false,
  });

  @override
  Widget build(BuildContext context) {
    final first = t < 0.5;
    final centered = first ? fromCentered : toCentered;
    return Text(
      text,
      style: TextStyle.lerp(from, to, t),
      maxLines: first ? fromLines : toLines,
      overflow: TextOverflow.ellipsis,
      textAlign: centered ? TextAlign.center : null,
    );
  }
}

/// Paints [items] [t] of the way from their `from` spots to their `to` spots,
/// both read off the screen as it is laid out and painted, so they start and
/// land exactly on them, whichever way the page is laid out or scrolled.
class GlideLayer extends StatefulWidget {
  final double t;
  final List<GlideItem> items;

  const GlideLayer({super.key, required this.t, required this.items});

  @override
  State<GlideLayer> createState() => _GlideLayerState();
}

class _GlideLayerState extends State<GlideLayer> {
  final _flowKey = GlobalKey();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Flow(
        key: _flowKey,
        clipBehavior: Clip.none,
        delegate: _GlideDelegate(
          t: widget.t,
          items: widget.items,
          flowKey: _flowKey,
        ),
        children: [for (final item in widget.items) item.child],
      ),
    );
  }
}

RenderBox? _boxOf(GlobalKey key) {
  final box = key.currentContext?.findRenderObject();
  if (box is! RenderBox || !box.attached || !box.hasSize) return null;
  return box;
}

class _GlideDelegate extends FlowDelegate {
  final double t;
  final List<GlideItem> items;
  final GlobalKey flowKey;

  _GlideDelegate({required this.t, required this.items, required this.flowKey});

  @override
  BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) {
    final item = items[i];
    if (item.size case final size?) {
      final aspect = lerpDouble(item.fromAspect, item.toAspect, t)!;
      return BoxConstraints.tight(Size(size, size / aspect));
    }
    // The width each spot lets its text take, so the copy wraps and
    // ellipsizes as the spot's own text does at either end.
    double? widthAt(GlobalKey key) {
      final box = _boxOf(key)?.constraints;
      return box is BoxConstraints && box.hasBoundedWidth ? box.maxWidth : null;
    }

    final from = widthAt(item.from);
    final to = widthAt(item.to);
    if (from == null || to == null) return BoxConstraints.tight(Size.zero);
    return BoxConstraints(maxWidth: lerpDouble(from, to, t)!);
  }

  @override
  void paintChildren(FlowPaintingContext context) {
    final flow = _boxOf(flowKey);
    if (flow == null) return;
    final origin = flow.localToGlobal(Offset.zero);
    Rect? spot(GlobalKey key) {
      final box = _boxOf(key);
      if (box == null) return null;
      return (box.localToGlobal(Offset.zero) - origin) & box.size;
    }

    for (var i = 0; i < items.length; i++) {
      final item = items[i];
      final from = spot(item.from)?.shift(item.fromShift);
      final to = spot(item.to)?.shift(item.toShift);
      final drawn = context.getChildSize(i);
      if (from == null || to == null || drawn == null) continue;
      final at = Rect.lerp(from, to, t)!;
      if (item.size case final size?) {
        final scale = at.width / size;
        context.paintChild(
          i,
          transform: Matrix4.translationValues(at.left, at.top, 0)
            ..multiply(Matrix4.diagonal3Values(scale, scale, 1)),
        );
      } else {
        final topLeft = at.center - drawn.center(Offset.zero);
        context.paintChild(
          i,
          transform: Matrix4.translationValues(topLeft.dx, topLeft.dy, 0),
        );
      }
    }
  }

  @override
  bool shouldRelayout(_GlideDelegate oldDelegate) => true;

  @override
  bool shouldRepaint(_GlideDelegate oldDelegate) => true;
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
