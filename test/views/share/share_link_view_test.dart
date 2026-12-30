import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:jukebox/services/podcast_service.dart';
import 'package:jukebox/services/shared_link_service.dart';
import 'package:jukebox/views/share/share_link_controller.dart';
import 'package:jukebox/views/share/share_link_view.dart';
import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/nav_section.dart';
import 'package:jukebox_core/models/podcast.dart';
import 'package:jukebox_core/models/youtube.dart';
import 'package:jukebox_core/services/api_client.dart';
import 'package:jukebox_core/services/deep_link_service.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

class _FakeSharedLinks extends SharedLinkService {
  _FakeSharedLinks() : super(podcasts: _NoPodcasts());

  final calls = <String>[];
  Object? failure;
  Completer<void>? gate;

  Future<void> _call(String name) async {
    calls.add(name);
    await gate?.future;
    if (failure case final f?) throw f;
  }

  @override
  Future<SharedPodcast> subscribePodcast(String url) async {
    await _call('subscribe $url');
    return (
      subscription: const PodcastSubscription(id: 9, title: 'Show'),
      existing: false,
    );
  }

  /// What a save answers with; the server's whole video when set.
  YouTubeVideo? savedVideo;

  @override
  Future<SharedYouTubeItem> saveYouTubeVideo(String url) async {
    await _call('save $url');
    return SharedYouTubeItem(id: 11, title: 'A video', video: savedVideo);
  }

  @override
  Future<SharedYouTubeItem> followYouTubeChannel(String url) async {
    await _call('follow $url');
    return const SharedYouTubeItem(id: 12, title: 'Someone');
  }

  @override
  Future<List<PlaylistChoice>> fetchPlaylistChoices() async {
    await _call('playlists');
    return const [PlaylistChoice(id: 4, name: 'Road trip')];
  }

  @override
  Future<bool> addYouTubeVideoToPlaylist(int playlistId, int videoId) async {
    await _call('add $videoId to $playlistId');
    return true;
  }
}

class _NoPodcasts extends PodcastService {
  @override
  List<PodcastSubscription>? cachedSubscriptions() => null;
}

final actionButtons = find.byWidgetPredicate((w) => w is ButtonStyleButton);

