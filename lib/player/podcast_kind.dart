import 'dart:io';

import 'package:jukebox_core/models/podcast.dart';
import 'package:jukebox_core/services/api_client.dart';

import 'package:jukebox/downloads/stream_links.dart';
import 'package:jukebox/player/playable.dart';
import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/playback_settings.dart';
import 'package:jukebox/player/player_controller.dart';

/// Where an episode streams from, with the headers that sign it in.
typedef EpisodeStream = StreamSource Function(PodcastEpisode episode);

/// Where [episode] starts when it is opened afresh, given the position the
/// player kept for it.
typedef EpisodeStartAt =
    Future<Duration> Function(PodcastEpisode episode, Duration saved);

StreamSource serverStream(PodcastEpisode episode) {
  final api = ApiClient.instance;
  return (
    uri: api.buildUri('/podcasts/episodes/${episode.id}/stream'),
    headers: api.authHeaders,
  );
}

/// A podcast episode as the player has it: one file, streamed by the
/// episode's id.
class EpisodePlayable extends Playable {
  EpisodePlayable(this.episode)
    : super(
        kind: PlayableKind.podcast,
        id: '${episode.id}',
        title: episode.title,
        subtitle: episode.podcastTitle,
        cover: episode.image,
        duration: episode.duration != null && episode.duration! > 0
            ? Duration(seconds: episode.duration!)
            : null,
        files: [PlayableFile(ref: '${episode.id}')],
      );

  final PodcastEpisode episode;

  static String keyOf(int episodeId) =>
      Playable.keyOf(PlayableKind.podcast, '$episodeId');

  @override
  Map<String, dynamic> toJson() => {
    ...super.toJson(),
    'episode': episode.toJson(),
  };
}

/// The episode [item] is, if it is one.
PodcastEpisode? episodeOf(Playable? item) =>
    item is EpisodePlayable ? item.episode : null;

/// How the player plays podcast episodes: from a download when this device
/// has one, from the server's stream otherwise; skips by the podcast
/// intervals; reports through `/podcasts/track`.
class PodcastKind extends PlayableKindSupport {
  PodcastKind({
    EpisodeStream stream = serverStream,
    File? Function(int episodeId)? downloaded,
    StreamLinkSigner sign = signEpisodeLink,
    this.startFrom,
    this.reporter,
  }) : _stream = stream,
       _downloaded = downloaded,
       _sign = sign;

  final EpisodeStream _stream;
  final File? Function(int episodeId)? _downloaded;
  final StreamLinkSigner _sign;

  /// Asked where an episode opened afresh starts.
  EpisodeStartAt? startFrom;

  @override
  PlaybackReporter? reporter;

  @override
  PlayableKind get kind => PlayableKind.podcast;

  PodcastEpisode _episode(Playable item) {
    final episode = episodeOf(item);
    if (episode == null) throw ArgumentError('${item.key} is no episode');
    return episode;
  }

  @override
  StreamSource locate(Playable item, int file) {
    final episode = _episode(item);
    final kept = _downloaded?.call(episode.id);
    if (kept != null) return (uri: kept.uri, headers: const <String, String>{});
    return _stream(episode);
  }

  @override
  Future<SignedLink> sign(Playable item, int file) => _sign(_episode(item));

  @override
  SkipIntervals skips(SkipSettings settings) => settings.podcast;

  @override
  StartAt? get startAt {
    final resolve = startFrom;
    if (resolve == null) return null;
    return (item, saved) async {
      // An episode heard through someone's shared playlist keeps no place
      // of the listener's own.
      final episode = episodeOf(item);
      return episode == null ? saved : resolve(episode, saved);
    };
  }

  @override
  bool downloadable(Playable item) => true;

  /// Reads both an item saved as an [EpisodePlayable] and a bare episode,
  /// the form a queue from an episode-only player holds.
  @override
  Playable? decode(Map<String, dynamic> json) {
    final saved = json['episode'];
    if (saved is Map<String, dynamic>) {
      return EpisodePlayable(PodcastEpisode.fromJson(saved));
    }
    if (!json.containsKey('kind') && json['id'] is int) {
      return EpisodePlayable(PodcastEpisode.fromJson(json));
    }
    return null;
  }
}

/// The player's calls for episodes, so podcast views hand it episodes as
/// they have them.
extension PlayerEpisodes on PlayerController {
  PodcastEpisode? get currentEpisode => episodeOf(current);

  Future<void> playEpisode(PodcastEpisode episode) =>
      playItem(EpisodePlayable(episode));

  Future<void> playEpisodes(List<PodcastEpisode> episodes, {int index = 0}) =>
      playAll([for (final e in episodes) EpisodePlayable(e)], index: index);

  void playEpisodeNext(PodcastEpisode episode) =>
      playNext(EpisodePlayable(episode));

  void queueEpisode(PodcastEpisode episode) =>
      addToQueue(EpisodePlayable(episode));

  bool isEpisodeQueued(int episodeId) {
    final key = EpisodePlayable.keyOf(episodeId);
    return queue.any((item) => item.key == key);
  }

  bool isCurrentEpisode(int episodeId) =>
      current?.key == EpisodePlayable.keyOf(episodeId);
}
