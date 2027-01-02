// GENERATED FILE, do not edit!
// ignore_for_file: annotate_overrides, non_constant_identifier_names, prefer_single_quotes, unused_element, unused_field, unnecessary_string_interpolations, unnecessary_brace_in_string_interps
import 'package:i18n/i18n.dart' as i18n;

String get _languageCode => 'en';
String _plural(
  int count, {
  String? zero,
  String? one,
  String? two,
  String? few,
  String? many,
  String? other,
}) => i18n.plural(
  count,
  _languageCode,
  zero: zero,
  one: one,
  two: two,
  few: few,
  many: many,
  other: other,
);
String _ordinal(
  int count, {
  String? zero,
  String? one,
  String? two,
  String? few,
  String? many,
  String? other,
}) => i18n.ordinal(
  count,
  _languageCode,
  zero: zero,
  one: one,
  two: two,
  few: few,
  many: many,
  other: other,
);
String _cardinal(
  int count, {
  String? zero,
  String? one,
  String? two,
  String? few,
  String? many,
  String? other,
}) => i18n.cardinal(
  count,
  _languageCode,
  zero: zero,
  one: one,
  two: two,
  few: few,
  many: many,
  other: other,
);

class Messages {
  const Messages();
  String get locale => "en";
  String get languageCode => "en";
  CommonMessages get common => CommonMessages(this);
  LoginMessages get login => LoginMessages(this);
  HomeMessages get home => HomeMessages(this);
  NavMessages get nav => NavMessages(this);
  PodcastsMessages get podcasts => PodcastsMessages(this);
  AudiobooksMessages get audiobooks => AudiobooksMessages(this);
  MusicMessages get music => MusicMessages(this);
  RadioMessages get radio => RadioMessages(this);
  VideosMessages get videos => VideosMessages(this);
  YoutubeMessages get youtube => YoutubeMessages(this);
  PlaylistsMessages get playlists => PlaylistsMessages(this);
  PlayerMessages get player => PlayerMessages(this);
  CastMessages get cast => CastMessages(this);
  DownloadsMessages get downloads => DownloadsMessages(this);
  OnboardingMessages get onboarding => OnboardingMessages(this);
  NotificationsIntroMessages get notificationsIntro =>
      NotificationsIntroMessages(this);
  AboutMessages get about => AboutMessages(this);
  SettingsMessages get settings => SettingsMessages(this);
  NotificationsMessages get notifications => NotificationsMessages(this);
  ShareMessages get share => ShareMessages(this);
  SearchMessages get search => SearchMessages(this);
  SyncMessages get sync => SyncMessages(this);
  WearMessages get wear => WearMessages(this);
  WatchMessages get watch => WatchMessages(this);
}

class CommonMessages {
  final Messages _parent;
  const CommonMessages(this._parent);

  /// ```dart
  /// "Jukebox"
  /// ```
  String get appTitle => """Jukebox""";

  /// ```dart
  /// "Add"
  /// ```
  String get add => """Add""";

  /// ```dart
  /// "Cancel"
  /// ```
  String get cancel => """Cancel""";

  /// ```dart
  /// "Retry"
  /// ```
  String get retry => """Retry""";

  /// ```dart
  /// "Refresh"
  /// ```
  String get refresh => """Refresh""";

  /// ```dart
  /// "Logout"
  /// ```
  String get logout => """Logout""";

  /// ```dart
  /// "Copy"
  /// ```
  String get copy => """Copy""";

  /// ```dart
  /// "Copied"
  /// ```
  String get copied => """Copied""";

  /// ```dart
  /// "Done"
  /// ```
  String get closeDialog => """Done""";

  /// ```dart
  /// "Dismiss"
  /// ```
  String get dismiss => """Dismiss""";

  /// ```dart
  /// "Select all"
  /// ```
  String get selectAll => """Select all""";

  /// ```dart
  /// "Clear selection"
  /// ```
  String get clearSelection => """Clear selection""";

  /// ```dart
  /// "Search"
  /// ```
  String get search => """Search""";

  /// ```dart
  /// "Clear"
  /// ```
  String get clear => """Clear""";

  /// ```dart
  /// "More"
  /// ```
  String get more => """More""";

  /// ```dart
  /// "Sort"
  /// ```
  String get sort => """Sort""";

  /// ```dart
  /// "Name"
  /// ```
  String get sortName => """Name""";

  /// ```dart
  /// "Title"
  /// ```
  String get sortTitle => """Title""";

  /// ```dart
  /// "Artist"
  /// ```
  String get sortArtist => """Artist""";

  /// ```dart
  /// "Author"
  /// ```
  String get sortAuthor => """Author""";

  /// ```dart
  /// "Channel"
  /// ```
  String get sortChannel => """Channel""";

  /// ```dart
  /// "Country"
  /// ```
  String get sortCountry => """Country""";

  /// ```dart
  /// "Newest first"
  /// ```
  String get sortNewest => """Newest first""";

  /// ```dart
  /// "Most songs"
  /// ```
  String get sortMostSongs => """Most songs""";

  /// ```dart
  /// "Most items"
  /// ```
  String get sortMostItems => """Most items""";

  /// ```dart
  /// "Recently added"
  /// ```
  String get sortRecentlyAdded => """Recently added""";

  /// ```dart
  /// "Recently changed"
  /// ```
  String get sortRecentlyChanged => """Recently changed""";

  /// ```dart
  /// "Year"
  /// ```
  String get sortYear => """Year""";

  /// ```dart
  /// "You don't have permission to do that"
  /// ```
  String get permissionDenied => """You don't have permission to do that""";

  /// ```dart
  /// "Sign-in expired"
  /// ```
  String get sessionExpiredTitle => """Sign-in expired""";

  /// ```dart
  /// "The server is no longer accepting your sign-in. Your data is still here, and any changes you make wait until you sign in again."
  /// ```
  String get sessionExpiredBody =>
      """The server is no longer accepting your sign-in. Your data is still here, and any changes you make wait until you sign in again.""";

  /// ```dart
  /// "Sign in again"
  /// ```
  String get signInAgain => """Sign in again""";

  /// ```dart
  /// "Server address has moved"
  /// ```
  String get serverMovedTitle => """Server address has moved""";

  /// ```dart
  /// "Your server now answers at ${address}. Changes you make wait here until the app uses the new address."
  /// ```
  String serverMovedBody(String address) =>
      """Your server now answers at ${address}. Changes you make wait here until the app uses the new address.""";

  /// ```dart
  /// "Your server is sending changes to another address, so they can't be saved. They wait here until you sign in again with the server's current address."
  /// ```
  String get serverMovedUnknownBody =>
      """Your server is sending changes to another address, so they can't be saved. They wait here until you sign in again with the server's current address.""";

  /// ```dart
  /// "Use new address"
  /// ```
  String get useNewAddress => """Use new address""";

  /// ```dart
  /// "Undo"
  /// ```
  String get undo => """Undo""";

  /// ```dart
  /// "Type to filter..."
  /// ```
  String get searchHint => """Type to filter...""";

  /// ```dart
  /// "Clear search"
  /// ```
  String get clearSearch => """Clear search""";
}

class LoginMessages {
  final Messages _parent;
  const LoginMessages(this._parent);

  /// ```dart
  /// "Connect to your Nextcloud instance"
  /// ```
  String get connectToNextcloud => """Connect to your Nextcloud instance""";

  /// ```dart
  /// "Server URL"
  /// ```
  String get serverUrl => """Server URL""";

  /// ```dart
  /// "cloud.example.com"
  /// ```
  String get serverUrlHint => """cloud.example.com""";

  /// ```dart
  /// "Connect"
  /// ```
  String get connect => """Connect""";

  /// ```dart
  /// """
  /// Waiting for authentication...
  /// Please complete login in your browser.
  /// """
  /// ```
  String get waitingForAuth => """Waiting for authentication...
Please complete login in your browser.""";

  /// ```dart
  /// "Could not connect to server. Please check the URL."
  /// ```
  String get couldNotConnect =>
      """Could not connect to server. Please check the URL.""";

  /// ```dart
  /// "Login failed. Please try again."
  /// ```
  String get loginFailed => """Login failed. Please try again.""";

  /// ```dart
  /// "See details"
  /// ```
  String get seeDetails => """See details""";

  /// ```dart
  /// "Error details"
  /// ```
  String get errorDetailsTitle => """Error details""";

  /// ```dart
  /// "Untrusted certificate"
  /// ```
  String get untrustedCertTitle => """Untrusted certificate""";

  /// ```dart
  /// "${host} is using a certificate that isn't trusted by your device — usually because it's self-signed. Confirm the fingerprint matches the one your server admin gave you before trusting it."
  /// ```
  String untrustedCertBody(String host) =>
      """${host} is using a certificate that isn't trusted by your device — usually because it's self-signed. Confirm the fingerprint matches the one your server admin gave you before trusting it.""";

  /// ```dart
  /// "Only trust this certificate if you recognize the fingerprint. Trusting a certificate from someone you don't expect can let an attacker read your traffic."
  /// ```
  String get untrustedCertWarning =>
      """Only trust this certificate if you recognize the fingerprint. Trusting a certificate from someone you don't expect can let an attacker read your traffic.""";

  /// ```dart
  /// "Trust certificate"
  /// ```
  String get trustCertificate => """Trust certificate""";

  /// ```dart
  /// "SHA-256 fingerprint"
  /// ```
  String get certFingerprint => """SHA-256 fingerprint""";

  /// ```dart
  /// "Subject"
  /// ```
  String get certSubject => """Subject""";

  /// ```dart
  /// "Issuer"
  /// ```
  String get certIssuer => """Issuer""";

  /// ```dart
  /// "Valid"
  /// ```
  String get certValidity => """Valid""";

  /// ```dart
  /// "Sign in with an app password instead"
  /// ```
  String get useAppPassword => """Sign in with an app password instead""";

  /// ```dart
  /// "Sign in with your browser instead"
  /// ```
  String get useBrowserLogin => """Sign in with your browser instead""";

  /// ```dart
  /// "Username"
  /// ```
  String get username => """Username""";

  /// ```dart
  /// "App password"
  /// ```
  String get appPassword => """App password""";

  /// ```dart
  /// "Create an app password in Nextcloud under Settings → Security → Devices & sessions. Use this if the browser login won't open or your server uses a self-signed certificate."
  /// ```
  String get appPasswordHelp =>
      """Create an app password in Nextcloud under Settings → Security → Devices & sessions. Use this if the browser login won't open or your server uses a self-signed certificate.""";

  /// ```dart
  /// "Please enter your username and app password."
  /// ```
  String get appPasswordMissing =>
      """Please enter your username and app password.""";

  /// ```dart
  /// "Sign in"
  /// ```
  String get signIn => """Sign in""";

  /// ```dart
  /// "Couldn't reach the server. Check the address, and your network or VPN connection."
  /// ```
  String get couldNotReachServer =>
      """Couldn't reach the server. Check the address, and your network or VPN connection.""";

  /// ```dart
  /// "The server took too long to respond. Check your network or VPN connection and try again."
  /// ```
  String get connectionTimeout =>
      """The server took too long to respond. Check your network or VPN connection and try again.""";

  /// ```dart
  /// "Signed in, but this device couldn't save your sign-in. Clear Jukebox's storage in your device settings, then sign in again."
  /// ```
  String get couldNotSaveSignIn =>
      """Signed in, but this device couldn't save your sign-in. Clear Jukebox's storage in your device settings, then sign in again.""";

  /// ```dart
  /// "Couldn't read the server's certificate to verify it. The connection may be unstable, or the server may be unreachable."
  /// ```
  String get certProbeFailed =>
      """Couldn't read the server's certificate to verify it. The connection may be unstable, or the server may be unreachable.""";
}

class HomeMessages {
  final Messages _parent;
  const HomeMessages(this._parent);

  /// ```dart
  /// "Jukebox is not installed"
  /// ```
  String get serverAppMissingTitle => """Jukebox is not installed""";

  /// ```dart
  /// "This app is a client for the Jukebox app on Nextcloud. It looks like Jukebox isn't installed on your server yet. Ask your administrator to install it from the Nextcloud app store, or install it yourself if you have admin access."
  /// ```
  String get serverAppMissingBody =>
      """This app is a client for the Jukebox app on Nextcloud. It looks like Jukebox isn't installed on your server yet. Ask your administrator to install it from the Nextcloud app store, or install it yourself if you have admin access.""";

  /// ```dart
  /// "Open Nextcloud apps"
  /// ```
  String get openAppStore => """Open Nextcloud apps""";

  /// ```dart
  /// "Learn more"
  /// ```
  String get learnMore => """Learn more""";

  /// ```dart
  /// "Jukebox needs an update"
  /// ```
  String get serverAppOutdatedTitle => """Jukebox needs an update""";

  /// ```dart
  /// "This app needs Jukebox ${version} or later on your Nextcloud. Ask your administrator to update it from the Nextcloud app store, or update it yourself if you have admin access."
  /// ```
  String serverAppOutdatedBody(String version) =>
      """This app needs Jukebox ${version} or later on your Nextcloud. Ask your administrator to update it from the Nextcloud app store, or update it yourself if you have admin access.""";
}

class NavMessages {
  final Messages _parent;
  const NavMessages(this._parent);

  /// ```dart
  /// "Podcasts"
  /// ```
  String get podcasts => """Podcasts""";

  /// ```dart
  /// "Audiobooks"
  /// ```
  String get audiobooks => """Audiobooks""";

  /// ```dart
  /// "Music"
  /// ```
  String get music => """Music""";

  /// ```dart
  /// "Videos"
  /// ```
  String get videos => """Videos""";

  /// ```dart
  /// "Radio"
  /// ```
  String get radio => """Radio""";

  /// ```dart
  /// "Playlists"
  /// ```
  String get playlists => """Playlists""";
}

class PodcastsMessages {
  final Messages _parent;
  const PodcastsMessages(this._parent);

  /// ```dart
  /// "Continue listening"
  /// ```
  String get continueListening => """Continue listening""";

  /// ```dart
  /// "Subscriptions"
  /// ```
  String get subscriptions => """Subscriptions""";

  /// ```dart
  /// "No podcasts yet"
  /// ```
  String get emptyTitle => """No podcasts yet""";

  /// ```dart
  /// "Podcasts you subscribe to in Jukebox on Nextcloud show up here."
  /// ```
  String get emptyBody =>
      """Podcasts you subscribe to in Jukebox on Nextcloud show up here.""";

  /// ```dart
  /// "Couldn't load your podcasts"
  /// ```
  String get loadFailed => """Couldn't load your podcasts""";

  /// ```dart
  /// "Couldn't load the episodes"
  /// ```
  String get episodesLoadFailed => """Couldn't load the episodes""";

  /// ```dart
  /// "Show as grid"
  /// ```
  String get showAsGrid => """Show as grid""";

  /// ```dart
  /// "Show as list"
  /// ```
  String get showAsList => """Show as list""";

  /// ```dart
  /// "Favorite"
  /// ```
  String get favorite => """Favorite""";

  /// ```dart
  /// "Played"
  /// ```
  String get played => """Played""";

  /// ```dart
  /// "Saved on server"
  /// ```
  String get downloaded => """Saved on server""";

  /// ```dart
  /// "${time} left"
  /// ```
  String timeLeft(String time) => """${time} left""";

  /// ```dart
  /// "${hours} h ${minutes} min"
  /// ```
  String durationHoursMinutes(int hours, int minutes) =>
      """${hours} h ${minutes} min""";

  /// ```dart
  /// "${hours} h"
  /// ```
  String durationHours(int hours) => """${hours} h""";

  /// ```dart
  /// "${minutes} min"
  /// ```
  String durationMinutes(int minutes) => """${minutes} min""";

  /// ```dart
  /// "Under a minute"
  /// ```
  String get durationUnderMinute => """Under a minute""";

  /// ```dart
  /// "Newest first"
  /// ```
  String get newestFirst => """Newest first""";

  /// ```dart
  /// "Oldest first"
  /// ```
  String get oldestFirst => """Oldest first""";

  /// ```dart
  /// "Hide played episodes"
  /// ```
  String get hidePlayed => """Hide played episodes""";

  /// ```dart
  /// "${_plural(count, one: '1 episode', many: '${count} episodes')}"
  /// ```
  String episodeCount(int count) =>
      """${_plural(count, one: '1 episode', many: '${count} episodes')}""";

