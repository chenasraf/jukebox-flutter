import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:jukebox_core/models/podcast.dart';

/// A subscription as `GET /podcasts/subscriptions` returns it.
const _subscriptionJson = '''
{
  "id": 7,
  "subscription_id": null,
  "title": "Darknet Diaries",
  "author": "Jack Rhysider",
  "description": "<p>True stories from the dark side of the Internet.</p>",
  "url": "https://feeds.example/darknet.xml",
  "user_id": "ada",
  "subscribed": true,
  "image": "https://cloud.example/ocs/v2.php/apps/jukebox/api/podcasts/subscriptions/7/cover?v=0123456789ab",
  "updated": "2026-12-01T10:00:00+00:00",
  "episode_order": "oldest",
  "last_fetched_at": 1767000000,
  "last_fetch_error": null,
  "auto_download": false,
  "keep_latest": 0,
  "skip_intro": 0,
  "notify_new_episodes": true,
  "favorited": true,
  "groups": ["Tech"],
  "hide_played": true
}
''';

/// An episode as `GET /podcasts/subscriptions/{id}/episodes` returns it.
const _episodeJson = '''
{
  "played": false,
  "position": 600,
  "last_played_at": 1767100000,
  "id": 42,
  "action_id": null,
  "subscription_id": 7,
  "title": "Ep 1: The Phreaks",
  "guid": "abc-1",
  "pub_date": "2026-11-20T08:30:00+00:00",
  "duration": 3600,
  "media_url": "https://media.example/ep1.mp3",
  "description": "A summary of the episode.",
  "user_id": "ada",
  "image": "https://cloud.example/ocs/v2.php/apps/jukebox/api/podcasts/subscriptions/7/cover?v=0123456789ab",
  "podcast_title": "Darknet Diaries",
  "downloaded": true
}
''';

PodcastEpisode _episode({
  int id = 1,
  bool played = false,
  int? position,
  int? duration = 1000,
  int? lastPlayedAt,
  DateTime? pubDate,
}) => PodcastEpisode(
  id: id,
  played: played,
  position: position,
  duration: duration,
  lastPlayedAt: lastPlayedAt,
  pubDate: pubDate,
);

