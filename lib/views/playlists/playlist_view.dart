import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/playlist.dart';
import 'package:jukebox_core/models/youtube.dart';
import 'package:jukebox_core/utils/text_direction.dart';

import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/services/playlist_service.dart';
import 'package:jukebox/utils/app_toast.dart';
import 'package:jukebox/views/music/music_page.dart';
import 'package:jukebox/views/music/music_widgets.dart';
import 'package:jukebox/views/player/played_actions.dart';
import 'package:jukebox/views/player/player_dock.dart';
import 'package:jukebox/views/player/player_scope.dart';
import 'package:jukebox/views/playlists/add_to_playlist.dart';
import 'package:jukebox/views/playlists/playlist_actions.dart';
import 'package:jukebox/views/playlists/playlist_playback.dart';
import 'package:jukebox/views/playlists/playlist_widgets.dart';
import 'package:jukebox/views/videos/youtube_widgets.dart';
import 'package:jukebox/widgets/context_menu.dart';
import 'package:jukebox/widgets/readable_width.dart';

/// A playlist's page: its items of every kind, played from the top, shuffled,
/// from where the listener left off, or from any item tapped. The
/// listener's own playlists of chosen items can be renamed, described,
/// reordered by dragging, emptied item by item and deleted; a shared one
/// only plays, and a smart one plays what its rules pick.
class PlaylistView extends StatefulWidget {
  /// The playlist as it was opened, from the list.
  final PlaylistSummary playlist;
  final PlaylistService service;

  const PlaylistView({
    super.key,
    required this.playlist,
    required this.service,
  });

  static Future<void> open(
    BuildContext context,
    PlaylistSummary playlist, {
    required PlaylistService service,
  }) => Navigator.of(context).push(
    MaterialPageRoute(
      builder: (_) => PlaylistView(playlist: playlist, service: service),
    ),
  );

  @override
  State<PlaylistView> createState() => _PlaylistViewState();
}

class _Removal {
  final PlaylistEntry entry;
  final int index;

  /// Whether the order was saved while it waited, without it.
  bool reordered = false;

  _Removal(this.entry, this.index);
}

class _PlaylistViewState extends State<PlaylistView> {
  PlaylistService get _service => widget.service;

  late PlaylistSummary _playlist = widget.playlist;
  List<PlaylistEntry>? _entries;
  bool _failed = false;

  /// Removals waiting out their Undo: the server still holds them, so a new
  /// order sent meanwhile names them too.
  final List<_Removal> _pending = [];

  @override
  void initState() {
    super.initState();
    final cached = _service.cachedPlaylist(widget.playlist.id);
    if (cached != null) _show(cached);
    _refresh();
  }

  void _show(PlaylistDetails details) {
    _playlist = details.playlist;
    final pending = {for (final r in _pending) r.entry.itemId};
    _entries = [
      for (final e in details.entries)
        if (e.itemId == 0 || !pending.contains(e.itemId)) e,
    ];
  }

  Future<void> _refresh() async {
    try {
      final details = await _service.fetchPlaylist(widget.playlist.id);
      if (!mounted) return;
      setState(() {
        _show(details);
        _failed = false;
      });
    } catch (e) {
      debugPrint('[playlists] ${widget.playlist.id} not read: $e');
      if (mounted) setState(() => _failed = true);
    }
  }

  Future<void> _pullToRefresh() async {
    await _refresh();
    if (_failed) {
      showAppToast(
        message: m.playlists.playlistLoadFailed,
        kind: ToastKind.error,
      );
    }
  }

  PlaylistDetails get _details =>
      PlaylistDetails(playlist: _playlist, entries: _entries ?? const []);

  // -- Playing --

  Future<void> _play(
    PlayerController player, {
    int from = 0,
    bool shuffle = false,
  }) async {
    final played = await PlaylistPlayback.of(
      player,
      service: _service,
    ).play(_details, from: from, shuffle: shuffle);
    if (!played) {
      showAppToast(message: m.playlists.nothingPlayable);
      return;
    }
    if (!_playlist.shared && !shuffle && mounted) {
      setState(() => _playlist = _playlist.copyWith(lastIndex: from));
    }
  }

  void _tap(PlayerController? player, int index) {
    final entry = _entries![index];
    final youTube = entry.type == PlaylistEntryType.youtube;
    if (!playsInApp(entry.type)) {
      if (youTube) {
        showAppToast(message: m.youtube.opensInBrowser);
        unawaited(openOnYouTube(YouTubeVideo.fromJson(entry.media)));
        return;
      }
      showAppToast(message: m.playlists.playsOnWeb);
      return;
    }
    if (player == null) return;
    unawaited(_play(player, from: index));
    // YouTube's player is made where it shows.
    if (youTube) showNowPlaying();
  }

  // -- Changing --

  void _changed(PlaylistSummary playlist) {
    if (mounted) setState(() => _playlist = playlist);
  }

  void _deleted() {
    if (mounted) Navigator.of(context).pop();
  }

