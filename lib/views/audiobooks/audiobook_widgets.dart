import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/models/audiobook.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/widgets/avif_image.dart';

import 'package:jukebox/downloads/download_manager.dart';
import 'package:jukebox/services/audiobook_service.dart';

/// A book's square cover, read through the image cache with the session's
/// sign-in. A book without one shows a book glyph instead.
///
/// With [showProgress], a thin bar along its foot shows how far through the
/// book the user is, as the web app's grid does.
class BookCover extends StatelessWidget {
  final Audiobook book;
  final AudiobookService service;
  final double radius;
  final double iconSize;
  final bool showProgress;

  const BookCover({
    super.key,
    required this.book,
    required this.service,
    this.radius = 12,
    this.iconSize = 40,
    this.showProgress = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: cs.surfaceContainerHighest,
      child: Center(
        child: Icon(
          Icons.auto_stories_outlined,
          size: iconSize,
          color: cs.onSurfaceVariant,
        ),
      ),
    );
    final url = service.coverUrl(book);
    final kept = url == null
        ? null
        : DownloadManager.maybeInstance?.bookCoverFile(book.id);
    final progress = showProgress ? book.progress : null;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: AspectRatio(
        aspectRatio: 1,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (kept != null)
              AvifFileImage(kept, fit: BoxFit.cover, errorWidget: placeholder)
            else if (url == null)
              placeholder
            else
              AvifNetworkImage(
                imageUrl: url,
                headers:
                    AuthService.instance.credentials?.basicAuthHeaders ??
                    const {},
                fit: BoxFit.cover,
                errorWidget: placeholder,
              ),
            if (progress != null)
              PositionedDirectional(
                start: 8,
                end: 8,
                bottom: 8,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(2),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 4,
                    color: cs.primary,
                    // Dark enough to read over any cover.
                    backgroundColor: Colors.black.withValues(alpha: 0.45),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
