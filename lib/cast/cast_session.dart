import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:jukebox_core/models/podcast.dart';
import 'package:jukebox_core/services/diagnostic_log.dart';

import 'package:jukebox/cast/cast_client.dart';
import 'package:jukebox/cast/cast_engine.dart';
import 'package:jukebox/cast/cast_failure.dart';
import 'package:jukebox/player/audio_engine.dart';
import 'package:jukebox/player/player_controller.dart';

/// Where casting stands, for the cast button and the picker.
enum CastPhase {
  /// No session, and none has ended since the app started.
  idle,

  /// A session is being set up with a device.
  connecting,

  /// A session is up, with nothing playing or paused on it.
  connected,
  playing,
  paused,

  /// The last session ended.
  disconnected,
}

/// Why the cast button can't be used for what is queued.
enum CastBlock { youTube }

/// The app's casting: finds devices, keeps the session with one, and while
/// it is up routes the player onto the receiver, so everything that drives
/// or reads the player — Now Playing, the mini player, the lock screen,
/// listening reports — works on the TV the way it does on the phone. When
/// the session ends, playback comes back to the phone, paused where the TV
/// was.
class CastSession extends ChangeNotifier {
  CastSession({
    required this.client,
    required this.player,
    required CastEngine Function() createEngine,
    bool Function(PodcastEpisode episode)? isYouTube,
    this.onFailure,
    this.connectTimeout = const Duration(seconds: 30),
  }) : _createEngine = createEngine,
       _isYouTube = isYouTube ?? ((_) => false) {
    _subscriptions.addAll([
      client.devicesStream.listen(_onDevices),
      client.connectionStream.listen(_onConnection),
    ]);
    player.addListener(_onPlayer);
    _devices = client.devices;
  }

  static CastSession? _instance;

  /// The app's casting, on the hosts that can cast.
  static CastSession? get maybeInstance => _instance;

  static void install(CastSession? session) => _instance = session;

  final CastClient client;
  final PlayerController player;
  final CastEngine Function() _createEngine;
  final bool Function(PodcastEpisode episode) _isYouTube;

  /// Told of every failure as it happens, for a notice outside the picker.
  final void Function(CastFailure failure)? onFailure;

  /// How long a device has to take the session before the attempt counts
  /// as failed.
  final Duration connectTimeout;
  Timer? _connectTimer;

  final List<StreamSubscription<Object?>> _subscriptions = [];
  StreamSubscription<CastFailure>? _engineFailures;
  CastEngine? _engine;
  bool _handingOver = false;

  List<CastDevice> _devices = const [];
  CastConnection _connection = CastConnection.disconnected;
  CastDevice? _device;
  CastFailure? _failure;
  CastPhase _phase = CastPhase.idle;
  bool _started = false;
  bool _ending = false;

  /// Moving the player between engines, which happens one at a time.
  Future<void> _routing = Future.value();

  List<CastDevice> get devices => _devices;
  CastPhase get phase => _phase;

  /// The device the session is with or being set up with.
  CastDevice? get device => _device;

  /// The last thing that kept casting from working, until the next attempt.
  CastFailure? get failure => _failure;

  bool get isConnected =>
      _phase == CastPhase.connected ||
      _phase == CastPhase.playing ||
      _phase == CastPhase.paused;

  /// Why what is queued can't be cast, if it can't.
  CastBlock? get block {
    final episode = player.current;
    if (episode != null && _isYouTube(episode)) return CastBlock.youTube;
    return null;
  }

  /// Starts looking for devices. Kept until it is first wanted, since on
  /// iOS looking is what asks for local network access.
  Future<void> start() async {
    if (_started) return;
    _started = true;
    try {
      await client.start();
      _onDevices(client.devices);
    } catch (e) {
      _started = false;
      DiagnosticLog.instance.warning('cast', 'Cast not started: $e');
    }
  }

