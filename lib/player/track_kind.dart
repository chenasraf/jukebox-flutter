import 'package:jukebox_core/models/music.dart';
import 'package:jukebox_core/services/api_client.dart';

import 'package:jukebox/player/playable.dart';
import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/playback_settings.dart';
import 'package:jukebox/player/player_controller.dart';

/// Where a track streams from, with the headers that sign it in.
typedef TrackStream = StreamSource Function(int trackId);

StreamSource serverTrackStream(int trackId) {
  final api = ApiClient.instance;
  return (
    uri: api.buildUri('/music/tracks/$trackId/stream'),
    headers: api.authHeaders,
  );
}

/// A track as the player has it: one file, streamed and signed by the
/// track's id, its cover the track's art.
class TrackPlayable extends Playable {
  TrackPlayable(this.track, {String? cover})
    : super(
        kind: PlayableKind.track,
        id: '${track.id}',
        title: track.displayTitle,
        subtitle: track.artist ?? track.albumArtist,
        cover: cover ?? track.albumArt,
        duration: track.duration > 0 ? Duration(seconds: track.duration) : null,
        files: [
          PlayableFile(
            ref: '${track.id}',
            duration: track.duration > 0
                ? Duration(seconds: track.duration)
                : null,
          ),
        ],
      );

  final MusicTrack track;

  static String keyOf(int trackId) =>
      Playable.keyOf(PlayableKind.track, '$trackId');

  @override
  Map<String, dynamic> toJson() => {...super.toJson(), 'track': track.toJson()};
}

/// The track [item] is, if it is one.
MusicTrack? trackOf(Playable? item) =>
    item is TrackPlayable ? item.track : null;

/// How the player plays music: each track from the server's stream, one
/// straight after another with no gap; no skips or speed of its own, and
/// nothing reported, since a track starts from its top every time.
class TrackKind extends PlayableKindSupport {
  TrackKind({TrackStream stream = serverTrackStream}) : _stream = stream;

  final TrackStream _stream;

  @override
  PlayableKind get kind => PlayableKind.track;

  @override
  StreamSource locate(Playable item, int file) {
    final id = int.tryParse(item.files[file].ref);
    if (id == null) throw ArgumentError('${item.key} is no track');
    return _stream(id);
  }

  @override
  SkipIntervals? skips(SkipSettings settings) => null;

  @override
  bool get adjustableSpeed => false;

  @override
  bool get gapless => true;

  @override
  Playable? decode(Map<String, dynamic> json) {
    final saved = json['track'];
    if (saved is! Map<String, dynamic>) return null;
    return TrackPlayable(
      MusicTrack.fromJson(saved),
      cover: json['cover'] as String?,
    );
  }
}

/// The player's calls for tracks, so music views hand it tracks as they have
/// them.
extension PlayerTracks on PlayerController {
  MusicTrack? get currentTrack => trackOf(current);

  bool isCurrentTrack(int trackId) =>
      current?.key == TrackPlayable.keyOf(trackId);
}
