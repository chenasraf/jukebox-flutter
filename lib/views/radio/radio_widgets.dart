import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/playlist.dart';
import 'package:jukebox_core/models/radio.dart';
import 'package:jukebox_core/utils/text_direction.dart';
import 'package:jukebox_core/widgets/avif_image.dart';

import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/radio_kind.dart';
import 'package:jukebox/utils/app_toast.dart';
import 'package:jukebox/utils/cover_source.dart';
import 'package:jukebox/views/player/player_scope.dart';
import 'package:jukebox/views/player/playing_indicator.dart';
import 'package:jukebox/views/playlists/add_to_playlist.dart';
import 'package:jukebox/views/radio/radio_controller.dart';
import 'package:jukebox/widgets/context_menu.dart';

String stationName(RadioStation station) =>
    station.name.trim().isEmpty ? m.radio.untitled : station.name;

/// A station's square picture: the one the server found, else the icon
/// Radio Browser lists, else a radio glyph.
class StationPicture extends StatelessWidget {
  final RadioStation station;
  final double radius;
  final double iconSize;

  const StationPicture({
    super.key,
    required this.station,
    this.radius = 8,
    this.iconSize = 24,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: cs.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.radio_outlined,
          size: iconSize,
          color: cs.onSurfaceVariant,
        ),
      ),
    );
    final picture = dataCoverBytes(station.picture);
    final listed = station.listedFavicon;
    // Stations' icons are often small or not square: they sit whole on the
    // tile rather than cropped to fill it.
    final Widget image = picture != null
        ? Image.memory(
            picture,
            fit: BoxFit.contain,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => placeholder,
          )
        : listed != null
        ? AvifNetworkImage(
            imageUrl: listed,
            headers: coverHeaders(listed),
            fit: BoxFit.contain,
            errorWidget: placeholder,
          )
        : placeholder;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: AspectRatio(
        aspectRatio: 1,
        child: ColoredBox(color: cs.surfaceContainerHigh, child: image),
      ),
    );
  }
}

/// Plays [station] in place of whatever was queued.
void playStation(BuildContext context, RadioStation station) =>
    PlayerScope.read(context)?.playItem(RadioPlayable(station));

/// A saved station's menu: play next, add to queue, add to a playlist,
/// favourite or not, and remove.
List<ContextMenuAction> stationMenuActions(
  BuildContext context,
  RadioStation station, {
  required RadioController controller,
}) => [
  ..._queueActions(context, station),
  ContextMenuAction(
    icon: station.favorited ? Icons.star_outline_rounded : Icons.star_rounded,
    label: station.favorited ? m.radio.unfavorite : m.radio.favorite,
    onSelected: () => toggleFavorite(controller, station),
  ),
  ContextMenuAction(
    icon: Icons.delete_outline_rounded,
    label: m.radio.remove,
    destructive: true,
    onSelected: () => removeStation(controller, station),
  ),
];

/// An unsaved station's menu, for a search result or the one playing: play
/// next, add to queue, add to a playlist, and save.
List<ContextMenuAction> unsavedStationMenuActions(
  BuildContext context,
  RadioStation station, {
  required RadioController controller,
}) => [
  ..._queueActions(context, station),
  if (!controller.isSaved(station.remoteUuid))
    ContextMenuAction(
      icon: Icons.add_circle_outline_rounded,
      label: m.radio.saveStation,
      onSelected: () => saveStation(controller, station),
    ),
];

