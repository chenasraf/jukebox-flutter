import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:jukebox/main.dart' show appVersion;
import 'package:jukebox/views/onboarding/onboarding_pages.dart'
    show onboardingMarkSeenVersion;
import 'package:jukebox/views/onboarding/onboarding_view.dart'
    show showWhatsNewIfPending;

import 'package:jukebox_core/models/nav_section.dart';
import 'package:jukebox_core/services/prefs_service.dart';
import 'package:jukebox/services/app_link_service.dart';
import 'package:jukebox/services/share_intent_service.dart';
import 'package:jukebox/services/unified_push_service.dart';
import 'package:jukebox/utils/modal_route.dart';
import 'package:jukebox/views/audiobooks/audiobooks_section_view.dart';
import 'package:jukebox/views/music/music_section_view.dart';
import 'package:jukebox/views/playlists/playlists_section_view.dart';
import 'package:jukebox/views/podcasts/podcasts_section_view.dart';
import 'package:jukebox/views/radio/radio_section_view.dart';
import 'package:jukebox/views/search/search_view.dart';
import 'package:jukebox/views/videos/videos_section_view.dart';
import 'package:jukebox_core/services/server_version_service.dart';
import 'package:jukebox/views/notifications/notifications_controller.dart';
import 'package:jukebox/views/notifications/notifications_view.dart';
import 'package:jukebox/views/settings/settings_view.dart';
import 'package:jukebox/views/watch/watch_pairing_view.dart';
import 'package:jukebox/views/share/share_link_view.dart';
import 'package:jukebox/widgets/server_app_missing_view.dart';
import 'package:jukebox/widgets/user_menu_button.dart';
import 'home_controller.dart';
import 'home_shell.dart';

class HomeView extends StatefulWidget {
  final VoidCallback onLogout;

  const HomeView({super.key, required this.onLogout});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  late final _controller = HomeController();

  @override
  void initState() {
    super.initState();
    _controller.load();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider.value(
      value: _controller,
      child: _HomeViewBody(onLogout: widget.onLogout),
    );
  }
}

class _HomeViewBody extends StatefulWidget {
  final VoidCallback onLogout;

  const _HomeViewBody({required this.onLogout});

  @override
  State<_HomeViewBody> createState() => _HomeViewBodyState();
}

