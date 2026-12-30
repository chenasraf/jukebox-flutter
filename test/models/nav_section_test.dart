import 'package:flutter_test/flutter_test.dart';
import 'package:jukebox_core/models/nav_section.dart';

void main() {
  test(
    'an order saved before a section existed gains it beside its neighbour',
    () {
      expect(decodeNavOrder('podcasts'), [
        NavSection.podcasts,
        NavSection.audiobooks,
        NavSection.music,
        NavSection.videos,
        NavSection.radio,
        NavSection.playlists,
      ]);
      // After the audiobooks, wherever the user put them.
      expect(decodeNavOrder('audiobooks,podcasts'), [
        NavSection.audiobooks,
        NavSection.music,
        NavSection.videos,
        NavSection.radio,
        NavSection.playlists,
        NavSection.podcasts,
      ]);
      // After the music, wherever the user put it.
      expect(decodeNavOrder('music,podcasts,audiobooks'), [
        NavSection.music,
        NavSection.videos,
        NavSection.radio,
        NavSection.playlists,
        NavSection.podcasts,
        NavSection.audiobooks,
      ]);
      // Saved before there were Videos and Radio sections: after the music.
      expect(decodeNavOrder('playlists,music,podcasts,audiobooks'), [
        NavSection.playlists,
        NavSection.music,
        NavSection.videos,
        NavSection.radio,
        NavSection.podcasts,
        NavSection.audiobooks,
      ]);
    },
  );

  test('a reordered navigation reads back as saved', () {
    final order = [
      NavSection.playlists,
      NavSection.videos,
      NavSection.radio,
      NavSection.music,
      NavSection.audiobooks,
      NavSection.podcasts,
    ];
    expect(decodeNavOrder(encodeNavOrder(order)), order);
    expect(decodeNavDisabled('audiobooks,nope'), {NavSection.audiobooks});
  });
}
