import 'dart:async';

import 'package:device_info_plus/device_info_plus.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:floating/floating.dart';

import 'package:jukebox_core/services/diagnostic_log.dart';
import 'package:jukebox_core/utils/platform_info.dart';

import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/video_kind.dart';

/// The system's picture-in-picture, reduced to what the app asks of it, so
/// the rules for when to use it can be driven by a fake in tests.
abstract class PipPlatform {
  /// Whether this device can show the app in a picture-in-picture window.
  Future<bool> available();

  /// Has the app shrink into a picture-in-picture window when the user
  /// leaves it, or stops that.
  Future<void> setAutoEnter(bool on);

  /// Whether the app is in a picture-in-picture window, each time that
  /// changes.
  Stream<bool> get changes;
}

/// No picture-in-picture: desktop, where the window stays where it is, and
/// iOS, where `video_player` has no AVPictureInPicture of its own.
class NoPip implements PipPlatform {
  const NoPip();

  @override
  Future<bool> available() async => false;

  @override
  Future<void> setAutoEnter(bool on) async {}

  @override
  Stream<bool> get changes => const Stream.empty();
}

/// Android's picture-in-picture, through `floating` on Android 12 and later,
/// which enters it on its own as the user leaves; earlier versions have the
/// activity enter it as the user leaves, on the app's word.
class AndroidPip implements PipPlatform {
  AndroidPip({Floating? floating}) : _floating = floating ?? Floating();

  final Floating _floating;
  static const _channel = MethodChannel('dev.casraf.jukebox/pip');
  int? _sdk;

  Future<int> _sdkInt() async =>
      _sdk ??= (await DeviceInfoPlugin().androidInfo).version.sdkInt;

  @override
  Future<bool> available() => _floating.isPipAvailable;

  @override
  Future<void> setAutoEnter(bool on) async {
    if (await _sdkInt() >= 31) {
      if (on) {
        await _floating.enable(const OnLeavePiP());
      } else {
        await _floating.cancelOnLeavePiP();
      }
      return;
    }
    await _channel.invokeMethod<void>('setAutoEnter', on);
  }

  @override
  Stream<bool> get changes =>
      _floating.pipStatusStream.map((s) => s == PiPStatus.enabled);
}

PipPlatform platformPip() => PlatformInfo.isAndroid && !PlatformInfo.isWatch
    ? AndroidPip()
    : const NoPip();

/// When the app goes into picture-in-picture: as the user leaves it while a
/// video plays on this device. It says while it is in one, for the app to
/// show the video alone; a window the user closes pauses the video.
class PictureInPicture extends ChangeNotifier {
  PictureInPicture({
    required this.player,
    required this.platform,
    AppLifecycleState? Function()? lifecycle,
  }) : _lifecycle =
           lifecycle ?? (() => WidgetsBinding.instance.lifecycleState) {
    player.addListener(_sync);
    _changes = platform.changes.listen(_onChange);
    unawaited(_checkAvailable());
  }

  static PictureInPicture? _instance;
  static PictureInPicture? get maybeInstance => _instance;
  static void install(PictureInPicture pip) => _instance = pip;

  final PlayerController player;
  final PipPlatform platform;
  final AppLifecycleState? Function() _lifecycle;
  late final StreamSubscription<bool> _changes;

  bool _available = false;
  bool _autoEnter = false;
  bool _active = false;

  /// Whether this device can show a picture-in-picture window.
  bool get available => _available;

  /// Whether the app shrinks into one as the user leaves it now.
  bool get autoEnter => _autoEnter;

  /// Whether the app is in one now.
  bool get active => _active;

  Future<void> _checkAvailable() async {
    try {
      _available = await platform.available();
    } catch (e) {
      DiagnosticLog.instance.info('video', 'No picture-in-picture: $e');
      _available = false;
    }
    notifyListeners();
    _sync();
  }

  /// A video playing on this device, rather than on a TV it was cast to.
  bool get _wanted =>
      _available &&
      isVideoItem(player.current) &&
      identical(player.engine, player.localEngine) &&
      (player.isPlaying || player.isLoading);

  void _sync() {
    final wanted = _wanted;
    if (wanted == _autoEnter) return;
    _autoEnter = wanted;
    unawaited(
      platform.setAutoEnter(wanted).catchError((Object e) {
        DiagnosticLog.instance.info('video', 'Picture-in-picture not set: $e');
      }),
    );
  }

  void _onChange(bool active) {
    if (active == _active) return;
    _active = active;
    notifyListeners();
    if (active) return;
    // Closing the window leaves the app in the background, and the video
    // stops with it rather than playing on unseen; opening the app from it
    // brings the app back. The two say so in no set order, so the app's
    // state is read once both have arrived.
    _settling?.cancel();
    _settling = Timer(settle, () {
      _settling = null;
      if (!_active && _lifecycle() != AppLifecycleState.resumed) {
        unawaited(player.pause());
      }
    });
  }

  /// How long after leaving the window the app's state is read.
  static const settle = Duration(milliseconds: 600);
  Timer? _settling;

  @override
  void dispose() {
    player.removeListener(_sync);
    _settling?.cancel();
    unawaited(_changes.cancel());
    if (identical(_instance, this)) _instance = null;
    super.dispose();
  }
}