  /// ```dart
  /// "No episodes yet"
  /// ```
  String get noEpisodes => """No episodes yet""";

  /// ```dart
  /// "You've played every episode"
  /// ```
  String get allEpisodesPlayed => """You've played every episode""";

  /// ```dart
  /// "Show more"
  /// ```
  String get showMore => """Show more""";

  /// ```dart
  /// "Show less"
  /// ```
  String get showLess => """Show less""";

  /// ```dart
  /// "Show notes"
  /// ```
  String get showNotes => """Show notes""";

  /// ```dart
  /// "This episode has no show notes."
  /// ```
  String get noShowNotes => """This episode has no show notes.""";

  /// ```dart
  /// "Couldn't load the show notes"
  /// ```
  String get notesLoadFailed => """Couldn't load the show notes""";

  /// ```dart
  /// "Couldn't save the setting"
  /// ```
  String get settingFailed => """Couldn't save the setting""";

  /// ```dart
  /// "Untitled episode"
  /// ```
  String get untitledEpisode => """Untitled episode""";

  /// ```dart
  /// "Mark as played"
  /// ```
  String get markPlayed => """Mark as played""";

  /// ```dart
  /// "Mark as played up to here"
  /// ```
  String get markPlayedUpToHere => """Mark as played up to here""";

  /// ```dart
  /// "Mark as unplayed"
  /// ```
  String get markUnplayed => """Mark as unplayed""";
}

class AudiobooksMessages {
  final Messages _parent;
  const AudiobooksMessages(this._parent);

  /// ```dart
  /// "Continue listening"
  /// ```
  String get continueListening => """Continue listening""";

  /// ```dart
  /// "Library"
  /// ```
  String get library => """Library""";

  /// ```dart
  /// "No audiobooks yet"
  /// ```
  String get emptyTitle => """No audiobooks yet""";

  /// ```dart
  /// "Audiobooks in the folders Jukebox on Nextcloud scans show up here."
  /// ```
  String get emptyBody =>
      """Audiobooks in the folders Jukebox on Nextcloud scans show up here.""";

  /// ```dart
  /// "Couldn't load your audiobooks"
  /// ```
  String get loadFailed => """Couldn't load your audiobooks""";

  /// ```dart
  /// "Couldn't load this audiobook"
  /// ```
  String get bookLoadFailed => """Couldn't load this audiobook""";

  /// ```dart
  /// "Recently listened"
  /// ```
  String get sortRecentlyListened => """Recently listened""";

  /// ```dart
  /// "Title"
  /// ```
  String get sortTitle => """Title""";

  /// ```dart
  /// "Author"
  /// ```
  String get sortAuthor => """Author""";

  /// ```dart
  /// "Recently added"
  /// ```
  String get sortRecentlyAdded => """Recently added""";

  /// ```dart
  /// "Series"
  /// ```
  String get bySeries => """Series""";

  /// ```dart
  /// "Author"
  /// ```
  String get author => """Author""";

  /// ```dart
  /// "All authors"
  /// ```
  String get allAuthors => """All authors""";

  /// ```dart
  /// "Not in a series"
  /// ```
  String get noSeries => """Not in a series""";

  /// ```dart
  /// "${series} #${index}"
  /// ```
  String seriesNumber(String series, String index) => """${series} #${index}""";

  /// ```dart
  /// "Narrated by ${narrator}"
  /// ```
  String narratedBy(String narrator) => """Narrated by ${narrator}""";

  /// ```dart
  /// "Play"
  /// ```
  String get play => """Play""";

  /// ```dart
  /// "Continue"
  /// ```
  String get continueBook => """Continue""";

  /// ```dart
  /// "Listen again"
  /// ```
  String get listenAgain => """Listen again""";

  /// ```dart
  /// "Finished"
  /// ```
  String get finished => """Finished""";

  /// ```dart
  /// "${chapter}, at ${time}"
  /// ```
  String atChapter(String chapter, String time) => """${chapter}, at ${time}""";

  /// ```dart
  /// "${_plural(count, one: '1 chapter', many: '${count} chapters')}"
  /// ```
  String chapterCount(int count) =>
      """${_plural(count, one: '1 chapter', many: '${count} chapters')}""";

  /// ```dart
  /// "Chapter ${number}"
  /// ```
  String chapterNumber(int number) => """Chapter ${number}""";

  /// ```dart
  /// "Listened"
  /// ```
  String get listened => """Listened""";

  /// ```dart
  /// "Where you are"
  /// ```
  String get currentChapter => """Where you are""";

  /// ```dart
  /// "Bookmarks"
  /// ```
  String get bookmarks => """Bookmarks""";

  /// ```dart
  /// "No bookmarks in this book."
  /// ```
  String get noBookmarks => """No bookmarks in this book.""";

  /// ```dart
  /// "Chapters"
  /// ```
  String get chapters => """Chapters""";

  /// ```dart
  /// "${time} left in the book"
  /// ```
  String leftInBook(String time) => """${time} left in the book""";

  /// ```dart
  /// "Show the time in the whole book"
  /// ```
  String get showBookTime => """Show the time in the whole book""";

  /// ```dart
  /// "Show the time in this chapter"
  /// ```
  String get showChapterTime => """Show the time in this chapter""";

  /// ```dart
  /// "Bookmark this spot"
  /// ```
  String get addBookmark => """Bookmark this spot""";

  /// ```dart
  /// "Note"
  /// ```
  String get bookmarkNote => """Note""";

  /// ```dart
  /// "Optional"
  /// ```
  String get bookmarkNoteHint => """Optional""";

  /// ```dart
  /// "Add bookmark"
  /// ```
  String get saveBookmark => """Add bookmark""";

  /// ```dart
  /// "Bookmark added"
  /// ```
  String get bookmarkAdded => """Bookmark added""";

  /// ```dart
  /// "Edit note"
  /// ```
  String get editNote => """Edit note""";

  /// ```dart
  /// "Save"
  /// ```
  String get saveNote => """Save""";

  /// ```dart
  /// "Delete bookmark"
  /// ```
  String get deleteBookmark => """Delete bookmark""";

  /// ```dart
  /// "Bookmark deleted"
  /// ```
  String get bookmarkDeleted => """Bookmark deleted""";

  /// ```dart
  /// "Mark as listened"
  /// ```
  String get markListened => """Mark as listened""";

  /// ```dart
  /// "Mark as not listened"
  /// ```
  String get markNotListened => """Mark as not listened""";

  /// ```dart
  /// "Mark as listened up to here"
  /// ```
  String get markListenedUpToHere => """Mark as listened up to here""";
}

class MusicMessages {
  final Messages _parent;
  const MusicMessages(this._parent);

  /// ```dart
  /// "Albums"
  /// ```
  String get albums => """Albums""";

  /// ```dart
  /// "Artists"
  /// ```
  String get artists => """Artists""";

  /// ```dart
  /// "Tracks"
  /// ```
  String get tracks => """Tracks""";

  /// ```dart
  /// "Genres"
  /// ```
  String get genres => """Genres""";

  /// ```dart
  /// "No music yet"
  /// ```
  String get emptyTitle => """No music yet""";

  /// ```dart
  /// "Music in the folders Jukebox on Nextcloud scans shows up here."
  /// ```
  String get emptyBody =>
      """Music in the folders Jukebox on Nextcloud scans shows up here.""";

  /// ```dart
  /// "Couldn't load your music"
  /// ```
  String get loadFailed => """Couldn't load your music""";

  /// ```dart
  /// "Couldn't load this album"
  /// ```
  String get albumLoadFailed => """Couldn't load this album""";

  /// ```dart
  /// "Couldn't load this artist"
  /// ```
  String get artistLoadFailed => """Couldn't load this artist""";

  /// ```dart
  /// "Couldn't load this genre"
  /// ```
  String get genreLoadFailed => """Couldn't load this genre""";

  /// ```dart
  /// "Title"
  /// ```
  String get sortTitle => """Title""";

  /// ```dart
  /// "Artist"
  /// ```
  String get sortArtist => """Artist""";

  /// ```dart
  /// "Album"
  /// ```
  String get sortAlbum => """Album""";

  /// ```dart
  /// "Year"
  /// ```
  String get sortYear => """Year""";

  /// ```dart
  /// "Recently added"
  /// ```
  String get sortRecentlyAdded => """Recently added""";

  /// ```dart
  /// "Show as grid"
  /// ```
  String get showAsGrid => """Show as grid""";

  /// ```dart
  /// "Show as list"
  /// ```
  String get showAsList => """Show as list""";

  /// ```dart
  /// "Unknown album"
  /// ```
  String get unknownAlbum => """Unknown album""";

  /// ```dart
  /// "Unknown artist"
  /// ```
  String get unknownArtist => """Unknown artist""";

  /// ```dart
  /// "Untitled"
  /// ```
  String get untitledTrack => """Untitled""";

  /// ```dart
  /// "Disc ${number}"
  /// ```
  String disc(int number) => """Disc ${number}""";

  /// ```dart
  /// "${_plural(count, one: '1 track', many: '${count} tracks')}"
  /// ```
  String trackCount(int count) =>
      """${_plural(count, one: '1 track', many: '${count} tracks')}""";
}

class RadioMessages {
  final Messages _parent;
  const RadioMessages(this._parent);

  /// ```dart
  /// "Favorites"
  /// ```
  String get favorites => """Favorites""";

  /// ```dart
  /// "Your stations"
  /// ```
  String get stations => """Your stations""";

  /// ```dart
  /// "No stations yet"
  /// ```
  String get emptyTitle => """No stations yet""";

  /// ```dart
  /// "Find radio stations from around the world and keep the ones you like here."
  /// ```
  String get emptyBody =>
      """Find radio stations from around the world and keep the ones you like here.""";

  /// ```dart
  /// "Couldn't load your radio stations"
  /// ```
  String get loadFailed => """Couldn't load your radio stations""";

  /// ```dart
  /// "Search stations"
  /// ```
  String get search => """Search stations""";

  /// ```dart
  /// "Couldn't search for stations"
  /// ```
  String get searchFailed => """Couldn't search for stations""";

  /// ```dart
  /// "No stations match"
  /// ```
  String get noResults => """No stations match""";

  /// ```dart
  /// "Saved"
  /// ```
  String get saved => """Saved""";

  /// ```dart
  /// "Save"
  /// ```
  String get save => """Save""";

  /// ```dart
  /// "Save station"
  /// ```
  String get saveStation => """Save station""";

  /// ```dart
  /// "Now playing"
  /// ```
  String get nowPlaying => """Now playing""";

  /// ```dart
  /// "Genres"
  /// ```
  String get genres => """Genres""";

  /// ```dart
  /// "Popular near you"
  /// ```
  String get popularNearby => """Popular near you""";

  /// ```dart
  /// "Popular stations"
  /// ```
  String get popularWorldwide => """Popular stations""";

  /// ```dart
  /// "Couldn't load popular stations"
  /// ```
  String get popularFailed => """Couldn't load popular stations""";

  /// ```dart
  /// "Stations"
  /// ```
  String get results => """Stations""";

  /// ```dart
  /// "Pop"
  /// ```
  String get genrePop => """Pop""";

  /// ```dart
  /// "Rock"
  /// ```
  String get genreRock => """Rock""";

  /// ```dart
  /// "Jazz"
  /// ```
  String get genreJazz => """Jazz""";

  /// ```dart
  /// "Classical"
  /// ```
  String get genreClassical => """Classical""";

  /// ```dart
  /// "News"
  /// ```
  String get genreNews => """News""";

  /// ```dart
  /// "Talk"
  /// ```
  String get genreTalk => """Talk""";

  /// ```dart
  /// "Electronic"
  /// ```
  String get genreElectronic => """Electronic""";

  /// ```dart
  /// "Hip hop"
  /// ```
  String get genreHipHop => """Hip hop""";

  /// ```dart
  /// "Country"
  /// ```
  String get genreCountry => """Country""";

  /// ```dart
  /// "Oldies"
  /// ```
  String get genreOldies => """Oldies""";

  /// ```dart
  /// "Ambient"
  /// ```
  String get genreAmbient => """Ambient""";

  /// ```dart
  /// "Chillout"
  /// ```
  String get genreChillout => """Chillout""";

  /// ```dart
  /// "Added ${name}"
  /// ```
  String added(String name) => """Added ${name}""";

  /// ```dart
  /// "Couldn't add ${name}"
  /// ```
  String addFailed(String name) => """Couldn't add ${name}""";

  /// ```dart
  /// "Remove station"
  /// ```
  String get remove => """Remove station""";

  /// ```dart
  /// "Removed ${name}"
  /// ```
  String removed(String name) => """Removed ${name}""";

  /// ```dart
  /// "Couldn't remove ${name}"
  /// ```
  String removeFailed(String name) => """Couldn't remove ${name}""";

  /// ```dart
  /// "Add to favorites"
  /// ```
  String get favorite => """Add to favorites""";

  /// ```dart
  /// "Remove from favorites"
  /// ```
  String get unfavorite => """Remove from favorites""";

  /// ```dart
  /// "Couldn't update your favorites"
  /// ```
  String get favoriteFailed => """Couldn't update your favorites""";

  /// ```dart
  /// "Untitled station"
  /// ```
  String get untitled => """Untitled station""";

  /// ```dart
  /// "Show as grid"
  /// ```
  String get showAsGrid => """Show as grid""";

  /// ```dart
  /// "Show as list"
  /// ```
  String get showAsList => """Show as list""";
}

class VideosMessages {
  final Messages _parent;
  const VideosMessages(this._parent);

  /// ```dart
  /// "Continue watching"
  /// ```
  String get continueWatching => """Continue watching""";

  /// ```dart
  /// "Shows"
  /// ```
  String get shows => """Shows""";

  /// ```dart
  /// "Other videos"
  /// ```
  String get otherVideos => """Other videos""";

  /// ```dart
  /// "No videos yet"
  /// ```
  String get emptyTitle => """No videos yet""";

  /// ```dart
  /// "Videos in your Nextcloud files show up here once Jukebox finds them."
  /// ```
  String get emptyBody =>
      """Videos in your Nextcloud files show up here once Jukebox finds them.""";

  /// ```dart
  /// "Couldn't load your videos"
  /// ```
  String get loadFailed => """Couldn't load your videos""";

  /// ```dart
  /// "Couldn't load this show"
  /// ```
  String get seriesLoadFailed => """Couldn't load this show""";

  /// ```dart
  /// "Couldn't play this video"
  /// ```
  String get playFailed => """Couldn't play this video""";

  /// ```dart
  /// "${_plural(count, one: '1 season', many: '${count} seasons')}"
  /// ```
  String seasonCount(int count) =>
      """${_plural(count, one: '1 season', many: '${count} seasons')}""";

  /// ```dart
  /// "${_plural(count, one: '1 episode', many: '${count} episodes')}"
  /// ```
  String episodeCount(int count) =>
      """${_plural(count, one: '1 episode', many: '${count} episodes')}""";

  /// ```dart
  /// "Season ${number}"
  /// ```
  String season(int number) => """Season ${number}""";

  /// ```dart
  /// "Specials"
  /// ```
  String get specials => """Specials""";

  /// ```dart
  /// "Play season"
  /// ```
  String get playSeason => """Play season""";

  /// ```dart
  /// "Play all"
  /// ```
  String get playAll => """Play all""";

  /// ```dart
  /// "Episode ${number} · ${title}"
  /// ```
  String episodeTitle(int number, String title) =>
      """Episode ${number} · ${title}""";

  /// ```dart
  /// "Episode ${number}"
  /// ```
  String episodeNumber(int number) => """Episode ${number}""";

  /// ```dart
  /// "S${season} E${episode}"
  /// ```
  String seasonEpisode(int season, int episode) => """S${season} E${episode}""";

  /// ```dart
  /// "E${episode}"
  /// ```
  String episodeShort(int episode) => """E${episode}""";

  /// ```dart
  /// "S${season}"
  /// ```
  String seasonShort(int season) => """S${season}""";

  /// ```dart
  /// "Watched"
  /// ```
  String get watched => """Watched""";

  /// ```dart
  /// "Fullscreen"
  /// ```
  String get fullscreen => """Fullscreen""";

  /// ```dart
  /// "Exit fullscreen"
  /// ```
  String get exitFullscreen => """Exit fullscreen""";

