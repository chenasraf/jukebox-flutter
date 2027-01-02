import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/music.dart';

import 'package:jukebox/services/music_service.dart';
import 'package:jukebox/views/music/album_view.dart';
import 'package:jukebox/views/music/music_controller.dart';
import 'package:jukebox/views/music/music_page.dart';
import 'package:jukebox/views/music/music_widgets.dart';
import 'package:jukebox/views/music/track_actions.dart';

/// A genre's page: the albums its tracks come from, then the tracks.
class GenreView extends StatefulWidget {
  final MusicGenre genre;
  final MusicService service;

  const GenreView({super.key, required this.genre, required this.service});

  static Future<void> open(
    BuildContext context,
    MusicGenre genre, {
    required MusicService service,
  }) => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => GenreView(genre: genre, service: service),
    ),
  );

  @override
  State<GenreView> createState() => _GenreViewState();
}

class _GenreViewState extends State<GenreView> {
  late final _loader = MusicLoader<MusicGenreDetails>(
    cached: () => widget.service.cachedGenre(widget.genre.name),
    fetch: () => widget.service.fetchGenre(widget.genre.name),
    label: 'MusicGenre',
  );

  static const _sortPref = 'genre_tracks_sort';

  @override
  Widget build(BuildContext context) {
    final service = widget.service;
    final genre = widget.genre;
    final sort = TrackSortBar.of(context, _sortPref, TrackSort.artist);
    return MusicPage<MusicGenreDetails>(
      title: genre.name,
      loader: _loader,
      failedMessage: m.music.genreLoadFailed,
      header: (context, details, layout) => [
        readable(
          layout,
          SliverToBoxAdapter(
            child: MusicPageHeader(
              wide: layout.wide,
              cover: MusicCover(
                url: genre.cover,
                service: service,
                icon: Icons.category_outlined,
                radius: 16,
                iconSize: 64,
              ),
              title: genre.name,
              lines: [
                HeaderLine(
                  m.music.trackCount(
                    details?.tracks.length ?? genre.trackCount,
                  ),
                  wide: layout.wide,
                ),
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
        final albums = sortAlbums(details.albums, AlbumSort.title);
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
              fallback: TrackSort.artist,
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
