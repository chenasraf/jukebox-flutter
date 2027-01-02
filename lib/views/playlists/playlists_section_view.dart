import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/playlist.dart';
import 'package:jukebox_core/services/prefs_service.dart';
import 'package:jukebox_core/utils/text_direction.dart';

import 'package:jukebox/utils/app_toast.dart';
import 'package:jukebox/views/home/home_app_bar_spec.dart';
import 'package:jukebox/views/music/music_widgets.dart';
import 'package:jukebox/views/playlists/playlist_actions.dart';
import 'package:jukebox/views/playlists/playlist_view.dart';
import 'package:jukebox/views/playlists/playlist_widgets.dart';
import 'package:jukebox/views/playlists/playlists_controller.dart';
import 'package:jukebox/widgets/context_menu.dart';
import 'package:jukebox/widgets/readable_width.dart';
import 'package:jukebox/widgets/sort_picker.dart';

/// The Playlists section: the listener's playlists, then the ones shared
/// with them, each with a mosaic of its first items' covers.
class PlaylistsSectionView extends StatefulWidget {
  final ScrollController scrollController;
  final ValueNotifier<Future<void> Function()?>? refreshHolder;
  final ValueNotifier<HomeAppBarSpec?>? appBarSpec;
  final PlaylistsController? controller;

  const PlaylistsSectionView({
    super.key,
    required this.scrollController,
    this.refreshHolder,
    this.appBarSpec,
    this.controller,
  });

  @override
  State<PlaylistsSectionView> createState() => _PlaylistsSectionViewState();
}

