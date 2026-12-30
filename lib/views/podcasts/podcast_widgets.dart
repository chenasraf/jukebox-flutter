import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/widgets/avif_image.dart';

import 'package:jukebox/downloads/download_manager.dart';
import 'package:jukebox/services/podcast_service.dart';
import 'package:jukebox/utils/cover_source.dart';

/// A podcast's square cover, read through the image cache with the session's
/// sign-in, or from the copy kept with a download. A podcast without one, or
/// whose cover can't be had, shows a podcast glyph instead.
class PodcastCover extends StatelessWidget {
  final String? url;
  final double radius;

  /// Size of the stand-in glyph, which scales with the cover around it.
  final double iconSize;

  const PodcastCover({
    super.key,
    required this.url,
    this.radius = 12,
    this.iconSize = 40,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: cs.surfaceContainerHighest,
      child: Center(
        child: Icon(Icons.podcasts, size: iconSize, color: cs.onSurfaceVariant),
      ),
    );
    final inline = dataCoverBytes(url);
    final kept = DownloadManager.maybeInstance?.coverFile(url);
    final resolved = coverUrlOnServer(url);
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: AspectRatio(
        aspectRatio: 1,
        child: inline != null
            ? Image.memory(
                inline,
                fit: BoxFit.cover,
                gaplessPlayback: true,
                errorBuilder: (_, _, _) => placeholder,
              )
            : kept != null
            ? AvifFileImage(kept, fit: BoxFit.cover, errorWidget: placeholder)
            : resolved == null || url!.startsWith('data:')
            ? placeholder
            : AvifNetworkImage(
                imageUrl: resolved,
                headers: coverHeaders(resolved),
                fit: BoxFit.cover,
                errorWidget: placeholder,
              ),
      ),
    );
  }
}

/// A thin bar of how far through an episode the user is.
class EpisodeProgressBar extends StatelessWidget {
  final double value;
  final double height;

  const EpisodeProgressBar({super.key, required this.value, this.height = 4});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(height / 2),
      child: LinearProgressIndicator(
        value: value,
        minHeight: height,
        color: cs.primary,
        backgroundColor: cs.surfaceContainerHighest,
      ),
    );
  }
}

/// A small icon and label marking a state of an episode, such as played or
/// saved on the server.
class EpisodeTag extends StatelessWidget {
  final IconData icon;
  final String label;

  const EpisodeTag({super.key, required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(label, style: theme.textTheme.labelSmall?.copyWith(color: color)),
      ],
    );
  }
}
