import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/music.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/services/prefs_service.dart';
import 'package:jukebox_core/widgets/avif_image.dart';

import 'package:jukebox/player/track_kind.dart';
import 'package:jukebox/services/music_service.dart';
import 'package:jukebox/utils/audiobook_format.dart';
import 'package:jukebox/views/music/track_actions.dart';
import 'package:jukebox/views/player/player_scope.dart';
import 'package:jukebox/views/player/playing_indicator.dart';
import 'package:jukebox/widgets/context_menu.dart';
import 'package:jukebox/widgets/sort_picker.dart';

String albumTitle(MusicAlbum album) =>
    album.album.isEmpty ? m.music.unknownAlbum : album.album;

String albumArtistName(MusicAlbum album) =>
    album.displayArtist ?? m.music.unknownArtist;

String trackTitle(MusicTrack track) {
  final title = track.displayTitle;
  return title.isEmpty ? m.music.untitledTrack : title;
}

/// A square cover from the server's art, read through the image cache with
/// the session's sign-in, or [icon] when there is none.
class MusicCover extends StatelessWidget {
  final String? url;
  final MusicService service;
  final IconData icon;
  final double radius;
  final double iconSize;
  final bool circle;

  const MusicCover({
    super.key,
    required this.url,
    required this.service,
    this.icon = Icons.album_outlined,
    this.radius = 12,
    this.iconSize = 40,
    this.circle = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: cs.surfaceContainerHighest,
      child: Center(
        child: Icon(icon, size: iconSize, color: cs.onSurfaceVariant),
      ),
    );
    final src = service.artUrl(url);
    final image = AspectRatio(
      aspectRatio: 1,
      child: src == null
          ? placeholder
          : AvifNetworkImage(
              imageUrl: src,
              headers:
                  AuthService.instance.credentials?.basicAuthHeaders ??
                  const {},
              fit: BoxFit.cover,
              errorWidget: placeholder,
            ),
    );
    return circle
        ? ClipOval(child: image)
        : ClipRRect(borderRadius: BorderRadius.circular(radius), child: image);
  }
}

/// A grid of square-covered tiles, each with [lines] lines of text beneath,
/// columns at most [maxTileWidth] wide.
class CoverGrid extends StatelessWidget {
  final int itemCount;
  final IndexedWidgetBuilder itemBuilder;
  final double maxTileWidth;

  /// The text under each cover: its lines and their styles.
  final List<TextStyle?> lineStyles;
  final EdgeInsetsGeometry padding;

  const CoverGrid({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    required this.maxTileWidth,
    required this.lineStyles,
    this.padding = const EdgeInsetsDirectional.symmetric(horizontal: 16),
  });

  static const spacing = 16.0;
  static const titleGap = 8.0;

  /// A tile's height: its square cover, as wide as the grid makes the column,
  /// plus its lines of text at the current text size. A fixed aspect ratio
  /// comes out short or tall depending on the column width and text scale.
  double _extentFor(BuildContext context, double crossAxisExtent) {
    // The columns SliverGridDelegateWithMaxCrossAxisExtent lays out
    final columns = (crossAxisExtent / (maxTileWidth + spacing)).ceil().clamp(
      1,
      1 << 20,
    );
    final tileWidth = (crossAxisExtent - spacing * (columns - 1)) / columns;
    var height = tileWidth + titleGap;
    for (final style in lineStyles) {
      final painter = TextPainter(
        text: TextSpan(text: 'A', style: style),
        maxLines: 1,
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      height += painter.height;
      painter.dispose();
    }
    return height.ceilToDouble();
  }

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: padding,
      sliver: SliverLayoutBuilder(
        // The first frame can come before the window has a width
        builder: (context, constraints) => constraints.crossAxisExtent <= 0
            ? const SliverToBoxAdapter()
            : SliverGrid(
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: maxTileWidth,
                  mainAxisSpacing: spacing,
                  crossAxisSpacing: spacing,
                  mainAxisExtent: _extentFor(
                    context,
                    constraints.crossAxisExtent,
                  ),
                ),
                delegate: SliverChildBuilderDelegate(
                  itemBuilder,
                  childCount: itemCount,
                ),
              ),
      ),
    );
  }
}

/// A cover with lines of text under it, for [CoverGrid].
class CoverTile extends StatelessWidget {
  final Widget cover;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;