  /// ```dart
  /// "Subtitles"
  /// ```
  String get subtitles => """Subtitles""";

  /// ```dart
  /// "Off"
  /// ```
  String get subtitlesOff => """Off""";

  /// ```dart
  /// "Videos"
  /// ```
  String get tabVideos => """Videos""";

  /// ```dart
  /// "YouTube"
  /// ```
  String get tabYouTube => """YouTube""";
}

class YoutubeMessages {
  final Messages _parent;
  const YoutubeMessages(this._parent);

  /// ```dart
  /// "All videos"
  /// ```
  String get allVideos => """All videos""";

  /// ```dart
  /// "No YouTube videos yet"
  /// ```
  String get emptyTitle => """No YouTube videos yet""";

  /// ```dart
  /// "Paste a link to a YouTube video to add it, or to a channel to follow it and get its new videos. They play here, in YouTube's own player."
  /// ```
  String get emptyBody =>
      """Paste a link to a YouTube video to add it, or to a channel to follow it and get its new videos. They play here, in YouTube's own player.""";

  /// ```dart
  /// "Couldn't load your YouTube videos"
  /// ```
  String get loadFailed => """Couldn't load your YouTube videos""";

  /// ```dart
  /// "New"
  /// ```
  String get newBadge => """New""";

  /// ```dart
  /// "Channels"
  /// ```
  String get channels => """Channels""";

  /// ```dart
  /// "No channels yet"
  /// ```
  String get noChannelsTitle => """No channels yet""";

  /// ```dart
  /// "Add a channel's link to follow it and get its new videos."
  /// ```
  String get noChannelsBody =>
      """Add a channel's link to follow it and get its new videos.""";

  /// ```dart
  /// "Add a video or channel"
  /// ```
  String get add => """Add a video or channel""";

  /// ```dart
  /// "YouTube video or channel link"
  /// ```
  String get linkLabel => """YouTube video or channel link""";

  /// ```dart
  /// "https://www.youtube.com/…"
  /// ```
  String get linkHint => """https://www.youtube.com/…""";

  /// ```dart
  /// "Add video"
  /// ```
  String get addVideo => """Add video""";

  /// ```dart
  /// "Follow channel"
  /// ```
  String get followChannel => """Follow channel""";

  /// ```dart
  /// "Added “${title}”"
  /// ```
  String added(String title) => """Added “${title}”""";

  /// ```dart
  /// "Following ${channel}"
  /// ```
  String followingChannel(String channel) => """Following ${channel}""";

  /// ```dart
  /// "Couldn't add the video"
  /// ```
  String get addFailed => """Couldn't add the video""";

  /// ```dart
  /// "Couldn't follow the channel"
  /// ```
  String get followFailed => """Couldn't follow the channel""";

  /// ```dart
  /// "That isn't a link to a YouTube video or channel"
  /// ```
  String get notYouTube =>
      """That isn't a link to a YouTube video or channel""";

  /// ```dart
  /// "Check channels for new videos"
  /// ```
  String get checkChannels => """Check channels for new videos""";

  /// ```dart
  /// "${_plural(count, one: '1 new video', many: '${count} new videos')}"
  /// ```
  String newVideos(int count) =>
      """${_plural(count, one: '1 new video', many: '${count} new videos')}""";

  /// ```dart
  /// "No new videos"
  /// ```
  String get noNewVideos => """No new videos""";

  /// ```dart
  /// "Couldn't check the channels"
  /// ```
  String get checkFailed => """Couldn't check the channels""";

  /// ```dart
  /// "Notify about new videos"
  /// ```
  String get notify => """Notify about new videos""";

  /// ```dart
  /// "Couldn't change the notifications for this channel"
  /// ```
  String get notifyFailed =>
      """Couldn't change the notifications for this channel""";

  /// ```dart
  /// "Unfollow"
  /// ```
  String get unfollow => """Unfollow""";

  /// ```dart
  /// "Unfollow ${channel}?"
  /// ```
  String unfollowTitle(String channel) => """Unfollow ${channel}?""";

  /// ```dart
  /// "Its videos go too, except those in a playlist."
  /// ```
  String get unfollowBody =>
      """Its videos go too, except those in a playlist.""";

  /// ```dart
  /// "Couldn't unfollow the channel"
  /// ```
  String get unfollowFailed => """Couldn't unfollow the channel""";

  /// ```dart
  /// "Open on YouTube"
  /// ```
  String get openOnYouTube => """Open on YouTube""";

  /// ```dart
  /// "Remove"
  /// ```
  String get remove => """Remove""";

  /// ```dart
  /// "Couldn't remove the video"
  /// ```
  String get removeFailed => """Couldn't remove the video""";

  /// ```dart
  /// "Couldn't read this channel: ${error}"
  /// ```
  String channelProblem(String error) =>
      """Couldn't read this channel: ${error}""";

  /// ```dart
  /// "YouTube videos can't be downloaded"
  /// ```
  String get notDownloadable => """YouTube videos can't be downloaded""";

  /// ```dart
  /// "YouTube videos open in your browser on this computer"
  /// ```
  String get opensInBrowser =>
      """YouTube videos open in your browser on this computer""";

  /// ```dart
  /// "About YouTube in Jukebox"
  /// ```
  String get about => """About YouTube in Jukebox""";

  /// ```dart
  /// "Videos play in YouTube's own player, with YouTube's controls. They pause when you leave the app, and can't be downloaded or cast."
  /// ```
  String get aboutPlayer =>
      """Videos play in YouTube's own player, with YouTube's controls. They pause when you leave the app, and can't be downloaded or cast.""";

  /// ```dart
  /// "When you leave the app, a playing video carries on in picture-in-picture."
  /// ```
  String get aboutPip =>
      """When you leave the app, a playing video carries on in picture-in-picture.""";

  /// ```dart
  /// "YouTube videos have no picture-in-picture on iPhone and iPad."
  /// ```
  String get aboutNoPip =>
      """YouTube videos have no picture-in-picture on iPhone and iPad.""";

  /// ```dart
  /// "On this computer, YouTube videos open in your browser."
  /// ```
  String get aboutBrowser =>
      """On this computer, YouTube videos open in your browser.""";

  /// ```dart
  /// "This isn't a valid YouTube video"
  /// ```
  String get errorInvalid => """This isn't a valid YouTube video""";

  /// ```dart
  /// "YouTube's player can't play this video here"
  /// ```
  String get errorPlayer => """YouTube's player can't play this video here""";

  /// ```dart
  /// "This video is private or no longer on YouTube"
  /// ```
  String get errorGone => """This video is private or no longer on YouTube""";

  /// ```dart
  /// "This video can't be played outside YouTube"
  /// ```
  String get errorEmbedding => """This video can't be played outside YouTube""";

  /// ```dart
  /// "YouTube couldn't play this video"
  /// ```
  String get errorOther => """YouTube couldn't play this video""";

  /// ```dart
  /// "Close the video"
  /// ```
  String get closePlayer => """Close the video""";
}

class PlaylistsMessages {
  final Messages _parent;
  const PlaylistsMessages(this._parent);

  /// ```dart
  /// "Your playlists"
  /// ```
  String get yours => """Your playlists""";

  /// ```dart
  /// "Shared with you"
  /// ```
  String get sharedWithYou => """Shared with you""";

  /// ```dart
  /// "No playlists yet"
  /// ```
  String get emptyTitle => """No playlists yet""";

  /// ```dart
  /// "Make one here, or use “Add to playlist…” on a song, an album, an episode or an audiobook chapter."
  /// ```
  String get emptyBody =>
      """Make one here, or use “Add to playlist…” on a song, an album, an episode or an audiobook chapter.""";

  /// ```dart
  /// "Couldn't load your playlists"
  /// ```
  String get loadFailed => """Couldn't load your playlists""";

  /// ```dart
  /// "Couldn't load this playlist"
  /// ```
  String get playlistLoadFailed => """Couldn't load this playlist""";

  /// ```dart
  /// "New playlist"
  /// ```
  String get newPlaylist => """New playlist""";

  /// ```dart
  /// "Name"
  /// ```
  String get name => """Name""";

  /// ```dart
  /// "Create"
  /// ```
  String get create => """Create""";

  /// ```dart
  /// "Rename"
  /// ```
  String get rename => """Rename""";

  /// ```dart
  /// "Rename playlist"
  /// ```
  String get renameTitle => """Rename playlist""";

  /// ```dart
  /// "Edit description"
  /// ```
  String get editDescription => """Edit description""";

  /// ```dart
  /// "Description"
  /// ```
  String get description => """Description""";

  /// ```dart
  /// "Save"
  /// ```
  String get save => """Save""";

  /// ```dart
  /// "Delete playlist"
  /// ```
  String get delete => """Delete playlist""";

  /// ```dart
  /// "Delete “${name}”?"
  /// ```
  String deleteTitle(String name) => """Delete “${name}”?""";

  /// ```dart
  /// "What's in it stays in your library."
  /// ```
  String get deleteBody => """What's in it stays in your library.""";

  /// ```dart
  /// "Delete"
  /// ```
  String get deleteConfirm => """Delete""";

  /// ```dart
  /// "“${name}” deleted"
  /// ```
  String deleted(String name) => """“${name}” deleted""";

  /// ```dart
  /// "“${name}” created"
  /// ```
  String created(String name) => """“${name}” created""";

  /// ```dart
  /// "Smart playlist"
  /// ```
  String get smart => """Smart playlist""";

  /// ```dart
  /// "Its rules choose what it holds. Edit rules on the web."
  /// ```
  String get smartNote =>
      """Its rules choose what it holds. Edit rules on the web.""";

  /// ```dart
  /// "Shared by ${owner}"
  /// ```
  String sharedBy(String owner) => """Shared by ${owner}""";

  /// ```dart
  /// "Only its owner can change it."
  /// ```
  String get readOnly => """Only its owner can change it.""";

  /// ```dart
  /// "${_plural(count, one: '1 item', many: '${count} items')}"
  /// ```
  String itemCount(int count) =>
      """${_plural(count, one: '1 item', many: '${count} items')}""";

  /// ```dart
  /// "Continue"
  /// ```
  String get continuePlaying => """Continue""";

  /// ```dart
  /// "From the start"
  /// ```
  String get fromStart => """From the start""";

  /// ```dart
  /// "Nothing here yet"
  /// ```
  String get nothingHere => """Nothing here yet""";

  /// ```dart
  /// "Use “Add to playlist…” on a song, an album, an episode or an audiobook chapter."
  /// ```
  String get nothingHereBody =>
      """Use “Add to playlist…” on a song, an album, an episode or an audiobook chapter.""";

  /// ```dart
  /// "Nothing in this playlist plays in the app"
  /// ```
  String get nothingPlayable => """Nothing in this playlist plays in the app""";

  /// ```dart
  /// "Plays on the web"
  /// ```
  String get playsOnWeb => """Plays on the web""";

  /// ```dart
  /// "No longer available"
  /// ```
  String get unavailable => """No longer available""";

  /// ```dart
  /// "Song"
  /// ```
  String get kindTrack => """Song""";

  /// ```dart
  /// "Podcast episode"
  /// ```
  String get kindEpisode => """Podcast episode""";

  /// ```dart
  /// "Video"
  /// ```
  String get kindVideo => """Video""";

  /// ```dart
  /// "YouTube"
  /// ```
  String get kindYouTube => """YouTube""";

  /// ```dart
  /// "Radio station"
  /// ```
  String get kindRadio => """Radio station""";

  /// ```dart
  /// "Audiobook chapter"
  /// ```
  String get kindChapter => """Audiobook chapter""";

  /// ```dart
  /// "Add to playlist…"
  /// ```
  String get addToPlaylist => """Add to playlist…""";

  /// ```dart
  /// "You have no playlists to add to."
  /// ```
  String get noPlaylists => """You have no playlists to add to.""";

  /// ```dart
  /// "${_plural(count, one: 'Added 1 item to “${name}”', many: 'Added ${count} items to “${name}”')}"
  /// ```
  String addedTo(int count, String name) =>
      """${_plural(count, one: 'Added 1 item to “${name}”', many: 'Added ${count} items to “${name}”')}""";

  /// ```dart
  /// "Nothing could be added"
  /// ```
  String get nothingAdded => """Nothing could be added""";

  /// ```dart
  /// "Couldn't add to the playlist"
  /// ```
  String get addFailed => """Couldn't add to the playlist""";

  /// ```dart
  /// "Couldn't create the playlist"
  /// ```
  String get createFailed => """Couldn't create the playlist""";

  /// ```dart
  /// "Couldn't save the playlist"
  /// ```
  String get saveFailed => """Couldn't save the playlist""";

  /// ```dart
  /// "Couldn't delete the playlist"
  /// ```
  String get deleteFailed => """Couldn't delete the playlist""";

  /// ```dart
  /// "Remove from playlist"
  /// ```
  String get remove => """Remove from playlist""";

  /// ```dart
  /// "Removed from the playlist"
  /// ```
  String get removed => """Removed from the playlist""";

  /// ```dart
  /// "Couldn't remove it"
  /// ```
  String get removeFailed => """Couldn't remove it""";

  /// ```dart
  /// "Couldn't move it"
  /// ```
  String get moveFailed => """Couldn't move it""";

  /// ```dart
  /// "Drag to reorder"
  /// ```
  String get dragToReorder => """Drag to reorder""";
}

class PlayerMessages {
  final Messages _parent;
  const PlayerMessages(this._parent);

  /// ```dart
  /// "Playback"
  /// ```
  String get notificationChannel => """Playback""";

  /// ```dart
  /// "Now playing"
  /// ```
  String get nowPlaying => """Now playing""";

  /// ```dart
  /// "Player"
  /// ```
  String get miniPlayer => """Player""";

  /// ```dart
  /// "Playing"
  /// ```
  String get playing => """Playing""";

  /// ```dart
  /// "Paused"
  /// ```
  String get paused => """Paused""";

  /// ```dart
  /// "Play"
  /// ```
  String get play => """Play""";

  /// ```dart
  /// "Pause"
  /// ```
  String get pause => """Pause""";

  /// ```dart
  /// "Resume"
  /// ```
  String get resume => """Resume""";

  /// ```dart
  /// "Play next"
  /// ```
  String get playNext => """Play next""";

  /// ```dart
  /// "Add to queue"
  /// ```
  String get addToQueue => """Add to queue""";

  /// ```dart
  /// "Plays next"
  /// ```
  String get playingNext => """Plays next""";

  /// ```dart
  /// "Added to the queue"
  /// ```
  String get addedToQueue => """Added to the queue""";

  /// ```dart
  /// "Already in the queue"
  /// ```
  String get alreadyQueued => """Already in the queue""";

  /// ```dart
  /// "Details"
  /// ```
  String get details => """Details""";

  /// ```dart
  /// "More actions"
  /// ```
  String get moreActions => """More actions""";

  /// ```dart
  /// "Previous"
  /// ```
  String get previous => """Previous""";

  /// ```dart
  /// "Next"
  /// ```
  String get next => """Next""";

  /// ```dart
  /// "Volume"
  /// ```
  String get volume => """Volume""";

  /// ```dart
  /// "Mute"
  /// ```
  String get mute => """Mute""";

  /// ```dart
  /// "Unmute"
  /// ```
  String get unmute => """Unmute""";

  /// ```dart
  /// "Back ${seconds} seconds"
  /// ```
  String skipBack(int seconds) => """Back ${seconds} seconds""";

  /// ```dart
  /// "Forward ${seconds} seconds"
  /// ```
  String skipForward(int seconds) => """Forward ${seconds} seconds""";

  /// ```dart
  /// "Playback speed"
  /// ```
  String get speed => """Playback speed""";

  /// ```dart
  /// "Sleep timer"
  /// ```
  String get sleepTimer => """Sleep timer""";

  /// ```dart
  /// "${_plural(minutes, one: '1 minute', many: '${minutes} minutes')}"
  /// ```
  String sleepMinutes(int minutes) =>
      """${_plural(minutes, one: '1 minute', many: '${minutes} minutes')}""";

  /// ```dart
  /// "End of episode"
  /// ```
  String get sleepEndOfEpisode => """End of episode""";

  /// ```dart
  /// "End of chapter"
  /// ```
  String get sleepEndOfChapter => """End of chapter""";

