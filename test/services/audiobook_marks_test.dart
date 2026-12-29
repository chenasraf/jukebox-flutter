import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:jukebox/player/audiobook_progress.dart';
import 'package:jukebox/services/audiobook_service.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/sync/sync_manager.dart';

import '../helpers/fake_audio_engine.dart';

const minute = 60000;

/// Book 9 as the server keeps it: two files, the first 30 minutes in
/// chapters of 20 and 10, the second one chapter of 35. Answers bookmark and
/// listened calls the way the server does, and notes each request.
class _Server {
  final requests = <String>[];
  final listened = <int>{};
  var progressMs = 5 * minute;
  var nextId = 100;
  final bookmarks = <Map<String, dynamic>>[];

  /// Held open until completed, for a request that should still be on its
  /// way when the test acts.
  Completer<void>? gate;

  static const chapters = [
    {
      'position': 0,
      'title': 'Opening',
      'fileIndex': 0,
      'startMs': 0,
      'durationMs': 20 * minute,
    },
    {
      'position': 1,
      'title': 'Middle',
      'fileIndex': 0,
      'startMs': 20 * minute,
      'durationMs': 10 * minute,
    },
    {
      'position': 2,
      'title': 'Ending',
      'fileIndex': 1,
      'startMs': 0,
      'durationMs': 35 * minute,
    },
  ];

  static const _ends = {0: 20 * minute, 1: 30 * minute, 2: 65 * minute};

  Map<String, dynamic> get _progress {
    final file = progressMs >= 30 * minute ? 1 : 0;
    return {
      'fileIndex': file,
      'positionMs': file == 1 ? progressMs - 30 * minute : progressMs,
      'bookPositionMs': progressMs,
      'updated': 900,
    };
  }

  http.Client client() => MockClient((req) async {
    final path = req.url.path.replaceFirst('/ocs/v2.php/apps/jukebox/api', '');
    final body = req.body.isEmpty
        ? const <String, dynamic>{}
        : (jsonDecode(req.body) as Map).cast<String, dynamic>();
    requests.add(
      '${req.method} $path${body.isEmpty ? '' : ' ${jsonEncode(body)}'}',
    );
    final wait = gate;
    if (wait != null) {
      gate = null;
      await wait.future;
    }
    if (req.method == 'GET' && path == '/audiobooks/9') {
      return _json({
        'book': {'id': 9, 'title': 'Book', 'duration': 3900},
        'files': [
          {'index': 0, 'name': 'a.mp3'},
          {'index': 1, 'name': 'b.mp3'},
        ],
        'chapters': chapters,
        'progress': _progress,
        'listened': listened.toList()..sort(),
      });
    }
    if (path == '/audiobooks/9/bookmarks') {
      if (req.method == 'GET') return _json({'bookmarks': bookmarks});
      final created = {
        'id': nextId++,
        'fileIndex': body['fileIndex'],
        'positionMs': body['positionMs'],
        'note': body['note'],
        'created': 5,
      };
      bookmarks.add(created);
      return _json({'bookmark': created}, 201);
    }
    final one = RegExp(r'^/audiobooks/9/bookmarks/(\d+)$').firstMatch(path);
    if (one != null) {
      final id = int.parse(one.group(1)!);
      final i = bookmarks.indexWhere((b) => b['id'] == id);
      if (i < 0) return _json({'message': 'Not found'}, 404);
      if (req.method == 'DELETE') {
        bookmarks.removeAt(i);
        return _json({'deleted': id});
      }
      bookmarks[i] = {...bookmarks[i], 'note': body['note']};
      return _json({'bookmark': bookmarks[i]});
    }
    final mark = RegExp(
      r'^/audiobooks/9/chapters/(\d+)/listened$',
    ).firstMatch(path);
    if (mark != null) {
      final position = int.parse(mark.group(1)!);
      if (body['listened'] == true) {
        listened.addAll([
          if (body['upToHere'] == true)
            for (var p = 0; p <= position; p++) p,
          position,
        ]);
        final end = _ends[position]!;
        if (progressMs < end) progressMs = end;
      } else {
        listened.remove(position);
      }
      return _json({
        'listened': listened.toList()..sort(),
        'progress': _progress,
      });
    }
    if (req.method == 'PUT' && path == '/audiobooks/9/progress') {
      final file = body['fileIndex'] as int;
      progressMs = (file == 1 ? 30 * minute : 0) + (body['positionMs'] as int);
      return _json({'bookPositionMs': progressMs});
    }
    return _json({'message': 'Not found'}, 404);
  });

