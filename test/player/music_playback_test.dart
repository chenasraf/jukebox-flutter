import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';

import 'package:jukebox/player/playable.dart';
import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox/player/podcast_kind.dart';
import 'package:jukebox/player/track_kind.dart';
import 'package:jukebox_core/models/music.dart';
import 'package:jukebox_core/models/podcast.dart';

import '../helpers/fake_audio_engine.dart';

TrackPlayable tr(int id) =>
    TrackPlayable(MusicTrack(id: id, title: 'Track $id', duration: 180));

List<TrackPlayable> tracks(int count) => [
  for (var i = 1; i <= count; i++) tr(i),
];

EpisodePlayable ep(int id) => EpisodePlayable(
  PodcastEpisode(id: id, title: 'Episode $id', duration: 600),
);

/// The ids of [items], in order.
List<String> ids(List<Playable> items) => [for (final e in items) e.id];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late FakeAudioEngine engine;
  late MemoryCacheStore cache;
  late PlayerController player;
  final events = <PlayerEvent>[];

  PlayerController build({int seed = 7}) => PlayerController(
    engine: engine,
    cache: cache,
    kinds: PlayableKinds([
      PodcastKind(
        stream: (e) =>
            (uri: Uri.parse('https://cloud.example/e/${e.id}'), headers: {}),
      ),
      TrackKind(
        stream: (id) => (
          uri: Uri.parse('https://cloud.example/t/$id'),
          headers: const {'Authorization': 'Basic abc'},
        ),
      ),
    ]),
    random: math.Random(seed),
    sleepFade: Duration.zero,
  );

  setUp(() {
    engine = FakeAudioEngine();
    cache = MemoryCacheStore();
    events.clear();
    player = build();
    player.events.listen(events.add);
  });

  tearDown(() => player.dispose());

  /// The id of the track lined up on the engine, or null for none.
  String? linedUpId() => engine.linedUp?.single.uri.pathSegments.last;

  group('playing tracks', () {
    test('plays the list in order from the one tapped', () async {
      await player.playAll(tracks(4), index: 2);
      expect(ids(player.queue), ['1', '2', '3', '4']);
      expect(player.currentIndex, 2);
      expect(engine.loads.single.uri.toString(), 'https://cloud.example/t/3');
      expect(engine.loads.single.headers['Authorization'], 'Basic abc');
      expect(player.isPlaying, isTrue);
    });

    test('a track has no skips and plays as recorded', () async {
      await player.playAll(tracks(2));
      expect(player.skipIntervals, isNull);
      expect(player.speedAdjustable, isFalse);
      await player.setSpeed(2);
      expect(player.speed, 1);
      expect(engine.speeds.last, 1);
    });

    test('play next and add to queue keep a whole list in order', () async {
      await player.playAll(tracks(2));
      player.playAllNext([tr(10), tr(11)]);
      expect(ids(player.queue), ['1', '10', '11', '2']);
      expect(player.addAllToQueue([tr(20), tr(2), tr(21)]), 2);
      expect(ids(player.queue), ['1', '10', '11', '2', '20', '21']);
      expect(player.addAllToQueue([tr(20)]), 0, reason: 'already queued');
    });

    test('queued into an empty player, the first is ready to play', () async {
      player.playAllNext([tr(1), tr(2), tr(3)]);
      expect(ids(player.queue), ['1', '2', '3']);
      expect(player.currentIndex, 0);
      expect(engine.loads, isEmpty);
    });
  });

  group('gapless', () {
    test('the next track is lined up while one plays', () async {
      await player.playAll(tracks(3));
      expect(linedUpId(), '2');
      expect(engine.linedUp!.single.headers['Authorization'], 'Basic abc');
    });

    test('playing into it moves on without opening anything', () async {
      await player.playAll(tracks(3));
      await pumpEventQueue();
      events.clear();
      engine.advance(length: const Duration(minutes: 3));

      expect(player.current?.id, '2');
      expect(player.isPlaying, isTrue);
      expect(engine.loads, hasLength(1), reason: 'no new load, no gap');
      expect(player.position.value, Duration.zero);
      expect(player.duration, const Duration(minutes: 3));
      await pumpEventQueue();
      expect(
        [for (final e in events) (e.kind, e.item.id)],
        [(PlayerEventKind.completed, '1'), (PlayerEventKind.started, '2')],
      );
      expect(linedUpId(), '3', reason: 'the one after is lined up next');
    });

    test('positions follow the new track once it plays', () async {
      await player.playAll(tracks(2));
      engine.advance();
      engine.emitPosition(const Duration(seconds: 42));
      expect(player.position.value, const Duration(seconds: 42));
    });

    test('nothing is lined up after the last track', () async {
      await player.playAll(tracks(2), index: 1);
      expect(engine.linedUp, isNull);
      engine.finish();
      await pumpEventQueue();
      expect(player.isPlaying, isFalse);
      expect(player.current?.id, '2');
    });

    test('what is lined up follows changes to the queue', () async {
      await player.playAll(tracks(3));
      player.playNext(tr(9));
      expect(linedUpId(), '9');
      await player.removeAt(1);
      expect(linedUpId(), '2');
    });

    test('episodes, and a track before an episode, open as before', () async {
      await player.playAll([ep(1), ep(2)]);
      expect(engine.lineUps, isEmpty);
      await player.playAll([tr(1), ep(2)]);
      expect(engine.linedUp, isNull);
      engine.finish();
      await pumpEventQueue();
      expect(player.current?.id, '2');
      expect(engine.loads.last.uri.toString(), 'https://cloud.example/e/2');
    });

    test('stopping at the end of the track takes back the next', () async {
      await player.playAll(tracks(3));
      expect(linedUpId(), '2');
      player.sleepAtEndOfEpisode();
      expect(engine.linedUp, isNull);
      player.cancelSleepTimer();
      expect(linedUpId(), '2');
    });
  });

  group('shuffle', () {
    test('plays every item once a round, never reordering the queue', () async {
      player.setShuffle(true);
      await player.playAll(tracks(6));
      final played = [player.current!.id];
      for (var i = 0; i < 5; i++) {
        final upcoming = player.upcoming!;
        expect(played, isNot(contains(upcoming.id)));
        expect(linedUpId(), upcoming.id, reason: 'picked ahead and lined up');
        engine.advance();
        played.add(player.current!.id);
      }
      expect(played.toSet(), hasLength(6));
      expect(ids(player.queue), ['1', '2', '3', '4', '5', '6']);
      expect(player.hasNext, isFalse);
      expect(engine.linedUp, isNull);
    });

    test('Shuffle starts from a random item with shuffle on', () async {
      await player.playShuffled(tracks(6));
      expect(player.shuffle, isTrue);
      expect(ids(player.queue), ['1', '2', '3', '4', '5', '6']);
      expect(player.upcoming, isNotNull);
      expect(player.upcoming!.id, isNot(player.current!.id));
    });

    test('previous retraces the order things played in', () async {
      await player.playShuffled(tracks(6));
      final order = [player.current!.id];
      for (var i = 0; i < 3; i++) {
        engine.advance();
        order.add(player.current!.id);
      }
      await player.previous();
      expect(player.current!.id, order[2]);
      await player.previous();
      expect(player.current!.id, order[1]);
      await player.previous();
      expect(player.current!.id, order[0]);
      expect(player.hasPrevious, isFalse);
    });

    test('turned on partway, what has played counts as played', () async {
      await player.playAll(tracks(6), index: 2);
      player.setShuffle(true);
      final rest = <String>[];
      while (player.hasNext) {
        await player.next();
        rest.add(player.current!.id);
      }
      expect(rest.toSet(), {'4', '5', '6'});
      expect(rest, hasLength(3));
    });

    test('turned off, the queue plays on in order', () async {
      await player.playShuffled(tracks(6));
      final at = player.currentIndex;
      player.setShuffle(false);
      expect(player.upcoming, at == 5 ? isNull : same(player.queue[at + 1]));
    });

    test('applies to episodes too', () async {
      player.setShuffle(true);
      await player.playAll([ep(1), ep(2), ep(3), ep(4)]);
      final upcoming = player.upcoming!;
      await player.next();
      expect(player.current!.key, upcoming.key);
      expect(engine.lineUps, isEmpty);
    });
  });

  group('repeat', () {
    test('with shuffle off, the queue starts over from the top', () async {
      await player.playAll(tracks(3), index: 2);
      expect(player.hasNext, isFalse);
      player.setRepeat(true);
      expect(player.upcoming?.id, '1');
      expect(linedUpId(), '1');
      engine.advance();
      expect(player.currentIndex, 0);
    });

    test('an episode at the end starts the queue over too', () async {
      player.setRepeat(true);
      await player.playAll([ep(1), ep(2)], index: 1);
      engine.finish();
      await pumpEventQueue();
      expect(player.current?.id, '1');
      expect(player.isPlaying, isTrue);
    });

    test('with shuffle on, a new round begins once all have played', () async {
      player
        ..setShuffle(true)
        ..setRepeat(true);
      await player.playAll(tracks(3));
      final round = [player.current!.id];
      engine.advance();
      round.add(player.current!.id);
      engine.advance();
      round.add(player.current!.id);
      expect(round.toSet(), hasLength(3));

      expect(player.hasNext, isTrue);
      expect(player.upcoming!.id, isNot(player.current!.id));
      engine.advance();
      final next = [player.current!.id];
      engine.advance();
      next.add(player.current!.id);
      engine.advance();
      next.add(player.current!.id);
      expect(next.toSet(), hasLength(3), reason: 'no repeats in a round');
    });
  });

  test('shuffle and repeat are kept for this device', () async {
    player
      ..setShuffle(true)
      ..setRepeat(true);
    final again = build();
    addTearDown(again.dispose);
    expect(again.shuffle, isTrue);
    expect(again.repeat, isTrue);
  });
}
