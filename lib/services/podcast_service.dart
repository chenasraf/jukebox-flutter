import 'dart:async';

import 'package:jukebox_core/models/podcast.dart';
import 'package:jukebox_core/services/api_client.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/services/cache_store.dart';
import 'package:jukebox_core/sync/sync_executor.dart';
import 'package:jukebox_core/sync/sync_ids.dart';
import 'package:jukebox_core/sync/sync_manager.dart';
import 'package:jukebox_core/sync/sync_op.dart';

/// What the sync queue files episodes marked played or not under: by the
/// episode's id, with its podcast as the parent.
const podcastPlayedEntity = SyncEntity('podcastPlayed');

/// Reads the user's podcasts from the server and keeps the last answer on
/// disk, so the Podcasts section opens at once and offline. Played marks
/// change here at once and reach the server through the sync queue, in the
/// order they were made.
///
/// Cache entries are keyed by account: a later account switcher finds each
/// account's lists apart rather than one account's lists under another.
class PodcastService {
  PodcastService({ApiClient? api, CacheStore? cache, DateTime Function()? now})
    : _api = api ?? ApiClient.instance,
      cache = cache ?? CacheStore('podcasts_cache.json'),
      _now = now ?? DateTime.now;

  static final PodcastService instance = PodcastService();

  final ApiClient _api;
  final CacheStore cache;
  final DateTime Function() _now;

  SyncManager get _sync => SyncManager.instance;

  StreamSubscription<SyncOpApplied>? _applied;
  StreamSubscription<SyncOpSkipped>? _skipped;

  String? get _account {
    final creds = AuthService.instance.credentials;
    if (creds == null) return null;
    return '${creds.loginName}@${creds.serverUrl}';
  }

  String _key(String kind) => '$kind:${_account ?? ''}';

  String _episodesKey(int subscriptionId) =>
      '${_key('episodes')}:$subscriptionId';

  List<PodcastSubscription>? cachedSubscriptions() =>
      cache.getList(_key('subscriptions'), PodcastSubscription.fromJson);

  List<PodcastEpisode>? cachedNextEpisodes() =>
      cache.getList(_key('next'), PodcastEpisode.fromJson);

  List<PodcastEpisode>? cachedEpisodes(int subscriptionId) =>
      cache.getList(_episodesKey(subscriptionId), PodcastEpisode.fromJson);

  /// Told of every list of episodes read from the server, and of episodes
  /// marked played or not here, so copies kept elsewhere — downloads — stay
  /// as fresh as the lists.
  void Function(List<PodcastEpisode> episodes)? onEpisodesFetched;

  final _listening = StreamController<ListeningChange>.broadcast();

  /// An episode's listening changed: on this device as it plays, or on the
  /// server once a pause or a finish has reached it.
  Stream<ListeningChange> get listeningChanges => _listening.stream;

  /// [episode] as the cached lists have it, for a copy kept elsewhere — a
  /// saved queue — that lacks fields the lists carry, such as its guid.
  PodcastEpisode? cachedEpisode(PodcastEpisode episode) {
    final sub = episode.subscriptionId;
    for (final list in [
      if (sub != null) cachedEpisodes(sub),
      cachedNextEpisodes(),
    ]) {
      for (final e in list ?? const <PodcastEpisode>[]) {
        if (e.id == episode.id) return e;
      }
    }
    return null;
  }

  /// Writes listening this device did into the cached lists, so they show it
  /// before the server is asked again, and offline.
  ///
  /// An episode started and not finished also takes its podcast's place in
  /// the continue list, which is the server's own first pick for it.
  void recordListening(
    PodcastEpisode episode, {
    required int position,
    required bool played,
    required int at,
  }) {
    PodcastEpisode update(PodcastEpisode e) =>
        e.copyWith(position: position, played: played, lastPlayedAt: at);
    final sub = episode.subscriptionId;
    if (sub != null) {
      final list = cachedEpisodes(sub);
      if (list != null) {
        cache.setList(_episodesKey(sub), [
          for (final e in list) e.id == episode.id ? update(e) : e,
        ], (e) => e.toJson());
      }
    }
    final next = cachedNextEpisodes();
    if (next != null) {
      final inProgress = !played && position > 0;
      final listed = next.any((e) => e.id == episode.id);
      final updated = [
        for (final e in next)
          if (e.id == episode.id)
            update(e)
          else if (inProgress &&
              !listed &&
              sub != null &&
              e.subscriptionId == sub)
            update(episode)
          else
            e,
      ];
      cache.setList(_key('next'), updated, (e) => e.toJson());
    }
    _listening.add(ListeningChange(episode.id, sub, onServer: false));
  }

