import 'dart:ui' show Rect, Size;

import 'package:flutter/foundation.dart';
import 'package:jukebox_core/models/nav_section.dart';
import 'package:jukebox_core/services/secure_storage.dart';

part 'prefs_service.appearance.dart';
part 'prefs_service.sync.dart';
part 'prefs_service.window.dart';

class PrefsService extends ChangeNotifier {
  PrefsService._();
  static final PrefsService instance = PrefsService._();

  // Exposed so the setter extensions in this library's part files can notify;
  // ChangeNotifier.notifyListeners is otherwise @protected to the subclass body.
  @override
  void notifyListeners() => super.notifyListeners();

  static const _notificationsEnabledKey = 'notifications_enabled';
  static const _pollIntervalMinutesKey = 'poll_interval_minutes';
  static const _notificationsIntroSeenKey = 'notifications_intro_seen';
  static const _unifiedPushEnabledKey = 'unified_push_enabled';
  static const _localeKey = 'locale';
  static const _themeModeKey = 'theme_mode';
  static const navButtonTabs = {'podcasts'};
  static const navButtonChoices = {'action', 'search', 'none'};
  static String _navMainKey(String tab) => 'nav_main_button_$tab';
  static String _navSideKey(String tab) => 'nav_side_button_$tab';
  static const _lastSeenOnboardingVersionKey = 'last_seen_onboarding_version';
  static const _pendingToursKey = 'pending_tours';
  static const _navOrderKey = 'nav_order';
  static const _navDisabledKey = 'nav_disabled';
  static const _themeColorKey = 'theme_color';
  static const _useServerThemeColorKey = 'use_server_theme_color';
  static const _phoneLocaleKey = 'phone_locale';
  static const _phoneUseServerThemeColorKey = 'phone_use_server_theme_color';
  static const _displayNameKey = 'display_name';
  static const _serverLanguageKey = 'server_language';
  static const _devForceAllFeaturesKey = 'dev_force_all_features';
  static const _wearPollSecondsKey = 'wear_poll_seconds';
  static const _wearCrownTurnsPagesKey = 'wear_crown_turns_pages';
  static const _windowBoundsKey = 'window_bounds';
  static const _windowMaximizedKey = 'window_maximized';
  static const _podcastsAsGridKey = 'podcasts_as_grid';
  static const _radioAsGridKey = 'radio_as_grid';
  static const _audiobooksSortKey = 'audiobooks_sort';
  static const _audiobooksBySeriesKey = 'audiobooks_by_series';
  static const _musicKeyPrefix = 'music_';
  static const _sortKeyPrefix = 'sort_';
  static const _videosTabKey = 'videos_tab';
  static const _downloadOverMobileDataKey = 'download_over_mobile_data';

  /// Allowed auto-refresh intervals in seconds. 0 means "off" (no background
  /// polling; manual pull-to-refresh only).
  static const _validRefreshSeconds = {0, 15, 30, 60, 120, 300};

  final _storage = secureStorage;

  bool _notificationsEnabled = true;
  bool get notificationsEnabled => _notificationsEnabled;

  int _pollIntervalMinutes = 15;
  int get pollIntervalMinutes => _pollIntervalMinutes;

  bool _notificationsIntroSeen = false;
  bool get notificationsIntroSeen => _notificationsIntroSeen;

  /// Notifications arrive over UnifiedPush rather than by polling. Polling
  /// still runs whenever the push subscription isn't active.
  bool _unifiedPushEnabled = false;
  bool get unifiedPushEnabled => _unifiedPushEnabled;

  /// null = system default, otherwise a supported language code.
  String? _locale;
  String? get locale => _locale;

  /// null = system default, "light", "dark"
  String? _themeMode;
  String? get themeMode => _themeMode;

  final Map<String, String> _navMain = {};
  final Map<String, String> _navSide = {};

  /// What [tab]'s bottom main button holds: "action" (the tab's own),
  /// "search", or "none".
  String navMainButton(String tab) => _navMain[tab] ?? 'action';

