import 'package:jukebox/player/audiobook_kind.dart';
import 'package:jukebox/player/playable.dart';
import 'package:jukebox/player/podcast_kind.dart';
import 'package:jukebox/services/audiobook_service.dart';
import 'package:jukebox/services/podcast_service.dart';
import 'package:jukebox/views/audiobooks/audiobook_actions.dart';
import 'package:jukebox/views/player/episode_actions.dart';
import 'package:jukebox/widgets/context_menu.dart';

/// The played marks of [item] wherever it is listed: an episode's, or a
/// chapter's listened marks. [listened] is the chapter's state when its
/// book's details haven't been read on this device; with neither, every
/// mark is offered.
List<ContextMenuAction> playedActionsFor(
  Playable item, {
  bool? listened,
  PodcastService? podcasts,
  AudiobookService? books,
}) {
  final episode = episodeOf(item);
  if (episode != null) {
    final service = podcasts ?? PodcastService.instance;
    // The cached lists follow listening and marks made since the item was
    // listed, which its own copy doesn't.
    return episodePlayedActions(
      service.cachedEpisode(episode) ?? episode,
      service: service,
    );
  }
  if (!isChapterClip(item)) return const [];
  final bookId = bookIdOf(item);
  final position = int.tryParse(item.id.split('/').last);
  if (bookId == null || position == null) return const [];
  final service = books ?? AudiobookService.instance;
  final details = service.cachedDetails(bookId);
  final index =
      details?.chapters.indexWhere((c) => c.position == position) ?? -1;
  if (details != null && index >= 0) {
    return chapterListenedActions(details, index, service: service);
  }
  return chapterMarkActions(
    bookId,
    position,
    listened: listened,
    service: service,
  );
}