  /// The server has taken [episodeId]'s latest listening.
  void listeningReachedServer(int episodeId, {int? subscriptionId}) =>
      _listening.add(
        ListeningChange(episodeId, subscriptionId, onServer: true),
      );

  Future<List<PodcastSubscription>> fetchSubscriptions() async {
    final subs = await _api
        .get<Map<String, dynamic>, List<PodcastSubscription>>(
          '/podcasts/subscriptions',
          fromJson: (data) => [
            for (final s in (data['subscriptions'] as List?) ?? const [])
              PodcastSubscription.fromJson(s as Map<String, dynamic>),
          ],
        );
    cache.setList(_key('subscriptions'), subs, (s) => s.toJson());
    return subs;
  }

  /// Each podcast's next episode, as the server picks it in that podcast's
  /// order: the one in progress when there is one.
  Future<List<PodcastEpisode>> fetchNextEpisodes() async {
    final fetched = await _api.get<Map<String, dynamic>, List<PodcastEpisode>>(
      '/podcasts/next',
      fromJson: _episodes,
    );
    final episodes = _withQueuedMarks(fetched);
    cache.setList(_key('next'), episodes, (e) => e.toJson());
    onEpisodesFetched?.call(episodes);
    return episodes;
  }

  Future<List<PodcastEpisode>> fetchEpisodes(int subscriptionId) async {
    final fetched = await _api.get<Map<String, dynamic>, List<PodcastEpisode>>(
      '/podcasts/subscriptions/$subscriptionId/episodes',
      fromJson: _episodes,
    );
    final episodes = _withQueuedMarks(fetched, subscriptionId: subscriptionId);
    cache.setList(_episodesKey(subscriptionId), episodes, (e) => e.toJson());
    onEpisodesFetched?.call(episodes);
    return episodes;
  }

  /// Saves a podcast's settings on the server, where the web app reads them
  /// too, and answers the podcast as it is now.
  Future<PodcastSubscription> updateSettings(
    int subscriptionId, {
    EpisodeOrder? episodeOrder,
    bool? hidePlayed,
  }) async {
    final updated = await _api.put<Map<String, dynamic>, PodcastSubscription>(
      '/podcasts/subscriptions/$subscriptionId',
      body: {'episodeOrder': ?episodeOrder?.id, 'hidePlayed': ?hidePlayed},
      fromJson: PodcastSubscription.fromJson,
    );
    final subs = cachedSubscriptions();
    if (subs != null) {
      cache.setList(_key('subscriptions'), [
        for (final s in subs) s.id == updated.id ? updated : s,
      ], (s) => s.toJson());
    }
    return updated;
  }

  // -- Played marks --

  /// Marks [episode] played or not, and with [upToHere] every episode of its
  /// podcast published before it too, as the web offers it. Shown at once in
  /// the cached lists; the server gets each mark in the order they were made.
  void markPlayed(
    PodcastEpisode episode, {
    required bool played,
    bool upToHere = false,
  }) {
    final mark = PlayedMark(
      episodeId: episode.id,
      subscriptionId: episode.subscriptionId,
      pubDate: episode.pubDate,
      played: played,
      upToHere: upToHere && played,
      at: _now().millisecondsSinceEpoch ~/ 1000,
    );
    final marked = _storeMark(mark);
    // The episode itself, for a download whose podcast's list was never read
    // on this device.
    if (!marked.any((e) => e.id == episode.id) && !mark.settled(episode)) {
      marked.add(mark.apply(episode));
    }
    if (marked.isNotEmpty) onEpisodesFetched?.call(marked);
    _sync.enqueue(
      SyncOp(
        uuid: SyncIds.newOpUuid(),
        entity: podcastPlayedEntity,
        op: SyncOpKind.event,
        entityId: episode.id,
        parentId: episode.subscriptionId,
        body: mark.toJson(),
        createdAt: _now().millisecondsSinceEpoch,
      ),
    );
    _listening.add(
      ListeningChange(episode.id, episode.subscriptionId, onServer: false),
    );
  }

