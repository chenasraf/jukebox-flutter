import 'package:flutter_test/flutter_test.dart';
import 'package:jukebox_core/utils/html_text.dart';

void main() {
  test('keeps paragraphs and line breaks', () {
    expect(
      htmlToPlainText('<p>First.</p><p>Second<br>line.</p>'),
      'First.\n\nSecond\nline.',
    );
  });

  test('bullets list items', () {
    expect(
      htmlToPlainText('<ul><li>One</li><li>Two</li></ul>'),
      '• One\n\n• Two',
    );
  });

  test('keeps a link address beside its text', () {
    expect(
      htmlToPlainText('See <a href="https://example.com/x">the site</a>.'),
      'See the site (https://example.com/x).',
    );
    expect(
      htmlToPlainText('<a href="https://example.com">https://example.com</a>'),
      'https://example.com',
    );
  });

  test('decodes entities', () {
    expect(
      htmlToPlainText('Tom &amp; Jerry &#8212; &#x2019;s &quot;show&quot;'),
      'Tom & Jerry — ’s "show"',
    );
  });

  test('drops scripts, styles and other tags', () {
    expect(
      htmlToPlainText(
        '<style>p{}</style><script>x()</script><b>Bold</b> <i>text</i>',
      ),
      'Bold text',
    );
  });

  test('leaves plain text as it is', () {
    expect(htmlToPlainText('Just words.'), 'Just words.');
  });
}