  /// What [tab]'s side button holds, from the same choices as
  /// [navMainButton]. Search by default, within thumb reach.
  String navSideButton(String tab) => _navSide[tab] ?? 'search';

  /// The app version of the most recent onboarding the user finished or
  /// skipped. `null` means the user has never seen any onboarding (treat as
  /// brand new). Compared against the onboarding page keys to decide which
  /// pages still need to be shown.
  String? _lastSeenOnboardingVersion;
  String? get lastSeenOnboardingVersion => _lastSeenOnboardingVersion;

  /// Names of the page tours still to run, each the first time its page
  /// shows. Filled for a new user, and again by resetting the tour.
  Set<String> _pendingTours = {};
  Set<String> get pendingTours => Set.unmodifiable(_pendingTours);

  /// Order of primary navigation destinations (bottom bar on mobile, rail on
  /// desktop). The first entry is also the section opened by default at
  /// cold start. Always contains every [NavSection] exactly once.
  List<NavSection> _navOrder = List.of(kDefaultNavOrder);
  List<NavSection> get navOrder => List.unmodifiable(_navOrder);

  /// Sections the user has hidden from the primary navigation. Never contains
  /// every section — [setNavSectionEnabled] refuses to hide the last visible
  /// one, so [enabledNavOrder] always yields at least one section.
  Set<NavSection> _navDisabled = {};
  Set<NavSection> get navDisabled => Set.unmodifiable(_navDisabled);
  bool isNavSectionEnabled(NavSection s) => !_navDisabled.contains(s);

  /// [navOrder] with hidden sections removed. This is the order actually shown
  /// in the bottom bar / rail; its first entry is opened at cold start.
  List<NavSection> get enabledNavOrder =>
      List.unmodifiable(_navOrder.where((s) => !_navDisabled.contains(s)));

  /// Last Nextcloud theme color fetched from the server, persisted as
  /// "#RRGGBB". Cached so the app can render with the right accent on a
  /// cold start before (or even without) a successful capabilities call —
  /// covers transient empty `theming` blocks and offline launches.
  String? _themeColorHex;
  String? get themeColorHex => _themeColorHex;

  /// This device's own answer to "tint the app with the Nextcloud theme
  /// color", or null to follow whatever a paired phone publishes. Only a watch
  /// ever leaves it null with something to follow; everywhere else the
  /// resolution below lands on `true`.
  bool? _useServerThemeColor;
  bool? get useServerThemeColorPref => _useServerThemeColor;

  /// Whether the app is tinted with the Nextcloud user's theme color: this
  /// device's choice, then the paired phone's, then on.
  bool get useServerThemeColor =>
      _useServerThemeColor ?? _phoneUseServerThemeColor ?? true;

  /// The locale the paired phone says it draws in, and the accent opt-out it
  /// draws under.
  ///
  /// Written only from what a phone publishes, so they are null on the phone
  /// itself and on every watch nobody publishes to — one signed in by QR, or
  /// paired to a build with no Data Layer. Absence carries no information
  /// there: such a watch keeps its own answers rather than being given the
  /// defaults of a phone it has never met.
  String? _phoneLocale;
  String? get phoneLocale => _phoneLocale;

  bool? _phoneUseServerThemeColor;
  bool? get phoneUseServerThemeColor => _phoneUseServerThemeColor;

  /// Cached snapshot of values fetched from the Nextcloud user profile. These
  /// change rarely (user has to change them in Nextcloud), so we seed
  /// [AuthService] from them on cold start and refresh in the background.
  String? _displayName;
  String? get displayName => _displayName;

  String? _serverLanguage;
  String? get serverLanguage => _serverLanguage;

  /// Debug-only override: when true, [ServerVersionService.isServerJukeboxVersion]
  /// treats the server as newer than any version, regardless of what it
  /// reports. Lets us drive every gated UI against a backend that doesn't
  /// ship the feature.
  bool _devForceAllFeatures = false;
  bool get devForceAllFeatures => _devForceAllFeatures;