  const CoverTile({
    super.key,
    required this.cover,
    required this.title,
    this.subtitle,
    required this.onTap,
  });

  static List<TextStyle?> lineStyles(BuildContext context, {bool sub = true}) {
    final textTheme = Theme.of(context).textTheme;
    return [textTheme.titleSmall, if (sub) textTheme.bodySmall];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          cover,
          const SizedBox(height: CoverGrid.titleGap),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall,
          ),
          if (subtitle != null)
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}

/// [CoverGrid] of albums, each opening with [onOpen].
class AlbumGrid extends StatelessWidget {
  final List<MusicAlbum> albums;
  final MusicService service;
  final ValueChanged<MusicAlbum> onOpen;
  final bool wide;
  final EdgeInsetsGeometry padding;

  const AlbumGrid({
    super.key,
    required this.albums,
    required this.service,
    required this.onOpen,
    required this.wide,
    this.padding = const EdgeInsetsDirectional.symmetric(horizontal: 16),
  });

  @override
  Widget build(BuildContext context) {
    return CoverGrid(
      itemCount: albums.length,
      maxTileWidth: wide ? 200 : 170,
      lineStyles: CoverTile.lineStyles(context),
      padding: padding,
      itemBuilder: (context, i) {
        final album = albums[i];
        return ContextMenuArea(
          key: ValueKey('album-${album.key}'),
          actions: () => albumMenuActions(context, album, service: service),
          child: CoverTile(
            cover: PlayStateOverlay.matching(
              matches: (item) => isTrackOfAlbum(item, album),
              child: MusicCover(url: album.cover, service: service),
            ),
            title: albumTitle(album),
            subtitle: albumArtistName(album),
            onTap: () => onOpen(album),
          ),
        );
      },
    );
  }
}

class AlbumRow extends StatelessWidget {
  final MusicAlbum album;
  final MusicService service;
  final VoidCallback onTap;

