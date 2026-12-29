import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/services/cert_trust_service.dart';
import 'package:jukebox_core/sync/sync_manager.dart';
import 'package:jukebox_core/utils/text_direction.dart';

import '../wear_shape.dart';
import '../widgets/wear_ink.dart';
import '../widgets/wear_metrics.dart';
import '../widgets/wear_page_bars.dart';
import '../widgets/wear_surfaces.dart';

/// What the rail says you are looking at.
typedef RailTitle = ({String label, IconData icon, Color color});

/// The page's name, sync, the page indicator and — when one stands — the
/// state that is degrading the watch.
///
/// A rejected credential washes the rail and takes the line under the title.
/// The rail listens for that itself, since a 401 changes nothing else the
/// shell draws.
class WearRail extends StatelessWidget {
  final RailTitle title;
  final int page;
  final int pages;

  /// What the rail occupies — a *minimum*, not a fixed height, so a larger
  /// system font grows the rail rather than overflowing it.
  final double baseHeight;

  /// Where the notice line points. Tapping it is a page turn, not the repair
  /// itself: the line is a signpost, and what answers it is a full-size button
  /// beside the identity it concerns.
  final VoidCallback? onNotice;

  const WearRail({
    super.key,
    required this.title,
    required this.page,
    required this.pages,
    required this.baseHeight,
    this.onNotice,
  });

  /// Two states can take the line, and neither arrives through anything the
  /// shell draws: a 401 produces no data, and a refused certificate produces
  /// the same nothing one layer lower. The rail listens for both itself.
  ///
  /// The credential wins when both stand. It is the shorter road back — a
  /// renewal is one tap against a phone already holding the answer — and a
  /// credential the server rejects is not made good by trusting the server.
  ///
  /// A redirected server ranks last: it only shows on a write that reached the
  /// server, which neither of the others lets happen. Where the redirect names
  /// the server's new address, tapping the line moves the watch onto it.
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<bool>(
    valueListenable: AuthService.instance.isUnauthorized,
    builder: (context, unauthorized, _) => ValueListenableBuilder<String?>(
      valueListenable: CertTrustService.instance.untrustedHost,
      builder: (context, untrusted, _) =>
          ValueListenableBuilder<ServerRedirect?>(
            valueListenable: AuthService.instance.serverRedirect,
            builder: (context, redirect, _) {
              if (unauthorized) {
                return _build(context, m.common.sessionExpiredTitle, onNotice);
              }
              if (untrusted != null) {
                return _build(context, m.wear.certUntrustedShort, onNotice);
              }
              if (redirect != null) {
                return _build(
                  context,
                  m.wear.serverMovedShort,
                  redirect.serverUrl == null
                      ? onNotice
                      : AuthService.instance.adoptRedirectedServerUrl,
                );
              }
              return _build(context, null, onNotice);
            },
          ),
    ),
  );

  Widget _build(BuildContext context, String? notice, VoidCallback? onTap) =>
      ColoredBox(color: wearGround, child: _identity(context, notice, onTap));

