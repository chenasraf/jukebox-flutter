import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/playlist.dart';
import 'package:jukebox_core/utils/text_direction.dart';

import 'package:jukebox/services/playlist_service.dart';
import 'package:jukebox/utils/app_toast.dart';
import 'package:jukebox/views/playlists/playlist_widgets.dart';
import 'package:jukebox/widgets/context_menu.dart';

/// What the playlist picker answers: a playlist to add to, or a new one to
/// make.
sealed class PlaylistPick {
  const PlaylistPick();
}

class ExistingPlaylist extends PlaylistPick {
  final PlaylistSummary playlist;
  const ExistingPlaylist(this.playlist);
}

class NewPlaylist extends PlaylistPick {
  const NewPlaylist();
}

/// The things to add, worked out once a playlist is picked: an album's
/// tracks or a book's chapters may need reading first. Null or empty adds
/// nothing.
typedef PlaylistItems = FutureOr<List<PlaylistItemRef>?> Function();

/// "Add to playlist…" for an item menu.
ContextMenuAction addToPlaylistAction(
  BuildContext context,
  PlaylistItems items, {
  PlaylistService? service,
}) => ContextMenuAction(
  icon: Icons.playlist_add_check_rounded,
  label: m.playlists.addToPlaylist,
  onSelected: () => addToPlaylist(context, items, service: service),
);

/// "Add to playlist…" for an episode's menu.
ContextMenuAction episodeToPlaylistAction(
  BuildContext context,
  int episodeId,
) => addToPlaylistAction(
  context,
  () => [PlaylistItemRef(PlaylistEntryType.podcast, episodeId)],
);

/// Asks which playlist to add [items] to, or for a new one's name, and adds
/// them there.
Future<void> addToPlaylist(
  BuildContext context,
  PlaylistItems items, {
  PlaylistService? service,
}) async {
  final playlists = service ?? PlaylistService.instance;
  final pick = await showPlaylistPicker(context, service: playlists);
  if (pick == null || !context.mounted) return;
  switch (pick) {
    case NewPlaylist():
      // The name first: asking it after a slow read of the items would
      // leave the listener waiting with nothing on screen.
      final name = await askPlaylistText(
        context,
        title: m.playlists.newPlaylist,
        label: m.playlists.name,
        confirm: m.playlists.create,
      );
      if (name == null || name.isEmpty) return;
      final refs = await items();
      if (refs == null || refs.isEmpty) return;
      try {
        final created = await playlists.create(name, items: refs);
        showAppToast(
          message: created.itemCount == 0
              ? m.playlists.created(created.name)
              : m.playlists.addedTo(created.itemCount, created.name),
          kind: ToastKind.success,
        );
      } catch (e) {
        debugPrint('[playlists] not created: $e');
        showAppToast(message: m.playlists.createFailed, kind: ToastKind.error);
      }
    case ExistingPlaylist(:final playlist):
      final refs = await items();
      if (refs == null || refs.isEmpty) return;
      try {
        final added = await playlists.addItems(playlist.id, refs);
        showAppToast(
          message: added == 0
              ? m.playlists.nothingAdded
              : m.playlists.addedTo(added, playlist.name),
          kind: added == 0 ? ToastKind.warning : ToastKind.success,
        );
      } catch (e) {
        debugPrint('[playlists] not added: $e');
        showAppToast(message: m.playlists.addFailed, kind: ToastKind.error);
      }
  }
}

/// A sheet of the playlists things can be added to, under a New playlist
/// row. Playlists shared with the listener and smart ones are left out:
/// only the owner adds to the one, and rules fill the other.
Future<PlaylistPick?> showPlaylistPicker(
  BuildContext context, {
  required PlaylistService service,
}) => showModalBottomSheet<PlaylistPick>(
  context: context,
  useRootNavigator: true,
  showDragHandle: true,
  isScrollControlled: true,
  builder: (_) => PlaylistPickerSheet(service: service),
);

class PlaylistPickerSheet extends StatefulWidget {
  final PlaylistService service;

  const PlaylistPickerSheet({super.key, required this.service});

  @override
  State<PlaylistPickerSheet> createState() => _PlaylistPickerSheetState();
}

class _PlaylistPickerSheetState extends State<PlaylistPickerSheet> {
  late List<PlaylistSummary>? _playlists = widget.service.cachedPlaylists();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final fetched = await widget.service.fetchPlaylists();
      if (mounted) setState(() => _playlists = fetched);
    } catch (e) {
      debugPrint('[playlists] picker list not read: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final choices = [
      for (final p in _playlists ?? const <PlaylistSummary>[])
        if (p.editable) p,
    ];
    final height = MediaQuery.sizeOf(context).height * 0.7;
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: height),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(24, 0, 24, 8),
              child: Text(
                m.playlists.addToPlaylist,
                style: theme.textTheme.titleMedium,
              ),
            ),
            ListTile(
              key: const ValueKey('picker-new'),
              leading: const Icon(Icons.add_rounded),
              title: Text(m.playlists.newPlaylist),
              onTap: () => Navigator.of(context).pop(const NewPlaylist()),
            ),
            const Divider(height: 1),
            if (choices.isEmpty && _loading)
              const Padding(
                padding: EdgeInsetsDirectional.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (choices.isEmpty)
              Padding(
                padding: const EdgeInsetsDirectional.all(24),
                child: Text(
                  m.playlists.noPlaylists,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              )
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final playlist in choices)
                      ListTile(
                        key: ValueKey('picker-${playlist.id}'),
                        leading: const Icon(Icons.queue_music_rounded),
                        title: Text(
                          playlist.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          textDirection: detectTextDirection(playlist.name),
                        ),
                        subtitle: Text(
                          m.playlists.itemCount(playlist.itemCount),
                        ),
                        onTap: () => Navigator.of(
                          context,
                        ).pop(ExistingPlaylist(playlist)),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
