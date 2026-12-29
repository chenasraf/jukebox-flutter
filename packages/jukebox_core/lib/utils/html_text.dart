final _blockEnd = RegExp(
  r'</(p|div|li|h[1-6]|blockquote|tr|ul|ol)\s*>',
  caseSensitive: false,
);
final _lineBreak = RegExp(r'<br\s*/?>', caseSensitive: false);
final _listItem = RegExp(r'<li\b[^>]*>', caseSensitive: false);
final _anchor = RegExp(
  r'''<a\b[^>]*?href\s*=\s*["']([^"']*)["'][^>]*>(.*?)</a\s*>''',
  caseSensitive: false,
  dotAll: true,
);
final _hidden = RegExp(
  r'<(script|style)\b[^>]*>.*?</\1\s*>',
  caseSensitive: false,
  dotAll: true,
);
final _tag = RegExp(r'<[^>]+>');
final _entity = RegExp(r'&(#x[0-9a-fA-F]+|#\d+|[a-zA-Z]+);');
final _spaces = RegExp(r'[ \t ]+');
final _blankLines = RegExp(r'\n\s*\n\s*(\n\s*)+');

const _named = {
  'amp': '&',
  'lt': '<',
  'gt': '>',
  'quot': '"',
  'apos': "'",
  'nbsp': ' ',
  'ndash': '–',
  'mdash': '—',
  'hellip': '…',
  'lsquo': '‘',
  'rsquo': '’',
  'ldquo': '“',
  'rdquo': '”',
  'copy': '©',
  'reg': '®',
  'trade': '™',
  'bull': '•',
};

/// Show notes as readable plain text: paragraphs and line breaks kept, list
/// items bulleted, a link's address kept beside its text so it stays
/// tappable, and every other tag dropped.
///
/// Feeds send notes as HTML of every quality, so this aims to read well
/// rather than to be a faithful rendering.
String htmlToPlainText(String html) {
  var text = html.replaceAll(_hidden, '');
  text = text.replaceAllMapped(_anchor, (match) {
    final href = match.group(1)!.trim();
    final label = match.group(2)!.replaceAll(_tag, '').trim();
    if (href.isEmpty || label == href || !href.startsWith('http')) {
      return label;
    }
    return label.isEmpty ? href : '$label ($href)';
  });
  text = text
      .replaceAll(_lineBreak, '\n')
      .replaceAll(_listItem, '\n• ')
      .replaceAll(_blockEnd, '\n\n')
      .replaceAll(_tag, '');
  text = text.replaceAllMapped(_entity, (match) {
    final body = match.group(1)!;
    if (body.startsWith('#x') || body.startsWith('#X')) {
      final code = int.tryParse(body.substring(2), radix: 16);
      return code == null ? match.group(0)! : String.fromCharCode(code);
    }
    if (body.startsWith('#')) {
      final code = int.tryParse(body.substring(1));
      return code == null ? match.group(0)! : String.fromCharCode(code);
    }
    return _named[body.toLowerCase()] ?? match.group(0)!;
  });
  text = text
      .split('\n')
      .map((line) => line.replaceAll(_spaces, ' ').trim())
      .join('\n')
      .replaceAll(_blankLines, '\n\n');
  return text.trim();
}
