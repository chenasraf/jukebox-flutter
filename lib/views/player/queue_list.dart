import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';

import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/views/player/playing_indicator.dart';
import 'package:jukebox/views/podcasts/podcast_widgets.dart';

/// The queue, the episode playing marked: tap one to play it, drag the handle
/// to reorder, and remove with the button at the end of the row.
class QueueList extends StatelessWidget {
  final PlayerController player;
  final EdgeInsets padding;

  const QueueList({
    super.key,
    required this.player,
    this.padding = EdgeInsets.zero,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: player,
      builder: (context, _) {
        final items = player.queue;
        final theme = Theme.of(context);
        if (items.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsetsDirectional.all(32),
              child: Text(
                m.player.queueEmpty,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          );
        }
        return ReorderableListView.builder(
          padding: padding,
          buildDefaultDragHandles: false,
          itemCount: items.length,
          onReorderItem: player.move,
          itemBuilder: (context, i) {
            final episode = items[i];
            final isCurrent = i == player.currentIndex;
            return Material(
              key: ValueKey(episode.id),
              color: isCurrent
                  ? theme.colorScheme.secondaryContainer.withValues(alpha: 0.6)
                  : Colors.transparent,
              child: ListTile(
                onTap: () => player.jumpTo(i),
                contentPadding: const EdgeInsetsDirectional.only(
                  start: 8,
                  end: 4,
                ),
                leading: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ReorderableDragStartListener(
                      index: i,
                      child: Padding(
                        padding: const EdgeInsetsDirectional.all(4),
                        child: Icon(
                          Icons.drag_indicator_rounded,
                          semanticLabel: m.player.reorder,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    SizedBox(
                      width: 44,
                      child: PlayStateOverlay(
                        episodeId: episode.id,
                        radius: 6,
                        iconSize: 16,
                        child: PodcastCover(
                          url: episode.image,
                          radius: 6,
                          iconSize: 20,
                        ),
                      ),
                    ),
                  ],
                ),
                title: Text(
                  episode.title ?? m.podcasts.untitledEpisode,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: episode.podcastTitle == null
                    ? null
                    : Text(
                        episode.podcastTitle!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                trailing: IconButton(
                  tooltip: m.player.removeFromQueue,
                  onPressed: () => player.removeAt(i),
                  icon: const Icon(Icons.close_rounded),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
