import 'dart:async';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/services/api_client.dart';
import 'package:jukebox_core/services/auth_service.dart';
import 'package:jukebox_core/services/cache_store.dart';
import 'services/background_notification_task.dart';
import 'package:jukebox_core/services/cert_trust_service.dart';
import 'package:jukebox_core/services/diagnostic_log.dart';
import 'package:jukebox_core/services/locale_service.dart';
import 'services/app_link_service.dart';
import 'services/audiobook_service.dart';
import 'services/localizations_delegates.dart';
import 'services/image_cache_service.dart';
import 'services/local_notifications_service.dart';
import 'package:jukebox_core/services/nn_localizations.dart';
import 'services/podcast_service.dart';
import 'services/startup_caches.dart';
import 'package:jukebox_core/services/prefs_service.dart';
import 'package:jukebox_core/services/reachability_service.dart';
import 'package:jukebox_core/services/server_version_service.dart';
import 'services/share_intent_service.dart';
import 'services/unified_push_service.dart';
import 'services/wear_mirror_host.dart';
import 'services/wear_appearance_host.dart';
import 'services/wear_pairing_host.dart';
import 'services/wear_relay_host.dart';
import 'package:jukebox_core/services/theming_service.dart';
import 'services/window_service.dart';
import 'theme/app_theme.dart';
import 'downloads/download_manager.dart';
import 'downloads/downloads_setup.dart';
import 'cast/cast_setup.dart';
import 'player/audio_handler.dart';
import 'player/audiobook_progress.dart';
import 'player/listening_sync.dart';
import 'player/player_controller.dart';
import 'views/player/player_scope.dart';
import 'package:jukebox_core/sync/sync_drop_notices.dart';
import 'package:jukebox_core/sync/sync_manager.dart';
import 'package:jukebox_core/utils/platform_info.dart';
import 'package:jukebox_core/widgets/legacy_material_bridge.dart';
import 'utils/app_toast.dart';
import 'utils/form_factor.dart';
import 'views/home/home_view.dart';
import 'views/login/login_view.dart';
import 'views/notifications_intro/notifications_intro_view.dart';
import 'views/onboarding/onboarding_pages.dart';
import 'views/player/video_area.dart';
import 'widgets/mac_title_bar.dart';
import 'widgets/server_redirect_banner.dart';
import 'widgets/session_expired_banner.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

/// Suppress a burst of 403 toasts (e.g. SyncManager flushing several queued
/// ops that all violate the same revoked permission) down to one.
DateTime? _lastForbiddenToast;

void _showPermissionDeniedToast() {
  final now = DateTime.now();
  if (_lastForbiddenToast != null &&
      now.difference(_lastForbiddenToast!) < const Duration(seconds: 3)) {
    return;
  }
  _lastForbiddenToast = now;
  showAppToast(message: m.common.permissionDenied, kind: ToastKind.error);
}

void _showSyncDropToast(SyncDropReport report) {
  showAppToast(
    message: report.message,
    kind: ToastKind.error,
    duration: const Duration(seconds: 8),
    action: ToastAction(
      label: m.sync.retry,
      onPressed: () => SyncDropNotices.instance.retry(report),
    ),
  );
}

/// Resolved at startup from `package_info_plus`. Defaulted to the bundled
/// onboarding baseline so anything that reads it before main() finishes still
/// has a sane value to compare against.
String appVersion = kAppOnboardingFirstVersion;