  /// ```dart
  /// "End"
  /// ```
  String get sleepEndOfEpisodeShort => """End""";

  /// ```dart
  /// "Turn off"
  /// ```
  String get sleepOff => """Turn off""";

  /// ```dart
  /// "Queue"
  /// ```
  String get queue => """Queue""";

  /// ```dart
  /// "Info"
  /// ```
  String get info => """Info""";

  /// ```dart
  /// "Nothing is queued."
  /// ```
  String get queueEmpty => """Nothing is queued.""";

  /// ```dart
  /// "Reorder"
  /// ```
  String get reorder => """Reorder""";

  /// ```dart
  /// "Remove from queue"
  /// ```
  String get removeFromQueue => """Remove from queue""";

  /// ```dart
  /// "Close"
  /// ```
  String get close => """Close""";

  /// ```dart
  /// "Resize the panel"
  /// ```
  String get resizePanel => """Resize the panel""";

  /// ```dart
  /// "Couldn't play this episode"
  /// ```
  String get playFailed => """Couldn't play this episode""";

  /// ```dart
  /// "Shuffle"
  /// ```
  String get shuffle => """Shuffle""";

  /// ```dart
  /// "Shuffle is on"
  /// ```
  String get shuffleOn => """Shuffle is on""";

  /// ```dart
  /// "Repeat"
  /// ```
  String get repeat => """Repeat""";

  /// ```dart
  /// "Repeat is on"
  /// ```
  String get repeatOn => """Repeat is on""";

  /// ```dart
  /// "Lyrics"
  /// ```
  String get lyrics => """Lyrics""";

  /// ```dart
  /// "No lyrics for this song"
  /// ```
  String get lyricsNone => """No lyrics for this song""";

  /// ```dart
  /// "Lyrics need your server"
  /// ```
  String get lyricsOffline => """Lyrics need your server""";

  /// ```dart
  /// "Follow along"
  /// ```
  String get lyricsFollow => """Follow along""";

  /// ```dart
  /// "Live"
  /// ```
  String get live => """Live""";

  /// ```dart
  /// "Lost the connection to the station"
  /// ```
  String get liveFailed => """Lost the connection to the station""";

  /// ```dart
  /// "${name} isn't available any more"
  /// ```
  String liveGone(String name) => """${name} isn't available any more""";
}

class CastMessages {
  final Messages _parent;
  const CastMessages(this._parent);

  /// ```dart
  /// "Cast"
  /// ```
  String get cast => """Cast""";

  /// ```dart
  /// "Cast to a device"
  /// ```
  String get pickerTitle => """Cast to a device""";

  /// ```dart
  /// "Casting to ${device}"
  /// ```
  String castingTo(String device) => """Casting to ${device}""";

  /// ```dart
  /// "Connecting to ${device}"
  /// ```
  String connectingTo(String device) => """Connecting to ${device}""";

  /// ```dart
  /// "On ${device}"
  /// ```
  String onDevice(String device) => """On ${device}""";

  /// ```dart
  /// "Looking for devices on your network…"
  /// ```
  String get searching => """Looking for devices on your network…""";

  /// ```dart
  /// "The TV or speaker fetches the audio from your server itself. It needs to be on the same network as this device, and ${host} needs to be reachable from that network."
  /// ```
  String requirements(String host) =>
      """The TV or speaker fetches the audio from your server itself. It needs to be on the same network as this device, and ${host} needs to be reachable from that network.""";

  /// ```dart
  /// "The TV or speaker fetches the audio from your server itself. It needs to be on the same network as this device, and your server needs to be reachable from that network."
  /// ```
  String get requirementsNoHost =>
      """The TV or speaker fetches the audio from your server itself. It needs to be on the same network as this device, and your server needs to be reachable from that network.""";

  /// ```dart
  /// "Stop casting"
  /// ```
  String get stopCasting => """Stop casting""";

  /// ```dart
  /// "Can't start casting"
  /// ```
  String get cantStart => """Can't start casting""";

  /// ```dart
  /// "YouTube videos can't be cast"
  /// ```
  String get notForYouTube => """YouTube videos can't be cast""";

  /// ```dart
  /// "Your Jukebox server is too old to cast from. Update Jukebox on your server to cast."
  /// ```
  String get errorServerTooOld =>
      """Your Jukebox server is too old to cast from. Update Jukebox on your server to cast.""";

  /// ```dart
  /// "Couldn't get a link for the TV from your server. Check your connection and try again."
  /// ```
  String get errorLinkFailed =>
      """Couldn't get a link for the TV from your server. Check your connection and try again.""";

  /// ```dart
  /// "The TV couldn't play the episode. It probably can't reach ${host} from its network."
  /// ```
  String errorReceiverFailed(String host) =>
      """The TV couldn't play the episode. It probably can't reach ${host} from its network.""";

  /// ```dart
  /// "The TV couldn't play the episode. It probably can't reach your server from its network."
  /// ```
  String get errorReceiverFailedNoHost =>
      """The TV couldn't play the episode. It probably can't reach your server from its network.""";

  /// ```dart
  /// "Couldn't connect to ${device}."
  /// ```
  String errorConnectFailed(String device) =>
      """Couldn't connect to ${device}.""";

  /// ```dart
  /// "Couldn't connect to the device."
  /// ```
  String get errorConnectFailedNoDevice =>
      """Couldn't connect to the device.""";

  /// ```dart
  /// "The connection to the TV was lost. The episode is paused on this device."
  /// ```
  String get errorSessionDropped =>
      """The connection to the TV was lost. The episode is paused on this device.""";
}

class DownloadsMessages {
  final Messages _parent;
  const DownloadsMessages(this._parent);

  /// ```dart
  /// "Downloads"
  /// ```
  String get title => """Downloads""";

  /// ```dart
  /// "Download"
  /// ```
  String get download => """Download""";

  /// ```dart
  /// "Remove download"
  /// ```
  String get removeDownload => """Remove download""";

  /// ```dart
  /// "Cancel download"
  /// ```
  String get cancelDownload => """Cancel download""";

  /// ```dart
  /// "Try downloading again"
  /// ```
  String get retryDownload => """Try downloading again""";

  /// ```dart
  /// "Downloaded"
  /// ```
  String get onDevice => """Downloaded""";

  /// ```dart
  /// "Waiting to download"
  /// ```
  String get queued => """Waiting to download""";

  /// ```dart
  /// "Waiting for Wi-Fi"
  /// ```
  String get waitingForWifi => """Waiting for Wi-Fi""";

  /// ```dart
  /// "Download failed"
  /// ```
  String get failed => """Download failed""";

  /// ```dart
  /// "${percent}%"
  /// ```
  String percent(int percent) => """${percent}%""";

  /// ```dart
  /// "Downloading"
  /// ```
  String get started => """Downloading""";

  /// ```dart
  /// "Download removed"
  /// ```
  String get removed => """Download removed""";

  /// ```dart
  /// "${size} used on this device"
  /// ```
  String storageUsed(String size) => """${size} used on this device""";

  /// ```dart
  /// "${size} KB"
  /// ```
  String sizeKilobytes(String size) => """${size} KB""";

  /// ```dart
  /// "${size} MB"
  /// ```
  String sizeMegabytes(String size) => """${size} MB""";

  /// ```dart
  /// "${size} GB"
  /// ```
  String sizeGigabytes(String size) => """${size} GB""";

  /// ```dart
  /// "No downloads"
  /// ```
  String get emptyTitle => """No downloads""";

  /// ```dart
  /// "Download episodes and audiobooks to listen with no connection."
  /// ```
  String get emptyBody =>
      """Download episodes and audiobooks to listen with no connection.""";

  /// ```dart
  /// "Downloading"
  /// ```
  String get inProgress => """Downloading""";

  /// ```dart
  /// "On this device"
  /// ```
  String get onThisDevice => """On this device""";

  /// ```dart
  /// "Delete played and finished"
  /// ```
  String get deletePlayed => """Delete played and finished""";

  /// ```dart
  /// "Delete all"
  /// ```
  String get deleteAll => """Delete all""";

  /// ```dart
  /// "Delete"
  /// ```
  String get delete => """Delete""";

  /// ```dart
  /// "Delete this download?"
  /// ```
  String get deleteOneTitle => """Delete this download?""";

  /// ```dart
  /// "The episode stays on your server, and you can download it again."
  /// ```
  String get deleteOneBody =>
      """The episode stays on your server, and you can download it again.""";

  /// ```dart
  /// "The book stays on your server, and you can download it again."
  /// ```
  String get deleteBookBody =>
      """The book stays on your server, and you can download it again.""";

  /// ```dart
  /// "Delete what you've finished?"
  /// ```
  String get deletePlayedTitle => """Delete what you've finished?""";

  /// ```dart
  /// "${_plural(count, one: '1 played episode or finished book is deleted from this device.', many: '${count} played episodes and finished books are deleted from this device.')}"
  /// ```
  String deletePlayedBody(int count) =>
      """${_plural(count, one: '1 played episode or finished book is deleted from this device.', many: '${count} played episodes and finished books are deleted from this device.')}""";

  /// ```dart
  /// "Delete all downloads?"
  /// ```
  String get deleteAllTitle => """Delete all downloads?""";

  /// ```dart
  /// "Every downloaded episode and audiobook is deleted from this device. They stay on your server."
  /// ```
  String get deleteAllBody =>
      """Every downloaded episode and audiobook is deleted from this device. They stay on your server.""";

  /// ```dart
  /// "Nothing played or finished to delete"
  /// ```
  String get nothingPlayed => """Nothing played or finished to delete""";

  /// ```dart
  /// "Your downloads"
  /// ```
  String get offlineDownloads => """Your downloads""";

  /// ```dart
  /// "Download over mobile data"
  /// ```
  String get overMobileData => """Download over mobile data""";

  /// ```dart
  /// "When off, downloads wait for Wi-Fi."
  /// ```
  String get overMobileDataBody => """When off, downloads wait for Wi-Fi.""";

  /// ```dart
  /// "Downloading for offline listening"
  /// ```
  String get notificationRunning => """Downloading for offline listening""";

  /// ```dart
  /// "${done} of ${total} files"
  /// ```
  String filesDone(int done, int total) => """${done} of ${total} files""";

  /// ```dart
  /// "${_plural(count, one: '1 file failed to download', many: '${count} files failed to download')}"
  /// ```
  String filesFailed(int count) =>
      """${_plural(count, one: '1 file failed to download', many: '${count} files failed to download')}""";

  /// ```dart
  /// "File ${number}"
  /// ```
  String fileNumber(int number) => """File ${number}""";
}

class OnboardingMessages {
  final Messages _parent;
  const OnboardingMessages(this._parent);

  /// ```dart
  /// "Next"
  /// ```
  String get next => """Next""";

  /// ```dart
  /// "Back"
  /// ```
  String get back => """Back""";

  /// ```dart
  /// "Skip"
  /// ```
  String get skip => """Skip""";

  /// ```dart
  /// "Step ${current} of ${total}"
  /// ```
  String stepLabel(int current, int total) => """Step ${current} of ${total}""";

  /// ```dart
  /// "What's new"
  /// ```
  String get welcomeUpdateTitle => """What's new""";

  /// ```dart
  /// "* Requires Jukebox for Nextcloud v${version}+"
  /// ```
  String serverRequirementNote(String version) =>
      """* Requires Jukebox for Nextcloud v${version}+""";
  DevOnboardingMessages get dev => DevOnboardingMessages(this);
}

class DevOnboardingMessages {
  final OnboardingMessages _parent;
  const DevOnboardingMessages(this._parent);

  /// ```dart
  /// "Force-enable all features"
  /// ```
  String get forceAllFeatures => """Force-enable all features""";
}

class NotificationsIntroMessages {
  final Messages _parent;
  const NotificationsIntroMessages(this._parent);

  /// ```dart
  /// "Stay in the loop"
  /// ```
  String get title => """Stay in the loop""";

  /// ```dart
  /// "Jukebox can notify you about activity on your Nextcloud account. Notifications are fetched from your own Nextcloud server — nothing goes through Google or third parties."
  /// ```
  String get body =>
      """Jukebox can notify you about activity on your Nextcloud account. Notifications are fetched from your own Nextcloud server — nothing goes through Google or third parties.""";

  /// ```dart
  /// "Activity alerts"
  /// ```
  String get bullet1 => """Activity alerts""";

  /// ```dart
  /// "Fetched directly from your server"
  /// ```
  String get bullet2 => """Fetched directly from your server""";

  /// ```dart
  /// "Works even when the app is closed"
  /// ```
  String get bullet3 => """Works even when the app is closed""";

  /// ```dart
  /// "Enable notifications"
  /// ```
  String get enableButton => """Enable notifications""";

  /// ```dart
  /// "Not now"
  /// ```
  String get skipButton => """Not now""";

  /// ```dart
  /// "Permission denied"
  /// ```
  String get permissionDeniedTitle => """Permission denied""";

  /// ```dart
  /// "You can enable notifications later in App Settings. If your device blocks them, you'll need to allow them in system settings first."
  /// ```
  String get permissionDeniedBody =>
      """You can enable notifications later in App Settings. If your device blocks them, you'll need to allow them in system settings first.""";

  /// ```dart
  /// "OK"
  /// ```
  String get ok => """OK""";
}

class AboutMessages {
  final Messages _parent;
  const AboutMessages(this._parent);

  /// ```dart
  /// "About"
  /// ```
  String get title => """About""";

  /// ```dart
  /// "Developer"
  /// ```
  String get developer => """Developer""";

  /// ```dart
  /// "What's new"
  /// ```
  String get whatsNew => """What's new""";

  /// ```dart
  /// "Source code"
  /// ```
  String get repository => """Source code""";

  /// ```dart
  /// "Nextcloud app"
  /// ```
  String get nextcloudApp => """Nextcloud app""";

  /// ```dart
  /// "Privacy policy"
  /// ```
  String get privacyPolicy => """Privacy policy""";

  /// ```dart
  /// "Feedback & issues"
  /// ```
  String get feedback => """Feedback & issues""";

  /// ```dart
  /// "Nextcloud server"
  /// ```
  String get serverVersion => """Nextcloud server""";

  /// ```dart
  /// "Jukebox on server"
  /// ```
  String get jukeboxServerVersion => """Jukebox on server""";

  /// ```dart
  /// "Unknown"
  /// ```
  String get versionUnknown => """Unknown""";

  /// ```dart
  /// "Buy me a Coffee"
  /// ```
  String get buyMeACoffee => """Buy me a Coffee""";
}

class SettingsMessages {
  final Messages _parent;
  const SettingsMessages(this._parent);

  /// ```dart
  /// "App Settings"
  /// ```
  String get title => """App Settings""";

  /// ```dart
  /// "Search settings"
  /// ```
  String get searchHint => """Search settings""";

  /// ```dart
  /// "No settings match your search."
  /// ```
  String get searchEmpty => """No settings match your search.""";

  /// ```dart
  /// "General"
  /// ```
  String get generalSection => """General""";

  /// ```dart
  /// "Language, theme and colors"
  /// ```
  String get generalSectionBody => """Language, theme and colors""";

  /// ```dart
  /// "Language"
  /// ```
  String get language => """Language""";

  /// ```dart
  /// "System default"
  /// ```
  String get systemLanguage => """System default""";

  /// ```dart
  /// "Theme"
  /// ```
  String get theme => """Theme""";
  ThemeNamesSettingsMessages get themeNames => ThemeNamesSettingsMessages(this);

  /// ```dart
  /// "Use Nextcloud theme color"
  /// ```
  String get useServerThemeColor => """Use Nextcloud theme color""";

  /// ```dart
  /// "Tint the app with your Nextcloud user's theme color. Turn off to use the app's own colors."
  /// ```
  String get useServerThemeColorBody =>
      """Tint the app with your Nextcloud user's theme color. Turn off to use the app's own colors.""";

  /// ```dart
  /// "Navigation"
  /// ```
  String get navigation => """Navigation""";

  /// ```dart
  /// "Which sections show, and in what order"
  /// ```
  String get navigationBody => """Which sections show, and in what order""";

  /// ```dart
  /// "Drag to reorder. The first section opens when the app starts."
  /// ```
  String get navigationHint =>
      """Drag to reorder. The first section opens when the app starts.""";

  /// ```dart
  /// "At least one section stays shown"
  /// ```
  String get navigationLastSection => """At least one section stays shown""";

