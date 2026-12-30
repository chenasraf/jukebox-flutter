import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/music.dart';
import 'package:jukebox_core/models/nav_section.dart';
import 'package:jukebox_core/models/playlist.dart';
import 'package:jukebox_core/models/search.dart';
import 'package:jukebox_core/services/deep_link_service.dart';
import 'package:jukebox_core/utils/text_direction.dart';

import 'package:jukebox/services/audiobook_service.dart';
import 'package:jukebox/services/music_service.dart';
import 'package:jukebox/utils/modal_route.dart';
import 'package:jukebox/views/audiobooks/audiobook_actions.dart';
import 'package:jukebox/views/music/music_section_view.dart';
import 'package:jukebox/views/music/track_actions.dart';
import 'package:jukebox/views/player/player_scope.dart';
import 'package:jukebox/views/playlists/add_to_playlist.dart';
import 'package:jukebox/views/search/search_actions.dart';
import 'package:jukebox/views/search/search_controller.dart';
import 'package:jukebox/widgets/context_menu.dart';
import 'package:jukebox/widgets/readable_width.dart';

bool _searchOpen = false;

/// Opens search over the whole app, starting on [section]'s kind. A search
/// already open stays the only one.
Future<void> openLibrarySearch(BuildContext context, {NavSection? section}) {
  if (_searchOpen) return Future.value();
  _searchOpen = true;
  final navigator = Navigator.of(context, rootNavigator: true);
  return navigator
      .push(
        adaptiveModalRoute<void>(
          context,
          SearchView(
            initialKind: section == null
                ? null
                : SearchKind.forSection(section),
          ),
        ),
      )
      .whenComplete(() => _searchOpen = false);
}

String searchKindLabel(SearchKind kind) => switch (kind) {
  SearchKind.music => m.search.kindMusic,
  SearchKind.videos => m.search.kindVideos,
  SearchKind.podcasts => m.search.kindPodcasts,
  SearchKind.audiobooks => m.search.kindAudiobooks,
  SearchKind.radio => m.search.kindRadio,
};

/// The heading over results of [type]; the type itself for one the app
/// doesn't know.
String searchGroupLabel(String type) => switch (type) {
  'track' => m.search.groupTracks,
  'album' => m.search.groupAlbums,
  'artist' => m.search.groupArtists,
  'podcast' => m.search.groupPodcasts,
  'episode' => m.search.groupEpisodes,
  'audiobook' => m.search.groupAudiobooks,
  'video' => m.search.groupVideos,
  'radio' => m.search.groupStations,
  _ => type,
};

IconData searchGroupIcon(String type) => switch (type) {
  'track' => Icons.music_note_outlined,
  'album' => Icons.album_outlined,
  'artist' => Icons.person_outline,
  'podcast' => Icons.podcasts,
  'episode' => Icons.play_circle_outline,
  'audiobook' => Icons.auto_stories_outlined,
  'video' => Icons.movie_outlined,
  'radio' => Icons.radio_outlined,
  _ => Icons.search,
};

/// Searches the whole library: a field, a chip per kind to narrow it to
/// (all or none picked search everything), and the results grouped by type
/// as the web app groups them. With nothing typed, the recent searches.
class SearchView extends StatefulWidget {
  final SearchKind? initialKind;
  final LibrarySearchController? controller;
  final SearchOpener? opener;

  const SearchView({super.key, this.initialKind, this.controller, this.opener});

