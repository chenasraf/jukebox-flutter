import 'dart:convert';
import 'dart:io';

/// The folder an account's downloads live in, named after its account key
/// with anything a file system might refuse swapped out.
String accountFolderName(String accountKey) {
  final safe = accountKey.replaceAll(RegExp(r'[^A-Za-z0-9._-]+'), '_');
  // Two keys that sanitise alike ("a/b" and "a_b") still get folders apart.
  return '${safe.length > 80 ? safe.substring(0, 80) : safe}-${stableHash(accountKey)}';
}

/// A short hash of [text] that is the same on every run and every platform,
/// unlike [String.hashCode], for naming files after what they hold.
String stableHash(String text) {
  // 32-bit FNV-1a.
  var hash = 0x811c9dc5;
  for (final byte in utf8.encode(text)) {
    hash ^= byte;
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return hash.toRadixString(16).padLeft(8, '0');
}

const _extensions = {
  'audio/mpeg': 'mp3',
  'audio/mp3': 'mp3',
  'audio/mpeg3': 'mp3',
  'audio/x-mpeg': 'mp3',
  'audio/mp4': 'm4a',
  'audio/x-m4a': 'm4a',
  'audio/m4a': 'm4a',
  'audio/aac': 'aac',
  'audio/aacp': 'aac',
  'audio/x-aac': 'aac',
  'audio/ogg': 'ogg',
  'application/ogg': 'ogg',
  'audio/opus': 'opus',
  'audio/flac': 'flac',
  'audio/x-flac': 'flac',
  'audio/wav': 'wav',
  'audio/x-wav': 'wav',
  'audio/webm': 'webm',
  'video/mp4': 'mp4',
  'video/quicktime': 'mov',
  'video/webm': 'webm',
};

/// The file extension for a `Content-Type`, or null for one that says nothing
/// useful (none, or `application/octet-stream`).
String? extensionForContentType(String? contentType) {
  if (contentType == null) return null;
  final type = contentType.split(';').first.trim().toLowerCase();
  return _extensions[type];
}

/// The extension [bytes] — the start of a file — look like, for a download
/// whose `Content-Type` was lost or meaningless. AVPlayer picks its decoder
/// from the extension, so a local file without the right one doesn't play.
String sniffAudioExtension(List<int> bytes) {
  bool at(int offset, String ascii) {
    final code = ascii.codeUnits;
    if (bytes.length < offset + code.length) return false;
    for (var i = 0; i < code.length; i++) {
      if (bytes[offset + i] != code[i]) return false;
    }
    return true;
  }

  if (at(4, 'ftyp')) return at(8, 'qt') ? 'mov' : 'm4a';
  if (at(0, 'OggS')) return 'ogg';
  if (at(0, 'fLaC')) return 'flac';
  if (at(0, 'RIFF') && at(8, 'WAVE')) return 'wav';
  if (bytes.length >= 4 &&
      bytes[0] == 0x1a &&
      bytes[1] == 0x45 &&
      bytes[2] == 0xdf &&
      bytes[3] == 0xa3) {
    return 'webm';
  }
  if (bytes.length >= 2 && bytes[0] == 0xff && (bytes[1] & 0xf6) == 0xf0) {
    return 'aac';
  }
  return 'mp3';
}

/// The extension for a finished download at [file]: from [contentType] when
/// it names one, otherwise from the file's first bytes.
Future<String> extensionFor(File file, String? contentType) async {
  final named = extensionForContentType(contentType);
  if (named != null) return named;
  final head = <int>[];
  try {
    await for (final chunk in file.openRead(0, 16)) {
      head.addAll(chunk);
    }
  } on FileSystemException {
    return 'mp3';
  }
  return sniffAudioExtension(head);
}