  Future<void> connect(CastDevice device) async {
    if (isConnected && device == _device) return;
    _failure = null;
    _device = device;
    _setPhase(CastPhase.connecting, force: true);
    _connectTimer?.cancel();
    _connectTimer = Timer(connectTimeout, () {
      if (_phase != CastPhase.connecting) return;
      _report(CastFailure(CastProblem.connectFailed, device: device.name));
      _setPhase(CastPhase.disconnected);
    });
    final asked = await client.connect(device);
    if (!asked && _phase == CastPhase.connecting) {
      _connectTimer?.cancel();
      _report(CastFailure(CastProblem.connectFailed, device: device.name));
      _setPhase(CastPhase.disconnected);
    }
  }

  /// Ends the session; the episode comes back to the phone, paused.
  Future<void> disconnect() async {
    _ending = true;
    await client.disconnect();
  }

  void clearFailure() {
    if (_failure == null) return;
    _failure = null;
    notifyListeners();
  }

  void _onDevices(List<CastDevice> devices) {
    _devices = List.unmodifiable(devices);
    notifyListeners();
  }

  void _onConnection(CastConnection connection) {
    final before = _connection;
    _connection = connection;
    // A session that fails to start can go straight from nothing to
    // nothing, which still answers the attempt.
    final attemptEnded =
        connection == CastConnection.disconnected &&
        _phase == CastPhase.connecting;
    if (connection == before && !attemptEnded) return;
    if (connection != CastConnection.connecting) _connectTimer?.cancel();
    switch (connection) {
      case CastConnection.connecting:
        _device = client.connectedDevice ?? _device;
        _setPhase(CastPhase.connecting);
      case CastConnection.connected:
        _device = client.connectedDevice ?? _device;
        _ending = false;
        _failure = null;
        _setPhase(CastPhase.connected);
        _route(_toReceiver);
      case CastConnection.disconnected:
        final wasUp = before == CastConnection.connected;
        final asked = _ending;
        _ending = false;
        if (wasUp && !asked) {
          _report(const CastFailure(CastProblem.sessionDropped));
        } else if (!wasUp && !asked) {
          _report(
            CastFailure(CastProblem.connectFailed, device: _device?.name),
          );
        }
        _setPhase(CastPhase.disconnected);
        _route(_toPhone);
    }
  }

  void _route(Future<void> Function() step) {
    _routing = _routing.then((_) => step()).catchError((Object e) {
      DiagnosticLog.instance.warning('cast', 'Routing failed: $e');
    });
  }

  Future<void> _toReceiver() async {
    if (_connection != CastConnection.connected || _engine != null) return;
    final engine = _createEngine();
    _engine = engine;
    _engineFailures = engine.failures.listen(_report);
    // The receiver takes the episode paused and is then told to play; the
    // phase follows once the hand-over is done, not that step in between.
    _handingOver = true;
    try {
      await player.routeTo(engine);
    } finally {
      _handingOver = false;
    }
    _onPlayer();
  }

  Future<void> _toPhone() async {
    final engine = _engine;
    if (engine == null) return;
    _engine = null;
    await player.routeHome();
    await _engineFailures?.cancel();
    _engineFailures = null;
    await engine.dispose();
  }

  void _report(CastFailure failure) {
    _failure = failure;
    notifyListeners();
    onFailure?.call(failure);
  }

  void _onPlayer() {
    if (_handingOver) return;
    if (_connection != CastConnection.connected || _engine == null) return;
    if (!identical(player.engine, _engine)) return;
    final loaded =
        player.current != null &&
        !player.failed &&
        player.status != EngineStatus.idle;
    _setPhase(
      !loaded
          ? CastPhase.connected
          : player.isPlaying
          ? CastPhase.playing
          : CastPhase.paused,
    );
  }

  void _setPhase(CastPhase phase, {bool force = false}) {
    if (phase == _phase && !force) return;
    _phase = phase;
    notifyListeners();
  }

  /// Waits for the player to finish moving between engines.
  @visibleForTesting
  Future<void> get settled => _routing;

  @override
  void dispose() {
    for (final s in _subscriptions) {
      s.cancel();
    }
    _engineFailures?.cancel();
    _connectTimer?.cancel();
    player.removeListener(_onPlayer);
    if (identical(_instance, this)) _instance = null;
    super.dispose();
  }
}
