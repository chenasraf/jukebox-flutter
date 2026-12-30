import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/music.dart';
import 'package:jukebox_core/models/nav_section.dart';
import 'package:jukebox_core/models/search.dart';
import 'package:jukebox_core/models/video.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/services/deep_link_service.dart';
import 'package:jukebox_core/services/diagnostic_log.dart';
import 'package:jukebox_core/services/prefs_service.dart';

import 'package:jukebox/services/music_service.dart';
import 'package:jukebox/services/video_service.dart';
import 'package:jukebox/utils/app_toast.dart';
import 'package:jukebox/views/audiobooks/audiobooks_section_view.dart';
import 'package:jukebox/views/music/music_section_view.dart';
import 'package:jukebox/views/music/track_actions.dart';
import 'package:jukebox/views/podcasts/podcasts_section_view.dart';
import 'package:jukebox/views/radio/radio_section_view.dart';
import 'package:jukebox/views/videos/video_widgets.dart';

/// The ways the search screen leaves for what a result leads to.
abstract interface class SearchOpener {
  /// Whether [section] is in the navigation, to open a page in.
  bool showsSection(NavSection section);

  /// Switches to the link's section and opens the page it names there.
  void openInSection(DeepLink link);

  /// Plays the track, returning whether it could.
  Future<bool> playTrack(BuildContext context, SearchTrackTarget track);

  /// Plays the video, returning whether it could.
  Future<bool> playVideo(BuildContext context, SearchVideoTarget video);

  /// Opens [path] in the web app.
  Future<void> openOnWeb(String path);
}

/// The section a target's page lives in, if the app has one for it.
NavSection? sectionOfTarget(SearchTarget target) => switch (target) {
  SearchTrackTarget() ||
  SearchAlbumTarget() ||
  SearchArtistTarget() => NavSection.music,
  SearchPodcastTarget() => NavSection.podcasts,
  SearchAudiobookTarget() => NavSection.audiobooks,
  SearchStationTarget() => NavSection.radio,
  SearchVideoTarget() => NavSection.videos,
  SearchWebTarget() => null,
};

/// What [result] leads to with the sections [opener] shows: a page in a
/// hidden section opens on the web. A track or a video plays wherever it
/// lives.
SearchTarget targetOf(SearchResult result, SearchOpener opener) {
  final target = SearchTarget.of(result);
  if (target is SearchTrackTarget || target is SearchVideoTarget) {
    return target;
  }
  final section = sectionOfTarget(target);
  if (section == null || opener.showsSection(section)) return target;
  return SearchWebTarget(result.path);
}

/// Opens [result]: a page in its section, a track or video playing, or the
/// web app.
/// [close] puts the search away once the app has moved on from it; it stays
/// behind a web page, to come back to.
Future<void> openSearchResult(
  BuildContext context,
  SearchResult result, {
  required SearchOpener opener,
  required VoidCallback close,
}) async {
  final target = targetOf(result, opener);
  DeepLink link(NavSection section, String type, String id) =>
      DeepLink(section: section, objectType: type, objectId: id);
  switch (target) {
    case SearchTrackTarget():
      if (await opener.playTrack(context, target)) close();
    case SearchVideoTarget():
      if (await opener.playVideo(context, target)) close();
    case SearchAlbumTarget(:final albumArtist, :final album):
      close();
      opener.openInSection(
        link(NavSection.music, kAlbumLinkType, albumLinkId(albumArtist, album)),
      );
    case SearchArtistTarget(:final name):
      close();
      opener.openInSection(link(NavSection.music, kArtistLinkType, name));
    case SearchPodcastTarget(:final subscriptionId):
      close();
      opener.openInSection(
        link(NavSection.podcasts, kPodcastLinkType, '$subscriptionId'),
      );
    case SearchAudiobookTarget(:final bookId):
      close();
      opener.openInSection(
        link(NavSection.audiobooks, kAudiobookLinkType, '$bookId'),
      );
    case SearchStationTarget(:final remoteUuid):
      close();
      opener.openInSection(
        link(NavSection.radio, kStationLinkType, remoteUuid),
      );
    case SearchWebTarget(:final path):
      await opener.openOnWeb(path);
  }
}

/// [track] as its album lists it, from the cache or the server; then from the
/// cached track list. Null when none has it.
Future<MusicTrack?> findSearchTrack(
  SearchTrackTarget track,
  MusicService service,
) async {
  MusicTrack? inList(Iterable<MusicTrack>? tracks) =>
      tracks?.where((t) => t.id == track.trackId).firstOrNull;
  final cached = inList(
    service.cachedAlbum(track.albumArtist, track.album)?.tracks,
  );
  if (cached != null) return cached;
  try {
    final album = await service.fetchAlbum(track.albumArtist, track.album);
    final found = inList(album.tracks);
    if (found != null) return found;
  } catch (e) {
    DiagnosticLog.instance.warning('search', 'Album not read: $e');
  }
  return inList(service.cachedTracks());
}

/// [video] as the video list has it, else as the server says.
Future<Video?> findSearchVideo(
  SearchVideoTarget video,
  VideoService service,
) async {
  final cached = service.cachedVideo(video.videoId);
  if (cached != null) return cached;
  try {
    return await service.fetchVideo(video.videoId);
  } catch (e) {
    DiagnosticLog.instance.warning('search', 'Video not read: $e');
    return null;
  }
}

/// Where the web app serves [path] on the signed-in server.
Uri? webAppUri(String path) {
  final server = AuthService.instance.credentials?.serverUrl;
  if (server == null) return null;
  final base = server.endsWith('/')
      ? server.substring(0, server.length - 1)
      : server;
  return Uri.parse('$base/index.php/apps/jukebox$path');
}

/// Opens results through the home shell's deep links, the player and the
/// browser.
class AppSearchOpener implements SearchOpener {
  final MusicService music;
  final VideoService videos;

  AppSearchOpener({MusicService? music, VideoService? videos})
    : music = music ?? MusicService.instance,
      videos = videos ?? VideoService.instance;

  @override
  bool showsSection(NavSection section) =>
      PrefsService.instance.enabledNavOrder.contains(section);

  @override
  void openInSection(DeepLink link) => DeepLinkService.instance.push(link);

  @override
  Future<bool> playTrack(BuildContext context, SearchTrackTarget track) async {
    final found = await findSearchTrack(track, music);
    if (found == null) {
      showAppToast(message: m.search.trackFailed, kind: ToastKind.error);
      return false;
    }
    if (!context.mounted) return false;
    playTracks(context, [found], service: music);
    return true;
  }

  @override
  Future<bool> playVideo(BuildContext context, SearchVideoTarget video) async {
    final found = await findSearchVideo(video, videos);
    if (found == null) {
      showAppToast(message: m.videos.playFailed, kind: ToastKind.error);
      return false;
    }
    if (!context.mounted) return false;
    await playVideos(context, [found]);
    return true;
  }

  @override
  Future<void> openOnWeb(String path) async {
    final uri = webAppUri(path);
    if (uri == null) return;
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      DiagnosticLog.instance.warning('search', 'Web app not opened: $e');
    }
  }
}
