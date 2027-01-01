import 'dart:async';

import 'package:jukebox/services/radio_service.dart';
import 'package:jukebox_core/models/radio.dart';
import 'package:jukebox_core/services/cache_store.dart';

RadioStation station(
  String uuid,
  String name, {
  bool favorited = false,
  int? id = 1,
  String? country = 'Netherlands',
  String? language = 'dutch',
}) => RadioStation(
  id: id,
  remoteUuid: uuid,
  name: name,
  country: country,
  language: language,
  favorited: favorited,
);

/// Radio Browser ids are UUIDs; these read as their station.
const jazzUuid = '00000000-0000-0000-0000-00000000000a';
const rockUuid = '00000000-0000-0000-0000-00000000000b';
const newsUuid = '00000000-0000-0000-0000-00000000000c';

List<RadioStation> savedStations() => [
  station(jazzUuid, 'Jazz FM', favorited: true),
  station(newsUuid, 'News Radio'),
  station(rockUuid, 'Rock Antenne', favorited: true),
];

/// A [Timer] the test fires by hand.
class FakeTimer implements Timer {
  FakeTimer(this.duration, this._fire);

  final Duration duration;
  final void Function() _fire;
  bool _active = true;

  @override
  bool get isActive => _active;

  @override
  int get tick => 0;

  @override
  void cancel() => _active = false;

  /// Runs the timer now, if it hasn't been cancelled.
  void fire() {
    if (!_active) return;
    _active = false;
    _fire();
  }
}

/// Hands out [FakeTimer]s and keeps them, in the order they were made.
class FakeClock {
  final timers = <FakeTimer>[];

  Timer create(Duration duration, void Function() fire) {
    final timer = FakeTimer(duration, fire);
    timers.add(timer);
    return timer;
  }

  List<FakeTimer> get active => [
    for (final t in timers)
      if (t.isActive) t,
  ];

  /// The one active timer that lasts [duration].
  FakeTimer pending(Duration duration) =>
      active.singleWhere((t) => t.duration == duration);
}

/// A [RadioService] answering from memory, recording what it was asked.
class FakeRadioService extends RadioService {
  FakeRadioService({
    List<RadioStation>? stations,
    this.results = const [],
    this.popular = const PopularStations(),
    this.tagged = const {},
    this.failing = false,
  }) : stations = stations ?? savedStations(),
       super(cache: CacheStore('fake_radio_cache.json'));

  List<RadioStation> stations;
  List<RadioStation> results;
  PopularStations popular;
  Map<String, List<RadioStation>> tagged;
  bool failing;
  bool failingPopular = false;
  final calls = <String>[];

  Future<T> _answer<T>(String call, T Function() value) async {
    calls.add(call);
    if (failing) throw Exception('offline');
    return value();
  }

  @override
  List<RadioStation>? cachedStations() => null;

  @override
  Future<List<RadioStation>> fetchStations() =>
      _answer('stations', () => sortStations(stations));

  @override
  Future<List<RadioStation>> search(String query) =>
      _answer('search:$query', () => results);

  @override
  Future<PopularStations> fetchPopular() => _answer('popular', () {
    if (failingPopular) throw Exception('radio-browser unreachable');
    return popular;
  });

  @override
  Future<List<RadioStation>> byTag(String tag) =>
      _answer('tag:$tag', () => tagged[tag] ?? const []);

  @override
  Future<RadioStation> add(RadioStation station) =>
      _answer('add:${station.remoteUuid}', () {
        final saved = station.copyWith(id: 99);
        stations = [...stations, saved];
        return saved;
      });

  @override
  Future<void> remove(RadioStation station) =>
      _answer('remove:${station.remoteUuid}', () {
        stations = [
          for (final s in stations)
            if (s.remoteUuid != station.remoteUuid) s,
        ];
      });

  @override
  Future<RadioStation> setFavorite(RadioStation station, bool favorited) =>
      _answer('favorite:${station.remoteUuid}:$favorited', () {
        return station.copyWith(favorited: favorited);
      });

  @override
  Future<String?> nowPlaying(String remoteUuid) =>
      _answer('now:$remoteUuid', () => null);
}
