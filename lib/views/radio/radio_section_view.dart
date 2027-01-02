import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/radio.dart';
import 'package:jukebox_core/services/deep_link_service.dart';
import 'package:jukebox_core/services/diagnostic_log.dart';
import 'package:jukebox_core/services/prefs_service.dart';

import 'package:jukebox/player/radio_kind.dart';
import 'package:jukebox/services/radio_service.dart';
import 'package:jukebox/utils/app_toast.dart';
import 'package:jukebox/views/home/home_app_bar_spec.dart';
import 'package:jukebox/views/music/music_widgets.dart';
import 'package:jukebox/views/player/player_scope.dart';
import 'package:jukebox/views/radio/radio_controller.dart';
import 'package:jukebox/views/radio/radio_widgets.dart';
import 'package:jukebox/widgets/context_menu.dart';
import 'package:jukebox/widgets/readable_width.dart';
import 'package:jukebox/widgets/search_field.dart';
import 'package:jukebox/widgets/sort_picker.dart';

/// A [DeepLink] to a saved station, by its Radio Browser id, which plays it.
const kStationLinkType = 'station';

/// A genre to browse: a Radio Browser tag, lowercase English whatever the
/// language, and what it is called.
typedef RadioGenre = ({String tag, String Function() label});

/// The genres offered to browse, the same as the web's.
final List<RadioGenre> radioGenres = [
  (tag: 'pop', label: () => m.radio.genrePop),
  (tag: 'rock', label: () => m.radio.genreRock),
  (tag: 'jazz', label: () => m.radio.genreJazz),
  (tag: 'classical', label: () => m.radio.genreClassical),
  (tag: 'news', label: () => m.radio.genreNews),
  (tag: 'talk', label: () => m.radio.genreTalk),
  (tag: 'electronic', label: () => m.radio.genreElectronic),
  (tag: 'hip hop', label: () => m.radio.genreHipHop),
  (tag: 'country', label: () => m.radio.genreCountry),
  (tag: 'oldies', label: () => m.radio.genreOldies),
  (tag: 'ambient', label: () => m.radio.genreAmbient),
  (tag: 'chillout', label: () => m.radio.genreChillout),
];

/// The Radio section, as on the web: popular stations and genres to browse,
/// then the favourites and every saved station. The search above them finds
/// more on Radio Browser. Whatever is found or browsed plays as it is, and is
/// saved only when asked.
class RadioSectionView extends StatefulWidget {
  final ScrollController scrollController;
  final ValueNotifier<Future<void> Function()?>? refreshHolder;
  final ValueNotifier<HomeAppBarSpec?>? appBarSpec;

  /// A station to play once the section shows, such as a search result.
  final ValueNotifier<DeepLink?>? deepLink;
  final RadioController? controller;

  /// How long typing has to pause before a search goes out.
  final Duration debounce;

  const RadioSectionView({
    super.key,
    required this.scrollController,
    this.refreshHolder,
    this.appBarSpec,
    this.deepLink,
    this.controller,
    this.debounce = const Duration(milliseconds: 400),
  });

  @override
  State<RadioSectionView> createState() => _RadioSectionViewState();
}

class _RadioSectionViewState extends State<RadioSectionView> {
  late final RadioController _controller =
      widget.controller ?? RadioController.instance;

  final _query = TextEditingController();
  final _searchFocus = FocusNode();
  Timer? _debounce;
  List<RadioStation>? _results;
  bool _searching = false;
  bool _searchFailed = false;

  /// The genre being browsed, in place of a typed search.
  RadioGenre? _genre;

  /// Bumped by each search, so only the latest one writes its results.
  int _latestSearch = 0;

