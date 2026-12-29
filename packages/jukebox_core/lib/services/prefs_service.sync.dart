part of 'prefs_service.dart';

extension PrefsServiceSyncSetters on PrefsService {
  Future<void> setNotificationsEnabled(bool value) async {
    _notificationsEnabled = value;
    await _storage.write(
      key: PrefsService._notificationsEnabledKey,
      value: value.toString(),
    );
    notifyListeners();
  }

  Future<void> setPollIntervalMinutes(int minutes) async {
    _pollIntervalMinutes = minutes;
    await _storage.write(
      key: PrefsService._pollIntervalMinutesKey,
      value: minutes.toString(),
    );
    notifyListeners();
  }

  Future<void> setNotificationsIntroSeen(bool value) async {
    _notificationsIntroSeen = value;
    await _storage.write(
      key: PrefsService._notificationsIntroSeenKey,
      value: value.toString(),
    );
    notifyListeners();
  }

  Future<void> setUnifiedPushEnabled(bool value) async {
    _unifiedPushEnabled = value;
    await _storage.write(
      key: PrefsService._unifiedPushEnabledKey,
      value: value.toString(),
    );
    notifyListeners();
  }

  Future<void> setWearPollSeconds(int seconds) async {
    if (!PrefsService._validRefreshSeconds.contains(seconds)) return;
    if (_wearPollSeconds == seconds) return;
    _wearPollSeconds = seconds;
    await _storage.write(
      key: PrefsService._wearPollSecondsKey,
      value: seconds.toString(),
    );
    notifyListeners();
  }
}
