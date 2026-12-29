import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:jukebox_core/utils/platform_info.dart';

/// Whether this device is on a network downloads may use when they are held
/// to Wi-Fi.
abstract class NetworkGate {
  /// Whether holding downloads to Wi-Fi means anything here: on a desktop
  /// every network counts.
  bool get applies;

  Future<bool> onWifi();

  /// Each time the answer to [onWifi] changes.
  Stream<bool> get wifiChanges;
}

class ConnectivityNetworkGate implements NetworkGate {
  ConnectivityNetworkGate({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  @override
  bool get applies => PlatformInfo.isMobile;

  static bool _isWifi(List<ConnectivityResult> results) =>
      results.contains(ConnectivityResult.wifi) ||
      results.contains(ConnectivityResult.ethernet);

  @override
  Future<bool> onWifi() async {
    try {
      return _isWifi(await _connectivity.checkConnectivity());
    } catch (_) {
      // No reading to go by: held to Wi-Fi, it waits rather than spending
      // mobile data.
      return false;
    }
  }

  @override
  Stream<bool> get wifiChanges =>
      _connectivity.onConnectivityChanged.map(_isWifi).distinct();
}
