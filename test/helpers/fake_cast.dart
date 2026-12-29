import 'dart:async';

import 'package:jukebox/cast/cast_client.dart';

/// A [CastClient] with no network: it records what it was asked and answers
/// the way a receiver would, or the way a test tells it to.
class FakeCastClient implements CastClient {
  final _devices = StreamController<List<CastDevice>>.broadcast(sync: true);
  final _connection = StreamController<CastConnection>.broadcast(sync: true);
  final _status = StreamController<CastMediaStatus?>.broadcast(sync: true);
  final _position = StreamController<Duration>.broadcast(sync: true);

  final loads =
      <({CastMedia media, Duration start, bool autoplay, double rate})>[];
  final seeks = <Duration>[];
  final rates = <double>[];
  int starts = 0;
  int plays = 0;
  int pauses = 0;
  int stops = 0;
  int disconnects = 0;

  /// What [connect] answers.
  bool acceptConnect = true;

  /// Whether the receiver takes a load: true answers with the media paused
  /// or playing, false with an error, null with nothing at all.
  bool? receiverLoads = true;

  List<CastDevice> _list = const [];
  CastConnection _state = CastConnection.disconnected;
  CastDevice? _connected;
  CastMediaStatus? _last;

  @override
  bool get supported => true;

  @override
  Future<void> start() async => starts++;

  void found(List<CastDevice> devices) {
    _list = devices;
    _devices.add(devices);
  }

  /// The session moves to [state], as the SDK reports it.
  void session(CastConnection state, {CastDevice? device}) {
    _state = state;
    _connected = state == CastConnection.disconnected
        ? null
        : device ?? _connected;
    _connection.add(state);
  }

  void status(CastMediaStatus? status) {
    _last = status;
    _status.add(status);
  }

  void position(Duration at) => _position.add(at);

  /// The receiver reports the media it holds as [state].
  void report(
    CastPlayerState state, {
    CastIdleReason reason = CastIdleReason.none,
  }) => status(
    CastMediaStatus(
      state: state,
      idleReason: reason,
      contentId: loads.isEmpty ? null : loads.last.media.contentId,
      duration: loads.isEmpty ? null : loads.last.media.duration,
    ),
  );

  @override
  List<CastDevice> get devices => _list;
  @override
  Stream<List<CastDevice>> get devicesStream => _devices.stream;
  @override
  CastConnection get connection => _state;
  @override
  Stream<CastConnection> get connectionStream => _connection.stream;
  @override
  CastDevice? get connectedDevice => _connected;
  @override
  CastMediaStatus? get mediaStatus => _last;
  @override
  Stream<CastMediaStatus?> get mediaStatusStream => _status.stream;
  @override
  Stream<Duration> get positionStream => _position.stream;

  @override
  Future<bool> connect(CastDevice device) async {
    if (!acceptConnect) return false;
    session(CastConnection.connecting, device: device);
    return true;
  }

  @override
  Future<void> disconnect() async {
    disconnects++;
    session(CastConnection.disconnected);
  }

  @override
  Future<void> load(
    CastMedia media, {
    Duration start = Duration.zero,
    bool autoplay = false,
    double rate = 1,
  }) async {
    loads.add((media: media, start: start, autoplay: autoplay, rate: rate));
    switch (receiverLoads) {
      case true:
        report(CastPlayerState.loading);
        report(autoplay ? CastPlayerState.playing : CastPlayerState.paused);
      case false:
        report(CastPlayerState.loading);
        report(CastPlayerState.idle, reason: CastIdleReason.error);
      case null:
        break;
    }
  }

  @override
  Future<void> play() async {
    plays++;
    report(CastPlayerState.playing);
  }

  @override
  Future<void> pause() async {
    pauses++;
    report(CastPlayerState.paused);
  }

  @override
  Future<void> seek(Duration position) async => seeks.add(position);

  @override
  Future<void> setRate(double rate) async => rates.add(rate);

  @override
  Future<void> stop() async {
    stops++;
    report(CastPlayerState.idle, reason: CastIdleReason.cancelled);
  }
}
