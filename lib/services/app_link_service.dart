import 'package:app_links/app_links.dart';
import 'package:flutter/foundation.dart';
import 'package:quick_actions/quick_actions.dart';

import 'package:jukebox_core/utils/platform_info.dart';

/// Resolves OS-level requests to open something in the app. Owns the custom
/// URL scheme (`app_links`) and launcher quick actions (`quick_actions`). The
/// home view observes the pending notifiers and navigates when a request
/// lands.
class AppLinkService {
  AppLinkService._();
  static final AppLinkService instance = AppLinkService._();

  static const scheme = 'jukebox';
  static const _watchSetupHost = 'watch-setup';

  /// A watch asking this phone to open its pairing screen.
  final ValueNotifier<bool> pendingWatchSetup = ValueNotifier(false);

  /// Any other `jukebox://` link, for the screen that knows what it names.
  final ValueNotifier<Uri?> pendingLink = ValueNotifier(null);

  /// The type of the launcher quick action that was picked.
  final ValueNotifier<String?> pendingQuickAction = ValueNotifier(null);

  AppLinks? _appLinks;
  final QuickActions _quickActions = const QuickActions();

  Future<void> init() async {
    if (!PlatformInfo.isMobile) return;
    _appLinks = AppLinks();
    // Every link, the one that cold-started the app included: the plugin holds
    // the launch URI and hands it to the first subscriber. Asking for it again
    // with `getInitialLink` would deliver it twice — and a request to open
    // something, answered twice, opens it twice.
    //
    // The singleton lives for the app's lifetime, so the subscription is never
    // cancelled and there is never a second subscriber to miss the replay.
    _appLinks!.uriLinkStream.listen(handleUri, onError: (_) {});
    _quickActions.initialize((type) => pendingQuickAction.value = type);
  }

  @visibleForTesting
  void handleUri(Uri uri) {
    if (uri.scheme != scheme) return;
    if (uri.host == _watchSetupHost) {
      pendingWatchSetup.value = true;
      return;
    }
    pendingLink.value = uri;
  }

  /// Publish launcher quick actions (long-press the app icon). Android caps
  /// the visible count, so only the first few appear.
  Future<void> setShortcuts(List<ShortcutItem> items) async {
    if (!PlatformInfo.isMobile) return;
    try {
      await _quickActions.setShortcutItems(items);
    } catch (_) {}
  }
}