  void _remove(PlaylistEntry entry) {
    final entries = _entries;
    if (entries == null) return;
    final index = entries.indexOf(entry);
    if (index < 0) return;
    final removal = _Removal(entry, index);
    setState(() {
      entries.removeAt(index);
      _pending.add(removal);
    });
    final playlistId = _playlist.id;
    showDeferredUndoToast(
      message: m.playlists.removed,
      undoLabel: m.common.undo,
      onUndo: () {
        _pending.remove(removal);
        if (!mounted) return;
        setState(() {
          final list = _entries!;
          list.insert(math.min(removal.index, list.length), entry);
        });
        if (removal.reordered) unawaited(_saveOrder());
      },
      commit: () async {
        try {
          await _service.removeItem(playlistId, entry.itemId);
          _pending.remove(removal);
          final now = _entries;
          if (now != null) _service.rememberEntries(playlistId, now);
        } catch (e) {
          debugPrint('[playlists] not removed: $e');
          _pending.remove(removal);
          showAppToast(
            message: m.playlists.removeFailed,
            kind: ToastKind.error,
          );
          if (!mounted) return;
          setState(() {
            final list = _entries!;
            list.insert(math.min(removal.index, list.length), entry);
          });
        }
      },
    );
  }

  void _reorder(int from, int to) {
    final entries = _entries;
    if (entries == null || to == from) return;
    final previous = [...entries];
    setState(() => entries.insert(to, entries.removeAt(from)));
    for (final removal in _pending) {
      removal.reordered = true;
    }
    unawaited(_saveOrder(previous));
  }

  Future<void> _saveOrder([List<PlaylistEntry>? previous]) async {
    final entries = _entries;
    if (entries == null) return;
    final playlistId = _playlist.id;
    try {
      await _service.reorder(playlistId, [
        for (final e in entries) e.itemId,
        for (final r in _pending) r.entry.itemId,
      ]);
      _service.rememberEntries(playlistId, entries);
    } catch (e) {
      debugPrint('[playlists] not reordered: $e');
      showAppToast(message: m.playlists.moveFailed, kind: ToastKind.error);
      if (previous != null && mounted) setState(() => _entries = previous);
    }
  }

  List<ContextMenuAction> _entryActions(
    BuildContext context,
    PlayerController? player,
    PlaylistEntry entry,
  ) {
    final item = entryPlayable(entry);
    final ref = entry.ref;
    return [
      if (player != null && item != null) ...[
        ContextMenuAction(
          icon: Icons.playlist_play_rounded,
          label: m.player.playNext,
          onSelected: () {
            player.playNext(item);
            showAppToast(message: m.player.playingNext);
          },
        ),
        ContextMenuAction(
          icon: Icons.playlist_add_rounded,
          label: m.player.addToQueue,
          onSelected: () {
            final added = player.addAllToQueue([item]);
            showAppToast(
              message: added == 0
                  ? m.player.alreadyQueued
                  : m.player.addedToQueue,
            );
          },
        ),
      ],
      // Only the owner's own media go into their playlists.
      if (ref != null && !_playlist.shared && !entry.unavailable)
        addToPlaylistAction(context, () => [ref], service: _service),
      // Someone else's playlist plays their media, which keeps no marks of
      // the listener's.
      if (item != null && !entry.viaShare)
        ...playedActionsFor(
          item,
          listened: entry.type == PlaylistEntryType.chapter
              ? entry.media['played'] == true
              : null,
        ),
      if (_playlist.editable)
        ContextMenuAction(
          icon: Icons.remove_circle_outline,
          label: m.playlists.remove,
          destructive: true,
          onSelected: () => _remove(entry),
        ),
    ];
  }

  // -- Layout --

