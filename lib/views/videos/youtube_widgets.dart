import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/playlist.dart';
import 'package:jukebox_core/models/youtube.dart';
import 'package:jukebox_core/services/api_client.dart';
import 'package:jukebox_core/services/diagnostic_log.dart';
import 'package:jukebox_core/utils/text_direction.dart';

import 'package:jukebox/player/playable.dart';
import 'package:jukebox/player/player_view_model.dart';
import 'package:jukebox/player/youtube_kind.dart';
import 'package:jukebox/utils/app_toast.dart';
import 'package:jukebox/views/player/player_dock.dart';
import 'package:jukebox/views/player/player_scope.dart';
import 'package:jukebox/views/player/video_area.dart';
import 'package:jukebox/views/playlists/add_to_playlist.dart';
import 'package:jukebox/views/podcasts/podcast_widgets.dart';
import 'package:jukebox/views/videos/youtube_controller.dart';
import 'package:jukebox/views/videos/youtube_link.dart';
import 'package:jukebox/views/share/shared_link_kind.dart';
import 'package:jukebox/widgets/context_menu.dart';

/// Opens a YouTube video's watch page in the browser, for a platform where
/// it can't play in the app.
Future<void> openOnYouTube(YouTubeVideo video) async {
  try {
    await launchUrl(Uri.parse(video.url), mode: LaunchMode.externalApplication);
  } catch (e) {
    DiagnosticLog.instance.info('youtube', 'Watch page not opened: $e');
  }
}

/// Plays [videos] from the one at [index], in place of whatever was queued,
/// and brings the player up to watch it in: YouTube's player is made where
/// it shows. Where YouTube can't play in the app, the video opens in the
/// browser, and the user is told so.
Future<void> playYouTubeVideos(
  BuildContext context,
  List<YouTubeVideo> videos, {
  int index = 0,
}) async {
  if (videos.isEmpty) return;
  final video = videos[index];
  if (!youTubePlaysInApp) {
    showAppToast(message: m.youtube.opensInBrowser);
    await openOnYouTube(video);
    return;
  }
  final player = PlayerScope.read(context);
  if (player == null) return;
  youTubeCornerDismissed.value = null;
  final Future<void> playing;
  if (player.isCurrentYouTube(video.id)) {
    playing = player.play();
  } else if (videos.length == 1) {
    playing = player.playYouTube(video);
  } else {
    playing = player.playYouTubes(videos, index: index);
  }
  showNowPlaying();
  await playing;
}

/// A YouTube video's menu: play, play next, add to the queue or a playlist,
/// open it on YouTube, remove it; and why it can't be downloaded.
List<ContextMenuAction> youTubeMenuActions(
  BuildContext context,
  YouTubeVideo video, {
  Future<void> Function(YouTubeVideo video)? onRemove,
}) {
  final player = PlayerScope.read(context);
  final inApp = youTubePlaysInApp;
  return [
    ContextMenuAction(
      icon: Icons.play_arrow_rounded,
      label: m.player.play,
      onSelected: () => playYouTubeVideos(context, [video]),
    ),
    if (player != null && inApp) ...[
      ContextMenuAction(
        icon: Icons.playlist_play_rounded,
        label: m.player.playNext,
        onSelected: () {
          player.playNext(YouTubePlayable(video));
          showAppToast(message: m.player.playingNext);
        },
      ),
      ContextMenuAction(
        icon: Icons.playlist_add_rounded,
        label: m.player.addToQueue,
        onSelected: () {
          final before = player.queue.length;
          player.addToQueue(YouTubePlayable(video));
          showAppToast(
            message: player.queue.length == before
                ? m.player.alreadyQueued
                : m.player.addedToQueue,
          );
        },
      ),
    ],
    addToPlaylistAction(
      context,
      () => [PlaylistItemRef(PlaylistEntryType.youtube, video.id)],
    ),
    ContextMenuAction(
      icon: Icons.open_in_new_rounded,
      label: m.youtube.openOnYouTube,
      onSelected: () => openOnYouTube(video),
    ),
    ContextMenuAction(
      icon: Icons.download_outlined,
      label: m.youtube.notDownloadable,
      enabled: false,
      onSelected: () {},
    ),
    if (onRemove != null)
      ContextMenuAction(
        icon: Icons.delete_outline_rounded,
        label: m.youtube.remove,
        destructive: true,
        onSelected: () => onRemove(video),
      ),
  ];
}