  PopularStations? _popular;
  bool _popularFailed = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChanged);
    _controller.load();
    unawaited(_loadPopular());
    widget.deepLink?.addListener(_followLink);
    PrefsService.instance.addListener(_onPrefs);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _followLink();
      widget.refreshHolder?.value = _refresh;
      _offerAppBar();
    });
  }

  void _onPrefs() {
    _offerAppBar();
    if (mounted) setState(() {});
  }

  static const _sortPref = 'stations';

  StationSort get _sort =>
      StationSort.fromId(PrefsService.instance.sortPref(_sortPref));

  void _offerAppBar() {
    final holder = widget.appBarSpec;
    if (holder == null || !mounted) return;
    final grid = PrefsService.instance.radioAsGrid;
    holder.value = HomeAppBarSpec(
      actions: [
        SortButton(
          key: const ValueKey('radio-sort'),
          options: [
            (key: StationSort.alphabetical.id, label: m.common.sortName),
            (key: StationSort.country.id, label: m.common.sortCountry),
          ],
          selected: _sort.id,
          onSorted: (id) => PrefsService.instance.setSortPref(_sortPref, id),
        ),
        IconButton(
          key: const ValueKey('radio-layout'),
          tooltip: grid ? m.radio.showAsList : m.radio.showAsGrid,
          icon: Icon(
            grid ? Icons.view_list_outlined : Icons.grid_view_outlined,
          ),
          onPressed: () => PrefsService.instance.setRadioAsGrid(!grid),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    _searchFocus.dispose();
    _controller.removeListener(_onChanged);
    PrefsService.instance.removeListener(_onPrefs);
    widget.deepLink?.removeListener(_followLink);
    if (widget.refreshHolder?.value == _refresh) {
      widget.refreshHolder?.value = null;
    }
    super.dispose();
  }

  /// The station a link named before the stations had loaded.
  String? _pending;

  void _onChanged() {
    _playPending();
    if (mounted) setState(() {});
  }

  void _followLink() {
    final holder = widget.deepLink;
    final link = holder?.value;
    if (holder == null || link == null || !mounted) return;
    holder.value = null;
    if (link.objectType != kStationLinkType) return;
    _pending = link.objectId;
    _playPending();
  }

  void _playPending() {
    final uuid = _pending;
    final stations = _controller.stations;
    if (uuid == null || stations == null || !mounted) return;
    final station = stations.where((s) => s.remoteUuid == uuid).firstOrNull;
    // The cached list may not have it yet; the server's answer can.
    if (station == null && _controller.refreshing) return;
    _pending = null;
    if (station != null) playStation(context, station);
  }

  Future<void> _refresh() async {
    await Future.wait([_controller.refresh(), _loadPopular()]);
  }

  Future<void> _pullToRefresh() async {
    await _refresh();
    if (_controller.failed) {
      showAppToast(message: m.radio.loadFailed, kind: ToastKind.error);
    }
  }

  Future<void> _loadPopular() async {
    if (_popularFailed) setState(() => _popularFailed = false);
    try {
      final popular = await _controller.service.fetchPopular();
      if (mounted) setState(() => _popular = popular);
    } catch (e) {
      DiagnosticLog.instance.warning('radio', 'Popular not read: $e');
      if (mounted) setState(() => _popularFailed = true);
    }
  }

  String get _term => _query.text.trim();

  /// Whether results take the saved stations' place: while there's a search
  /// term or a genre.
  bool get _showingResults => _term.isNotEmpty || _genre != null;

  void _onTyped() {
    _debounce?.cancel();
    if (_term.isNotEmpty) {
      // Typing a name replaces the genre being browsed.
      _genre = null;
      _debounce = Timer(widget.debounce, _search);
    } else if (_genre == null) {
      _search();
    }
    setState(() {});
  }

  void _browse(RadioGenre genre) {
    _query.clear();
    _genre = genre;
    _search();
  }

  void _clearSearch() {
    _query.clear();
    _genre = null;
    _search();
  }

  Future<void> _search() async {
    _debounce?.cancel();
    final term = _term;
    final genre = _genre;
    final search = ++_latestSearch;
    if (term.isEmpty && genre == null) {
      setState(() {
        _results = null;
        _searching = false;
        _searchFailed = false;
      });
      return;
    }
    setState(() {
      _searching = true;
      _searchFailed = false;
    });
    try {
      final found = genre != null
          ? await _controller.service.byTag(genre.tag)
          : await _controller.service.search(term);
      if (!mounted || search != _latestSearch) return;
      setState(() {
        _results = found;
        _searching = false;
      });
    } catch (e) {
      DiagnosticLog.instance.warning('radio', 'Search failed: $e');
      if (!mounted || search != _latestSearch) return;
      setState(() {
        _results = null;
        _searching = false;
        _searchFailed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final stations = _controller.stations;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final asGrid = PrefsService.instance.radioAsGrid;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final wide = width >= 600;
        // A list's rows stay readable on a wide window; a grid keeps the
        // whole width and grows columns instead. The headings, the search
        // and the Now playing card line up with either.
        final gutter = asGrid
            ? 0.0
            : math.max(0.0, (width - kReadableWidth) / 2);
        final tileWidth = wide ? 180.0 : 140.0;
        final stationList = _StationList(
          controller: _controller,
          asGrid: asGrid,
          gutter: gutter,
          tileWidth: tileWidth,
        );

        final searchBar = SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              gutter + 16,
              8,
              gutter + 16,
              4,
            ),
            child: _ReadableStart(
              child: SearchField(
                key: const ValueKey('radio-search-field'),
                controller: _query,
                focusNode: _searchFocus,
                hintText: m.radio.search,
                onChanged: (_) => _onTyped(),
              ),
            ),
          ),
        );

        return RefreshIndicator(
          onRefresh: _pullToRefresh,
          child: CustomScrollView(
            key: const PageStorageKey('radio'),
            controller: widget.scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              searchBar,
              if (_showingResults)
                ..._resultSlivers(stationList, gutter)
              else
                ..._stationSlivers(stations, stationList, gutter, tileWidth),
              SliverPadding(padding: EdgeInsets.only(bottom: bottom + 16)),
            ],
          ),
        );
      },
    );
  }

  List<Widget> _resultSlivers(_StationList list, double gutter) {
    final genre = _genre;
    final heading = genre == null
        ? MusicHeader(title: m.radio.results, start: gutter + 16)
        : SliverPadding(
            padding: EdgeInsetsDirectional.only(start: gutter, end: gutter),
            sliver: SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        genre.label(),
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    IconButton(
                      key: const ValueKey('radio-genre-clear'),
                      tooltip: m.common.clearSearch,
                      icon: const Icon(Icons.close_rounded),
                      onPressed: _clearSearch,
                    ),
                  ],
                ),
              ),
            ),
          );
    final results = _results;
    Widget message(Widget child) =>
        SliverFillRemaining(hasScrollBody: false, child: child);
    if (_searching && results == null) {
      return [
        heading,
        message(const Center(child: CircularProgressIndicator())),
      ];
    }
    if (_searchFailed) {
      return [
        heading,
        message(
          MusicMessage(
            icon: Icons.cloud_off_outlined,
            title: m.radio.searchFailed,
            action: TextButton(onPressed: _search, child: Text(m.common.retry)),
          ),
        ),
      ];
    }
    if (results == null) return [heading];
    if (results.isEmpty) {
      return [
        heading,
        message(
          MusicMessage(
            icon: Icons.search_off_rounded,
            title: m.radio.noResults,
          ),
        ),
      ];
    }
    return [
      heading,
      if (_searching)
        const SliverToBoxAdapter(child: LinearProgressIndicator(minHeight: 2)),
      list.sliver(context, 'result', results),
    ];
  }

  List<Widget> _browseSlivers(
    _StationList list,
    double gutter,
    double tileWidth,
  ) {
    final popular = _popular;
    return [
      if (_popularFailed)
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(
              gutter + 16,
              12,
              gutter + 16,
              4,
            ),
            child: _ReadableStart(
              child: Card.filled(
                child: ListTile(
                  leading: const Icon(Icons.cloud_off_outlined),
                  title: Text(m.radio.popularFailed),
                  trailing: TextButton(
                    key: const ValueKey('radio-popular-retry'),
                    onPressed: _loadPopular,
                    child: Text(m.common.retry),
                  ),
                ),
              ),
            ),
          ),
        )
      else if (popular == null)
        const SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsetsDirectional.all(24),
            child: Center(child: CircularProgressIndicator()),
          ),
        )
      else
        for (final (key, title, items) in [
          ('nearby', m.radio.popularNearby, popular.nearby),
          ('worldwide', m.radio.popularWorldwide, popular.worldwide),
        ])
          if (items.isNotEmpty) ...[
            MusicHeader(title: title, start: gutter + 16),
            SliverToBoxAdapter(
              child: list.row(context, key, items, gutter: gutter),
            ),
          ],
      MusicHeader(title: m.radio.genres, start: gutter + 16),
      SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsetsDirectional.symmetric(horizontal: gutter + 16),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final genre in radioGenres)
                ActionChip(
                  key: ValueKey('genre-${genre.tag}'),
                  label: Text(genre.label()),
                  onPressed: () => _browse(genre),
                ),
            ],
          ),
        ),
      ),
    ];
  }

  List<Widget> _stationSlivers(
    List<RadioStation>? stations,
    _StationList list,
    double gutter,
    double tileWidth,
  ) {
    final nowPlaying = _UnsavedNowPlaying(
      controller: _controller,
      gutter: gutter,
    );
    final browse = _browseSlivers(list, gutter, tileWidth);
    if (stations == null) {
      return [
        nowPlaying,
        ...browse,
        SliverFillRemaining(
          hasScrollBody: false,
          child: _controller.failed
              ? MusicMessage(
                  icon: Icons.cloud_off_outlined,
                  title: m.radio.loadFailed,
                  action: TextButton(
                    onPressed: _controller.refresh,
                    child: Text(m.common.retry),
                  ),
                )
              : const Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    if (stations.isEmpty) {
      return [
        nowPlaying,
        ...browse,
        SliverFillRemaining(
          hasScrollBody: false,
          child: MusicMessage(
            icon: Icons.radio_outlined,
            title: m.radio.emptyTitle,
            body: m.radio.emptyBody,
            action: FilledButton.icon(
              onPressed: _searchFocus.requestFocus,
              icon: const Icon(Icons.search_rounded),
              label: Text(m.radio.search),
            ),
          ),
        ),
      ];
    }
    final sort = _sort;
    final favorites = sortStationsBy(_controller.favorites, sort);
    return [
      nowPlaying,
      ...browse,
      if (favorites.isNotEmpty) ...[
        MusicHeader(title: m.radio.favorites, start: gutter + 16),
        list.sliver(context, 'favorite', favorites),
      ],
      MusicHeader(title: m.radio.stations, start: gutter + 16),
      list.sliver(context, 'station', sortStationsBy(stations, sort)),
    ];
  }
}

/// Lays out stations as a list, a grid or a row, saved or not: a station the
/// user saved shows as their saved copy, with its star and full menu, and
/// any other with a button that saves it.
class _StationList {
  final RadioController controller;
  final bool asGrid;
  final double gutter;
  final double tileWidth;

  const _StationList({
    required this.controller,
    required this.asGrid,
    required this.gutter,
    required this.tileWidth,
  });

  List<ContextMenuAction> _menu(
    BuildContext context,
    RadioStation station, {
    required bool saved,
  }) => saved
      ? stationMenuActions(context, station, controller: controller)
      : unsavedStationMenuActions(context, station, controller: controller);

  Widget _tile(BuildContext context, String group, RadioStation found) {
    final copy = controller.savedCopy(found.remoteUuid);
    final station = copy ?? found;
    return StationTile(
      key: ValueKey('$group-${station.remoteUuid}'),
      station: station,
      onTap: () => playStation(context, station),
      badge: copy != null
          ? null
          : SaveStationButton(station: station, controller: controller),
      actions: () => _menu(context, station, saved: copy != null),
    );
  }

  Widget _row(BuildContext context, String group, RadioStation found) {
    final copy = controller.savedCopy(found.remoteUuid);
    final station = copy ?? found;
    return StationRow(
      key: ValueKey('$group-${station.remoteUuid}'),
      station: station,
      onTap: () => playStation(context, station),
      actions: () => _menu(context, station, saved: copy != null),
      trailing: copy != null
          ? FavoriteStationButton(station: station, controller: controller)
          : SaveStationButton(station: station, controller: controller),
    );
  }

  /// [items] as the list or grid the layout picks.
  Widget sliver(BuildContext context, String group, List<RadioStation> items) {
    if (!asGrid) {
      return SliverPadding(
        padding: EdgeInsetsDirectional.symmetric(horizontal: gutter),
        sliver: SliverList.builder(
          itemCount: items.length,
          itemBuilder: (context, i) => _row(context, group, items[i]),
        ),
      );
    }
    return SliverPadding(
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
                  mainAxisExtent: StationTile.extentFor(
                    context,
                    crossAxisExtent: constraints.crossAxisExtent,
                    maxTileWidth: tileWidth,
                    spacing: 16,
                  ),
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, i) => _tile(context, group, items[i]),
                  childCount: items.length,
                ),
              ),
      ),
    );
  }

  /// [items] as one row of tiles that scrolls sideways, whatever the layout.
  Widget row(
    BuildContext context,
    String group,
    List<RadioStation> items, {
    required double gutter,
  }) {
    final height = StationTile.extentFor(
      context,
      crossAxisExtent: tileWidth,
      maxTileWidth: tileWidth,
      spacing: 16,
    );
    return SizedBox(
      height: height,
      child: ListView.separated(
        key: PageStorageKey('radio-row-$group'),
        scrollDirection: Axis.horizontal,
        padding: EdgeInsetsDirectional.symmetric(horizontal: gutter + 16),
        itemCount: items.length,
        separatorBuilder: (_, _) => const SizedBox(width: 16),
        itemBuilder: (context, i) =>
            SizedBox(width: tileWidth, child: _tile(context, group, items[i])),
      ),
    );
  }
}

