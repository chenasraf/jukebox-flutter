import 'dart:ui' show lerpDouble;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/player_view_model.dart';
import 'package:jukebox/views/player/player_controls.dart';

/// A spot a [GlidePaint] reads, moved by [shift] for one carried off its
/// resting place while the copy travels.
typedef GlideSpot = (GlobalKey key, Offset shift);

/// Paints onto the canvas given where its spots are, returning the rects it
/// drew its main parts in.
typedef GlidePainter = List<Rect> Function(Canvas canvas, List<Rect?> spots);

/// Paints with [painter] given where [spots] are on screen right now, in its
/// own coordinates, null for one not laid out. Reading them as it paints, and
/// again whenever [repaint] fires, lets a copy follow live state (the playing
/// position) and land exactly on spots wherever the page has put them.
/// Paint only: it takes no taps, which the real controls at either end keep.
class GlidePaint extends LeafRenderObjectWidget {
  final List<GlideSpot> spots;
  final GlidePainter painter;
  final Listenable? repaint;

  const GlidePaint({
    super.key,
    required this.spots,
    required this.painter,
    this.repaint,
  });

  @override
  RenderObject createRenderObject(BuildContext context) =>
      RenderGlidePaint(spots, painter, repaint);

  @override
  void updateRenderObject(BuildContext context, RenderObject renderObject) =>
      (renderObject as RenderGlidePaint)
        ..spots = spots
        ..painter = painter
        ..repaint = repaint;
}

class RenderGlidePaint extends RenderBox {
  List<GlideSpot> _spots;
  GlidePainter _painter;
  Listenable? _repaint;

  /// What the last paint drew, in this box's coordinates.
  List<Rect> get painted => _painted;
  List<Rect> _painted = const [];

  RenderGlidePaint(this._spots, this._painter, this._repaint);

  set spots(List<GlideSpot> value) {
    _spots = value;
    markNeedsPaint();
  }

  set painter(GlidePainter value) {
    _painter = value;
    markNeedsPaint();
  }

  set repaint(Listenable? value) {
    if (value == _repaint) return;
    if (attached) _repaint?.removeListener(markNeedsPaint);
    _repaint = value;
    if (attached) _repaint?.addListener(markNeedsPaint);
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _repaint?.addListener(markNeedsPaint);
  }

  @override
  void detach() {
    _repaint?.removeListener(markNeedsPaint);
    super.detach();
  }

  @override
  bool get sizedByParent => true;

  @override
  Size computeDryLayout(BoxConstraints constraints) => constraints.biggest;

  @override
  bool hitTestSelf(Offset position) => false;

  @override
  void paint(PaintingContext context, Offset offset) {
    final origin = localToGlobal(Offset.zero);
    Rect? spot(GlideSpot s) {
      final box = s.$1.currentContext?.findRenderObject();
      if (box is! RenderBox || !box.attached || !box.hasSize) return null;
      return ((box.localToGlobal(Offset.zero) - origin) & box.size).shift(s.$2);
    }

    final canvas = context.canvas;
    canvas.save();
    canvas.translate(offset.dx, offset.dy);
    _painted = _painter(canvas, [for (final s in _spots) spot(s)]);
    canvas.restore();
  }
}

/// How one end of a progress copy looks: a seek bar's slider, whose track
/// runs inside it, with a thumb and times; or a thin line that fills its box.
class GlideProgressEnd {
  final GlideSpot bar;
  final bool slider;

  /// The seek bar's elapsed and remaining times, painted with the thumb.
  final GlideSpot? elapsed;
  final GlideSpot? remaining;

  const GlideProgressEnd.line(this.bar)
    : slider = false,
      elapsed = null,
      remaining = null;

  const GlideProgressEnd.slider(this.bar, {this.elapsed, this.remaining})
    : slider = true;
}

