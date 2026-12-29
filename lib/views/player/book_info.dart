import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';

import 'package:jukebox/player/audiobook_kind.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/services/audiobook_service.dart';
import 'package:jukebox/utils/audiobook_format.dart';
import 'package:jukebox/utils/podcast_format.dart';

/// The book playing, as its page heads it: title, author, narrator, series
/// and length. Nothing for an item that is no book.
class BookInfo extends StatelessWidget {
  final PlayerController player;
  final AudiobookService? service;

  const BookInfo({super.key, required this.player, this.service});

  @override
  Widget build(BuildContext context) {
    final id = player.currentBookId;
    final details = id == null
        ? null
        : (service ?? AudiobookService.instance).cachedDetails(id);
    if (details == null) return const SizedBox.shrink();
    final book = details.book;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final series = formatSeries(book);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(24, 16, 24, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(book.title, style: theme.textTheme.titleMedium),
          if (book.author != null)
            Text(book.author!, style: theme.textTheme.titleSmall),
          if (book.narrator != null)
            Text(m.audiobooks.narratedBy(book.narrator!), style: muted),
          if (series != null) Text(series, style: muted),
          if (book.duration > 0)
            Text(formatListeningTime(book.duration), style: muted),
          if (details.chapters.isNotEmpty)
            Text(
              m.audiobooks.chapterCount(details.chapters.length),
              style: muted,
            ),
        ],
      ),
    );
  }
}