/// The station playing while it isn't saved, above the saved ones, with a
/// button that saves it. Nothing otherwise.
class _UnsavedNowPlaying extends StatelessWidget {
  final RadioController controller;
  final double gutter;

  const _UnsavedNowPlaying({required this.controller, required this.gutter});

  @override
  Widget build(BuildContext context) {
    final station = PlayerScope.maybeOf(context)?.currentStation;
    if (station == null || controller.isSaved(station.remoteUuid)) {
      return const SliverToBoxAdapter();
    }
    final busy = controller.isBusy(station.remoteUuid);
    return SliverMainAxisGroup(
      slivers: [
        MusicHeader(title: m.radio.nowPlaying, start: gutter + 16),
        SliverPadding(
          padding: EdgeInsetsDirectional.symmetric(horizontal: gutter + 12),
          sliver: SliverToBoxAdapter(
            child: _ReadableStart(
              child: Card.filled(
                key: ValueKey('now-playing-${station.remoteUuid}'),
                clipBehavior: Clip.antiAlias,
                child: StationRow(
                  station: station,
                  actions: () => unsavedStationMenuActions(
                    context,
                    station,
                    controller: controller,
                  ),
                  trailing: FilledButton.tonal(
                    key: ValueKey('now-playing-save-${station.remoteUuid}'),
                    onPressed: busy
                        ? null
                        : () => saveStation(controller, station),
                    child: Text(m.radio.save),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// Keeps [child] to a readable width at the start of a grid's full width.
class _ReadableStart extends StatelessWidget {
  final Widget child;

  const _ReadableStart({required this.child});

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: kReadableWidth - 32),
      child: child,
    ),
  );
}