  /// How often the watch re-reads what it is showing, in seconds. Its own
  /// setting rather than a shared one: a watch's battery is the constraint
  /// here, and an interval chosen for a phone would spend it.
  int _wearPollSeconds = 60;
  int get wearPollSeconds => _wearPollSeconds;

  /// Whether a turn of the watch's bezel or crown moves between pages instead
  /// of scrolling the page it is on. A turn means one thing at a time, so this
  /// is what the crown steers rather than what it steers first: with it on,
  /// lists scroll by touch alone.
  bool _wearCrownTurnsPages = false;
  bool get wearCrownTurnsPages => _wearCrownTurnsPages;

  /// The desktop window's frame in logical pixels, as it was last seen
  /// un-maximized. A maximized window keeps reporting the screen's frame, so
  /// storing that would lose the size to restore to on un-maximize — hence
  /// this pairs with [windowMaximized] rather than absorbing it.
  Rect? _windowBounds;
  Rect? get windowBounds => _windowBounds;

  bool _windowMaximized = false;
  bool get windowMaximized => _windowMaximized;

  /// Whether the podcast subscriptions show as a grid of covers rather than a
  /// list. Per device: a phone and a desktop window each suit their own.
  bool _podcastsAsGrid = true;
  bool get podcastsAsGrid => _podcastsAsGrid;

  /// Whether the Radio section shows stations as a grid of pictures. Per
  /// device, like [podcastsAsGrid].
  bool _radioAsGrid = true;
  bool get radioAsGrid => _radioAsGrid;

  /// The order the Audiobooks section lists books in, by its id, and whether
  /// it groups them by series. Per device, like [podcastsAsGrid].
  String? _audiobooksSort;
  String? get audiobooksSort => _audiobooksSort;

  bool _audiobooksBySeries = false;
  bool get audiobooksBySeries => _audiobooksBySeries;

  /// The Music section's choices by name: the tab showing, and each tab's
  /// sort and layout. Per device, like [podcastsAsGrid].
  final Map<String, String> _music = {};

  String? musicPref(String name) => _music[name];

  Future<void> setMusicPref(String name, String value) async {
    if (_music[name] == value) return;
    _music[name] = value;
    notifyListeners();
    await _storage.write(key: '$_musicKeyPrefix$name', value: value);
  }

  /// The order each list outside Music and Audiobooks shows in, by the
  /// list's name. Per device, like [podcastsAsGrid].
  final Map<String, String> _sorts = {};

  String? sortPref(String name) => _sorts[name];

  Future<void> setSortPref(String name, String value) async {
    if (_sorts[name] == value) return;
    _sorts[name] = value;
    notifyListeners();
    await _storage.write(key: '$_sortKeyPrefix$name', value: value);
  }

  /// The Videos section's tab showing, by its id. Per device, like
  /// [podcastsAsGrid].
  String? _videosTab;
  String? get videosTab => _videosTab;

  Future<void> setVideosTab(String value) async {
    if (_videosTab == value) return;
    _videosTab = value;
    notifyListeners();
    await _storage.write(key: _videosTabKey, value: value);
  }

  /// Whether downloads may use mobile data; off, they wait for Wi-Fi. Per
  /// device, and only read on a phone.
  bool _downloadOverMobileData = false;
  bool get downloadOverMobileData => _downloadOverMobileData;