  /// Writes [mark] into the cached lists, answering the episodes it changed.
  List<PodcastEpisode> _storeMark(PlayedMark mark) {
    final marked = <int, PodcastEpisode>{};
    List<PodcastEpisode> apply(List<PodcastEpisode> list, {int? sub}) => [
      for (final e in list)
        if (mark.covers(e, subscriptionId: sub) && !mark.settled(e))
          marked[e.id] = mark.apply(e)
        else
          e,
    ];
    final sub = mark.subscriptionId;
    final list = sub == null ? null : cachedEpisodes(sub);
    if (list != null) {
      cache.setList(
        _episodesKey(sub!),
        apply(list, sub: sub),
        (e) => e.toJson(),
      );
    }
    final next = cachedNextEpisodes();
    if (next != null) {
      cache.setList(_key('next'), apply(next), (e) => e.toJson());
    }
    return marked.values.toList();
  }

  /// [episodes] with the played marks still waiting in the queue laid over
  /// them; [subscriptionId] is the podcast they all belong to, when they do.
  List<PodcastEpisode> _withQueuedMarks(
    List<PodcastEpisode> episodes, {
    int? subscriptionId,
  }) {
    var list = episodes;
    for (final op in _sync.queued(podcastPlayedEntity)) {
      final mark = PlayedMark.fromOp(op);
      if (mark == null) continue;
      list = [
        for (final e in list)
          mark.covers(e, subscriptionId: subscriptionId) && !mark.settled(e)
              ? mark.apply(e)
              : e,
      ];
    }
    return list;
  }

  // -- Sync --

  /// Lets the sync queue deliver played marks, and follows what the server
  /// makes of them. Registered before the queue first flushes, or a mark
  /// queued by an earlier run would find no handler and be dropped.
  void registerSync() {
    _sync.registerHandler(podcastPlayedEntity, _sendPlayed);
    _applied ??= _sync.onApplied.listen(_onApplied);
    _skipped ??= _sync.onSkipped.listen(_onSkipped);
  }

  Future<SyncResult> _sendPlayed(SyncOp op) async {
    final id = op.entityId;
    if (id == null) throw UnsupportedSyncOpException(op);
    final changed = await _api.post<Map<String, dynamic>, List<int>>(
      '/podcasts/episodes/$id/played',
      body: {
        'played': op.body['played'] == true,
        'upToHere': op.body['upToHere'] == true,
      },
      fromJson: (data) => [
        for (final c in (data['changed'] as List?) ?? const [])
          if (c is num) c.toInt(),
      ],
    );
    return SyncResult(changed);
  }

  void _onApplied(SyncOpApplied applied) {
    final op = applied.op;
    if (op.entity != podcastPlayedEntity) return;
    final mark = PlayedMark.fromOp(op);
    final changed = applied.entity;
    // The server's own list of what it marked reaches episodes the cached
    // lists left out when the mark was made, such as older ones of a long
    // podcast.
    if (mark != null && changed is List<int>) {
      final marked = _storeMark(mark.only(changed.toSet()));
      if (marked.isNotEmpty) onEpisodesFetched?.call(marked);
    }
    // The lists are read again once the last waiting mark is in, which is
    // also when each podcast's next episode takes the place of one played.
    if (_sync.hasQueued(podcastPlayedEntity)) return;
    _listening.add(
      ListeningChange(op.entityId ?? 0, op.parentId, onServer: true),
    );
  }

  /// The server refused a mark: the lists are read again for what it has.
  void _onSkipped(SyncOpSkipped skipped) {
    final op = skipped.op;
    if (op.entity != podcastPlayedEntity || !_sync.isOnline) return;
    _listening.add(
      ListeningChange(op.entityId ?? 0, op.parentId, onServer: true),
    );
  }

