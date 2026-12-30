import 'dart:async';

import 'package:flutter_chrome_cast/flutter_chrome_cast.dart';

import 'package:jukebox_core/utils/platform_info.dart';

import 'package:jukebox/cast/cast_client.dart';

/// [CastClient] over the Google Cast SDK (`flutter_chrome_cast`): the Cast
/// Application Framework on Android and the Google Cast SDK on iOS, talking
/// to Google's Default Media Receiver.
///
/// tool/fdroid/apply.sh copies fdroid/chrome_cast_client.dart over this file
/// for the FLOSS build, which carries no Google Cast SDK.
class ChromeCastClient implements CastClient {
  @override
  bool get supported => PlatformInfo.isMobile && !PlatformInfo.isWatch;

  bool _started = false;
  final _connection = StreamController<CastConnection>.broadcast();
  CastConnection _last = CastConnection.disconnected;
  StreamSubscription<GoogleCastSession?>? _session;

  @override
  Future<void> start() async {
    if (_started || !supported) return;
    const appId = GoogleCastDiscoveryCriteria.kDefaultApplicationId;
    final GoogleCastOptions options = PlatformInfo.isIOS
        ? IOSGoogleCastOptions(
            GoogleCastDiscoveryCriteriaInitialize.initWithApplicationID(appId),
          )
        : GoogleCastOptionsAndroid(appId: appId);
    await GoogleCastContext.instance.setSharedInstanceWithOptions(options);
    _started = true;
    _session = GoogleCastSessionManager.instance.currentSessionStream.listen((
      session,
    ) {
      final next = _map(session?.connectionState);
      if (next == _last) return;
      _last = next;
      _connection.add(next);
    });
    await GoogleCastDiscoveryManager.instance.startDiscovery();
  }

  static CastConnection _map(GoogleCastConnectState? state) => switch (state) {
    GoogleCastConnectState.connecting => CastConnection.connecting,
    GoogleCastConnectState.connected => CastConnection.connected,
    _ => CastConnection.disconnected,
  };

  static CastDevice _device(GoogleCastDevice d) =>
      CastDevice(id: d.deviceID, name: d.friendlyName, model: d.modelName);

  @override
  List<CastDevice> get devices => _started
      ? [
          for (final d in GoogleCastDiscoveryManager.instance.devices)
            _device(d),
        ]
      : const [];

  @override
  Stream<List<CastDevice>> get devicesStream => _started
      ? GoogleCastDiscoveryManager.instance.devicesStream.map(
          (list) => [for (final d in list) _device(d)],
        )
      : const Stream.empty();

  @override
  CastConnection get connection => _last;

  @override
  Stream<CastConnection> get connectionStream => _connection.stream;

  @override
  CastDevice? get connectedDevice {
    if (!_started) return null;
    final device = GoogleCastSessionManager.instance.currentSession?.device;
    return device == null ? null : _device(device);
  }

  @override
  CastMediaStatus? get mediaStatus => _started
      ? _status(GoogleCastRemoteMediaClient.instance.mediaStatus)
      : null;

  @override
  Stream<CastMediaStatus?> get mediaStatusStream => _started
      ? GoogleCastRemoteMediaClient.instance.mediaStatusStream.map(_status)
      : const Stream.empty();

  @override
  Stream<Duration> get positionStream => _started
      ? GoogleCastRemoteMediaClient.instance.playerPositionStream
      : const Stream.empty();

  static CastMediaStatus? _status(GoggleCastMediaStatus? s) {
    if (s == null) return null;
    return CastMediaStatus(
      state: switch (s.playerState) {
        CastMediaPlayerState.playing => CastPlayerState.playing,
        CastMediaPlayerState.paused => CastPlayerState.paused,
        CastMediaPlayerState.buffering => CastPlayerState.buffering,
        CastMediaPlayerState.loading => CastPlayerState.loading,
        CastMediaPlayerState.idle ||
        CastMediaPlayerState.unknown => CastPlayerState.idle,
      },
      idleReason: switch (s.idleReason) {
        GoogleCastMediaIdleReason.finished => CastIdleReason.finished,
        GoogleCastMediaIdleReason.cancelled => CastIdleReason.cancelled,
        GoogleCastMediaIdleReason.interrupted => CastIdleReason.interrupted,
        GoogleCastMediaIdleReason.error => CastIdleReason.error,
        _ => CastIdleReason.none,
      },
      contentId: s.mediaInformation?.contentId,
      duration: s.mediaInformation?.duration,
    );
  }

  @override
  Future<bool> connect(CastDevice device) async {
    if (!_started) return false;
    for (final d in GoogleCastDiscoveryManager.instance.devices) {
      if (d.deviceID == device.id) {
        return GoogleCastSessionManager.instance.startSessionWithDevice(d);
      }
    }
    return false;
  }

  @override
  Future<void> disconnect() async {
    if (!_started) return;
    await GoogleCastSessionManager.instance.endSessionAndStopCasting();
  }

  @override
  Future<void> load(
    CastMedia media, {
    Duration start = Duration.zero,
    bool autoplay = false,
    double rate = 1,
  }) => GoogleCastRemoteMediaClient.instance.loadMedia(
    GoogleCastMediaInformation(
      contentId: media.contentId,
      contentUrl: media.url,
      contentType: media.contentType,
      streamType: media.live
          ? CastMediaStreamType.live
          : CastMediaStreamType.buffered,
      duration: media.live ? null : media.duration,
      metadata: media.video
          ? GoogleCastMovieMediaMetadata(
              title: media.title,
              subtitle: media.subtitle,
              images: [
                if (media.image case final image?) GoogleCastImage(url: image),
              ],
            )
          : GoogleCastMusicMediaMetadata(
              title: media.title,
              artist: media.subtitle,
              albumName: media.subtitle,
              images: [
                if (media.image case final image?) GoogleCastImage(url: image),
              ],
            ),
    ),
    autoPlay: autoplay,
    playPosition: start,
    playbackRate: rate,
  );

  @override
  Future<void> play() => GoogleCastRemoteMediaClient.instance.play();

  @override
  Future<void> pause() => GoogleCastRemoteMediaClient.instance.pause();

  @override
  Future<void> seek(Duration position) =>
      GoogleCastRemoteMediaClient.instance.seek(
        GoogleCastMediaSeekOption(
          position: position,
          resumeState: GoogleCastMediaResumeState.unchanged,
        ),
      );

  @override
  Future<void> setRate(double rate) =>
      GoogleCastRemoteMediaClient.instance.setPlaybackRate(rate);

  @override
  Future<void> stop() => GoogleCastRemoteMediaClient.instance.stop();

  Future<void> dispose() async {
    await _session?.cancel();
    await _connection.close();
  }
}
