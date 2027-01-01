import 'dart:async';
import 'dart:io';

import 'package:jukebox/downloads/stream_links.dart';
import 'package:jukebox/player/playable.dart';
import 'package:jukebox/player/playback_settings.dart';
import 'package:jukebox/player/player_event.dart';
import 'package:jukebox/player/shared_playlist_item.dart';

/// Where a file streams from, with the headers that sign it in.
typedef StreamSource = ({Uri uri, Map<String, String> headers});

/// Where file [file] of [item] streams from on this device.
typedef StreamLocator = StreamSource Function(Playable item, int file);

/// Where [item] starts when it is opened afresh, given the position the
/// player kept for it.
typedef StartAt = Future<Duration> Function(Playable item, Duration saved);

/// Plays a file from its download when this device has one, which needs no
/// connection and no sign-in, and from [fallback] otherwise.
StreamLocator preferDownloaded(
  File? Function(Playable item, int file) localFile, {
  required StreamLocator fallback,
}) => (item, file) {
  final kept = localFile(item, file);
  if (kept != null) return (uri: kept.uri, headers: const <String, String>{});
  return fallback(item, file);
};

/// Tells something elsewhere what the listener did with items of one kind.
abstract class PlaybackReporter {
  void onEvent(PlayerEvent event);

  /// The process is ending: whatever is still playing is noted as stopped.
  void onAppExit();
}

/// The speed each item of a kind plays at, kept apart from the player's own,
/// which every item without one of its own plays at.
abstract class SpeedMemory {
  double? speedOf(Playable item);
  void remember(Playable item, double speed);
}

/// What the player needs to know about one kind of [Playable] that it can't
/// read off the item: where its files stream from, how a receiver gets a
/// link to them, how far its skip buttons jump, where it starts, whether it
/// can be downloaded, and who hears about the listening.
abstract class PlayableKindSupport {
  PlayableKind get kind;

  StreamSource locate(Playable item, int file);

  /// A link to file [file] that plays with no sign-in, for a Cast receiver or
  /// the platform's downloader.
  Future<SignedLink> sign(Playable item, int file) =>
      signStreamLink(kind.name, item.files[file].ref);

  /// How far the skip buttons jump, or null for a kind that has none.
  SkipIntervals? skips(SkipSettings settings) => SkipIntervals.defaults;

  /// Whether its items play at a speed the listener picks, rather than as
  /// recorded.
  bool get adjustableSpeed => true;

  /// Whether one item of this kind plays straight into the next of it with
  /// no gap, the next opened ahead while the first still plays.
  bool get gapless => false;

  /// Whether its items are live broadcasts: no length, no position to move
  /// to, and joined wherever the broadcast is each time they play.
  bool get live => false;

  /// Asked when a live item's stream first drops: whether the broadcast is
  /// gone for good, so the player gives up on it rather than opening it
  /// again and again.
  Future<bool> gone(Playable item) async => false;

  /// Asked where an item opened afresh starts. Without it, it starts where
  /// the player kept it.
  StartAt? get startAt => null;

  bool downloadable(Playable item) => false;

  PlaybackReporter? get reporter => null;

  /// Where items of this kind keep a speed of their own, or null when they
  /// all play at the player's.
  SpeedMemory? get speeds => null;

  /// Reads back an item of this kind as [Playable.toJson] saved it.
  Playable? decode(Map<String, dynamic> json) => Playable.fromJson(json);
}

/// Every kind the player knows, by kind.
class PlayableKinds {
  PlayableKinds([
    Iterable<PlayableKindSupport> kinds = const [],
    this.sharedStream = serverSharedStream,
  ]) {
    kinds.forEach(register);
  }

  final Map<PlayableKind, PlayableKindSupport> _kinds = {};

  /// Where a [SharedPlaylistItem] streams from, whatever its kind.
  final SharedStream sharedStream;

  /// Adds [support], in place of any already given for its kind.
  void register(PlayableKindSupport support) => _kinds[support.kind] = support;

  PlayableKindSupport? operator [](PlayableKind kind) => _kinds[kind];

  Iterable<PlayableKindSupport> get all => _kinds.values;

  PlayableKindSupport of(Playable item) {
    final support = _kinds[item.kind];
    if (support == null) {
      throw StateError('No player support for ${item.kind.name}');
    }
    return support;
  }

  StreamSource locate(Playable item, int file) => item is SharedPlaylistItem
      ? sharedStream(item.streamPath)
      : of(item).locate(item, file);

  Future<SignedLink> sign(Playable item, int file) => item is SharedPlaylistItem
      ? Future.error(UnsupportedError('${item.key} has no link of its own'))
      : of(item).sign(item, file);

  /// The skip intervals for [item], or the podcast ones with nothing playing;
  /// null for a kind without skips.
  SkipIntervals? skips(Playable? item, SkipSettings settings) {
    final support = _kinds[item?.kind ?? PlayableKind.podcast];
    return support == null ? SkipIntervals.defaults : support.skips(settings);
  }

  bool adjustableSpeed(Playable? item) =>
      item == null || (_kinds[item.kind]?.adjustableSpeed ?? true);

  bool live(Playable? item) =>
      item != null && (_kinds[item.kind]?.live ?? false);

  /// Whether [item] can play straight on from the item before it with no
  /// gap: one whole file of a gapless kind.
  bool gapless(Playable item) =>
      (_kinds[item.kind]?.gapless ?? false) &&
      item.files.length == 1 &&
      !item.files.single.clipped;

  bool downloadable(Playable item) =>
      item is! SharedPlaylistItem &&
      (_kinds[item.kind]?.downloadable(item) ?? false);

  /// Reads back a saved item. One with no kind was saved when the queue held
  /// episodes only, and is read as one.
  Playable? decode(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    if (SharedPlaylistItem.isSaved(json)) {
      return SharedPlaylistItem.fromJson(json);
    }
    final kind = json.containsKey('kind')
        ? PlayableKind.fromName(json['kind'])
        : PlayableKind.podcast;
    if (kind == null) return null;
    final support = _kinds[kind];
    if (support != null) return support.decode(json);
    return Playable.fromJson(json);
  }
}

/// Hands each of the player's events to the reporter of its item's kind.
class PlaybackReporting {
  PlaybackReporting({
    required Stream<PlayerEvent> events,
    required this.kinds,
  }) {
    _subscription = events.listen(_route);
  }

  final PlayableKinds kinds;
  late final StreamSubscription<PlayerEvent> _subscription;

  void _route(PlayerEvent event) =>
      kinds[event.item.kind]?.reporter?.onEvent(event);

  void onAppExit() {
    for (final support in kinds.all) {
      support.reporter?.onAppExit();
    }
  }

  void dispose() => unawaited(_subscription.cancel());
}
