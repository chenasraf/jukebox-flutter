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

/// The first Jukebox release this app works with.
const kMinimumJukeboxVersion = Version([1, 0, 0]);

/// Whether the signed-in server can serve this app.
enum JukeboxSupport {
  /// The server hasn't been asked yet, or couldn't be. The sections show what
  /// they have cached rather than a dead end that may be wrong.
  unknown,

  /// The Jukebox app isn't enabled for the account.
  missing,

  /// Jukebox is there but older than [kMinimumJukeboxVersion], or too old to
  /// say which version it is.
  outdated,

  supported,
}

/// Version `0.0.0` is what a development checkout of the server reports. It
/// is newer than any release it would be compared against.
bool isDevelopmentJukeboxVersion(Version version) =>
    version.compareTo(const Version([0])) == 0;

/// What [JukeboxSupport] the server's answers add up to. [known] is whether
/// the capabilities have been read at all; [version] is
/// `capabilities.jukebox.version`, null when the server publishes none; and
/// [installed] is whether the account's apps include Jukebox.
JukeboxSupport decideJukeboxSupport({
  required bool known,
  Version? version,
  bool? installed,
}) {
  if (!known) return JukeboxSupport.unknown;
  if (version == null) {
    // Releases before the capability still list the app, which tells a server
    // that needs updating apart from one that needs installing.
    return installed == true ? JukeboxSupport.outdated : JukeboxSupport.missing;
  }
  if (isDevelopmentJukeboxVersion(version)) return JukeboxSupport.supported;
  return version.satisfies('>=', kMinimumJukeboxVersion)
      ? JukeboxSupport.supported
      : JukeboxSupport.outdated;
}

/// Owns the Nextcloud and Jukebox server state: versions, theming
/// capabilities, and whether the Jukebox app is enabled for the account.
///
/// Reads `/ocs/v2.php/cloud/capabilities` (public; can be probed pre-login
/// with `fetch(serverUrl: ...)`) and takes the Jukebox version from
/// `capabilities.jukebox.version` when the server publishes one. Jukebox
/// publishes it to signed-in requests only:
///
/// ```json
/// "jukebox": { "version": "1.0.0" }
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

  /// Whether an authenticated capabilities read has landed, in this run or
  /// one whose answer is cached. Without it a missing version means nothing.
  bool _capabilitiesKnown = false;

  Future<void>? _inFlight;

  DateTime? _answeredAt;

  /// Whether a signed-in read was answered moments ago, as one is right after
  /// signing in, so asking again would only repeat it.
  bool get answeredJustNow {
    final at = _answeredAt;
    return at != null &&
        DateTime.now().difference(at) < const Duration(seconds: 30);
  }

  /// Whether this server can serve the app, from the last answers it gave.
  JukeboxSupport get jukeboxSupport => decideJukeboxSupport(
    known: _capabilitiesKnown,
    version: _jukeboxVersion,
    installed: _jukeboxInstalled,
  );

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
    _capabilitiesKnown = _cache.get<bool>('capabilitiesKnown') ?? false;
    _themingCaps = _cache.getObject('themingCaps');
    _webPush = _cache.get<bool>('webPush') ?? false;
  }

  void _persist() {
    _cache.set<String?>('serverVersion', _serverVersion?.toString());
    _cache.set<String?>('jukeboxVersion', _jukeboxVersion?.toString());
    _cache.set<bool?>('jukeboxInstalled', _jukeboxInstalled);
    _cache.set<bool>('capabilitiesKnown', _capabilitiesKnown);
    _cache.set<Map<String, dynamic>?>('themingCaps', _themingCaps);
    _cache.set<bool>('webPush', _webPush);
  }

  /// Reads `/ocs/v2.php/cloud/capabilities` and refreshes the version state.
  /// With [serverUrl], runs unauthenticated against a prospective server
  /// (onboarding); without it, uses the logged-in session and also refreshes
  /// [jukeboxInstalled].
  ///
  /// A signed-in read already under way is joined rather than repeated, so
  /// startup, sign-in and the home screen asking at once cost one request.
  Future<void> fetch({String? serverUrl}) {
    if (serverUrl != null) return _fetch(serverUrl: serverUrl);
    return _inFlight ??= _fetch().whenComplete(() => _inFlight = null);
  }

  Future<void> _fetch({String? serverUrl}) async {
    final creds = AuthService.instance.credentials;
    final baseUrl = serverUrl ?? creds?.serverUrl;
    if (baseUrl == null) return;

    final headers = <String, String>{
      'Accept': 'application/json',
      'OCS-APIREQUEST': 'true',
    };
    final authenticated = serverUrl == null && creds != null;
    if (authenticated) headers.addAll(creds.basicAuthHeaders);
    var answered = false;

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
      _parseJukeboxCapability(caps?[kJukeboxAppId]);
      answered = true;
      _themingCaps = caps?['theming'] as Map<String, dynamic>?;
      final push = (caps?['notifications'] as Map<String, dynamic>?)?['push'];
      _webPush = push is List && push.contains('webpush');
    } catch (e) {
      debugPrint('[ServerVersionService] Failed to fetch capabilities: $e');
    }

    if (authenticated) {
      await _fetchInstalled(baseUrl, headers);
      if (answered) {
        _capabilitiesKnown = true;
        _answeredAt = DateTime.now();
      }
      _persist();
    }
  }

  /// A server that answered without the capability has no Jukebox version to
  /// remember, whatever an earlier answer said.
  void _parseJukeboxCapability(Object? jukeboxCaps) {
    if (jukeboxCaps is! Map) {
      _jukeboxVersion = null;
      return;
    }
    final versionField = jukeboxCaps['version'];
    if (versionField is Map<String, dynamic>) {
      _jukeboxVersion = Version.tryParse(versionField['string'] as String?);
    } else if (versionField is String) {
      _jukeboxVersion = Version.tryParse(versionField);
    } else {
      _jukeboxVersion = null;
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
    _capabilitiesKnown = false;
    _answeredAt = null;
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
  /// With the debug force-all-features pref on, or against a development
  /// build of the server, the server is treated as newer than any [version],
  /// so every [ServerFeature] gate opens.
  bool isServerJukeboxVersion(String op, String version) {
    final current = _jukeboxVersion;
    if (PrefsService.instance.devForceAllFeatures ||
        (current != null && isDevelopmentJukeboxVersion(current))) {
      return op == '>=' || op == '>' || op == '!=';
    }
    return current?.satisfies(op, Version.parse(version)) ?? false;
  }

  @visibleForTesting
  void debugSeed({
    Version? jukeboxVersion,
    bool? jukeboxInstalled,
    bool capabilitiesKnown = false,
  }) {
    _jukeboxVersion = jukeboxVersion;
    _jukeboxInstalled = jukeboxInstalled;
    _capabilitiesKnown = capabilitiesKnown;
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
  static bool _since(String version) => isServerJukeboxVersion('>=', version);

  /// The artists list says how many tracks each artist has and when they
  /// were last added to.
  static bool get artistCounts => _since('1.1.0');
}