void main() {
  group('PodcastSubscription.fromJson', () {
    test('reads the server shape', () {
      final sub = PodcastSubscription.fromJson(
        jsonDecode(_subscriptionJson) as Map<String, dynamic>,
      );

      expect(sub.id, 7);
      expect(sub.title, 'Darknet Diaries');
      expect(sub.author, 'Jack Rhysider');
      expect(sub.url, 'https://feeds.example/darknet.xml');
      expect(sub.image, contains('/subscriptions/7/cover?v='));
      expect(sub.episodeOrder, EpisodeOrder.oldest);
      expect(sub.favorited, isTrue);
      expect(sub.hidePlayed, isTrue);
      expect(sub.groups, ['Tech']);
    });

    test('defaults what a feed not read yet leaves out', () {
      final sub = PodcastSubscription.fromJson({
        'id': 3,
        'title': null,
        'url': 'https://feeds.example/new.xml',
        'image': null,
        'episode_order': 'newest',
        'favorited': false,
        'groups': [],
        'hide_played': false,
      });

      expect(sub.displayTitle, 'https://feeds.example/new.xml');
      expect(sub.image, isNull);
      expect(sub.episodeOrder, EpisodeOrder.newest);
      expect(sub.favorited, isFalse);
    });

    test('round-trips through the cache encoding', () {
      final sub = PodcastSubscription.fromJson(
        jsonDecode(_subscriptionJson) as Map<String, dynamic>,
      );
      final again = PodcastSubscription.fromJson(
        jsonDecode(jsonEncode(sub.toJson())) as Map<String, dynamic>,
      );

      expect(again.id, sub.id);
      expect(again.title, sub.title);
      expect(again.image, sub.image);
      expect(again.episodeOrder, sub.episodeOrder);
      expect(again.favorited, sub.favorited);
      expect(again.hidePlayed, sub.hidePlayed);
      expect(again.groups, sub.groups);
    });
  });

  group('PodcastEpisode.fromJson', () {
    test('reads the server shape', () {
      final ep = PodcastEpisode.fromJson(
        jsonDecode(_episodeJson) as Map<String, dynamic>,
      );

      expect(ep.id, 42);
      expect(ep.subscriptionId, 7);
      expect(ep.title, 'Ep 1: The Phreaks');
      expect(ep.pubDate, DateTime.utc(2026, 11, 20, 8, 30));
      expect(ep.duration, 3600);
      expect(ep.position, 600);
      expect(ep.lastPlayedAt, 1767100000);
      expect(ep.played, isFalse);
      expect(ep.downloaded, isTrue);
      expect(ep.podcastTitle, 'Darknet Diaries');
      expect(ep.description, 'A summary of the episode.');
    });

    test('takes a never-played episode with nulls', () {
      final ep = PodcastEpisode.fromJson({
        'id': 5,
        'played': false,
        'position': null,
        'last_played_at': null,
        'pub_date': null,
        'duration': null,
        'downloaded': false,
      });

      expect(ep.position, isNull);
      expect(ep.pubDate, isNull);
      expect(ep.inProgress, isFalse);
      expect(ep.progress, isNull);
    });

    test('round-trips through the cache encoding', () {
      final ep = PodcastEpisode.fromJson(
        jsonDecode(_episodeJson) as Map<String, dynamic>,
      );
      final again = PodcastEpisode.fromJson(
        jsonDecode(jsonEncode(ep.toJson())) as Map<String, dynamic>,
      );

      expect(again.id, ep.id);
      expect(again.pubDate, ep.pubDate);
      expect(again.position, ep.position);
      expect(again.duration, ep.duration);
      expect(again.lastPlayedAt, ep.lastPlayedAt);
      expect(again.downloaded, ep.downloaded);
      expect(again.podcastTitle, ep.podcastTitle);
    });
  });

  group('progress', () {
    test('a started, unfinished episode is in progress', () {
      final ep = _episode(position: 250, duration: 1000);

      expect(ep.inProgress, isTrue);
      expect(ep.progress, 0.25);
      expect(ep.remainingSeconds, 750);
    });

    test('a played episode has no progress, wherever it stopped', () {
      final ep = _episode(played: true, position: 990, duration: 1000);

      expect(ep.inProgress, isFalse);
      expect(ep.progress, isNull);
      expect(ep.remainingSeconds, isNull);
    });

    test('an episode at position 0 is not started', () {
      final ep = _episode(position: 0);

      expect(ep.inProgress, isFalse);
      expect(ep.progress, isNull);
    });

    test('an unknown length leaves progress and time left unknown', () {
      final ep = _episode(position: 300, duration: null);

      expect(ep.inProgress, isTrue);
      expect(ep.progress, isNull);
      expect(ep.remainingSeconds, isNull);
    });

    test('a position past the length reads as the end', () {
      final ep = _episode(position: 1200, duration: 1000);

      expect(ep.progress, 1.0);
      expect(ep.remainingSeconds, 0);
    });
  });

  group('selectContinueEpisodes', () {
    test('keeps the episodes in progress, newest activity first', () {
      final picked = selectContinueEpisodes([
        _episode(id: 1, position: 10, lastPlayedAt: 100),
        _episode(id: 2),
        _episode(id: 3, position: 10, lastPlayedAt: 300),
        _episode(id: 4, played: true, position: 1000, lastPlayedAt: 400),
        _episode(id: 5, position: 0, lastPlayedAt: 500),
        _episode(id: 6, position: 10, lastPlayedAt: 200),
      ]);

      expect(picked.map((e) => e.id), [3, 6, 1]);
    });

    test('is empty when nothing is in progress', () {
      expect(selectContinueEpisodes([_episode(), _episode(id: 2)]), isEmpty);
    });
  });

  group('sortSubscriptions', () {
    test('puts favourites first, keeping the server order otherwise', () {
      const subs = [
        PodcastSubscription(id: 1),
        PodcastSubscription(id: 2, favorited: true),
        PodcastSubscription(id: 3),
        PodcastSubscription(id: 4, favorited: true),
      ];

      expect(sortSubscriptions(subs).map((s) => s.id), [2, 4, 1, 3]);
    });
  });

  group('orderEpisodes', () {
    final eps = [
      _episode(id: 1, pubDate: DateTime.utc(2026, 1, 1)),
      _episode(id: 2, pubDate: DateTime.utc(2026, 3, 1)),
      _episode(id: 3, pubDate: DateTime.utc(2026, 2, 1)),
      _episode(id: 4, pubDate: DateTime.utc(2026, 2, 1)),
    ];

    test('lists newest first', () {
      expect(orderEpisodes(eps, EpisodeOrder.newest).map((e) => e.id), [
        2,
        3,
        4,
        1,
      ]);
    });

    test('lists oldest first', () {
      expect(orderEpisodes(eps, EpisodeOrder.oldest).map((e) => e.id), [
        1,
        3,
        4,
        2,
      ]);
    });
  });
}
