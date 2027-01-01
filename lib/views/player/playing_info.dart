import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';

import 'package:jukebox/player/audiobook_kind.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/radio_kind.dart';
import 'package:jukebox/player/track_kind.dart';
import 'package:jukebox/player/video_kind.dart';
import 'package:jukebox/player/youtube_kind.dart';
import 'package:jukebox/services/audiobook_service.dart';
import 'package:jukebox/utils/audiobook_format.dart';
import 'package:jukebox/utils/podcast_format.dart';

/// What is known of the item playing, other than a podcast episode: a book as
/// its page heads it, a track's album and artist, a station's country and
/// tags, a video's show and year, a YouTube video's channel.
class PlayingInfo extends StatelessWidget {
  final PlayerController player;
  final AudiobookService? service;

  const PlayingInfo({super.key, required this.player, this.service});

  @override
  Widget build(BuildContext context) {
    final lines = _lines();
    if (lines == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final (title, subtitle, rest) = lines;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(24, 16, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleMedium),
          if (subtitle != null)
            Text(subtitle, style: theme.textTheme.titleSmall),
          for (final line in rest) Text(line, style: muted),
        ],
      ),
    );
  }

  /// The title, the line under it and the muted lines below, or null when
  /// there is nothing to show.
  (String, String?, List<String>)? _lines() {
    final bookId = player.currentBookId;
    if (bookId != null) {
      final details = (service ?? AudiobookService.instance).cachedDetails(
        bookId,
      );
      if (details == null) return null;
      final book = details.book;
      return (
        book.title,
        book.author,
        [
          if (book.narrator != null) m.audiobooks.narratedBy(book.narrator!),
          ?formatSeries(book),
          if (book.duration > 0) formatListeningTime(book.duration),
          if (details.chapters.isNotEmpty)
            m.audiobooks.chapterCount(details.chapters.length),
        ],
      );
    }

    final track = player.currentTrack;
    if (track != null) {
      return (
        track.displayTitle,
        track.artist ?? track.albumArtist,
        [
          ?track.album,
          ?_joined([track.year?.toString(), track.genre]),
          if (track.duration > 0) formatListeningTime(track.duration),
        ],
      );
    }

    final station = player.currentStation;
    if (station != null) {
      final tags = station.tags
          ?.split(',')
          .map((t) => t.trim())
          .where((t) => t.isNotEmpty)
          .join(', ');
      return (
        station.name,
        station.byline.isEmpty ? null : station.byline,
        [if (tags != null && tags.isNotEmpty) tags],
      );
    }

    final video = player.currentVideo;
    if (video != null) {
      final season = video.season, episode = video.episode;
      return (
        video.displayTitle,
        _joined([
          video.series,
          if (season != null && episode != null)
            m.videos.seasonEpisode(season, episode),
        ]),
        [
          ?_joined([video.year?.toString(), video.genre]),
          if ((video.duration ?? 0) > 0) formatListeningTime(video.duration!),
        ],
      );
    }

    final youTube = player.currentYouTube;
    if (youTube != null) {
      return (
        youTube.displayTitle,
        youTube.channelName,
        [
          if ((youTube.duration ?? 0) > 0)
            formatListeningTime(youTube.duration!),
        ],
      );
    }
    return null;
  }
}

/// The parts that are there, joined with a dot, or null when none are.
String? _joined(List<String?> parts) {
  final present = parts.whereType<String>().where((s) => s.trim().isNotEmpty);
  return present.isEmpty ? null : present.join(' · ');
}