List<ContextMenuAction> _queueActions(
  BuildContext context,
  RadioStation station,
) {
  final player = PlayerScope.read(context);
  return [
    if (player != null) ...[
      ContextMenuAction(
        icon: Icons.playlist_play_rounded,
        label: m.player.playNext,
        onSelected: () {
          player.playNext(RadioPlayable(station));
          showAppToast(message: m.player.playingNext);
        },
      ),
      ContextMenuAction(
        icon: Icons.playlist_add_rounded,
        label: m.player.addToQueue,
        onSelected: () {
          final before = player.queue.length;
          player.addToQueue(RadioPlayable(station));
          showAppToast(
            message: player.queue.length == before
                ? m.player.alreadyQueued
                : m.player.addedToQueue,
          );
        },
      ),
    ],
    // Saved or not: a playlist holds a station without it being saved.
    addToPlaylistAction(
      context,
      () => [PlaylistItemRef(PlaylistEntryType.radio, station.remoteUuid)],
    ),
  ];
}

Future<void> saveStation(
  RadioController controller,
  RadioStation station,
) async {
  final name = stationName(station);
  final saved = await controller.add(station);
  showAppToast(
    message: saved != null ? m.radio.added(name) : m.radio.addFailed(name),
    kind: saved != null ? ToastKind.success : ToastKind.error,
  );
}

Future<void> toggleFavorite(
  RadioController controller,
  RadioStation station,
) async {
  final ok = await controller.setFavorite(station, !station.favorited);
  if (!ok && !controller.isBusy(station.remoteUuid)) {
    showAppToast(message: m.radio.favoriteFailed, kind: ToastKind.error);
  }
}

Future<void> removeStation(
  RadioController controller,
  RadioStation station,
) async {
  final name = stationName(station);
  final ok = await controller.remove(station);
  showAppToast(
    message: ok ? m.radio.removed(name) : m.radio.removeFailed(name),
    kind: ok ? ToastKind.info : ToastKind.error,
  );
}

/// One station in a list: its picture, name, and the song on while it plays
/// (where it broadcasts from otherwise), with [trailing] at the end.
class StationRow extends StatelessWidget {
  final RadioStation station;
  final VoidCallback? onTap;
  final Widget? trailing;

  /// The row's menu, from a long-press or a right-click; none when null.
  final List<ContextMenuAction> Function()? actions;

  const StationRow({
    super.key,
    required this.station,
    this.onTap,
    this.trailing,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final key = RadioPlayable.keyOf(station.remoteUuid);
    final state = playState(context, key);
    final song = state == null ? null : PlayerScope.maybeOf(context)?.liveTitle;
    final subtitle = song ?? station.byline;
    final picture = StationPicture(station: station, radius: 6, iconSize: 22);
    final tile = ListTile(
      onTap: onTap,
      leading: SizedBox(
        width: 48,
        child: state == null
            ? picture
            : PlayStateOverlay.item(
                itemKey: key,
                radius: 6,
                iconSize: 18,
                child: picture,
              ),
      ),
      title: Text(
        stationName(station),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: state == null ? null : TextStyle(color: cs.primary),
      ),
      subtitle: subtitle.isEmpty
          ? null
          : Row(
              children: [
                if (song != null) ...[
                  Icon(Icons.music_note_rounded, size: 14, color: cs.primary),
                  const SizedBox(width: 4),
                ],
                Flexible(
                  child: Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
      trailing: trailing,
    );
    final actions = this.actions;
    if (actions == null) return tile;
    return ContextMenuArea(actions: actions, child: tile);
  }
}

/// One station in a grid: its picture, a star on it when it's a favourite
/// (or [badge] in the star's place), and its name beneath.
class StationTile extends StatelessWidget {
  final RadioStation station;
  final VoidCallback? onTap;
  final Widget? badge;

  /// The tile's menu, from a long-press or a right-click; none when null.
  final List<ContextMenuAction> Function()? actions;

  const StationTile({
    super.key,
    required this.station,
    this.onTap,
    this.badge,
    this.actions,
  });

  static const _nameGap = 8.0;

  /// A tile's height: its square picture, as wide as the grid makes the
  /// column, plus two lines of name at the current text size.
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
    final name = TextPainter(
      text: TextSpan(
        text: 'A\nA',
        style: Theme.of(context).textTheme.titleSmall,
      ),
      maxLines: 2,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final height = tileWidth + _nameGap + name.height;
    name.dispose();
    return height.ceilToDouble();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final key = RadioPlayable.keyOf(station.remoteUuid);
    final playing = playState(context, key) != null;
    final name = stationName(station);
    final tile = InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              PlayStateOverlay.item(
                itemKey: key,
                iconSize: 32,
                child: StationPicture(
                  station: station,
                  radius: 12,
                  iconSize: 48,
                ),
              ),
              if (badge != null)
                PositionedDirectional(
                  top: 4,
                  end: 4,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: cs.surface.withValues(alpha: 0.85),
                      shape: BoxShape.circle,
                    ),
                    child: badge,
                  ),
                )
              else if (station.favorited)
                PositionedDirectional(
                  top: 6,
                  end: 6,
                  child: Tooltip(
                    message: m.radio.favorite,
                    child: Container(
                      padding: const EdgeInsetsDirectional.all(4),
                      decoration: BoxDecoration(
                        color: cs.surface.withValues(alpha: 0.85),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.star_rounded,
                        size: 18,
                        color: cs.primary,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: _nameGap),
          Directionality(
            textDirection: detectTextDirection(name),
            child: Text(
              name,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                color: playing ? cs.primary : null,
              ),
            ),
          ),
        ],
      ),
    );
    final actions = this.actions;
    if (actions == null) return tile;
    return ContextMenuArea(actions: actions, child: tile);
  }
}

/// The star that favourites a saved station, or takes it out of the
/// favourites.
class FavoriteStationButton extends StatelessWidget {
  final RadioStation station;
  final RadioController controller;