void main(List<String> args) async {
  WidgetsFlutterBinding.ensureInitialized();

  // A push that arrives with no app engine alive starts this one headless.
  if (args.contains(unifiedPushBackgroundArg)) {
    await runUnifiedPushBackground();
    return;
  }
  // Core's image providers have no store until one is installed.
  ImageCacheService.instance.install();

  unawaited(DiagnosticLog.instance.init());
  DiagnosticLog.instance.installErrorHandlers();

  if (kDebugMode) {
    WakelockPlus.enable();
  }

  // intl ships no Nynorsk (nn) data, so register it before the first frame or
  // the nn localization delegates throw when building their DateFormats.
  registerNnLocaleData();

  // Independent platform-channel reads run concurrently to roughly halve
  // cold-start wall-clock on the pre-frame critical path.
  await Future.wait([
    AuthService.instance.loadCredentials(),
    PrefsService.instance.load(),
    CertTrustService.instance.load(),
    LocalNotificationsService.instance.init(),
    PackageInfo.fromPlatform().then((info) => appVersion = info.version),
  ]);
  DiagnosticLog.instance.info('app', 'Started $appVersion');
  // Ahead of the rest of startup: on macOS the window is waiting on this to
  // appear at all, and every desktop wants its frame settled before the first
  // frame is painted into it.
  await WindowService.instance.restore();
  InputKindService.instance.attach();
  // Install pinned-cert HttpOverrides before any HTTP call fires so user-trusted
  // self-signed certs are accepted from the first request (fetches start below).
  CertTrustService.instance.install();
  // Seed the auth profile from cache so display name / server language / first
  // day of week are available on first frame without waiting for the network.
  AuthService.instance.hydrateFromCache();
  ThemingService.instance.loadCached();
  registerListeningSync();
  registerAudiobookProgressSync();
  AudiobookService.instance.registerSync();
  PodcastService.instance.registerSync();
  final downloads = initDownloads();

  if (AuthService.instance.isLoggedIn) {
    // Awaited: the home view needs these on first frame to avoid an empty flash.
    await Future.wait([
      loadStartupCaches(),
      downloads.load(),
      ServerVersionService.instance.loadCached(),
      SyncManager.instance.init(),
    ]);
    // Network-bound refreshes kept off the critical path; the cached theme color
    // already drives the initial paint. ServerVersionService must land before
    // ThemingService — on NC ≥ 34 the theme color comes from the cached
    // capabilities `theming` block.
    //
    // Exception: with unseen onboarding pending, await the capabilities fetch
    // (short timeout so offline launches still proceed) so onboarding's
    // server-version checks don't fire off stale cached capabilities.
    if (hasPendingOnboardingCandidates(
      PrefsService.instance.lastSeenOnboardingVersion,
    )) {
      await ServerVersionService.instance.fetch().timeout(
        const Duration(seconds: 2),
        onTimeout: () {},
      );
      unawaited(ThemingService.instance.fetchTheme());
    } else {
      unawaited(
        ServerVersionService.instance.fetch().then(
          (_) => ThemingService.instance.fetchTheme(),
        ),
      );
    }
    // Re-apply the locale once the user profile lands — if there's no saved
    // locale pref, the effective locale falls back to the Nextcloud user
    // language, which isn't known until [refreshUserState] completes.
    unawaited(
      AuthService.instance.refreshUserState().then(
        (_) => LocaleService.instance.apply(),
      ),
    );
    unawaited(
      UnifiedPushService.instance.init().then(
        (_) => applyNotificationDelivery(),
      ),
    );
    // Answers a paired watch for as long as this process lives. It hides
    // itself on a build with no Data Layer, so there is nothing to gate here.
    unawaited(WearMirrorHost.instance.init());
  }
  LocaleService.instance.apply();
  final player = initPlayback(
    // The media notification is what carries playback controls on Android
    // 13 and later, so the grant is asked for when it first matters.
    beforeFirstPlay: PlatformInfo.isAndroid
        ? () => LocalNotificationsService.instance.requestPermission()
        : null,
  );
  initCasting(player);
  ApiClient.onForbidden = _showPermissionDeniedToast;
  SyncDropNotices.instance
    ..start()
    ..reports.listen(_showSyncDropToast);
  // A debounced cache write needs somewhere to land before the process goes,
  // and a queue waiting out a backoff needs telling when a link returns.
  CacheStore.installPauseCheckpoint();
  ReachabilityService.instance.start();
  unawaited(ShareIntentService.instance.init());
  unawaited(AppLinkService.instance.init());
  // Unconditional, unlike the mirror: a watch asking a signed-out phone is the
  // likeliest failure of the whole flow, and the refusal that stops it
  // retrying is the one answer a phone with no credential can still give.
  // Then say how this phone draws itself, which only means anything once the
  // pairing host knows whether there is a watch to say it to.
  // The relay joins them for the same reason the appearance host does: it
  // serves the paired watch only, so it has nothing to answer until the
  // pairing host knows who that is.
  unawaited(
    WearPairingHost.instance.init().then((_) async {
      await WearAppearanceHost.instance.init();
      await WearRelayHost.instance.init();
    }),
  );
  runApp(const JukeboxApp());
}

