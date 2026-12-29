import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jukebox_core/services/prefs_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('plugins.it_nomads.com/flutter_secure_storage');
  final store = <String, String>{};
  final prefs = PrefsService.instance;

  setUp(() {
    store.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          final args = (call.arguments as Map?) ?? const {};
          switch (call.method) {
            case 'readAll':
              return Map<String, String>.from(store);
            case 'read':
              return store[args['key'] as String];
            case 'write':
              store[args['key'] as String] = args['value'] as String;
              return null;
            case 'delete':
              store.remove(args['key'] as String);
              return null;
            case 'deleteAll':
              store.clear();
              return null;
            case 'containsKey':
              return store.containsKey(args['key'] as String);
          }
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('the watch poll interval only takes the offered values', () async {
    await prefs.setWearPollSeconds(30);
    expect(prefs.wearPollSeconds, 30);

    await prefs.setWearPollSeconds(7);
    expect(prefs.wearPollSeconds, 30);
  });

  test('settings survive a reload', () async {
    await prefs.setThemeMode('dark');
    await prefs.setWearCrownTurnsPages(true);
    await prefs.setLastSeenOnboardingVersion('0.1.0');

    await prefs.load();

    expect(prefs.themeMode, 'dark');
    expect(prefs.wearCrownTurnsPages, isTrue);
    expect(prefs.lastSeenOnboardingVersion, '0.1.0');
  });

  test('clear puts every setting back to its default', () async {
    await prefs.setThemeMode('dark');
    await prefs.setWearPollSeconds(120);
    await prefs.setNavButton('podcasts', main: true, value: 'none');

    await prefs.clear();

    expect(prefs.themeMode, isNull);
    expect(prefs.wearPollSeconds, 60);
    expect(prefs.navMainButton('podcasts'), 'action');
    expect(store, isEmpty);
  });
}
