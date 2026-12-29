import 'package:flutter_test/flutter_test.dart';
import 'package:jukebox_core/services/wear_mirror_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final mirror = WearMirrorService.instance;
  const things = MirrorEntity('things');
  final landed = <int, List<Map<String, dynamic>>>{};

  Map<String, dynamic> snapshotOf(
    List<Map<String, dynamic>> rows, {
    DateTime? capturedAt,
  }) => mirror.snapshot(
    rows,
    capturedAt: capturedAt ?? DateTime.fromMillisecondsSinceEpoch(1000),
  );

  setUp(() async {
    await mirror.clear();
    landed.clear();
    mirror.registerLander(things, (key, rows) {
      landed[key] = rows;
      return true;
    });
  });

  tearDown(() => mirror.unregisterLander(things));

  group('paths', () {
    test('a path round-trips to the scope it addresses', () {
      final path = mirror.pathFor(things, 4);

      expect(path, '/mirror/things/4');
      expect(mirror.scopeOf(path), (entity: things, key: 4));
    });

    test('control and credential traffic is not a mirror path', () {
      expect(mirror.scopeOf(WearMirrorService.scopeReportPath), isNull);
      expect(mirror.scopeOf('/creds'), isNull);
      expect(mirror.scopeOf('/mirror/things'), isNull);
      expect(mirror.scopeOf('/mirror/things/all'), isNull);
    });

    test('an entity this build does not know is not landed', () {
      final landedUnknown = mirror.land(
        '/mirror/unknown/1',
        snapshotOf([
          {'id': 1},
        ]),
      );

      expect(landedUnknown, isFalse);
      expect(mirror.lastCapturedAt, isNull);
    });
  });

  group('landing', () {
    test('rows land through the registered lander', () {
      final ok = mirror.land(
        mirror.pathFor(things, 4),
        snapshotOf([
          {'id': 1},
          {'id': 2},
        ]),
      );

      expect(ok, isTrue);
      expect(landed[4], [
        {'id': 1},
        {'id': 2},
      ]);
    });

    test('a malformed payload lands nothing rather than half of it', () {
      final ok = mirror.land(mirror.pathFor(things, 4), {
        WearMirrorService.capturedAtKey: 1000,
        WearMirrorService.rowsKey: [
          {'id': 1},
          'not a row',
        ],
      });

      expect(ok, isFalse);
      expect(landed, isEmpty);
      expect(mirror.lastCapturedAt, isNull);
    });

    test('rows the lander refuses are not recorded as landed', () {
      mirror.registerLander(things, (_, _) => false);

      final ok = mirror.land(
        mirror.pathFor(things, 4),
        snapshotOf([
          {'id': 1},
        ]),
      );

      expect(ok, isFalse);
      expect(mirror.capturedAt(things, 4), isNull);
    });

    test('landing notifies, so a page can re-read what arrived', () {
      var notified = 0;
      void listener() => notified++;
      mirror.addListener(listener);
      addTearDown(() => mirror.removeListener(listener));

      mirror.land(mirror.pathFor(things, 4), snapshotOf(const []));

      expect(notified, 1);
    });
  });

  group('capturedAt', () {
    test('records when each snapshot was taken, not when it arrived', () {
      final taken = DateTime.fromMillisecondsSinceEpoch(5000);
      mirror.land(
        mirror.pathFor(things, 4),
        snapshotOf(const [], capturedAt: taken),
      );

      expect(mirror.capturedAt(things, 4), taken);
      expect(mirror.capturedAt(things, 5), isNull);
    });

    test('the newest wins, whatever order the scopes arrive in', () {
      final newer = DateTime.fromMillisecondsSinceEpoch(9000);
      final older = DateTime.fromMillisecondsSinceEpoch(3000);
      mirror.land(
        mirror.pathFor(things, 1),
        snapshotOf(const [], capturedAt: newer),
      );
      mirror.land(
        mirror.pathFor(things, 2),
        snapshotOf(const [], capturedAt: older),
      );

      expect(mirror.lastCapturedAt, newer);
    });

    test('nothing landed reads as nothing landed, not as long ago', () {
      expect(mirror.lastCapturedAt, isNull);
    });
  });

  group('scope report', () {
    test('round-trips through json and compares by value', () {
      const report = MirrorScopeReport({'library': 3});

      expect(MirrorScopeReport.fromJson(report.toJson()), report);
      expect(report['library'], 3);
      expect(report.isEmpty, isFalse);
      expect(const MirrorScopeReport().isEmpty, isTrue);
    });
  });
}
