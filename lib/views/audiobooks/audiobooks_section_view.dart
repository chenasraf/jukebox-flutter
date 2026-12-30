import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/audiobook.dart';
import 'package:jukebox_core/services/deep_link_service.dart';
import 'package:jukebox_core/services/prefs_service.dart';

import 'package:jukebox/downloads/download_manager.dart';
import 'package:jukebox/services/audiobook_service.dart';
import 'package:jukebox/utils/app_toast.dart';
import 'package:jukebox/utils/audiobook_format.dart';
import 'package:jukebox/views/audiobooks/audiobook_actions.dart';
import 'package:jukebox/views/audiobooks/audiobook_view.dart';
import 'package:jukebox/views/audiobooks/audiobook_widgets.dart';
import 'package:jukebox/views/audiobooks/audiobooks_controller.dart';
import 'package:jukebox/views/downloads/book_download_widgets.dart';
import 'package:jukebox/views/home/home_app_bar_spec.dart';
import 'package:jukebox/widgets/context_menu.dart';
import 'package:jukebox/widgets/sort_picker.dart';

/// The object type of a link to a book's page, its object id the book's.
const kAudiobookLinkType = 'audiobook';

/// The Audiobooks section: books to continue across the top, then the whole
/// library as a grid of covers, sorted or grouped by series, optionally of
/// one author only.
class AudiobooksSectionView extends StatefulWidget {
  final ScrollController scrollController;
  final ValueNotifier<Future<void> Function()?>? refreshHolder;
  final ValueNotifier<HomeAppBarSpec?>? appBarSpec;
  final AudiobooksController? controller;

  /// A link to a book's page, which the section opens once the books are
  /// known. Cleared once handled.
  final ValueNotifier<DeepLink?>? deepLink;

  const AudiobooksSectionView({
    super.key,
    required this.scrollController,
    this.refreshHolder,
    this.appBarSpec,
    this.controller,
    this.deepLink,
  });

  @override
  State<AudiobooksSectionView> createState() => _AudiobooksSectionViewState();
}

class _AudiobooksSectionViewState extends State<AudiobooksSectionView> {
  late final AudiobooksController _controller =
      widget.controller ?? AudiobooksController();

  String? _author;