  @override
  Widget build(BuildContext context) {
    final player = PlayerScope.maybeOf(context);
    final manage = playlistManageActions(
      context,
      _playlist,
      service: _service,
      onChanged: _changed,
      onDeleted: _deleted,
    );
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _playlist.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textDirection: detectTextDirection(_playlist.name),
        ),
        actions: [
          if (manage.isNotEmpty)
            ContextMenuButton(
              key: const ValueKey('playlist-menu'),
              actions: () => playlistManageActions(
                context,
                _playlist,
                service: _service,
                onChanged: _changed,
                onDeleted: _deleted,
              ),
            ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final PageLayout layout = (
            wide: constraints.maxWidth >= 600,
            gutter: math.max(0.0, (constraints.maxWidth - kReadableWidth) / 2),
          );
          return RefreshIndicator(
            onRefresh: _pullToRefresh,
            child: CustomScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                readable(
                  layout,
                  SliverToBoxAdapter(child: _header(player, layout.wide)),
                ),
                ..._content(context, player, layout),
                SliverPadding(
                  padding: EdgeInsetsDirectional.only(
                    bottom: MediaQuery.paddingOf(context).bottom + 16,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _header(PlayerController? player, bool wide) {
    final theme = Theme.of(context);
    final entries = _entries;
    final covers = <String>[];
    for (final e in entries ?? const <PlaylistEntry>[]) {
      final cover = e.cover;
      if (cover != null && !covers.contains(cover)) covers.add(cover);
      if (covers.length == 4) break;
    }
    final description = _playlist.description;
    final owner = _playlist.ownerName;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final align = wide ? TextAlign.start : TextAlign.center;
    return MusicPageHeader(
      wide: wide,
      cover: PlaylistMosaic(
        covers: covers,
        smart: _playlist.smart,
        shared: _playlist.shared,
        radius: 16,
        iconSize: 64,
      ),
      title: _playlist.name,
      lines: [
        if (description != null)
          Text(
            description,
            textAlign: align,
            textDirection: detectTextDirection(description),
            style: muted,
          ),
        HeaderLine(
          [
            if (_playlist.shared && owner != null) m.playlists.sharedBy(owner),
            if (_playlist.smart) m.playlists.smart,
            if (entries != null) m.playlists.itemCount(entries.length),
          ].join(' · '),
          wide: wide,
        ),
        if (_playlist.smart && !_playlist.shared)
          _Note(
            key: const ValueKey('smart-note'),
            icon: Icons.auto_awesome_outlined,
            text: m.playlists.smartNote,
            wide: wide,
          ),
        if (_playlist.shared)
          _Note(
            key: const ValueKey('read-only-note'),
            icon: Icons.lock_outline,
            text: m.playlists.readOnly,
            wide: wide,
          ),
        if (player != null && entries != null && entries.isNotEmpty)
          Padding(
            padding: const EdgeInsetsDirectional.only(top: 8),
            child: Align(
              alignment: wide
                  ? AlignmentDirectional.centerStart
                  : Alignment.center,
              child: _buttons(player),
            ),
          ),
      ],
    );
  }

  Widget _buttons(PlayerController player) {
    final resume = _details.resumeIndex;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        FilledButton.icon(
          key: const ValueKey('playlist-play'),
          onPressed: () => _play(player, from: resume),
          icon: const Icon(Icons.play_arrow_rounded),
          label: Text(resume > 0 ? m.playlists.continuePlaying : m.player.play),
        ),
        FilledButton.tonalIcon(
          key: const ValueKey('playlist-shuffle'),
          onPressed: () => _play(player, shuffle: true),
          icon: const Icon(Icons.shuffle_rounded),
          label: Text(m.player.shuffle),
        ),
        if (resume > 0)
          OutlinedButton.icon(
            key: const ValueKey('playlist-from-start'),
            onPressed: () => _play(player),
            icon: const Icon(Icons.replay_rounded),
            label: Text(m.playlists.fromStart),
          ),
      ],
    );
  }

  List<Widget> _content(
    BuildContext context,
    PlayerController? player,
    PageLayout layout,
  ) {
    final entries = _entries;
    if (entries == null) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: _failed
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(m.playlists.playlistLoadFailed),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: _refresh,
                        child: Text(m.common.retry),
                      ),
                    ],
                  )
                : const CircularProgressIndicator(),
          ),
        ),
      ];
    }
    if (entries.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: MusicMessage(
            icon: Icons.queue_music_rounded,
            title: m.playlists.nothingHere,
            body: _playlist.editable ? m.playlists.nothingHereBody : null,
          ),
        ),
      ];
    }
    final currentKey = player?.current?.key;
    Widget row(BuildContext context, int i, {Widget? handle}) {
      final entry = entries[i];
      final key = entryPlayable(entry)?.key;
      final actions = _entryActions(context, player, entry);
      final tile = PlaylistEntryRow(
        entry: entry,
        number: i + 1,
        playing: key != null && key == currentKey,
        onTap: entry.unavailable ? null : () => _tap(player, i),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (actions.isNotEmpty)
              ContextMenuButton(
                actions: () => _entryActions(context, player, entry),
              ),
            ?handle,
          ],
        ),
      );
      if (actions.isEmpty) return tile;
      return ContextMenuArea(
        actions: () => _entryActions(context, player, entry),
        child: tile,
      );
    }

    if (!_playlist.editable) {
      return [
        readable(
          layout,
          SliverList.builder(
            itemCount: entries.length,
            itemBuilder: (context, i) =>
                KeyedSubtree(key: ValueKey('entry-$i'), child: row(context, i)),
          ),
        ),
      ];
    }
    return [
      readable(
        layout,
        SliverReorderableList(
          itemCount: entries.length,
          onReorderItem: _reorder,
          itemBuilder: (context, i) => Material(
            key: ValueKey('entry-${entries[i].itemId}'),
            type: MaterialType.transparency,
            child: row(
              context,
              i,
              handle: ReorderableDragStartListener(
                index: i,
                child: Tooltip(
                  message: m.playlists.dragToReorder,
                  child: const Padding(
                    padding: EdgeInsetsDirectional.all(8),
                    child: Icon(Icons.drag_handle_rounded),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    ];
  }
}

class _Note extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool wide;

  const _Note({
    super.key,
    required this.icon,
    required this.text,
    required this.wide,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: wide
            ? MainAxisAlignment.start
            : MainAxisAlignment.center,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              style: theme.textTheme.bodySmall?.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }
}
