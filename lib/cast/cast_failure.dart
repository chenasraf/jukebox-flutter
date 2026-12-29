import 'package:jukebox_core/i18n.dart';

/// Which of the things casting needs wasn't there.
enum CastProblem {
  /// The server has no signed links to give, so the TV has nothing it can
  /// fetch.
  serverTooOld,

  /// The server couldn't be asked for a link: offline, or it answered with
  /// an error.
  linkFailed,

  /// The receiver was handed the link and couldn't play it, which mostly
  /// means it can't reach the server from its network.
  receiverFailed,

  /// The device refused or never answered the session.
  connectFailed,

  /// The session ended without being asked to.
  sessionDropped,
}

class CastFailure implements Exception {
  final CastProblem problem;

  /// The server's host as the receiver was told to reach it.
  final String? host;

  /// The device's name, where the failure is about the device.
  final String? device;

  const CastFailure(this.problem, {this.host, this.device});

  /// What the listener reads about it: what went wrong and, where it can
  /// be told, which requirement failed.
  String get message => switch (problem) {
    CastProblem.serverTooOld => m.cast.errorServerTooOld,
    CastProblem.linkFailed => m.cast.errorLinkFailed,
    CastProblem.receiverFailed =>
      host == null || host!.isEmpty
          ? m.cast.errorReceiverFailedNoHost
          : m.cast.errorReceiverFailed(host!),
    CastProblem.connectFailed =>
      device == null || device!.isEmpty
          ? m.cast.errorConnectFailedNoDevice
          : m.cast.errorConnectFailed(device!),
    CastProblem.sessionDropped => m.cast.errorSessionDropped,
  };

  @override
  String toString() => 'CastFailure(${problem.name})';
}
