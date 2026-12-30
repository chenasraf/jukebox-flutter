import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/nav_section.dart';
import 'package:jukebox_core/models/podcast.dart';
import 'package:jukebox_core/models/youtube.dart';
import 'package:jukebox_core/services/deep_link_service.dart';
import 'package:jukebox_core/services/prefs_service.dart';
import 'package:jukebox_core/utils/text_direction.dart';
import 'package:jukebox/services/shared_link_service.dart';
import 'package:jukebox/views/podcasts/podcasts_section_view.dart'
    show kPodcastLinkType;
import 'package:jukebox/views/videos/youtube_widgets.dart';
import 'package:jukebox/widgets/readable_width.dart';
import 'share_link_controller.dart';
import 'shared_link_kind.dart';

final _linkPattern = RegExp(r'https?://[^\s<>"]+', caseSensitive: false);

/// The first web link in a share payload, from shared text or a shared URL.
/// Null when the payload carries none, which the app ignores.
Uri? sharedLink(List<SharedMediaFile> files) {
  for (final file in files) {
    if (file.type != SharedMediaType.text && file.type != SharedMediaType.url) {
      continue;
    }
    for (final source in [file.path, ?file.message]) {
      final link = linkInText(source);
      if (link != null) return link;
    }
  }
  return null;
}

/// The first web link in [text], or null when it holds none.
Uri? linkInText(String text) {
  final match = _linkPattern.firstMatch(text);
  if (match == null) return null;
  final uri = Uri.tryParse(match.group(0)!);
  return uri != null && uri.host.isNotEmpty ? uri : null;
}

/// What a link shared from another app can become in Jukebox: a podcast
/// subscription, a saved YouTube video, a followed channel or a playlist
/// entry — or why it can't become anything.
class ShareLinkView extends StatefulWidget {
  final Uri link;
  final ShareLinkController? controller;

  /// Shows a podcast once it is subscribed to. Defaults to closing this
  /// screen onto the podcast's page in the Podcasts section.
  final void Function(BuildContext context, PodcastSubscription podcast)?
  onOpenPodcast;

  /// Plays a video once it is saved. Defaults to playing it and closing
  /// this screen onto the player.
  final void Function(BuildContext context, YouTubeVideo video)? onWatch;

  const ShareLinkView({
    super.key,
    required this.link,
    this.controller,
    this.onOpenPodcast,
    this.onWatch,
  });

  @override
  State<ShareLinkView> createState() => _ShareLinkViewState();
}

class _ShareLinkViewState extends State<ShareLinkView> {
  late final ShareLinkController _controller =
      widget.controller ?? ShareLinkController(widget.link);

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    if (widget.controller == null) _controller.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _subscribe() async {
    final podcast = await _controller.subscribe();
    if (podcast == null || !mounted) return;
    final open = widget.onOpenPodcast ?? _openPodcastSection;
    open(context, podcast);
  }

  /// The podcast's page sits in the Podcasts section, which a user can hide;
  /// then the screen stays put and says it is subscribed.
  static void _openPodcastSection(
    BuildContext context,
    PodcastSubscription podcast,
  ) {
    if (!PrefsService.instance.enabledNavOrder.contains(NavSection.podcasts)) {
      return;
    }
    Navigator.of(context).pop();
    DeepLinkService.instance.push(
      DeepLink(
        section: NavSection.podcasts,
        objectType: kPodcastLinkType,
        objectId: '${podcast.id}',
      ),
    );
  }

  static void _watchNow(BuildContext context, YouTubeVideo video) {
    unawaited(playYouTubeVideos(context, [video]));
    Navigator.of(context).pop();
  }

  Future<void> _addToPlaylist() async {
    final choices = await _controller.playlistChoices();
    if (choices == null || !mounted) return;
    final picked = await showModalBottomSheet<PlaylistChoice>(
      context: context,
      showDragHandle: true,
      builder: (context) => _PlaylistPicker(choices: choices),
    );
    if (picked != null) await _controller.addToPlaylist(picked);
  }

