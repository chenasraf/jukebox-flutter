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
      ]);
      // After the audiobooks, wherever the user put them.
      expect(decodeNavOrder('audiobooks,podcasts'), [
        NavSection.audiobooks,
        NavSection.music,
        NavSection.podcasts,
      ]);
    },
  );

  test('a reordered navigation reads back as saved', () {
    final order = [
      NavSection.music,
      NavSection.audiobooks,
      NavSection.podcasts,
    ];
    expect(decodeNavOrder(encodeNavOrder(order)), order);
    expect(decodeNavDisabled('audiobooks,nope'), {NavSection.audiobooks});
  });
}
