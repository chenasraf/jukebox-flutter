import 'package:flutter/foundation.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/podcast.dart';
import 'package:jukebox_core/models/youtube.dart';
import 'package:jukebox_core/services/api_client.dart';

import 'package:jukebox/services/shared_link_service.dart';
import 'shared_link_kind.dart';

enum ShareAction { subscribe, save, follow, addToPlaylist }

/// What the share screen offers for one shared link, and how far each offer
/// has got.
class ShareLinkController extends ChangeNotifier {
  ShareLinkController(this.link, {SharedLinkService? service})
    : kind = classifySharedLink(link),
      _service = service ?? SharedLinkService.instance;

  final Uri link;
  final SharedLinkKind kind;
  final SharedLinkService _service;

  String get _url => link.toString();

  /// The offers the server can carry out for this kind of link.
  List<ShareAction> get actions => switch (kind) {
    SharedLinkKind.podcast => const [ShareAction.subscribe],
    SharedLinkKind.youtubeVideo => const [
      ShareAction.save,
      ShareAction.addToPlaylist,
    ],
    SharedLinkKind.youtubeChannel => const [ShareAction.follow],
    SharedLinkKind.youtubePlaylist ||
    SharedLinkKind.radioStream ||
    SharedLinkKind.unsupported => const [],
  };

  ShareAction? _busy;
  ShareAction? get busy => _busy;

  final Set<ShareAction> _done = {};
  bool isDone(ShareAction action) => _done.contains(action);

  String? _error;
  String? get error => _error;

  String? _message;
  String? get message => _message;

  SharedYouTubeItem? _video;

  /// The shared video once it is saved, to watch.
  YouTubeVideo? get savedVideo => _video?.video;

  /// Subscribes to the shared podcast. Null when it failed, with [error]
  /// saying why.
  Future<PodcastSubscription?> subscribe() async {
    final result = await _run(
      ShareAction.subscribe,
      () => _service.subscribePodcast(_url),
    );
    if (result == null) return null;
    _finish(
      ShareAction.subscribe,
      result.existing ? m.share.alreadySubscribed : m.share.subscribed,
    );
    return result.subscription;
  }

  Future<void> save() async {
    final video = await _saveVideo(ShareAction.save);
    if (video != null) _finish(ShareAction.save, m.share.saved);
  }

  Future<void> follow() async {
    final channel = await _run(
      ShareAction.follow,
      () => _service.followYouTubeChannel(_url),
    );
    if (channel != null) _finish(ShareAction.follow, m.share.following);
  }

  /// Saves the video when it isn't yet, then answers the playlists it can go
  /// in. Null when either step failed.
  Future<List<PlaylistChoice>?> playlistChoices() async {
    final video = await _saveVideo(ShareAction.addToPlaylist);
    if (video == null) return null;
    _done.add(ShareAction.save);
    return _run(ShareAction.addToPlaylist, _service.fetchPlaylistChoices);
  }

  Future<void> addToPlaylist(PlaylistChoice playlist) async {
    final video = _video;
    if (video == null) return;
    final added = await _run(
      ShareAction.addToPlaylist,
      () => _service.addYouTubeVideoToPlaylist(playlist.id, video.id),
    );
    if (added == null) return;
    if (added) {
      _finish(ShareAction.addToPlaylist, m.share.addedTo(playlist.name));
    } else {
      _error = m.share.failed;
      _notify();
    }
  }

  Future<SharedYouTubeItem?> _saveVideo(ShareAction action) async {
    final saved = _video;
    if (saved != null) return saved;
    return _video = await _run(
      action,
      () => _service.saveYouTubeVideo(_url),
      settle: action == ShareAction.save,
    );
  }

  /// Runs [call] as [action], leaving [busy] set until it settles unless
  /// [settle] is false, for a step that another one follows at once.
  Future<T?> _run<T>(
    ShareAction action,
    Future<T> Function() call, {
    bool settle = true,
  }) async {
    if (_busy != null && _busy != action) return null;
    _busy = action;
    _error = null;
    _message = null;
    _notify();
    try {
      final result = await call();
      if (settle) _busy = null;
      return result;
    } catch (e) {
      _busy = null;
      _error = shareErrorText(e);
      return null;
    } finally {
      _notify();
    }
  }

  void _finish(ShareAction action, String message) {
    _busy = null;
    _done.add(action);
    _message = message;
    _notify();
  }

  bool _disposed = false;

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// What to tell the user about a failed request: that the server couldn't be
/// reached, or what the server said.
String shareErrorText(Object error) {
  if (error is OfflineException) return m.share.needsServer;
  if (error is ApiException) return error.serverMessage ?? m.share.failed;
  return m.share.failed;
}
