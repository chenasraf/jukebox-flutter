import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:jukebox_core/models/podcast.dart';

import 'package:jukebox/services/podcast_service.dart';

/// One podcast's page: its episodes, and the order and played filter it is
/// shown with. Both settings live on the server, shared with the web app.
class PodcastController extends ChangeNotifier {
  final PodcastService _service;
  PodcastService get service => _service;

  PodcastController(this._subscription, {PodcastService? service})
    : _service = service ?? PodcastService.instance {
    _listening = _service.listeningChanges.listen(_onListening);
  }

  late final StreamSubscription<ListeningChange> _listening;

  void _onListening(ListeningChange change) {
    if (change.subscriptionId != _subscription.id) return;
    if (change.onServer) {
      unawaited(refresh());
      return;
    }
    final cached = _service.cachedEpisodes(_subscription.id);
    if (cached == null) return;
    _episodes = cached;
    _notify();
  }

  PodcastSubscription _subscription;
  PodcastSubscription get subscription => _subscription;

  List<PodcastEpisode>? _episodes;

  /// Every episode, or null before any have loaded.
  List<PodcastEpisode>? get allEpisodes => _episodes;

  /// The episodes as the page lists them: in the podcast's order, and without
  /// the played ones when it hides them.
  List<PodcastEpisode>? get episodes {
    final all = _episodes;
    if (all == null) return null;
    final shown = _subscription.hidePlayed ? all.where((e) => !e.played) : all;
    return orderEpisodes(shown, _subscription.episodeOrder);
  }

  bool _refreshing = false;
  bool get refreshing => _refreshing;

  bool _failed = false;
  bool get failed => _failed;

  bool _disposed = false;

  Future<void> load() {
    _episodes = _service.cachedEpisodes(_subscription.id);
    _notify();
    return refresh();
  }

  Future<void> refresh() async {
    if (_refreshing) return;
    _refreshing = true;
    _notify();
    try {
      _episodes = await _service.fetchEpisodes(_subscription.id);
      _failed = false;
    } catch (e) {
      debugPrint('[PodcastController] $e');
      _failed = true;
    }
    _refreshing = false;
    _notify();
  }

  /// Shows the change at once and saves it; a save that fails puts the
  /// setting back and answers false.
  Future<bool> setEpisodeOrder(EpisodeOrder order) =>
      _change(_subscription.copyWith(episodeOrder: order), episodeOrder: order);

  Future<bool> setHidePlayed(bool hide) =>
      _change(_subscription.copyWith(hidePlayed: hide), hidePlayed: hide);

  Future<bool> _change(
    PodcastSubscription next, {
    EpisodeOrder? episodeOrder,
    bool? hidePlayed,
  }) async {
    final previous = _subscription;
    _subscription = next;
    _notify();
    try {
      final saved = await _service.updateSettings(
        previous.id,
        episodeOrder: episodeOrder,
        hidePlayed: hidePlayed,
      );
      // Only the setting this call changed: another change made meanwhile is
      // still on its way and owns its own field.
      _subscription = _subscription.copyWith(
        episodeOrder: episodeOrder == null ? null : saved.episodeOrder,
        hidePlayed: hidePlayed == null ? null : saved.hidePlayed,
      );
      _notify();
      return true;
    } catch (e) {
      debugPrint('[PodcastController] $e');
      _subscription = _subscription.copyWith(
        episodeOrder: episodeOrder == null ? null : previous.episodeOrder,
        hidePlayed: hidePlayed == null ? null : previous.hidePlayed,
      );
      _notify();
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
