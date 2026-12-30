import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/radio.dart';
import 'package:jukebox_core/services/deep_link_service.dart';
import 'package:jukebox_core/services/prefs_service.dart';

import 'package:jukebox/utils/app_toast.dart';
import 'package:jukebox/views/home/home_app_bar_spec.dart';
import 'package:jukebox/views/music/music_widgets.dart';
import 'package:jukebox/views/radio/radio_controller.dart';
import 'package:jukebox/views/radio/radio_search_view.dart';
import 'package:jukebox/views/radio/radio_widgets.dart';
import 'package:jukebox/widgets/readable_width.dart';

/// A [DeepLink] to a saved station, by its Radio Browser id, which plays it.
const kStationLinkType = 'station';

/// The Radio section: the favourites, then every saved station, as on the
/// web; search adds more.
class RadioSectionView extends StatefulWidget {
  final ScrollController scrollController;
  final ValueNotifier<Future<void> Function()?>? refreshHolder;
  final ValueNotifier<HomeAppBarSpec?>? appBarSpec;

  /// A station to play once the section shows, such as a search result.
  final ValueNotifier<DeepLink?>? deepLink;
  final RadioController? controller;

  const RadioSectionView({
    super.key,
    required this.scrollController,
    this.refreshHolder,
    this.appBarSpec,
    this.deepLink,
    this.controller,
  });

  @override
  State<RadioSectionView> createState() => _RadioSectionViewState();
}

class _RadioSectionViewState extends State<RadioSectionView> {
  late final RadioController _controller =
      widget.controller ?? RadioController();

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
          key: const ValueKey('radio-search'),
          tooltip: m.radio.addStation,
          icon: const Icon(Icons.add_rounded),
          onPressed: _openSearch,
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
    _controller.removeListener(_onChanged);
    PrefsService.instance.removeListener(_onPrefs);
    widget.deepLink?.removeListener(_followLink);
    if (widget.refreshHolder?.value == _controller.refresh) {
      widget.refreshHolder?.value = null;
    }
    if (widget.controller == null) _controller.dispose();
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

  void _openSearch() => RadioSearchView.open(context, controller: _controller);

  Future<void> _pullToRefresh() async {
    await _controller.refresh();
    if (_controller.failed) {
      showAppToast(message: m.radio.loadFailed, kind: ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final stations = _controller.stations;
    if (stations == null) {
      if (_controller.failed) {
        return MusicMessage(
          icon: Icons.cloud_off_outlined,
          title: m.radio.loadFailed,
          action: TextButton(
            onPressed: _controller.refresh,
            child: Text(m.common.retry),
          ),
        );
      }
      return const Center(child: CircularProgressIndicator());
    }
    final favorites = _controller.favorites;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final asGrid = PrefsService.instance.radioAsGrid;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final wide = width >= 600;
        // A list's rows stay readable on a wide window; a grid keeps the
        // whole width and grows columns instead.
        final gutter = asGrid
            ? 0.0
            : math.max(0.0, (width - kReadableWidth) / 2);
        final padding = EdgeInsetsDirectional.symmetric(horizontal: gutter);
        final tileWidth = wide ? 180.0 : 140.0;
        Widget grid(String group, List<RadioStation> items) => SliverPadding(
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
                        actions: () => stationMenuActions(
                          context,
                          station,
                          controller: _controller,
                        ),
                      );
                    }, childCount: items.length),
                  ),
          ),
        );
        Widget list(String group, List<RadioStation> items) => asGrid
            ? grid(group, items)
            : SliverPadding(
                padding: padding,
                sliver: SliverList.builder(
                  itemCount: items.length,
                  itemBuilder: (context, i) {
                    final station = items[i];
                    return StationRow(
                      key: ValueKey('$group-${station.remoteUuid}'),
                      station: station,
                      onTap: () => playStation(context, station),
                      actions: () => stationMenuActions(
                        context,
                        station,
                        controller: _controller,
                      ),
                      trailing: FavoriteStationButton(
                        station: station,
                        controller: _controller,
                      ),
                    );
                  },
                ),
              );

        return RefreshIndicator(
          onRefresh: _pullToRefresh,
          child: CustomScrollView(
            key: const PageStorageKey('radio'),
            controller: widget.scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              if (stations.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: MusicMessage(
                    icon: Icons.radio_outlined,
                    title: m.radio.emptyTitle,
                    body: m.radio.emptyBody,
                    action: FilledButton.icon(
                      onPressed: _openSearch,
                      icon: const Icon(Icons.search_rounded),
                      label: Text(m.radio.search),
                    ),
                  ),
                )
              else ...[
                if (favorites.isNotEmpty) ...[
                  MusicHeader(title: m.radio.favorites, start: gutter + 16),
                  list('favorite', favorites),
                ],
                MusicHeader(title: m.radio.stations, start: gutter + 16),
                list('station', stations),
              ],
              SliverPadding(padding: EdgeInsets.only(bottom: bottom + 16)),
            ],
          ),
        );
      },
    );
  }
}
