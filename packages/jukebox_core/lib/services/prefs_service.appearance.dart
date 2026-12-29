part of 'prefs_service.dart';

extension PrefsServiceAppearanceSetters on PrefsService {
  Future<void> setLocale(String? locale) async {
    _locale = locale;
    if (locale == null) {
      await _storage.delete(key: PrefsService._localeKey);
    } else {
      await _storage.write(key: PrefsService._localeKey, value: locale);
    }
    notifyListeners();
  }

  Future<void> setThemeMode(String? mode) async {
    _themeMode = mode;
    if (mode == null) {
      await _storage.delete(key: PrefsService._themeModeKey);
    } else {
      await _storage.write(key: PrefsService._themeModeKey, value: mode);
    }
    notifyListeners();
  }

  Future<void> setThemeColorHex(String? hex) async {
    if (_themeColorHex == hex) return;
    _themeColorHex = hex;
    if (hex == null) {
      await _storage.delete(key: PrefsService._themeColorKey);
    } else {
      await _storage.write(key: PrefsService._themeColorKey, value: hex);
    }
    notifyListeners();
  }

  /// Null clears the choice, leaving the app to follow whatever a paired phone
  /// publishes — the state every device but a set-up watch starts in.
  Future<void> setUseServerThemeColor(bool? value) async {
    if (_useServerThemeColor == value) return;
    _useServerThemeColor = value;
    if (value == null) {
      await _storage.delete(key: PrefsService._useServerThemeColorKey);
    } else {
      await _storage.write(
        key: PrefsService._useServerThemeColorKey,
        value: value.toString(),
      );
    }
    notifyListeners();
  }

  /// Land what the paired phone publishes about how it draws itself.
  ///
  /// One write for the whole statement: a landed payload is a single event,
  /// and notifying per field would repaint the tree three times for one
  /// arrival.
  Future<void> setPhoneAppearance({
    required String? locale,
    required bool? useServerThemeColor,
  }) async {
    if (_phoneLocale == locale &&
        _phoneUseServerThemeColor == useServerThemeColor) {
      return;
    }
    _phoneLocale = locale;
    _phoneUseServerThemeColor = useServerThemeColor;
    await Future.wait([
      if (locale == null)
        _storage.delete(key: PrefsService._phoneLocaleKey)
      else
        _storage.write(key: PrefsService._phoneLocaleKey, value: locale),
      if (useServerThemeColor == null)
        _storage.delete(key: PrefsService._phoneUseServerThemeColorKey)
      else
        _storage.write(
          key: PrefsService._phoneUseServerThemeColorKey,
          value: useServerThemeColor.toString(),
        ),
    ]);
    notifyListeners();
  }

  Future<void> setUserProfileCache({
    required String? displayName,
    required String? serverLanguage,
  }) async {
    var changed = false;
    if (_displayName != displayName) {
      _displayName = displayName;
      if (displayName == null) {
        await _storage.delete(key: PrefsService._displayNameKey);
      } else {
        await _storage.write(
          key: PrefsService._displayNameKey,
          value: displayName,
        );
      }
      changed = true;
    }
    if (_serverLanguage != serverLanguage) {
      _serverLanguage = serverLanguage;
      if (serverLanguage == null) {
        await _storage.delete(key: PrefsService._serverLanguageKey);
      } else {
        await _storage.write(
          key: PrefsService._serverLanguageKey,
          value: serverLanguage,
        );
      }
      changed = true;
    }
    if (changed) notifyListeners();
  }

  /// Puts [value] in [tab]'s main button (or its side button when [main] is
  /// false). Picking what the other button already holds swaps the two, so the
  /// same thing is never offered twice.
  Future<void> setNavButton(
    String tab, {
    required bool main,
    required String value,
  }) async {
    if (!PrefsService.navButtonTabs.contains(tab) ||
        !PrefsService.navButtonChoices.contains(value)) {
      return;
    }
    var mainValue = navMainButton(tab);
    var sideValue = navSideButton(tab);
    if (main) {
      if (value != 'none' && sideValue == value) sideValue = mainValue;
      mainValue = value;
    } else {
      if (value != 'none' && mainValue == value) mainValue = sideValue;
      sideValue = value;
    }
    _navMain[tab] = mainValue;
    _navSide[tab] = sideValue;
    await _storage.write(key: PrefsService._navMainKey(tab), value: mainValue);
    await _storage.write(key: PrefsService._navSideKey(tab), value: sideValue);
    notifyListeners();
  }

  Future<void> setNavOrder(List<NavSection> order) async {
    final normalized = decodeNavOrder(encodeNavOrder(order));
    _navOrder = normalized;
    await _storage.write(
      key: PrefsService._navOrderKey,
      value: encodeNavOrder(normalized),
    );
    notifyListeners();
  }

  /// Show or hide [section] in the primary navigation. Hiding is rejected when
  /// [section] is the last visible one, so at least one tab always remains.
  Future<void> setNavSectionEnabled(NavSection section, bool enabled) async {
    final bool changed;
    if (enabled) {
      changed = _navDisabled.remove(section);
    } else {
      changed = enabledNavOrder.length > 1 && _navDisabled.add(section);
    }
    if (!changed) return;
    await _storage.write(
      key: PrefsService._navDisabledKey,
      value: encodeNavDisabled(_navDisabled),
    );
    notifyListeners();
  }

  Future<void> setWearCrownTurnsPages(bool value) async {
    if (_wearCrownTurnsPages == value) return;
    _wearCrownTurnsPages = value;
    await _storage.write(
      key: PrefsService._wearCrownTurnsPagesKey,
      value: value.toString(),
    );
    notifyListeners();
  }
}
