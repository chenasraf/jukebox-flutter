import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:jukebox_core/services/api_client.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/services/cache_store.dart';
import 'package:jukebox_core/services/cert_trust_service.dart';
import 'package:jukebox_core/services/diagnostic_log.dart';
import 'package:jukebox_core/services/locale_service.dart';
import 'package:jukebox_core/services/nn_localizations.dart';
import 'package:jukebox_core/services/prefs_service.dart';
import 'package:jukebox_core/services/reachability_service.dart';
import 'package:jukebox_core/services/server_version_service.dart';
import 'package:jukebox_core/services/theming_service.dart';
import 'package:jukebox_core/utils/platform_info.dart';
import 'package:jukebox_wear/jukebox_wear.dart';

/// Entrypoint for the `wear` flavor. Lives in the app package because
/// `--target` cannot point into a path dependency; everything it touches is
/// either core or the watch UI package.
///
/// [args] carries the screen shape and, when the app was launched from a
/// `jukebox://` intent, the link it was launched with. Both are read from the
/// launch intent in `onCreate` and passed here so the first frame is already
/// the right one.
void main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();
  // Before anything reads a platform gate: a watch answers `true` to every
  // Android check, so nothing else can tell this binary from the phone's.
  PlatformInfo.markAsWatch();
  // A watch's storage is small and its log only needs to cover the last few
  // sessions.
  unawaited(DiagnosticLog.instance.init(maxBytes: 256 * 1024));
  DiagnosticLog.instance.installErrorHandlers();
  WearShape.markFrom(args);
  WearDeepLink.instance.markFrom(args);
  // Core's image providers have no store until one is installed, and the
  // watch's is not the phone's.
  WearImageCache.install();

  registerNnLocaleData();

  // The server version is read before the first frame like the phone reads
  // it: everything gated on it is drawn from it.
  await Future.wait([
    AuthService.instance.loadCredentials(),
    PrefsService.instance.load(),
    CertTrustService.instance.load(),
    ServerVersionService.instance.loadCached(),
  ]);
  CertTrustService.instance.install();
  AuthService.instance.hydrateFromCache();
  ThemingService.instance.loadCached();

  if (AuthService.instance.isLoggedIn) await WearPairingClient.loadStores();

  LocaleService.instance.apply();
  // Before the first frame: the watch can be dimmed at the moment the app is
  // launched from a deep link, and drawing the interactive theme
  // onto an already-dimmed screen would hold until the next system update, a
  // minute away.
  unawaited(WearAmbient.instance.start());
  ApiClient.onForbidden = () {};
  // Nothing happens here until a request fails to reach the server, which for
  // almost every wearer is never. Installed this early all the same, because
  // the request it has to rescue may be the first one this launch makes.
  WearRelayClient.instance.install();
  // A watch process is killed far more readily than a phone's, so the pause is
  // where a debounced cache write has to land.
  CacheStore.installPauseCheckpoint();
  ReachabilityService.instance.start();
  // Unawaited, and before the frame rather than after it: an unpair published
  // while this watch was asleep is only discoverable by reading, and reading
  // costs a channel round trip that must not sit in front of the first frame.
  unawaited(WearPairingClient.instance.readPairing());
  // Same shape and the same reason: the phone's language and accent were
  // persisted when they landed, so the first frame is already right and a
  // change since then applies when the read comes back.
  unawaited(WearAppearanceClient.instance.start());
  runApp(const JukeboxWearApp());
  // A server upgraded since the last launch is picked up in the background;
  // the cached version already drew the first frame.
  if (AuthService.instance.isLoggedIn) {
    unawaited(ServerVersionService.instance.fetch());
  }
  // After the first frame: the mirror only ever accelerates, so nothing it
  // does belongs on the path to drawing what the watch already knows.
  unawaited(WearMirrorClient.instance.start());
  unawaited(WearDeepLink.instance.start());
  unawaited(WearDiagnosticsClient.instance.start());
}
