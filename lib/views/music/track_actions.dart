import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/music.dart';
import 'package:jukebox_core/models/playlist.dart';
import 'package:jukebox_core/services/diagnostic_log.dart';

import 'package:jukebox/player/playable.dart';
import 'package:jukebox/player/track_kind.dart';
import 'package:jukebox/services/music_service.dart';
import 'package:jukebox/utils/app_toast.dart';
import 'package:jukebox/views/player/player_scope.dart';
import 'package:jukebox/views/playlists/add_to_playlist.dart';
import 'package:jukebox/widgets/context_menu.dart';

List<PlaylistItemRef> trackRefs(Iterable<MusicTrack> tracks) => [
  for (final t in tracks) PlaylistItemRef(PlaylistEntryType.track, t.id),
];

/// [tracks] as the player has them, each with its art as this session
/// reaches it.
List<TrackPlayable> trackPlayables(
  Iterable<MusicTrack> tracks,
  MusicService service,
) => [
  for (final t in tracks) TrackPlayable(t, cover: service.artUrl(t.albumArt)),
];

/// Plays [tracks] in place of whatever was queued, from the one at [index].
void playTracks(
  BuildContext context,
  List<MusicTrack> tracks, {
  int index = 0,
  required MusicService service,
}) {
  if (tracks.isEmpty) return;
  PlayerScope.read(
    context,
  )?.playAll(trackPlayables(tracks, service), index: index);
}

/// Plays [tracks] shuffled, in place of whatever was queued, from one picked
/// at random.
void shuffleTracks(
  BuildContext context,
  List<MusicTrack> tracks, {
  required MusicService service,
}) {
  if (tracks.isEmpty) return;
  PlayerScope.read(context)?.playShuffled(trackPlayables(tracks, service));
}

void playTracksNext(
  BuildContext context,
  List<MusicTrack> tracks, {
  required MusicService service,
}) {
  final player = PlayerScope.read(context);
  if (player == null || tracks.isEmpty) return;
  player.playAllNext(trackPlayables(tracks, service));
  showAppToast(message: m.player.playingNext);
}

void queueTracks(
  BuildContext context,
  List<MusicTrack> tracks, {
  required MusicService service,
}) {
  final player = PlayerScope.read(context);
  if (player == null || tracks.isEmpty) return;
  final added = player.addAllToQueue(trackPlayables(tracks, service));
  showAppToast(
    message: added == 0 ? m.player.alreadyQueued : m.player.addedToQueue,
  );
}

/// A track's menu: Play next and Add to queue (only with a player here),
/// then Add to playlist.
List<ContextMenuAction> trackMenuActions(
  BuildContext context,
  MusicTrack track, {
  required MusicService service,
}) {
  final hasPlayer = PlayerScope.read(context) != null;
  return [
    if (hasPlayer) ...[
      ContextMenuAction(
        icon: Icons.playlist_play_rounded,
        label: m.player.playNext,
        onSelected: () => playTracksNext(context, [track], service: service),
      ),
      ContextMenuAction(
        icon: Icons.playlist_add_rounded,
        label: m.player.addToQueue,
        onSelected: () => queueTracks(context, [track], service: service),
      ),
    ],
    addToPlaylistAction(context, () => trackRefs([track])),
  ];
}

/// [album]'s tracks in disc and track order. An album listed without its
/// tracks, as an artist's page lists them, is read from the cache or the
/// server; null when that fails.
Future<List<MusicTrack>?> albumTracks(
  MusicAlbum album,
  MusicService service,
) async {
  if (album.tracks.isNotEmpty) return sortInAlbum(album.tracks);
  final cached = service.cachedAlbum(album.albumArtist, album.album);
  if (cached != null && cached.tracks.isNotEmpty) {
    return sortInAlbum(cached.tracks);
  }
  try {
    final fetched = await service.fetchAlbum(album.albumArtist, album.album);
    return sortInAlbum(fetched.tracks);
  } catch (e) {
    DiagnosticLog.instance.warning('music', 'Album not read: $e');
    showAppToast(message: m.music.albumLoadFailed, kind: ToastKind.error);
    return null;
  }
}

/// An album card's menu: Play, Play next and Add to queue (only with a
/// player here), then Add to playlist, each for the whole album.
List<ContextMenuAction> albumMenuActions(
  BuildContext context,
  MusicAlbum album, {
  required MusicService service,
}) {
  final toPlaylist = addToPlaylistAction(context, () async {
    final tracks = await albumTracks(album, service);
    return tracks == null ? null : trackRefs(tracks);
  });
  if (PlayerScope.read(context) == null) return [toPlaylist];
  Future<void> withTracks(
    void Function(BuildContext context, List<MusicTrack> tracks) action,
  ) async {
    final tracks = await albumTracks(album, service);
    if (tracks == null || tracks.isEmpty || !context.mounted) return;
    action(context, tracks);
  }

  return [
    ContextMenuAction(
      icon: Icons.play_arrow_rounded,
      label: m.player.play,
      onSelected: () => withTracks(
        (context, tracks) => playTracks(context, tracks, service: service),
      ),
    ),
    ContextMenuAction(
      icon: Icons.playlist_play_rounded,
      label: m.player.playNext,
      onSelected: () => withTracks(
        (context, tracks) => playTracksNext(context, tracks, service: service),
      ),
    ),
    ContextMenuAction(
      icon: Icons.playlist_add_rounded,
      label: m.player.addToQueue,
      onSelected: () => withTracks(
        (context, tracks) => queueTracks(context, tracks, service: service),
      ),
    ),
    toPlaylist,
  ];
}

/// Whether [item] is one of [album]'s tracks, grouped the way the server
/// groups albums.
bool isTrackOfAlbum(Playable item, MusicAlbum album) {
  final track = trackOf(item);
  if (track == null) return false;
  return '${track.albumArtist ?? ''}|${track.album ?? ''}' == album.key;
}

/// Play and Shuffle for a list of tracks. Nothing without a player here.
class PlayShuffleButtons extends StatelessWidget {
  final List<MusicTrack> tracks;
  final MusicService service;

  /// Smaller buttons, for a bar above a list.
  final bool dense;

  const PlayShuffleButtons({
    super.key,
    required this.tracks,
    required this.service,
    this.dense = false,
  });

  @override
  Widget build(BuildContext context) {
    if (PlayerScope.read(context) == null || tracks.isEmpty) {
      return const SizedBox.shrink();
    }
    final style = dense
        ? const ButtonStyle(visualDensity: VisualDensity.compact)
        : null;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        FilledButton.icon(
          key: const ValueKey('play-all'),
          style: style,
          onPressed: () => playTracks(context, tracks, service: service),
          icon: const Icon(Icons.play_arrow_rounded),
          label: Text(m.player.play),
        ),
        FilledButton.tonalIcon(
          key: const ValueKey('shuffle-all'),
          style: style,
          onPressed: () => shuffleTracks(context, tracks, service: service),
          icon: const Icon(Icons.shuffle_rounded),
          label: Text(m.player.shuffle),
        ),
      ],
    );
  }
}
