import 'dart:async';

import 'package:jukebox_core/models/radio.dart';
import 'package:jukebox_core/services/api_client.dart';
import 'package:jukebox_core/services/diagnostic_log.dart';

import 'package:jukebox/player/playable.dart';
import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/playback_settings.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/sleep_timer.dart';
import 'package:jukebox/services/radio_service.dart';

/// Where a station streams from, with the headers that sign it in.
typedef StationStream = StreamSource Function(String remoteUuid);

StreamSource serverStationStream(String remoteUuid) {
  final api = ApiClient.instance;
  return (
    uri: api.buildUri('/radio/$remoteUuid/stream'),
    headers: api.authHeaders,
  );
}

/// Whether the server no longer knows the station: not saved, and not
/// listed by Radio Browser any more.
typedef StationGone = Future<bool> Function(String remoteUuid);

Future<bool> serverStationGone(String remoteUuid) async {
  try {
    await RadioService.instance.nowPlaying(remoteUuid);
    return false;
  } on ApiException catch (e) {
    return e.statusCode == 404;
  }
}

/// A station as the player has it: one endless stream, by the station's
/// Radio Browser id, its cover the station's picture.
class RadioPlayable extends Playable {
  RadioPlayable(this.station, {String? cover})
    : super(
        kind: PlayableKind.radio,
        id: station.remoteUuid,
        title: station.name,
        subtitle: station.byline.isEmpty ? null : station.byline,
        cover: cover ?? station.image,
        files: [PlayableFile(ref: station.remoteUuid)],
      );

  final RadioStation station;

  static String keyOf(String remoteUuid) =>
      Playable.keyOf(PlayableKind.radio, remoteUuid);

  // The picture is kept once, as the item's cover, rather than again with
  // the station: it is a whole image written out as text.
  @override
  Map<String, dynamic> toJson() => {
    ...super.toJson(),
    'station': {...station.toJson()}..remove('favicon'),
  };
}

/// The station [item] is, if it is one.
RadioStation? stationOf(Playable? item) =>
    item is RadioPlayable ? item.station : null;

/// How the player plays radio: live, from the server's relay of the
/// station's stream. Nothing to seek, skip or speed up, nothing to resume
/// and nothing reported; each play joins the broadcast where it is.
class RadioKind extends PlayableKindSupport {
  RadioKind({
    StationStream stream = serverStationStream,
    StationGone gone = serverStationGone,
  }) : _stream = stream,
       _gone = gone;

  final StationStream _stream;
  final StationGone _gone;

  @override
  PlayableKind get kind => PlayableKind.radio;

  @override
  StreamSource locate(Playable item, int file) => _stream(item.files[file].ref);

  @override
  SkipIntervals? skips(SkipSettings settings) => null;

  @override
  bool get adjustableSpeed => false;

  @override
  bool get live => true;

  @override
  Future<bool> gone(Playable item) => _gone(item.files.first.ref);

  @override
  Playable? decode(Map<String, dynamic> json) {
    final saved = json['station'];
    if (saved is! Map<String, dynamic>) return null;
    final station = RadioStation.fromJson(saved);
    if (station.remoteUuid.isEmpty) return null;
    return RadioPlayable(station, cover: json['cover'] as String?);
  }
}

/// The player's calls for stations, so radio views hand it stations as they
/// have them.
extension PlayerStations on PlayerController {
  RadioStation? get currentStation => stationOf(current);

  bool isCurrentStation(String remoteUuid) =>
      current?.key == RadioPlayable.keyOf(remoteUuid);
}

/// How often the song a station is playing is asked for: stations change
/// songs every few minutes, and the server keeps each answer briefly too.
const kNowPlayingInterval = Duration(seconds: 20);

/// Keeps the player told what song the station playing is on, asking the
/// server every [interval] while a station plays and not otherwise.
///
/// It goes on asking with the app in the background while the station
/// plays, since the lock screen shows the song too.
class RadioNowPlaying {
  RadioNowPlaying({
    required this.player,
    required this.fetch,
    this.interval = kNowPlayingInterval,
    TimerFactory? createTimer,
  }) : _createTimer = createTimer ?? Timer.new {
    player.addListener(_sync);
    _sync();
  }

  final PlayerController player;
  final Future<String?> Function(String remoteUuid) fetch;
  final Duration interval;
  final TimerFactory _createTimer;

  /// The station being asked about, while one plays.
  String? _polling;
  Timer? _timer;

  /// Bumped by each change of station, so an answer about one that is no
  /// longer playing is dropped.
  int _round = 0;

  void _sync() {
    final current = player.current;
    // Reopening a dropped stream counts as still playing.
    final playing = player.isPlaying || player.isLoading;
    final uuid = playing ? stationOf(current)?.remoteUuid : null;
    if (uuid == _polling) return;
    _timer?.cancel();
    _timer = null;
    _polling = uuid;
    _round++;
    if (uuid != null) {
      unawaited(_ask(uuid, _round));
    } else if (current != null && player.liveTitle != null) {
      // A paused station's song soon goes stale.
      player.setLiveTitle(current, null);
    }
  }

  Future<void> _ask(String uuid, int round) async {
    final item = player.current;
    String? title;
    try {
      title = await fetch(uuid);
    } catch (e) {
      // Not knowing the song isn't worth an error; the station plays on.
      DiagnosticLog.instance.info('radio', 'Song not read: $e');
      title = null;
    }
    if (round != _round || item == null) return;
    player.setLiveTitle(item, title);
    _timer = _createTimer(interval, () => unawaited(_ask(uuid, round)));
  }

  void dispose() {
    player.removeListener(_sync);
    _timer?.cancel();
    _round++;
  }
}
