import 'package:flutter_test/flutter_test.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/services/wear_mirror_service.dart';
import 'package:jukebox_core/services/wear_pairing.dart';

void main() {
  const credentials = NextcloudCredentials(
    serverUrl: 'https://cloud.example',
    loginName: 'ada',
    appPassword: 'secret',
  );

  test('a grant survives the round trip whole', () {
    const sent = WearPairingGrant(
      credentials: credentials,
      certPins: {
        'cloud.example': ['AA:BB'],
      },
      scope: MirrorScopeReport({'library': 9}),
    );

    final received = WearPairingGrant.fromJson(sent.toJson());

    expect(received, isNotNull);
    expect(received!.credentials.serverUrl, 'https://cloud.example');
    expect(received.credentials.loginName, 'ada');
    expect(received.credentials.appPassword, 'secret');
    expect(received.certPins, {
      'cloud.example': ['AA:BB'],
    });
    expect(received.scope, const MirrorScopeReport({'library': 9}));
  });

  test('a scope-less grant is still a grant', () {
    const sent = WearPairingGrant(credentials: credentials, certPins: {});

    final received = WearPairingGrant.fromJson(sent.toJson());

    expect(received, isNotNull);
    expect(received!.scope.isEmpty, isTrue);
  });

  test('a payload with no credential is refused rather than half-applied', () {
    expect(WearPairingGrant.fromJson({'scope': <String, dynamic>{}}), isNull);
    expect(WearPairingGrant.fromJson({'credentials': 'nonsense'}), isNull);
    expect(
      WearPairingGrant.fromJson({
        'credentials': {'serverUrl': 'https://cloud.example'},
      }),
      isNull,
    );
  });

  test('an empty app password is refused, not stored', () {
    expect(
      WearPairingGrant.fromJson({
        'credentials': {
          'serverUrl': 'https://cloud.example',
          'loginName': 'ada',
          'appPassword': '',
        },
      }),
      isNull,
    );
  });

  test('pins of an unexpected shape are dropped, not fatal', () {
    final received = WearPairingGrant.fromJson({
      'credentials': credentials.toJson(),
      'certPins': {
        'cloud.example': ['AA:BB'],
        'broken.example': 'not-a-list',
      },
    });

    expect(received, isNotNull);
    expect(received!.certPins, {
      'cloud.example': ['AA:BB'],
    });
  });

  test('a refusal names the one condition the watch cannot infer', () {
    expect(
      WearPairingRefusal.fromJson(WearPairingRefusal.signedOut.toJson()),
      WearPairingRefusal.signedOut,
    );
    expect(WearPairingRefusal.fromJson(const {}), isNull);
    expect(WearPairingRefusal.fromJson(const {'reason': 'later'}), isNull);
  });

  test('paths are the pair both devices agree on across releases', () {
    expect(WearPairing.requestPath, '/pairing/request');
    expect(WearPairing.grantPath, '/pairing/grant');
    expect(WearPairing.refusalPath, '/pairing/refusal');
    expect(WearPairing.statePath, '/pairing/state');
  });

  group('the published pairing', () {
    test('names the granted watch', () {
      expect(
        WearPairingState.fromJson(
          const WearPairingState(nodeId: 'watch-1').toJson(),
        ).nodeId,
        'watch-1',
      );
    });

    test('says nobody rather than saying nothing', () {
      // The distinction the whole design rests on: a phone that has unpaired
      // publishes this, and it is not the same as no item at all.
      expect(
        WearPairingState.fromJson(const WearPairingState().toJson()).nodeId,
        isNull,
      );
      expect(WearPairingState.fromJson(const {'nodeId': ''}).nodeId, isNull);
      expect(WearPairingState.fromJson(const {}).nodeId, isNull);
    });
  });
}
