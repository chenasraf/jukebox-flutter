import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/youtube.dart';
import 'package:jukebox_core/utils/text_direction.dart';

import 'package:jukebox/utils/app_toast.dart';
import 'package:jukebox/views/music/music_widgets.dart';
import 'package:jukebox/views/videos/video_widgets.dart';
import 'package:jukebox/views/videos/youtube_controller.dart';
import 'package:jukebox/views/videos/youtube_widgets.dart';
import 'package:jukebox/widgets/context_menu.dart';
import 'package:jukebox/widgets/readable_width.dart';

/// Checks the channels for new videos and says how many came in.
Future<void> checkYouTubeChannels(YouTubeController controller) async {
  try {
    final added = await controller.checkChannels();
    showAppToast(
      message: added > 0 ? m.youtube.newVideos(added) : m.youtube.noNewVideos,
    );
  } catch (_) {
    showAppToast(message: m.youtube.checkFailed, kind: ToastKind.error);
  }
}

/// Asks before unfollowing [channel], whose videos go with it, then does.
Future<bool> unfollowYouTubeChannel(
  BuildContext context,
  YouTubeController controller,
  YouTubeChannel channel,
) async {
  final sure = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(m.youtube.unfollowTitle(channel.displayTitle)),
      content: Text(m.youtube.unfollowBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(m.common.cancel),
        ),
        FilledButton(
          key: const ValueKey('youtube-unfollow-confirm'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(m.youtube.unfollow),
        ),
      ],
    ),
  );
  if (sure != true) return false;
  var done = false;
  await tryYouTube(() async {
    await controller.unfollow(channel);
    done = true;
  }, m.youtube.unfollowFailed);
  return done;
}

Future<void> _setNotify(
  YouTubeController controller,
  YouTubeChannel channel,
  bool notify,
) => tryYouTube(
  () => controller.setNotify(channel, notify),
  m.youtube.notifyFailed,
);

/// The channel's menu: open it on YouTube, its notifications, unfollow.
List<ContextMenuAction> _channelActions(
  BuildContext context,
  YouTubeController controller,
  YouTubeChannel channel, {
  VoidCallback? onUnfollowed,
}) => [
  if (channel.url.isNotEmpty)
    ContextMenuAction(
      icon: Icons.open_in_new_rounded,
      label: m.youtube.openOnYouTube,
      onSelected: () => launchUrl(
        Uri.parse(channel.url),
        mode: LaunchMode.externalApplication,
      ),
    ),
  ContextMenuAction(
    icon: channel.notifyNewVideos
        ? Icons.notifications_active_rounded
        : Icons.notifications_none_rounded,
    label: m.youtube.notify,
    onSelected: () => _setNotify(controller, channel, !channel.notifyNewVideos),
  ),
  ContextMenuAction(
    icon: Icons.person_remove_outlined,
    label: m.youtube.unfollow,
    destructive: true,
    onSelected: () async {
      if (await unfollowYouTubeChannel(context, controller, channel)) {
        onUnfollowed?.call();
      }
    },
  ),
];

/// A channel's round picture, or a glyph without one.
class YouTubeChannelAvatar extends StatelessWidget {
  final YouTubeChannel channel;
  final double radius;

  const YouTubeChannelAvatar({
    super.key,
    required this.channel,
    this.radius = 20,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final url = channel.thumbnail;
    final glyph = Icon(
      channel.lastError != null
          ? Icons.error_outline_rounded
          : Icons.smart_display_outlined,
      size: radius,
      color: channel.lastError != null ? cs.error : cs.onSurfaceVariant,
    );
    return CircleAvatar(
      radius: radius,
      backgroundColor: cs.surfaceContainerHighest,
      foregroundImage: url == null ? null : NetworkImage(url),
      onForegroundImageError: url == null ? null : (_, _) {},
      child: glyph,
    );
  }
}

/// The channels the user follows: each with its new videos counted, its
/// notifications switch and a menu to open or unfollow it; a tap opens its
/// videos. Checking them for new videos sits in the app bar.
class YouTubeChannelsView extends StatefulWidget {
  final YouTubeController controller;

  const YouTubeChannelsView({super.key, required this.controller});

  static Future<void> open(
    BuildContext context,
    YouTubeController controller,
  ) => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => YouTubeChannelsView(controller: controller),
    ),
  );

  @override
  State<YouTubeChannelsView> createState() => _YouTubeChannelsViewState();
}

class _YouTubeChannelsViewState extends State<YouTubeChannelsView> {
  YouTubeController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _add() async {
    final result = await showYouTubeAddDialog(context, _controller);
    if (result != null) announceYouTubeAdded(result);
  }