/// The playing position travelling from one progress bar to another: its
/// track moves and stretches between theirs [t] of the way, filled to the
/// live position, with the seek bar's thumb and times shown at [extras].
/// Draws the track and the played part of it.
Widget glideProgress({
  Key? key,
  required PlayerController player,
  required GlideProgressEnd from,
  required GlideProgressEnd to,
  required double t,
  required double extras,
  required ThemeData theme,
  required TextDirection direction,
}) {
  final slider = from.slider ? from : to;
  final color = theme.colorScheme.primary;
  final labelStyle = PlayerSeekBar.labelStyle(theme);
  return GlidePaint(
    key: key,
    repaint: player.position,
    spots: [from.bar, to.bar, ?slider.elapsed, ?slider.remaining],
    painter: (canvas, spots) {
      final a = spots[0];
      final b = spots[1];
      if (a == null || b == null) return const [];
      Rect track(Rect box, bool isSlider) => isSlider ? seekTrackIn(box) : box;
      final line = Rect.lerp(track(a, from.slider), track(b, to.slider), t)!;
      final alpha = lerpDouble(
        from.slider ? 0.25 : 0.2,
        to.slider ? 0.25 : 0.2,
        t,
      )!;
      final radius = Radius.circular(line.height / 2);
      canvas.drawRRect(
        RRect.fromRectAndRadius(line, radius),
        Paint()..color = color.withValues(alpha: alpha),
      );
      final view = PlayerViewModel.of(player, player.position.value);
      final progress = (view.progress ?? 0).clamp(0.0, 1.0);
      final filled = line.width * progress;
      final rtl = direction == TextDirection.rtl;
      final played = rtl
          ? Rect.fromLTRB(
              line.right - filled,
              line.top,
              line.right,
              line.bottom,
            )
          : Rect.fromLTRB(line.left, line.top, line.left + filled, line.bottom);
      canvas.drawRRect(
        RRect.fromRectAndRadius(played, radius),
        Paint()..color = color,
      );
      if (extras > 0) {
        canvas.drawCircle(
          Offset(rtl ? played.left : played.right, line.center.dy),
          6,
          Paint()..color = color.withValues(alpha: extras),
        );
        void label(Rect? at, String text) {
          if (at == null) return;
          final painter = TextPainter(
            text: TextSpan(
              text: text,
              style: labelStyle?.copyWith(
                color: labelStyle.color?.withValues(
                  alpha: (labelStyle.color?.a ?? 1) * extras,
                ),
              ),
            ),
            textDirection: direction,
          )..layout();
          painter.paint(canvas, at.topLeft);
          painter.dispose();
        }

        if (spots.length > 2) label(spots[2], view.elapsedLabel);
        if (spots.length > 3) label(spots[3], view.remainingLabel);
      }
      return [line, played];
    },
  );
}

/// How one end of an icon copy looks.
class GlideIconEnd {
  final GlideSpot spot;
  final double iconSize;
  final Color color;

  /// The colour of the round button behind the icon, if it has one.
  final Color? fill;

  const GlideIconEnd(
    this.spot, {
    required this.iconSize,
    required this.color,
    this.fill,
  });
}

/// A button's icon travelling from one spot to another [t] of the way: it
/// moves and grows between theirs, its colour blending, and a round
/// background swelling in or out where one end has it. [label] draws the
/// number on a skip button, sized to the icon. Draws the button's box.
Widget glideIcon({
  Key? key,
  required GlideIconEnd from,
  required GlideIconEnd to,
  required double t,
  required IconData Function() icon,
  Listenable? repaint,
  String? label,
}) {
  return GlidePaint(
    key: key,
    repaint: repaint,
    spots: [from.spot, to.spot],
    painter: (canvas, spots) {
      final a = spots[0];
      final b = spots[1];
      if (a == null || b == null) return const [];
      final at = Rect.lerp(a, b, t)!;
      final fillFrom = from.fill ?? to.fill?.withValues(alpha: 0);
      final fillTo = to.fill ?? from.fill?.withValues(alpha: 0);
      final fill = Color.lerp(fillFrom, fillTo, t);
      if (fill != null && fill.a > 0) {
        canvas.drawCircle(
          at.center,
          at.shortestSide / 2,
          Paint()..color = fill,
        );
      }
      final size = lerpDouble(from.iconSize, to.iconSize, t)!;
      final color = Color.lerp(from.color, to.color, t)!;
      paintIconGlyph(canvas, icon(), size, color, at.center);
      if (label != null) {
        final number = TextPainter(
          text: TextSpan(
            text: label,
            style: TextStyle(
              fontSize: size * 0.3,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          textDirection: TextDirection.ltr,
          textScaler: TextScaler.noScaling,
        )..layout();
        number.paint(
          canvas,
          at.center +
              Offset(0, size * 0.04) -
              Offset(number.width / 2, number.height / 2),
        );
        number.dispose();
      }
      return [at];
    },
  );
}

/// Paints [icon]'s glyph [size] across, centred on [center].
void paintIconGlyph(
  Canvas canvas,
  IconData icon,
  double size,
  Color color,
  Offset center,
) {
  final glyph = TextPainter(
    text: TextSpan(
      text: String.fromCharCode(icon.codePoint),
      style: TextStyle(
        inherit: false,
        fontFamily: icon.fontFamily,
        package: icon.fontPackage,
        fontFamilyFallback: icon.fontFamilyFallback,
        fontSize: size,
        height: 1,
        color: color,
      ),
    ),
    textDirection: TextDirection.ltr,
  )..layout();
  glyph.paint(canvas, center - Offset(glyph.width / 2, glyph.height / 2));
  glyph.dispose();
}