class JukeboxApp extends StatefulWidget {
  const JukeboxApp({super.key});

  @override
  State<JukeboxApp> createState() => JukeboxAppState();
}

class _EscapePopWrapper extends StatelessWidget {
  final Widget child;
  const _EscapePopWrapper({required this.child});

  @override
  Widget build(BuildContext context) {
    return Shortcuts(
      shortcuts: const <ShortcutActivator, Intent>{
        SingleActivator(LogicalKeyboardKey.escape): _PopRouteIntent(),
      },
      child: Actions(
        actions: <Type, Action<Intent>>{_PopRouteIntent: _PopRouteAction()},
        child: child,
      ),
    );
  }
}

class _PopRouteIntent extends Intent {
  const _PopRouteIntent();
}

class _PopRouteAction extends Action<_PopRouteIntent> {
  @override
  Object? invoke(covariant _PopRouteIntent intent) {
    // Asked even with nothing above home, whose own back handling closes the
    // player and walks back through the section's pages.
    rootNavigatorKey.currentState?.maybePop();
    return null;
  }
}

class JukeboxAppState extends State<JukeboxApp> {
  bool _isLoggedIn = AuthService.instance.isLoggedIn;

  @override
  void initState() {
    super.initState();
    LocaleService.instance.addListener(_rebuild);
    ThemingService.instance.addListener(_rebuild);
  }

