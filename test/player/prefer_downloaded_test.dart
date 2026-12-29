import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:jukebox/player/player_controller.dart';
import 'package:jukebox_core/models/podcast.dart';

import '../helpers/fake_audio_engine.dart';

PodcastEpisode ep(int id) =>
    PodcastEpisode(id: id, title: 'Episode $id', duration: 3600);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory dir;
  late File kept;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('prefer_downloaded');
    kept = File('${dir.path}/1.mp3')..writeAsBytesSync([1, 2, 3]);
  });
  tearDown(() => dir.deleteSync(recursive: true));

  ({Uri uri, Map<String, String> headers}) stream(PodcastEpisode e) => (
    uri: Uri.parse('https://cloud.example/stream/${e.id}'),
    headers: const {'Authorization': 'Basic abc'},
  );

  test('a downloaded episode plays from its file, with no sign-in', () {
    final locate = preferDownloaded(
      (id) => id == 1 ? kept : null,
      fallback: stream,
    );
    final local = locate(ep(1));
    expect(local.uri, kept.uri);
    expect(local.uri.scheme, 'file');
    expect(local.headers, isEmpty);

    final streamed = locate(ep(2));
    expect(streamed.uri.toString(), 'https://cloud.example/stream/2');
    expect(streamed.headers['Authorization'], 'Basic abc');
  });

  test('the player opens the file for a downloaded episode, and the stream '
      'once the download is gone', () async {
    File? download = kept;
    final engine = FakeAudioEngine();
    final player = PlayerController(
      engine: engine,
      cache: MemoryCacheStore(),
      locate: preferDownloaded(
        (id) => id == 1 ? download : null,
        fallback: stream,
      ),
      sleepFade: Duration.zero,
    );
    addTearDown(player.dispose);

    await player.playEpisode(ep(1));
    expect(engine.loads.last.uri, kept.uri);
    expect(engine.loads.last.headers, isEmpty);

    download = null;
    await player.playEpisode(ep(1));
    expect(engine.loads.last.uri.toString(), 'https://cloud.example/stream/1');
  });

  test(
    'a restored queue opens the downloaded file on its first play',
    () async {
      final cache = MemoryCacheStore();
      final engine = FakeAudioEngine();
      final first = PlayerController(
        engine: engine,
        cache: cache,
        locate: stream,
      )..addToQueue(ep(1));
      // The queue the first player left, as a new process finds it.
      final saved = cache.getObject('state:');
      first.dispose();
      expect(saved, isNotNull);

      final secondEngine = FakeAudioEngine();
      final second = PlayerController(
        engine: secondEngine,
        cache: cache,
        locate: preferDownloaded((id) => kept, fallback: stream),
      )..restore();
      addTearDown(second.dispose);
      expect(second.current?.id, 1);

      await second.play();
      expect(secondEngine.loads.single.uri, kept.uri);
    },
  );
}