class _HomeViewBodyState extends State<_HomeViewBody>
    with WidgetsBindingObserver {
  final _notificationsController = NotificationsController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _notificationsController.load();

    // Consume any share intent that arrived before we mounted (e.g. from the
    // share sheet on a cold start).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _consumePendingShare();
      _consumePendingShareLink();
      _consumePendingWatchSetup();
      if (!mounted) return;
      final prefs = PrefsService.instance;
      if (prefs.lastSeenOnboardingVersion == null) {
        // A new account has nothing to catch up on.
        unawaited(
          prefs.setLastSeenOnboardingVersion(
            onboardingMarkSeenVersion(appVersion),
          ),
        );
      } else {
        unawaited(showWhatsNewIfPending(context, appVersion: appVersion));
      }
    });

    // Listen for share intents that arrive while the home view is mounted.
    UnifiedPushService.instance.received.addListener(
      _notificationsController.refresh,
    );
    ShareIntentService.instance.pending.addListener(_consumePendingShare);
    AppLinkService.instance.pendingLink.addListener(_consumePendingShareLink);
    AppLinkService.instance.pendingWatchSetup.addListener(
      _consumePendingWatchSetup,
    );
  }

  @override
  void dispose() {
    UnifiedPushService.instance.received.removeListener(
      _notificationsController.refresh,
    );
    ShareIntentService.instance.pending.removeListener(_consumePendingShare);
    AppLinkService.instance.pendingLink.removeListener(
      _consumePendingShareLink,
    );
    AppLinkService.instance.pendingWatchSetup.removeListener(
      _consumePendingWatchSetup,
    );
    WidgetsBinding.instance.removeObserver(this);
    _notificationsController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // The server may have gained, lost or updated Jukebox meanwhile.
      context.read<HomeController>().load();
      _notificationsController.refresh();
      _consumePendingShare();
    }
  }

  /// A shared web link opens its own screen; anything else shared is ignored.
  void _consumePendingShare() {
    final files = ShareIntentService.instance.consume();
    if (files == null || files.isEmpty || !mounted) return;
    final link = sharedLink(files);
    if (link != null) _openShareLink(link);
  }

  /// `jukebox://share?url=…` opens the same screen as a link shared from
  /// another app.
  void _consumePendingShareLink() {
    final uri = AppLinkService.instance.pendingLink.value;
    if (uri == null || uri.host != 'share' || !mounted) return;
    AppLinkService.instance.pendingLink.value = null;
    final link = linkInText(uri.queryParameters['url'] ?? '');
    if (link != null) _openShareLink(link);
  }

  void _openShareLink(Uri link) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ShareLinkView(link: link),
        fullscreenDialog: true,
      ),
    );
  }

  /// A watch handed this phone `jukebox://watch-setup`. It opens the pairing
  /// route over whatever the user was doing, because the wearer is standing
  /// there having just asked for it.
  ///
  /// Once, however many times they ask. The page is already the answer to the
  /// second ask, and a stack of copies is a back gesture that walks through
  /// screens the user has already finished with.
  void _consumePendingWatchSetup() {
    if (!AppLinkService.instance.pendingWatchSetup.value) return;
    AppLinkService.instance.pendingWatchSetup.value = false;
    if (!mounted) return;
    WatchPairingView.open(context);
  }

  Widget? _standIn(HomeController controller) {
    if (controller.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (controller.serverAppMissing) {
      return ServerAppMissingView(
        onRetry: controller.load,
        outdated: controller.support == JukeboxSupport.outdated,
      );
    }
    return null;
  }

  Widget _section(
    BuildContext context,
    NavSection section,
    HomeSectionSlots slots,
  ) => switch (section) {
    NavSection.podcasts => PodcastsSectionView(
      key: const ValueKey('podcasts'),
      scrollController: slots.scrollController,
      refreshHolder: slots.refresher,
      appBarSpec: slots.appBarSpec,
      deepLink: slots.deepLink,
    ),
    NavSection.audiobooks => AudiobooksSectionView(
      key: const ValueKey('audiobooks'),
      scrollController: slots.scrollController,
      refreshHolder: slots.refresher,
      appBarSpec: slots.appBarSpec,
      deepLink: slots.deepLink,
    ),
    NavSection.music => MusicSectionView(
      key: const ValueKey('music'),
      scrollController: slots.scrollController,
      refreshHolder: slots.refresher,
      appBarSpec: slots.appBarSpec,
      deepLink: slots.deepLink,
    ),
    NavSection.videos => VideosSectionView(
      key: const ValueKey('videos'),
      scrollController: slots.scrollController,
      refreshHolder: slots.refresher,
      appBarSpec: slots.appBarSpec,
      deepLink: slots.deepLink,
    ),
    NavSection.radio => RadioSectionView(
      key: const ValueKey('radio'),
      scrollController: slots.scrollController,
      refreshHolder: slots.refresher,
      appBarSpec: slots.appBarSpec,
      deepLink: slots.deepLink,
    ),
    NavSection.playlists => PlaylistsSectionView(
      key: const ValueKey('playlists'),
      scrollController: slots.scrollController,
      refreshHolder: slots.refresher,
      appBarSpec: slots.appBarSpec,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<HomeController>();
    // Rebuild when the nav order changes so a setting tweak applies live.
    context.watch<PrefsService>();

    // Settings, notifications and the rest of the account menu's screens
    // open over the whole shell: they are about the app rather than a
    // section, and settings can hide the very section they would sit in.
    UserMenuButton userMenu({required bool showName}) => UserMenuButton(
      onOpenSettings: () {
        Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const SettingsView()));
      },
      onLogout: widget.onLogout,
      notifications: _notificationsController,
      onOpenNotifications: () {
        Navigator.of(context).push(
          adaptiveModalRoute(
            context,
            NotificationsView(controller: _notificationsController),
          ),
        );
      },
      showName: showName,
    );

    return HomeShell(
      order: PrefsService.instance.enabledNavOrder,
      standIn: _standIn(controller),
      sectionBuilder: _section,
      userMenu: userMenu,
      onSearch: (section) => openLibrarySearch(context, section: section),
    );
  }
}