  @override
  void dispose() {
    LocaleService.instance.removeListener(_rebuild);
    ThemingService.instance.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  /// Pick the next route for a logged-in user: the notifications intro, then
  /// home. What's new runs over home itself.
  String _nextPostLoginRoute() {
    if (!PrefsService.instance.notificationsIntroSeen) {
      return '/notifications-intro';
    }
    return '/home';
  }

  /// True while the re-authentication screen the banner offers is on the stack.
  bool _reauthOpen = false;

  /// Re-authentication keeps the user where they were: the sign-in screen is
  /// pushed over the app and popped on success, so the caches, the open route
  /// and the held sync queue all survive the round trip.
  Future<void> _onReauthRequested() async {
    final navigator = rootNavigatorKey.currentState;
    if (navigator == null) return;
    setState(() => _reauthOpen = true);
    await navigator.push(
      MaterialPageRoute(
        builder: (_) => LoginView(
          onLoginSuccess: () async {
            await ServerVersionService.instance.fetch();
            await ThemingService.instance.fetchTheme();
            navigator.pop();
          },
        ),
      ),
    );
    if (mounted) setState(() => _reauthOpen = false);
  }

  Future<void> _onLoginSuccess() async {
    await ServerVersionService.instance.fetch();
    await ThemingService.instance.fetchTheme();
    final player = PlayerController.maybeInstance;
    if (player != null) {
      player.restore();
      unawaited(player.refreshSettings());
    }
    unawaited(DownloadManager.maybeInstance?.load());
    _isLoggedIn = true;
    rootNavigatorKey.currentState?.pushReplacementNamed(_nextPostLoginRoute());
    if (mounted) setState(() {});
  }

  void _onIntroDone() {
    rootNavigatorKey.currentState?.pushReplacementNamed('/home');
  }

  /// Cold-start widget for a logged-in user. Mirrors [_nextPostLoginRoute] but
  /// returns a widget instead of a route name so it can plug directly into
  /// `onGenerateInitialRoutes`.
  Widget _resolveLoggedInInitial() {
    final route = _nextPostLoginRoute();
    switch (route) {
      case '/notifications-intro':
        return NotificationsIntroView(onDone: _onIntroDone);
      default:
        return HomeView(onLogout: _onLogout);
    }
  }

  Future<void> _onLogout() async {
    await PlayerController.maybeInstance?.clear();
    // Before the credentials go: the account's folder is named after them.
    await DownloadManager.maybeInstance?.clearAccount();
    await UnifiedPushService.instance.disable();
    await cancelBackgroundNotificationPoll();
    await LocalNotificationsService.instance.cancelAll();
    await AuthService.instance.logout();
    ThemingService.instance.clear();
    ServerVersionService.instance.clear();
    WearMirrorHost.instance.forget();
    await Future.wait([
      PrefsService.instance.clear(),
      clearStartupCaches(),
      ImageCacheService.instance.manager.emptyCache(),
      SyncManager.instance.reset(),
    ]);
    _isLoggedIn = false;
    rootNavigatorKey.currentState?.pushReplacementNamed('/login');
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final color = ThemingService.instance.effectiveColor;
    final locale = LocaleService.instance.effectiveLocale;
    final player = PlayerController.maybeInstance;
    return ChangeNotifierProvider<PrefsService>.value(
      value: PrefsService.instance,
      child: Directionality(
        textDirection: LocaleService.instance.textDirection,
        child: _withPlayer(
          player,
          MaterialApp(
            // Key on an explicit-change counter, not the locale value: a
            // background locale re-resolution must update translations in place,
            // not rebuild the navigator and close whatever route is open.
            key: ValueKey(LocaleService.instance.revision),
            debugShowCheckedModeBanner: false,
            navigatorKey: rootNavigatorKey,
            locale: locale,
            supportedLocales: supportedLocales,
            localizationsDelegates: localizationsDelegates,
            title: m.common.appTitle,
            theme: buildAppTheme(color, Brightness.light),
            darkTheme: buildAppTheme(color, Brightness.dark),
            themeMode: ThemingService.instance.themeMode,
            builder: (context, child) {
              if (child == null) return const SizedBox.shrink();
              final wrapped = PlatformInfo.isDesktopHost
                  ? _EscapePopWrapper(child: child)
                  : child;
              // The title bar is the window's own chrome and stands outside the
              // app: above the toasts, which belong to what the app is doing.
              return LegacyMaterialBridge(
                child: InputKindScope(
                  child: MacTitleBar(
                    // Outermost within the app, so a toast floats over routes,
                    // sheets and dialogs alike. It owns the overlay the toasts
                    // are inserted into, and sets the text direction for
                    // everything under it.
                    child: AppToastHost(
                      textDirection: LocaleService.instance.textDirection,
                      child: SessionExpiredBanner(
                        suppressed: _reauthOpen,
                        onSignIn: _onReauthRequested,
                        child: ServerRedirectBanner(
                          suppressed: _reauthOpen,
                          onSignIn: _onReauthRequested,
                          child: PipLayout(child: wrapped),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
            onGenerateInitialRoutes: (initialRoute) => [
              MaterialPageRoute(
                builder: (_) => _isLoggedIn
                    ? _resolveLoggedInInitial()
                    : LoginView(onLoginSuccess: _onLoginSuccess),
              ),
            ],
            onGenerateRoute: (settings) {
              switch (settings.name) {
                case '/home':
                  return MaterialPageRoute(
                    builder: (_) => HomeView(onLogout: _onLogout),
                  );
                case '/notifications-intro':
                  return MaterialPageRoute(
                    builder: (_) =>
                        NotificationsIntroView(onDone: _onIntroDone),
                  );
                case '/login':
                default:
                  return MaterialPageRoute(
                    builder: (_) => LoginView(onLoginSuccess: _onLoginSuccess),
                  );
              }
            },
          ),
        ),
      ),
    );
  }

  static Widget _withPlayer(PlayerController? player, Widget app) =>
      player == null ? app : PlayerScope(player: player, child: app);
}