  /// The page, the state standing against the watch, and where you are in the
  /// pager.
  Widget _identity(BuildContext context, String? notice, VoidCallback? onTap) {
    final degraded = notice != null;
    final metrics = WearMetrics.of(context);
    // Where each line ends up, counted back from the bottom of the rail: the
    // column is bottom-aligned inside its minimum height, so the dots sit last
    // and everything else is stacked above them. The title is the line that
    // rides highest, which is where the glass has least to give.
    final titleTop =
        baseHeight -
        WearPageBars.extent -
        _dotsGap -
        metrics.railLineExtent -
        _titleExtent(context);
    return LayoutBuilder(
      builder: (context, constraints) => DecoratedBox(
        decoration: BoxDecoration(gradient: degraded ? _wash : null),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: baseHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              _bounded(
                top: titleTop,
                width: constraints.maxWidth,
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const _SyncDot(),
                    const SizedBox(width: 6),
                    Icon(title.icon, size: 12, color: title.color),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        title.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textDirection: detectTextDirection(title.label),
                        style: TextStyle(
                          fontSize: 11,
                          height: 1.1,
                          color: title.color,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: metrics.railLineExtent,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.7),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: notice == null
                      ? const SizedBox.shrink()
                      : _DegradedLine(label: notice, onTap: onTap),
                ),
              ),
              const SizedBox(height: 3),
              WearPageBars(page: page, pages: pages),
            ],
          ),
        ),
      ),
    );
  }

  /// The air above the page bars.
  static const double _dotsGap = 3;

  /// How tall the title line comes out. Its glyph does not follow the wearer's
  /// font size and its text does, so the taller of the two is the line.
  static double _titleExtent(BuildContext context) =>
      math.max(12, 11 * 1.1 * WearMetrics.scaleOf(context));

  /// Held back from the glass by however much the line's own height needs: the
  /// title rides high on a round screen, where the chord is short.
  ///
  /// [top] is how far the line's own upper edge sits from the top of the glass,
  /// and the chord there caps the width — a share of the screen alone cannot,
  /// because the rail's lines are a fixed number of pixels tall while the
  /// screen they sit on is not, so the same fraction is comfortable on a large
  /// watch and past the bezel on a small one. The cap is what makes an elided
  /// name end in an ellipsis the wearer can see rather than one drawn behind
  /// the bezel.
  Widget _bounded(Widget child, {required double top, required double width}) {
    final design = WearShape.isRound ? 0.68 : 0.92;
    return FractionallySizedBox(
      widthFactor: math.min(design, _chordFraction(top, width)),
      child: child,
    );
  }

  /// How much of [width] the glass still has at [top], as a fraction of it.
  static double _chordFraction(double top, double width) {
    if (!WearShape.isRound) return 1;
    final r = width / 2;
    final dy = (r - top).abs();
    if (dy >= r) return 0;
    return math.sqrt(1 - (dy / r) * (dy / r));
  }
}

/// Behind the whole rail, and fading out before it ends: a 9pt line needs a
/// ground under it to read as a state rather than one more label, and a flat
/// fill would meet a round screen as a hard chord under the page indicator.
const _wash = LinearGradient(
  begin: Alignment.topCenter,
  end: Alignment.bottomCenter,
  colors: [Color(0x8C2A1D1D), Color(0x8C2A1D1D), Color(0x002A1D1D)],
  stops: [0, 0.72, 1],
);

/// The state standing against the watch, on the line under the title.
///
/// The label is handed in rather than chosen here: the caller is what knows
/// which state stands, and this line's whole job is to fit one short phrase
/// into 9pt and lead somewhere. Only the account page's bodies split, those
/// being phone-length prose.
class _DegradedLine extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;

  const _DegradedLine({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      key: const ValueKey('degraded-line'),
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.lock_outline, size: 10, color: wearNoticeInk),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textDirection: detectTextDirection(label),
              style: const TextStyle(
                fontSize: 9,
                height: 1.1,
                letterSpacing: 0.4,
                fontWeight: FontWeight.w700,
                color: wearNoticeInk,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Whether the watch is holding writes, in a dot. Whether it believes it is
/// online is a different question, and only the first is something the wearer
/// can act on.
///
/// A dot and never a number: the rail's title line is the width of a wrist, and
/// a queue depth spelled out there takes the room the wearer needs to read what
/// page they are on. How many are waiting is the account page's to say, beside
/// the identity they are queued against.
class _SyncDot extends StatelessWidget {
  const _SyncDot();

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: SyncManager.instance.pendingCount,
    builder: (context, queued, _) => Container(
      width: 5,
      height: 5,
      decoration: WearSurface.indicator(
        queued > 0 ? wearQueuedInk : Theme.of(context).colorScheme.primary,
      ),
    ),
  );
}