  /// An episode's full show notes, as the feed has them (HTML), or null when
  /// it has none.
  Future<String?> fetchShowNotes(int episodeId) =>
      _api.get<Map<String, dynamic>, String?>(
        '/podcasts/episodes/$episodeId/details',
        fromJson: (data) => data['notes'] as String?,
      );

  static List<PodcastEpisode> _episodes(Map<String, dynamic> data) => [
    for (final e in (data['episodes'] as List?) ?? const [])
      PodcastEpisode.fromJson(e as Map<String, dynamic>),
  ];
}

/// An episode whose listening changed, and whether the server has it yet.
class ListeningChange {
  final int episodeId;
  final int? subscriptionId;

  /// True once the server has it, so lists drawn from the server are worth
  /// reading again; false while only the cached lists do.
  final bool onServer;

  const ListeningChange(
    this.episodeId,
    this.subscriptionId, {
    required this.onServer,
  });
}

/// An episode marked played or not, as the server applies it: with
/// [upToHere], every episode of the podcast published at or before it too.
/// Episodes already in the state asked for are left as they are.
class PlayedMark {
  final int episodeId;
  final int? subscriptionId;
  final DateTime? pubDate;
  final bool played;
  final bool upToHere;

  /// When the mark was made, in unix seconds.
  final int at;

  /// The episodes the server reported changing, in place of working them out
  /// from [upToHere].
  final Set<int>? ids;

  const PlayedMark({
    required this.episodeId,
    required this.subscriptionId,
    required this.pubDate,
    required this.played,
    required this.upToHere,
    required this.at,
    this.ids,
  });

  static PlayedMark? fromOp(SyncOp op) {
    final id = op.entityId;
    if (id == null) return null;
    final at = op.body['at'];
    return PlayedMark(
      episodeId: id,
      subscriptionId: op.parentId,
      pubDate: DateTime.tryParse(op.body['pubDate'] as String? ?? ''),
      played: op.body['played'] == true,
      upToHere: op.body['upToHere'] == true,
      at: at is num ? at.toInt() : op.createdAt ~/ 1000,
    );
  }

  Map<String, dynamic> toJson() => {
    'played': played,
    'upToHere': upToHere,
    'pubDate': ?pubDate?.toIso8601String(),
    'at': at,
  };

  /// This mark over exactly [ids].
  PlayedMark only(Set<int> ids) => PlayedMark(
    episodeId: episodeId,
    subscriptionId: subscriptionId,
    pubDate: pubDate,
    played: played,
    upToHere: upToHere,
    at: at,
    ids: ids,
  );

  /// Whether [episode] falls under this mark. [subscriptionId] is the podcast
  /// of a list whose episodes don't name theirs.
  bool covers(PodcastEpisode episode, {int? subscriptionId}) {
    final only = ids;
    if (only != null) return only.contains(episode.id);
    if (episode.id == episodeId) return true;
    final until = pubDate;
    final published = episode.pubDate;
    if (!upToHere || until == null || published == null) return false;
    final sub = episode.subscriptionId ?? subscriptionId;
    return sub != null &&
        sub == this.subscriptionId &&
        !published.isAfter(until);
  }

  /// Whether [episode] is already as this mark would leave it.
  bool settled(PodcastEpisode episode) =>
      played ? episode.played : !episode.played && (episode.position ?? 0) == 0;

  /// [episode] marked. One marked unplayed starts again from the beginning.
  PodcastEpisode apply(PodcastEpisode episode) => episode.copyWith(
    played: played,
    position: played ? (episode.duration ?? episode.position) : 0,
    lastPlayedAt: at,
  );
}

/// [url] pointed at the signed-in server's address. The server builds cover
/// URLs from the address it was reached at, which behind a proxy or from
/// another network need not be the one this device signed in with.
String? coverUrlOnServer(String? url) {
  if (url == null || url.isEmpty) return null;
  final server = AuthService.instance.credentials?.serverUrl;
  if (server == null) return url;
  final at = url.indexOf('/ocs/v2.php/');
  if (at < 0) return url;
  final base = server.endsWith('/')
      ? server.substring(0, server.length - 1)
      : server;
  return '$base${url.substring(at)}';
}
