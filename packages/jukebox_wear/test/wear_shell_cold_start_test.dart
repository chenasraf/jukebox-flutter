import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jukebox_wear/src/services/wear_deep_link.dart';
import 'package:jukebox_wear/src/shell/wear_rail.dart';
import 'package:jukebox_wear/src/shell/wear_shell.dart';
import 'package:jukebox_wear/src/wear_shape.dart';

/// What the watch opens on, and how soon.
void main() {
  setUp(() => WearShape.markFrom(['round']));

  tearDown(WearDeepLink.instance.take);

  Future<void> launch(WidgetTester tester) async {
    tester.view.physicalSize = const Size(450, 450);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: WearShell()));
  }

  testWidgets('the first frame is the pager, on its first page', (
    tester,
  ) async {
    await launch(tester);

    // No settle: a cold start has nothing to wait on before it draws.
    final rail = tester.widget<WearRail>(find.byType(WearRail));
    expect(rail.page, 0);
    expect(rail.pages, 2);
  });

  testWidgets('a launch link is spent on opening, not left to replay', (
    tester,
  ) async {
    WearDeepLink.instance.markFrom(['round', 'jukebox://home']);
    expect(WearDeepLink.instance.pending, isNotNull);

    await launch(tester);

    expect(WearDeepLink.instance.pending, isNull);
    expect(tester.widget<WearRail>(find.byType(WearRail)).page, 0);
  });
}
