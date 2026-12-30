import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:jukebox_core/services/auth_service.dart';

final Map<String, Uint8List?> _decoded = {};

/// The image a `data:` cover holds, such as a station's picture; null for
/// any other address. Each is decoded once and kept for the next build.
Uint8List? dataCoverBytes(String? url) {
  if (url == null || !url.startsWith('data:')) return null;
  if (_decoded.containsKey(url)) return _decoded[url];
  Uint8List? bytes;
  try {
    bytes = UriData.parse(url).contentAsBytes();
  } on FormatException {
    bytes = null;
  }
  // A handful of stations' pictures at a time is all a screen shows.
  if (_decoded.length >= 64) _decoded.remove(_decoded.keys.first);
  return _decoded[url] = bytes;
}

/// The sign-in to send for the cover at [url]: the server's own covers need
/// it, and no other site is handed it.
Map<String, String> coverHeaders(String url) {
  final creds = AuthService.instance.credentials;
  if (creds == null) return const {};
  final server = Uri.tryParse(creds.serverUrl);
  final cover = Uri.tryParse(url);
  if (server == null || cover == null || cover.host != server.host) {
    return const {};
  }
  return creds.basicAuthHeaders;
}

/// A `data:` cover written out as a file, for system surfaces that only take
/// a file or a web address, such as the lock screen. Null for any other
/// address, or when it can't be written.
File? dataCoverFile(String? url) {
  final bytes = dataCoverBytes(url);
  if (bytes == null) return null;
  final name = 'jukebox-cover-${_digest(url!)}';
  final file = File('${Directory.systemTemp.path}/$name');
  try {
    if (!file.existsSync() || file.lengthSync() != bytes.length) {
      file.writeAsBytesSync(bytes, flush: true);
    }
    return file;
  } on FileSystemException {
    return null;
  }
}

/// A short, stable name for [text]: FNV-1a over its UTF-8 bytes, and its
/// length.
String _digest(String text) {
  final bytes = utf8.encode(text);
  var hash = 0x811c9dc5;
  for (final b in bytes) {
    hash = ((hash ^ b) * 0x01000193) & 0xFFFFFFFF;
  }
  return '${hash.toRadixString(16)}-${bytes.length}';
}
