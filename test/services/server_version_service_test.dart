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

    test('opens every gate on a development build', () {
      service.debugSeed(jukeboxVersion: Version.parse('0.0.0'));

      expect(isServerJukeboxVersion('>=', '1.0.0'), isTrue);
      expect(isServerJukeboxVersion('>=', '9.9.9'), isTrue);
      expect(isServerJukeboxVersion('<', '1.0.0'), isFalse);
    });
  });

  group('decideJukeboxSupport', () {
    JukeboxSupport decide(
      String? version, {
      bool? installed,
      bool known = true,
    }) => decideJukeboxSupport(
      known: known,
      version: Version.tryParse(version),
      installed: installed,
    );

    test('is unknown until the capabilities have been read', () {
      expect(decide(null, known: false), JukeboxSupport.unknown);
      expect(decide('1.0.0', known: false), JukeboxSupport.unknown);
    });

    test('is missing without the capability or the app', () {
      expect(decide(null), JukeboxSupport.missing);
      expect(decide(null, installed: false), JukeboxSupport.missing);
    });

    test('asks for an update when the app is there without a version', () {
      expect(decide(null, installed: true), JukeboxSupport.outdated);
    });

    test('allows everything on a development build', () {
      expect(decide('0.0.0'), JukeboxSupport.supported);
    });

    test('asks for an update before the first release', () {
      expect(decide('0.9.9'), JukeboxSupport.outdated);
      expect(decide('0.1.0'), JukeboxSupport.outdated);
    });

    test('supports the first release and anything newer', () {
      expect(decide('1.0.0'), JukeboxSupport.supported);
      expect(decide('1.0.1'), JukeboxSupport.supported);
      expect(decide('2.3.0'), JukeboxSupport.supported);
    });

    test('follows the service state', () {
      service.debugSeed(
        jukeboxVersion: Version.parse('1.2.0'),
        jukeboxInstalled: true,
        capabilitiesKnown: true,
      );
      expect(service.jukeboxSupport, JukeboxSupport.supported);

      service.clear();
      expect(service.jukeboxSupport, JukeboxSupport.unknown);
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
