import 'package:jukebox_core/models/lyrics.dart';
import 'package:jukebox_core/services/api_client.dart';
import 'package:jukebox_core/services/auth_service.dart';

/// Reads tracks' lyrics from the server, keeping each answer in memory for
/// the session so a track played again shows its lyrics at once.
class LyricsService {
  LyricsService({ApiClient? api}) : _api = api ?? ApiClient.instance;

  static final LyricsService instance = LyricsService();

  final ApiClient _api;
  final _known = <String, TrackLyrics?>{};
  final _pending = <String, Future<TrackLyrics?>>{};

  // Track ids are only unique on one server, for one user.
  String _key(int trackId) {
    final creds = AuthService.instance.credentials;
    final account = creds == null
        ? ''
        : '${creds.loginName}@${creds.serverUrl}';
    return '$account:$trackId';
  }

  /// Whether the track's lyrics, or that it has none, are already known.
  bool isKnown(int trackId) => _known.containsKey(_key(trackId));

  /// The track's lyrics as last read, or null when it has none or they were
  /// never read.
  TrackLyrics? cached(int trackId) => _known[_key(trackId)];

  /// The track's lyrics, or null when it has none. A track the server
  /// doesn't know has none either. Failing to reach the server throws, and
  /// the next call asks again.
  Future<TrackLyrics?> fetch(int trackId) {
    final key = _key(trackId);
    if (_known.containsKey(key)) return Future.value(_known[key]);
    return _pending[key] ??= _read(trackId)
        .then((lyrics) {
          _known[key] = lyrics;
          return lyrics;
        })
        .whenComplete(() {
          // Not an arrow: whenComplete would wait on the future it removes,
          // which is the one completing.
          _pending.remove(key);
        });
  }

  Future<TrackLyrics?> _read(int trackId) async {
    try {
      return await _api.get<Map<String, dynamic>, TrackLyrics?>(
        '/music/tracks/$trackId/lyrics',
        fromJson: (data) {
          final lyrics = data['lyrics'];
          if (lyrics is! Map) return null;
          final parsed = TrackLyrics.fromJson(lyrics.cast<String, dynamic>());
          return parsed.lines.isEmpty ? null : parsed;
        },
      );
    } on ApiException catch (e) {
      if (e.statusCode == 404) return null;
      rethrow;
    }
  }
}