  const AlbumRow({
    super.key,
    required this.album,
    required this.service,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    List<ContextMenuAction> actions() =>
        albumMenuActions(context, album, service: service);
    final hasMenu = actions().isNotEmpty;
    final tile = ListTile(
      onTap: onTap,
      contentPadding: hasMenu ? ContextMenuButton.tilePadding : null,
      leading: SizedBox(
        width: 56,
        child: PlayStateOverlay.matching(
          matches: (item) => isTrackOfAlbum(item, album),
          radius: 8,
          iconSize: 20,
          child: MusicCover(
            url: album.cover,
            service: service,
            radius: 8,
            iconSize: 24,
          ),
        ),
      ),
      title: Text(
        albumTitle(album),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        [
          albumArtistName(album),
          if (album.year != null) '${album.year}',
        ].join(' · '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: hasMenu ? ContextMenuButton(actions: actions) : null,
    );
    if (!hasMenu) return tile;
    return ContextMenuArea(actions: actions, child: tile);
  }
}

class ArtistRow extends StatelessWidget {
  final MusicArtist artist;
  final MusicService service;
  final VoidCallback onTap;

  const ArtistRow({
    super.key,
    required this.artist,
    required this.service,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: SizedBox(
        width: 48,
        child: MusicCover(
          url: artist.cover,
          service: service,
          icon: Icons.person_outline,
          iconSize: 24,
          circle: true,
        ),
      ),
      title: Text(artist.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: artist.genre == null
          ? null
          : Text(artist.genre!, maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}

class GenreRow extends StatelessWidget {
  final MusicGenre genre;
  final MusicService service;
  final VoidCallback onTap;

  const GenreRow({
    super.key,
    required this.genre,
    required this.service,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      onTap: onTap,
      leading: SizedBox(
        width: 56,
        child: MusicCover(
          url: genre.cover,
          service: service,
          icon: Icons.category_outlined,
          radius: 8,
          iconSize: 24,
        ),
      ),
      title: Text(genre.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(m.music.trackCount(genre.trackCount)),
    );
  }
}

/// A track in a list: its cover, title, artist and album, and length. On an
/// album's page, [number] takes the cover's place and the album goes unsaid.
class TrackRow extends StatelessWidget {
  final MusicTrack track;
  final MusicService service;

  /// The track's number on its disc, shown in place of the cover.
  final int? number;

  /// Whether the cover shows; an album's page leaves it out.
  final bool showCover;

  /// Whether the album goes in the subtitle.
  final bool showAlbum;

  /// An artist the subtitle leaves out, being the album's or the page's.
  final String? impliedArtist;
  final VoidCallback? onTap;

  /// The row's menu, from its ⋮, a long-press or a right-click; none when
  /// null or empty.
  final List<ContextMenuAction> Function()? actions;

  const TrackRow({
    super.key,
    required this.track,
    required this.service,
    this.number,
    this.showCover = true,
    this.showAlbum = true,
    this.impliedArtist,
    this.onTap,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final muted = cs.onSurfaceVariant;
    final artist = track.artist == impliedArtist ? null : track.artist;
    final subtitle = [?artist, if (showAlbum) ?track.album].join(' · ');
    final state = playState(context, TrackPlayable.keyOf(track.id));
    final actions = this.actions;
    final hasMenu = actions != null && actions().isNotEmpty;
    final cover = MusicCover(
      url: track.albumArt,
      service: service,
      icon: Icons.music_note_outlined,
      radius: 6,
      iconSize: 22,
    );
    final tile = ListTile(
      onTap: onTap,
      contentPadding: hasMenu ? ContextMenuButton.tilePadding : null,
      leading: showCover
          ? SizedBox(
              width: 48,
              child: state == null
                  ? cover
                  : PlayStateOverlay.item(
                      itemKey: TrackPlayable.keyOf(track.id),
                      radius: 6,
                      iconSize: 18,
                      child: cover,
                    ),
            )
          : SizedBox(
              width: 28,
              child: Center(
                child: state != null
                    ? PlayingBars(
                        paused: state == EpisodePlayState.paused,
                        color: cs.primary,
                      )
                    : Text(
                        number == null ? '–' : '$number',
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: muted,
                        ),
                      ),
              ),
            ),
      title: Text(
        trackTitle(track),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: state == null ? null : TextStyle(color: cs.primary),
      ),
      subtitle: subtitle.isEmpty
          ? null
          : Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: track.duration <= 0 && !hasMenu
          ? null
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (track.duration > 0)
                  Text(
                    formatClock(track.duration * 1000),
                    style: theme.textTheme.labelMedium?.copyWith(color: muted),
                  ),
                if (hasMenu) ContextMenuButton(actions: actions),
              ],
            ),
    );
    if (!hasMenu) return tile;
    return ContextMenuArea(actions: actions, child: tile);
  }
}

/// The sort chip above a page's tracks. The choice is kept per device under
/// [pref] among the Music prefs, [fallback] until one is picked.
class TrackSortBar extends StatelessWidget {
  final String pref;
  final TrackSort fallback;
  final double start;

  const TrackSortBar({
    super.key,
    required this.pref,
    required this.fallback,
    this.start = 16,
  });

  /// The sort [pref] holds.
  static TrackSort of(BuildContext context, String pref, TrackSort fallback) {
    final id = context.select<PrefsService, String?>((p) => p.musicPref(pref));
    return id == null ? fallback : TrackSort.fromId(id);
  }

  @override
  Widget build(BuildContext context) {
    final sort = of(context, pref, fallback);
    return SliverPadding(
      padding: EdgeInsetsDirectional.fromSTEB(start, 0, 16, 8),
      sliver: SliverToBoxAdapter(
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: SortChip(
            options: [
              (key: TrackSort.title.id, label: m.music.sortTitle),
              (key: TrackSort.artist.id, label: m.music.sortArtist),
              (key: TrackSort.album.id, label: m.music.sortAlbum),
            ],
            selected: sort.id,
            onSorted: (id) => PrefsService.instance.setMusicPref(pref, id),
          ),
        ),
      ),
    );
  }
}

class MusicHeader extends StatelessWidget {
  final String title;
  final double start;
  final TextStyle? style;

  const MusicHeader({
    super.key,
    required this.title,
    this.start = 16,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: EdgeInsetsDirectional.fromSTEB(start, 16, 16, 8),
      sliver: SliverToBoxAdapter(
        child: Text(
          title,
          style: style ?? Theme.of(context).textTheme.titleMedium,
        ),
      ),
    );
  }
}

class MusicMessage extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? body;
  final Widget? action;

  const MusicMessage({
    super.key,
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