  @override
  State<SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<SearchView> {
  late final LibrarySearchController _controller =
      widget.controller ??
      LibrarySearchController(initialKind: widget.initialKind);
  late final SearchOpener _opener = widget.opener ?? AppSearchOpener();
  final _field = TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    if (widget.controller == null) _controller.dispose();
    _field.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _onChanged() {
    if (mounted) setState(() {});
  }

  void _close() {
    if (mounted) Navigator.of(context).maybePop();
  }

  void _useRecent(String query) {
    _field.value = TextEditingValue(
      text: query,
      selection: TextSelection.collapsed(offset: query.length),
    );
    _controller.setQuery(query);
    _focus.requestFocus();
  }

  void _open(SearchResult result) {
    _controller.rememberQuery();
    unawaited(
      openSearchResult(context, result, opener: _opener, close: _close),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(
            presentedAsDialog(context) ? Icons.close : Icons.arrow_back,
          ),
          tooltip: m.common.closeDialog,
          onPressed: _close,
        ),
        titleSpacing: 0,
        title: _SearchBox(
          controller: _field,
          focusNode: _focus,
          onChanged: _controller.setQuery,
          onSubmitted: (_) => _controller.rememberQuery(),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(52),
          child: _KindChips(
            selected: _controller.kinds,
            onToggle: _controller.toggleKind,
          ),
        ),
      ),
      body: ReadableWidth(child: _body(context)),
    );
  }

  Widget _body(BuildContext context) {
    final c = _controller;
    if (!c.hasQuery) {
      if (c.recents.isEmpty) return _Note(m.search.typeMore);
      return _Recents(
        recents: c.recents,
        onUse: _useRecent,
        onForget: c.forgetRecent,
        onClear: c.forgetAllRecents,
      );
    }
    final results = c.results;
    if (c.failed) {
      return _Note(
        m.search.failed,
        action: TextButton(onPressed: c.retry, child: Text(m.common.retry)),
      );
    }
    if (results == null) {
      return const Center(child: CircularProgressIndicator());
    }
    if (results.isEmpty && !c.loading) {
      return _Note(m.search.nothingFound(c.query));
    }
    final groups = c.groups;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Column(
      children: [
        SizedBox(
          height: 2,
          child: c.loading ? const LinearProgressIndicator() : null,
        ),
        Expanded(
          child: ListView(
            key: const ValueKey('search-results'),
            padding: EdgeInsetsDirectional.only(bottom: 16 + bottom),
            children: [
              for (final group in groups) ...[
                _GroupHeader(type: group.type),
                for (final result in group.results)
                  _ResultTile(
                    result: result,
                    target: targetOf(result, _opener),
                    opener: _opener,
                    onOpen: () => _open(result),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _SearchBox extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final ValueChanged<String> onSubmitted;

  const _SearchBox({
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onSubmitted,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) => TextField(
        key: const ValueKey('search-field'),
        controller: controller,
        focusNode: focusNode,
        autofocus: true,
        textDirection: detectTextDirection(value.text),
        textInputAction: TextInputAction.search,
        decoration: InputDecoration(
          hintText: m.search.hint,
          border: InputBorder.none,
          suffixIcon: value.text.isEmpty
              ? null
              : IconButton(
                  icon: const Icon(Icons.close),
                  tooltip: m.common.clearSearch,
                  onPressed: () {
                    controller.clear();
                    onChanged('');
                    focusNode.requestFocus();
                  },
                ),
        ),
        onChanged: onChanged,
        onSubmitted: onSubmitted,
      ),
    );
  }
}

class _KindChips extends StatelessWidget {
  final Set<SearchKind> selected;
  final ValueChanged<SearchKind> onToggle;

  const _KindChips({required this.selected, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.fromSTEB(12, 6, 12, 10),
        children: [
          for (final kind in SearchKind.values)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 8),
              child: FilterChip(
                key: ValueKey('search-kind-${kind.name}'),
                label: Text(searchKindLabel(kind)),
                selected: selected.contains(kind),
                onSelected: (_) => onToggle(kind),
              ),
            ),
        ],
      ),
    );
  }
}

class _GroupHeader extends StatelessWidget {
  final String type;

  const _GroupHeader({required this.type});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 4),
      child: Semantics(
        header: true,
        child: Text(
          searchGroupLabel(type),
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
      ),
    );
  }
}

class _ResultTile extends StatelessWidget {
  final SearchResult result;
  final SearchTarget target;
  final SearchOpener opener;
  final VoidCallback onOpen;

  const _ResultTile({
    required this.result,
    required this.target,
    required this.opener,
    required this.onOpen,
  });

  List<ContextMenuAction> _actions(BuildContext context) => switch (target) {
    final SearchTrackTarget t => _trackActions(context, t),
    SearchAlbumTarget(:final albumArtist, :final album) => albumMenuActions(
      context,
      MusicAlbum(album: album, albumArtist: albumArtist),
      service: MusicService.instance,
    ),
    SearchAudiobookTarget(:final bookId) => switch (AudiobookService.instance
        .cachedBooks()
        ?.where((b) => b.id == bookId)
        .firstOrNull) {
      final book? => bookMenuActions(context, book),
      null => const [],
    },
    _ => const [],
  };

  List<ContextMenuAction> _trackActions(
    BuildContext context,
    SearchTrackTarget track,
  ) {
    final music = MusicService.instance;
    Future<void> withTrack(
      void Function(BuildContext context, MusicTrack track) action,
    ) async {
      final found = await findSearchTrack(track, music);
      if (found != null && context.mounted) action(context, found);
    }

    return [
      if (PlayerScope.read(context) != null) ...[
        ContextMenuAction(
          icon: Icons.playlist_play_rounded,
          label: m.player.playNext,
          onSelected: () => withTrack(
            (context, t) => playTracksNext(context, [t], service: music),
          ),
        ),
        ContextMenuAction(
          icon: Icons.playlist_add_rounded,
          label: m.player.addToQueue,
          onSelected: () => withTrack(
            (context, t) => queueTracks(context, [t], service: music),
          ),
        ),
      ],
      addToPlaylistAction(
        context,
        () => [PlaylistItemRef(PlaylistEntryType.track, track.trackId)],
      ),
      if (opener.showsSection(NavSection.music))
        ContextMenuAction(
          icon: Icons.album_outlined,
          label: m.search.goToAlbum,
          onSelected: () {
            Navigator.of(context).maybePop();
            opener.openInSection(
              DeepLink(
                section: NavSection.music,
                objectType: kAlbumLinkType,
                objectId: albumLinkId(track.albumArtist, track.album),
              ),
            );
          },
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final onWeb = target is SearchWebTarget;
    final actions = onWeb ? const <ContextMenuAction>[] : _actions(context);
    final subtitle = result.subtitle;
    final tile = ListTile(
      contentPadding: !onWeb && actions.isNotEmpty
          ? ContextMenuButton.tilePadding
          : null,
      leading: Icon(searchGroupIcon(result.type)),
      title: Text(
        result.title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textDirection: detectTextDirection(result.title),
      ),
      subtitle: subtitle == null
          ? null
          : Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textDirection: detectTextDirection(subtitle),
            ),
      trailing: onWeb
          ? Tooltip(
              message: m.search.openOnWeb,
              child: const Icon(Icons.open_in_new, size: 20),
            )
          : actions.isEmpty
          ? null
          : ContextMenuButton(actions: () => _actions(context)),
      onTap: onOpen,
    );
    if (actions.isEmpty) return tile;
    return ContextMenuArea(actions: () => _actions(context), child: tile);
  }
}

class _Recents extends StatelessWidget {
  final List<String> recents;
  final ValueChanged<String> onUse;
  final ValueChanged<String> onForget;
  final VoidCallback onClear;

  const _Recents({
    required this.recents,
    required this.onUse,
    required this.onForget,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView(
      key: const ValueKey('search-recents'),
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 4, 0),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  m.search.recent,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.clear_all),
                tooltip: m.search.clearRecent,
                onPressed: onClear,
              ),
            ],
          ),
        ),
        for (final q in recents)
          ListTile(
            leading: const Icon(Icons.history),
            title: Text(q, textDirection: detectTextDirection(q)),
            trailing: IconButton(
              icon: const Icon(Icons.close, size: 20),
              tooltip: m.search.forgetRecent,
              onPressed: () => onForget(q),
            ),
            onTap: () => onUse(q),
          ),
      ],
    );
  }
}

class _Note extends StatelessWidget {
  final String text;
  final Widget? action;

  const _Note(this.text, {this.action});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (action case final action?) ...[const SizedBox(height: 8), action],
        ],
      ),
    );
  }
}