  /// ```dart
  /// "Notifications"
  /// ```
  String get notificationsSection => """Notifications""";

  /// ```dart
  /// "Alerts and how often to check for activity"
  /// ```
  String get notificationsSectionBody =>
      """Alerts and how often to check for activity""";

  /// ```dart
  /// "Enable notifications"
  /// ```
  String get enableNotifications => """Enable notifications""";

  /// ```dart
  /// "Show alerts for activity on your Nextcloud account."
  /// ```
  String get enableNotificationsBody =>
      """Show alerts for activity on your Nextcloud account.""";

  /// ```dart
  /// "Check for new activity"
  /// ```
  String get pollInterval => """Check for new activity""";

  /// ```dart
  /// "Every 15 minutes"
  /// ```
  String get pollInterval15m => """Every 15 minutes""";

  /// ```dart
  /// "Every 30 minutes"
  /// ```
  String get pollInterval30m => """Every 30 minutes""";

  /// ```dart
  /// "Every hour"
  /// ```
  String get pollInterval1h => """Every hour""";

  /// ```dart
  /// "Every 2 hours"
  /// ```
  String get pollInterval2h => """Every 2 hours""";

  /// ```dart
  /// "Every 6 hours"
  /// ```
  String get pollInterval6h => """Every 6 hours""";

  /// ```dart
  /// "Notification permission was denied. Enable it in system settings."
  /// ```
  String get permissionDenied =>
      """Notification permission was denied. Enable it in system settings.""";

  /// ```dart
  /// "Delivery"
  /// ```
  String get delivery => """Delivery""";

  /// ```dart
  /// "Scheduled checks"
  /// ```
  String get deliveryPolling => """Scheduled checks""";

  /// ```dart
  /// "UnifiedPush"
  /// ```
  String get deliveryUnifiedPush => """UnifiedPush""";

  /// ```dart
  /// "Jukebox checks your server for new activity on a schedule."
  /// ```
  String get deliveryPollingBody =>
      """Jukebox checks your server for new activity on a schedule.""";

  /// ```dart
  /// "Connecting through ${distributor}…"
  /// ```
  String deliveryConnecting(String distributor) =>
      """Connecting through ${distributor}…""";

  /// ```dart
  /// "Notifications arrive instantly through ${distributor}."
  /// ```
  String deliveryActive(String distributor) =>
      """Notifications arrive instantly through ${distributor}.""";

  /// ```dart
  /// "No UnifiedPush distributor is available. Jukebox checks on a schedule until one is set up."
  /// ```
  String get deliveryNoDistributor =>
      """No UnifiedPush distributor is available. Jukebox checks on a schedule until one is set up.""";

  /// ```dart
  /// "Your server doesn't accept web push. Jukebox checks on a schedule instead."
  /// ```
  String get deliveryServerUnsupported =>
      """Your server doesn't accept web push. Jukebox checks on a schedule instead.""";

  /// ```dart
  /// "Couldn't subscribe to push notifications. Jukebox checks on a schedule instead."
  /// ```
  String get deliveryFailed =>
      """Couldn't subscribe to push notifications. Jukebox checks on a schedule instead.""";

  /// ```dart
  /// "Install a distributor"
  /// ```
  String get noDistributorTitle => """Install a distributor""";

  /// ```dart
  /// "UnifiedPush delivers notifications through a separate distributor app, such as ntfy, NextPush or Sunup. Install one, then choose UnifiedPush again."
  /// ```
  String get noDistributorBody =>
      """UnifiedPush delivers notifications through a separate distributor app, such as ntfy, NextPush or Sunup. Install one, then choose UnifiedPush again.""";

  /// ```dart
  /// "Choose a distributor"
  /// ```
  String get chooseDistributor => """Choose a distributor""";

  /// ```dart
  /// "Learn more"
  /// ```
  String get learnMore => """Learn more""";

  /// ```dart
  /// "Your server doesn't accept web push. It needs Nextcloud 34 or later, with web push allowed under Administration settings → Notifications."
  /// ```
  String get serverNoWebPush =>
      """Your server doesn't accept web push. It needs Nextcloud 34 or later, with web push allowed under Administration settings → Notifications.""";

  /// ```dart
  /// "This is taking longer than usual. Make sure ${distributor} is running and connected to its server."
  /// ```
  String connectingSlow(String distributor) =>
      """This is taking longer than usual. Make sure ${distributor} is running and connected to its server.""";

  /// ```dart
  /// "Instant notifications are on."
  /// ```
  String get deliveryEnabled => """Instant notifications are on.""";

  /// ```dart
  /// "Setting up UnifiedPush"
  /// ```
  String get pushSetup => """Setting up UnifiedPush""";

  /// ```dart
  /// "What instant notifications need"
  /// ```
  String get pushSetupSubtitle => """What instant notifications need""";

  /// ```dart
  /// "Install a UnifiedPush distributor app, such as ntfy, NextPush or Sunup."
  /// ```
  String get pushSetupStep1 =>
      """Install a UnifiedPush distributor app, such as ntfy, NextPush or Sunup.""";

  /// ```dart
  /// "Your server needs Nextcloud 34 or later, with web push allowed by an administrator under Administration settings → Notifications."
  /// ```
  String get pushSetupStep2 =>
      """Your server needs Nextcloud 34 or later, with web push allowed by an administrator under Administration settings → Notifications.""";

  /// ```dart
  /// "Choose UnifiedPush under Delivery, then pick your distributor."
  /// ```
  String get pushSetupStep3 =>
      """Choose UnifiedPush under Delivery, then pick your distributor.""";

  /// ```dart
  /// "Jukebox keeps checking on a schedule until your server confirms the subscription."
  /// ```
  String get pushSetupNote =>
      """Jukebox keeps checking on a schedule until your server confirms the subscription.""";

  /// ```dart
  /// "Pair a Wear OS watch and sign it in"
  /// ```
  String get watchSubtitle => """Pair a Wear OS watch and sign it in""";
  DiagnosticsSettingsMessages get diagnostics =>
      DiagnosticsSettingsMessages(this);
}

class ThemeNamesSettingsMessages {
  final SettingsMessages _parent;
  const ThemeNamesSettingsMessages(this._parent);

  /// ```dart
  /// "System default"
  /// ```
  String get system => """System default""";

  /// ```dart
  /// "Light"
  /// ```
  String get light => """Light""";

  /// ```dart
  /// "Dark"
  /// ```
  String get dark => """Dark""";
}

class DiagnosticsSettingsMessages {
  final SettingsMessages _parent;
  const DiagnosticsSettingsMessages(this._parent);

  /// ```dart
  /// "Diagnostic logs"
  /// ```
  String get title => """Diagnostic logs""";

  /// ```dart
  /// "View and share an anonymized log for bug reports"
  /// ```
  String get subtitle => """View and share an anonymized log for bug reports""";

  /// ```dart
  /// "Jukebox keeps a short log of its requests, syncing and errors on this device. Server addresses, usernames, passwords and tokens are masked, and what's in your library is never recorded. Share it when you report a problem."
  /// ```
  String get body =>
      """Jukebox keeps a short log of its requests, syncing and errors on this device. Server addresses, usernames, passwords and tokens are masked, and what's in your library is never recorded. Share it when you report a problem.""";

  /// ```dart
  /// "This device"
  /// ```
  String get thisDevice => """This device""";

  /// ```dart
  /// "Watch"
  /// ```
  String get watch => """Watch""";

  /// ```dart
  /// "Problems only"
  /// ```
  String get problemsOnly => """Problems only""";

  /// ```dart
  /// "Nothing logged yet"
  /// ```
  String get empty => """Nothing logged yet""";

  /// ```dart
  /// "Log copied"
  /// ```
  String get copied => """Log copied""";

  /// ```dart
  /// "Share"
  /// ```
  String get share => """Share""";

  /// ```dart
  /// "Couldn't share the log"
  /// ```
  String get shareFailed => """Couldn't share the log""";

  /// ```dart
  /// "Clear the log?"
  /// ```
  String get clearTitle => """Clear the log?""";

  /// ```dart
  /// "This deletes everything logged on this device so far."
  /// ```
  String get clearBody =>
      """This deletes everything logged on this device so far.""";

  /// ```dart
  /// "Asking your watch…"
  /// ```
  String get watchLoading => """Asking your watch…""";

  /// ```dart
  /// "Couldn't reach your watch. Open Jukebox on the watch and try again."
  /// ```
  String get watchUnavailable =>
      """Couldn't reach your watch. Open Jukebox on the watch and try again.""";
}

class NotificationsMessages {
  final Messages _parent;
  const NotificationsMessages(this._parent);

  /// ```dart
  /// "Notifications"
  /// ```
  String get title => """Notifications""";

  /// ```dart
  /// "No new notifications."
  /// ```
  String get empty => """No new notifications.""";

  /// ```dart
  /// "Failed to load notifications."
  /// ```
  String get failedToLoad => """Failed to load notifications.""";

  /// ```dart
  /// "Dismiss all"
  /// ```
  String get dismissAll => """Dismiss all""";

  /// ```dart
  /// "just now"
  /// ```
  String get justNow => """just now""";

  /// ```dart
  /// "Notification dismissed"
  /// ```
  String get dismissed => """Notification dismissed""";

  /// ```dart
  /// "${count}m ago"
  /// ```
  String minutesAgo(int count) => """${count}m ago""";

  /// ```dart
  /// "${count}h ago"
  /// ```
  String hoursAgo(int count) => """${count}h ago""";

  /// ```dart
  /// "${count}d ago"
  /// ```
  String daysAgo(int count) => """${count}d ago""";
}

class ShareMessages {
  final Messages _parent;
  const ShareMessages(this._parent);

  /// ```dart
  /// "Share to Jukebox"
  /// ```
  String get title => """Share to Jukebox""";

  /// ```dart
  /// "Subscribe"
  /// ```
  String get subscribe => """Subscribe""";

  /// ```dart
  /// "Save to Jukebox"
  /// ```
  String get save => """Save to Jukebox""";

  /// ```dart
  /// "Follow channel"
  /// ```
  String get follow => """Follow channel""";

  /// ```dart
  /// "Add to playlist"
  /// ```
  String get addToPlaylist => """Add to playlist""";

  /// ```dart
  /// "Podcast"
  /// ```
  String get kindPodcast => """Podcast""";

  /// ```dart
  /// "YouTube video"
  /// ```
  String get kindYouTubeVideo => """YouTube video""";

  /// ```dart
  /// "YouTube channel"
  /// ```
  String get kindYouTubeChannel => """YouTube channel""";

  /// ```dart
  /// "YouTube playlist"
  /// ```
  String get kindYouTubePlaylist => """YouTube playlist""";

  /// ```dart
  /// "Radio stream"
  /// ```
  String get kindRadio => """Radio stream""";

  /// ```dart
  /// "Jukebox can't use this link"
  /// ```
  String get unsupported => """Jukebox can't use this link""";

  /// ```dart
  /// "Share a podcast feed, a YouTube video or channel, or a radio stream to Jukebox."
  /// ```
  String get unsupportedHint =>
      """Share a podcast feed, a YouTube video or channel, or a radio stream to Jukebox.""";

  /// ```dart
  /// "Jukebox saves YouTube videos and channels, not playlists. Share a video from this playlist, or its channel."
  /// ```
  String get youtubePlaylistHint =>
      """Jukebox saves YouTube videos and channels, not playlists. Share a video from this playlist, or its channel.""";

  /// ```dart
  /// "Add this station from Radio search"
  /// ```
  String get radioTitle => """Add this station from Radio search""";

  /// ```dart
  /// "Jukebox adds the radio stations it finds in its station directory. Search for this station in Radio in Jukebox on the web."
  /// ```
  String get radioHint =>
      """Jukebox adds the radio stations it finds in its station directory. Search for this station in Radio in Jukebox on the web.""";

  /// ```dart
  /// "Subscribed"
  /// ```
  String get subscribed => """Subscribed""";

  /// ```dart
  /// "You're already subscribed"
  /// ```
  String get alreadySubscribed => """You're already subscribed""";

  /// ```dart
  /// "Saved to Jukebox"
  /// ```
  String get saved => """Saved to Jukebox""";

  /// ```dart
  /// "You're following this channel"
  /// ```
  String get following => """You're following this channel""";

  /// ```dart
  /// "Added to “${name}”"
  /// ```
  String addedTo(String name) => """Added to “${name}”""";

  /// ```dart
  /// "You have no playlists to add to."
  /// ```
  String get noPlaylists => """You have no playlists to add to.""";

  /// ```dart
  /// "This needs your server. Check your connection and try again."
  /// ```
  String get needsServer =>
      """This needs your server. Check your connection and try again.""";

  /// ```dart
  /// "Something went wrong. Try again."
  /// ```
  String get failed => """Something went wrong. Try again.""";

  /// ```dart
  /// "Watch"
  /// ```
  String get watch => """Watch""";
}

class SearchMessages {
  final Messages _parent;
  const SearchMessages(this._parent);

  /// ```dart
  /// "Search"
  /// ```
  String get title => """Search""";

  /// ```dart
  /// "Search your library"
  /// ```
  String get hint => """Search your library""";

  /// ```dart
  /// "Music"
  /// ```
  String get kindMusic => """Music""";

  /// ```dart
  /// "Videos"
  /// ```
  String get kindVideos => """Videos""";

  /// ```dart
  /// "Podcasts"
  /// ```
  String get kindPodcasts => """Podcasts""";

  /// ```dart
  /// "Audiobooks"
  /// ```
  String get kindAudiobooks => """Audiobooks""";

  /// ```dart
  /// "Radio"
  /// ```
  String get kindRadio => """Radio""";

  /// ```dart
  /// "Tracks"
  /// ```
  String get groupTracks => """Tracks""";

  /// ```dart
  /// "Albums"
  /// ```
  String get groupAlbums => """Albums""";

  /// ```dart
  /// "Artists"
  /// ```
  String get groupArtists => """Artists""";

  /// ```dart
  /// "Podcasts"
  /// ```
  String get groupPodcasts => """Podcasts""";

  /// ```dart
  /// "Podcast episodes"
  /// ```
  String get groupEpisodes => """Podcast episodes""";

  /// ```dart
  /// "Audiobooks"
  /// ```
  String get groupAudiobooks => """Audiobooks""";

  /// ```dart
  /// "Videos"
  /// ```
  String get groupVideos => """Videos""";

  /// ```dart
  /// "Radio stations"
  /// ```
  String get groupStations => """Radio stations""";

  /// ```dart
  /// "Type at least two characters to search."
  /// ```
  String get typeMore => """Type at least two characters to search.""";

  /// ```dart
  /// "Nothing in your library matches “${query}”."
  /// ```
  String nothingFound(String query) =>
      """Nothing in your library matches “${query}”.""";

  /// ```dart
  /// "Couldn't search your library"
  /// ```
  String get failed => """Couldn't search your library""";

  /// ```dart
  /// "Recent searches"
  /// ```
  String get recent => """Recent searches""";

  /// ```dart
  /// "Clear recent searches"
  /// ```
  String get clearRecent => """Clear recent searches""";

  /// ```dart
  /// "Remove from recent searches"
  /// ```
  String get forgetRecent => """Remove from recent searches""";

  /// ```dart
  /// "Open on the web"
  /// ```
  String get openOnWeb => """Open on the web""";

  /// ```dart
  /// "Go to album"
  /// ```
  String get goToAlbum => """Go to album""";

  /// ```dart
  /// "Couldn't find this track"
  /// ```
  String get trackFailed => """Couldn't find this track""";
}

class SyncMessages {
  final Messages _parent;
  const SyncMessages(this._parent);

  /// ```dart
  /// "Offline"
  /// ```
  String get offline => """Offline""";

  /// ```dart
  /// "Syncing changes…"
  /// ```
  String get syncing => """Syncing changes…""";

  /// ```dart
  /// "All changes saved"
  /// ```
  String get synced => """All changes saved""";

  /// ```dart
  /// "${_plural(count, one: '1 change waiting to sync', many: '${count} changes waiting to sync')}"
  /// ```
  String pendingChanges(int count) =>
      """${_plural(count, one: '1 change waiting to sync', many: '${count} changes waiting to sync')}""";

  /// ```dart
  /// "Couldn't sync changes"
  /// ```
  String get syncError => """Couldn't sync changes""";