  @override
  Widget build(BuildContext context) {
    final channels = _controller.channels;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(m.youtube.channels),
        actions: [
          IconButton(
            key: const ValueKey('youtube-check-channels'),
            tooltip: m.youtube.checkChannels,
            onPressed: _controller.checking || channels.isEmpty
                ? null
                : () => checkYouTubeChannels(_controller),
            icon: _controller.checking
                ? const SizedBox.square(
                    dimension: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh_rounded),
          ),
          IconButton(
            key: const ValueKey('youtube-channels-add'),
            tooltip: m.youtube.add,
            onPressed: _add,
            icon: const Icon(Icons.add_link_rounded),
          ),
        ],
      ),
      body: channels.isEmpty
          ? MusicMessage(
              icon: Icons.subscriptions_outlined,
              title: m.youtube.noChannelsTitle,
              body: m.youtube.noChannelsBody,
              action: FilledButton.icon(
                onPressed: _add,
                icon: const Icon(Icons.add_link_rounded),
                label: Text(m.youtube.add),
              ),
            )
          : ReadableWidth(
              child: ListView.builder(
                padding: EdgeInsetsDirectional.only(
                  top: 8,
                  bottom: MediaQuery.paddingOf(context).bottom + 16,
                ),
                itemCount: channels.length,
                itemBuilder: (context, i) {
                  final channel = channels[i];
                  final fresh = _controller.newCount(channel.id);
                  final error = channel.lastError;
                  return ContextMenuArea(
                    actions: () =>
                        _channelActions(context, _controller, channel),
                    child: ListTile(
                      key: ValueKey('channel-${channel.id}'),
                      leading: YouTubeChannelAvatar(channel: channel),
                      title: Text(
                        channel.displayTitle,
                        textDirection: detectTextDirection(
                          channel.displayTitle,
                        ),
                      ),
                      subtitle: error != null
                          ? Text(
                              m.youtube.channelProblem(error),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: theme.colorScheme.error),
                            )
                          : null,
                      onTap: () => YouTubeChannelView.open(
                        context,
                        _controller,
                        channel.id,
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (fresh > 0)
                            Badge(
                              key: ValueKey('channel-new-${channel.id}'),
                              label: Text('$fresh'),
                              backgroundColor: theme.colorScheme.primary,
                              textColor: theme.colorScheme.onPrimary,
                            ),
                          Tooltip(
                            message: m.youtube.notify,
                            child: Switch(
                              key: ValueKey('channel-notify-${channel.id}'),
                              value: channel.notifyNewVideos,
                              onChanged: (on) =>
                                  _setNotify(_controller, channel, on),
                            ),
                          ),
                          Builder(
                            builder: (anchor) => IconButton(
                              key: ValueKey('channel-menu-${channel.id}'),
                              tooltip: MaterialLocalizations.of(
                                context,
                              ).showMenuTooltip,
                              icon: const Icon(Icons.more_vert_rounded),
                              onPressed: () => showContextMenuBelow(
                                anchor,
                                _channelActions(context, _controller, channel),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}

/// One channel's videos, newest first, with its menu in the app bar.
class YouTubeChannelView extends StatefulWidget {
  final YouTubeController controller;
  final int channelId;

  const YouTubeChannelView({
    super.key,
    required this.controller,
    required this.channelId,
  });

  static Future<void> open(
    BuildContext context,
    YouTubeController controller,
    int channelId,
  ) => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) =>
          YouTubeChannelView(controller: controller, channelId: channelId),
    ),
  );

  @override
  State<YouTubeChannelView> createState() => _YouTubeChannelViewState();
}

class _YouTubeChannelViewState extends State<YouTubeChannelView> {
  YouTubeController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final channel = _controller.channel(widget.channelId);
    final videos = _controller.videosOf(widget.channelId);
    final title = channel?.displayTitle ?? '';
    return Scaffold(
      appBar: AppBar(
        title: Text(title, textDirection: detectTextDirection(title)),
        actions: [
          if (channel != null)
            Builder(
              builder: (anchor) => IconButton(
                tooltip: MaterialLocalizations.of(context).showMenuTooltip,
                icon: const Icon(Icons.more_vert_rounded),
                onPressed: () => showContextMenuBelow(
                  anchor,
                  _channelActions(
                    context,
                    _controller,
                    channel,
                    onUnfollowed: () {
                      if (mounted) Navigator.of(context).maybePop();
                    },
                  ),
                ),
              ),
            ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) => CustomScrollView(
          slivers: [
            const SliverPadding(padding: EdgeInsetsDirectional.only(top: 16)),
            VideoGrid(
              count: videos.length,
              tileWidth: constraints.maxWidth >= 600 ? 260 : 200,
              builder: (context, i) => YouTubeTile(
                video: videos[i],
                onTap: () => playYouTubeVideos(context, videos, index: i),
                onRemove: (video) => tryYouTube(
                  () => _controller.remove(video),
                  m.youtube.removeFailed,
                ),
              ),
            ),
            SliverPadding(
              padding: EdgeInsetsDirectional.only(
                bottom: MediaQuery.paddingOf(context).bottom + 16,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
