import 'package:jukebox_core/models/podcast.dart';
import 'package:jukebox_core/utils/platform_info.dart';

import 'package:jukebox/cast/cast_engine.dart';
import 'package:jukebox/cast/cast_session.dart';
import 'package:jukebox/cast/chrome_cast_client.dart';
import 'package:jukebox/downloads/stream_links.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/utils/app_toast.dart';

/// Builds the app's casting over [player], on Android phones and iOS where
/// this build carries the Cast SDK. Null elsewhere, which shows no cast
/// button.
CastSession? initCasting(PlayerController player) {
  if (!PlatformInfo.isMobile || PlatformInfo.isWatch) return null;
  final client = ChromeCastClient();
  if (!client.supported) return null;
  final session = CastSession(
    client: client,
    player: player,
    createEngine: () => CastEngine(
      client: client,
      sign: signEpisodeLink,
      imageFor: castableCover,
    ),
    onFailure: (failure) =>
        showAppToast(message: failure.message, kind: ToastKind.error),
  );
  CastSession.install(session);
  return session;
}

/// The episode's cover for the TV, when the TV can fetch it: covers the
/// server serves itself need the app's sign-in, which the TV doesn't have.
Uri? castableCover(PodcastEpisode episode) {
  final url = episode.image;
  if (url == null || url.isEmpty || url.contains('/ocs/v2.php/')) return null;
  final uri = Uri.tryParse(url);
  if (uri == null || !(uri.isScheme('http') || uri.isScheme('https'))) {
    return null;
  }
  return uri;
}
