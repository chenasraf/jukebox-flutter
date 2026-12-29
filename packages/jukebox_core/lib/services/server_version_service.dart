import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/services/cache_store.dart';
import 'package:jukebox_core/services/http_pool.dart';
import 'package:jukebox_core/services/prefs_service.dart';
import 'package:jukebox_core/utils/version.dart';

/// The Nextcloud app id of the server half.
const kJukeboxAppId = 'jukebox';

/// Owns the Nextcloud and Jukebox server state: versions, theming
/// capabilities, and whether the Jukebox app is enabled for the account.
///
/// Reads `/ocs/v2.php/cloud/capabilities` (public; can be probed pre-login
/// with `fetch(serverUrl: ...)`) and takes the Jukebox version from
/// `capabilities.jukebox.version` when the server publishes one:
///
/// ```json
/// "jukebox": {
///   "version": { "major": 0, "minor": 1, "micro": 0,
///                "string": "0.1.0", "array": [0, 1, 0] }
/// }
/// ```
///
/// Whether the app is enabled comes from the account's navigation entries
/// (`/ocs/v2.php/core/navigation/apps`), the one app list Nextcloud serves to
/// every user rather than only to administrators.
class ServerVersionService {
  ServerVersionService._();
  static final ServerVersionService instance = ServerVersionService._();

  Version? _serverVersion;
  Version? get serverVersion => _serverVersion;

  Version? _jukeboxVersion;
  Version? get jukeboxVersion => _jukeboxVersion;

  bool? _jukeboxInstalled;

  /// Whether the Jukebox app is enabled for the signed-in account. Null until
  /// the server has been asked, and left at its last answer while it can't be.
  bool? get jukeboxInstalled => _jukeboxInstalled;

  Map<String, dynamic>? _themingCaps;

  /// Raw `theming` sub-object from the OCS capabilities response. When
  /// authenticated, the user-facing fields (`primaryColor`, `color`, ...)
  /// reflect the user's effective theme — personal accent if set, server
  /// default otherwise. Consumed by `ThemingService` on NC ≥ 34, where the
  /// `/apps/theming/manifest/core` endpoint 500s.
  Map<String, dynamic>? get themingCaps => _themingCaps;

  bool _webPush = false;

  /// The Notifications app accepts web push subscriptions from app-password
  /// clients. An administrator toggle, so it can come and go on one server.
  bool get supportsWebPush => _webPush;

  /// On-disk snapshot of the last successful capabilities fetch. Rehydrated by
  /// [loadCached] before the first frame so cold offline launches gate UI on
  /// the last-known version instead of having every [isServerJukeboxVersion]
  /// fail closed until the network call lands.
  final CacheStore _cache = CacheStore('capabilities_cache.json');

  /// Rehydrate version, install and theming state from the on-disk snapshot of
  /// the previous successful [fetch]. Safe to call before login (no-op if the
  /// cache file is absent). Callers should still invoke [fetch] afterwards in
  /// the background to refresh against the live server.
  Future<void> loadCached() async {
    await _cache.load();
    _serverVersion = Version.tryParse(_cache.get<String>('serverVersion'));
    _jukeboxVersion = Version.tryParse(_cache.get<String>('jukeboxVersion'));
    _jukeboxInstalled = _cache.get<bool>('jukeboxInstalled');
    _themingCaps = _cache.getObject('themingCaps');
    _webPush = _cache.get<bool>('webPush') ?? false;
  }

  void _persist() {
    _cache.set<String?>('serverVersion', _serverVersion?.toString());
    _cache.set<String?>('jukeboxVersion', _jukeboxVersion?.toString());
    _cache.set<bool?>('jukeboxInstalled', _jukeboxInstalled);
    _cache.set<Map<String, dynamic>?>('themingCaps', _themingCaps);
    _cache.set<bool>('webPush', _webPush);
  }

