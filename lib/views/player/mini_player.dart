import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';

import 'package:jukebox/views/player/cover_colors.dart';
import 'package:jukebox/views/player/now_playing_view.dart';
import 'package:jukebox/views/player/player_controls.dart';
import 'package:jukebox/views/podcasts/podcast_widgets.dart';

/// Height of the mini player, for content under it to keep clear of.
const double kMiniPlayerHeight = 64;

/// The phone's player above the navigation: cover, title, podcast and
/// play/pause, with a thin line of progress along its foot. A tap or a swipe
/// up opens Now Playing.
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    return PlayerViewBuilder(
      builder: (context, player, view) => CoverTheme(
        coverUrl: view.coverUrl,
        child: Builder(
          builder: (context) {
            // Read under CoverTheme, so the controls take the cover's colours.
            final theme = Theme.of(context);
            final scheme = theme.colorScheme;
            final background = Color.alphaBlend(
              scheme.primaryContainer.withValues(alpha: 0.55),
              scheme.surfaceContainerHigh,
            );
            return Semantics(
              container: true,
              label: m.player.miniPlayer,
              child: GestureDetector(
                onVerticalDragEnd: (d) {
                  if ((d.primaryVelocity ?? 0) < -200) openNowPlaying(context);
                },
                child: Material(
                  color: background,
                  elevation: 3,
                  shadowColor: Colors.black45,
                  borderRadius: BorderRadius.circular(16),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => openNowPlaying(context),
                    child: SizedBox(
                      height: kMiniPlayerHeight,
                      child: Stack(
                        children: [
                          Padding(
                            padding: const EdgeInsetsDirectional.fromSTEB(
                              8,
                              8,
                              4,
                              10,
                            ),
                            child: Row(
                              children: [
                                PodcastCover(
                                  url: view.coverUrl,
                                  radius: 8,
                                  iconSize: 22,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        view.title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.titleSmall,
                                      ),
                                      Text(
                                        view.failed
                                            ? m.player.playFailed
                                            : view.subtitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: view.failed
                                                  ? theme.colorScheme.error
                                                  : theme
                                                        .colorScheme
                                                        .onSurfaceVariant,
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                                PlayPauseButton(
                                  player: player,
                                  view: view,
                                  size: 48,
                                  foreground: scheme.primary,
                                ),
                              ],
                            ),
                          ),
                          PositionedDirectional(
                            start: 12,
                            end: 12,
                            bottom: 3,
                            child: _MiniProgress(color: scheme.primary),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _MiniProgress extends StatelessWidget {
  final Color color;

  const _MiniProgress({required this.color});

  @override
  Widget build(BuildContext context) {
    return PlayerViewBuilder(
      followPosition: true,
      builder: (context, _, view) => ClipRRect(
        borderRadius: BorderRadius.circular(1),
        child: LinearProgressIndicator(
          value: view.progress ?? 0,
          minHeight: 2,
          color: color,
          backgroundColor: color.withValues(alpha: 0.2),
        ),
      ),
    );
  }
}
