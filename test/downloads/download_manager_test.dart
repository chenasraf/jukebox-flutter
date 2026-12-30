import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:jukebox/downloads/download_manager.dart';

import '../helpers/fake_downloads.dart';

void main() {
  late Directory root;
  late FakeTransport transport;
  final built = <DownloadManager>[];

  setUp(() {
    root = Directory.systemTemp.createTempSync('download_manager');
    transport = FakeTransport();
  });
  tearDown(() async {
    for (final manager in built) {
      await pumpEventQueue();
      await manager.flush();
      manager.dispose();
    }
    built.clear();
    root.deleteSync(recursive: true);
  });

  Future<DownloadManager> loaded({
    FakeGate? gate,
    bool Function()? overMobileData,
    String? Function()? account,
    CoverFetcher? fetchCover,
  }) async {
    final manager = buildDownloads(
      root: root,
      transport: transport,
      gate: gate,
      overMobileData: overMobileData,
      account: account,
      fetchCover: fetchCover,
      now: () => DateTime.utc(2026, 12, 29),
    );
    built.add(manager);
    await manager.load();
    return manager;
  }

  // Moving the file into place is real disk work, which the event queue alone
  // doesn't wait for under load.
  Future<void> untilDownloaded(DownloadManager manager, int id) async {
    for (var i = 0; i < 200 && !manager.isDownloaded(id); i++) {
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
  }

  Future<void> downloadAndFinish(
    DownloadManager manager,
    int id, {
    int size = 10,
    bool played = false,
    String contentType = 'audio/mpeg',
  }) async {
    await manager.download(downloadEpisode(id, played: played));
    final job = transport.started.lastWhere((j) => j.id.endsWith('-$id'));
    transport.finish(job, List.filled(size, 1), contentType: contentType);
    await untilDownloaded(manager, id);
  }

  test('a finished download is kept under the account, named by episode with '
      'an extension from its type', () async {
    final manager = await loaded();
    await manager.download(downloadEpisode(5));
    final job = transport.started.single;
    expect(job.uri.toString(), 'https://cloud.example/stream/5');
    expect(job.headers['Authorization'], 'Basic abc');
    expect(manager.statusOf(5).active, isTrue);

    transport.progress(job, 40, 100);
    expect(manager.progressOf(5)?.phase, DownloadPhase.downloading);
    expect(manager.progressOf(5)?.fraction, 0.4);

    transport.finish(job, List.filled(100, 7), contentType: 'audio/mp4');
    await untilDownloaded(manager, 5);

    final entry = manager.entry(5)!;
    expect(entry.fileName, '5.m4a');
    expect(entry.size, 100);
    expect(entry.downloadedAt, DateTime.utc(2026, 12, 29));
    final file = manager.localFile(5)!;
    expect(file.path, contains('/downloads/'));
    expect(file.path, endsWith('/5.m4a'));
    expect(file.lengthSync(), 100);
    expect(manager.statusOf(5).active, isFalse);
    expect(manager.pending, isEmpty);
  });

  test(
    'a download without a usable type takes its extension from its bytes',
    () async {
      final manager = await loaded();
      await manager.download(downloadEpisode(6));
      final ogg = [...'OggS'.codeUnits, ...List.filled(20, 0)];
      transport.finish(
        transport.started.single,
        ogg,
        contentType: 'application/octet-stream',
      );
      await untilDownloaded(manager, 6);
      expect(manager.entry(6)!.fileName, '6.ogg');
    },
  );

  test('totals the storage the downloads take', () async {
    final manager = await loaded();
    await downloadAndFinish(manager, 1, size: 300);
    await downloadAndFinish(manager, 2, size: 700);
    expect(manager.totalBytes, 1000);
    await manager.remove(1);
    expect(manager.totalBytes, 700);
    expect(manager.localFile(1), isNull);
  });

  test('deleting played downloads keeps the rest', () async {
    final manager = await loaded();
    await downloadAndFinish(manager, 1, played: true);
    await downloadAndFinish(manager, 2);
    await downloadAndFinish(manager, 3);
    manager.recordListening(
      downloadEpisode(3),
      position: 3600,
      played: true,
      at: 1767000000,
    );

    final removed = await manager.removePlayed();
    expect(removed, 2);
    expect(manager.entries.map((e) => e.episodeId), [2]);
  });

  test('deleting all also stops downloads on their way', () async {
    final manager = await loaded();
    await downloadAndFinish(manager, 1);
    await manager.download(downloadEpisode(2));
    await manager.removeAll();
    expect(manager.isEmpty, isTrue);
    expect(transport.canceled.map((c) => c.id), contains(endsWith('-2')));
  });

  test('downloads and progress belong to the account signed in', () async {
    var account = 'ada@https://cloud.example';
    final manager = await loaded(account: () => account);
    await downloadAndFinish(manager, 1);
    await manager.flush();

    account = 'bob@https://cloud.example';
    await manager.load();
    expect(manager.entries, isEmpty);
    expect(manager.localFile(1), isNull);

    account = 'ada@https://cloud.example';
    await manager.load();
    expect(manager.entries.single.episodeId, 1);
  });

  test('signing out deletes the account\'s downloads', () async {
    final manager = await loaded();
    await downloadAndFinish(manager, 1);
    final folder = manager.localFile(1)!.parent;
    await manager.download(downloadEpisode(2));

    await manager.clearAccount();
    expect(folder.existsSync(), isFalse);
    expect(manager.entries, isEmpty);
    expect(manager.statusOf(2), same(DownloadStatus.none));
  });

  test('an unfinished download is picked up again on the next load', () async {
    final first = await loaded();
    await first.download(downloadEpisode(4));
    await first.flush();
    transport.started.clear();

    final second = await loaded();
    await second.resumed;
    expect(transport.started.single.id, endsWith('-4'));
    expect(second.statusOf(4).active, isTrue);
  });

  test(
    'one the transport still carries is followed, not started again',
    () async {
      final first = await loaded();
      await first.download(downloadEpisode(4));
      await first.flush();
      transport
        ..carried = {transport.started.single.id}
        ..started.clear();

      final second = await loaded();
      await second.resumed;
      expect(transport.started, isEmpty);
      expect(second.progressOf(4)?.phase, DownloadPhase.queued);
    },
  );

  test('a refused download says so and can be asked for again', () async {
    final manager = await loaded();
    await manager.download(downloadEpisode(8));
    transport.fail(transport.started.single, statusCode: 404);
    expect(manager.statusOf(8).failed, isTrue);
    expect(manager.pending, isEmpty);

    await manager.download(downloadEpisode(8));
    expect(transport.started, hasLength(2));
  });

  test('keeps the cover with the download, so it shows offline', () async {
    final asked = <String>[];
    final manager = await loaded(
      fetchCover: (url) async {
        asked.add(url);
        return [1, 2, 3];
      },
    );
    await manager.download(downloadEpisode(1, image: 'https://c/cover.jpg'));
    transport.finish(transport.started.single, [0, 0]);
    for (var i = 0; i < 100; i++) {
      if (manager.coverFile('https://c/cover.jpg') != null) break;
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }

    expect(asked, ['https://c/cover.jpg']);
    final cover = manager.coverFile('https://c/cover.jpg')!;
    expect(cover.readAsBytesSync(), [1, 2, 3]);
    expect(manager.coverFile('https://c/other.jpg'), isNull);

    await manager.remove(1);
    expect(cover.existsSync(), isFalse);
  });

  group('held to Wi-Fi', () {
    test('a download off Wi-Fi waits, and starts once Wi-Fi is back', () async {
      final gate = FakeGate(wifi: false);
      final manager = await loaded(gate: gate);
      await manager.download(downloadEpisode(1));

      expect(transport.started, isEmpty);
      expect(manager.progressOf(1)?.phase, DownloadPhase.waitingForWifi);

      gate.set(true);
      await pumpEventQueue();
      expect(transport.started.single.id, endsWith('-1'));
      expect(manager.progressOf(1)?.phase, DownloadPhase.queued);
    });

    test('with mobile data allowed it starts at once', () async {
      final manager = await loaded(
        gate: FakeGate(wifi: false),
        overMobileData: () => true,
      );
      await manager.download(downloadEpisode(1));
      expect(transport.started, hasLength(1));
    });

    test('a desktop never waits for Wi-Fi', () async {
      final manager = await loaded(gate: FakeGate(applies: false, wifi: false));
      await manager.download(downloadEpisode(1));
      expect(transport.started, hasLength(1));
      expect(manager.progressOf(1)?.phase, DownloadPhase.queued);
    });

    test(
      'losing Wi-Fi mid-download pauses it, keeping what came down',
      () async {
        final gate = FakeGate();
        final manager = await loaded(gate: gate);
        await manager.download(downloadEpisode(1));
        final job = transport.started.single;
        transport.progress(job, 50, 100);

        gate.set(false);
        await pumpEventQueue();
        expect(transport.canceled.single, (id: job.id, keepPartial: true));
        expect(manager.progressOf(1)?.phase, DownloadPhase.waitingForWifi);
        expect(manager.pending.single.id, 1);

        gate.set(true);
        await pumpEventQueue();
        expect(transport.started, hasLength(2));
      },
    );

    test('allowing mobile data releases what was waiting', () async {
      var mobileData = false;
      final manager = await loaded(
        gate: FakeGate(wifi: false),
        overMobileData: () => mobileData,
      );
      await manager.download(downloadEpisode(1));
      expect(transport.started, isEmpty);

      mobileData = true;
      await manager.mobileDataChanged();
      expect(transport.started, hasLength(1));
    });

    test(
      'a transport that waits by itself is handed the job and told',
      () async {
        transport = FakeTransport(waitsForWifi: true);
        final manager = await loaded(gate: FakeGate(wifi: false));
        await manager.download(downloadEpisode(1));
        expect(transport.wifiOnlySettings, [true]);
        expect(transport.started, hasLength(1));
        expect(manager.progressOf(1)?.phase, DownloadPhase.waitingForWifi);
      },
    );
  });
}
