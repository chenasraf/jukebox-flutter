import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/music.dart';

import 'package:jukebox/services/music_service.dart';
import 'package:jukebox/utils/podcast_format.dart';
import 'package:jukebox/views/music/artist_view.dart';
import 'package:jukebox/views/music/music_controller.dart';
import 'package:jukebox/views/music/music_page.dart';
import 'package:jukebox/views/music/music_widgets.dart';
import 'package:jukebox/views/music/track_actions.dart';

/// An album's page: a large cover header over its tracks in disc and track
/// order, with a heading per disc when there is more than one.
class AlbumView extends StatefulWidget {
  /// The album as it was opened, from a list. An artist's page lists albums
  /// without their tracks.
  final MusicAlbum album;
  final MusicService service;

  const AlbumView({super.key, required this.album, required this.service});

  static Future<void> open(
    BuildContext context,
    MusicAlbum album, {
    required MusicService service,
  }) => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => AlbumView(album: album, service: service),
    ),
  );

  @override
  State<AlbumView> createState() => _AlbumViewState();
}

class _AlbumViewState extends State<AlbumView> {
  late final _loader = MusicLoader<MusicAlbum>(
    cached: () => widget.service.cachedAlbum(
      widget.album.albumArtist,
      widget.album.album,
    ),
    fetch: () =>
        widget.service.fetchAlbum(widget.album.albumArtist, widget.album.album),
    label: 'MusicAlbum',
    initial: widget.album.tracks.isEmpty ? null : widget.album,
  );

  @override
  Widget build(BuildContext context) {
    final service = widget.service;
    return MusicPage<MusicAlbum>(
      title: albumTitle(widget.album),
      loader: _loader,
      failedMessage: m.music.albumLoadFailed,
      header: (context, album, layout) => [
        readable(
          layout,
          SliverToBoxAdapter(
            child: _AlbumHeader(
              album: album ?? widget.album,
              hasTracks: album != null,
              service: service,
              wide: layout.wide,
            ),
          ),
        ),
      ],
      content: (context, album, layout) {
        final discs = groupByDisc(album.tracks);
        final ordered = [for (final disc in discs) ...disc.tracks];
        final artist = album.displayArtist;
        return [
          for (final disc in discs) ...[
            if (discs.length > 1)
              MusicHeader(
                title: m.music.disc(disc.number),
                start: layout.gutter + 16,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            readable(
              layout,
              SliverList.builder(
                itemCount: disc.tracks.length,
                itemBuilder: (context, i) {
                  final track = disc.tracks[i];
                  return TrackRow(
                    key: ValueKey('track-${track.id}'),
                    track: track,
                    service: service,
                    number: track.trackNumber,
                    showCover: false,
                    showAlbum: false,
                    impliedArtist: artist,
                    onTap: () => playTracks(
                      context,
                      ordered,
                      index: ordered.indexOf(track),
                      service: service,
                    ),
                    actions: () =>
                        trackMenuActions(context, track, service: service),
                  );
                },
              ),
            ),
          ],
        ];
      },
    );
  }
}

class _AlbumHeader extends StatelessWidget {
  final MusicAlbum album;
  final bool hasTracks;
  final MusicService service;
  final bool wide;

  const _AlbumHeader({
    required this.album,
    required this.hasTracks,
    required this.service,
    required this.wide,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final artist = album.displayArtist;
    final facts = [
      if (album.year != null) '${album.year}',
      if (hasTracks) m.music.trackCount(album.tracks.length),
      if (hasTracks && album.duration > 0) formatListeningTime(album.duration),
    ];
    return MusicPageHeader(
      wide: wide,
      cover: MusicCover(
        url: album.cover,
        service: service,
        radius: 16,
        iconSize: 64,
      ),
      title: albumTitle(album),
      lines: [
        if (artist == null)
          HeaderLine(
            m.music.unknownArtist,
            wide: wide,
            style: theme.textTheme.titleSmall,
          )
        else
          InkWell(
            borderRadius: BorderRadius.circular(4),
            onTap: () => ArtistView.open(context, artist, service: service),
            child: Text(
              artist,
              textAlign: wide ? TextAlign.start : TextAlign.center,
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ),
        if (facts.isNotEmpty) HeaderLine(facts.join(' · '), wide: wide),
        if (hasTracks)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 8),
            child: Align(
              alignment: wide
                  ? AlignmentDirectional.centerStart
                  : Alignment.center,
              child: PlayShuffleButtons(
                tracks: sortInAlbum(album.tracks),
                service: service,
              ),
            ),
          ),
      ],
    );
  }
}
