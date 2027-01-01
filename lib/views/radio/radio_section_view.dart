import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/radio.dart';
import 'package:jukebox_core/services/deep_link_service.dart';
import 'package:jukebox_core/services/diagnostic_log.dart';
import 'package:jukebox_core/services/prefs_service.dart';

import 'package:jukebox/player/radio_kind.dart';
import 'package:jukebox/utils/app_toast.dart';
import 'package:jukebox/views/home/home_app_bar_spec.dart';
import 'package:jukebox/views/music/music_widgets.dart';
import 'package:jukebox/views/player/player_scope.dart';
import 'package:jukebox/views/radio/radio_controller.dart';
import 'package:jukebox/views/radio/radio_widgets.dart';
import 'package:jukebox/widgets/context_menu.dart';
import 'package:jukebox/widgets/readable_width.dart';
import 'package:jukebox/widgets/search_field.dart';

/// A [DeepLink] to a saved station, by its Radio Browser id, which plays it.
const kStationLinkType = 'station';

/// The Radio section: the favourites, then every saved station, as on the
/// web. The search above them finds more on Radio Browser, which play as
/// they are and are saved only when asked.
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

  /// Bumped by each search, so only the latest one writes its results.
  int _latestSearch = 0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChanged);
    _controller.load();
    widget.deepLink?.addListener(_followLink);
    PrefsService.instance.addListener(_onPrefs);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _followLink();
      widget.refreshHolder?.value = _controller.refresh;
      _offerAppBar();
    });
  }

  void _onPrefs() {
    _offerAppBar();
    if (mounted) setState(() {});
  }

  void _offerAppBar() {
    final holder = widget.appBarSpec;
    if (holder == null || !mounted) return;
    final grid = PrefsService.instance.radioAsGrid;
    holder.value = HomeAppBarSpec(
      actions: [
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
    if (widget.refreshHolder?.value == _controller.refresh) {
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

  Future<void> _pullToRefresh() async {
    await _controller.refresh();
    if (_controller.failed) {
      showAppToast(message: m.radio.loadFailed, kind: ToastKind.error);
    }
  }

  String get _term => _query.text.trim();

  void _onTyped() {
    _debounce?.cancel();
    if (_term.isEmpty) {
      _search();
    } else {
      _debounce = Timer(widget.debounce, _search);
    }
    setState(() {});
  }

  Future<void> _search() async {
    _debounce?.cancel();
    final term = _term;
    final search = ++_latestSearch;
    if (term.isEmpty) {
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
      final found = await _controller.service.search(term);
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

        Widget grid(
          String group,
          List<RadioStation> items, {
          required bool saved,
        }) => SliverPadding(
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
                    delegate: SliverChildBuilderDelegate((context, i) {
                      final station = items[i];
                      return StationTile(
                        key: ValueKey('$group-${station.remoteUuid}'),
                        station: station,
                        onTap: () => playStation(context, station),
                        badge: saved
                            ? null
                            : SaveStationButton(
                                station: station,
                                controller: _controller,
                                showSaved: true,
                              ),
                        actions: () => _menu(context, station, saved: saved),
                      );
                    }, childCount: items.length),
                  ),
          ),
        );
        Widget list(
          String group,
          List<RadioStation> items, {
          bool saved = true,
        }) => asGrid
            ? grid(group, items, saved: saved)
            : SliverPadding(
                padding: EdgeInsetsDirectional.symmetric(horizontal: gutter),
                sliver: SliverList.builder(
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    final station = items[i];
                    return StationRow(
                      key: ValueKey('$group-${station.remoteUuid}'),
                      station: station,
                      onTap: () => playStation(context, station),
                      actions: () => _menu(context, station, saved: saved),
                      trailing: saved
                          ? FavoriteStationButton(
                              station: station,
                              controller: _controller,
                            )
                          : SaveStationButton(
                              station: station,
                              controller: _controller,
                              showSaved: true,
                            ),
                    );
                  },
                ),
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
              if (_term.isNotEmpty)
                ..._resultSlivers(list, gutter)
              else
                ..._stationSlivers(stations, list, gutter),
              SliverPadding(padding: EdgeInsets.only(bottom: bottom + 16)),
            ],
          ),
        );
      },
    );
  }

  List<ContextMenuAction> _menu(
    BuildContext context,
    RadioStation station, {
    required bool saved,
  }) => saved
      ? stationMenuActions(context, station, controller: _controller)
      : unsavedStationMenuActions(context, station, controller: _controller);

  List<Widget> _resultSlivers(
    Widget Function(String, List<RadioStation>, {bool saved}) list,
    double gutter,
  ) {
    final results = _results;
    if (_searching && results == null) {
      return const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CircularProgressIndicator()),
        ),
      ];
    }
    Widget message(Widget child) =>
        SliverFillRemaining(hasScrollBody: false, child: child);
    if (_searchFailed) {
      return [
        message(
          MusicMessage(
            icon: Icons.cloud_off_outlined,
            title: m.radio.searchFailed,
            action: TextButton(onPressed: _search, child: Text(m.common.retry)),
          ),
        ),
      ];
    }
    if (results == null) return const [];
    if (results.isEmpty) {
      return [
        message(
          MusicMessage(
            icon: Icons.search_off_rounded,
            title: m.radio.noResults,
          ),
        ),
      ];
    }
    return [
      if (_searching)
        const SliverToBoxAdapter(child: LinearProgressIndicator(minHeight: 2)),
      list('result', results, saved: false),
    ];
  }

  List<Widget> _stationSlivers(
    List<RadioStation>? stations,
    Widget Function(String, List<RadioStation>, {bool saved}) list,
    double gutter,
  ) {
    final nowPlaying = _UnsavedNowPlaying(
      controller: _controller,
      gutter: gutter,
    );
    if (stations == null) {
      return [
        nowPlaying,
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
    final favorites = _controller.favorites;
    return [
      nowPlaying,
      if (favorites.isNotEmpty) ...[
        MusicHeader(title: m.radio.favorites, start: gutter + 16),
        list('favorite', favorites),
      ],
      MusicHeader(title: m.radio.stations, start: gutter + 16),
      list('station', stations),
    ];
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