  static http.Response _json(Object body, [int status = 200]) =>
      http.Response(jsonEncode(body), status);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const secureStorage = MethodChannel(
    'plugins.it_nomads.com/flutter_secure_storage',
  );
  final manager = SyncManager.instance;

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorage, (call) async => null);
  });

  late _Server server;
  late AudiobookService service;

  setUp(() async {
    await AuthService.instance.adoptCredentials(
      const NextcloudCredentials(
        serverUrl: 'https://cloud.example',
        loginName: 'ada',
        appPassword: 'secret',
      ),
    );
    await manager.reset();
    manager.setOnline(true);
    server = _Server();
    service = AudiobookService(
      cache: MemoryCacheStore(),
      now: () => DateTime.utc(2026, 12, 30),
    )..registerSync();
  });

  tearDown(() async {
    await manager.reset();
    manager.setOnline(true);
  });

  /// Runs [body] against [server], then lets the queue drain.
  Future<T> online<T>(FutureOr<T> Function() body) =>
      http.runWithClient(() async {
        final result = await body();
        await pumpEventQueue();
        return result;
      }, server.client);

  /// Comes back online against [server] and lets the queue drain.
  Future<void> reconnect() => online(() => manager.setOnline(true));

  group('bookmarks', () {
    test('one added shows at once, then takes the server\'s id', () async {
      await online(() async {
        final added = service.addBookmark(
          9,
          fileIndex: 1,
          positionMs: 5 * minute,
          note: ' Twist ',
        );
        expect(added.pending, isTrue);
        expect(service.cachedBookmarks(9)?.single.note, 'Twist');
        expect(service.cachedBookmarks(9)?.single.id, added.id);
      });

      expect(server.requests, [
        'POST /audiobooks/9/bookmarks '
            '{"fileIndex":1,"positionMs":300000,"note":"Twist"}',
      ]);
      final saved = service.cachedBookmarks(9)!.single;
      expect(saved.id, 100);
      expect(saved.note, 'Twist');
      expect(saved.created, 5);
    });

    test('a note edited and a bookmark deleted reach the server', () async {
      server.bookmarks.add({
        'id': 7,
        'fileIndex': 0,
        'positionMs': 1000,
        'note': 'Old',
        'created': 1,
      });
      final updates = <int>[];
      final sub = service.bookmarkUpdates.listen(updates.add);
      addTearDown(sub.cancel);

      await online(() async {
        final b = (await service.fetchBookmarks(9)).single;
        service.editBookmarkNote(9, b, 'New');
        expect(service.cachedBookmarks(9)!.single.note, 'New');
      });
      await online(() {
        service.editBookmarkNote(9, service.cachedBookmarks(9)!.single, '  ');
        expect(service.cachedBookmarks(9)!.single.note, isNull);
      });
      await online(() {
        service.deleteBookmark(9, service.cachedBookmarks(9)!.single);
        expect(service.cachedBookmarks(9), isEmpty);
      });

      expect(server.requests, [
        'GET /audiobooks/9/bookmarks',
        'PUT /audiobooks/9/bookmarks/7 {"note":"New"}',
        'PUT /audiobooks/9/bookmarks/7 {"note":null}',
        'DELETE /audiobooks/9/bookmarks/7',
      ]);
      expect(server.bookmarks, isEmpty);
      expect(updates, everyElement(9));
    });

    test('changes made offline wait, then go in order', () async {
      manager.setOnline(false);
      final a = service.addBookmark(9, fileIndex: 0, positionMs: 1000);
      service.editBookmarkNote(9, a, 'Later');
      final b = service.addBookmark(9, fileIndex: 1, positionMs: 2000);
      service.deleteBookmark(9, b);
      service.markListened(9, 1, listened: true);
      expect(service.cachedBookmarks(9)!.map((x) => (x.id, x.note)), [
        (a.id, 'Later'),
      ]);
      expect(server.requests, isEmpty);

      await reconnect();

      // The note folds into the create; the one deleted never leaves.
      expect(server.requests, [
        'POST /audiobooks/9/bookmarks '
            '{"fileIndex":0,"positionMs":1000,"note":"Later"}',
        'POST /audiobooks/9/chapters/1/listened '
            '{"listened":true,"upToHere":false}',
      ]);
      expect(service.cachedBookmarks(9)!.map((x) => (x.id, x.note)), [
        (100, 'Later'),
      ]);
      expect(manager.queued(audiobookBookmarkEntity), isEmpty);
    });

    test(
      'a change to one still on its way follows it under its new id',
      () async {
        final gate = Completer<void>();
        server.gate = gate;
        await http.runWithClient(() async {
          final a = service.addBookmark(9, fileIndex: 0, positionMs: 1000);
          await pumpEventQueue();
          // The create is with the server; the edit waits behind it.
          expect(server.requests, hasLength(1));
          service.editBookmarkNote(9, a, 'Mid-flight');
          gate.complete();
          await pumpEventQueue();

          // The page may still hold the bookmark as it was made.
          service.editBookmarkNote(9, a, 'Again');
          await pumpEventQueue();
        }, server.client);

        expect(server.requests.skip(1), [
          'PUT /audiobooks/9/bookmarks/100 {"note":"Mid-flight"}',
          'PUT /audiobooks/9/bookmarks/100 {"note":"Again"}',
        ]);
        expect(service.cachedBookmarks(9)!.single.id, 100);
        expect(service.cachedBookmarks(9)!.single.note, 'Again');
      },
    );

    test('a read while changes wait keeps showing them', () async {
      server.bookmarks.add({
        'id': 7,
        'fileIndex': 0,
        'positionMs': 1000,
        'note': 'Server',
        'created': 1,
      });
      await online(() => service.fetchBookmarks(9));
      manager.setOnline(false);
      final kept = service.cachedBookmarks(9)!.single;
      service.editBookmarkNote(9, kept, 'Mine');
      service.addBookmark(9, fileIndex: 1, positionMs: 0, note: 'New');

      final read = await http.runWithClient(
        () => service.fetchBookmarks(9),
        server.client,
      );
      expect(read.map((b) => b.note), ['Mine', 'New']);
      await online(() {});
    });

    test('a deleted one comes back as a new one at the same spot', () async {
      await online(() async {
        final a = service.addBookmark(
          9,
          fileIndex: 1,
          positionMs: 3000,
          note: 'Keep',
        );
        await pumpEventQueue();
        final saved = service.cachedBookmarks(9)!.single;
        service.deleteBookmark(9, saved);
        await pumpEventQueue();
        service.restoreBookmark(9, saved);
        expect(a.id, isNot(saved.id));
      });

      expect(
        server.requests.last,
        'POST /audiobooks/9/bookmarks '
        '{"fileIndex":1,"positionMs":3000,"note":"Keep"}',
      );
      expect(service.cachedBookmarks(9)!.single.note, 'Keep');
      expect(service.cachedBookmarks(9)!.single.id, 101);
    });
  });

  group('listened marks', () {
    test('show at once and settle on what the server answers', () async {
      server.listened.add(0);
      await online(() => service.fetchDetails(9));
      final shown = <Set<int>>[];
      final sub = service.updates.listen((d) => shown.add(d.listened));
      addTearDown(sub.cancel);

      await online(() {
        service.markListened(9, 1, listened: true);
        final now = service.cachedDetails(9)!;
        expect(now.listened, {0, 1});
        expect(now.progress?.bookPositionMs, 30 * minute);
        expect(now.book.progressMs, 30 * minute);
      });
      await online(() {
        service.markListened(9, 0, listened: false);
        expect(service.cachedDetails(9)!.listened, {1});
      });
      await online(() {
        service.markListened(9, 2, listened: true, upToHere: true);
        expect(service.cachedDetails(9)!.listened, {0, 1, 2});
      });

      expect(server.requests.skip(1), [
        'POST /audiobooks/9/chapters/1/listened '
            '{"listened":true,"upToHere":false}',
        'POST /audiobooks/9/chapters/0/listened '
            '{"listened":false,"upToHere":false}',
        'POST /audiobooks/9/chapters/2/listened '
            '{"listened":true,"upToHere":true}',
      ]);
      final settled = service.cachedDetails(9)!;
      expect(settled.listened, {0, 1, 2});
      expect(settled.progress?.bookPositionMs, 65 * minute);
      expect(settled.progress?.updated, 900);
      expect(shown.first, {0, 1});
    });

    test('reach the server one at a time, in the order made', () async {
      await online(() => service.fetchDetails(9));
      manager.setOnline(false);
      service.markListened(9, 1, listened: true);
      service.markListened(9, 2, listened: true);
      service.markListened(9, 1, listened: false);
      expect(service.cachedDetails(9)!.listened, {2});

      final gate = Completer<void>();
      server.gate = gate;
      await http.runWithClient(() async {
        manager.setOnline(true);
        await pumpEventQueue();
        // The first is with the server; nothing else goes until it answers.
        expect(server.requests.skip(1), hasLength(1));
        // Nor does its answer, which knows nothing of the later marks,
        // undo them on screen.
        gate.complete();
        await pumpEventQueue();
      }, server.client);

      expect(server.requests.skip(1), [
        'POST /audiobooks/9/chapters/1/listened '
            '{"listened":true,"upToHere":false}',
        'POST /audiobooks/9/chapters/2/listened '
            '{"listened":true,"upToHere":false}',
        'POST /audiobooks/9/chapters/1/listened '
            '{"listened":false,"upToHere":false}',
      ]);
      expect(server.listened, {2});
      expect(service.cachedDetails(9)!.listened, {2});
    });

    test('a read while marks wait keeps showing them', () async {
      await online(() => service.fetchDetails(9));
      manager.setOnline(false);
      service.markListened(9, 1, listened: true);
      final read = await http.runWithClient(
        () => service.fetchDetails(9),
        server.client,
      );
      expect(read.listened, {1});
      await online(() {});
    });
  });

  group('chapters listened to offline', () {
    test('a step the server never sees marks what it played through', () async {
      await online(() => service.fetchDetails(9));
      manager.setOnline(false);

      // Across the end of the first chapter, and of the second, which ends
      // its file.
      service.markPlayedThrough(
        9,
        fromFile: 0,
        fromMs: 19 * minute + 50000,
        toFile: 0,
        toMs: 20 * minute + 5000,
      );
      service.markPlayedThrough(
        9,
        fromFile: 0,
        fromMs: 29 * minute + 50000,
        toFile: 1,
        toMs: 5000,
      );
      // A seek, and the first chapter again.
      service.markPlayedThrough(
        9,
        fromFile: 1,
        fromMs: 5000,
        toFile: 1,
        toMs: 40 * minute,
      );
      service.markPlayedThrough(
        9,
        fromFile: 0,
        fromMs: 19 * minute + 50000,
        toFile: 0,
        toMs: 20 * minute + 5000,
      );
      expect(service.cachedDetails(9)!.listened, {0, 1});
      expect(
        [for (final op in manager.queued(audiobookListenedEntity)) op.body],
        [
          {'position': 0, 'listened': true, 'upToHere': false},
          {'position': 1, 'listened': true, 'upToHere': false},
        ],
      );
      await online(() {});
    });

    test('are marked listened on the server once it is back', () async {
      registerAudiobookProgressSync();
      await online(() => service.fetchDetails(9));
      final sender = BookProgressSender(
        onStepUnseen: (from, to) => service.markPlayedThrough(
          to.bookId,
          fromFile: from.fileIndex,
          fromMs: from.positionMs,
          toFile: to.fileIndex,
          toMs: to.positionMs,
        ),
      );
      manager.setOnline(false);

      // A save every 15 seconds across the end of the first chapter.
      for (final at in [
        19 * 60 + 40,
        19 * 60 + 55,
        20 * 60 + 10,
        20 * 60 + 25,
      ]) {
        await sender.send(
          BookProgressSave(
            bookId: 9,
            fileIndex: 0,
            positionMs: at * 1000,
            at: at,
          ),
        );
      }
      expect(service.cachedDetails(9)!.listened, {0});

      await reconnect();

      expect(server.requests.skip(1), [
        'POST /audiobooks/9/chapters/0/listened '
            '{"listened":true,"upToHere":false}',
        'PUT /audiobooks/9/progress {"fileIndex":0,"positionMs":1225000}',
      ]);
      expect(server.listened, {0});
      expect(server.progressMs, 1225000);
    });
  });
}
