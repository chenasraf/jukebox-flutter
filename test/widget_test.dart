import 'package:flutter_test/flutter_test.dart';

import 'package:jukebox/main.dart';
import 'package:jukebox/views/login/login_view.dart';

void main() {
  testWidgets('App renders login view', (WidgetTester tester) async {
    await tester.pumpWidget(const JukeboxApp());
    // Scoped to the login view: the macOS title bar above the app names it too.
    expect(
      find.descendant(
        of: find.byType(LoginView),
        matching: find.text('Jukebox'),
      ),
      findsOneWidget,
    );
    expect(find.text('Connect'), findsOneWidget);
  });
}
