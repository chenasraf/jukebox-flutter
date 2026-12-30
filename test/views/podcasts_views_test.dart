import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:jukebox/services/podcast_service.dart';
import 'package:jukebox/views/podcasts/podcast_view.dart';
import 'package:jukebox/views/podcasts/podcasts_controller.dart';
import 'package:jukebox/views/podcasts/podcasts_section_view.dart';
import 'package:jukebox_core/models/nav_section.dart';
import 'package:jukebox_core/models/podcast.dart';
import 'package:jukebox_core/services/deep_link_service.dart';
import 'package:jukebox_core/services/prefs_service.dart';

import '../helpers/test_app.dart';

/// `GET /podcasts/subscriptions`, as the server sends it.
const _subscriptionsJson = '''
{"subscriptions": [
  {"id": 1, "title": "Plain Podcast", "author": "Someone", "description": null,
   "url": "https://feeds.example/plain.xml", "image": null,
   "episode_order": "newest", "favorited": false, "groups": [],
   "hide_played": false},
  {"id": 2, "title": "Loved Podcast", "author": "Host",
   "description": "<p>A show you love.</p>",
   "url": "https://feeds.example/loved.xml", "image": null,
   "episode_order": "newest", "favorited": true, "groups": [],
   "hide_played": false}
]}
''';

/// `GET /podcasts/next`: one episode in progress, one not started.
const _nextJson = '''
{"episodes": [
  {"id": 20, "subscription_id": 2, "title": "Halfway There", "played": false,
   "position": 1800, "last_played_at": 1767000000, "duration": 3600,
   "pub_date": "2026-12-01T00:00:00+00:00", "image": null,
   "podcast_title": "Loved Podcast", "downloaded": false},
  {"id": 10, "subscription_id": 1, "title": "Fresh Episode", "played": false,
   "position": null, "last_played_at": null, "duration": 1200,
   "pub_date": "2026-12-02T00:00:00+00:00", "image": null,
   "podcast_title": "Plain Podcast", "downloaded": false}
]}
''';

/// `GET /podcasts/subscriptions/2/episodes`, newest first.
const _episodesJson = '''
{"episodes": [
  {"id": 21, "subscription_id": 2, "title": "Newest One", "played": false,
   "position": null, "last_played_at": null, "duration": 2700,
   "pub_date": "2026-12-10T00:00:00+00:00", "image": null,
   "podcast_title": "Loved Podcast", "downloaded": true,
   "description": "What the newest one is about."},
  {"id": 20, "subscription_id": 2, "title": "Halfway There", "played": false,
   "position": 1800, "last_played_at": 1767000000, "duration": 3600,
   "pub_date": "2026-12-01T00:00:00+00:00", "image": null,
   "podcast_title": "Loved Podcast", "downloaded": false},
  {"id": 19, "subscription_id": 2, "title": "Old Finished", "played": true,
   "position": 3000, "last_played_at": 1766000000, "duration": 3000,
   "pub_date": "2026-11-01T00:00:00+00:00", "image": null,
   "podcast_title": "Loved Podcast", "downloaded": false}
]}
''';

List<PodcastEpisode> _episodes(String json) => [
  for (final e in (jsonDecode(json)['episodes'] as List))
    PodcastEpisode.fromJson(e as Map<String, dynamic>),
];

/// Answers from the fixtures above, without the network or the disk.
class _FakePodcastService extends PodcastService {
  final settingsCalls = <({EpisodeOrder? order, bool? hidePlayed})>[];

  @override
  List<PodcastSubscription>? cachedSubscriptions() => null;
  @override
  List<PodcastEpisode>? cachedNextEpisodes() => null;
  @override
  List<PodcastEpisode>? cachedEpisodes(int subscriptionId) => null;

  @override
  Future<List<PodcastSubscription>> fetchSubscriptions() async => [
    for (final s in (jsonDecode(_subscriptionsJson)['subscriptions'] as List))
      PodcastSubscription.fromJson(s as Map<String, dynamic>),
  ];

  @override
  Future<List<PodcastEpisode>> fetchNextEpisodes() async =>
      _episodes(_nextJson);

  @override
  Future<List<PodcastEpisode>> fetchEpisodes(int subscriptionId) async =>
      _episodes(_episodesJson);

  @override
  Future<PodcastSubscription> updateSettings(
    int subscriptionId, {
    EpisodeOrder? episodeOrder,
    bool? hidePlayed,
  }) async {
    settingsCalls.add((order: episodeOrder, hidePlayed: hidePlayed));
    final current = (await fetchSubscriptions()).firstWhere(
      (s) => s.id == subscriptionId,
    );
    return current.copyWith(episodeOrder: episodeOrder, hidePlayed: hidePlayed);
  }