  const FavoriteStationButton({
    super.key,
    required this.station,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final on = station.favorited;
    return IconButton(
      key: ValueKey('star-${station.remoteUuid}'),
      tooltip: on ? m.radio.unfavorite : m.radio.favorite,
      isSelected: on,
      onPressed: controller.isBusy(station.remoteUuid)
          ? null
          : () => toggleFavorite(controller, station),
      icon: Icon(on ? Icons.star_rounded : Icons.star_outline_rounded),
      color: on ? Theme.of(context).colorScheme.primary : null,
    );
  }
}

/// Saves a station found by a search or playing unsaved: a button while it
/// isn't saved, a spinner while it is being, and once saved a check where
/// [showSaved], else nothing.
class SaveStationButton extends StatelessWidget {
  final RadioStation station;
  final RadioController controller;
  final bool showSaved;

  const SaveStationButton({
    super.key,
    required this.station,
    required this.controller,
    this.showSaved = false,
  });

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) {
      final uuid = station.remoteUuid;
      final cs = Theme.of(context).colorScheme;
      if (controller.isSaved(uuid)) {
        if (!showSaved) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsetsDirectional.all(8),
          child: Tooltip(
            message: m.radio.saved,
            child: Icon(Icons.check_circle_rounded, color: cs.primary),
          ),
        );
      }
      if (controller.isBusy(uuid)) {
        return const Padding(
          padding: EdgeInsetsDirectional.all(10),
          child: SizedBox.square(
            dimension: 20,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
        );
      }
      return IconButton(
        key: ValueKey('save-$uuid'),
        tooltip: m.radio.saveStation,
        icon: const Icon(Icons.add_circle_outline_rounded),
        onPressed: () => saveStation(controller, station),
      );
    },
  );
}

/// The player's Save station button, while the station playing isn't saved.
class SavePlayingStation extends StatelessWidget {
  final PlayerController player;
  final RadioController? controller;

  const SavePlayingStation({super.key, required this.player, this.controller});

  @override
  Widget build(BuildContext context) {
    final station = player.currentStation;
    if (station == null) return const SizedBox.shrink();
    return SaveStationButton(
      station: station,
      controller: controller ?? RadioController.instance,
    );
  }
}
