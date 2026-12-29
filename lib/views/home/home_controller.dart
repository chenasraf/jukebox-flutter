import 'package:flutter/foundation.dart';
import 'package:jukebox_core/services/server_version_service.dart';

/// Decides what the home screen can show: the sections, or the notice that
/// the server's Jukebox app is missing or too old for this app.
class HomeController extends ChangeNotifier {
  bool _isLoading = true;
  bool get isLoading => _isLoading;

  JukeboxSupport _support = JukeboxSupport.unknown;
  JukeboxSupport get support => _support;

  /// True when the server can't serve the sections, so they must not call it.
  /// An unknown answer — offline, or a server that would not say — keeps the
  /// sections: they work from cache, and a wrong "missing" is a dead end.
  bool get serverAppMissing =>
      _support == JukeboxSupport.missing || _support == JukeboxSupport.outdated;

  /// Reads the server's capabilities, painting a cached answer first.
  Future<void> load() async {
    final versions = ServerVersionService.instance;
    if (versions.jukeboxSupport != JukeboxSupport.unknown) {
      _apply(versions.jukeboxSupport);
      if (versions.answeredJustNow) return;
    }
    await versions.fetch();
    _apply(versions.jukeboxSupport);
  }

  void _apply(JukeboxSupport support) {
    if (!_isLoading && support == _support) return;
    _support = support;
    _isLoading = false;
    notifyListeners();
  }
}