/// How far through [video] the user is, following the player while it
/// plays: null for one not started or watched.
class _LiveProgress extends StatelessWidget {
  final YouTubeVideo video;
  final Widget Function(BuildContext context, double? progress) builder;

  const _LiveProgress({required this.video, required this.builder});

  @override
  Widget build(BuildContext context) {
    final player = PlayerScope.maybeOf(context);
    final length = video.duration;
    if (player == null ||
        !player.isCurrentYouTube(video.id) ||
        length == null ||
        length <= 0) {
      return builder(context, video.progress);
    }
    return ValueListenableBuilder<Duration>(
      valueListenable: player.position,
      builder: (context, at, _) {
        final seconds = at.inSeconds;
        return builder(
          context,
          seconds <= 0 ? video.progress : (seconds / length).clamp(0.0, 1.0),
        );
      },
    );
  }
}

/// A YouTube video's 16:9 thumbnail: its length in the corner, a "New"
/// badge for one from a followed channel never played, how far through it
/// the user is along its foot, and a mark once it's been watched.
class YouTubePoster extends StatelessWidget {
  final YouTubeVideo video;
  final double radius;

  const YouTubePoster({super.key, required this.video, this.radius = 12});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final length = video.duration;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Stack(
        children: [
          PodcastCover.ofKind(
            PlayableKind.youtube,
            url: video.thumbnail,
            radius: 0,
            iconSize: 40,
            aspectRatio: kVideoAspect,
          ),
          if (video.isNew)
            PositionedDirectional(
              top: 6,
              start: 6,
              child: DecoratedBox(
                key: ValueKey('new-${video.id}'),
                decoration: BoxDecoration(
                  color: cs.primary,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  child: Text(
                    m.youtube.newBadge,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: cs.onPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          if (length != null && length > 0)
            PositionedDirectional(
              end: 6,
              bottom: 8,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.7),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.symmetric(
                    horizontal: 4,
                    vertical: 1,
                  ),
                  child: Text(
                    formatClock(Duration(seconds: length)),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          if (video.watched)
            PositionedDirectional(
              top: 6,
              end: 6,
              child: Tooltip(
                message: m.videos.watched,
                child: CircleAvatar(
                  key: ValueKey('yt-watched-${video.id}'),
                  radius: 12,
                  backgroundColor: cs.primary,
                  child: Icon(
                    Icons.check_rounded,
                    size: 16,
                    color: cs.onPrimary,
                  ),
                ),
              ),
            ),
          PositionedDirectional(
            start: 0,
            end: 0,
            bottom: 0,
            child: _LiveProgress(
              video: video,
              builder: (context, progress) => progress == null
                  ? const SizedBox.shrink()
                  : LinearProgressIndicator(
                      key: ValueKey('yt-progress-${video.id}'),
                      value: progress,
                      minHeight: 4,
                      color: cs.primary,
                      backgroundColor: Colors.black38,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A YouTube video in a grid: thumbnail, title and channel.
class YouTubeTile extends StatelessWidget {
  final YouTubeVideo video;
  final VoidCallback onTap;
  final Future<void> Function(YouTubeVideo video)? onRemove;

  const YouTubeTile({
    super.key,
    required this.video,
    required this.onTap,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final title = video.displayTitle;
    final channel = video.channelName;
    return ContextMenuArea(
      actions: () => youTubeMenuActions(context, video, onRemove: onRemove),
      child: InkWell(
        key: ValueKey('youtube-${video.id}'),
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            YouTubePoster(video: video),
            const SizedBox(height: 8),
            Text(
              title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              textDirection: detectTextDirection(title),
              style: theme.textTheme.titleSmall,
            ),
            if (channel != null)
              Text(
                channel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textDirection: detectTextDirection(channel),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// What to tell the user about a request the server refused or never got.
String youTubeFailureText(Object error, String fallback) {
  if (error is ApiException) return error.serverMessage ?? fallback;
  return fallback;
}

/// Asks for a YouTube video or channel link and adds it: a video is saved,
/// a channel followed. Answers what was added, or null when the dialog was
/// dismissed.
Future<YouTubeAddResult?> showYouTubeAddDialog(
  BuildContext context,
  YouTubeController controller,
) => showDialog<YouTubeAddResult>(
  context: context,
  builder: (context) => _AddDialog(controller: controller),
);

class _AddDialog extends StatefulWidget {
  final YouTubeController controller;

  const _AddDialog({required this.controller});

  @override
  State<_AddDialog> createState() => _AddDialogState();
}

class _AddDialogState extends State<_AddDialog> {
  final _text = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _text.addListener(() => setState(() => _error = null));
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  SharedLinkKind? get _kind => classifyYouTubeInput(_text.text);

  Future<void> _submit() async {
    final kind = _kind;
    if (kind == SharedLinkKind.youtubePlaylist) {
      setState(() => _error = m.share.youtubePlaylistHint);
      return;
    }
    if (kind == null) {
      setState(() => _error = m.youtube.notYouTube);
      return;
    }
    setState(() => _busy = true);
    try {
      final result = await widget.controller.add(_text.text);
      if (!mounted) return;
      Navigator.of(context).pop(result);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = youTubeFailureText(
          e,
          kind == SharedLinkKind.youtubeChannel
              ? m.youtube.followFailed
              : m.youtube.addFailed,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final channel = _kind == SharedLinkKind.youtubeChannel;
    return AlertDialog(
      title: Text(m.youtube.add),
      content: TextField(
        key: const ValueKey('youtube-link-field'),
        controller: _text,
        autofocus: true,
        enabled: !_busy,
        keyboardType: TextInputType.url,
        textDirection: TextDirection.ltr,
        decoration: InputDecoration(
          labelText: m.youtube.linkLabel,
          hintText: m.youtube.linkHint,
          errorText: _error,
          errorMaxLines: 4,
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          child: Text(m.common.cancel),
        ),
        FilledButton(
          key: const ValueKey('youtube-add-submit'),
          onPressed: _busy || _text.text.trim().isEmpty ? null : _submit,
          child: _busy
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(channel ? m.youtube.followChannel : m.youtube.addVideo),
        ),
      ],
    );
  }
}

/// Tells the user what adding a link came to.
void announceYouTubeAdded(YouTubeAddResult result) => showAppToast(
  message: switch (result) {
    YouTubeVideoAdded(:final video) => m.youtube.added(video.displayTitle),
    YouTubeChannelFollowed(:final channel) => m.youtube.followingChannel(
      channel.displayTitle,
    ),
  },
);

/// Says how YouTube plays in the app on this platform: YouTube's own
/// player, no background play, downloads or casting, and the platform's
/// picture-in-picture, or the browser where it can't play in the app.
Future<void> showYouTubeAbout(BuildContext context) {
  final lines = [
    if (youTubePlaysInApp) ...[
      m.youtube.aboutPlayer,
      if (isAndroidHost) m.youtube.aboutPip,
      if (isIosHost) m.youtube.aboutNoPip,
    ] else
      m.youtube.aboutBrowser,
  ];
  return showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(m.youtube.about),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final (i, line) in lines.indexed) ...[
            if (i > 0) const SizedBox(height: 12),
            Text(line),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).okButtonLabel),
        ),
      ],
    ),
  );
}

/// Overrides the host the about dialog describes, in tests.
@visibleForTesting
TargetPlatform? debugYouTubeHost;

bool get isAndroidHost =>
    (debugYouTubeHost ?? defaultTargetPlatform) == TargetPlatform.android;

bool get isIosHost =>
    (debugYouTubeHost ?? defaultTargetPlatform) == TargetPlatform.iOS;

/// Runs [action], telling the user [failure] (or what the server said) if
/// it fails.
Future<void> tryYouTube(Future<void> Function() action, String failure) async {
  try {
    await action();
  } catch (e) {
    showAppToast(
      message: youTubeFailureText(e, failure),
      kind: ToastKind.error,
    );
  }
}