class _PlaylistsSectionViewState extends State<PlaylistsSectionView> {
  late final PlaylistsController _controller =
      widget.controller ?? PlaylistsController();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChanged);
    _controller.load();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.refreshHolder?.value = _controller.refresh;
      widget.appBarSpec?.value = HomeAppBarSpec(
        actions: [
          IconButton(
            key: const ValueKey('new-playlist'),
            tooltip: m.playlists.newPlaylist,
            icon: const Icon(Icons.add_rounded),
            onPressed: _create,
          ),
        ],
      );
    });
  }

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    if (widget.refreshHolder?.value == _controller.refresh) {
      widget.refreshHolder?.value = null;
    }
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _pullToRefresh() async {
    await _controller.refresh();
    if (_controller.failed) {
      showAppToast(message: m.playlists.loadFailed, kind: ToastKind.error);
    }
  }

  Future<void> _create() async {
    final created = await createPlaylist(context, service: _controller.service);
    if (created == null || !mounted) return;
    _controller.reread();
    await _open(created);
  }

  Future<void> _open(PlaylistSummary playlist) async {
    await PlaylistView.open(context, playlist, service: _controller.service);
    _controller.reread();
  }

  @override
  Widget build(BuildContext context) {
    final playlists = _controller.playlists;
    if (playlists == null) {
      return Center(
        child: _controller.failed
            ? MusicMessage(
                icon: Icons.cloud_off_outlined,
                title: m.playlists.loadFailed,
                action: TextButton(
                  onPressed: _controller.refresh,
                  child: Text(m.common.retry),
                ),
              )
            : const CircularProgressIndicator(),
      );
    }
    final sort = PlaylistSort.fromId(
      context.select<PrefsService, String?>((p) => p.sortPref(_sortPref)),
    );
    final own = sortPlaylists(_controller.own, sort);
    final shared = sortPlaylists(_controller.shared, sort);
    _sort = sort;
    return LayoutBuilder(
      builder: (context, constraints) {
        _gutter = math.max(0.0, (constraints.maxWidth - kReadableWidth) / 2);
        return _scroller(playlists, own, shared);
      },
    );
  }

  /// Keeps rows readable on a wide window.
  double _gutter = 0;

  static const _sortPref = 'playlists';
  PlaylistSort _sort = PlaylistSort.alphabetical;

  static List<SortOption> get _sortOptions => [
    (key: PlaylistSort.alphabetical.id, label: m.common.sortName),
    (key: PlaylistSort.recentlyChanged.id, label: m.common.sortRecentlyChanged),
    (key: PlaylistSort.mostItems.id, label: m.common.sortMostItems),
  ];

  Widget _readable(Widget sliver) => SliverPadding(
    padding: EdgeInsetsDirectional.symmetric(horizontal: _gutter),
    sliver: sliver,
  );

  Widget _scroller(
    List<PlaylistSummary> playlists,
    List<PlaylistSummary> own,
    List<PlaylistSummary> shared,
  ) {
    return RefreshIndicator(
      onRefresh: _pullToRefresh,
      child: CustomScrollView(
        controller: widget.scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          if (playlists.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: MusicMessage(
                icon: Icons.queue_music_rounded,
                title: m.playlists.emptyTitle,
                body: m.playlists.emptyBody,
                action: FilledButton.icon(
                  onPressed: _create,
                  icon: const Icon(Icons.add_rounded),
                  label: Text(m.playlists.newPlaylist),
                ),
              ),
            )
          else
            _readable(
              SliverPadding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: SortChip(
                      options: _sortOptions,
                      selected: _sort.id,
                      onSorted: (id) =>
                          PrefsService.instance.setSortPref(_sortPref, id),
                    ),
                  ),
                ),
              ),
            ),
          if (own.isNotEmpty && shared.isNotEmpty)
            _readable(_Heading(m.playlists.yours)),
          _list(own),
          if (shared.isNotEmpty) _readable(_Heading(m.playlists.sharedWithYou)),
          _list(shared),
          SliverPadding(
            padding: EdgeInsetsDirectional.only(
              bottom: MediaQuery.paddingOf(context).bottom + 16,
            ),
          ),
        ],
      ),
    );
  }

  Widget _list(List<PlaylistSummary> playlists) => _readable(
    SliverList.builder(
      itemCount: playlists.length,
      itemBuilder: (context, i) {
        final playlist = playlists[i];
        return PlaylistRow(
          key: ValueKey('playlist-${playlist.id}'),
          playlist: playlist,
          covers: _controller.coversOf(playlist),
          onTap: () => _open(playlist),
          actions: () => playlistManageActions(
            context,
            playlist,
            service: _controller.service,
            onChanged: (_) => _controller.reread(),
            onDeleted: _controller.reread,
          ),
        );
      },
    ),
  );
}

class _Heading extends StatelessWidget {
  final String title;

  const _Heading(this.title);

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 4),
    sliver: SliverToBoxAdapter(
      child: Text(title, style: Theme.of(context).textTheme.titleSmall),
    ),
  );
}

/// A playlist in the list: its mosaic, name, what fills it and how much, and
/// its description.
class PlaylistRow extends StatelessWidget {
  final PlaylistSummary playlist;
  final List<String> covers;
  final VoidCallback onTap;
  final List<ContextMenuAction> Function() actions;

  const PlaylistRow({
    super.key,
    required this.playlist,
    required this.covers,
    required this.onTap,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final description = playlist.description;
    final hasMenu = actions().isNotEmpty;
    final tile = ListTile(
      onTap: onTap,
      contentPadding: hasMenu ? ContextMenuButton.tilePadding : null,
      leading: SizedBox(
        width: 56,
        child: PlaylistMosaic(
          covers: covers,
          smart: playlist.smart,
          shared: playlist.shared,
        ),
      ),
      title: Text(
        playlist.name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textDirection: detectTextDirection(playlist.name),
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            playlistSubtitle(playlist),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (description != null)
            Text(
              description,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textDirection: detectTextDirection(description),
            ),
        ],
      ),
      trailing: hasMenu ? ContextMenuButton(actions: actions) : null,
    );
    if (!hasMenu) return tile;
    return ContextMenuArea(actions: actions, child: tile);
  }
}
