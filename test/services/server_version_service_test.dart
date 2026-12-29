import 'package:flutter_test/flutter_test.dart';
import 'package:jukebox_core/services/server_version_service.dart';
import 'package:jukebox_core/utils/version.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final service = ServerVersionService.instance;

  tearDown(service.clear);

  group('isServerJukeboxVersion', () {
    test('compares against the published version', () {
      service.debugSeed(jukeboxVersion: Version.parse('0.3.1'));

      expect(isServerJukeboxVersion('>=', '0.3.0'), isTrue);
      expect(isServerJukeboxVersion('>=', '0.3.1'), isTrue);
      expect(isServerJukeboxVersion('>', '0.3.1'), isFalse);
      expect(isServerJukeboxVersion('<', '0.4.0'), isTrue);
      expect(isServerJukeboxVersion('==', '0.3.1'), isTrue);
    });

    test('fails closed while the version is unknown', () {
      for (final op in ['>=', '>', '<', '<=', '==', '!=']) {
        expect(isServerJukeboxVersion(op, '0.1.0'), isFalse, reason: op);
      }
    });
  });

  group('jukeboxInstalled', () {
    test('is unknown until the server has been asked', () {
      expect(service.jukeboxInstalled, isNull);
    });

    test('holds what the server said', () {
      service.debugSeed(jukeboxInstalled: false);
      expect(service.jukeboxInstalled, isFalse);

      service.debugSeed(jukeboxInstalled: true);
      expect(service.jukeboxInstalled, isTrue);
    });

    test('is forgotten on clear', () {
      service.debugSeed(
        jukeboxVersion: Version.parse('0.1.0'),
        jukeboxInstalled: true,
      );

      service.clear();

      expect(service.jukeboxInstalled, isNull);
      expect(service.jukeboxVersion, isNull);
    });
  });
}