  /// The link the books were last read again for, so a book missing from
  /// them is looked for once before the link is dropped.
  DeepLink? _refreshedFor;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChanged);
    DownloadManager.maybeInstance?.addListener(_onDownloadsChanged);
    widget.deepLink?.addListener(_followLink);
    _controller.load();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.refreshHolder?.value = _controller.refresh;
      _followLink();
    });
  }

  void _followLink() {
    final holder = widget.deepLink;
    final link = holder?.value;
    if (holder == null || link == null || !mounted) return;
    if (link.objectType != kAudiobookLinkType) {
      holder.value = null;
      return;
    }
    final books = _controller.books;
    final id = int.tryParse(link.objectId ?? '');
    final match = books?.where((b) => b.id == id).firstOrNull;
    if (match != null) {
      holder.value = null;
      _openBook(match);
    } else if (books != null && !_controller.refreshing) {
      if (!identical(_refreshedFor, link)) {
        // Added since the books were last read.
        _refreshedFor = link;
        _controller.refresh();
        return;
      }
      holder.value = null;
    }
  }

  @override
  void dispose() {
    widget.deepLink?.removeListener(_followLink);
    _controller.removeListener(_onChanged);
    DownloadManager.maybeInstance?.removeListener(_onDownloadsChanged);
    if (widget.refreshHolder?.value == _controller.refresh) {
      widget.refreshHolder?.value = null;
    }
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
    _followLink();
  }

  /// Only matters while the books couldn't be read, when the downloaded ones
  /// are all this section has to show.
  void _onDownloadsChanged() {
    if (_controller.books == null && _controller.failed) _onChanged();
  }

  Future<void> _pullToRefresh() async {
    await _controller.refresh();
    if (_controller.failed) {
      showAppToast(message: m.audiobooks.loadFailed, kind: ToastKind.error);
    }
  }

  void _openBook(Audiobook book) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AudiobookView(book: book, service: _controller.service),
      ),
    );
  }

  static List<SortOption> get _sortOptions => [
    (
      key: AudiobookSort.recentlyListened.id,
      label: m.audiobooks.sortRecentlyListened,
    ),
    (key: AudiobookSort.title.id, label: m.audiobooks.sortTitle),
    (key: AudiobookSort.author.id, label: m.audiobooks.sortAuthor),
    (
      key: AudiobookSort.recentlyAdded.id,
      label: m.audiobooks.sortRecentlyAdded,
    ),
  ];

  Future<void> _pickSort(BuildContext anchor, AudiobookSort current) async {
    final picked = await showSortPicker(
      anchor,
      options: _sortOptions,
      selected: current.id,
    );
    if (picked != null) await PrefsService.instance.setAudiobooksSort(picked);
  }

  Future<void> _pickAuthor(BuildContext anchor, List<String> authors) async {
    final picked = await showSortPicker(
      anchor,
      title: m.audiobooks.author,
      options: [
        (key: '', label: m.audiobooks.allAuthors),
        for (final a in authors) (key: a, label: a),
      ],
      selected: _author ?? '',
    );
    if (picked != null && mounted) {
      setState(() => _author = picked.isEmpty ? null : picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final books = _controller.books;
    if (books == null) {
      final downloaded = _controller.downloadedBooks;
      if (_controller.failed && downloaded.isNotEmpty) {
        return _DownloadedOnly(
          books: downloaded,
          scrollController: widget.scrollController,
          service: _controller.service,
          onRefresh: _pullToRefresh,
          onRetry: _controller.refresh,
          onOpen: _openBook,
        );
      }
      if (_controller.failed) {
        return _Message(
          icon: Icons.cloud_off_outlined,
          title: m.audiobooks.loadFailed,
          action: TextButton(
            onPressed: _controller.refresh,
            child: Text(m.common.retry),
          ),
        );
      }
      return const Center(child: CircularProgressIndicator());
    }

    final sort = AudiobookSort.fromId(
      context.select<PrefsService, String?>((p) => p.audiobooksSort),
    );
    final bySeries = context.select<PrefsService, bool>(
      (p) => p.audiobooksBySeries,
    );
    final authors = audiobookAuthors(books);
    // An author whose books have all gone since it was picked filters
    // nothing out rather than everything.
    final author = authors.contains(_author) ? _author : null;
    final shown = filterByAuthor(books, author);
    final continueBooks = _controller.continueBooks;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final service = _controller.service;

    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 600;
        final tileWidth = wide ? 200.0 : 170.0;

        Widget grid(List<Audiobook> list) => _BookGrid(
          books: list,
          tileWidth: tileWidth,
          service: service,
          onOpen: _openBook,
        );

        return RefreshIndicator(
          onRefresh: _pullToRefresh,
          child: CustomScrollView(
            controller: widget.scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              if (continueBooks.isNotEmpty) ...[
                _Header(title: m.audiobooks.continueListening),
                SliverToBoxAdapter(
                  child: _ContinueRow(
                    books: continueBooks,
                    cardWidth: wide ? 176 : 148,
                    service: service,
                    onOpen: _openBook,
                  ),
                ),
              ],
              if (books.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: _Message(
                    icon: Icons.auto_stories_outlined,
                    title: m.audiobooks.emptyTitle,
                    body: m.audiobooks.emptyBody,
                  ),
                )
              else ...[
                _Header(title: m.audiobooks.library),
                SliverToBoxAdapter(
                  child: _Toolbar(
                    sort: sort,
                    bySeries: bySeries,
                    author: author,
                    onSort: (anchor) => _pickSort(anchor, sort),
                    onSeries: (on) =>
                        PrefsService.instance.setAudiobooksBySeries(on),
                    onAuthor: authors.isEmpty
                        ? null
                        : (anchor) => _pickAuthor(anchor, authors),
                    onClearAuthor: () => setState(() => _author = null),
                  ),
                ),
                if (bySeries)
                  for (final group in groupBySeries(shown)) ...[
                    _Header(
                      title: group.name ?? m.audiobooks.noSeries,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    grid(group.books),
                  ]
                else
                  grid(
                    sortAudiobooks(
                      shown,
                      sort,
                      lastListened: _controller.lastListened,
                    ),
                  ),
              ],
              SliverPadding(padding: EdgeInsets.only(bottom: bottom + 16)),
            ],
          ),
        );
      },
    );
  }
}

/// The sort, the series grouping and the author filter, above the grid.
class _Toolbar extends StatelessWidget {
  final AudiobookSort sort;
  final bool bySeries;
  final String? author;
  final ValueChanged<BuildContext> onSort;
  final ValueChanged<bool> onSeries;
  final ValueChanged<BuildContext>? onAuthor;
  final VoidCallback onClearAuthor;

