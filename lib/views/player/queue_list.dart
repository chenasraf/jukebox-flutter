import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';

import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/utils/app_toast.dart';
import 'package:jukebox/widgets/context_menu.dart';
import 'package:jukebox/views/player/played_actions.dart';
import 'package:jukebox/views/player/playing_indicator.dart';
import 'package:jukebox/views/podcasts/podcast_widgets.dart';

/// The queue, the episode playing marked: tap one to play it, drag the handle
/// to reorder, long-press or right-click for its menu, and swipe a row away or
/// use the button at its end to remove it.
class QueueList extends StatelessWidget {
  final PlayerController player;
  final EdgeInsets padding;

  /// Builds the queue as a sliver, for a scroll view it shares with more.
  final bool sliver;

  const QueueList({
    super.key,
    required this.player,
    this.padding = EdgeInsets.zero,
  }) : sliver = false;

  const QueueList.sliver({super.key, required this.player})
    : padding = EdgeInsets.zero,
      sliver = true;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: player,
      builder: (context, _) {
        final items = player.queue;
        if (items.isEmpty) {
          const empty = _Empty();
          return sliver
              ? const SliverToBoxAdapter(child: empty)
              : const Center(child: empty);
        }
        if (sliver) {
          return SliverReorderableList(
            itemCount: items.length,
            onReorderItem: player.move,
            proxyDecorator: (child, _, _) =>
                Material(elevation: 4, child: child),
            itemBuilder: _row,
          );
        }
        return ReorderableListView.builder(
          padding: padding,
          buildDefaultDragHandles: false,
          itemCount: items.length,
          onReorderItem: player.move,
          itemBuilder: _row,
        );
      },
    );
  }

  Widget _row(BuildContext context, int i) {
    final theme = Theme.of(context);
    final item = player.queue[i];
    final isCurrent = i == player.currentIndex;
    final row = Material(
      color: isCurrent
          ? theme.colorScheme.secondaryContainer.withValues(alpha: 0.6)
          : Colors.transparent,
      child: ListTile(
        onTap: () => player.jumpTo(i),
        contentPadding: const EdgeInsetsDirectional.only(start: 8, end: 4),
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
              child: PlayStateOverlay.item(
                itemKey: item.key,
                radius: 6,
                iconSize: 16,
                child: PodcastCover.ofKind(
                  item.kind,
                  url: item.cover,
                  radius: 6,
                  iconSize: 20,
                ),
              ),
            ),
          ],
        ),
        title: Text(
          item.displayTitle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: item.subtitle == null
            ? null
            : Text(
                item.subtitle!,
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
    return Dismissible(
      key: ValueKey(item.key),
      onDismissed: (_) => player.removeAt(i),
      background: const _RemoveBackground(AlignmentDirectional.centerStart),
      secondaryBackground: const _RemoveBackground(
        AlignmentDirectional.centerEnd,
      ),
      child: ContextMenuArea(actions: () => _actions(i), child: row),
    );
  }

  List<ContextMenuAction> _actions(int i) {
    final item = player.queue[i];
    final current = player.currentIndex;
    return [
      if (i != current)
        ContextMenuAction(
          icon: Icons.play_arrow_rounded,
          label: m.player.play,
          onSelected: () => player.jumpTo(i),
        ),
      if (i != current && i != current + 1)
        ContextMenuAction(
          icon: Icons.playlist_play_rounded,
          label: m.player.playNext,
          onSelected: () {
            player.playNext(item);
            showAppToast(message: m.player.playingNext);
          },
        ),
      ...playedActionsFor(item),
      ContextMenuAction(
        icon: Icons.delete_outline_rounded,
        label: m.player.removeFromQueue,
        destructive: true,
        onSelected: () {
          final at = player.queue.indexWhere((q) => q.key == item.key);
          if (at >= 0) player.removeAt(at);
        },
      ),
    ];
  }
}

class _RemoveBackground extends StatelessWidget {
  final AlignmentDirectional alignment;

  const _RemoveBackground(this.alignment);

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ColoredBox(
      color: cs.errorContainer,
      child: Align(
        alignment: alignment,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(horizontal: 24),
          child: Icon(
            Icons.delete_outline_rounded,
            color: cs.onErrorContainer,
            semanticLabel: m.player.removeFromQueue,
          ),
        ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.all(32),
      child: Text(
        m.player.queueEmpty,
        textAlign: TextAlign.center,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
