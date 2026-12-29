import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jukebox_core/services/prefs_service.dart';
import 'package:jukebox_wear/src/shell/wear_rail.dart';
import 'package:jukebox_wear/src/shell/wear_shell.dart';
import 'package:jukebox_wear/src/wear_shape.dart';
import 'package:jukebox_wear/src/widgets/focus_list.dart';

/// What a page remembers while the wearer is looking at another one.
///
/// A `PageView` builds only the page on screen, so a page swiped away is torn
/// down and rebuilt from nothing on the way back. On a wrist that costs more
/// than on a phone: the way back to where you were is a swipe *through* the
/// pages that just forgot themselves, and there is no scrollbar to re-find your
/// place with.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const secureStorage = MethodChannel(
    'plugins.it_nomads.com/flutter_secure_storage',
  );
  const pathProvider = MethodChannel('plugins.flutter.io/path_provider');

  late Directory dir;
  final storage = <String, String>{};

  setUp(() async {
    WearShape.markFrom(const ['round']);
    storage.clear();
    dir = await Directory.systemTemp.createTemp('wear_page_state_test');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(pathProvider, (call) async => dir.path);
    messenger.setMockMethodCallHandler(secureStorage, (call) async {
      final args = (call.arguments as Map?) ?? const {};
      return switch (call.method) {
        'read' => storage[args['key'] as String],
        'write' => storage[args['key'] as String] = args['value'] as String,
        'readAll' => Map<String, String>.from(storage),
        _ => null,
      };
    });
    await PrefsService.instance.load();
  });

  tearDown(() async {
    await dir.delete(recursive: true);
  });

  Future<void> pumpShell(WidgetTester tester) async {
    tester.view.physicalSize = const Size(450, 450);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: WearShell()));
    await tester.pumpAndSettle();
  }

  /// Which page the shell is on, read off the rail — a page type cannot say,
  /// since more than one is mounted now.
  int page(WidgetTester tester) =>
      tester.widget<WearRail>(find.byType(WearRail, skipOffstage: false)).page;

  /// Swipe the pager one page along. From the middle of the screen, so the
  /// exit strip on the leading edge never sees it.
  Future<void> turnPage(WidgetTester tester, {required bool forward}) async {
    await tester.flingFrom(
      const Offset(225, 225),
      Offset(forward ? -150 : 150, 0),
      800,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a list comes back where it was left, not at the top', (
    tester,
  ) async {
    await pumpShell(tester);
    await turnPage(tester, forward: true);
    expect(page(tester), 1);

    final list = tester.state<SnapFocusListState>(
      find.byType(SnapFocusList).first,
    );
    // The page's own controller, held across the round trip: if the page were
    // torn down this would be disposed and have no clients to answer with.
    final scroll = list.widget.controller;
    list.step(1);
    await tester.pumpAndSettle();
    final offset = scroll.offset;
    expect(offset, greaterThan(0));

    await turnPage(tester, forward: false);
    expect(page(tester), 0);
    await turnPage(tester, forward: true);

    expect(scroll.hasClients, isTrue, reason: 'the page survived the trip');
    expect(scroll.offset, closeTo(offset, 1));
  });
}
