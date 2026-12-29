import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';
import '../theme/app_theme.dart';
import 'form_factor.dart';

/// Width of the desktop modal — sized to the phone form factor so a
/// phone-shaped layout doesn't stretch awkwardly across a 1600px monitor.
const double _kModalMaxWidth = 480;

/// Height cap for the desktop modal — prevents the dialog from sprawling
/// vertically on tall displays. The Scaffold inside scrolls if its content
/// would overflow.
const double _kModalMaxHeight = 720;

/// Route for a page that is phone-shaped on every form factor. A narrow
/// window gets a standard full-screen `MaterialPageRoute`. A wide one presents
/// the page as a centered, constrained dialog so the layout doesn't have to
/// fill the entire window. Use with `Navigator.push` /
/// `Navigator.pushReplacement` exactly like a MaterialPageRoute.
Route<T> adaptiveModalRoute<T>(BuildContext context, Widget child) {
  if (!isWideWindow(context)) {
    return MaterialPageRoute<T>(builder: (_) => child);
  }
  return PageRouteBuilder<T>(
    opaque: false,
    barrierColor: Colors.black.withValues(alpha: 0.45),
    barrierDismissible: true,
    barrierLabel: m.common.cancel,
    fullscreenDialog: true,
    transitionDuration: const Duration(milliseconds: 180),
    reverseTransitionDuration: const Duration(milliseconds: 140),
    pageBuilder: (_, _, _) => _ModalFrame(child: child),
    transitionsBuilder: (_, anim, _, c) => FadeTransition(
      opacity: anim,
      child: ScaleTransition(
        scale: Tween<double>(
          begin: 0.985,
          end: 1,
        ).animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
        child: c,
      ),
    ),
  );
}

/// Whether the page at [context] was opened by [adaptiveModalRoute] as a
/// dialog rather than a full page. A dialog closes with ✕ where a page goes
/// back, and the route, not the current width, decides which: the window can
/// be resized after the page opened.
bool presentedAsDialog(BuildContext context) =>
    switch (ModalRoute.of(context)) {
      PageRouteBuilder(fullscreenDialog: true) => true,
      _ => false,
    };

/// Centers the child page inside a width/height cap so the desktop dialog
/// looks like a phone screen floating over the dimmed app. SafeArea keeps the
/// modal clear of any desktop window decorations.
class _ModalFrame extends StatelessWidget {
  final Widget child;

  const _ModalFrame({required this.child});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: _kModalMaxWidth,
            maxHeight: _kModalMaxHeight,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(SurfaceRadius.menu),
            child: child,
          ),
        ),
      ),
    );
  }
}
