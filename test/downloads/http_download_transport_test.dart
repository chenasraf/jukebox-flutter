import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:jukebox/downloads/download_transport.dart';
import 'package:jukebox/downloads/http_download_transport.dart';

/// Answers each request with whatever [respond] makes of it, recording them.
class FakeClient extends http.BaseClient {
  FakeClient(this.respond);

  final Future<http.StreamedResponse> Function(http.BaseRequest request, int n)
  respond;
  final requests = <http.BaseRequest>[];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    requests.add(request);
    return respond(request, requests.length);
  }
}

/// [bytes] as a body, failing like a dropped connection after [failAfter]
/// of them when given.
Stream<List<int>> body(List<int> bytes, {int? failAfter}) async* {
  final end = failAfter ?? bytes.length;
  for (var i = 0; i < end; i += 100) {
    yield bytes.sublist(i, i + 100 > end ? end : i + 100);
  }
  if (failAfter != null) {
    throw const SocketException('Connection reset by peer');
  }
}

void main() {
  late Directory dir;
  final file = List<int>.generate(1000, (i) => i % 251);

  setUp(() => dir = Directory.systemTemp.createTempSync('http_transport'));
  tearDown(() => dir.deleteSync(recursive: true));

  DownloadJob job() => DownloadJob(
    id: 'job',
    uri: Uri.parse('https://cloud.example/stream/1'),
    headers: const {'Authorization': 'Basic abc'},
    target: File('${dir.path}/1.download'),
  );

  Future<TransportUpdate> until<T extends TransportUpdate>(
    HttpDownloadTransport transport,
  ) => transport.updates.firstWhere(
    (u) => u is TransportDone || u is TransportFailed,
  );

  test('carries on from where a dropped connection left it, with a range '
      'request', () async {
    final client = FakeClient((request, n) async {
      if (n == 1) {
        return http.StreamedResponse(
          body(file, failAfter: 400),
          200,
          contentLength: file.length,
          headers: {'content-type': 'audio/mpeg'},
        );
      }
      return http.StreamedResponse(
        body(file.sublist(400)),
        206,
        contentLength: 600,
        headers: {
          'content-type': 'audio/mpeg',
          'content-range': 'bytes 400-999/1000',
        },
      );
    });
    final transport = HttpDownloadTransport(
      client: () => client,
      backoff: (_) => Duration.zero,
    );
    final progress = <int>[];
    transport.updates.listen((u) {
      if (u is TransportProgress) progress.add(u.received);
    });

    final done = until(transport);
    await transport.start(job());
    final result = await done;

    expect(result, isA<TransportDone>());
    expect((result as TransportDone).contentType, 'audio/mpeg');
    expect(client.requests, hasLength(2));
    expect(client.requests.first.headers.containsKey('Range'), isFalse);
    expect(client.requests.last.headers['Range'], 'bytes=400-');
    expect(client.requests.last.headers['Authorization'], 'Basic abc');
    expect(File('${dir.path}/1.download').readAsBytesSync(), file);
    expect(HttpDownloadTransport.partialOf(job().target).existsSync(), isFalse);
    expect(progress.last, 1000);
  });

  test('a paused job keeps what came down and asks for the rest when started '
      'again', () async {
    final first = StreamController<List<int>>();
    final client = FakeClient((request, n) async {
      if (n == 1) {
        return http.StreamedResponse(
          first.stream,
          200,
          contentLength: file.length,
        );
      }
      return http.StreamedResponse(
        body(file.sublist(300)),
        206,
        headers: {'content-range': 'bytes 300-999/1000'},
      );
    });
    final transport = HttpDownloadTransport(client: () => client);
    final receiving = transport.updates.firstWhere(
      (u) => u is TransportProgress,
    );
    await transport.start(job());
    await receiving;
    first.add(file.sublist(0, 300));
    await pumpEventQueue();

    await transport.cancel('job', keepPartial: true);
    await pumpEventQueue();
    expect(HttpDownloadTransport.partialOf(job().target).lengthSync(), 300);

    final done = until(transport);
    await transport.start(job());
    expect(await done, isA<TransportDone>());
    expect(client.requests.last.headers['Range'], 'bytes=300-');
    expect(job().target.readAsBytesSync(), file);
    await first.close();
  });

  test('a server that ignores the range starts the file over', () async {
    final client = FakeClient((request, n) async {
      if (n == 1) {
        return http.StreamedResponse(
          body(file, failAfter: 500),
          200,
          contentLength: file.length,
        );
      }
      return http.StreamedResponse(body(file), 200, contentLength: 1000);
    });
    final transport = HttpDownloadTransport(
      client: () => client,
      backoff: (_) => Duration.zero,
    );
    final done = until(transport);
    await transport.start(job());
    expect(await done, isA<TransportDone>());
    expect(client.requests.last.headers['Range'], 'bytes=500-');
    expect(job().target.readAsBytesSync(), file);
  });

  test('a refusal fails at once, with nothing left behind', () async {
    final client = FakeClient(
      (request, n) async => http.StreamedResponse(body(const []), 404),
    );
    final transport = HttpDownloadTransport(client: () => client);
    final done = until(transport);
    await transport.start(job());
    final result = await done;
    expect(result, isA<TransportFailed>());
    expect((result as TransportFailed).statusCode, 404);
    expect(client.requests, hasLength(1));
    expect(job().target.existsSync(), isFalse);
  });

  test('gives up after tries in a row that bring nothing', () async {
    final client = FakeClient(
      (request, n) async => throw const SocketException('No route to host'),
    );
    final transport = HttpDownloadTransport(
      client: () => client,
      maxAttempts: 3,
      backoff: (_) => Duration.zero,
    );
    final done = until(transport);
    await transport.start(job());
    expect(await done, isA<TransportFailed>());
    expect(client.requests, hasLength(3));
  });

  test('cancelling drops what came down', () async {
    final stream = StreamController<List<int>>();
    final client = FakeClient(
      (request, n) async =>
          http.StreamedResponse(stream.stream, 200, contentLength: 1000),
    );
    final transport = HttpDownloadTransport(client: () => client);
    await transport.start(job());
    stream.add(file.sublist(0, 200));
    await pumpEventQueue();
    await transport.cancel('job');
    await pumpEventQueue();
    expect(HttpDownloadTransport.partialOf(job().target).existsSync(), isFalse);
    await stream.close();
  });
}
