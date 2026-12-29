import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/services/cert_trust_service.dart';
import 'package:jukebox_wear/src/shell/wear_rail.dart';
import 'package:jukebox_wear/src/shell/wear_shell.dart';
import 'package:jukebox_wear/src/wear_shape.dart';

/// The rail is the only thing that names a page, so a page that does not reach
/// it has no title at all.
void main() {
  setUp(() {
    WearShape.markFrom(['round']);
    AuthService.instance.isUnauthorized.value = false;
    CertTrustService.instance.reportReachable();
  });

  tearDown(() {
    AuthService.instance.isUnauthorized.value = false;
    CertTrustService.instance.reportReachable();
  });

  Future<void> pump(WidgetTester tester) async {
    tester.view.physicalSize = const Size(450, 450);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: WearShell()));
    await tester.pumpAndSettle();
  }

  Finder inRail(String text) =>
      find.descendant(of: find.byType(WearRail), matching: find.text(text));

  testWidgets('the shell opens on home', (tester) async {
    await pump(tester);

    expect(inRail(m.wear.home), findsOneWidget);
    expect(find.text(m.wear.homeEmpty), findsOneWidget);
  });

  testWidgets('each page is named by the rail', (tester) async {
    await pump(tester);

    for (final title in [m.wear.home, m.wear.account]) {
      expect(
        inRail(title),
        findsOneWidget,
        reason: 'the rail should name the page as "$title"',
      );
      await tester.fling(
        find.byType(PageView).first,
        const Offset(-300, 0),
        1000,
      );
      await tester.pumpAndSettle();
    }
  });

  testWidgets('a rejected credential takes the rail line', (tester) async {
    await pump(tester);
    expect(find.byKey(const ValueKey('degraded-line')), findsNothing);

    // Nothing else about the shell changes when a 401 lands, so this is the
    // whole trigger.
    AuthService.instance.isUnauthorized.value = true;
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('degraded-line')), findsOneWidget);
    expect(find.text(m.common.sessionExpiredTitle), findsOneWidget);
  });

  testWidgets('the state is washed, not merely written', (tester) async {
    // Worn without one, a 9pt line reads as another label rather than a state.
    // The gradient is the fix for the hard chord a flat fill cuts across a
    // round screen, so it is the wash's shape as much as its presence.
    Finder wash() => find.descendant(
      of: find.byType(WearRail),
      matching: find.byWidgetPredicate(
        (w) =>
            w is DecoratedBox &&
            (w.decoration as BoxDecoration).gradient != null,
      ),
    );

    await pump(tester);
    expect(wash(), findsNothing);

    AuthService.instance.isUnauthorized.value = true;
    await tester.pumpAndSettle();

    expect(wash(), findsOneWidget);
  });

  testWidgets('the line is a signpost to the account page', (tester) async {
    await pump(tester);
    AuthService.instance.isUnauthorized.value = true;
    await tester.pumpAndSettle();
    expect(inRail(m.wear.account), findsNothing);

    await tester.tap(find.byKey(const ValueKey('degraded-line')));
    await tester.pumpAndSettle();

    // The rail names the page under it, so this is the pager having moved —
    // and it moved to the page holding *Set up again*, not into a pairing flow.
    expect(inRail(m.wear.account), findsOneWidget);
    expect(find.text(m.wear.setUpAgain), findsOneWidget);
  });

  testWidgets('a refused certificate takes it too', (tester) async {
    await pump(tester);
    expect(find.byKey(const ValueKey('degraded-line')), findsNothing);

    CertTrustService.instance.reportUntrusted('cloud.example');
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('degraded-line')), findsOneWidget);
    expect(find.text(m.wear.certUntrustedShort), findsOneWidget);
  });

  testWidgets('and yields the line to a rejected credential', (tester) async {
    // One line, two states. The credential wins: renewing is one tap against a
    // phone that already holds the answer, and trusting the server would not
    // make a password the server rejects good again.
    await pump(tester);
    CertTrustService.instance.reportUntrusted('cloud.example');
    AuthService.instance.isUnauthorized.value = true;
    await tester.pumpAndSettle();

    expect(find.text(m.common.sessionExpiredTitle), findsOneWidget);
    expect(find.text(m.wear.certUntrustedShort), findsNothing);
  });
}
