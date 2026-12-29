import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:jukebox/widgets/context_menu.dart';

import '../helpers/test_app.dart';

/// The labels of the open menu's entries, top to bottom.
List<String> _menuLabels(WidgetTester tester) => [
  for (final item in tester.widgetList<PopupMenuItem<int>>(
    find.byType(PopupMenuItem<int>),
  ))
    tester
        .widget<Text>(
          find.descendant(of: find.byWidget(item), matching: find.byType(Text)),
        )
        .data!,
];

Future<void> _rightClick(WidgetTester tester, Finder finder) async {
  await tester.tap(
    finder,
    buttons: kSecondaryMouseButton,
    kind: PointerDeviceKind.mouse,
  );
  await tester.pumpAndSettle();
}

/// Every row and tile has one menu, reached by long-press, right-click or its
/// ⋮, and it is the same menu every way.
void main() {
  group('A row with a menu', () {
    late List<String> picked;

    List<ContextMenuAction> actions() => [
      ContextMenuAction(
        icon: Icons.edit_outlined,
        label: 'Edit',
        onSelected: () => picked.add('Edit'),
      ),
      ContextMenuAction(
        icon: Icons.delete_outline,
        label: 'Delete',
        destructive: true,
        onSelected: () => picked.add('Delete'),
      ),
    ];

    setUp(() => picked = []);

    testWidgets('opens it on long-press and runs the entry picked', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapForTest(
          ContextMenuArea(actions: actions, child: const Text('Row')),
        ),
      );

      await tester.longPress(find.text('Row'));
      await tester.pumpAndSettle();
      expect(_menuLabels(tester), ['Edit', 'Delete']);

      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(picked, ['Delete']);
      expect(find.byType(PopupMenuItem<int>), findsNothing);
    });

    testWidgets('opens it on right-click', (tester) async {
      await tester.pumpWidget(
        wrapForTest(
          ContextMenuArea(actions: actions, child: const Text('Row')),
        ),
      );

      await _rightClick(tester, find.text('Row'));
      expect(_menuLabels(tester), ['Edit', 'Delete']);
    });

    testWidgets('leaves long-press alone where it does something else', (
      tester,
    ) async {
      await tester.pumpWidget(
        wrapForTest(
          ContextMenuArea(
            actions: actions,
            longPress: false,
            child: const Text('Row'),
          ),
        ),
      );

      await tester.longPress(find.text('Row'));
      await tester.pumpAndSettle();
      expect(find.byType(PopupMenuItem<int>), findsNothing);

      await _rightClick(tester, find.text('Row'));
      expect(_menuLabels(tester), ['Edit', 'Delete']);
    });

    testWidgets('opens the same menu from its ⋮', (tester) async {
      await tester.pumpWidget(wrapForTest(ContextMenuButton(actions: actions)));

      await tester.tap(find.byIcon(Icons.more_vert));
      await tester.pumpAndSettle();
      expect(_menuLabels(tester), ['Edit', 'Delete']);
    });
  });

  group('A tile that a long-press lifts for dragging', () {
    late List<String> events;

    Widget tile() => wrapForTest(
      Center(
        child: DraggableWithMenu<int>(
          data: 1,
          feedback: const SizedBox(width: 40, height: 40),
          actions: () => [
            ContextMenuAction(
              icon: Icons.edit_outlined,
              label: 'Edit',
              onSelected: () => events.add('edit'),
            ),
          ],
          onDragStarted: () => events.add('start'),
          onDragEnd: () => events.add('end'),
          onDragCanceled: () => events.add('cancel'),
          child: const SizedBox(width: 100, height: 100, child: Text('Tile')),
        ),
      ),
    );

    setUp(() => events = []);

    testWidgets('opens its menu when put back down in place', (tester) async {
      await tester.pumpWidget(tile());

      await tester.longPress(find.text('Tile'));
      await tester.pumpAndSettle();

      expect(events, ['start', 'cancel']);
      expect(_menuLabels(tester), ['Edit']);
    });

    testWidgets('moves without a menu when dragged away', (tester) async {
      await tester.pumpWidget(tile());

      final gesture = await tester.startGesture(
        tester.getCenter(find.text('Tile')),
      );
      await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
      await gesture.moveBy(const Offset(0, 80));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();

      expect(events, ['start', 'end']);
      expect(find.byType(PopupMenuItem<int>), findsNothing);
    });
  });

  testWidgets('A lifted tile its screen swaps for a placeholder still opens '
      'its menu when put back down', (tester) async {
    var lifted = false;
    await tester.pumpWidget(
      wrapForTest(
        Center(
          child: StatefulBuilder(
            builder: (context, setState) => lifted
                ? const SizedBox(width: 100, height: 100)
                : DraggableWithMenu<int>(
                    data: 1,
                    feedback: const SizedBox(width: 40, height: 40),
                    actions: () => [
                      ContextMenuAction(
                        icon: Icons.edit_outlined,
                        label: 'Edit',
                        onSelected: () {},
                      ),
                    ],
                    onDragStarted: () => setState(() => lifted = true),
                    onDragEnd: () {},
                    onDragCanceled: () => setState(() => lifted = false),
                    child: const SizedBox(
                      width: 100,
                      height: 100,
                      child: Text('Tile'),
                    ),
                  ),
          ),
        ),
      ),
    );

    await tester.longPress(find.text('Tile'));
    await tester.pumpAndSettle();

    expect(lifted, isFalse);
    expect(_menuLabels(tester), ['Edit']);
  });

  testWidgets('A lifted tile its screen swaps for a placeholder keeps the '
      'order it was dragged into', (tester) async {
    var lifted = false;
    final events = <String>[];
    await tester.pumpWidget(
      wrapForTest(
        Center(
          child: StatefulBuilder(
            builder: (context, setState) => lifted
                ? const SizedBox(width: 100, height: 100)
                : DraggableWithMenu<int>(
                    data: 1,
                    feedback: const SizedBox(width: 40, height: 40),
                    actions: () => [],
                    onDragStarted: () => setState(() => lifted = true),
                    onDragEnd: () => events.add('end'),
                    onDragCanceled: () => events.add('cancel'),
                    child: const SizedBox(
                      width: 100,
                      height: 100,
                      child: Text('Tile'),
                    ),
                  ),
          ),
        ),
      ),
    );

    final gesture = await tester.startGesture(
      tester.getCenter(find.text('Tile')),
    );
    await tester.pump(kLongPressTimeout + const Duration(milliseconds: 50));
    await gesture.moveBy(const Offset(0, 80));
    await tester.pump();
    await gesture.up();
    await tester.pumpAndSettle();

    expect(events, ['end']);
  });

  group('a long-press set to something other than the menu', () {
    Future<List<String>> pumpArea(WidgetTester tester, String choice) async {
      final ran = <String>[];
      await tester.pumpWidget(
        wrapForTest(
          ContextMenuArea(
            actions: () => [
              ContextMenuAction(
                icon: Icons.edit,
                label: 'Edit',
                onSelected: () => ran.add('menu edit'),
              ),
            ],
            onLongPress: gestureActionFor(
              choice,
              actions: () => const [],
              others: {'select': (_, _) => ran.add('select')},
              fallback: (_, _) => ran.add('open'),
            ),
            child: const SizedBox(width: 200, height: 80, child: Text('Tile')),
          ),
        ),
      );
      return ran;
    }

    testWidgets('runs that action instead', (tester) async {
      final ran = await pumpArea(tester, 'select');

      await tester.longPress(find.text('Tile'));
      await tester.pumpAndSettle();

      expect(ran, ['select']);
      expect(find.byType(PopupMenuItem<int>), findsNothing);
    });

    testWidgets('falls back where the action is not on offer', (tester) async {
      final ran = await pumpArea(tester, 'edit');

      await tester.longPress(find.text('Tile'));
      await tester.pumpAndSettle();

      expect(ran, ['open']);
    });

    testWidgets('does nothing when set to nothing, and right-click still '
        'opens the menu', (tester) async {
      final ran = await pumpArea(tester, 'none');

      await tester.longPress(find.text('Tile'));
      await tester.pumpAndSettle();
      expect(ran, isEmpty);
      expect(find.byType(PopupMenuItem<int>), findsNothing);

      await _rightClick(tester, find.text('Tile'));
      expect(_menuLabels(tester), ['Edit']);
    });
  });
}
