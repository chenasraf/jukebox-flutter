import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:jukebox_core/models/podcast.dart';

import 'package:jukebox/player/listening_report.dart';
import 'package:jukebox/player/start_position.dart';

import '../helpers/fake_audio_engine.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('chooseStartPosition', () {
    test('the server answer wins over this device', () {
      expect(
        chooseStartPosition(
          server: 754,
          local: const LocalPosition(position: 100, at: 1),
          duration: 3600,
        ),
        754,
      );
    });

    test('the intro skip the server gives an unstarted episode is kept', () {
      expect(chooseStartPosition(server: 30, duration: 3600), 30);
    });

    test('without the server, the last local position', () {
      expect(
        chooseStartPosition(
          local: const LocalPosition(position: 754, at: 1),
          duration: 3600,
        ),
        754,
      );
    });

    test('nothing known starts at the top', () {
      expect(chooseStartPosition(duration: 3600), 0);
    });

    test('a finished episode played again starts from 0', () {
      expect(chooseStartPosition(server: 3590, duration: 3600), 0);
      expect(
        chooseStartPosition(
          local: const LocalPosition(
            position: 3600,
            played: true,
            total: 3600,
            at: 1,
          ),
        ),
        0,
      );
      expect(
        chooseStartPosition(
          local: const LocalPosition(position: 3550, total: 3600, at: 1),
        ),
        0,
      );
    });

    test('short of the finishing point it resumes', () {
      expect(chooseStartPosition(server: 3400, duration: 3600), 3400);
    });
  });

  group('localPosition', () {
    const episode = PodcastEpisode(
      id: 1,
      duration: 3600,
      position: 200,
      lastPlayedAt: 100,
    );

    test('this device\'s newer report wins over the listed episode', () {
      final local = localPosition(
        episode,
        logged: const LocalPosition(position: 900, at: 200),
      );
      expect(local?.position, 900);
    });

    test('a listing newer than the report wins', () {
      final local = localPosition(
        episode,
        logged: const LocalPosition(position: 900, at: 50),
      );
      expect(local?.position, 200);
    });

    test('the player\'s kept position stands in for a missing report', () {
      final local = localPosition(
        const PodcastEpisode(id: 1),
        saved: const Duration(seconds: 42),
      );
      expect(local?.position, 42);
    });
  });

  group('StartPositionResolver', () {
    const episode = PodcastEpisode(id: 7, guid: 'g7', duration: 3600);
    late ListeningLog log;

    setUp(() => log = ListeningLog(cache: MemoryCacheStore()));

    ListeningReport report(int position, ListeningAction action) =>
        ListeningReport(
          episodeId: 7,
          guid: 'g7',
          action: action,
          timestamp: 1000,
          position: position,
          total: 3600,
          device: 'app-test',
        );

    test('asks the server', () async {
      final resolve = StartPositionResolver(
        log: log,
        hasUnsent: (_) => false,
        fetch: (id) async => 754,
      );
      expect(
        await resolve(episode, Duration.zero),
        const Duration(seconds: 754),
      );
    });

    test('offline, falls back on the last local report', () async {
      log.record(report(500, ListeningAction.pause));
      final resolve = StartPositionResolver(
        log: log,
        hasUnsent: (_) => false,
        fetch: (id) async => throw Exception('offline'),
      );
      expect(
        await resolve(episode, Duration.zero),
        const Duration(seconds: 500),
      );
    });

    test('a server that takes too long is not waited on', () async {
      log.record(report(500, ListeningAction.pause));
      final never = Completer<int?>();
      final resolve = StartPositionResolver(
        log: log,
        hasUnsent: (_) => false,
        fetch: (id) => never.future,
        timeout: const Duration(milliseconds: 10),
      );
      expect(
        await resolve(episode, Duration.zero),
        const Duration(seconds: 500),
      );
    });

    test(
      'with reports still unsent the server is behind and not asked',
      () async {
        log.record(report(800, ListeningAction.pause));
        var asked = false;
        final resolve = StartPositionResolver(
          log: log,
          hasUnsent: (id) => id == 7,
          fetch: (id) async {
            asked = true;
            return 100;
          },
        );
        expect(
          await resolve(episode, Duration.zero),
          const Duration(seconds: 800),
        );
        expect(asked, isFalse);
      },
    );

    test('an episode finished here starts again from 0 offline', () async {
      log.record(report(3600, ListeningAction.complete));
      final resolve = StartPositionResolver(
        log: log,
        hasUnsent: (_) => true,
        fetch: (id) async => 3600,
      );
      expect(await resolve(episode, Duration.zero), Duration.zero);
    });
  });
}
