import 'package:jukebox/cast/cast_client.dart';

/// The Cast client in a build with no Google Cast SDK, which is proprietary
/// and has no FLOSS equivalent: it reports casting unsupported, so the app
/// shows no cast button rather than one that can't find anything.
///
/// Copied over lib/cast/chrome_cast_client.dart by tool/fdroid/apply.sh,
/// alongside the removal of flutter_chrome_cast from pubspec.yaml.
class ChromeCastClient implements CastClient {
  @override
  bool get supported => false;

  @override
  Future<void> start() async {}

  @override
  List<CastDevice> get devices => const [];

  @override
  Stream<List<CastDevice>> get devicesStream => const Stream.empty();

  @override
  CastConnection get connection => CastConnection.disconnected;

  @override
  Stream<CastConnection> get connectionStream => const Stream.empty();

  @override
  CastDevice? get connectedDevice => null;

  @override
  CastMediaStatus? get mediaStatus => null;

  @override
  Stream<CastMediaStatus?> get mediaStatusStream => const Stream.empty();

  @override
  Stream<Duration> get positionStream => const Stream.empty();

  @override
  Future<bool> connect(CastDevice device) async => false;

  @override
  Future<void> disconnect() async {}

  @override
  Future<void> load(
    CastMedia media, {
    Duration start = Duration.zero,
    bool autoplay = false,
    double rate = 1,
  }) async {}

  @override
  Future<void> play() async {}

  @override
  Future<void> pause() async {}

  @override
  Future<void> seek(Duration position) async {}

  @override
  Future<void> setRate(double rate) async {}

  @override
  Future<void> stop() async {}

  Future<void> dispose() async {}
}
