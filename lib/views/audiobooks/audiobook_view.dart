import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/audiobook.dart';

import 'package:jukebox/player/audiobook_kind.dart';
import 'package:jukebox/services/audiobook_service.dart';
import 'package:jukebox/utils/app_toast.dart';
import 'package:jukebox/utils/audiobook_format.dart';
import 'package:jukebox/utils/podcast_format.dart';
import 'package:jukebox/views/audiobooks/audiobook_actions.dart';
import 'package:jukebox/views/audiobooks/audiobook_controller.dart';
import 'package:jukebox/views/audiobooks/audiobook_widgets.dart';
import 'package:jukebox/views/audiobooks/bookmark_widgets.dart';
import 'package:jukebox/views/downloads/book_download_widgets.dart';
import 'package:jukebox/views/player/player_scope.dart';
import 'package:jukebox/widgets/context_menu.dart';
import 'package:jukebox/widgets/readable_width.dart';

/// A book's page: a large cover header over its bookmarks and chapters, with
/// the chapters listened to and the one the user is in marked.
class AudiobookView extends StatefulWidget {
  final Audiobook book;
  final AudiobookService? service;

  const AudiobookView({super.key, required this.book, this.service});

  @override
  State<AudiobookView> createState() => _AudiobookViewState();
}

class _AudiobookViewState extends State<AudiobookView> {
  late final AudiobookController _controller = AudiobookController(
    widget.book,
    service: widget.service,
  );

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChanged);
    _controller.load();
  }

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _pullToRefresh() async {
    await _controller.refresh();
    if (_controller.failed) {
      showAppToast(message: m.audiobooks.bookLoadFailed, kind: ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final book = _controller.book;
    final details = _controller.details;

    return Scaffold(
      appBar: AppBar(
        title: Text(book.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final gutter = math.max(
            0.0,
            (constraints.maxWidth - kReadableWidth) / 2,
          );
          final padding = EdgeInsetsDirectional.symmetric(horizontal: gutter);
          return RefreshIndicator(
            onRefresh: _pullToRefresh,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: padding,
                  sliver: SliverToBoxAdapter(
                    child: _BookHeader(
                      book: book,
                      details: details,
                      service: _controller.service,
                      wide: constraints.maxWidth >= 600,
                    ),
                  ),
                ),
                if (details == null)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: Center(
                      child: _controller.failed
                          ? Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(m.audiobooks.bookLoadFailed),
                                const SizedBox(height: 8),
                                TextButton(
                                  onPressed: _controller.refresh,
                                  child: Text(m.common.retry),
                                ),
                              ],
                            )
                          : const CircularProgressIndicator(),
                    ),
                  )
                else ...[
                  SliverPadding(
                    padding: padding,
                    sliver: _BookmarksSliver(
                      details: details,
                      bookmarks: _controller.bookmarks,
                      service: _controller.service,
                    ),
                  ),
                  SliverPadding(
                    padding: padding,
                    sliver: _ChaptersSliver(
                      details: details,
                      service: _controller.service,
                    ),
                  ),
                ],
                SliverPadding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.paddingOf(context).bottom + 16,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _BookHeader extends StatelessWidget {
  final Audiobook book;
  final AudiobookDetails? details;
  final AudiobookService service;
  final bool wide;

  const _BookHeader({
    required this.book,
    required this.details,
    required this.service,
    required this.wide,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final align = wide ? TextAlign.start : TextAlign.center;
    final series = formatSeries(book);
    final progress = book.progress;
    final timeLeft = formatBookTimeLeft(book);
    final state = details?.listeningState;

    Widget line(String text, TextStyle? style) => Padding(
      padding: const EdgeInsetsDirectional.only(top: 4),
      child: Text(text, style: style, textAlign: align),
    );

    final meta = Column(
      crossAxisAlignment: wide
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Text(
          book.title,
          style: theme.textTheme.headlineSmall,
          textAlign: align,
        ),
        if (book.author != null)
          line(
            book.author!,
            theme.textTheme.titleSmall?.copyWith(color: muted),
          ),
        if (book.narrator != null)
          line(
            m.audiobooks.narratedBy(book.narrator!),
            theme.textTheme.bodyMedium?.copyWith(color: muted),
          ),
        if (series != null)
          line(series, theme.textTheme.bodyMedium?.copyWith(color: muted)),
        if (book.duration > 0)
          line(
            formatListeningTime(book.duration),
            theme.textTheme.bodyMedium?.copyWith(color: muted),
          ),
        if (progress != null) ...[
          const SizedBox(height: 12),
          SizedBox(
            width: 240,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 4,
                color: theme.colorScheme.primary,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
          ),
          line(
            timeLeft ?? m.audiobooks.finished,
            theme.textTheme.labelMedium?.copyWith(color: muted),
          ),
        ],
        const SizedBox(height: 16),
        Wrap(
          alignment: wide ? WrapAlignment.start : WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            _PlayButton(book: book, details: details, service: service),
            BookDownloadButton(
              bookId: book.id,
              details: details,
              service: service,
            ),
          ],
        ),
        if (state is BookStarted)
          line(
            m.audiobooks.atChapter(
              chapterTitle(details!, state.chapterIndex),
              formatClock(state.chapterOffsetMs),
            ),
            theme.textTheme.bodySmall?.copyWith(color: muted),
          ),
      ],
    );

    final cover = SizedBox(
      width: wide ? 200 : 180,
      child: BookCover(book: book, service: service, radius: 16, iconSize: 64),
    );

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 8),
      child: wide
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                cover,
                const SizedBox(width: 24),
                Expanded(child: meta),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(child: cover),
                const SizedBox(height: 16),
                meta,
              ],
            ),
    );
  }
}

