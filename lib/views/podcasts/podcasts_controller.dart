import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:jukebox_core/models/podcast.dart';

import 'package:jukebox/services/podcast_service.dart';

/// The Podcasts section's state: the subscriptions, and the episodes to
/// continue listening to.
class PodcastsController extends ChangeNotifier {
  final PodcastService _service;
  PodcastService get service => _service;

  PodcastsController({PodcastService? service})
    : _service = service ?? PodcastService.instance {
    _listening = _service.listeningChanges.listen(_onListening);
  }

  late final StreamSubscription<ListeningChange> _listening;

  void _onListening(ListeningChange change) {
    if (change.onServer) {
      unawaited(refresh());
      return;
    }
    final cachedNext = _service.cachedNextEpisodes();
    if (cachedNext != null) _continue = selectContinueEpisodes(cachedNext);
    _notify();
  }

  List<PodcastSubscription>? _subscriptions;

  /// Favourites first, or null before anything has loaded.
  List<PodcastSubscription>? get subscriptions => _subscriptions;

  List<PodcastEpisode> _continue = const [];
  List<PodcastEpisode> get continueEpisodes => _continue;

  bool _refreshing = false;
  bool get refreshing => _refreshing;

  /// Whether the last refresh failed. The lists still show whatever was
  /// cached.
  bool _failed = false;
  bool get failed => _failed;

  bool _disposed = false;

  /// Paints the cached lists, then refreshes them from the server.
  Future<void> load() {
    final cachedSubs = _service.cachedSubscriptions();
    if (cachedSubs != null) _subscriptions = sortSubscriptions(cachedSubs);
    final cachedNext = _service.cachedNextEpisodes();
    if (cachedNext != null) _continue = selectContinueEpisodes(cachedNext);
    _notify();
    return refresh();
  }

  Future<void> refresh() async {
    if (_refreshing) return;
    _refreshing = true;
    _notify();
    // Apart, so a failure in one leaves the other's answer usable.
    final results = await Future.wait([
      _guard(() async {
        _subscriptions = sortSubscriptions(await _service.fetchSubscriptions());
      }),
      _guard(() async {
        _continue = selectContinueEpisodes(await _service.fetchNextEpisodes());
      }),
    ]);
    _failed = results.contains(false);
    _refreshing = false;
    _notify();
  }

  /// A podcast's settings changed on its page.
  void replace(PodcastSubscription subscription) {
    final subs = _subscriptions;
    if (subs == null) return;
    _subscriptions = [
      for (final s in subs) s.id == subscription.id ? subscription : s,
    ];
    _notify();
  }

  Future<bool> _guard(Future<void> Function() run) async {
    try {
      await run();
      return true;
    } catch (e) {
      // Offline, a server error, or an answer of an unexpected shape all
      // leave the cached lists showing.
      debugPrint('[PodcastsController] $e');
      return false;
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    unawaited(_listening.cancel());
    super.dispose();
  }
}
