import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:jukebox_core/models/music.dart';
import 'package:jukebox_core/models/playlist.dart';
import 'package:jukebox_core/models/podcast.dart';
import 'package:jukebox_core/models/radio.dart';
import 'package:jukebox_core/models/video.dart';
import 'package:jukebox_core/models/youtube.dart';

import 'package:jukebox/player/audiobook_kind.dart';
import 'package:jukebox/player/playable.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/podcast_kind.dart';
import 'package:jukebox/player/radio_kind.dart';
import 'package:jukebox/player/shared_playlist_item.dart';
import 'package:jukebox/player/track_kind.dart';
import 'package:jukebox/player/video_kind.dart';
import 'package:jukebox/player/youtube_kind.dart';
import 'package:jukebox/services/music_service.dart';
import 'package:jukebox/services/playlist_service.dart';

/// Whether the app plays entries of [type]. YouTube videos play where
/// YouTube's player does, and are left out of the queue elsewhere.
bool playsInApp(PlaylistEntryType type) => switch (type) {
  PlaylistEntryType.track ||
  PlaylistEntryType.podcast ||
  PlaylistEntryType.chapter ||
  PlaylistEntryType.video ||
  PlaylistEntryType.radio => true,
  PlaylistEntryType.youtube => youTubePlaysInApp,
};

Duration? _seconds(Object? value) => value is num && value > 0
    ? Duration(milliseconds: (value * 1000).round())
    : null;

String? _text(Object? value) =>
    value is String && value.trim().isNotEmpty ? value.trim() : null;

/// [entry] as the player has it, or null for one it doesn't play. An entry
/// of a playlist someone shared plays through the share; [art] turns a
/// track's art address into one this session reaches.
Playable? entryPlayable(
  PlaylistEntry entry, {
  String? Function(String? url)? art,
}) {
  if (!playsInApp(entry.type) || entry.unavailable) return null;
  final media = entry.media;
  final shared = entry.streamPath;
  if (entry.viaShare && shared != null) return _shared(entry, shared);
  switch (entry.type) {
    case PlaylistEntryType.track:
      final track = MusicTrack.fromJson(media);
      return TrackPlayable(
        track,
        cover: art == null ? track.albumArt : art(track.albumArt),
      );
    case PlaylistEntryType.podcast:
      return EpisodePlayable(
        PodcastEpisode.fromJson({...media, 'position': media['elapsed']}),
      );
    case PlaylistEntryType.chapter:
      return _chapter(entry);
    case PlaylistEntryType.video:
      final video = Video.fromJson(media);
      return video.id > 0 ? VideoPlayable(video) : null;
    case PlaylistEntryType.radio:
      // The server's own row id is no use to the player; a station goes by
      // its Radio Browser id.
      final station = RadioStation.fromJson(media);
      return station.remoteUuid.isEmpty ? null : RadioPlayable(station);
    case PlaylistEntryType.youtube:
      // Someone else's video, through their shared playlist, plays as theirs
      // and keeps no place of the viewer's.
      final video = YouTubeVideo.fromJson(media);
      return video.id > 0 && video.videoId.isNotEmpty
          ? YouTubePlayable(video, shared: entry.viaShare)
          : null;
  }
}

/// A chapter as the book's own page queues it: the stretch of its file it
/// covers, under the same id, so the two are one item to the queue.
Playable? _chapter(PlaylistEntry entry) {
  final media = entry.media;
  final bookId = media['bookId'];
  final position = media['position'];
  final fileIndex = media['fileIndex'];
  if (bookId is! int || position is! int || fileIndex is! int) return null;
  final book = _text(media['album']);
  final author = _text(media['artist']);
  return Playable(
    kind: PlayableKind.audiobook,
    id: chapterClipId(bookId, position),
    title: entry.title,
    subtitle: [?book, ?author].join(' · '),
    cover: entry.cover,
    duration: _seconds(media['duration']),
    files: [
      PlayableFile(
        ref: bookFileRef(bookId, fileIndex),
        start: _seconds(media['startAt']) ?? Duration.zero,
        end: _seconds(media['endAt']),
      ),
    ],
  );
}

Playable _shared(PlaylistEntry entry, String streamPath) {
  final media = entry.media;
  final kind = switch (entry.type) {
    PlaylistEntryType.podcast => PlayableKind.podcast,
    PlaylistEntryType.chapter => PlayableKind.audiobook,
    PlaylistEntryType.video => PlayableKind.video,
    PlaylistEntryType.radio => PlayableKind.radio,
    _ => PlayableKind.track,
  };
  final isChapter = entry.type == PlaylistEntryType.chapter;
  return SharedPlaylistItem(
    kind: kind,
    id: '${entry.type.name}/${entry.mediaId}',
    streamPath: streamPath,
    title: entry.title,
    subtitle: switch (entry.type) {
      PlaylistEntryType.track => _text(media['artist']),
      PlaylistEntryType.chapter => _text(media['album']),
      PlaylistEntryType.video => _text(media['series']),
      _ => null,
    },
    cover: entry.cover,
    duration: _seconds(media['duration']),
    start: isChapter
        ? _seconds(media['startAt']) ?? Duration.zero
        : Duration.zero,
    end: isChapter ? _seconds(media['endAt']) : null,
  );
}