  /// ```dart
  /// "Couldn't save “${name}”: the server refused the change (${status})."
  /// ```
  String refusedNamed(String name, int status) =>
      """Couldn't save “${name}”: the server refused the change (${status}).""";

  /// ```dart
  /// "Couldn't save a change: the server refused it (${status})."
  /// ```
  String refusedOne(int status) =>
      """Couldn't save a change: the server refused it (${status}).""";

  /// ```dart
  /// "Couldn't save ${count} changes: the server refused them (${status})."
  /// ```
  String refusedMany(int count, int status) =>
      """Couldn't save ${count} changes: the server refused them (${status}).""";

  /// ```dart
  /// "Couldn't save “${name}”. The server said: ${reason}"
  /// ```
  String refusedNamedSaying(String name, String reason) =>
      """Couldn't save “${name}”. The server said: ${reason}""";

  /// ```dart
  /// "Couldn't save a change. The server said: ${reason}"
  /// ```
  String refusedOneSaying(String reason) =>
      """Couldn't save a change. The server said: ${reason}""";

  /// ```dart
  /// "Couldn't save ${count} changes. The server said: ${reason}"
  /// ```
  String refusedManySaying(int count, String reason) =>
      """Couldn't save ${count} changes. The server said: ${reason}""";

  /// ```dart
  /// "Couldn't save “${name}”: the server kept failing."
  /// ```
  String failedNamed(String name) =>
      """Couldn't save “${name}”: the server kept failing.""";

  /// ```dart
  /// "Couldn't save a change: the server kept failing."
  /// ```
  String get failedOne =>
      """Couldn't save a change: the server kept failing.""";

  /// ```dart
  /// "Couldn't save ${count} changes: the server kept failing."
  /// ```
  String failedMany(int count) =>
      """Couldn't save ${count} changes: the server kept failing.""";

  /// ```dart
  /// "Retry now"
  /// ```
  String get retry => """Retry now""";
}

class WearMessages {
  final Messages _parent;
  const WearMessages(this._parent);

  /// ```dart
  /// "Signed in as ${name}"
  /// ```
  String signedInAs(String name) => """Signed in as ${name}""";

  /// ```dart
  /// "Sign in on your phone"
  /// ```
  String get notSignedIn => """Sign in on your phone""";

  /// ```dart
  /// "Account"
  /// ```
  String get account => """Account""";

  /// ```dart
  /// "Open on phone"
  /// ```
  String get openOnPhone => """Open on phone""";

  /// ```dart
  /// "Check your phone"
  /// ```
  String get openedOnPhone => """Check your phone""";

  /// ```dart
  /// "Couldn't reach your phone"
  /// ```
  String get openOnPhoneFailed => """Couldn't reach your phone""";

  /// ```dart
  /// "$count waiting"
  /// ```
  String queued(int count) => """$count waiting""";

  /// ```dart
  /// "Set up Jukebox"
  /// ```
  String get setupTitle => """Set up Jukebox""";

  /// ```dart
  /// "Sign in from your phone — nothing to type here."
  /// ```
  String get setupBody => """Sign in from your phone — nothing to type here.""";

  /// ```dart
  /// "No phone link"
  /// ```
  String get setupNoLink => """No phone link""";

  /// ```dart
  /// "This watch can't reach a phone. Jukebox needs one to sign in."
  /// ```
  String get setupNoLinkBody =>
      """This watch can't reach a phone. Jukebox needs one to sign in.""";

  /// ```dart
  /// "Connect your phone"
  /// ```
  String get setupNoPhone => """Connect your phone""";

  /// ```dart
  /// "Bring your phone closer and keep this screen open."
  /// ```
  String get setupNoPhoneBody =>
      """Bring your phone closer and keep this screen open.""";

  /// ```dart
  /// "Sign in on your phone first"
  /// ```
  String get setupPhoneSignedOut => """Sign in on your phone first""";

  /// ```dart
  /// "Your phone isn't signed in to Jukebox yet."
  /// ```
  String get setupPhoneSignedOutBody =>
      """Your phone isn't signed in to Jukebox yet.""";

  /// ```dart
  /// "Getting your library"
  /// ```
  String get setupSyncing => """Getting your library""";

  /// ```dart
  /// "Almost there."
  /// ```
  String get setupSyncingBody => """Almost there.""";

  /// ```dart
  /// "$count not sent yet"
  /// ```
  String signOutPending(int count) => """$count not sent yet""";

  /// ```dart
  /// "Send first"
  /// ```
  String get signOutWait => """Send first""";

  /// ```dart
  /// "Sending…"
  /// ```
  String get signOutSending => """Sending…""";

  /// ```dart
  /// "Sign out anyway"
  /// ```
  String get signOutAnyway => """Sign out anyway""";

  /// ```dart
  /// "Sign out?"
  /// ```
  String get signOutTitle => """Sign out?""";

  /// ```dart
  /// "This watch signs out. Your phone stays signed in."
  /// ```
  String get signOutBody =>
      """This watch signs out. Your phone stays signed in.""";

  /// ```dart
  /// "Settings"
  /// ```
  String get settings => """Settings""";

  /// ```dart
  /// "Refresh"
  /// ```
  String get refreshInterval => """Refresh""";

  /// ```dart
  /// "Off"
  /// ```
  String get refreshOff => """Off""";

  /// ```dart
  /// "$count seconds"
  /// ```
  String refreshSeconds(int count) => """$count seconds""";

  /// ```dart
  /// "$count minutes"
  /// ```
  String refreshMinutes(int count) => """$count minutes""";

  /// ```dart
  /// "All saved"
  /// ```
  String get allSaved => """All saved""";

  /// ```dart
  /// "synced ${when}"
  /// ```
  String syncedAgo(String when) => """synced ${when}""";

  /// ```dart
  /// "just now"
  /// ```
  String get agoJustNow => """just now""";

  /// ```dart
  /// "${count}m ago"
  /// ```
  String agoMinutes(int count) => """${count}m ago""";

  /// ```dart
  /// "${count}h ago"
  /// ```
  String agoHours(int count) => """${count}h ago""";

  /// ```dart
  /// "${count}d ago"
  /// ```
  String agoDays(int count) => """${count}d ago""";

  /// ```dart
  /// "Set up again"
  /// ```
  String get setUpAgain => """Set up again""";

  /// ```dart
  /// "Your phone needs to sign this watch in again."
  /// ```
  String get sessionExpiredShort =>
      """Your phone needs to sign this watch in again.""";

  /// ```dart
  /// "Needs a connection"
  /// ```
  String get needsConnection => """Needs a connection""";

  /// ```dart
  /// "Server needs Wi-Fi"
  /// ```
  String get needsWifi => """Server needs Wi-Fi""";

  /// ```dart
  /// "Crown"
  /// ```
  String get crown => """Crown""";

  /// ```dart
  /// "Scroll the list"
  /// ```
  String get crownScrollsList => """Scroll the list""";

  /// ```dart
  /// "Turn pages"
  /// ```
  String get crownTurnsPages => """Turn pages""";

  /// ```dart
  /// "Sign in with QR"
  /// ```
  String get qrSignIn => """Sign in with QR""";

  /// ```dart
  /// "Your server"
  /// ```
  String get qrServer => """Your server""";

  /// ```dart
  /// "Show code"
  /// ```
  String get qrShowCode => """Show code""";

  /// ```dart
  /// "Couldn't reach that server"
  /// ```
  String get qrUnreachable => """Couldn't reach that server""";

  /// ```dart
  /// "The code expired"
  /// ```
  String get qrExpired => """The code expired""";

  /// ```dart
  /// "Couldn't save the sign-in on this watch"
  /// ```
  String get qrNotSaved => """Couldn't save the sign-in on this watch""";

  /// ```dart
  /// "Start over"
  /// ```
  String get qrStartOver => """Start over""";

  /// ```dart
  /// "${host} sent a certificate this watch can't verify. Trust it only if the fingerprint is the one you expect."
  /// ```
  String certUntrustedBody(String host) =>
      """${host} sent a certificate this watch can't verify. Trust it only if the fingerprint is the one you expect.""";

  /// ```dart
  /// "Server not verified"
  /// ```
  String get certUntrustedShort => """Server not verified""";

  /// ```dart
  /// "Server address moved"
  /// ```
  String get serverMovedShort => """Server address moved""";

  /// ```dart
  /// "Trust certificate"
  /// ```
  String get trustCertificate => """Trust certificate""";

  /// ```dart
  /// "Trust"
  /// ```
  String get certTrust => """Trust""";

  /// ```dart
  /// "Couldn't read that server's certificate"
  /// ```
  String get certUnreadable => """Couldn't read that server's certificate""";

  /// ```dart
  /// "Notifications"
  /// ```
  String get notifications => """Notifications""";

  /// ```dart
  /// "Allowed"
  /// ```
  String get notificationsAllowed => """Allowed""";

  /// ```dart
  /// "Blocked"
  /// ```
  String get notificationsBlocked => """Blocked""";

  /// ```dart
  /// "Follow phone"
  /// ```
  String get followPhone => """Follow phone""";

  /// ```dart
  /// "Accent"
  /// ```
  String get accent => """Accent""";

  /// ```dart
  /// "Your Nextcloud color"
  /// ```
  String get accentServer => """Your Nextcloud color""";

  /// ```dart
  /// "Jukebox color"
  /// ```
  String get accentApp => """Jukebox color""";

  /// ```dart
  /// "Home"
  /// ```
  String get home => """Home""";

  /// ```dart
  /// "Nothing to show"
  /// ```
  String get homeEmpty => """Nothing to show""";
}

class WatchMessages {
  final Messages _parent;
  const WatchMessages(this._parent);

  /// ```dart
  /// "Watch"
  /// ```
  String get title => """Watch""";

  /// ```dart
  /// "${name} wants to sign in"
  /// ```
  String requestTitle(String name) => """${name} wants to sign in""";

  /// ```dart
  /// "It will use your account ${account} on ${server}."
  /// ```
  String requestBody(String account, String server) =>
      """It will use your account ${account} on ${server}.""";

  /// ```dart
  /// "Only allow this if the watch is yours. It gets the same access to your account as this phone."
  /// ```
  String get requestWarning =>
      """Only allow this if the watch is yours. It gets the same access to your account as this phone.""";

  /// ```dart
  /// "Allow"
  /// ```
  String get allow => """Allow""";

  /// ```dart
  /// "Deny"
  /// ```
  String get deny => """Deny""";

  /// ```dart
  /// "Signing in your watch"
  /// ```
  String get transferring => """Signing in your watch""";

  /// ```dart
  /// "Keep this screen open until it finishes."
  /// ```
  String get transferringBody => """Keep this screen open until it finishes.""";

  /// ```dart
  /// "Your watch is signed in"
  /// ```
  String get pairedSnack => """Your watch is signed in""";

  /// ```dart
  /// "Couldn't reach your watch"
  /// ```
  String get pairFailedSnack => """Couldn't reach your watch""";

  /// ```dart
  /// "Open Jukebox on your watch and tap Open on phone. The request shows up here."
  /// ```
  String get waitingBody =>
      """Open Jukebox on your watch and tap Open on phone. The request shows up here.""";

  /// ```dart
  /// "Your watch is signed in and keeps in step with this phone."
  /// ```
  String get pairedBody =>
      """Your watch is signed in and keeps in step with this phone.""";

  /// ```dart
  /// "Signed in"
  /// ```
  String get pairedStatus => """Signed in""";

  /// ```dart
  /// "Your watch"
  /// ```
  String get unnamedWatch => """Your watch""";

  /// ```dart
  /// "Unpair watch"
  /// ```
  String get unpair => """Unpair watch""";

  /// ```dart
  /// "Sign this watch out and stop syncing to it"
  /// ```
  String get unpairSubtitle => """Sign this watch out and stop syncing to it""";

  /// ```dart
  /// "Unpair this watch?"
  /// ```
  String get unpairTitle => """Unpair this watch?""";

  /// ```dart
  /// "The watch signs out and forgets your account. You can set it up again any time."
  /// ```
  String get unpairBody =>
      """The watch signs out and forgets your account. You can set it up again any time.""";
}

