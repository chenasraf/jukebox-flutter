import 'package:flutter_test/flutter_test.dart';
import 'package:jukebox/views/share/share_link_view.dart';
import 'package:jukebox/views/share/shared_link_kind.dart';

void main() {
  void expectKind(SharedLinkKind kind, List<String> links) {
    for (final link in links) {
      expect(classifySharedLink(Uri.parse(link)), kind, reason: link);
    }
  }

  test('YouTube videos in every shape the apps share them', () {
    expectKind(SharedLinkKind.youtubeVideo, [
      'https://www.youtube.com/watch?v=dQw4w9WgXcQ',
      'https://youtube.com/watch?v=dQw4w9WgXcQ&t=42s',
      'https://m.youtube.com/watch?v=dQw4w9WgXcQ&feature=share',
      'https://www.youtube.com/watch?v=dQw4w9WgXcQ&list=PL123&index=2',
      'https://youtu.be/dQw4w9WgXcQ',
      'https://youtu.be/dQw4w9WgXcQ?si=AbCdEf123',
      'https://www.youtube.com/shorts/abcdEFGhij0',
      'https://youtube.com/live/abcdEFGhij0?feature=share',
      'https://www.youtube.com/embed/dQw4w9WgXcQ',
      'https://www.youtube-nocookie.com/embed/dQw4w9WgXcQ',
      'https://music.youtube.com/watch?v=dQw4w9WgXcQ&si=xyz',
      'HTTPS://WWW.YOUTUBE.COM/watch?v=dQw4w9WgXcQ',
    ]);
  });

  test('YouTube channels by handle, id, custom name, user and feed', () {
    expectKind(SharedLinkKind.youtubeChannel, [
      'https://www.youtube.com/@LinusTechTips',
      'https://youtube.com/@LinusTechTips/videos',
      'https://m.youtube.com/@someone?si=abc',
      'https://www.youtube.com/channel/UCXuqSBlHAE6Xw-yeJA0Tunw',
      'https://music.youtube.com/channel/UCXuqSBlHAE6Xw-yeJA0Tunw',
      'https://www.youtube.com/c/LinusTechTips',
      'https://www.youtube.com/user/LinusTechTips',
      'https://www.youtube.com/feeds/videos.xml?channel_id=UCXuqSBlHAE6Xw',
    ]);
  });

  test('YouTube playlists', () {
    expectKind(SharedLinkKind.youtubePlaylist, [
      'https://www.youtube.com/playlist?list=PLFgquLnL59alCl_2TQvOiD5Vgm1hCaGSI',
      'https://music.youtube.com/playlist?list=OLAK5uy_abc',
      'https://www.youtube.com/watch?list=PL123',
    ]);
  });

  test('YouTube pages that are none of those', () {
    expectKind(SharedLinkKind.unsupported, [
      'https://www.youtube.com/',
      'https://www.youtube.com/feed/subscriptions',
      'https://www.youtube.com/results?search_query=jazz',
      'https://www.youtube.com/watch',
      'https://www.youtube.com/playlist',
      'https://youtu.be/',
      'https://music.youtube.com/browse/MPREb_abc',
    ]);
  });

  test('podcast feeds, query strings included, and directory links', () {
    expectKind(SharedLinkKind.podcast, [
      'https://feeds.megaphone.fm/darknetdiaries',
      'https://feeds.simplecast.com/54nAGcIl',
      'https://feed.podbean.com/someshow/feed.xml',
      'https://rss.art19.com/the-daily',
      'https://anchor.fm/s/abc123/podcast/rss',
      'https://example.com/podcast.xml',
      'https://example.com/show/feed.rss?token=secret&ref=share',
      'https://example.com/feed/podcast/',
      'https://example.com/index.php?format=rss',
      'https://www.omnycontent.com/d/playlist/abc/def/ghi/podcast.rss',
      'https://traffic.libsyn.com/someshow',
      'https://example.org/blog/atom.atom',
      'https://podcasts.apple.com/us/podcast/the-daily/id1200361736',
      'https://podcasts.apple.com/us/podcast/the-daily/id1200361736?i=1000650000',
      'https://itunes.apple.com/us/podcast/id1200361736',
      'https://overcast.fm/itunes1200361736',
      'https://pca.st/podcast/abc',
    ]);
  });

  test('radio streams by playlist, audio file, host or port', () {
    expectKind(SharedLinkKind.radioStream, [
      'https://example.com/station.m3u',
      'http://example.com/listen.pls',
      'https://example.com/live/playlist.m3u8',
      'https://example.com/radio.asx',
      'https://example.com/radio.xspf',
      'https://stream.example.com/radio',
      'https://playerservices.streamtheworld.com/api/livestream-redirect/KFOG.mp3',
      'https://stream.zeno.fm/abc123',
      'https://example.com/radio/live.aac',
      'https://example.com/stream.ogg',
      'http://198.51.100.4:8000/live',
      'http://example.net:8010/;',
      'https://icecast.example.org/jazz',
    ]);
  });

  test('anything else is a link Jukebox cannot use', () {
    expectKind(SharedLinkKind.unsupported, [
      'https://example.com/',
      'https://en.wikipedia.org/wiki/Podcast',
      'https://open.spotify.com/show/2MAi0BvDc6GTFvKFPXnkCL',
      'https://twitter.com/someone/status/1',
      'ftp://example.com/feed.xml',
      'mailto:someone@example.com',
      'jukebox://watch-setup',
    ]);
  });

  test('the link is read out of shared text around it', () {
    expect(
      linkInText('Check this out: https://youtu.be/abc?si=x via the app'),
      Uri.parse('https://youtu.be/abc?si=x'),
    );
    expect(linkInText('no links here'), isNull);
  });
}
