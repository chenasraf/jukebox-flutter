import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jukebox/utils/form_factor.dart';
import 'package:jukebox/widgets/sort_picker.dart';

import '../helpers/test_app.dart';

const _options = <SortOption>[
  (key: 'newest', label: 'Newest first'),
  (key: 'oldest', label: 'Oldest first'),
  (key: 'title_asc', label: 'Title A–Z'),
  (key: 'title_desc', label: 'Title Z–A'),
  (key: 'custom', label: 'Custom'),
];

void main() {
  setUp(() => InputKindService.instance.debugForced = InputKind.touch);
  tearDown(() => InputKindService.instance.debugForced = null);

  Future<List<String?>> pumpButton(
    WidgetTester tester,
    Size size, {
    required List<SortOption> options,
    required String selected,
    Alignment at = Alignment.topRight,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final picked = <String?>[];
    await tester.pumpWidget(
      wrapForTest(
        Align(
          alignment: at,
          child: SortButton(
            options: options,
            selected: selected,
            onSorted: picked.add,
          ),
        ),
      ),
    );
    return picked;
  }

  Future<void> open(WidgetTester tester) async {
    await tester.tap(find.byIcon(Icons.sort));
    await tester.pumpAndSettle();
  }

  /// A sheet spans the screen, so its rows start by the left edge; a popover
  /// hangs from the button at the right.
  bool spansScreen(WidgetTester tester, String label) =>
      tester.getTopLeft(find.text(label)).dx < 100;

  testWidgets('the button names the current sort before it opens', (
    tester,
  ) async {
    await pumpButton(
      tester,
      const Size(400, 800),
      options: _options,
      selected: 'newest',
    );

    final button = tester.widget<IconButton>(find.byType(IconButton));
    expect(button.tooltip, endsWith('Newest first'));
  });

  testWidgets('from a button at the top, a narrow touch screen drops the '
      'options from the top', (tester) async {
    final picked = await pumpButton(
      tester,
      const Size(400, 800),
      options: _options,
      selected: 'custom',
    );
    await open(tester);

    expect(find.byType(BottomSheet), findsNothing);
    expect(spansScreen(tester, 'Custom'), isTrue);
    expect(tester.getTopLeft(find.text('Custom')).dy, lessThan(400));
    for (final option in _options) {
      expect(find.text(option.label), findsOneWidget);
    }
    expect(find.byIcon(Icons.check), findsOneWidget);

    await tester.tap(find.text('Newest first'));
    await tester.pumpAndSettle();

    expect(picked, ['newest']);
  });

  testWidgets('from a button at the bottom, it rises from the bottom', (
    tester,
  ) async {
    await pumpButton(
      tester,
      const Size(400, 800),
      options: _options,
      selected: 'custom',
      at: Alignment.bottomRight,
    );
    await open(tester);

    expect(find.byType(BottomSheet), findsOneWidget);
  });

  testWidgets('with a pointer, even a narrow window hangs the options from '
      'the button', (tester) async {
    InputKindService.instance.debugForced = InputKind.pointer;
    await pumpButton(
      tester,
      const Size(400, 800),
      options: _options,
      selected: 'custom',
    );
    await open(tester);

    expect(find.byType(BottomSheet), findsNothing);
    expect(spansScreen(tester, 'Custom'), isFalse);
  });

  testWidgets('a wide window hangs the options from the button', (
    tester,
  ) async {
    final picked = await pumpButton(
      tester,
      const Size(1200, 800),
      options: _options,
      selected: 'newest',
    );
    await open(tester);

    expect(find.byType(BottomSheet), findsNothing);
    expect(tester.getTopLeft(find.text('Title A–Z')).dx, greaterThan(800));

    await tester.tap(find.text('Title Z–A'));
    await tester.pumpAndSettle();

    expect(picked, ['title_desc']);
  });

  testWidgets('picking the current sort again changes nothing', (tester) async {
    final picked = await pumpButton(
      tester,
      const Size(400, 800),
      options: _options,
      selected: 'custom',
    );
    await open(tester);

    await tester.tap(find.text('Custom'));
    await tester.pumpAndSettle();

    expect(picked, isEmpty);
  });
}