/// A playlist as the player queues it: the entries it plays, each once, in
/// the playlist's order, with where each sits in the playlist.
class PlaylistQueue {
  final List<Playable> items;

  /// For each of [items], its entry's place in the playlist.
  final List<int> indexes;

  const PlaylistQueue._(this.items, this.indexes);

  factory PlaylistQueue.of(
    List<PlaylistEntry> entries, {
    String? Function(String? url)? art,
  }) {
    final items = <Playable>[];
    final indexes = <int>[];
    final seen = <String>{};
    for (var i = 0; i < entries.length; i++) {
      final item = entryPlayable(entries[i], art: art);
      // The queue holds an item once, in its first place.
      if (item == null || !seen.add(item.key)) continue;
      items.add(item);
      indexes.add(i);
    }
    return PlaylistQueue._(items, indexes);
  }

  bool get isEmpty => items.isEmpty;

  /// The queue item that plays when the playlist starts from entry [entry]:
  /// that one, or the first after it the app plays.
  int startFor(int entry) {
    final at = indexes.indexWhere((i) => i >= entry);
    return at < 0 ? 0 : at;
  }
}

/// Plays playlists and notes, as the web does, the item of a playlist the
/// listener got to, so Continue carries on from there on any device. The
/// whole playlist heard to its end starts from the top next time. Playlists
/// shared with the listener aren't theirs to note anything on.
class PlaylistPlayback {
  PlaylistPlayback._(this.player, this.service, this.art) {
    player.addListener(_onChanged);
    _events = player.events.listen(_onEvent);
  }

  static final _attached = Expando<PlaylistPlayback>();

  /// The one that follows [player].
  static PlaylistPlayback of(
    PlayerController player, {
    PlaylistService? service,
    String? Function(String? url)? art,
  }) => _attached[player] ??= PlaylistPlayback._(
    player,
    service ?? PlaylistService.instance,
    art ?? MusicService.instance.artUrl,
  );

  final PlayerController player;
  final PlaylistService service;
  final String? Function(String? url) art;
  late final StreamSubscription<PlayerEvent> _events;

  _Session? _session;
  Playable? _current;

  /// Plays [details] from entry [from], or shuffled from one picked at
  /// random. Answers false when nothing in it plays in the app.
  Future<bool> play(
    PlaylistDetails details, {
    int from = 0,
    bool shuffle = false,
  }) async {
    final queue = PlaylistQueue.of(details.entries, art: art);
    if (queue.isEmpty) return false;
    final playlist = details.playlist;
    _session = _Session(
      playlistId: playlist.id,
      saves: !playlist.shared,
      places: Map.identity()
        ..addAll({
          for (var i = 0; i < queue.items.length; i++)
            queue.items[i]: queue.indexes[i],
        }),
    );
    _current = null;
    if (shuffle) {
      await player.playShuffled(queue.items);
    } else {
      await player.playAll(queue.items, index: queue.startFor(from));
    }
    return true;
  }

  /// The playlist and entry playing, when the item playing came from a
  /// playlist played here.
  ({int playlistId, int entry})? get playing {
    final session = _session;
    final current = player.current;
    if (session == null || current == null) return null;
    final entry = session.places[current];
    return entry == null
        ? null
        : (playlistId: session.playlistId, entry: entry);
  }

  void _onChanged() {
    final current = player.current;
    if (identical(current, _current)) return;
    _current = current;
    final session = _session;
    if (session == null || current == null) return;
    final entry = session.places[current];
    if (entry == null) return;
    _save(session, entry);
  }

  void _onEvent(PlayerEvent event) {
    final session = _session;
    if (session == null || event.kind != PlayerEventKind.completed) return;
    if (!session.places.containsKey(event.item) || player.hasNext) return;
    _save(session, 0);
  }

  void _save(_Session session, int entry) {
    if (!session.saves) return;
    unawaited(
      service.saveLastIndex(session.playlistId, entry).catchError((Object e) {
        debugPrint('[playlists] position not saved: $e');
      }),
    );
  }

  @visibleForTesting
  Future<void> dispose() async {
    player.removeListener(_onChanged);
    await _events.cancel();
    _attached[player] = null;
  }
}

class _Session {
  final int playlistId;
  final bool saves;

  /// Each queue item's entry in the playlist, by the item itself: the same
  /// song played from an album isn't the playlist's.
  final Map<Playable, int> places;

  _Session({
    required this.playlistId,
    required this.saves,
    required this.places,
  });
}