void main() {
  late _FakeSharedLinks service;

  setUp(() {
    service = _FakeSharedLinks();
    DeepLinkService.instance.pending.value = null;
  });

  Future<void> pumpShare(
    WidgetTester tester,
    String link, {
    void Function(BuildContext, PodcastSubscription)? onOpenPodcast,
    void Function(BuildContext, YouTubeVideo)? onWatch,
  }) async {
    final uri = Uri.parse(link);
    final controller = ShareLinkController(uri, service: service);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      wrapForTest(
        ShareLinkView(
          link: uri,
          controller: controller,
          onOpenPodcast: onOpenPodcast,
          onWatch: onWatch,
        ),
      ),
    );
  }

  testWidgets('a podcast feed offers Subscribe and opens the podcast', (
    tester,
  ) async {
    PodcastSubscription? opened;
    await pumpShare(
      tester,
      'https://feeds.example.com/show',
      onOpenPodcast: (_, podcast) => opened = podcast,
    );

    expect(find.text(m.share.kindPodcast), findsOneWidget);
    expect(find.text('https://feeds.example.com/show'), findsOneWidget);
    expect(find.text(m.share.save), findsNothing);

    await tester.tap(find.text(m.share.subscribe));
    await tester.pumpAndSettle();

    expect(service.calls, ['subscribe https://feeds.example.com/show']);
    expect(opened?.id, 9);
  });

  testWidgets('subscribing closes the screen onto the podcast in the '
      'Podcasts section', (tester) async {
    final uri = Uri.parse('https://feeds.example.com/show');
    final controller = ShareLinkController(uri, service: service);
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      wrapForTest(
        Builder(
          builder: (context) => TextButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) =>
                    ShareLinkView(link: uri, controller: controller),
              ),
            ),
            child: const Text('open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.tap(find.text(m.share.subscribe));
    await tester.pumpAndSettle();

    expect(find.byType(ShareLinkView), findsNothing);
    final link = DeepLinkService.instance.pending.value;
    expect(link?.section, NavSection.podcasts);
    expect(link?.objectId, '9');
  });

  testWidgets('a saved video can be watched at once', (tester) async {
    service.savedVideo = const YouTubeVideo(
      id: 11,
      videoId: 'abcdefghijk',
      title: 'A video',
    );
    YouTubeVideo? watched;
    await pumpShare(
      tester,
      'https://youtu.be/abcdefghijk',
      onWatch: (_, video) => watched = video,
    );
    expect(find.byKey(const ValueKey('share-watch')), findsNothing);

    await tester.tap(find.text(m.share.save));
    await tester.pumpAndSettle();
    expect(find.text(m.share.watch), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('share-watch')));
    await tester.pumpAndSettle();
    expect(watched?.videoId, 'abcdefghijk');
  });

  test('a saved video reads back whole from the server\'s answer', () {
    final item = SharedYouTubeItem.fromJson({
      'id': 4,
      'videoId': 'abcdefghijk',
      'title': 'T',
      'duration': 60,
    });
    expect(item.video?.videoId, 'abcdefghijk');
    expect(item.video?.duration, 60);
    expect(SharedYouTubeItem.fromJson({'id': 5, 'title': 'C'}).video, isNull);
  });

  testWidgets('a YouTube video offers Save and Add to playlist', (
    tester,
  ) async {
    await pumpShare(tester, 'https://youtu.be/abc');

    expect(find.text(m.share.kindYouTubeVideo), findsOneWidget);
    expect(find.text(m.share.subscribe), findsNothing);

    await tester.tap(find.text(m.share.save));
    await tester.pumpAndSettle();
    expect(find.text(m.share.saved), findsWidgets);

    await tester.tap(find.text(m.share.addToPlaylist));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Road trip'));
    await tester.pumpAndSettle();

    expect(service.calls, [
      'save https://youtu.be/abc',
      'playlists',
      'add 11 to 4',
    ]);
    expect(find.text(m.share.addedTo('Road trip')), findsOneWidget);
  });

  testWidgets('a YouTube channel offers Follow', (tester) async {
    await pumpShare(tester, 'https://www.youtube.com/@someone');

    expect(find.text(m.share.kindYouTubeChannel), findsOneWidget);
    expect(find.text(m.share.addToPlaylist), findsNothing);

    await tester.tap(find.text(m.share.follow));
    await tester.pumpAndSettle();

    expect(service.calls, ['follow https://www.youtube.com/@someone']);
    expect(find.text(m.share.following), findsOneWidget);
  });

  testWidgets('a radio stream explains where stations are added', (
    tester,
  ) async {
    await pumpShare(tester, 'https://example.com/station.m3u');

    expect(find.text(m.share.kindRadio), findsOneWidget);
    expect(find.text(m.share.radioHint), findsOneWidget);
    expect(actionButtons, findsNothing);
  });

  testWidgets('a YouTube playlist is explained and offers nothing', (
    tester,
  ) async {
    await pumpShare(tester, 'https://www.youtube.com/playlist?list=PL1');

    expect(find.text(m.share.unsupported), findsOneWidget);
    expect(find.text(m.share.youtubePlaylistHint), findsOneWidget);
    expect(actionButtons, findsNothing);
  });

  testWidgets('a link Jukebox cannot use says so and shows the link', (
    tester,
  ) async {
    await pumpShare(tester, 'https://en.wikipedia.org/wiki/Podcast');

    expect(find.text(m.share.unsupported), findsOneWidget);
    expect(find.text('en.wikipedia.org'), findsOneWidget);
    expect(find.text('https://en.wikipedia.org/wiki/Podcast'), findsOneWidget);
    expect(actionButtons, findsNothing);
  });

  testWidgets('an action shows a spinner while it runs, then the server '
      'error', (tester) async {
    service
      ..gate = Completer<void>()
      ..failure = const ApiException(400, '{"message":"Not a channel link"}');
    await pumpShare(tester, 'https://www.youtube.com/@someone');

    await tester.tap(find.text(m.share.follow));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    service.gate!.complete();
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Not a channel link'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.ancestor(
              of: find.text(m.share.follow),
              matching: find.byWidgetPredicate((w) => w is FilledButton),
            ),
          )
          .onPressed,
      isNotNull,
      reason: 'a failed action can be tried again',
    );
  });

  testWidgets('offline, an action says it needs the server', (tester) async {
    service.failure = const OfflineException();
    await pumpShare(tester, 'https://youtu.be/abc');

    await tester.tap(find.text(m.share.save));
    await tester.pumpAndSettle();

    expect(find.text(m.share.needsServer), findsOneWidget);
  });
}