  const _Toolbar({
    required this.sort,
    required this.bySeries,
    required this.author,
    required this.onSort,
    required this.onSeries,
    required this.onAuthor,
    required this.onClearAuthor,
  });

  @override
  Widget build(BuildContext context) {
    final sortLabel = switch (sort) {
      AudiobookSort.recentlyListened => m.audiobooks.sortRecentlyListened,
      AudiobookSort.title => m.audiobooks.sortTitle,
      AudiobookSort.author => m.audiobooks.sortAuthor,
      AudiobookSort.recentlyAdded => m.audiobooks.sortRecentlyAdded,
    };
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 12),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          // A series lists its books in series order, so there is nothing
          // for a sort to change while they are grouped.
          Builder(
            builder: (anchor) => ActionChip(
              avatar: const Icon(Icons.sort, size: 18),
              label: Text(sortLabel),
              tooltip: m.common.sort,
              onPressed: bySeries ? null : () => onSort(anchor),
            ),
          ),
          FilterChip(
            label: Text(m.audiobooks.bySeries),
            selected: bySeries,
            onSelected: onSeries,
          ),
          if (onAuthor != null)
            Builder(
              builder: (anchor) => InputChip(
                avatar: const Icon(Icons.person_outline, size: 18),
                label: Text(author ?? m.audiobooks.allAuthors),
                selected: author != null,
                showCheckmark: false,
                onPressed: () => onAuthor!(anchor),
                onDeleted: author == null ? null : onClearAuthor,
              ),
            ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String title;
  final TextStyle? style;

  const _Header({required this.title, this.style});

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 8),
      sliver: SliverToBoxAdapter(
        child: Text(
          title,
          style: style ?? Theme.of(context).textTheme.titleMedium,
        ),
      ),
    );
  }
}

class _ContinueRow extends StatelessWidget {
  final List<Audiobook> books;
  final double cardWidth;
  final AudiobookService service;
  final ValueChanged<Audiobook> onOpen;

  const _ContinueRow({
    required this.books,
    required this.cardWidth,
    required this.service,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    return SizedBox(
      // The cover, then two lines of text, the bar and the time left, all
      // growing with the user's text size.
      height: cardWidth + 92 * textScale,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
        itemCount: books.length,
        separatorBuilder: (_, _) => const SizedBox(width: 12),
        itemBuilder: (context, i) => _ContinueCard(
          book: books[i],
          width: cardWidth,
          service: service,
          onTap: () => onOpen(books[i]),
        ),
      ),
    );
  }
}

class _ContinueCard extends StatelessWidget {
  final Audiobook book;
  final double width;
  final AudiobookService service;
  final VoidCallback onTap;