/// Play, Continue or Listen again as the book stands, or Pause while it is
/// the one playing. Disabled with no player here.
class _PlayButton extends StatelessWidget {
  final Audiobook book;
  final AudiobookDetails? details;
  final AudiobookService service;

  const _PlayButton({
    required this.book,
    required this.details,
    required this.service,
  });

  @override
  Widget build(BuildContext context) {
    final player = PlayerScope.maybeOf(context);
    final state = details?.listeningState;
    if (player != null && player.isCurrentBook(book.id) && player.isPlaying) {
      return FilledButton.icon(
        onPressed: player.pause,
        icon: const Icon(Icons.pause_rounded),
        label: Text(m.player.pause),
      );
    }
    return FilledButton.icon(
      onPressed: player == null
          ? null
          : () => playBook(
              context,
              book,
              details: details,
              service: service,
              fromStart: state is BookFinished,
            ),
      icon: Icon(
        state is BookFinished ? Icons.replay_rounded : Icons.play_arrow,
      ),
      label: Text(switch (state) {
        BookStarted() => m.audiobooks.continueBook,
        BookFinished() => m.audiobooks.listenAgain,
        _ => m.audiobooks.play,
      }),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle(this.title);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 4),
    child: Text(title, style: Theme.of(context).textTheme.titleMedium),
  );
}

class _BookmarksSliver extends StatelessWidget {
  final AudiobookDetails details;
  final List<AudiobookBookmark>? bookmarks;
  final AudiobookService service;

  const _BookmarksSliver({
    required this.details,
    required this.bookmarks,
    required this.service,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canPlay = PlayerScope.maybeOf(context) != null;
    final list = bookmarks;
    if (list == null) return const SliverToBoxAdapter(child: SizedBox());
    return SliverList.list(
      children: [
        _SectionTitle(m.audiobooks.bookmarks),
        if (list.isEmpty)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 8),
            child: Text(
              m.audiobooks.noBookmarks,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else
          for (final b in list)
            BookmarkTile(
              key: ValueKey('bookmark-${b.id}'),
              details: details,
              bookId: details.book.id,
              bookmark: b,
              service: service,
              onTap: canPlay
                  ? () => playBookmark(
                      context,
                      details.book,
                      b,
                      details: details,
                      service: service,
                    )
                  : null,
            ),
      ],
    );
  }
}

class _ChaptersSliver extends StatelessWidget {
  final AudiobookDetails details;
  final AudiobookService service;

  const _ChaptersSliver({required this.details, required this.service});

  @override
  Widget build(BuildContext context) {
    final player = PlayerScope.maybeOf(context);
    final int? current;
    if (player != null && player.isCurrentBook(details.book.id)) {
      current = player.chapterIndex;
    } else {
      final state = details.listeningState;
      current = state is BookStarted ? state.chapterIndex : null;
    }
    return SliverList.builder(
      itemCount: details.chapters.length + 1,
      itemBuilder: (context, i) {
        if (i == 0) {
          return _SectionTitle(
            m.audiobooks.chapterCount(details.chapters.length),
          );
        }
        final index = i - 1;
        return _ChapterRow(
          details: details,
          index: index,
          current: index == current,
          service: service,
        );
      },
    );
  }
}

class _ChapterRow extends StatelessWidget {
  final AudiobookDetails details;
  final int index;
  final bool current;
  final AudiobookService service;

  const _ChapterRow({
    required this.details,
    required this.index,
    required this.current,
    required this.service,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final chapter = details.chapters[index];
    final listened = details.isListened(chapter);
    final Widget leading;
    if (current) {
      leading = Icon(
        Icons.play_circle_outline,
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
    final dim = listened && !current;
    final canPlay = PlayerScope.maybeOf(context) != null;
    List<ContextMenuAction> actions() =>
        chapterMenuActions(context, details, index, service: service);
    final tile = ListTile(
      contentPadding: ContextMenuButton.tilePadding,
      onTap: canPlay
          ? () => playBook(
              context,
              details.book,
              details: details,
              service: service,
              chapter: index,
            )
          : null,
      selected: current,
      selectedTileColor: cs.secondaryContainer.withValues(alpha: 0.5),
      selectedColor: cs.onSecondaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      leading: SizedBox(width: 28, child: Center(child: leading)),
      title: Text(
        chapterTitle(details, index),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: dim ? cs.onSurfaceVariant : null,
          fontWeight: current ? FontWeight.w600 : null,
        ),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            formatClock(chapter.durationMs),
            style: theme.textTheme.labelMedium?.copyWith(
              color: cs.onSurfaceVariant,
            ),
          ),
          ContextMenuButton(actions: actions),
        ],
      ),
    );
    return ContextMenuArea(actions: actions, child: tile);
  }
}
