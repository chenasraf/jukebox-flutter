import 'package:flutter_test/flutter_test.dart';
import 'package:jukebox/views/share/shared_link_kind.dart';
import 'package:jukebox/views/videos/youtube_link.dart';
import 'package:jukebox_core/models/youtube.dart';

import '../helpers/youtube_fixtures.dart';

void main() {
  group('a YouTube video', () {
    test('reads every field the server sends, and writes them back', () {
      final json = youTubeVideoJson(
        5,
        videoId: 'dQw4w9WgXcQ',
        title: 'A talk',
        position: 30,
        watchedAt: 1700000100,
        channel: 2,
        published: 1690000000,
        thumbnail: 'https://i.ytimg.com/vi/dQw4w9WgXcQ/hqdefault.jpg',
      );
      final video = YouTubeVideo.fromJson(json);
      expect(video.id, 5);
      expect(video.videoId, 'dQw4w9WgXcQ');
      expect(video.title, 'A talk');
      expect(video.channelName, 'Talks');
      expect(video.duration, 600);
      expect(video.position, 30);
      expect(video.watchedAt, 1700000100);
      expect(video.channel, 2);
      expect(video.published, 1690000000);
      expect(video.thumbnail, contains('ytimg'));
      expect(YouTubeVideo.fromJson(video.toJson()), video);
    });

    test('without a title shows YouTube\'s id; without a url makes one', () {
      final video = YouTubeVideo.fromJson({'id': 1, 'videoId': 'abcdefghijk'});
      expect(video.displayTitle, 'abcdefghijk');
      expect(video.url, 'https://www.youtube.com/watch?v=abcdefghijk');
      expect(video.duration, isNull);
      expect(video.channel, isNull);
    });

    test('is new when it came from a channel and was never played, as the '
        'web marks it', () {
      expect(ytVideo(1, channel: 3).isNew, isTrue);
      expect(ytVideo(1, channel: 3, watchedAt: 5).isNew, isFalse);
      expect(ytVideo(1).isNew, isFalse, reason: 'saved on its own');
      expect(ytVideo(1, channel: 3, position: 20, watchedAt: 5).isNew, isFalse);
    });

    test('watched, in progress, and how far through', () {
      final started = ytVideo(1, position: 150, watchedAt: 9);
      expect(started.inProgress, isTrue);
      expect(started.watched, isFalse);
      expect(started.progress, 0.25);
      final done = ytVideo(1, watchedAt: 9);
      expect(done.watched, isTrue);
      expect(done.progress, isNull);
      expect(ytVideo(1).watched, isFalse);
      expect(ytVideo(1, position: 10, duration: null).progress, isNull);
    });

    test('takes a new place, and the length the player gives', () {
      final moved = ytVideo(
        1,
        duration: null,
      ).withPosition(40, at: 99, duration: 300);
      expect(moved.position, 40);
      expect(moved.watchedAt, 99);
      expect(moved.duration, 300);
      expect(ytVideo(1, position: 40).withPosition(null).position, isNull);
    });
  });

  group('a YouTube channel', () {
    test('reads every field the server sends', () {
      final channel = YouTubeChannel.fromJson(
        youTubeChannelJson(4, notify: true, lastError: 'Not found'),
      );
      expect(channel.id, 4);
      expect(channel.channelId, startsWith('UC'));
      expect(channel.title, 'Channel 4');
      expect(channel.notifyNewVideos, isTrue);
      expect(channel.lastError, 'Not found');
      expect(channel.lastChecked, 1700000500);
      expect(channel.withNotify(false).notifyNewVideos, isFalse);
      expect(
        YouTubeChannel.fromJson({'id': 1, 'channelId': 'UCx'}).displayTitle,
        'UCx',
      );
    });
  });

  group('the YouTube tab', () {
    test('continues the started ones, last watched first, and lists every '
        'video in the server\'s order', () {
      final library = YouTubeLibrary.of([
        ytVideo(1, position: 10, watchedAt: 100),
        ytVideo(2),
        ytVideo(3, position: 10, watchedAt: 300),
      ]);
      expect(library.continueWatching.map((v) => v.id), [3, 1]);
      expect(library.videos.map((v) => v.id), [1, 2, 3]);
      expect(YouTubeLibrary.of(const []).isEmpty, isTrue);
    });

    test('a channel\'s videos come newest first, its new ones counted', () {
      final videos = sampleYouTube();
      expect(channelVideos(videos, 1).map((v) => v.id), [11, 10]);
      expect(newVideoCount(videos, 1), 2);
      expect(newVideoCount(videos, 2), 1);
      expect(newVideoCount(videos, 9), 0);
    });
  });

  group('a link typed into the add dialog', () {
    test('names a video', () {
      for (final text in [
        'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
        'youtu.be/dQw4w9WgXcQ',
        'https://m.youtube.com/shorts/dQw4w9WgXcQ',
        'dQw4w9WgXcQ',
        '  https://youtube.com/live/abc  ',
      ]) {
        expect(
          classifyYouTubeInput(text),
          SharedLinkKind.youtubeVideo,
          reason: text,
        );
      }
    });

    test('names a channel', () {
      for (final text in [
        'https://www.youtube.com/@somebody',
        '@somebody',
        'UCabcdefghijklmnopqrstuv',
        'https://www.youtube.com/channel/UCabcdefghijklmnopqrstuv',
        'https://www.youtube.com/feeds/videos.xml?channel_id=UCx',
      ]) {
        expect(
          classifyYouTubeInput(text),
          SharedLinkKind.youtubeChannel,
          reason: text,
        );
      }
    });

    test('names a playlist, which the server can\'t take', () {
      expect(
        classifyYouTubeInput('https://www.youtube.com/playlist?list=PL1'),
        SharedLinkKind.youtubePlaylist,
      );
    });

    test('names nothing', () {
      for (final text in ['', '   ', 'https://example.com/x', 'hello there']) {
        expect(classifyYouTubeInput(text), isNull, reason: text);
      }
    });
  });
}