  @override
  Future<String?> fetchShowNotes(int episodeId) async =>
      '<p>Full notes for $episodeId.</p>';

  final marks = <({int id, bool played, bool upToHere})>[];

  @override
  void markPlayed(
    PodcastEpisode episode, {
    required bool played,
    bool upToHere = false,
  }) => marks.add((id: episode.id, played: played, upToHere: upToHere));
}

/// Gains a podcast after its first read, as when one is subscribed to from a
/// shared link while the section is open.
class _GrowingPodcastService extends _FakePodcastService {
  int fetches = 0;

  @override
  Future<List<PodcastSubscription>> fetchSubscriptions() async {
    fetches++;
    return [
      ...await super.fetchSubscriptions(),
      if (fetches > 1) const PodcastSubscription(id: 50, title: 'Shared One'),
    ];
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const secureStorage = MethodChannel(
    'plugins.it_nomads.com/flutter_secure_storage',
  );

  setUpAll(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorage, (call) async => null);
  });

  tearDown(() => PrefsService.instance.setPodcastsAsGrid(true));

  Future<void> pumpSection(WidgetTester tester, _FakePodcastService service) {
    final controller = PodcastsController(service: service);
    addTearDown(controller.dispose);
    return tester.pumpWidget(
      wrapForTest(
        PodcastsSectionView(
          scrollController: ScrollController(),
          controller: controller,
        ),
      ),
    );
  }

  testWidgets('the section shows continue, then favourites first', (
    tester,
  ) async {
    await pumpSection(tester, _FakePodcastService());
    await tester.pumpAndSettle();

    expect(find.text('Continue listening'), findsOneWidget);
    expect(find.text('Halfway There'), findsOneWidget);
    expect(find.text('30 min left'), findsOneWidget);
    // Not started, so not something to continue.
    expect(find.text('Fresh Episode'), findsNothing);

    expect(find.text('Subscriptions'), findsOneWidget);
    final loved = tester.getTopLeft(find.text('Loved Podcast').last);
    final plain = tester.getTopLeft(find.text('Plain Podcast'));
    expect(
      loved.dx < plain.dx || loved.dy < plain.dy,
      isTrue,
      reason: 'the favourite comes first',
    );
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);
  });

  testWidgets('a notification about a podcast opens its page', (tester) async {
    final link = ValueNotifier<DeepLink?>(
      const DeepLink(
        section: NavSection.podcasts,
        objectType: kPodcastLinkType,
        objectId: '2',
      ),
    );
    addTearDown(link.dispose);
    final controller = PodcastsController(service: _FakePodcastService());
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      wrapForTest(
        PodcastsSectionView(
          scrollController: ScrollController(),
          controller: controller,
          deepLink: link,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<PodcastView>(find.byType(PodcastView)).subscription.id,
      2,
    );
    expect(link.value, isNull);
  });

  testWidgets('a link to a podcast no longer subscribed to is dropped', (
    tester,
  ) async {
    final link = ValueNotifier<DeepLink?>(
      const DeepLink(
        section: NavSection.podcasts,
        objectType: kPodcastLinkType,
        objectId: '99',
      ),
    );
    addTearDown(link.dispose);
    final controller = PodcastsController(service: _FakePodcastService());
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      wrapForTest(
        PodcastsSectionView(
          scrollController: ScrollController(),
          controller: controller,
          deepLink: link,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(PodcastView), findsNothing);
    expect(link.value, isNull);
  });

  testWidgets('a link to a podcast subscribed to since the lists were read '
      'reads them again and opens it', (tester) async {
    final service = _GrowingPodcastService();
    final controller = PodcastsController(service: service);
    addTearDown(controller.dispose);
    final link = ValueNotifier<DeepLink?>(null);
    addTearDown(link.dispose);
    await tester.pumpWidget(
      wrapForTest(
        PodcastsSectionView(
          scrollController: ScrollController(),
          controller: controller,
          deepLink: link,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(service.fetches, 1);

    link.value = const DeepLink(
      section: NavSection.podcasts,
      objectType: kPodcastLinkType,
      objectId: '50',
    );
    await tester.pumpAndSettle();

    expect(service.fetches, 2);
    expect(
      tester.widget<PodcastView>(find.byType(PodcastView)).subscription.id,
      50,
    );
    expect(link.value, isNull);
  });

  testWidgets('the section lists podcasts as rows in list mode', (
    tester,
  ) async {
    await PrefsService.instance.setPodcastsAsGrid(false);
    await pumpSection(tester, _FakePodcastService());
    await tester.pumpAndSettle();

    expect(find.byType(ListTile), findsNWidgets(2));
    expect(find.text('Someone'), findsOneWidget);
  });

  testWidgets('the podcast page shows episodes with their state', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final service = _FakePodcastService();
    final subscription = (await service.fetchSubscriptions()).last;
    await tester.pumpWidget(
      wrapForTest(PodcastView(subscription: subscription, service: service)),
    );
    await tester.pumpAndSettle();

    expect(find.text('A show you love.'), findsOneWidget);
    expect(find.text('3 episodes'), findsOneWidget);
    expect(find.text('Newest One'), findsOneWidget);
    expect(find.text('Saved on server'), findsOneWidget);
    expect(find.text('Played'), findsOneWidget);
    expect(find.textContaining('30 min left'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    final newest = tester.getTopLeft(find.text('Newest One')).dy;
    final oldest = tester.getTopLeft(find.text('Old Finished')).dy;
    expect(newest, lessThan(oldest));

    await tester.tap(find.text('Hide played episodes'));
    await tester.pumpAndSettle();

    expect(find.text('Old Finished'), findsNothing);
    expect(find.text('2 episodes'), findsOneWidget);
    expect(service.settingsCalls.single.hidePlayed, isTrue);

    await tester.tap(find.text('Oldest first'));
    await tester.pumpAndSettle();

    final halfway = tester.getTopLeft(find.text('Halfway There')).dy;
    expect(halfway, lessThan(tester.getTopLeft(find.text('Newest One')).dy));
    expect(service.settingsCalls.last.order, EpisodeOrder.oldest);
  });

  testWidgets('tapping an episode opens its show notes', (tester) async {
    final service = _FakePodcastService();
    final subscription = (await service.fetchSubscriptions()).last;
    await tester.pumpWidget(
      wrapForTest(PodcastView(subscription: subscription, service: service)),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Newest One'));
    await tester.pumpAndSettle();

    expect(find.text('Show notes'), findsOneWidget);
    expect(find.text('Full notes for 21.'), findsOneWidget);
  });

  group('an episode\'s menu offers played marks', () {
    Future<_FakePodcastService> openMenu(
      WidgetTester tester,
      String title,
    ) async {
      tester.view.physicalSize = const Size(800, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final service = _FakePodcastService();
      final subscription = (await service.fetchSubscriptions()).last;
      await tester.pumpWidget(
        wrapForTest(PodcastView(subscription: subscription, service: service)),
      );
      await tester.pumpAndSettle();
      await tester.longPress(find.text(title));
      await tester.pumpAndSettle();
      return service;
    }

    testWidgets('an unplayed one can be marked played', (tester) async {
      final service = await openMenu(tester, 'Newest One');

      expect(find.text('Mark as played'), findsOneWidget);
      expect(find.text('Mark as played up to here'), findsOneWidget);
      expect(find.text('Mark as unplayed'), findsNothing);

      await tester.tap(find.text('Mark as played'));
      await tester.pumpAndSettle();
      expect(service.marks.single, (id: 21, played: true, upToHere: false));
    });

    testWidgets('a played one can be marked unplayed', (tester) async {
      final service = await openMenu(tester, 'Old Finished');

      expect(find.text('Mark as played'), findsNothing);
      expect(find.text('Mark as played up to here'), findsOneWidget);
      expect(find.text('Mark as unplayed'), findsOneWidget);

      await tester.tap(find.text('Mark as unplayed'));
      await tester.pumpAndSettle();
      expect(service.marks.single, (id: 19, played: false, upToHere: false));
    });

    testWidgets('one partway through can be started over', (tester) async {
      final service = await openMenu(tester, 'Halfway There');

      expect(find.text('Mark as played'), findsOneWidget);
      expect(find.text('Mark as unplayed'), findsOneWidget);

      await tester.tap(find.text('Mark as unplayed'));
      await tester.pumpAndSettle();
      expect(service.marks.single, (id: 20, played: false, upToHere: false));
    });

    testWidgets('up to here marks the earlier ones too', (tester) async {
      final service = await openMenu(tester, 'Halfway There');

      await tester.tap(find.text('Mark as played up to here'));
      await tester.pumpAndSettle();
      expect(service.marks.single, (id: 20, played: true, upToHere: true));
    });
  });
}