  const _ContinueCard({
    required this.book,
    required this.width,
    required this.service,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = book.progress;
    final timeLeft = formatBookTimeLeft(book);
    return SizedBox(
      width: width,
      child: ContextMenuArea(
        actions: () => bookMenuActions(context, book, service: service),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _BadgedCover(book: book, service: service),
              const SizedBox(height: 8),
              Text(
                book.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall,
              ),
              Text(
                book.author ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 8),
              if (progress != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 4,
                    color: theme.colorScheme.primary,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  ),
                ),
              if (timeLeft != null) ...[
                const SizedBox(height: 4),
                Text(
                  timeLeft,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _BookTile extends StatelessWidget {
  final Audiobook book;
  final AudiobookService service;
  final VoidCallback onTap;

  const _BookTile({
    required this.book,
    required this.service,
    required this.onTap,
  });

  static const _titleGap = 8.0;

  /// A tile's height: its square cover, as wide as the grid makes the column,
  /// plus two lines of title, the author and the time left at the current
  /// text size. A fixed aspect ratio comes out short or tall depending on the
  /// column width and text scale.
  static double extentFor(
    BuildContext context, {
    required double crossAxisExtent,
    required double maxTileWidth,
    required double spacing,
  }) {
    // The columns SliverGridDelegateWithMaxCrossAxisExtent lays out
    final columns = (crossAxisExtent / (maxTileWidth + spacing)).ceil().clamp(
      1,
      1 << 20,
    );
    final tileWidth = (crossAxisExtent - spacing * (columns - 1)) / columns;
    final textTheme = Theme.of(context).textTheme;
    double heightOf(String text, TextStyle? style, int lines) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        maxLines: lines,
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      final height = painter.height;
      painter.dispose();
      return height;
    }

    final height =
        tileWidth +
        _titleGap +
        heightOf('A\nA', textTheme.titleSmall, 2) +
        heightOf('A', textTheme.bodySmall, 1) +
        heightOf('A', textTheme.labelSmall, 1);
    return height.ceilToDouble();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.colorScheme.onSurfaceVariant;
    final timeLeft = formatBookTimeLeft(book);
    final byline = book.author ?? formatSeries(book);
    return ContextMenuArea(
      actions: () => bookMenuActions(context, book, service: service),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _BadgedCover(book: book, service: service, showProgress: true),
            const SizedBox(height: _titleGap),
            Text(
              book.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall,
            ),
            if (byline != null)
              Text(
                byline,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
            if (timeLeft != null)
              Text(
                timeLeft,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(color: muted),
              )
            else if (book.finished)
              Text(
                m.audiobooks.finished,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(color: muted),
              ),
          ],
        ),
      ),
    );
  }
}

class _BookGrid extends StatelessWidget {
  final List<Audiobook> books;
  final double tileWidth;
  final AudiobookService service;
  final ValueChanged<Audiobook> onOpen;

  const _BookGrid({
    required this.books,
    required this.tileWidth,
    required this.service,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: const EdgeInsetsDirectional.symmetric(horizontal: 16),
    sliver: SliverLayoutBuilder(
      // The first frame can come before the window has a width
      builder: (context, constraints) => constraints.crossAxisExtent <= 0
          ? const SliverToBoxAdapter()
          : SliverGrid(
              gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: tileWidth,
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                mainAxisExtent: _BookTile.extentFor(
                  context,
                  crossAxisExtent: constraints.crossAxisExtent,
                  maxTileWidth: tileWidth,
                  spacing: 16,
                ),
              ),
              delegate: SliverChildBuilderDelegate(
                (context, i) => _BookTile(
                  book: books[i],
                  service: service,
                  onTap: () => onOpen(books[i]),
                ),
                childCount: books.length,
              ),
            ),
    ),
  );
}

/// The books downloaded to this device, for when the library couldn't be
/// read and none of it was kept.
class _DownloadedOnly extends StatelessWidget {
  final List<Audiobook> books;
  final ScrollController scrollController;
  final AudiobookService service;
  final Future<void> Function() onRefresh;
  final VoidCallback onRetry;
  final ValueChanged<Audiobook> onOpen;

  const _DownloadedOnly({
    required this.books,
    required this.scrollController,
    required this.service,
    required this.onRefresh,
    required this.onRetry,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottom = MediaQuery.paddingOf(context).bottom;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 600;
        return RefreshIndicator(
          onRefresh: onRefresh,
          child: CustomScrollView(
            controller: scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverPadding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 8, 0),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      Icon(
                        Icons.cloud_off_outlined,
                        size: 20,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          m.audiobooks.loadFailed,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: onRetry,
                        child: Text(m.common.retry),
                      ),
                    ],
                  ),
                ),
              ),
              _Header(title: m.downloads.offlineDownloads),
              _BookGrid(
                books: books,
                tileWidth: wide ? 200.0 : 170.0,
                service: service,
                onOpen: onOpen,
              ),
              SliverPadding(padding: EdgeInsets.only(bottom: bottom + 16)),
            ],
          ),
        );
      },
    );
  }
}

/// A book's cover with its download badge in the top corner.
class _BadgedCover extends StatelessWidget {
  final Audiobook book;
  final AudiobookService service;
  final bool showProgress;

  const _BadgedCover({
    required this.book,
    required this.service,
    this.showProgress = false,
  });

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      BookCover(book: book, service: service, showProgress: showProgress),
      PositionedDirectional(
        top: 6,
        end: 6,
        child: BookCoverDownloadBadge(bookId: book.id),
      ),
    ],
  );
}

class _Message extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? body;
  final Widget? action;

  const _Message({
    required this.icon,
    required this.title,
    this.body,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsetsDirectional.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 64, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              title,
              style: theme.textTheme.titleLarge,
              textAlign: TextAlign.center,
            ),
            if (body != null) ...[
              const SizedBox(height: 8),
              Text(
                body!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (action != null) ...[const SizedBox(height: 16), action!],
          ],
        ),
      ),
    );
  }
}
