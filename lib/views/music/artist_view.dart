import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/music.dart';

import 'package:jukebox/services/music_service.dart';
import 'package:jukebox/views/music/album_view.dart';
import 'package:jukebox/views/music/music_controller.dart';
import 'package:jukebox/views/music/music_page.dart';
import 'package:jukebox/views/music/music_widgets.dart';
import 'package:jukebox/views/music/track_actions.dart';

/// An artist's page: their albums as a grid of covers, newest first, then
/// every track of theirs.
class ArtistView extends StatefulWidget {
  final String name;

  /// The cover the list showed, until the page has its own.
  final String? cover;
  final MusicService service;

  const ArtistView({
    super.key,
    required this.name,
    this.cover,
    required this.service,
  });

  static Future<void> open(
    BuildContext context,
    String name, {
    String? cover,
    required MusicService service,
  }) => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => ArtistView(name: name, cover: cover, service: service),
    ),
  );

  @override
  State<ArtistView> createState() => _ArtistViewState();
}

class _ArtistViewState extends State<ArtistView> {
  late final _loader = MusicLoader<MusicArtistDetails>(
    cached: () => widget.service.cachedArtist(widget.name),
    fetch: () => widget.service.fetchArtist(widget.name),
    label: 'MusicArtist',
  );

  static const _sortPref = 'artist_tracks_sort';

  @override
  Widget build(BuildContext context) {
    final service = widget.service;
    final sort = TrackSortBar.of(context, _sortPref, TrackSort.album);
    return MusicPage<MusicArtistDetails>(
      title: widget.name,
      loader: _loader,
      failedMessage: m.music.artistLoadFailed,
      header: (context, details, layout) => [
        readable(
          layout,
          SliverToBoxAdapter(
            child: MusicPageHeader(
              wide: layout.wide,
              cover: MusicCover(
                url: details?.artist.cover ?? widget.cover,
                service: service,
                icon: Icons.person_outline,
                iconSize: 64,
                circle: true,
              ),
              title: widget.name,
              lines: [
                if (details?.artist.genre case final genre?)
                  HeaderLine(genre, wide: layout.wide),
                if (details != null && details.tracks.isNotEmpty)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(top: 8),
                    child: Align(
                      alignment: layout.wide
                          ? AlignmentDirectional.centerStart
                          : Alignment.center,
                      child: PlayShuffleButtons(
                        tracks: sortTracks(details.tracks, sort),
                        service: service,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
      content: (context, details, layout) {
        final albums = sortAlbums(details.albums, AlbumSort.year);
        final tracks = sortTracks(details.tracks, sort);
        return [
          if (albums.isNotEmpty) ...[
            MusicHeader(title: m.music.albums, start: layout.gutter + 16),
            AlbumGrid(
              albums: albums,
              service: service,
              wide: layout.wide,
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: layout.gutter + 16,
              ),
              onOpen: (album) =>
                  AlbumView.open(context, album, service: service),
            ),
          ],
          if (tracks.isNotEmpty) ...[
            MusicHeader(title: m.music.tracks, start: layout.gutter + 16),
            TrackSortBar(
              pref: _sortPref,
              fallback: TrackSort.album,
              start: layout.gutter + 16,
            ),
            readable(
              layout,
              SliverList.builder(
                itemCount: tracks.length,
                itemBuilder: (context, i) => TrackRow(
                  key: ValueKey('track-${tracks[i].id}'),
                  track: tracks[i],
                  service: service,
                  impliedArtist: widget.name,
                  onTap: () =>
                      playTracks(context, tracks, index: i, service: service),
                  actions: () =>
                      trackMenuActions(context, tracks[i], service: service),
                ),
              ),
            ),
          ],
        ];
      },
    );
  }
}