  Future<void> load() async {
    // One platform-channel round trip instead of a read per key — measurably
    // shaves cold-start time on iOS Keychain / Android Keystore. A store that
    // refuses to decrypt leaves every setting at its default for this run
    // rather than aborting startup; the stored values stay put.
    Map<String, String> all;
    try {
      all = await _storage.readAll();
    } catch (e) {
      debugPrint('[PrefsService] Failed to read stored prefs: $e');
      return;
    }

    final notif = all[_notificationsEnabledKey];
    if (notif != null) _notificationsEnabled = notif == 'true';

    final poll = all[_pollIntervalMinutesKey];
    if (poll != null) {
      final parsed = int.tryParse(poll);
      if (parsed != null && parsed > 0) _pollIntervalMinutes = parsed;
    }

    final intro = all[_notificationsIntroSeenKey];
    if (intro != null) _notificationsIntroSeen = intro == 'true';

    _unifiedPushEnabled = all[_unifiedPushEnabledKey] == 'true';

    _locale = all[_localeKey];
    _themeMode = all[_themeModeKey];

    for (final tab in navButtonTabs) {
      final main = all[_navMainKey(tab)];
      if (main != null && navButtonChoices.contains(main)) _navMain[tab] = main;
      final side = all[_navSideKey(tab)];
      if (side != null && navButtonChoices.contains(side)) _navSide[tab] = side;
    }

    _lastSeenOnboardingVersion = all[_lastSeenOnboardingVersionKey];
    final pendingTours = all[_pendingToursKey];
    if (pendingTours != null && pendingTours.isNotEmpty) {
      _pendingTours = pendingTours.split(',').toSet();
    }

    _navOrder = decodeNavOrder(all[_navOrderKey]);
    _navDisabled = decodeNavDisabled(all[_navDisabledKey]);
    // Never leave zero visible sections — guard against a corrupt or stale
    // value that hides everything.
    if (_navOrder.every(_navDisabled.contains)) _navDisabled = {};

    _themeColorHex = all[_themeColorKey];

    _useServerThemeColor = _parseBool(all[_useServerThemeColorKey]);
    _phoneLocale = all[_phoneLocaleKey];
    _phoneUseServerThemeColor = _parseBool(all[_phoneUseServerThemeColorKey]);

    _displayName = all[_displayNameKey];
    _serverLanguage = all[_serverLanguageKey];

    final devForce = all[_devForceAllFeaturesKey];
    if (devForce != null) _devForceAllFeatures = devForce == 'true';

    final wearPoll = int.tryParse(all[_wearPollSecondsKey] ?? '');
    if (wearPoll != null && _validRefreshSeconds.contains(wearPoll)) {
      _wearPollSeconds = wearPoll;
    }

    _wearCrownTurnsPages = all[_wearCrownTurnsPagesKey] == 'true';

    _windowBounds = decodeWindowBounds(all[_windowBoundsKey]);
    _windowMaximized = all[_windowMaximizedKey] == 'true';
    _podcastsAsGrid = all[_podcastsAsGridKey] != 'false';
    _radioAsGrid = all[_radioAsGridKey] != 'false';
    _audiobooksSort = all[_audiobooksSortKey];
    _audiobooksBySeries = all[_audiobooksBySeriesKey] == 'true';
    for (final e in all.entries) {
      if (e.key.startsWith(_musicKeyPrefix)) {
        _music[e.key.substring(_musicKeyPrefix.length)] = e.value;
      } else if (e.key.startsWith(_sortKeyPrefix)) {
        _sorts[e.key.substring(_sortKeyPrefix.length)] = e.value;
      }
    }
    _videosTab = all[_videosTabKey];
    _downloadOverMobileData = all[_downloadOverMobileDataKey] == 'true';
  }

  /// Null for a key that has never been written, which for the appearance
  /// prefs is a state of its own rather than a missing value.
  static bool? _parseBool(String? raw) => switch (raw) {
    'true' => true,
    'false' => false,
    _ => null,
  };

  Future<void> setLastSeenOnboardingVersion(String? version) async {
    _lastSeenOnboardingVersion = version;
    if (version == null) {
      await _storage.delete(key: _lastSeenOnboardingVersionKey);
    } else {
      await _storage.write(key: _lastSeenOnboardingVersionKey, value: version);
    }
    notifyListeners();
  }

  Future<void> setPendingTours(Set<String> tours) async {
    _pendingTours = Set.of(tours);
    if (tours.isEmpty) {
      await _storage.delete(key: _pendingToursKey);
    } else {
      await _storage.write(key: _pendingToursKey, value: tours.join(','));
    }
    notifyListeners();
  }

