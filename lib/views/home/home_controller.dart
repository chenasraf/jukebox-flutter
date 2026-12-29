import 'package:flutter/foundation.dart';
import 'package:jukebox_core/services/server_version_service.dart';

/// Decides what the home screen can show: the sections, or the notice that
/// the Jukebox app is missing from the server.
class HomeController extends ChangeNotifier {
  bool _isLoading = true;
  bool get isLoading => _isLoading;

  /// True when the Jukebox app is not enabled on the user's Nextcloud.
  bool _serverAppMissing = false;
  bool get serverAppMissing => _serverAppMissing;

  Future<void> load() async {
    final versions = ServerVersionService.instance;
    // A cached answer paints at once; a fresh one follows.
    if (versions.jukeboxInstalled != null) _apply(versions.jukeboxInstalled!);
    await versions.fetch();
    // Unknown — offline, or a server that would not say — keeps the
    // sections: they work from cache, and a wrong "missing" is a dead end.
    _apply(versions.jukeboxInstalled ?? true);
  }

  void _apply(bool installed) {
    _serverAppMissing = !installed;
    _isLoading = false;
    notifyListeners();
  }
}
