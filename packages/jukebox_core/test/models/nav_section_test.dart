import 'package:flutter_test/flutter_test.dart';
import 'package:jukebox_core/models/nav_section.dart';

void main() {
  test('every section round-trips through its id', () {
    for (final section in NavSection.values) {
      expect(NavSection.fromId(section.id), section);
    }
    expect(NavSection.fromId('unknown'), isNull);
    expect(NavSection.fromId(null), isNull);
  });

  test('a missing or empty order decodes to the default', () {
    expect(decodeNavOrder(null), kDefaultNavOrder);
    expect(decodeNavOrder(''), kDefaultNavOrder);
  });

  test('unknown and repeated ids are dropped from an order', () {
    expect(decodeNavOrder('gone,home,home'), [NavSection.home]);
  });

  test('an order with sections missing gains them back', () {
    expect(decodeNavOrder('gone'), kDefaultNavOrder);
  });

  test('an order round-trips through its encoding', () {
    expect(decodeNavOrder(encodeNavOrder(kDefaultNavOrder)), kDefaultNavOrder);
  });

  test('the hidden set drops unknown ids and round-trips', () {
    expect(decodeNavDisabled('home,gone'), {NavSection.home});
    expect(decodeNavDisabled(encodeNavDisabled({NavSection.home})), {
      NavSection.home,
    });
    expect(decodeNavDisabled(null), isEmpty);
  });
}