  Future<void> setDevForceAllFeatures(bool value) async {
    if (_devForceAllFeatures == value) return;
    _devForceAllFeatures = value;
    await _storage.write(key: _devForceAllFeaturesKey, value: value.toString());
    notifyListeners();
  }

  Future<void> setPodcastsAsGrid(bool value) async {
    if (_podcastsAsGrid == value) return;
    _podcastsAsGrid = value;
    notifyListeners();
    await _storage.write(key: _podcastsAsGridKey, value: value.toString());
  }

  Future<void> setRadioAsGrid(bool value) async {
    if (_radioAsGrid == value) return;
    _radioAsGrid = value;
    notifyListeners();
    await _storage.write(key: _radioAsGridKey, value: value.toString());
  }

  Future<void> setAudiobooksSort(String value) async {
    if (_audiobooksSort == value) return;
    _audiobooksSort = value;
    notifyListeners();
    await _storage.write(key: _audiobooksSortKey, value: value);
  }

  Future<void> setAudiobooksBySeries(bool value) async {
    if (_audiobooksBySeries == value) return;
    _audiobooksBySeries = value;
    notifyListeners();
    await _storage.write(key: _audiobooksBySeriesKey, value: value.toString());
  }

  Future<void> setDownloadOverMobileData(bool value) async {
    if (_downloadOverMobileData == value) return;
    _downloadOverMobileData = value;
    notifyListeners();
    await _storage.write(
      key: _downloadOverMobileDataKey,
      value: value.toString(),
    );
  }

  Future<void> clear() async {
    _notificationsEnabled = true;
    _pollIntervalMinutes = 15;
    _notificationsIntroSeen = false;
    _unifiedPushEnabled = false;
    _locale = null;
    _themeMode = null;
    _navMain.clear();
    _navSide.clear();
    _lastSeenOnboardingVersion = null;
    _pendingTours = {};
    _navOrder = List.of(kDefaultNavOrder);
    _navDisabled = {};
    _themeColorHex = null;
    _useServerThemeColor = null;
    _phoneLocale = null;
    _phoneUseServerThemeColor = null;
    _displayName = null;
    _serverLanguage = null;
    _devForceAllFeatures = false;
    _wearPollSeconds = 60;
    _wearCrownTurnsPages = false;
    _podcastsAsGrid = true;
    _radioAsGrid = true;
    _audiobooksSort = null;
    _audiobooksBySeries = false;
    final musicKeys = [for (final name in _music.keys) '$_musicKeyPrefix$name'];
    _music.clear();
    final sortKeys = [for (final name in _sorts.keys) '$_sortKeyPrefix$name'];
    _sorts.clear();
    _videosTab = null;
    _downloadOverMobileData = false;
    final keys = [
      ...musicKeys,
      ...sortKeys,
      _videosTabKey,
      _notificationsEnabledKey,
      _pollIntervalMinutesKey,
      _notificationsIntroSeenKey,
      _unifiedPushEnabledKey,
      _localeKey,
      _themeModeKey,
      for (final tab in navButtonTabs) ...[_navMainKey(tab), _navSideKey(tab)],
      _lastSeenOnboardingVersionKey,
      _pendingToursKey,
      _navOrderKey,
      _navDisabledKey,
      _themeColorKey,
      _useServerThemeColorKey,
      _phoneLocaleKey,
      _phoneUseServerThemeColorKey,
      _displayNameKey,
      _serverLanguageKey,
      _devForceAllFeaturesKey,
      _wearPollSecondsKey,
      _wearCrownTurnsPagesKey,
      _podcastsAsGridKey,
      _audiobooksSortKey,
      _audiobooksBySeriesKey,
      _downloadOverMobileDataKey,
    ];
    await Future.wait([for (final key in keys) _storage.delete(key: key)]);
    notifyListeners();
  }
}