  /// Reads `/ocs/v2.php/cloud/capabilities` and refreshes the version state.
  /// With [serverUrl], runs unauthenticated against a prospective server
  /// (onboarding); without it, uses the logged-in session and also refreshes
  /// [jukeboxInstalled].
  Future<void> fetch({String? serverUrl}) async {
    final creds = AuthService.instance.credentials;
    final baseUrl = serverUrl ?? creds?.serverUrl;
    if (baseUrl == null) return;

    final headers = <String, String>{
      'Accept': 'application/json',
      'OCS-APIREQUEST': 'true',
    };
    final authenticated = serverUrl == null && creds != null;
    if (authenticated) headers.addAll(creds.basicAuthHeaders);

    try {
      final uri = Uri.parse(
        '$baseUrl/ocs/v2.php/cloud/capabilities?format=json',
      );
      final response = await HttpPool.shared.client.get(uri, headers: headers);
      if (response.statusCode != 200) return;

      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final payload = data['ocs']?['data'] as Map<String, dynamic>?;
      if (payload == null) return;

      _serverVersion = Version.tryParse(
        (payload['version'] as Map<String, dynamic>?)?['string'] as String?,
      );

      final caps = payload['capabilities'] as Map<String, dynamic>?;
      _parseJukeboxCapability(caps?[kJukeboxAppId] as Map<String, dynamic>?);
      _themingCaps = caps?['theming'] as Map<String, dynamic>?;
      final push = (caps?['notifications'] as Map<String, dynamic>?)?['push'];
      _webPush = push is List && push.contains('webpush');
    } catch (e) {
      debugPrint('[ServerVersionService] Failed to fetch capabilities: $e');
    }

    if (authenticated) {
      await _fetchInstalled(baseUrl, headers);
      _persist();
    }
  }

  void _parseJukeboxCapability(Map<String, dynamic>? jukeboxCaps) {
    if (jukeboxCaps == null) return;
    final versionField = jukeboxCaps['version'];
    if (versionField is Map<String, dynamic>) {
      _jukeboxVersion = Version.tryParse(versionField['string'] as String?);
    } else if (versionField is String) {
      _jukeboxVersion = Version.tryParse(versionField);
    }
  }

  /// Asks the account's navigation entries whether Jukebox is among them. A
  /// capability published under the app's id is proof on its own, so the
  /// request is skipped when one arrived.
  Future<void> _fetchInstalled(
    String baseUrl,
    Map<String, String> headers,
  ) async {
    if (_jukeboxVersion != null) {
      _jukeboxInstalled = true;
      return;
    }
    try {
      final uri = Uri.parse(
        '$baseUrl/ocs/v2.php/core/navigation/apps?format=json',
      );
      final response = await HttpPool.shared.client.get(uri, headers: headers);
      if (response.statusCode != 200) return;
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final entries = data['ocs']?['data'];
      if (entries is! List) return;
      _jukeboxInstalled = entries.any(
        (e) =>
            e is Map && (e['id'] == kJukeboxAppId || e['app'] == kJukeboxAppId),
      );
    } catch (e) {
      debugPrint('[ServerVersionService] Failed to fetch app list: $e');
    }
  }

  void clear() {
    _serverVersion = null;
    _jukeboxVersion = null;
    _jukeboxInstalled = null;
    _themingCaps = null;
    _webPush = false;
    unawaited(_cache.clear());
  }

  /// Compare against the Nextcloud server version, e.g.
  /// `isServerVersion('>=', '34.0.0')`. Returns `false` if unknown.
  bool isServerVersion(String op, String version) =>
      _serverVersion?.satisfies(op, Version.parse(version)) ?? false;

  /// Compare against the Jukebox server-app version published under
  /// `capabilities.jukebox.version`. Fails closed while the version is
  /// unknown.
  ///
  /// With the debug force-all-features pref on, the server is treated as
  /// newer than any [version], so every [ServerFeature] gate opens.
  bool isServerJukeboxVersion(String op, String version) {
    if (PrefsService.instance.devForceAllFeatures) {
      return op == '>=' || op == '>' || op == '!=';
    }
    return _jukeboxVersion?.satisfies(op, Version.parse(version)) ?? false;
  }

  @visibleForTesting
  void debugSeed({Version? jukeboxVersion, bool? jukeboxInstalled}) {
    _jukeboxVersion = jukeboxVersion;
    _jukeboxInstalled = jukeboxInstalled;
  }
}

/// Top-level convenience wrapping [ServerVersionService.instance].
bool isServerVersion(String op, String version) =>
    ServerVersionService.instance.isServerVersion(op, version);

bool isServerJukeboxVersion(String op, String version) =>
    ServerVersionService.instance.isServerJukeboxVersion(op, version);

/// Server-dependent Jukebox features, each gated on the first Jukebox release
/// that shipped it. A gate reads `static bool get feature => _since('x.y.z');`.
abstract final class ServerFeature {
  // ignore: unused_element
  static bool _since(String version) => isServerJukeboxVersion('>=', version);
}
