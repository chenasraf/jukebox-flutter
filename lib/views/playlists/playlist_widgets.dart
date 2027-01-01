import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/playlist.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/utils/text_direction.dart';
import 'package:jukebox_core/widgets/avif_image.dart';

import 'package:jukebox/services/music_service.dart';
import 'package:jukebox/utils/audiobook_format.dart';
import 'package:jukebox/utils/podcast_format.dart';
import 'package:jukebox/views/playlists/playlist_playback.dart';

String playlistKindLabel(PlaylistEntryType type) => switch (type) {
  PlaylistEntryType.track => m.playlists.kindTrack,
  PlaylistEntryType.podcast => m.playlists.kindEpisode,
  PlaylistEntryType.video => m.playlists.kindVideo,
  PlaylistEntryType.youtube => m.playlists.kindYouTube,
  PlaylistEntryType.radio => m.playlists.kindRadio,
  PlaylistEntryType.chapter => m.playlists.kindChapter,
};

IconData playlistKindIcon(PlaylistEntryType type) => switch (type) {
  PlaylistEntryType.track => Icons.music_note_rounded,
  PlaylistEntryType.podcast => Icons.podcasts,
  PlaylistEntryType.video => Icons.movie_outlined,
  PlaylistEntryType.youtube => Icons.smart_display_outlined,
  PlaylistEntryType.radio => Icons.radio_outlined,
  PlaylistEntryType.chapter => Icons.auto_stories_outlined,
};

/// The line under a playlist's name in a list: what fills it and how much it
/// holds, and whose it is when someone shared it.
String playlistSubtitle(PlaylistSummary playlist) => [
  if (playlist.shared && playlist.ownerName != null)
    m.playlists.sharedBy(playlist.ownerName!),
  if (playlist.smart) m.playlists.smart,
  m.playlists.itemCount(playlist.itemCount),
].join(' · ');

/// An image from the server, read with the session's sign-in, or [fallback]
/// when there is none or it doesn't load.
class PlaylistImage extends StatelessWidget {
  final String? url;
  final Widget fallback;

  const PlaylistImage({super.key, required this.url, required this.fallback});

  @override
  Widget build(BuildContext context) {
    // Track art goes by the address this session reaches the server at.
    final src = MusicService.instance.artUrl(url);
    if (src == null) return fallback;
    return AvifNetworkImage(
      imageUrl: src,
      headers: AuthService.instance.credentials?.basicAuthHeaders ?? const {},
      fit: BoxFit.cover,
      errorWidget: fallback,
    );
  }
}

/// A playlist's cover: its first items' art, one picture or four in a grid.
class PlaylistMosaic extends StatelessWidget {
  final List<String> covers;
  final bool smart;
  final bool shared;
  final double radius;
  final double iconSize;

  const PlaylistMosaic({
    super.key,
    required this.covers,
    this.smart = false,
    this.shared = false,
    this.radius = 8,
    this.iconSize = 28,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final placeholder = ColoredBox(
      color: cs.surfaceContainerHighest,
      child: Center(
        child: Icon(
          smart
              ? Icons.auto_awesome_outlined
              : shared
              ? Icons.people_outline
              : Icons.queue_music_rounded,
          size: iconSize,
          color: cs.onSurfaceVariant,
        ),
      ),
    );
    Widget tile(String url) => PlaylistImage(url: url, fallback: placeholder);
    final Widget content = switch (covers.length) {
      0 => placeholder,
      < 4 => tile(covers.first),
      _ => Column(
        children: [
          for (final row in [covers.sublist(0, 2), covers.sublist(2, 4)])
            Expanded(
              child: Row(
                children: [
                  for (final url in row)
                    Expanded(child: SizedBox.expand(child: tile(url))),
                ],
              ),
            ),
        ],
      ),
    };
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: AspectRatio(aspectRatio: 1, child: content),
    );
  }
}

/// An entry's cover with a badge in its corner telling what it is.
class PlaylistEntryCover extends StatelessWidget {
  final PlaylistEntry entry;
  final double size;