  VoidCallback? _onPressed(ShareAction action) {
    if (_controller.busy != null) return null;
    // A video can go in more than one playlist.
    if (_controller.isDone(action) && action != ShareAction.addToPlaylist) {
      return null;
    }
    return switch (action) {
      ShareAction.subscribe => _subscribe,
      ShareAction.save => _controller.save,
      ShareAction.follow => _controller.follow,
      ShareAction.addToPlaylist => _addToPlaylist,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = widget.link.toString();
    final actions = _controller.actions;
    final explanation = _explanation(_controller.kind);
    return Scaffold(
      appBar: AppBar(title: Text(m.share.title)),
      body: ReadableWidth(
        child: ListView(
          padding: const EdgeInsetsDirectional.all(16),
          children: [
            Card(
              child: ListTile(
                leading: Icon(_kindIcon(_controller.kind)),
                title: Text(_kindLabel(_controller.kind, widget.link)),
                subtitle: SelectableText(
                  text,
                  textDirection: detectTextDirection(text),
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ),
            if (explanation != null) ...[
              const SizedBox(height: 16),
              _Note(title: explanation.$1, body: explanation.$2),
            ],
            for (final (i, action) in actions.indexed) ...[
              SizedBox(height: i == 0 ? 16 : 8),
              _ActionButton(
                action: action,
                primary: i == 0,
                busy: _controller.busy == action,
                done: _controller.isDone(action),
                onPressed: _onPressed(action),
              ),
            ],
            if (_controller.savedVideo case final video?
                when _controller.isDone(ShareAction.save)) ...[
              const SizedBox(height: 8),
              FilledButton.tonalIcon(
                key: const ValueKey('share-watch'),
                onPressed: () => (widget.onWatch ?? _watchNow)(context, video),
                icon: const Icon(Icons.play_arrow_rounded),
                label: Text(m.share.watch),
              ),
            ],
            if (_controller.error case final error?) ...[
              const SizedBox(height: 16),
              _Status(
                text: error,
                icon: Icons.error_outline,
                color: theme.colorScheme.error,
              ),
            ] else if (_controller.message case final message?) ...[
              const SizedBox(height: 16),
              _Status(
                text: message,
                icon: Icons.check_circle_outline,
                color: theme.colorScheme.primary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

(String, String)? _explanation(SharedLinkKind kind) => switch (kind) {
  SharedLinkKind.unsupported => (m.share.unsupported, m.share.unsupportedHint),
  SharedLinkKind.youtubePlaylist => (
    m.share.unsupported,
    m.share.youtubePlaylistHint,
  ),
  SharedLinkKind.radioStream => (m.share.radioTitle, m.share.radioHint),
  _ => null,
};

IconData _kindIcon(SharedLinkKind kind) => switch (kind) {
  SharedLinkKind.podcast => Icons.podcasts,
  SharedLinkKind.youtubeVideo => Icons.smart_display_outlined,
  SharedLinkKind.youtubeChannel => Icons.subscriptions_outlined,
  SharedLinkKind.youtubePlaylist => Icons.video_library_outlined,
  SharedLinkKind.radioStream => Icons.radio,
  SharedLinkKind.unsupported => Icons.link,
};

String _kindLabel(SharedLinkKind kind, Uri link) => switch (kind) {
  SharedLinkKind.podcast => m.share.kindPodcast,
  SharedLinkKind.youtubeVideo => m.share.kindYouTubeVideo,
  SharedLinkKind.youtubeChannel => m.share.kindYouTubeChannel,
  SharedLinkKind.youtubePlaylist => m.share.kindYouTubePlaylist,
  SharedLinkKind.radioStream => m.share.kindRadio,
  SharedLinkKind.unsupported => link.host,
};

class _ActionButton extends StatelessWidget {
  final ShareAction action;
  final bool primary;
  final bool busy;
  final bool done;
  final VoidCallback? onPressed;

  const _ActionButton({
    required this.action,
    required this.primary,
    required this.busy,
    required this.done,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final Widget icon = busy
        ? const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Icon(
            done && action != ShareAction.addToPlaylist
                ? Icons.check
                : switch (action) {
                    ShareAction.subscribe => Icons.rss_feed,
                    ShareAction.save => Icons.bookmark_add_outlined,
                    ShareAction.follow => Icons.person_add_alt,
                    ShareAction.addToPlaylist => Icons.playlist_add,
                  },
          );
    final label = Text(switch (action) {
      ShareAction.subscribe => m.share.subscribe,
      ShareAction.save => m.share.save,
      ShareAction.follow => m.share.follow,
      ShareAction.addToPlaylist => m.share.addToPlaylist,
    });
    return primary
        ? FilledButton.icon(onPressed: onPressed, icon: icon, label: label)
        : OutlinedButton.icon(onPressed: onPressed, icon: icon, label: label);
  }
}

class _Note extends StatelessWidget {
  final String title;
  final String body;

  const _Note({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        Text(body, style: theme.textTheme.bodyMedium),
      ],
    );
  }
}

class _Status extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color color;

  const _Status({required this.text, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            textDirection: detectTextDirection(text),
            style: TextStyle(color: color),
          ),
        ),
      ],
    );
  }
}

class _PlaylistPicker extends StatelessWidget {
  final List<PlaylistChoice> choices;

  const _PlaylistPicker({required this.choices});

  @override
  Widget build(BuildContext context) {
    if (choices.isEmpty) {
      return Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 24, 32),
        child: Text(m.share.noPlaylists),
      );
    }
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        children: [
          for (final playlist in choices)
            ListTile(
              leading: const Icon(Icons.queue_music),
              title: Text(
                playlist.name,
                textDirection: detectTextDirection(playlist.name),
              ),
              onTap: () => Navigator.of(context).pop(playlist),
            ),
        ],
      ),
    );
  }
}
