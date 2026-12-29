import 'package:material_ui/material_ui.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/utils/text_direction.dart';
import 'package:jukebox/widgets/readable_width.dart';

/// The first web link in a share payload, from shared text or a shared URL.
/// Null when the payload carries none, which the app ignores.
Uri? sharedLink(List<SharedMediaFile> files) {
  final pattern = RegExp(r'https?://[^\s<>"]+', caseSensitive: false);
  for (final file in files) {
    if (file.type != SharedMediaType.text && file.type != SharedMediaType.url) {
      continue;
    }
    for (final source in [file.path, ?file.message]) {
      final match = pattern.firstMatch(source);
      if (match == null) continue;
      final uri = Uri.tryParse(match.group(0)!);
      if (uri != null && uri.host.isNotEmpty) return uri;
    }
  }
  return null;
}

/// What a shared link can become: a subscription, something to play, or a
/// playlist entry, each offered as an action that is drawn disabled.
class ShareLinkView extends StatelessWidget {
  final Uri link;

  const ShareLinkView({super.key, required this.link});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = link.toString();
    return Scaffold(
      appBar: AppBar(title: Text(m.share.title)),
      body: ReadableWidth(
        child: ListView(
          padding: const EdgeInsetsDirectional.all(16),
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.link),
                title: Text(
                  link.host,
                  textDirection: detectTextDirection(link.host),
                ),
                subtitle: SelectableText(
                  text,
                  textDirection: detectTextDirection(text),
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: null,
              icon: const Icon(Icons.rss_feed),
              label: const _Label(_ShareAction.subscribe),
            ),
            const SizedBox(height: 8),
            FilledButton.tonalIcon(
              onPressed: null,
              icon: const Icon(Icons.play_arrow),
              label: const _Label(_ShareAction.play),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: null,
              icon: const Icon(Icons.playlist_add),
              label: const _Label(_ShareAction.addToPlaylist),
            ),
          ],
        ),
      ),
    );
  }
}

enum _ShareAction { subscribe, play, addToPlaylist }

class _Label extends StatelessWidget {
  final _ShareAction action;

  const _Label(this.action);

  @override
  Widget build(BuildContext context) => Text(switch (action) {
    _ShareAction.subscribe => m.share.subscribe,
    _ShareAction.play => m.share.play,
    _ShareAction.addToPlaylist => m.share.addToPlaylist,
  });
}
