import 'package:flutter_test/flutter_test.dart';

import 'package:jukebox/cast/cast_failure.dart';

void main() {
  test('each failure says which requirement failed', () {
    expect(
      const CastFailure(CastProblem.serverTooOld).message,
      contains('too old'),
    );
    expect(
      const CastFailure(CastProblem.linkFailed).message,
      contains('Check your connection'),
    );
    expect(
      const CastFailure(
        CastProblem.receiverFailed,
        host: 'cloud.home.lan',
      ).message,
      "The TV couldn't play the episode. It probably can't reach "
      'cloud.home.lan from its network.',
    );
    expect(
      const CastFailure(CastProblem.receiverFailed).message,
      contains('your server'),
    );
    expect(
      const CastFailure(CastProblem.connectFailed, device: 'Den').message,
      "Couldn't connect to Den.",
    );
    expect(
      const CastFailure(CastProblem.sessionDropped).message,
      contains('was lost'),
    );
  });
}
