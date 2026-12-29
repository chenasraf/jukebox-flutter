import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:jukebox/downloads/download_manager.dart';
import 'package:jukebox/views/downloads/download_widgets.dart';
import 'package:jukebox/views/downloads/downloads_view.dart';
import 'package:jukebox/views/podcasts/podcast_view.dart';

import '../helpers/fake_downloads.dart';
import '../helpers/test_app.dart';

void main() {
  late Directory root;
  late FakeTransport transport;
  late DownloadManager downloads;

  setUp(() {
    root = Directory.systemTemp.createTempSync('downloads_view');
    transport = FakeTransport();
    downloads = buildDownloads(root: root, transport: transport);
    DownloadManager.install(downloads);
  });

  tearDown(() {
    downloads.dispose();
    root.deleteSync(recursive: true);
  });

  /// Lets file work started from inside the test's fake time finish, which
  /// needs real time to pass and frames pumped in turn.
  Future<void> settle(WidgetTester tester, {bool Function()? until}) async {
    for (var i = 0; i < 30; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 10)),
      );
      await tester.pump();
      if (until != null && until()) break;
    }
  }

  Future<void> finish(WidgetTester tester, int id, int size) =>
      tester.runAsync(() async {
        await downloads.download(downloadEpisode(id, played: id.isEven));
        final job = transport.started.lastWhere((j) => j.id.endsWith('-$id'));
        transport.finish(job, List.filled(size, 0), contentType: 'audio/mpeg');
        while (!downloads.isDownloaded(id)) {
          await Future<void>.delayed(const Duration(milliseconds: 5));
        }
      });

  testWidgets('lists the downloads with their size and the room they take', (
    tester,
  ) async {
    await tester.runAsync(downloads.load);
    await finish(tester, 1, 3 * 1024 * 1024);
    await finish(tester, 2, 1024 * 1024);
    await tester.runAsync(() => downloads.download(downloadEpisode(3)));
    transport.progress(transport.started.last, 45, 100);

    await tester.pumpWidget(wrapForTest(const DownloadsView()));
    await tester.pump();

    expect(find.text('Downloads'), findsOneWidget);
    expect(find.text('4.0 MB used on this device'), findsOneWidget);
    expect(find.text('Episode 1'), findsOneWidget);
    expect(find.text('Episode 2'), findsOneWidget);
    expect(find.text('3.0 MB'), findsOneWidget);
    expect(find.text('1.0 MB · Played'), findsOneWidget);
    expect(find.text('The Show'), findsNWidgets(2));
    expect(find.text('Downloading'), findsOneWidget);
    expect(find.text('Episode 3'), findsOneWidget);
    expect(find.text('45%'), findsOneWidget);
    await settle(tester);
  });

  testWidgets('deleting all asks first', (tester) async {
    await tester.runAsync(downloads.load);
    await finish(tester, 1, 2048);

    await tester.pumpWidget(wrapForTest(const DownloadsView()));
    await tester.pump();
    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete all'));
    await tester.pumpAndSettle();
    expect(find.text('Delete all downloads?'), findsOneWidget);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(downloads.entries, hasLength(1));

    await tester.tap(find.byTooltip('More actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete all'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Delete all'));
    await settle(
      tester,
      until: () => find.text('No downloads').evaluate().isNotEmpty,
    );
    expect(downloads.entries, isEmpty);
    expect(find.text('No downloads'), findsOneWidget);
  });

  testWidgets('with nothing downloaded it says how to download', (
    tester,
  ) async {
    await tester.runAsync(downloads.load);
    await tester.pumpWidget(wrapForTest(const DownloadsView()));
    await tester.pump();
    expect(find.text('No downloads'), findsOneWidget);
    expect(find.byTooltip('More actions'), findsNothing);
  });

  testWidgets('an episode row shows its download coming, then downloaded, '
      'apart from the server\'s copy', (tester) async {
    await tester.runAsync(downloads.load);
    final episode = downloadEpisode(1);
    await tester.pumpWidget(
      wrapForTest(EpisodeRow(episode: episode, onTap: () {})),
    );
    expect(find.byType(EpisodeDownloadTag), findsOneWidget);
    expect(find.text('Downloaded'), findsNothing);

    await tester.runAsync(() => downloads.download(episode));
    await tester.pump();
    expect(find.text('Waiting to download'), findsOneWidget);

    transport.progress(transport.started.single, 30, 100);
    await tester.pump();
    expect(find.text('30%'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.runAsync(() async {
      transport.finish(transport.started.single, [0, 1, 2]);
      while (!downloads.isDownloaded(1)) {
        await Future<void>.delayed(const Duration(milliseconds: 5));
      }
    });
    await tester.pump();
    expect(find.text('Downloaded'), findsOneWidget);
    expect(find.text('Saved on server'), findsNothing);
    expect(find.text('30%'), findsNothing);
    await settle(tester);
  });

  testWidgets('a cover badge marks a downloaded episode', (tester) async {
    await tester.runAsync(downloads.load);
    await tester.pumpWidget(
      wrapForTest(const CoverDownloadBadge(episodeId: 1)),
    );
    expect(find.byIcon(Icons.download_done_rounded), findsNothing);

    await finish(tester, 1, 10);
    await tester.pump();
    expect(find.byIcon(Icons.download_done_rounded), findsOneWidget);
    await settle(tester);
  });
}
