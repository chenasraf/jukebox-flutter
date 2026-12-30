import 'package:path_provider/path_provider.dart';

import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/services/cert_trust_service.dart';
import 'package:jukebox_core/services/http_pool.dart';
import 'package:jukebox_core/services/prefs_service.dart';
import 'package:jukebox_core/utils/platform_info.dart';

import 'package:jukebox/downloads/download_manager.dart';
import 'package:jukebox/downloads/download_transport.dart';
import 'package:jukebox/downloads/http_download_transport.dart';
import 'package:jukebox/downloads/native_download_transport.dart';
import 'package:jukebox/downloads/stream_links.dart';
import 'package:jukebox/player/audiobook_kind.dart';
import 'package:jukebox/player/playback_settings.dart';
import 'package:jukebox/player/podcast_kind.dart';
import 'package:jukebox/services/audiobook_service.dart';
import 'package:jukebox/services/podcast_service.dart';

/// Builds the app's downloads and hands them to the player, the podcast
/// lists and the audiobooks. Once per process, on every host but the watch.
DownloadManager initDownloads() {
  final manager = DownloadManager(
    root: getApplicationSupportDirectory,
    transport: pickDownloadTransport,
    // The app's own client sends the sign-in with each request and keeps
    // nothing, so it streams as the player does; signed links are for the
    // platform's transfers, which keep their tasks on disk.
    fallbackTransport: HttpDownloadTransport.new,
    signLink: signEpisodeLink,
    signBookLink: signBookFileLink,
    account: playerAccountKey,
    source: serverStream,
    bookSource: serverBookStream,
    overMobileData: () => PrefsService.instance.downloadOverMobileData,
    fetchCover: _fetchCover,
    coverUrl: coverUrlOnServer,
  );
  DownloadManager.install(manager);
  PodcastService.instance.onEpisodesFetched = manager.refreshEpisodes;
  final books = AudiobookService.instance;
  books.updates.listen(manager.refreshBook);
  books.keptDetails = (id) => manager.book(id)?.details;
  return manager;
}

/// The platform's background transfers on a phone, which carry on with the
/// app closed, given signed links. A server whose certificate the user chose
/// to trust is reached through the app's own client instead, since only that
/// one knows the choice; so is every server from a desktop, where the app's
/// process is what keeps running, and a server too old to sign links.
DownloadTransport pickDownloadTransport() {
  if (PlatformInfo.isMobile && !_serverCertificatePinned()) {
    return NativeDownloadTransport();
  }
  return HttpDownloadTransport();
}

bool _serverCertificatePinned() {
  final server = AuthService.instance.credentials?.serverUrl;
  final uri = server == null ? null : Uri.tryParse(server);
  if (uri == null || uri.host.isEmpty) return false;
  final key = CertTrustService.hostKey(
    uri.host,
    uri.port,
    isHttps: uri.scheme == 'https',
  );
  return CertTrustService.instance.export().containsKey(key);
}

Future<List<int>?> _fetchCover(String url) async {
  final uri = Uri.tryParse(url);
  if (uri == null) return null;
  final response = await HttpPool.shared.client.get(
    uri,
    headers: AuthService.instance.credentials?.basicAuthHeaders ?? const {},
  );
  return response.statusCode == 200 ? response.bodyBytes : null;
}
