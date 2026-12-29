import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/services/prefs_service.dart';
import 'package:jukebox/views/settings/settings_view.dart';

import '../helpers/test_app.dart';

void main() {
  Future<void> pumpSettings(WidgetTester tester, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      wrapForTest(
        ChangeNotifierProvider<PrefsService>.value(
          value: PrefsService.instance,
          child: const SettingsView(),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets('a wide window opens the first section beside the sections', (
    tester,
  ) async {
    await pumpSettings(tester, const Size(1400, 900));

    expect(find.text(m.settings.generalSection), findsOneWidget);
    expect(find.text(m.settings.notificationsSection), findsOneWidget);
    // General is on show without anything being picked first.
    expect(find.text(m.settings.language), findsOneWidget);
  });

  testWidgets('picking a section swaps what is beside them', (tester) async {
    await pumpSettings(tester, const Size(1400, 900));

    await tester.tap(find.text(m.settings.diagnostics.title));
    await tester.pumpAndSettle();

    expect(find.text(m.settings.language), findsNothing);
  });

  testWidgets('a narrow window keeps the sections a list of screens', (
    tester,
  ) async {
    await pumpSettings(tester, const Size(400, 800));

    expect(find.text(m.settings.generalSection), findsOneWidget);
    // Nothing is open beside the list; a section is a screen you go to.
    expect(find.text(m.settings.language), findsNothing);
  });

  group('search', () {
    Finder richText(String text) => find.text(text, findRichText: true);

    Future<void> search(WidgetTester tester, String text) async {
      await tester.enterText(find.byType(TextField), text);
      await tester.pumpAndSettle();
    }

    testWidgets('finds a setting by its name', (tester) async {
      await pumpSettings(tester, const Size(400, 800));

      await search(tester, 'theme color');

      expect(richText(m.settings.useServerThemeColor), findsOneWidget);
      expect(richText(m.settings.language), findsNothing);
    });

    testWidgets('says so when nothing matches', (tester) async {
      await pumpSettings(tester, const Size(400, 800));

      await search(tester, 'zzqx');

      expect(find.text(m.settings.searchEmpty), findsOneWidget);
    });

    testWidgets('on a wide window the heading opens the page and ends the '
        'search', (tester) async {
      await pumpSettings(tester, const Size(1400, 900));
      await search(tester, 'language');

      expect(richText(m.settings.language), findsOneWidget);

      await tester.tap(find.text(m.settings.generalSection).last);
      await tester.pumpAndSettle();

      expect(find.text('language'), findsNothing);
      expect(richText(m.settings.language), findsOneWidget);
      expect(find.text(m.settings.theme, findRichText: true), findsOneWidget);
    });
  });
}