  const PlaylistEntryCover({super.key, required this.entry, this.size = 48});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final icon = playlistKindIcon(entry.type);
    final placeholder = ColoredBox(
      color: cs.surfaceContainerHighest,
      child: Center(
        child: Icon(icon, size: size / 2, color: cs.onSurfaceVariant),
      ),
    );
    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: PlaylistImage(url: entry.cover, fallback: placeholder),
            ),
          ),
          PositionedDirectional(
            end: -4,
            bottom: -4,
            child: Tooltip(
              message: playlistKindLabel(entry.type),
              child: Container(
                padding: const EdgeInsetsDirectional.all(3),
                decoration: BoxDecoration(
                  color: cs.secondaryContainer,
                  shape: BoxShape.circle,
                  border: Border.all(color: cs.surface, width: 1.5),
                ),
                child: Icon(
                  icon,
                  size: 12,
                  color: cs.onSecondaryContainer,
                  semanticLabel: playlistKindLabel(entry.type),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String? _text(Object? value) =>
    value is String && value.trim().isNotEmpty ? value.trim() : null;

/// What an entry's subtitle says of it, by kind, as the web says it.
String playlistEntryDetails(PlaylistEntry entry) {
  final media = entry.media;
  final parts = switch (entry.type) {
    PlaylistEntryType.track => [_text(media['artist']), _text(media['album'])],
    PlaylistEntryType.podcast => [m.playlists.kindEpisode],
    PlaylistEntryType.radio => [m.playlists.kindRadio, _text(media['country'])],
    PlaylistEntryType.youtube => [
      m.playlists.kindYouTube,
      _text(media['channelName']),
    ],
    PlaylistEntryType.chapter => [
      _text(media['album']),
      _text(media['artist']),
    ],
    PlaylistEntryType.video => [m.playlists.kindVideo],
  };
  final duration = entry.durationSeconds;
  return [
    for (final p in parts) ?p,
    if (duration != null && duration > 0) formatClock(duration * 1000),
  ].join(' · ');
}

/// How far into a started, unfinished episode or chapter the listener is,
/// from 0 to 1, or null.
double? playlistEntryProgress(PlaylistEntry entry) {
  final elapsed = entry.elapsedSeconds;
  final duration = entry.durationSeconds;
  if (elapsed == null || duration == null || duration <= 0) return null;
  return (elapsed / duration).clamp(0.0, 1.0);
}

/// One entry of a playlist's page: its cover and kind, its title, what it is,
/// whether it was played or how far in, and a note on entries the app
/// doesn't play.
class PlaylistEntryRow extends StatelessWidget {
  final PlaylistEntry entry;

  /// Its place in the playlist, from 1.
  final int number;
  final bool playing;
  final VoidCallback? onTap;
  final Widget? trailing;

  const PlaylistEntryRow({
    super.key,
    required this.entry,
    required this.number,
    this.playing = false,
    this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final plays = playsInApp(entry.type) && !entry.unavailable;
    final progress = playlistEntryProgress(entry);
    final title = entry.title ?? m.music.untitledTrack;
    final elapsed = entry.elapsedSeconds;
    final duration = entry.durationSeconds;
    final status = [
      if (entry.unavailable)
        m.playlists.unavailable
      else if (!plays)
        m.playlists.playsOnWeb,
      if (entry.played) m.podcasts.played,
      if (progress != null && elapsed != null && duration != null)
        m.podcasts.timeLeft(formatListeningTime(duration - elapsed)),
      playlistEntryDetails(entry),
    ].where((s) => s.isNotEmpty).join(' · ');
    return Opacity(
      opacity: plays ? 1 : 0.6,
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsetsDirectional.only(start: 8, end: 8),
        leading: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 28,
              child: Text(
                '$number',
                textAlign: TextAlign.center,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: playing ? cs.primary : cs.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(width: 4),
            PlaylistEntryCover(entry: entry),
          ],
        ),
        title: Text(
          title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textDirection: detectTextDirection(title),
          style: playing ? TextStyle(color: cs.primary) : null,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(status, maxLines: 1, overflow: TextOverflow.ellipsis),
            if (progress != null)
              Padding(
                padding: const EdgeInsetsDirectional.only(top: 4, end: 24),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 3,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
          ],
        ),
        trailing: trailing,
      ),
    );
  }
}

/// Asks for a playlist's name or description; null when cancelled.
Future<String?> askPlaylistText(
  BuildContext context, {
  required String title,
  required String label,
  required String confirm,
  String initial = '',
  bool multiline = false,
  bool allowEmpty = false,
}) => showDialog<String>(
  context: context,
  builder: (_) => _TextDialog(
    title: title,
    label: label,
    confirm: confirm,
    initial: initial,
    multiline: multiline,
    allowEmpty: allowEmpty,
  ),
);

class _TextDialog extends StatefulWidget {
  final String title;
  final String label;
  final String confirm;
  final String initial;
  final bool multiline;
  final bool allowEmpty;

  const _TextDialog({
    required this.title,
    required this.label,
    required this.confirm,
    required this.initial,
    required this.multiline,
    required this.allowEmpty,
  });

  @override
  State<_TextDialog> createState() => _TextDialogState();
}

class _TextDialogState extends State<_TextDialog> {
  late final _text = TextEditingController(text: widget.initial);

  @override
  void initState() {
    super.initState();
    _text.addListener(_onChanged);
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _onChanged() => setState(() {});

  bool get _canSave => widget.allowEmpty || _text.text.trim().isNotEmpty;

  void _save() {
    if (_canSave) Navigator.of(context).pop(_text.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        key: const ValueKey('playlist-text'),
        controller: _text,
        autofocus: true,
        textDirection: detectTextDirection(_text.text),
        minLines: 1,
        maxLines: widget.multiline ? 5 : 1,
        maxLength: widget.multiline ? 2000 : 255,
        textInputAction: widget.multiline
            ? TextInputAction.newline
            : TextInputAction.done,
        onSubmitted: widget.multiline ? null : (_) => _save(),
        decoration: InputDecoration(labelText: widget.label, counterText: ''),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(m.common.cancel),
        ),
        FilledButton(
          onPressed: _canSave ? _save : null,
          child: Text(widget.confirm),
        ),
      ],
    );
  }
}

/// Asks before deleting [playlist].
Future<bool> confirmPlaylistDelete(
  BuildContext context,
  PlaylistSummary playlist,
) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(m.playlists.deleteTitle(playlist.name)),
        content: Text(m.playlists.deleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(m.common.cancel),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(m.playlists.deleteConfirm),
          ),
        ],
      ),
    ) ??
    false;
