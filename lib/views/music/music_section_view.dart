import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/music.dart';
import 'package:jukebox_core/services/deep_link_service.dart';
import 'package:jukebox_core/services/prefs_service.dart';
import 'package:jukebox_core/services/server_version_service.dart';

import 'package:jukebox/services/music_service.dart';
import 'package:jukebox/utils/app_toast.dart';
import 'package:jukebox/views/home/home_app_bar_spec.dart';
import 'package:jukebox/views/music/album_view.dart';
import 'package:jukebox/views/music/artist_view.dart';
import 'package:jukebox/views/music/genre_view.dart';
import 'package:jukebox/views/music/music_controller.dart';
import 'package:jukebox/views/music/music_widgets.dart';
import 'package:jukebox/views/music/track_actions.dart';
import 'package:jukebox/widgets/readable_width.dart';
import 'package:jukebox/widgets/sort_picker.dart';

/// The object type of a link to an album's page, its object id made by
/// [albumLinkId].
const kAlbumLinkType = 'album';

/// The object type of a link to an artist's page, its object id the
/// artist's name.
const kArtistLinkType = 'artist';

/// Slugs can't hold `/`, so they part the two names where a name itself may
/// hold any separator.
String albumLinkId(String albumArtist, String album) =>
    '${musicSlug(albumArtist)}/${musicSlug(album)}';

MusicAlbum? albumOfLinkId(String? id) {
  final parts = id?.split('/');
  if (parts == null || parts.length != 2) return null;
  final artist = decodeMusicSlug(parts[0]);
  final album = decodeMusicSlug(parts[1]);
  if (artist == null || album == null) return null;
  return MusicAlbum(album: album, albumArtist: artist);
}

/// The names [PrefsService.musicPref] keeps the section's choices under.
abstract final class MusicPrefs {
  static const tab = 'tab';
  static const albumsSort = 'albums_sort';
  static const tracksSort = 'tracks_sort';
  static const artistsSort = 'artists_sort';
  static const genresSort = 'genres_sort';

  static String sort(MusicTab tab) => switch (tab) {
    MusicTab.albums => albumsSort,
    MusicTab.artists => artistsSort,
    MusicTab.tracks => tracksSort,
    MusicTab.genres => genresSort,
  };

  /// Whether [tab] shows as a grid, for the tabs that have one.
  static String grid(MusicTab tab) => '${tab.id}_grid';

  static bool showsGrid(PrefsService prefs, MusicTab tab) =>
      switch (prefs.musicPref(grid(tab))) {
        'true' => true,
        'false' => false,
        // Covers carry albums and artists; genres read best by name.
        _ => tab == MusicTab.albums || tab == MusicTab.artists,
      };
}

/// The Music section: swipeable Albums, Artists, Tracks and Genres tabs, the
/// last one used showing again on the next visit.
class MusicSectionView extends StatefulWidget {
  final ScrollController scrollController;
  final ValueNotifier<Future<void> Function()?>? refreshHolder;
  final ValueNotifier<HomeAppBarSpec?>? appBarSpec;
  final MusicController? controller;

  /// A link to an album's or an artist's page, which the section opens.
  /// Cleared once handled.
  final ValueNotifier<DeepLink?>? deepLink;

  const MusicSectionView({
    super.key,
    required this.scrollController,
    this.refreshHolder,
    this.appBarSpec,
    this.controller,
    this.deepLink,
  });

  @override
  State<MusicSectionView> createState() => _MusicSectionViewState();
}

