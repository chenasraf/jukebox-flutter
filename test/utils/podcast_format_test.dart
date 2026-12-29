import 'package:flutter_test/flutter_test.dart';
import 'package:jukebox/utils/podcast_format.dart';
import 'package:jukebox_core/models/podcast.dart';

void main() {
  group('formatListeningTime', () {
    test('rounds to the minute', () {
      expect(formatListeningTime(60), '1 min');
      expect(formatListeningTime(89), '1 min');
      expect(formatListeningTime(90), '2 min');
      expect(formatListeningTime(45 * 60), '45 min');
    });

    test('names hours, and minutes when there are any', () {
      expect(formatListeningTime(3600), '1 h');
      expect(formatListeningTime(3600 + 5 * 60), '1 h 5 min');
      expect(formatListeningTime(2 * 3600 + 59 * 60 + 40), '3 h');
    });

    test('says so under a minute', () {
      expect(formatListeningTime(0), 'Under a minute');
      expect(formatListeningTime(59), 'Under a minute');
    });
  });

  group('formatTimeLeft', () {
    test('says how long is left of an episode in progress', () {
      const ep = PodcastEpisode(id: 1, position: 600, duration: 3600);
      expect(formatTimeLeft(ep), '50 min left');
    });

    test('says nothing for an episode not in progress', () {
      expect(formatTimeLeft(const PodcastEpisode(id: 1, duration: 3600)), null);
      expect(
        formatTimeLeft(
          const PodcastEpisode(
            id: 1,
            played: true,
            position: 3600,
            duration: 3600,
          ),
        ),
        null,
      );
    });

    test('says nothing when the length is unknown', () {
      expect(formatTimeLeft(const PodcastEpisode(id: 1, position: 60)), null);
    });
  });

  group('formatEpisodeDate', () {
    test('leaves the year out this year only', () {
      final now = DateTime(2026, 12, 29);
      expect(formatEpisodeDate(DateTime(2026, 3, 4), now: now), 'Mar 4');
      expect(formatEpisodeDate(DateTime(2025, 3, 4), now: now), 'Mar 4, 2025');
    });
  });
}
