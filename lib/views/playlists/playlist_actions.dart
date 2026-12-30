import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/playlist.dart';

import 'package:jukebox/services/playlist_service.dart';
import 'package:jukebox/utils/app_toast.dart';
import 'package:jukebox/views/playlists/playlist_widgets.dart';
import 'package:jukebox/widgets/context_menu.dart';

/// Asks for a name and makes an empty playlist of it. Answers the playlist
/// made, or null when cancelled or it failed.
Future<PlaylistSummary?> createPlaylist(
  BuildContext context, {
  required PlaylistService service,
}) async {
  final name = await askPlaylistText(
    context,
    title: m.playlists.newPlaylist,
    label: m.playlists.name,
    confirm: m.playlists.create,
  );
  if (name == null || name.isEmpty) return null;
  try {
    final created = await service.create(name);
    showAppToast(
      message: m.playlists.created(created.name),
      kind: ToastKind.success,
    );
    return created;
  } catch (e) {
    debugPrint('[playlists] not created: $e');
    showAppToast(message: m.playlists.createFailed, kind: ToastKind.error);
    return null;
  }
}

Future<PlaylistSummary?> renamePlaylist(
  BuildContext context,
  PlaylistSummary playlist, {
  required PlaylistService service,
}) async {
  final name = await askPlaylistText(
    context,
    title: m.playlists.renameTitle,
    label: m.playlists.name,
    confirm: m.playlists.save,
    initial: playlist.name,
  );
  if (name == null || name.isEmpty || name == playlist.name) return null;
  return _saving(() => service.update(playlist.id, name: name));
}

Future<PlaylistSummary?> describePlaylist(
  BuildContext context,
  PlaylistSummary playlist, {
  required PlaylistService service,
}) async {
  final description = await askPlaylistText(
    context,
    title: m.playlists.editDescription,
    label: m.playlists.description,
    confirm: m.playlists.save,
    initial: playlist.description ?? '',
    multiline: true,
    allowEmpty: true,
  );
  if (description == null || description == (playlist.description ?? '')) {
    return null;
  }
  return _saving(() => service.update(playlist.id, description: description));
}

Future<PlaylistSummary?> _saving(
  Future<PlaylistSummary> Function() save,
) async {
  try {
    return await save();
  } catch (e) {
    debugPrint('[playlists] not saved: $e');
    showAppToast(message: m.playlists.saveFailed, kind: ToastKind.error);
    return null;
  }
}

/// Deletes [playlist] once the listener confirms. Answers whether it went.
Future<bool> deletePlaylist(
  BuildContext context,
  PlaylistSummary playlist, {
  required PlaylistService service,
}) async {
  if (!await confirmPlaylistDelete(context, playlist)) return false;
  try {
    await service.delete(playlist.id);
    showAppToast(message: m.playlists.deleted(playlist.name));
    return true;
  } catch (e) {
    debugPrint('[playlists] not deleted: $e');
    showAppToast(message: m.playlists.deleteFailed, kind: ToastKind.error);
    return false;
  }
}

/// Rename, Edit description and Delete for one of the listener's own
/// playlists; nothing for one shared with them. [onChanged] hears of each
/// change made, [onDeleted] of the playlist gone.
List<ContextMenuAction> playlistManageActions(
  BuildContext context,
  PlaylistSummary playlist, {
  required PlaylistService service,
  ValueChanged<PlaylistSummary>? onChanged,
  VoidCallback? onDeleted,
}) {
  if (playlist.shared) return const [];
  return [
    ContextMenuAction(
      icon: Icons.edit_outlined,
      label: m.playlists.rename,
      onSelected: () async {
        final changed = await renamePlaylist(
          context,
          playlist,
          service: service,
        );
        if (changed != null) onChanged?.call(changed);
      },
    ),
    ContextMenuAction(
      icon: Icons.notes_rounded,
      label: m.playlists.editDescription,
      onSelected: () async {
        final changed = await describePlaylist(
          context,
          playlist,
          service: service,
        );
        if (changed != null) onChanged?.call(changed);
      },
    ),
    ContextMenuAction(
      icon: Icons.delete_outline,
      label: m.playlists.delete,
      destructive: true,
      onSelected: () async {
        if (await deletePlaylist(context, playlist, service: service)) {
          onDeleted?.call();
        }
      },
    ),
  ];
}