class _MusicSectionViewState extends State<MusicSectionView>
    with SingleTickerProviderStateMixin {
  late final MusicController _controller =
      widget.controller ?? MusicController();

  late final TabController _tabs = TabController(
    length: MusicTab.values.length,
    vsync: this,
    initialIndex: MusicTab.fromId(
      PrefsService.instance.musicPref(MusicPrefs.tab),
    ).index,
  );

  // Each tab scrolls on its own; the shell's controller, which it scrolls
  // back to the top, goes to the tab showing.
  final _tabScrollers = [for (final _ in MusicTab.values) ScrollController()];

  MusicTab get _tab => MusicTab.values[_tabs.index];

  @override
  void initState() {
    super.initState();
    _tabs.addListener(_onTabChanged);
    PrefsService.instance.addListener(_offerAppBar);
    widget.deepLink?.addListener(_followLink);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      widget.refreshHolder?.value = _refresh;
      _offerAppBar();
      _followLink();
    });
  }

  @override
  void dispose() {
    widget.deepLink?.removeListener(_followLink);
    _tabs.removeListener(_onTabChanged);
    PrefsService.instance.removeListener(_offerAppBar);
    if (widget.refreshHolder?.value == _refresh) {
      widget.refreshHolder?.value = null;
    }
    _tabs.dispose();
    for (final s in _tabScrollers) {
      s.dispose();
    }
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  void _onTabChanged() {
    if (_tabs.indexIsChanging) return;
    PrefsService.instance.setMusicPref(MusicPrefs.tab, _tab.id);
    _offerAppBar();
    if (mounted) setState(() {});
  }

  Future<void> _refresh() => _controller.loaderFor(_tab).refresh();

  void _followLink() {
    final holder = widget.deepLink;
    final link = holder?.value;
    if (holder == null || link == null || !mounted) return;
    holder.value = null;
    final service = _controller.service;
    switch (link.objectType) {
      case kAlbumLinkType:
        if (albumOfLinkId(link.objectId) case final album?) {
          AlbumView.open(context, album, service: service);
        }
      case kArtistLinkType:
        if (link.objectId case final name?) {
          ArtistView.open(context, name, service: service);
        }
    }
  }

  void _offerAppBar() {
    final holder = widget.appBarSpec;
    if (holder == null || !mounted) return;
    final tab = _tab;
    if (tab == MusicTab.tracks) {
      holder.value = const HomeAppBarSpec();
      return;
    }
    final grid = MusicPrefs.showsGrid(PrefsService.instance, tab);
    holder.value = HomeAppBarSpec(
      actions: [
        IconButton(
          tooltip: grid ? m.music.showAsList : m.music.showAsGrid,
          icon: Icon(
            grid ? Icons.view_list_outlined : Icons.grid_view_outlined,
          ),
          onPressed: () => PrefsService.instance.setMusicPref(
            MusicPrefs.grid(tab),
            '${!grid}',
          ),
        ),
      ],
    );
  }

  String _tabLabel(MusicTab tab) => switch (tab) {
    MusicTab.albums => m.music.albums,
    MusicTab.artists => m.music.artists,
    MusicTab.tracks => m.music.tracks,
    MusicTab.genres => m.music.genres,
  };

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 600;
    return Column(
      children: [
        TabBar(
          controller: _tabs,
          // A wide window keeps the tabs together at the start rather than
          // spread across its whole width.
          isScrollable: wide,
          tabAlignment: wide ? TabAlignment.start : TabAlignment.fill,
          tabs: [for (final tab in MusicTab.values) Tab(text: _tabLabel(tab))],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabs,
            children: [
              for (final tab in MusicTab.values)
                _KeepAlive(
                  child: _MusicTabView(
                    tab: tab,
                    controller: _controller,
                    scrollController: tab == _tab
                        ? widget.scrollController
                        : _tabScrollers[tab.index],
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// One tab's list: loaded the first time it shows, from the cache and then
/// the server.
class _MusicTabView extends StatefulWidget {
  final MusicTab tab;
  final MusicController controller;
  final ScrollController scrollController;

  const _MusicTabView({
    required this.tab,
    required this.controller,
    required this.scrollController,
  });

  @override
  State<_MusicTabView> createState() => _MusicTabViewState();
}

class _MusicTabViewState extends State<_MusicTabView> {
  MusicLoader<List<Object>> get _loader =>
      widget.controller.loaderFor(widget.tab);
  MusicService get _service => widget.controller.service;

  @override
  void initState() {
    super.initState();
    _loader.addListener(_onChanged);
    _loader.loadOnce();
  }

  @override
  void dispose() {
    _loader.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _pullToRefresh() async {
    await _loader.refresh();
    if (_loader.failed) {
      showAppToast(message: m.music.loadFailed, kind: ToastKind.error);
    }
  }

  // A library's tracks run to the thousands: sorted once per answer and
  // order, not on every rebuild.
  (Object, Object, List<Object>)? _sorted;

  List<T> _sortedOnce<T extends Object>(
    List<T> items,
    Object order,
    List<T> Function() sort,
  ) {
    final memo = _sorted;
    if (memo != null && identical(memo.$1, items) && memo.$2 == order) {
      return memo.$3 as List<T>;
    }
    final sorted = sort();
    _sorted = (items, order, sorted);
    return sorted;
  }

  static List<SortOption> get _albumSorts => [
    (key: AlbumSort.title.id, label: m.music.sortTitle),
    (key: AlbumSort.artist.id, label: m.music.sortArtist),
    (key: AlbumSort.year.id, label: m.music.sortYear),
    (key: AlbumSort.recentlyAdded.id, label: m.music.sortRecentlyAdded),
  ];

  static List<SortOption> get _trackSorts => [
    (key: TrackSort.title.id, label: m.music.sortTitle),
    (key: TrackSort.artist.id, label: m.music.sortArtist),
    (key: TrackSort.album.id, label: m.music.sortAlbum),
  ];

  // Older servers don't say how many tracks an artist has or when they came in
  static List<SortOption> get _artistSorts => [
    (key: ArtistSort.alphabetical.id, label: m.common.sortName),
    if (ServerFeature.artistCounts) ...[
      (key: ArtistSort.mostTracks.id, label: m.common.sortMostSongs),
      (key: ArtistSort.recentlyAdded.id, label: m.common.sortRecentlyAdded),
    ],
  ];

  static List<SortOption> get _genreSorts => [
    (key: GenreSort.alphabetical.id, label: m.common.sortName),
    (key: GenreSort.mostTracks.id, label: m.common.sortMostSongs),
  ];

  @override
  Widget build(BuildContext context) {
    final items = _loader.value;
    if (items == null) {
      if (_loader.failed) {
        return MusicMessage(
          icon: Icons.cloud_off_outlined,
          title: m.music.loadFailed,
          action: TextButton(
            onPressed: _loader.refresh,
            child: Text(m.common.retry),
          ),
        );
      }
      return const Center(child: CircularProgressIndicator());
    }

    final prefs = PrefsService.instance;
    // Only this tab's own choices rebuild it.
    context.select<PrefsService, (String?, String?)>(
      (p) => (
        p.musicPref(MusicPrefs.grid(widget.tab)),
        p.musicPref(MusicPrefs.sort(widget.tab)),
      ),
    );
    final bottom = MediaQuery.paddingOf(context).bottom;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final wide = width >= 600;
        // A list's rows stay readable on a wide window; a grid keeps the
        // whole width and grows columns instead.
        final listGutter = math.max(0.0, (width - kReadableWidth) / 2);
        final grid =
            widget.tab != MusicTab.tracks &&
            MusicPrefs.showsGrid(prefs, widget.tab);

        return RefreshIndicator(
          onRefresh: _pullToRefresh,
          child: CustomScrollView(
            key: PageStorageKey('music-${widget.tab.id}'),
            controller: widget.scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              if (items.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: MusicMessage(
                    icon: Icons.library_music_outlined,
                    title: m.music.emptyTitle,
                    body: m.music.emptyBody,
                  ),
                )
              else
                ..._content(
                  context,
                  prefs: prefs,
                  grid: grid,
                  wide: wide,
                  listGutter: listGutter,
                ),
              SliverPadding(padding: EdgeInsets.only(bottom: bottom + 16)),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _content(
    BuildContext context, {
    required PrefsService prefs,
    required bool grid,
    required bool wide,
    required double listGutter,
  }) {
    final listPadding = EdgeInsetsDirectional.symmetric(horizontal: listGutter);
    final controller = widget.controller;
    final service = _service;

    switch (widget.tab) {
      case MusicTab.albums:
        final sort = AlbumSort.fromId(prefs.musicPref(MusicPrefs.albumsSort));
        final all = controller.albums.value!;
        final albums = _sortedOnce(all, sort, () => sortAlbums(all, sort));
        void open(MusicAlbum album) =>
            AlbumView.open(context, album, service: service);
        return [
          _SortBar(
            start: grid ? 16 : listGutter + 16,
            options: _albumSorts,
            selected: sort.id,
            onPicked: (id) => prefs.setMusicPref(MusicPrefs.albumsSort, id),
          ),
          if (grid)
            AlbumGrid(
              albums: albums,
              service: service,
              wide: wide,
              onOpen: open,
            )
          else
            SliverPadding(
              padding: listPadding,
              sliver: SliverList.builder(
                itemCount: albums.length,
                itemBuilder: (context, i) => AlbumRow(
                  key: ValueKey('album-${albums[i].key}'),
                  album: albums[i],
                  service: service,
                  onTap: () => open(albums[i]),
                ),
              ),
            ),
        ];
      case MusicTab.artists:
        final options = _artistSorts;
        final picked = ArtistSort.fromId(
          prefs.musicPref(MusicPrefs.artistsSort),
        );
        final sort = options.any((o) => o.key == picked.id)
            ? picked
            : ArtistSort.alphabetical;
        final all = controller.artists.value!;
        final artists = _sortedOnce(all, sort, () => sortArtists(all, sort));
        void open(MusicArtist artist) => ArtistView.open(
          context,
          artist.name,
          cover: artist.cover,
          service: service,
        );
        return [
          if (options.length > 1)
            _SortBar(
              start: grid ? 16 : listGutter + 16,
              options: options,
              selected: sort.id,
              onPicked: (id) => prefs.setMusicPref(MusicPrefs.artistsSort, id),
            )
          else
            const SliverPadding(padding: EdgeInsetsDirectional.only(top: 12)),
          if (grid)
            CoverGrid(
              itemCount: artists.length,
              maxTileWidth: wide ? 180 : 150,
              lineStyles: CoverTile.lineStyles(context, sub: false),
              itemBuilder: (context, i) => CoverTile(
                key: ValueKey('artist-${artists[i].name}'),
                cover: MusicCover(
                  url: artists[i].cover,
                  service: service,
                  icon: Icons.person_outline,
                  circle: true,
                ),
                title: artists[i].name,
                onTap: () => open(artists[i]),
              ),
            )
          else
            SliverPadding(
              padding: listPadding,
              sliver: SliverList.builder(
                itemCount: artists.length,
                itemBuilder: (context, i) => ArtistRow(
                  key: ValueKey('artist-${artists[i].name}'),
                  artist: artists[i],
                  service: service,
                  onTap: () => open(artists[i]),
                ),
              ),
            ),
        ];
      case MusicTab.tracks:
        final sort = TrackSort.fromId(prefs.musicPref(MusicPrefs.tracksSort));
        final all = controller.tracks.value!;
        final tracks = _sortedOnce(all, sort, () => sortTracks(all, sort));
        return [
          _SortBar(
            start: listGutter + 16,
            end: listGutter + 16,
            options: _trackSorts,
            selected: sort.id,
            onPicked: (id) => prefs.setMusicPref(MusicPrefs.tracksSort, id),
            trailing: PlayShuffleButtons(
              tracks: tracks,
              service: service,
              dense: true,
            ),
          ),
          SliverPadding(
            padding: listPadding,
            sliver: SliverList.builder(
              itemCount: tracks.length,
              itemBuilder: (context, i) => TrackRow(
                key: ValueKey('track-${tracks[i].id}'),
                track: tracks[i],
                service: service,
                onTap: () =>
                    playTracks(context, tracks, index: i, service: service),
                actions: () =>
                    trackMenuActions(context, tracks[i], service: service),
              ),
            ),
          ),
        ];
      case MusicTab.genres:
        final sort = GenreSort.fromId(prefs.musicPref(MusicPrefs.genresSort));
        final all = controller.genres.value!;
        final genres = _sortedOnce(all, sort, () => sortGenres(all, sort));
        void open(MusicGenre genre) =>
            GenreView.open(context, genre, service: service);
        return [
          _SortBar(
            start: grid ? 16 : listGutter + 16,
            options: _genreSorts,
            selected: sort.id,
            onPicked: (id) => prefs.setMusicPref(MusicPrefs.genresSort, id),
          ),
          if (grid)
            CoverGrid(
              itemCount: genres.length,
              maxTileWidth: wide ? 200 : 170,
              lineStyles: CoverTile.lineStyles(context),
              itemBuilder: (context, i) => CoverTile(
                key: ValueKey('genre-${genres[i].name}'),
                cover: MusicCover(
                  url: genres[i].cover,
                  service: service,
                  icon: Icons.category_outlined,
                ),
                title: genres[i].name,
                subtitle: m.music.trackCount(genres[i].trackCount),
                onTap: () => open(genres[i]),
              ),
            )
          else
            SliverPadding(
              padding: listPadding,
              sliver: SliverList.builder(
                itemCount: genres.length,
                itemBuilder: (context, i) => GenreRow(
                  key: ValueKey('genre-${genres[i].name}'),
                  genre: genres[i],
                  service: service,
                  onTap: () => open(genres[i]),
                ),
              ),
            ),
        ];
    }
  }
}

/// The sort chip above a tab's list.
class _SortBar extends StatelessWidget {
  final double start;
  final double end;
  final List<SortOption> options;
  final String selected;
  final ValueChanged<String> onPicked;

  /// Beside the chip, at the far end.
  final Widget? trailing;

  const _SortBar({
    required this.start,
    this.end = 16,
    required this.options,
    required this.selected,
    required this.onPicked,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final trailing = this.trailing;
    return SliverPadding(
      padding: EdgeInsetsDirectional.fromSTEB(start, 12, end, 12),
      sliver: SliverToBoxAdapter(
        child: Row(
          children: [
            Expanded(child: _chip()),
            ?trailing,
          ],
        ),
      ),
    );
  }

  Widget _chip() {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: SortChip(options: options, selected: selected, onSorted: onPicked),
    );
  }
}

/// Keeps a tab's list, and where it was scrolled to, while another tab shows.
class _KeepAlive extends StatefulWidget {
  final Widget child;

  const _KeepAlive({required this.child});

  @override
  State<_KeepAlive> createState() => _KeepAliveState();
}

class _KeepAliveState extends State<_KeepAlive>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