Map<String, String> get messagesMap => {
  """common.appTitle""": """Jukebox""",
  """common.add""": """Add""",
  """common.cancel""": """Cancel""",
  """common.retry""": """Retry""",
  """common.refresh""": """Refresh""",
  """common.logout""": """Logout""",
  """common.copy""": """Copy""",
  """common.copied""": """Copied""",
  """common.closeDialog""": """Done""",
  """common.dismiss""": """Dismiss""",
  """common.selectAll""": """Select all""",
  """common.clearSelection""": """Clear selection""",
  """common.search""": """Search""",
  """common.clear""": """Clear""",
  """common.more""": """More""",
  """common.sort""": """Sort""",
  """common.sortName""": """Name""",
  """common.sortTitle""": """Title""",
  """common.sortArtist""": """Artist""",
  """common.sortAuthor""": """Author""",
  """common.sortChannel""": """Channel""",
  """common.sortCountry""": """Country""",
  """common.sortNewest""": """Newest first""",
  """common.sortMostSongs""": """Most songs""",
  """common.sortMostItems""": """Most items""",
  """common.sortRecentlyAdded""": """Recently added""",
  """common.sortRecentlyChanged""": """Recently changed""",
  """common.sortYear""": """Year""",
  """common.permissionDenied""": """You don't have permission to do that""",
  """common.sessionExpiredTitle""": """Sign-in expired""",
  """common.sessionExpiredBody""":
      """The server is no longer accepting your sign-in. Your data is still here, and any changes you make wait until you sign in again.""",
  """common.signInAgain""": """Sign in again""",
  """common.serverMovedTitle""": """Server address has moved""",
  """common.serverMovedUnknownBody""":
      """Your server is sending changes to another address, so they can't be saved. They wait here until you sign in again with the server's current address.""",
  """common.useNewAddress""": """Use new address""",
  """common.undo""": """Undo""",
  """common.searchHint""": """Type to filter...""",
  """common.clearSearch""": """Clear search""",
  """login.connectToNextcloud""": """Connect to your Nextcloud instance""",
  """login.serverUrl""": """Server URL""",
  """login.serverUrlHint""": """cloud.example.com""",
  """login.connect""": """Connect""",
  """login.waitingForAuth""": """Waiting for authentication...
Please complete login in your browser.""",
  """login.couldNotConnect""":
      """Could not connect to server. Please check the URL.""",
  """login.loginFailed""": """Login failed. Please try again.""",
  """login.seeDetails""": """See details""",
  """login.errorDetailsTitle""": """Error details""",
  """login.untrustedCertTitle""": """Untrusted certificate""",
  """login.untrustedCertWarning""":
      """Only trust this certificate if you recognize the fingerprint. Trusting a certificate from someone you don't expect can let an attacker read your traffic.""",
  """login.trustCertificate""": """Trust certificate""",
  """login.certFingerprint""": """SHA-256 fingerprint""",
  """login.certSubject""": """Subject""",
  """login.certIssuer""": """Issuer""",
  """login.certValidity""": """Valid""",
  """login.useAppPassword""": """Sign in with an app password instead""",
  """login.useBrowserLogin""": """Sign in with your browser instead""",
  """login.username""": """Username""",
  """login.appPassword""": """App password""",
  """login.appPasswordHelp""":
      """Create an app password in Nextcloud under Settings → Security → Devices & sessions. Use this if the browser login won't open or your server uses a self-signed certificate.""",
  """login.appPasswordMissing""":
      """Please enter your username and app password.""",
  """login.signIn""": """Sign in""",
  """login.couldNotReachServer""":
      """Couldn't reach the server. Check the address, and your network or VPN connection.""",
  """login.connectionTimeout""":
      """The server took too long to respond. Check your network or VPN connection and try again.""",
  """login.couldNotSaveSignIn""":
      """Signed in, but this device couldn't save your sign-in. Clear Jukebox's storage in your device settings, then sign in again.""",
  """login.certProbeFailed""":
      """Couldn't read the server's certificate to verify it. The connection may be unstable, or the server may be unreachable.""",
  """home.serverAppMissingTitle""": """Jukebox is not installed""",
  """home.serverAppMissingBody""":
      """This app is a client for the Jukebox app on Nextcloud. It looks like Jukebox isn't installed on your server yet. Ask your administrator to install it from the Nextcloud app store, or install it yourself if you have admin access.""",
  """home.openAppStore""": """Open Nextcloud apps""",
  """home.learnMore""": """Learn more""",
  """home.serverAppOutdatedTitle""": """Jukebox needs an update""",
  """nav.podcasts""": """Podcasts""",
  """nav.audiobooks""": """Audiobooks""",
  """nav.music""": """Music""",
  """nav.videos""": """Videos""",
  """nav.radio""": """Radio""",
  """nav.playlists""": """Playlists""",
  """podcasts.continueListening""": """Continue listening""",
  """podcasts.subscriptions""": """Subscriptions""",
  """podcasts.emptyTitle""": """No podcasts yet""",
  """podcasts.emptyBody""":
      """Podcasts you subscribe to in Jukebox on Nextcloud show up here.""",
  """podcasts.loadFailed""": """Couldn't load your podcasts""",
  """podcasts.episodesLoadFailed""": """Couldn't load the episodes""",
  """podcasts.showAsGrid""": """Show as grid""",
  """podcasts.showAsList""": """Show as list""",
  """podcasts.favorite""": """Favorite""",
  """podcasts.played""": """Played""",
  """podcasts.downloaded""": """Saved on server""",
  """podcasts.durationUnderMinute""": """Under a minute""",
  """podcasts.newestFirst""": """Newest first""",
  """podcasts.oldestFirst""": """Oldest first""",
  """podcasts.hidePlayed""": """Hide played episodes""",
  """podcasts.noEpisodes""": """No episodes yet""",
  """podcasts.allEpisodesPlayed""": """You've played every episode""",
  """podcasts.showMore""": """Show more""",
  """podcasts.showLess""": """Show less""",
  """podcasts.showNotes""": """Show notes""",
  """podcasts.noShowNotes""": """This episode has no show notes.""",
  """podcasts.notesLoadFailed""": """Couldn't load the show notes""",
  """podcasts.settingFailed""": """Couldn't save the setting""",
  """podcasts.untitledEpisode""": """Untitled episode""",
  """podcasts.markPlayed""": """Mark as played""",
  """podcasts.markPlayedUpToHere""": """Mark as played up to here""",
  """podcasts.markUnplayed""": """Mark as unplayed""",
  """audiobooks.continueListening""": """Continue listening""",
  """audiobooks.library""": """Library""",
  """audiobooks.emptyTitle""": """No audiobooks yet""",
  """audiobooks.emptyBody""":
      """Audiobooks in the folders Jukebox on Nextcloud scans show up here.""",
  """audiobooks.loadFailed""": """Couldn't load your audiobooks""",
  """audiobooks.bookLoadFailed""": """Couldn't load this audiobook""",
  """audiobooks.sortRecentlyListened""": """Recently listened""",
  """audiobooks.sortTitle""": """Title""",
  """audiobooks.sortAuthor""": """Author""",
  """audiobooks.sortRecentlyAdded""": """Recently added""",
  """audiobooks.bySeries""": """Series""",
  """audiobooks.author""": """Author""",
  """audiobooks.allAuthors""": """All authors""",
  """audiobooks.noSeries""": """Not in a series""",
  """audiobooks.play""": """Play""",
  """audiobooks.continueBook""": """Continue""",
  """audiobooks.listenAgain""": """Listen again""",
  """audiobooks.finished""": """Finished""",
  """audiobooks.listened""": """Listened""",
  """audiobooks.currentChapter""": """Where you are""",
  """audiobooks.bookmarks""": """Bookmarks""",
  """audiobooks.noBookmarks""": """No bookmarks in this book.""",
  """audiobooks.chapters""": """Chapters""",
  """audiobooks.showBookTime""": """Show the time in the whole book""",
  """audiobooks.showChapterTime""": """Show the time in this chapter""",
  """audiobooks.addBookmark""": """Bookmark this spot""",
  """audiobooks.bookmarkNote""": """Note""",
  """audiobooks.bookmarkNoteHint""": """Optional""",
  """audiobooks.saveBookmark""": """Add bookmark""",
  """audiobooks.bookmarkAdded""": """Bookmark added""",
  """audiobooks.editNote""": """Edit note""",
  """audiobooks.saveNote""": """Save""",
  """audiobooks.deleteBookmark""": """Delete bookmark""",
  """audiobooks.bookmarkDeleted""": """Bookmark deleted""",
  """audiobooks.markListened""": """Mark as listened""",
  """audiobooks.markNotListened""": """Mark as not listened""",
  """audiobooks.markListenedUpToHere""": """Mark as listened up to here""",
  """music.albums""": """Albums""",
  """music.artists""": """Artists""",
  """music.tracks""": """Tracks""",
  """music.genres""": """Genres""",
  """music.emptyTitle""": """No music yet""",
  """music.emptyBody""":
      """Music in the folders Jukebox on Nextcloud scans shows up here.""",
  """music.loadFailed""": """Couldn't load your music""",
  """music.albumLoadFailed""": """Couldn't load this album""",
  """music.artistLoadFailed""": """Couldn't load this artist""",
  """music.genreLoadFailed""": """Couldn't load this genre""",
  """music.sortTitle""": """Title""",
  """music.sortArtist""": """Artist""",
  """music.sortAlbum""": """Album""",
  """music.sortYear""": """Year""",
  """music.sortRecentlyAdded""": """Recently added""",
  """music.showAsGrid""": """Show as grid""",
  """music.showAsList""": """Show as list""",
  """music.unknownAlbum""": """Unknown album""",
  """music.unknownArtist""": """Unknown artist""",
  """music.untitledTrack""": """Untitled""",
  """radio.favorites""": """Favorites""",
  """radio.stations""": """Your stations""",
  """radio.emptyTitle""": """No stations yet""",
  """radio.emptyBody""":
      """Find radio stations from around the world and keep the ones you like here.""",
  """radio.loadFailed""": """Couldn't load your radio stations""",
  """radio.search""": """Search stations""",
  """radio.searchFailed""": """Couldn't search for stations""",
  """radio.noResults""": """No stations match""",
  """radio.saved""": """Saved""",
  """radio.save""": """Save""",
  """radio.saveStation""": """Save station""",
  """radio.nowPlaying""": """Now playing""",
  """radio.genres""": """Genres""",
  """radio.popularNearby""": """Popular near you""",
  """radio.popularWorldwide""": """Popular stations""",
  """radio.popularFailed""": """Couldn't load popular stations""",
  """radio.results""": """Stations""",
  """radio.genrePop""": """Pop""",
  """radio.genreRock""": """Rock""",
  """radio.genreJazz""": """Jazz""",
  """radio.genreClassical""": """Classical""",
  """radio.genreNews""": """News""",
  """radio.genreTalk""": """Talk""",
  """radio.genreElectronic""": """Electronic""",
  """radio.genreHipHop""": """Hip hop""",
  """radio.genreCountry""": """Country""",
  """radio.genreOldies""": """Oldies""",
  """radio.genreAmbient""": """Ambient""",
  """radio.genreChillout""": """Chillout""",
  """radio.remove""": """Remove station""",
  """radio.favorite""": """Add to favorites""",
  """radio.unfavorite""": """Remove from favorites""",
  """radio.favoriteFailed""": """Couldn't update your favorites""",
  """radio.untitled""": """Untitled station""",
  """radio.showAsGrid""": """Show as grid""",
  """radio.showAsList""": """Show as list""",
  """videos.continueWatching""": """Continue watching""",
  """videos.shows""": """Shows""",
  """videos.otherVideos""": """Other videos""",
  """videos.emptyTitle""": """No videos yet""",
  """videos.emptyBody""":
      """Videos in your Nextcloud files show up here once Jukebox finds them.""",
  """videos.loadFailed""": """Couldn't load your videos""",
  """videos.seriesLoadFailed""": """Couldn't load this show""",
  """videos.playFailed""": """Couldn't play this video""",
  """videos.specials""": """Specials""",
  """videos.playSeason""": """Play season""",
  """videos.playAll""": """Play all""",
  """videos.watched""": """Watched""",
  """videos.fullscreen""": """Fullscreen""",
  """videos.exitFullscreen""": """Exit fullscreen""",
  """videos.subtitles""": """Subtitles""",
  """videos.subtitlesOff""": """Off""",
  """videos.tabVideos""": """Videos""",
  """videos.tabYouTube""": """YouTube""",
  """youtube.allVideos""": """All videos""",
  """youtube.emptyTitle""": """No YouTube videos yet""",
  """youtube.emptyBody""":
      """Paste a link to a YouTube video to add it, or to a channel to follow it and get its new videos. They play here, in YouTube's own player.""",
  """youtube.loadFailed""": """Couldn't load your YouTube videos""",
  """youtube.newBadge""": """New""",
  """youtube.channels""": """Channels""",
  """youtube.noChannelsTitle""": """No channels yet""",
  """youtube.noChannelsBody""":
      """Add a channel's link to follow it and get its new videos.""",
  """youtube.add""": """Add a video or channel""",
  """youtube.linkLabel""": """YouTube video or channel link""",
  """youtube.linkHint""": """https://www.youtube.com/…""",
  """youtube.addVideo""": """Add video""",
  """youtube.followChannel""": """Follow channel""",
  """youtube.addFailed""": """Couldn't add the video""",
  """youtube.followFailed""": """Couldn't follow the channel""",
  """youtube.notYouTube""":
      """That isn't a link to a YouTube video or channel""",
  """youtube.checkChannels""": """Check channels for new videos""",
  """youtube.noNewVideos""": """No new videos""",
  """youtube.checkFailed""": """Couldn't check the channels""",
  """youtube.notify""": """Notify about new videos""",
  """youtube.notifyFailed""":
      """Couldn't change the notifications for this channel""",
  """youtube.unfollow""": """Unfollow""",
  """youtube.unfollowBody""":
      """Its videos go too, except those in a playlist.""",
  """youtube.unfollowFailed""": """Couldn't unfollow the channel""",
  """youtube.openOnYouTube""": """Open on YouTube""",
  """youtube.remove""": """Remove""",
  """youtube.removeFailed""": """Couldn't remove the video""",
  """youtube.notDownloadable""": """YouTube videos can't be downloaded""",
  """youtube.opensInBrowser""":
      """YouTube videos open in your browser on this computer""",
  """youtube.about""": """About YouTube in Jukebox""",
  """youtube.aboutPlayer""":
      """Videos play in YouTube's own player, with YouTube's controls. They pause when you leave the app, and can't be downloaded or cast.""",
  """youtube.aboutPip""":
      """When you leave the app, a playing video carries on in picture-in-picture.""",
  """youtube.aboutNoPip""":
      """YouTube videos have no picture-in-picture on iPhone and iPad.""",
  """youtube.aboutBrowser""":
      """On this computer, YouTube videos open in your browser.""",
  """youtube.errorInvalid""": """This isn't a valid YouTube video""",
  """youtube.errorPlayer""": """YouTube's player can't play this video here""",
  """youtube.errorGone""": """This video is private or no longer on YouTube""",
  """youtube.errorEmbedding""":
      """This video can't be played outside YouTube""",
  """youtube.errorOther""": """YouTube couldn't play this video""",
  """youtube.closePlayer""": """Close the video""",
  """playlists.yours""": """Your playlists""",
  """playlists.sharedWithYou""": """Shared with you""",
  """playlists.emptyTitle""": """No playlists yet""",
  """playlists.emptyBody""":
      """Make one here, or use “Add to playlist…” on a song, an album, an episode or an audiobook chapter.""",
  """playlists.loadFailed""": """Couldn't load your playlists""",
  """playlists.playlistLoadFailed""": """Couldn't load this playlist""",
  """playlists.newPlaylist""": """New playlist""",
  """playlists.name""": """Name""",
  """playlists.create""": """Create""",
  """playlists.rename""": """Rename""",
  """playlists.renameTitle""": """Rename playlist""",
  """playlists.editDescription""": """Edit description""",
  """playlists.description""": """Description""",
  """playlists.save""": """Save""",
  """playlists.delete""": """Delete playlist""",
  """playlists.deleteBody""": """What's in it stays in your library.""",
  """playlists.deleteConfirm""": """Delete""",
  """playlists.smart""": """Smart playlist""",
  """playlists.smartNote""":
      """Its rules choose what it holds. Edit rules on the web.""",
  """playlists.readOnly""": """Only its owner can change it.""",
  """playlists.continuePlaying""": """Continue""",
  """playlists.fromStart""": """From the start""",
  """playlists.nothingHere""": """Nothing here yet""",
  """playlists.nothingHereBody""":
      """Use “Add to playlist…” on a song, an album, an episode or an audiobook chapter.""",
  """playlists.nothingPlayable""":
      """Nothing in this playlist plays in the app""",
  """playlists.playsOnWeb""": """Plays on the web""",
  """playlists.unavailable""": """No longer available""",
  """playlists.kindTrack""": """Song""",
  """playlists.kindEpisode""": """Podcast episode""",
  """playlists.kindVideo""": """Video""",
  """playlists.kindYouTube""": """YouTube""",
  """playlists.kindRadio""": """Radio station""",
  """playlists.kindChapter""": """Audiobook chapter""",
  """playlists.addToPlaylist""": """Add to playlist…""",
  """playlists.noPlaylists""": """You have no playlists to add to.""",
  """playlists.nothingAdded""": """Nothing could be added""",
  """playlists.addFailed""": """Couldn't add to the playlist""",
  """playlists.createFailed""": """Couldn't create the playlist""",
  """playlists.saveFailed""": """Couldn't save the playlist""",
  """playlists.deleteFailed""": """Couldn't delete the playlist""",
  """playlists.remove""": """Remove from playlist""",
  """playlists.removed""": """Removed from the playlist""",
  """playlists.removeFailed""": """Couldn't remove it""",
  """playlists.moveFailed""": """Couldn't move it""",
  """playlists.dragToReorder""": """Drag to reorder""",
  """player.notificationChannel""": """Playback""",
  """player.nowPlaying""": """Now playing""",
  """player.miniPlayer""": """Player""",
  """player.playing""": """Playing""",
  """player.paused""": """Paused""",
  """player.play""": """Play""",
  """player.pause""": """Pause""",
  """player.resume""": """Resume""",
  """player.playNext""": """Play next""",
  """player.addToQueue""": """Add to queue""",
  """player.playingNext""": """Plays next""",
  """player.addedToQueue""": """Added to the queue""",
  """player.alreadyQueued""": """Already in the queue""",
  """player.details""": """Details""",
  """player.moreActions""": """More actions""",
  """player.previous""": """Previous""",
  """player.next""": """Next""",
  """player.volume""": """Volume""",
  """player.mute""": """Mute""",
  """player.unmute""": """Unmute""",
  """player.speed""": """Playback speed""",
  """player.sleepTimer""": """Sleep timer""",
  """player.sleepEndOfEpisode""": """End of episode""",
  """player.sleepEndOfChapter""": """End of chapter""",
  """player.sleepEndOfEpisodeShort""": """End""",
  """player.sleepOff""": """Turn off""",
  """player.queue""": """Queue""",
  """player.info""": """Info""",
  """player.queueEmpty""": """Nothing is queued.""",
  """player.reorder""": """Reorder""",
  """player.removeFromQueue""": """Remove from queue""",
  """player.close""": """Close""",
  """player.resizePanel""": """Resize the panel""",
  """player.playFailed""": """Couldn't play this episode""",
  """player.shuffle""": """Shuffle""",
  """player.shuffleOn""": """Shuffle is on""",
  """player.repeat""": """Repeat""",
  """player.repeatOn""": """Repeat is on""",
  """player.lyrics""": """Lyrics""",
  """player.lyricsNone""": """No lyrics for this song""",
  """player.lyricsOffline""": """Lyrics need your server""",
  """player.lyricsFollow""": """Follow along""",
  """player.live""": """Live""",
  """player.liveFailed""": """Lost the connection to the station""",
  """cast.cast""": """Cast""",
  """cast.pickerTitle""": """Cast to a device""",
  """cast.searching""": """Looking for devices on your network…""",
  """cast.requirementsNoHost""":
      """The TV or speaker fetches the audio from your server itself. It needs to be on the same network as this device, and your server needs to be reachable from that network.""",
  """cast.stopCasting""": """Stop casting""",
  """cast.cantStart""": """Can't start casting""",
  """cast.notForYouTube""": """YouTube videos can't be cast""",
  """cast.errorServerTooOld""":
      """Your Jukebox server is too old to cast from. Update Jukebox on your server to cast.""",
  """cast.errorLinkFailed""":
      """Couldn't get a link for the TV from your server. Check your connection and try again.""",
  """cast.errorReceiverFailedNoHost""":
      """The TV couldn't play the episode. It probably can't reach your server from its network.""",
  """cast.errorConnectFailedNoDevice""": """Couldn't connect to the device.""",
  """cast.errorSessionDropped""":
      """The connection to the TV was lost. The episode is paused on this device.""",
  """downloads.title""": """Downloads""",
  """downloads.download""": """Download""",
  """downloads.removeDownload""": """Remove download""",
  """downloads.cancelDownload""": """Cancel download""",
  """downloads.retryDownload""": """Try downloading again""",
  """downloads.onDevice""": """Downloaded""",
  """downloads.queued""": """Waiting to download""",
  """downloads.waitingForWifi""": """Waiting for Wi-Fi""",
  """downloads.failed""": """Download failed""",
  """downloads.started""": """Downloading""",
  """downloads.removed""": """Download removed""",
  """downloads.emptyTitle""": """No downloads""",
  """downloads.emptyBody""":
      """Download episodes and audiobooks to listen with no connection.""",
  """downloads.inProgress""": """Downloading""",
  """downloads.onThisDevice""": """On this device""",
  """downloads.deletePlayed""": """Delete played and finished""",
  """downloads.deleteAll""": """Delete all""",
  """downloads.delete""": """Delete""",
  """downloads.deleteOneTitle""": """Delete this download?""",
  """downloads.deleteOneBody""":
      """The episode stays on your server, and you can download it again.""",
  """downloads.deleteBookBody""":
      """The book stays on your server, and you can download it again.""",
  """downloads.deletePlayedTitle""": """Delete what you've finished?""",
  """downloads.deleteAllTitle""": """Delete all downloads?""",
  """downloads.deleteAllBody""":
      """Every downloaded episode and audiobook is deleted from this device. They stay on your server.""",
  """downloads.nothingPlayed""": """Nothing played or finished to delete""",
  """downloads.offlineDownloads""": """Your downloads""",
  """downloads.overMobileData""": """Download over mobile data""",
  """downloads.overMobileDataBody""": """When off, downloads wait for Wi-Fi.""",
  """downloads.notificationRunning""": """Downloading for offline listening""",
  """onboarding.next""": """Next""",
  """onboarding.back""": """Back""",
  """onboarding.skip""": """Skip""",
  """onboarding.welcomeUpdateTitle""": """What's new""",
  """onboarding.dev.forceAllFeatures""": """Force-enable all features""",
  """notificationsIntro.title""": """Stay in the loop""",
  """notificationsIntro.body""":
      """Jukebox can notify you about activity on your Nextcloud account. Notifications are fetched from your own Nextcloud server — nothing goes through Google or third parties.""",
  """notificationsIntro.bullet1""": """Activity alerts""",
  """notificationsIntro.bullet2""": """Fetched directly from your server""",
  """notificationsIntro.bullet3""": """Works even when the app is closed""",
  """notificationsIntro.enableButton""": """Enable notifications""",
  """notificationsIntro.skipButton""": """Not now""",
  """notificationsIntro.permissionDeniedTitle""": """Permission denied""",
  """notificationsIntro.permissionDeniedBody""":
      """You can enable notifications later in App Settings. If your device blocks them, you'll need to allow them in system settings first.""",
  """notificationsIntro.ok""": """OK""",
  """about.title""": """About""",
  """about.developer""": """Developer""",
  """about.whatsNew""": """What's new""",
  """about.repository""": """Source code""",
  """about.nextcloudApp""": """Nextcloud app""",
  """about.privacyPolicy""": """Privacy policy""",
  """about.feedback""": """Feedback & issues""",
  """about.serverVersion""": """Nextcloud server""",
  """about.jukeboxServerVersion""": """Jukebox on server""",
  """about.versionUnknown""": """Unknown""",
  """about.buyMeACoffee""": """Buy me a Coffee""",
  """settings.title""": """App Settings""",
  """settings.searchHint""": """Search settings""",
  """settings.searchEmpty""": """No settings match your search.""",
  """settings.generalSection""": """General""",
  """settings.generalSectionBody""": """Language, theme and colors""",
  """settings.language""": """Language""",
  """settings.systemLanguage""": """System default""",
  """settings.theme""": """Theme""",
  """settings.themeNames.system""": """System default""",
  """settings.themeNames.light""": """Light""",
  """settings.themeNames.dark""": """Dark""",
  """settings.useServerThemeColor""": """Use Nextcloud theme color""",
  """settings.useServerThemeColorBody""":
      """Tint the app with your Nextcloud user's theme color. Turn off to use the app's own colors.""",
  """settings.navigation""": """Navigation""",
  """settings.navigationBody""": """Which sections show, and in what order""",
  """settings.navigationHint""":
      """Drag to reorder. The first section opens when the app starts.""",
  """settings.navigationLastSection""": """At least one section stays shown""",
  """settings.notificationsSection""": """Notifications""",
  """settings.notificationsSectionBody""":
      """Alerts and how often to check for activity""",
  """settings.enableNotifications""": """Enable notifications""",
  """settings.enableNotificationsBody""":
      """Show alerts for activity on your Nextcloud account.""",
  """settings.pollInterval""": """Check for new activity""",
  """settings.pollInterval15m""": """Every 15 minutes""",
  """settings.pollInterval30m""": """Every 30 minutes""",
  """settings.pollInterval1h""": """Every hour""",
  """settings.pollInterval2h""": """Every 2 hours""",
  """settings.pollInterval6h""": """Every 6 hours""",
  """settings.permissionDenied""":
      """Notification permission was denied. Enable it in system settings.""",
  """settings.delivery""": """Delivery""",
  """settings.deliveryPolling""": """Scheduled checks""",
  """settings.deliveryUnifiedPush""": """UnifiedPush""",
  """settings.deliveryPollingBody""":
      """Jukebox checks your server for new activity on a schedule.""",
  """settings.deliveryNoDistributor""":
      """No UnifiedPush distributor is available. Jukebox checks on a schedule until one is set up.""",
  """settings.deliveryServerUnsupported""":
      """Your server doesn't accept web push. Jukebox checks on a schedule instead.""",
  """settings.deliveryFailed""":
      """Couldn't subscribe to push notifications. Jukebox checks on a schedule instead.""",
  """settings.noDistributorTitle""": """Install a distributor""",
  """settings.noDistributorBody""":
      """UnifiedPush delivers notifications through a separate distributor app, such as ntfy, NextPush or Sunup. Install one, then choose UnifiedPush again.""",
  """settings.chooseDistributor""": """Choose a distributor""",
  """settings.learnMore""": """Learn more""",
  """settings.serverNoWebPush""":
      """Your server doesn't accept web push. It needs Nextcloud 34 or later, with web push allowed under Administration settings → Notifications.""",
  """settings.deliveryEnabled""": """Instant notifications are on.""",
  """settings.pushSetup""": """Setting up UnifiedPush""",
  """settings.pushSetupSubtitle""": """What instant notifications need""",
  """settings.pushSetupStep1""":
      """Install a UnifiedPush distributor app, such as ntfy, NextPush or Sunup.""",
  """settings.pushSetupStep2""":
      """Your server needs Nextcloud 34 or later, with web push allowed by an administrator under Administration settings → Notifications.""",
  """settings.pushSetupStep3""":
      """Choose UnifiedPush under Delivery, then pick your distributor.""",
  """settings.pushSetupNote""":
      """Jukebox keeps checking on a schedule until your server confirms the subscription.""",
  """settings.watchSubtitle""": """Pair a Wear OS watch and sign it in""",
  """settings.diagnostics.title""": """Diagnostic logs""",
  """settings.diagnostics.subtitle""":
      """View and share an anonymized log for bug reports""",
  """settings.diagnostics.body""":
      """Jukebox keeps a short log of its requests, syncing and errors on this device. Server addresses, usernames, passwords and tokens are masked, and what's in your library is never recorded. Share it when you report a problem.""",
  """settings.diagnostics.thisDevice""": """This device""",
  """settings.diagnostics.watch""": """Watch""",
  """settings.diagnostics.problemsOnly""": """Problems only""",
  """settings.diagnostics.empty""": """Nothing logged yet""",
  """settings.diagnostics.copied""": """Log copied""",
  """settings.diagnostics.share""": """Share""",
  """settings.diagnostics.shareFailed""": """Couldn't share the log""",
  """settings.diagnostics.clearTitle""": """Clear the log?""",
  """settings.diagnostics.clearBody""":
      """This deletes everything logged on this device so far.""",
  """settings.diagnostics.watchLoading""": """Asking your watch…""",
  """settings.diagnostics.watchUnavailable""":
      """Couldn't reach your watch. Open Jukebox on the watch and try again.""",
  """notifications.title""": """Notifications""",
  """notifications.empty""": """No new notifications.""",
  """notifications.failedToLoad""": """Failed to load notifications.""",
  """notifications.dismissAll""": """Dismiss all""",
  """notifications.justNow""": """just now""",
  """notifications.dismissed""": """Notification dismissed""",
  """share.title""": """Share to Jukebox""",
  """share.subscribe""": """Subscribe""",
  """share.save""": """Save to Jukebox""",
  """share.follow""": """Follow channel""",
  """share.addToPlaylist""": """Add to playlist""",
  """share.kindPodcast""": """Podcast""",
  """share.kindYouTubeVideo""": """YouTube video""",
  """share.kindYouTubeChannel""": """YouTube channel""",
  """share.kindYouTubePlaylist""": """YouTube playlist""",
  """share.kindRadio""": """Radio stream""",
  """share.unsupported""": """Jukebox can't use this link""",
  """share.unsupportedHint""":
      """Share a podcast feed, a YouTube video or channel, or a radio stream to Jukebox.""",
  """share.youtubePlaylistHint""":
      """Jukebox saves YouTube videos and channels, not playlists. Share a video from this playlist, or its channel.""",
  """share.radioTitle""": """Add this station from Radio search""",
  """share.radioHint""":
      """Jukebox adds the radio stations it finds in its station directory. Search for this station in Radio in Jukebox on the web.""",
  """share.subscribed""": """Subscribed""",
  """share.alreadySubscribed""": """You're already subscribed""",
  """share.saved""": """Saved to Jukebox""",
  """share.following""": """You're following this channel""",
  """share.noPlaylists""": """You have no playlists to add to.""",
  """share.needsServer""":
      """This needs your server. Check your connection and try again.""",
  """share.failed""": """Something went wrong. Try again.""",
  """share.watch""": """Watch""",
  """search.title""": """Search""",
  """search.hint""": """Search your library""",
  """search.kindMusic""": """Music""",
  """search.kindVideos""": """Videos""",
  """search.kindPodcasts""": """Podcasts""",
  """search.kindAudiobooks""": """Audiobooks""",
  """search.kindRadio""": """Radio""",
  """search.groupTracks""": """Tracks""",
  """search.groupAlbums""": """Albums""",
  """search.groupArtists""": """Artists""",
  """search.groupPodcasts""": """Podcasts""",
  """search.groupEpisodes""": """Podcast episodes""",
  """search.groupAudiobooks""": """Audiobooks""",
  """search.groupVideos""": """Videos""",
  """search.groupStations""": """Radio stations""",
  """search.typeMore""": """Type at least two characters to search.""",
  """search.failed""": """Couldn't search your library""",
  """search.recent""": """Recent searches""",
  """search.clearRecent""": """Clear recent searches""",
  """search.forgetRecent""": """Remove from recent searches""",
  """search.openOnWeb""": """Open on the web""",
  """search.goToAlbum""": """Go to album""",
  """search.trackFailed""": """Couldn't find this track""",
  """sync.offline""": """Offline""",
  """sync.syncing""": """Syncing changes…""",
  """sync.synced""": """All changes saved""",
  """sync.syncError""": """Couldn't sync changes""",
  """sync.failedOne""": """Couldn't save a change: the server kept failing.""",
  """sync.retry""": """Retry now""",
  """wear.notSignedIn""": """Sign in on your phone""",
  """wear.account""": """Account""",
  """wear.openOnPhone""": """Open on phone""",
  """wear.openedOnPhone""": """Check your phone""",
  """wear.openOnPhoneFailed""": """Couldn't reach your phone""",
  """wear.setupTitle""": """Set up Jukebox""",
  """wear.setupBody""": """Sign in from your phone — nothing to type here.""",
  """wear.setupNoLink""": """No phone link""",
  """wear.setupNoLinkBody""":
      """This watch can't reach a phone. Jukebox needs one to sign in.""",
  """wear.setupNoPhone""": """Connect your phone""",
  """wear.setupNoPhoneBody""":
      """Bring your phone closer and keep this screen open.""",
  """wear.setupPhoneSignedOut""": """Sign in on your phone first""",
  """wear.setupPhoneSignedOutBody""":
      """Your phone isn't signed in to Jukebox yet.""",
  """wear.setupSyncing""": """Getting your library""",
  """wear.setupSyncingBody""": """Almost there.""",
  """wear.signOutWait""": """Send first""",
  """wear.signOutSending""": """Sending…""",
  """wear.signOutAnyway""": """Sign out anyway""",
  """wear.signOutTitle""": """Sign out?""",
  """wear.signOutBody""":
      """This watch signs out. Your phone stays signed in.""",
  """wear.settings""": """Settings""",
  """wear.refreshInterval""": """Refresh""",
  """wear.refreshOff""": """Off""",
  """wear.allSaved""": """All saved""",
  """wear.agoJustNow""": """just now""",
  """wear.setUpAgain""": """Set up again""",
  """wear.sessionExpiredShort""":
      """Your phone needs to sign this watch in again.""",
  """wear.needsConnection""": """Needs a connection""",
  """wear.needsWifi""": """Server needs Wi-Fi""",
  """wear.crown""": """Crown""",
  """wear.crownScrollsList""": """Scroll the list""",
  """wear.crownTurnsPages""": """Turn pages""",
  """wear.qrSignIn""": """Sign in with QR""",
  """wear.qrServer""": """Your server""",
  """wear.qrShowCode""": """Show code""",
  """wear.qrUnreachable""": """Couldn't reach that server""",
  """wear.qrExpired""": """The code expired""",
  """wear.qrNotSaved""": """Couldn't save the sign-in on this watch""",
  """wear.qrStartOver""": """Start over""",
  """wear.certUntrustedShort""": """Server not verified""",
  """wear.serverMovedShort""": """Server address moved""",
  """wear.trustCertificate""": """Trust certificate""",
  """wear.certTrust""": """Trust""",
  """wear.certUnreadable""": """Couldn't read that server's certificate""",
  """wear.notifications""": """Notifications""",
  """wear.notificationsAllowed""": """Allowed""",
  """wear.notificationsBlocked""": """Blocked""",
  """wear.followPhone""": """Follow phone""",
  """wear.accent""": """Accent""",
  """wear.accentServer""": """Your Nextcloud color""",
  """wear.accentApp""": """Jukebox color""",
  """wear.home""": """Home""",
  """wear.homeEmpty""": """Nothing to show""",
  """watch.title""": """Watch""",
  """watch.requestWarning""":
      """Only allow this if the watch is yours. It gets the same access to your account as this phone.""",
  """watch.allow""": """Allow""",
  """watch.deny""": """Deny""",
  """watch.transferring""": """Signing in your watch""",
  """watch.transferringBody""": """Keep this screen open until it finishes.""",
  """watch.pairedSnack""": """Your watch is signed in""",
  """watch.pairFailedSnack""": """Couldn't reach your watch""",
  """watch.waitingBody""":
      """Open Jukebox on your watch and tap Open on phone. The request shows up here.""",
  """watch.pairedBody""":
      """Your watch is signed in and keeps in step with this phone.""",
  """watch.pairedStatus""": """Signed in""",
  """watch.unnamedWatch""": """Your watch""",
  """watch.unpair""": """Unpair watch""",
  """watch.unpairSubtitle""": """Sign this watch out and stop syncing to it""",
  """watch.unpairTitle""": """Unpair this watch?""",
  """watch.unpairBody""":
      """The watch signs out and forgets your account. You can set it up again any time.""",
};
