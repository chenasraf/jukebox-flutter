import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jukebox/services/audiobook_service.dart';
import 'package:jukebox/views/audiobooks/audiobooks_controller.dart';
import 'package:jukebox_core/models/audiobook.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/services/cache_store.dart';
import 'package:jukebox_core/sync/sync_manager.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const secureStorage = MethodChannel(
    'plugins.it_nomads.com/flutter_secure_storage',
  );

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorage, (call) async => null);
  });

  Future<void> signIn(String user) => AuthService.instance.adoptCredentials(
    NextcloudCredentials(
      serverUrl: 'https://cloud.example',
      loginName: user,
      appPassword: 'secret',
    ),
  );

  setUp(() async {
    await signIn('ada');
    SyncManager.instance.setOnline(true);
  });

  Map<String, dynamic> book(int id, {int? progressMs}) => {
    'id': id,
    'title': 'Book $id',
    'author': 'Ann',
    'narrator': null,
    'series': null,
    'seriesIndex': null,
    'duration': 3600,
    'hasCover': id == 1,
    'progressMs': progressMs,
    'folderPath': '/ada/files/Books/$id',
  };

  Future<T> withServer<T>(
    Future<T> Function() body, [
    List<http.Request>? requests,
    List<Map<String, dynamic>>? listed,
  ]) => http.runWithClient(
    body,
    () => MockClient((req) async {
      requests?.add(req);
      final path = req.url.path;
      if (path.endsWith('/audiobooks')) {
        return http.Response(
          jsonEncode({
            'books':
                listed ??
                [
                  book(1, progressMs: 60000),
                  book(2),
                  book(3, progressMs: 120000),
                ],
          }),
          200,
        );
      }
      final details = RegExp(r'/audiobooks/(\d+)$').firstMatch(path);
      if (details != null) {
        final id = int.parse(details.group(1)!);
        return http.Response(
          jsonEncode({
            'book': book(id, progressMs: 60000),
            'files': [
              {'index': 0, 'name': 'a.mp3'},
            ],
            'chapters': [
              {
                'position': 0,
                'title': 'One',
                'fileIndex': 0,
                'startMs': 0,
                'durationMs': 3600000,
              },
            ],
            'progress': {
              'fileIndex': 0,
              'positionMs': 60000,
              'bookPositionMs': 60000,
              'updated': 1000 + id,
            },
            'listened': [],
          }),
          200,
        );
      }
      if (path.endsWith('/audiobooks/1/bookmarks')) {
        return http.Response(
          jsonEncode({
            'bookmarks': [
              {
                'id': 9,
                'fileIndex': 0,
                'positionMs': 5000,
                'note': 'Here',
                'created': 1,
              },
            ],
          }),
          200,
        );
      }
      return http.Response('', 404);
    }),
  );

  test('reads the endpoints and caches the answers', () async {
    final service = AudiobookService(
      cache: CacheStore('audiobook_service_a.json'),
    );
    final requests = <http.Request>[];

    final books = await withServer(service.fetchBooks, requests);
    final details = await withServer(() => service.fetchDetails(1), requests);
    final bookmarks = await withServer(
      () => service.fetchBookmarks(1),
      requests,
    );

    expect(books.map((b) => b.id), [1, 2, 3]);
    expect(details.chapters.single.title, 'One');
    expect(bookmarks.single.note, 'Here');
    expect(
      requests.map((r) => r.url.path),
      everyElement(startsWith('/ocs/v2.php/apps/jukebox/api/audiobooks')),
    );
    expect(requests.first.headers['Authorization'], startsWith('Basic '));
    expect(service.cachedBooks()?.length, 3);
    expect(service.cachedDetails(1)?.progress?.updated, 1001);
    expect(service.cachedBookmarks(1)?.single.id, 9);
    expect(service.lastListened(), {1: 1001});
  });

  test('a book never read here answers from its download, offline', () async {
    final service = AudiobookService(
      cache: CacheStore('audiobook_service_kept.json'),
    );
    const kept = AudiobookDetails(
      book: Audiobook(id: 7, title: 'Kept', duration: 600),
      files: [AudiobookFile(index: 0, name: 'a.mp3')],
    );
    expect(service.cachedDetails(7), isNull);

    service.keptDetails = (id) => id == 7 ? kept : null;
    expect(service.cachedDetails(7)?.book.title, 'Kept');
    expect(service.cachedDetails(8), isNull);

    // Once read from the server, that copy wins.
    await withServer(() => service.fetchDetails(1));
    service.keptDetails = (_) => kept;
    expect(service.cachedDetails(1)?.chapters.single.title, 'One');
  });

  test('keeps each account apart in the cache', () async {
    final service = AudiobookService(
      cache: CacheStore('audiobook_service_b.json'),
    );
    await withServer(service.fetchBooks);

    await signIn('grace');

    expect(service.cachedBooks(), isNull);
    expect(service.lastListened(), isEmpty);
  });

  test('serves a cover only for a book that has one', () async {
    final service = AudiobookService(
      cache: CacheStore('audiobook_service_c.json'),
    );
    final books = await withServer(service.fetchBooks);
    expect(
      service.coverUrl(books.first),
      'https://cloud.example/ocs/v2.php/apps/jukebox/api/audiobooks/1/cover',
    );
    expect(service.coverUrl(books[1]), isNull);
  });

  test('the section learns when each book in progress was listened to', () {
    return withServer(() async {
      final service = AudiobookService(
        cache: CacheStore('audiobook_service_d.json'),
      );
      final controller = AudiobooksController(service: service);
      addTearDown(controller.dispose);
      await controller.load();

      expect(controller.lastListened, {1: 1001, 3: 1003});
      expect(controller.continueBooks.map((b) => b.id), [3, 1]);
    });
  });

  Map<String, dynamic> listedBook(
    int id, {
    int? progressMs,
    int? progressUpdated,
    int? added,
  }) => {
    ...book(id, progressMs: progressMs),
    'progressUpdated': progressUpdated,
    'added': added,
  };

  group('a list that says when each book was listened to', () {
    final listed = [
      listedBook(1, progressMs: 60000, progressUpdated: 500, added: 10),
      listedBook(2, added: 30),
      listedBook(3, progressMs: 120000, progressUpdated: 900, added: 20),
      listedBook(4, progressMs: 3600000, progressUpdated: 700),
    ];

    test('orders the books without reading each one', () async {
      final service = AudiobookService(
        cache: CacheStore('audiobook_service_e.json'),
      );
      final controller = AudiobooksController(service: service);
      addTearDown(controller.dispose);
      final requests = <http.Request>[];

      await withServer(controller.load, requests, listed);

      expect(requests, hasLength(1));
      expect(requests.single.url.path, endsWith('/audiobooks'));
      expect(service.listsListeningTimes, isTrue);
      expect(controller.lastListened, {1: 500, 3: 900, 4: 700});
      expect(controller.continueBooks.map((b) => b.id), [3, 1]);
      expect(
        sortAudiobooks(
          controller.books!,
          AudiobookSort.recentlyListened,
          lastListened: controller.lastListened,
        ).map((b) => b.id),
        [3, 4, 1, 2],
      );
      expect(
        sortAudiobooks(
          controller.books!,
          AudiobookSort.recentlyAdded,
        ).map((b) => b.id),
        [2, 3, 1, 4],
      );
      expect(service.cachedBooks()?.first.added, 10);
    });

    test(
      'keeps a later time saved here, and drops a book never started',
      () async {
        final service = AudiobookService(
          cache: CacheStore('audiobook_service_f.json'),
        );
        // Book 1's place was saved here at 1001, after the list's 500; book 2
        // had a time, but the list says it was never started.
        await withServer(() => service.fetchDetails(1));
        await withServer(() => service.fetchDetails(2));
        expect(service.lastListened(), {1: 1001, 2: 1002});

        await withServer(service.fetchBooks, null, listed);

        expect(service.lastListened(), {1: 1001, 3: 900, 4: 700});
      },
    );

    test(
      'falls back to each book in progress when one lacks the time',
      () async {
        final service = AudiobookService(
          cache: CacheStore('audiobook_service_g.json'),
        );
        final controller = AudiobooksController(service: service);
        addTearDown(controller.dispose);
        final requests = <http.Request>[];

        await withServer(controller.load, requests, [
          listedBook(1, progressMs: 60000, progressUpdated: 500),
          // Not in progress, so its missing time doesn't matter.
          book(2),
          {...book(3, progressMs: 120000), 'added': 20},
        ]);

        expect(service.listsListeningTimes, isFalse);
        expect(
          requests.map((r) => r.url.path.split('/api').last),
          unorderedEquals(['/audiobooks', '/audiobooks/1', '/audiobooks/3']),
        );
        expect(controller.lastListened, {1: 1001, 3: 1003});
        expect(controller.continueBooks.map((b) => b.id), [3, 1]);
      },
    );
  });
}
