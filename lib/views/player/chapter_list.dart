import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/audiobook.dart';

import 'package:jukebox/player/audiobook_kind.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/player_view_model.dart';
import 'package:jukebox/services/audiobook_service.dart';
import 'package:jukebox/views/audiobooks/audiobook_actions.dart';
import 'package:jukebox/widgets/context_menu.dart';

/// The chapters of the item playing, the one playing marked and the ones
/// listened to ticked: tap one to play from its start, or mark it listened
/// or not from its menu.
class ChapterList extends StatefulWidget {
  final PlayerController player;
  final AudiobookService? service;

  /// Builds the chapters as a sliver, for a scroll view it shares with more.
  final bool sliver;

  const ChapterList({super.key, required this.player, this.service})
    : sliver = false;

  const ChapterList.sliver({super.key, required this.player, this.service})
    : sliver = true;

  @override
  State<ChapterList> createState() => _ChapterListState();
}

class _ChapterListState extends State<ChapterList> {
  late final AudiobookService _service =
      widget.service ?? AudiobookService.instance;
  StreamSubscription<AudiobookDetails>? _updates;

  @override
  void initState() {
    super.initState();
    _updates = _service.updates.listen((details) {
      if (mounted && details.book.id == widget.player.currentBookId) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    unawaited(_updates?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.player,
      builder: (context, _) {
        final player = widget.player;
        final chapters = player.chapters;
        final id = player.currentBookId;
        final cached = id == null ? null : _service.cachedDetails(id);
        // The book's chapters line up with the item's one for one.
        final details = cached?.chapters.length == chapters.length
            ? cached
            : null;
        final current = player.chapterIndex;
        Widget row(BuildContext context, int i) => _ChapterRow(
          key: ValueKey('chapter-$i'),
          player: player,
          index: i,
          current: i == current,
          listened: details?.isListened(details.chapters[i]) ?? false,
          actions: details == null
              ? null
              : () => chapterListenedActions(details, i, service: _service),
        );
        if (widget.sliver) {
          return SliverList.builder(
            itemCount: chapters.length,
            itemBuilder: row,
          );
        }
        return ListView.builder(itemCount: chapters.length, itemBuilder: row);
      },
    );
  }
}

class _ChapterRow extends StatelessWidget {
  final PlayerController player;
  final int index;
  final bool current;
  final bool listened;
  final List<ContextMenuAction> Function()? actions;

  const _ChapterRow({
    super.key,
    required this.player,
    required this.index,
    required this.current,
    required this.listened,
    this.actions,
  });

  Future<void> _jump() async {
    await player.seekToChapter(index);
    if (!player.isPlaying) await player.play();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final chapter = player.chapters[index];
    final line = player.timeline;
    final end = line?.chapterEnd(index);
    final length = line == null || end == null
        ? null
        : end - line.chapterStart(index);
    final Widget leading;
    if (current) {
      leading = Icon(
        Icons.graphic_eq_rounded,
        color: cs.primary,
        semanticLabel: m.audiobooks.currentChapter,
      );
    } else if (listened) {
      leading = Icon(
        Icons.check,
        color: cs.onSurfaceVariant,
        semanticLabel: m.audiobooks.listened,
      );
    } else {
      leading = Text(
        '${index + 1}',
        style: theme.textTheme.labelLarge?.copyWith(color: cs.onSurfaceVariant),
      );
    }
    final title = chapter.title.trim().isEmpty
        ? m.audiobooks.chapterNumber(index + 1)
        : chapter.title;
    final menu = actions;
    final time = length == null
        ? null
        : Text(
            formatClock(length),
            style: theme.textTheme.labelMedium?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          );
    final row = Material(
      color: current
          ? cs.secondaryContainer.withValues(alpha: 0.6)
          : Colors.transparent,
      child: ListTile(
        onTap: _jump,
        contentPadding: menu == null ? null : ContextMenuButton.tilePadding,
        selected: current,
        selectedColor: cs.onSecondaryContainer,
        leading: SizedBox(width: 28, child: Center(child: leading)),
        title: Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: listened && !current ? cs.onSurfaceVariant : null,
            fontWeight: current ? FontWeight.w600 : null,
          ),
        ),
        trailing: menu == null
            ? time
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ?time,
                  ContextMenuButton(actions: menu),
                ],
              ),
      ),
    );
    if (menu == null) return row;
    return ContextMenuArea(actions: menu, child: row);
  }
}
