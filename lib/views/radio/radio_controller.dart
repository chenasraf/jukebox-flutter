import 'package:flutter/foundation.dart';

import 'package:jukebox_core/models/radio.dart';
import 'package:jukebox_core/services/diagnostic_log.dart';

import 'package:jukebox/services/radio_service.dart';

/// The Radio section's stations: painted from the cache first, then read
/// afresh from the server; saved, removed and favourited through it.
///
/// One [instance] serves the Radio section and the player's Save buttons, so
/// a station saved in either place shows as saved in both.
class RadioController extends ChangeNotifier {
  RadioController({RadioService? service})
    : service = service ?? RadioService.instance;

  static final RadioController instance = RadioController();

  final RadioService service;

  List<RadioStation>? _stations;

  /// Every saved station, by name; null before anything has loaded.
  List<RadioStation>? get stations => _stations;

  /// The favourites among [stations], by name.
  List<RadioStation> get favorites => favoriteStations(_stations ?? const []);

  bool _refreshing = false;
  bool get refreshing => _refreshing;

  /// Whether the last refresh failed. Whatever was cached still shows.
  bool _failed = false;
  bool get failed => _failed;

  /// Stations with a request under way, which take no second one until it
  /// is answered.
  final Set<String> _busy = {};
  bool isBusy(String remoteUuid) => _busy.contains(remoteUuid);

  /// The saved station with [remoteUuid], with its star, or null when it
  /// isn't saved.
  RadioStation? savedCopy(String remoteUuid) =>
      (_stations ?? service.cachedStations())
          ?.where((s) => s.remoteUuid == remoteUuid)
          .firstOrNull;

  /// Whether the station is among the saved ones; before they have loaded,
  /// among the ones last kept on disk.
  bool isSaved(String remoteUuid) =>
      (_stations ?? service.cachedStations())?.any(
        (s) => s.remoteUuid == remoteUuid,
      ) ??
      false;

  bool _disposed = false;

  Future<void> load() {
    _stations = service.cachedStations();
    _notify();
    return refresh();
  }

  Future<void> refresh() async {
    if (_refreshing) return;
    _refreshing = true;
    _notify();
    try {
      _stations = await service.fetchStations();
      _failed = false;
    } catch (e) {
      DiagnosticLog.instance.warning('radio', 'Stations not read: $e');
      _failed = true;
    }
    _refreshing = false;
    _notify();
  }

  /// Saves a station found by a search or playing unsaved. Answers it as
  /// saved, or null when that failed.
  Future<RadioStation?> add(RadioStation station) => _while(station, () async {
    final saved = await service.add(station);
    _stations = sortStations([
      for (final s in _stations ?? service.cachedStations() ?? const [])
        if (s.remoteUuid != saved.remoteUuid) s,
      saved,
    ]);
    return saved;
  });

  /// Answers whether it was removed.
  Future<bool> remove(RadioStation station) async =>
      await _while(station, () async {
        await service.remove(station);
        _stations = [
          for (final s in _stations ?? const <RadioStation>[])
            if (s.remoteUuid != station.remoteUuid) s,
        ];
        return true;
      }) ??
      false;

  /// The star changes at once and changes back if the server says no, as on
  /// the web. Answers whether it stuck.
  Future<bool> setFavorite(RadioStation station, bool favorited) async {
    if (isBusy(station.remoteUuid)) return false;
    final before = _stations;
    _replace(station.remoteUuid, (s) => s.copyWith(favorited: favorited));
    final done = await _while(station, () async {
      await service.setFavorite(station, favorited);
      return true;
    });
    if (done == true) return true;
    _stations = before;
    _notify();
    return false;
  }

  void _replace(String remoteUuid, RadioStation Function(RadioStation) change) {
    final list = _stations;
    if (list == null) return;
    _stations = [
      for (final s in list) s.remoteUuid == remoteUuid ? change(s) : s,
    ];
    _notify();
  }

  Future<T?> _while<T>(RadioStation station, Future<T> Function() run) async {
    final uuid = station.remoteUuid;
    if (!_busy.add(uuid)) return null;
    _notify();
    try {
      return await run();
    } catch (e) {
      DiagnosticLog.instance.warning('radio', '${station.remoteUuid}: $e');
      return null;
    } finally {
      _busy.remove(uuid);
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
