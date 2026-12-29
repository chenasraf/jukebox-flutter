import 'package:flutter_test/flutter_test.dart';

import 'package:jukebox/player/play_queue.dart';
import 'package:jukebox/player/playable.dart';
import 'package:jukebox/player/playable_kinds.dart';
import 'package:jukebox/player/podcast_kind.dart';
import 'package:jukebox_core/models/podcast.dart';

Playable ep(int id) =>
    EpisodePlayable(PodcastEpisode(id: id, title: 'Episode $id'));

int? episodeId(Playable? item) => episodeOf(item)?.id;

List<int> ids(PlayQueue q) => [for (final e in q.items) episodeId(e)!];

void main() {
  group('PlayQueue', () {
    test('starts empty with nothing current', () {
      final q = PlayQueue();
      expect(q.isEmpty, isTrue);
      expect(q.current, isNull);
      expect(q.currentIndex, -1);
      expect(q.advance(), isNull);
    });

    test('play now replaces everything with the one episode', () {
      final q = PlayQueue([ep(1), ep(2), ep(3)], 1)..playNow(ep(9));
      expect(ids(q), [9]);
      expect(episodeId(q.current), 9);
    });

    test('play next goes right after the current episode', () {
      final q = PlayQueue([ep(1), ep(2), ep(3)])..playNext(ep(9));
      expect(ids(q), [1, 9, 2, 3]);
      expect(episodeId(q.current), 1);
    });

    test('play next on an empty queue makes it current', () {
      final q = PlayQueue()..playNext(ep(4));
      expect(ids(q), [4]);
      expect(episodeId(q.current), 4);
    });

    test(
      'play next moves an episode already waiting instead of copying it',
      () {
        final q = PlayQueue([ep(1), ep(2), ep(3)])..playNext(ep(3));
        expect(ids(q), [1, 3, 2]);
      },
    );

    test('play next of the current episode changes nothing', () {
      final q = PlayQueue([ep(1), ep(2)]);
      expect(q.playNext(ep(1)), isFalse);
      expect(ids(q), [1, 2]);
    });

    test(
      'play next keeps the current episode when moving one from before it',
      () {
        final q = PlayQueue([ep(1), ep(2), ep(3)], 2)..playNext(ep(1));
        expect(ids(q), [2, 3, 1]);
        expect(episodeId(q.current), 3);
      },
    );

    test('add goes to the end, once', () {
      final q = PlayQueue([ep(1)]);
      expect(q.add(ep(2)), isTrue);
      expect(q.add(ep(2)), isFalse);
      expect(ids(q), [1, 2]);
    });

    test('add on an empty queue makes it current', () {
      final q = PlayQueue()..add(ep(5));
      expect(episodeId(q.current), 5);
    });

    test('removing before the current episode keeps it current', () {
      final q = PlayQueue([ep(1), ep(2), ep(3)], 2);
      expect(q.removeAt(0), isFalse);
      expect(ids(q), [2, 3]);
      expect(episodeId(q.current), 3);
    });

    test('removing after the current episode keeps it current', () {
      final q = PlayQueue([ep(1), ep(2), ep(3)]);
      expect(q.removeAt(2), isFalse);
      expect(episodeId(q.current), 1);
    });

    test('removing the current episode hands over to the next', () {
      final q = PlayQueue([ep(1), ep(2), ep(3)], 1);
      expect(q.removeAt(1), isTrue);
      expect(episodeId(q.current), 3);
    });

    test('removing the last, current episode falls back to the one before', () {
      final q = PlayQueue([ep(1), ep(2)], 1);
      expect(q.removeAt(1), isTrue);
      expect(episodeId(q.current), 1);
    });

    test('removing the only episode empties the queue', () {
      final q = PlayQueue([ep(1)]);
      expect(q.removeAt(0), isTrue);
      expect(q.current, isNull);
      expect(q.currentIndex, -1);
    });

    test('reordering keeps the current episode current', () {
      final q = PlayQueue([ep(1), ep(2), ep(3), ep(4)], 1)..move(3, 0);
      expect(ids(q), [4, 1, 2, 3]);
      expect(episodeId(q.current), 2);
      q.move(2, 3);
      expect(ids(q), [4, 1, 3, 2]);
      expect(episodeId(q.current), 2);
    });

    test('advance and back step through the queue and stop at its ends', () {
      final q = PlayQueue([ep(1), ep(2)]);
      expect(q.back(), isNull);
      expect(episodeId(q.advance()), 2);
      expect(q.advance(), isNull);
      expect(episodeId(q.current), 2);
      expect(episodeId(q.back()), 1);
    });

    test('up next lists what follows the current episode', () {
      final q = PlayQueue([ep(1), ep(2), ep(3)], 1);
      expect([for (final e in q.upNext) episodeId(e)], [3]);
    });

    test('replace drops repeats and keeps the chosen episode current', () {
      final q = PlayQueue()..replace([ep(1), ep(2), ep(1), ep(3)], index: 3);
      expect(ids(q), [1, 2, 3]);
      expect(episodeId(q.current), 3);
    });

    test('survives a round trip through JSON', () {
      final q = PlayQueue([ep(1), ep(2), ep(3)], 2);
      final back = PlayQueue.fromJson(
        q.toJson(),
        decode: PlayableKinds([PodcastKind()]).decode,
      );
      expect(ids(back), [1, 2, 3]);
      expect(episodeId(back.current), 3);
      expect(back.current?.title, 'Episode 3');
    });

    test('reads a queue saved when it held episodes only', () {
      final saved = {
        'items': [
          const PodcastEpisode(id: 1, title: 'One', guid: 'g-1').toJson(),
          const PodcastEpisode(
            id: 2,
            title: 'Two',
            podcastTitle: 'Show',
            subscriptionId: 4,
            duration: 600,
          ).toJson(),
        ],
        'index': 1,
      };
      final q = PlayQueue.fromJson(
        saved,
        decode: PlayableKinds([PodcastKind()]).decode,
      );
      expect(ids(q), [1, 2]);
      expect(episodeId(q.current), 2);
      final current = episodeOf(q.current)!;
      expect(current.subscriptionId, 4);
      expect(current.podcastTitle, 'Show');
      expect(episodeOf(q.items.first)!.guid, 'g-1');
      expect(q.current!.duration, const Duration(minutes: 10));
      expect(q.current!.key, 'podcast:2');
    });

    test('keeps an item of a kind with nothing of its own to save, and '
        'drops one it cannot read', () {
      const book = Playable(
        kind: PlayableKind.audiobook,
        id: '7',
        title: 'A Book',
        files: [
          PlayableFile(ref: '7:0', duration: Duration(minutes: 30)),
          PlayableFile(ref: '7:1', duration: Duration(minutes: 20)),
        ],
        chapters: [
          PlayableChapter(title: 'One', fileIndex: 0, start: Duration.zero),
          PlayableChapter(
            title: 'Two',
            fileIndex: 1,
            start: Duration(minutes: 5),
          ),
        ],
      );
      final saved = {
        'items': [
          {'kind': 'hologram', 'id': 'x'},
          book.toJson(),
          ep(3).toJson(),
        ],
        'index': 2,
      };
      final q = PlayQueue.fromJson(
        saved,
        decode: PlayableKinds([PodcastKind()]).decode,
      );
      expect(q.length, 2);
      expect(episodeId(q.current), 3);
      final back = q.items.first;
      expect(back.key, 'audiobook:7');
      expect(back.files.map((f) => f.ref), ['7:0', '7:1']);
      expect(back.files.last.duration, const Duration(minutes: 20));
      expect(back.chapters.last.title, 'Two');
      expect(back.chapters.last.fileIndex, 1);
      expect(back.chapters.last.start, const Duration(minutes: 5));
    });
  });
}
