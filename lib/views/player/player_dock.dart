import 'package:material_ui/material_ui.dart';

import 'package:jukebox/utils/form_factor.dart';
import 'package:jukebox/views/player/mini_player.dart';
import 'package:jukebox/views/player/player_bar.dart';
import 'package:jukebox/views/player/player_scope.dart';
import 'package:jukebox/views/player/player_sheet.dart';
import 'package:jukebox/views/player/player_sheet_overlay.dart';
import 'package:jukebox/views/player/video_area.dart';
import 'package:jukebox/views/videos/video_page.dart';
import 'package:jukebox/player/video_kind.dart';

/// Gap between the mini player and what it floats above.
const double _miniPlayerGap = 8;

/// Bumped to ask the player to show itself: Now Playing on a phone, the
/// side panel on a wide window.
final ValueNotifier<int> nowPlayingRequests = ValueNotifier(0);

/// Shows the player, once whatever was just played has reached it.
void showNowPlaying() => nowPlayingRequests.value++;

/// Puts the player beside a screen's content while something is queued: the
/// mini player floating at the foot on a phone, above whatever already
/// claims the bottom padding (the navigation bar), and the player bar with
/// its side panel on a wide window.
///
/// The mini player's room is added to the bottom padding [child] sees, the
/// way the floating navigation reserves its own, so the last row of a list
/// still scrolls clear of it.
///
/// On a phone the mini player is the handle of a sheet that opens into Now
/// Playing over the whole screen, following the finger; back closes it.
class PlayerDock extends StatefulWidget {
  final Widget child;

  /// Whether to lay out for a wide window; by the window's width when null.
  final bool? wide;

  /// The sheet the phone's player opens on, for something beside the dock
  /// that moves with it (the navigation sliding away). The dock keeps one of
  /// its own when null.
  final PlayerSheetController? sheet;

  /// Whether the bottom padding holds the floating navigation's strip, which
  /// the mini player then rests on as one block with it.
  final bool onNav;

  const PlayerDock({
    super.key,
    required this.child,
    this.wide,
    this.sheet,
    this.onNav = false,
  });

  @override
  State<PlayerDock> createState() => _PlayerDockState();
}

class _PlayerDockState extends State<PlayerDock>
    with SingleTickerProviderStateMixin {
  final _portal = OverlayPortalController();
  final _anchors = PlayerSheetAnchors();
  PlayerSheetController? _own;
  PlayerSheetController? _listening;
  bool _closed = true;

  PlayerSheetController get _sheet =>
      widget.sheet ?? (_own ??= PlayerSheetController(vsync: this));

  /// Whether the last build laid out for a wide window.
  bool _wide = false;

  @override
  void initState() {
    super.initState();
    _listen();
    nowPlayingRequests.addListener(_onRequest);
  }

  void _onRequest() {
    // After the frame that brings the mini player in, for a first item.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || PlayerScope.read(context)?.current == null) return;
      if (_wide) {
        final player = PlayerScope.read(context);
        if (VideoPages.enabled && isVideoItem(player?.current)) {
          VideoPages.open(context);
          return;
        }
        PlayerPanelState.open.value ??= PlayerPanelTab.queue;
      } else {
        _sheet.open();
      }
    });
  }

  @override
  void didUpdateWidget(PlayerDock oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sheet != widget.sheet) _listen();
  }

  @override
  void dispose() {
    nowPlayingRequests.removeListener(_onRequest);
    _listening?.removeListener(_onSheet);
    _own?.dispose();
    super.dispose();
  }

  void _listen() {
    _listening?.removeListener(_onSheet);
    _listening = _sheet..addListener(_onSheet);
    _closed = _sheet.isClosed;
    if (!_closed) _portal.show();
  }

  void _onSheet() {
    final closed = _sheet.isClosed;
    if (!closed && !_portal.isShowing) _portal.show();
    if (closed && _portal.isShowing) _portal.hide();
    if (closed != _closed && mounted) setState(() => _closed = closed);
  }

  /// Puts the sheet back down where there is no mini player to open it from.
  void _closeSoon() {
    if (_sheet.isClosed) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _sheet.jumpTo(0);
    });
  }

  @override
  Widget build(BuildContext context) {
    final child = widget.child;
    final player = PlayerScope.maybeOf(context);
    if (player == null || player.current == null) {
      _closeSoon();
      return child;
    }
    final isWide = widget.wide ?? isWideWidth(MediaQuery.sizeOf(context).width);
    _wide = isWide;

    if (isWide) {
      _closeSoon();
      return Column(
        children: [
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeBottom: true,
              child: ValueListenableBuilder<PlayerPanelTab?>(
                valueListenable: PlayerPanelState.open,
                builder: (context, tab, _) => Row(
                  children: [
                    Expanded(
                      child: Stack(
                        children: [
                          Positioned.fill(child: child),
                          // The side panel and the video's page show the
                          // video themselves.
                          if (tab == null)
                            PositionedDirectional(
                              end: 20,
                              bottom: 12,
                              child: ValueListenableBuilder<bool>(
                                valueListenable: VideoPages.showing,
                                builder: (context, onPage, _) => onPage
                                    ? const SizedBox.shrink()
                                    : YouTubeCornerPlayer(
                                        player: player,
                                        libraryVideos: VideoPages.enabled,
                                      ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (tab != null) PlayerSidePanel(player: player, tab: tab),
                  ],
                ),
              ),
            ),
          ),
          const PlayerBar(),
        ],
      );
    }

    final sheet = _sheet
      ..reduceMotion = MediaQuery.disableAnimationsOf(context);
    final mq = MediaQuery.of(context);
    // On the navigation, the mini player takes the gap above the bar for
    // its own, so the two sit together.
    final lift = widget.onNav ? -_miniPlayerGap / 2 : _miniPlayerGap / 2;
    return PopScope(
      canPop: _closed,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) sheet.close();
      },
      child: Stack(
        children: [
          Positioned.fill(
            child: MediaQuery(
              data: mq.copyWith(
                padding: mq.padding.copyWith(
                  bottom:
                      mq.padding.bottom +
                      lift +
                      kMiniPlayerHeight +
                      _miniPlayerGap / 2,
                ),
              ),
              child: child,
            ),
          ),
          PositionedDirectional(
            start: 12,
            end: 12,
            bottom: mq.padding.bottom + lift,
            child: PlayerSheetScope(
              sheet: sheet,
              anchors: _anchors,
              child: OverlayPortal.overlayChildLayoutBuilder(
                controller: _portal,
                overlayChildBuilder: (context, info) => PlayerSheetOverlay(
                  sheet: sheet,
                  anchors: _anchors,
                  mini: MatrixUtils.transformRect(
                    info.childPaintTransform,
                    Offset.zero & info.childSize,
                  ),
                  screen: info.overlaySize,
                  // The page around the dock has spent the screen's insets
                  // on its bars; the sheet covers those bars and needs them.
                  media: MediaQuery.of(Overlay.of(context).context),
                ),
                child: const MiniPlayer(),
              ),
            ),
          ),
          // Last, so coming and going moves nothing above it. Now Playing
          // shows a YouTube video itself once it opens.
          if (_closed)
            PositionedDirectional(
              end: 12,
              bottom:
                  mq.padding.bottom + lift + kMiniPlayerHeight + _miniPlayerGap,
              child: YouTubeCornerPlayer(player: player),
            ),
        ],
      ),
    );
  }
}
