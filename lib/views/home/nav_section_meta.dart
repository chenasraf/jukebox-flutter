import 'package:material_ui/material_ui.dart';

import 'package:jukebox_core/i18n.dart';
import 'package:jukebox_core/models/nav_section.dart';

/// The name the navigation and settings give [section].
String navSectionTitle(NavSection section) => switch (section) {
  NavSection.podcasts => m.nav.podcasts,
  NavSection.audiobooks => m.nav.audiobooks,
  NavSection.music => m.nav.music,
  NavSection.videos => m.nav.videos,
  NavSection.radio => m.nav.radio,
  NavSection.playlists => m.nav.playlists,
};

IconData navSectionIcon(NavSection section) => switch (section) {
  NavSection.podcasts => Icons.podcasts,
  NavSection.audiobooks => Icons.auto_stories_outlined,
  NavSection.music => Icons.library_music_outlined,
  NavSection.videos => Icons.movie_outlined,
  NavSection.radio => Icons.radio_outlined,
  NavSection.playlists => Icons.queue_music_rounded,
};
