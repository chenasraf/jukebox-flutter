// GENERATED FILE, do not edit!
// ignore_for_file: annotate_overrides, non_constant_identifier_names, prefer_single_quotes, unused_element, unused_field, unnecessary_string_interpolations, unnecessary_brace_in_string_interps
import 'package:i18n/i18n.dart' as i18n;
import 'messages.i18n.dart';

String get _languageCode => 'de';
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

class MessagesDe extends Messages {
  const MessagesDe();
  String get locale => "de";
  String get languageCode => "de";
  CommonMessagesDe get common => CommonMessagesDe(this);
  LoginMessagesDe get login => LoginMessagesDe(this);
  HomeMessagesDe get home => HomeMessagesDe(this);
  NavMessagesDe get nav => NavMessagesDe(this);
  PodcastsMessagesDe get podcasts => PodcastsMessagesDe(this);
  AudiobooksMessagesDe get audiobooks => AudiobooksMessagesDe(this);
  MusicMessagesDe get music => MusicMessagesDe(this);
  RadioMessagesDe get radio => RadioMessagesDe(this);
  VideosMessagesDe get videos => VideosMessagesDe(this);
  YoutubeMessagesDe get youtube => YoutubeMessagesDe(this);
  PlaylistsMessagesDe get playlists => PlaylistsMessagesDe(this);
  PlayerMessagesDe get player => PlayerMessagesDe(this);
  CastMessagesDe get cast => CastMessagesDe(this);
  DownloadsMessagesDe get downloads => DownloadsMessagesDe(this);
  OnboardingMessagesDe get onboarding => OnboardingMessagesDe(this);
  NotificationsIntroMessagesDe get notificationsIntro =>
      NotificationsIntroMessagesDe(this);
  AboutMessagesDe get about => AboutMessagesDe(this);
  SettingsMessagesDe get settings => SettingsMessagesDe(this);
  NotificationsMessagesDe get notifications => NotificationsMessagesDe(this);
  ShareMessagesDe get share => ShareMessagesDe(this);
  SearchMessagesDe get search => SearchMessagesDe(this);
  SyncMessagesDe get sync => SyncMessagesDe(this);
  WearMessagesDe get wear => WearMessagesDe(this);
  WatchMessagesDe get watch => WatchMessagesDe(this);
}

class CommonMessagesDe extends CommonMessages {
  final MessagesDe _parent;
  const CommonMessagesDe(this._parent) : super(_parent);

  /// ```dart
  /// "Jukebox"
  /// ```
  String get appTitle => """Jukebox""";

  /// ```dart
  /// "Hinzufügen"
  /// ```
  String get add => """Hinzufügen""";

  /// ```dart
  /// "Abbrechen"
  /// ```
  String get cancel => """Abbrechen""";

  /// ```dart
  /// "Erneut versuchen"
  /// ```
  String get retry => """Erneut versuchen""";

  /// ```dart
  /// "Aktualisieren"
  /// ```
  String get refresh => """Aktualisieren""";

  /// ```dart
  /// "Abmelden"
  /// ```
  String get logout => """Abmelden""";

  /// ```dart
  /// "Kopieren"
  /// ```
  String get copy => """Kopieren""";

  /// ```dart
  /// "Kopiert"
  /// ```
  String get copied => """Kopiert""";

  /// ```dart
  /// "Fertig"
  /// ```
  String get closeDialog => """Fertig""";

  /// ```dart
  /// "Ausblenden"
  /// ```
  String get dismiss => """Ausblenden""";

  /// ```dart
  /// "Alle auswählen"
  /// ```
  String get selectAll => """Alle auswählen""";

  /// ```dart
  /// "Auswahl aufheben"
  /// ```
  String get clearSelection => """Auswahl aufheben""";

  /// ```dart
  /// "Suchen"
  /// ```
  String get search => """Suchen""";

  /// ```dart
  /// "Leeren"
  /// ```
  String get clear => """Leeren""";

  /// ```dart
  /// "Mehr"
  /// ```
  String get more => """Mehr""";

  /// ```dart
  /// "Sortieren"
  /// ```
  String get sort => """Sortieren""";

  /// ```dart
  /// "Name"
  /// ```
  String get sortName => """Name""";

  /// ```dart
  /// "Titel"
  /// ```
  String get sortTitle => """Titel""";

  /// ```dart
  /// "Künstler"
  /// ```
  String get sortArtist => """Künstler""";

  /// ```dart
  /// "Autor"
  /// ```
  String get sortAuthor => """Autor""";

  /// ```dart
  /// "Kanal"
  /// ```
  String get sortChannel => """Kanal""";

  /// ```dart
  /// "Land"
  /// ```
  String get sortCountry => """Land""";

  /// ```dart
  /// "Neueste zuerst"
  /// ```
  String get sortNewest => """Neueste zuerst""";

  /// ```dart
  /// "Meiste Titel"
  /// ```
  String get sortMostSongs => """Meiste Titel""";

  /// ```dart
  /// "Meiste Einträge"
  /// ```
  String get sortMostItems => """Meiste Einträge""";

  /// ```dart
  /// "Zuletzt hinzugefügt"
  /// ```
  String get sortRecentlyAdded => """Zuletzt hinzugefügt""";

  /// ```dart
  /// "Zuletzt geändert"
  /// ```
  String get sortRecentlyChanged => """Zuletzt geändert""";

  /// ```dart
  /// "Jahr"
  /// ```
  String get sortYear => """Jahr""";

  /// ```dart
  /// "Dazu hast du keine Berechtigung"
  /// ```
  String get permissionDenied => """Dazu hast du keine Berechtigung""";

  /// ```dart
  /// "Anmeldung abgelaufen"
  /// ```
  String get sessionExpiredTitle => """Anmeldung abgelaufen""";

  /// ```dart
  /// "Der Server akzeptiert deine Anmeldung nicht mehr. Deine Daten sind weiterhin vorhanden, und alle Änderungen warten, bis du dich erneut anmeldest."
  /// ```
  String get sessionExpiredBody =>
      """Der Server akzeptiert deine Anmeldung nicht mehr. Deine Daten sind weiterhin vorhanden, und alle Änderungen warten, bis du dich erneut anmeldest.""";

  /// ```dart
  /// "Erneut anmelden"
  /// ```
  String get signInAgain => """Erneut anmelden""";

  /// ```dart
  /// "Serveradresse hat sich geändert"
  /// ```
  String get serverMovedTitle => """Serveradresse hat sich geändert""";

  /// ```dart
  /// "Dein Server antwortet jetzt unter ${address}. Deine Änderungen warten hier, bis die App die neue Adresse verwendet."
  /// ```
  String serverMovedBody(String address) =>
      """Dein Server antwortet jetzt unter ${address}. Deine Änderungen warten hier, bis die App die neue Adresse verwendet.""";

  /// ```dart
  /// "Dein Server leitet Änderungen an eine andere Adresse weiter, daher können sie nicht gespeichert werden. Sie warten hier, bis du dich mit der aktuellen Serveradresse erneut anmeldest."
  /// ```
  String get serverMovedUnknownBody =>
      """Dein Server leitet Änderungen an eine andere Adresse weiter, daher können sie nicht gespeichert werden. Sie warten hier, bis du dich mit der aktuellen Serveradresse erneut anmeldest.""";

  /// ```dart
  /// "Neue Adresse verwenden"
  /// ```
  String get useNewAddress => """Neue Adresse verwenden""";

  /// ```dart
  /// "Rückgängig"
  /// ```
  String get undo => """Rückgängig""";

  /// ```dart
  /// "Zum Filtern tippen..."
  /// ```
  String get searchHint => """Zum Filtern tippen...""";

  /// ```dart
  /// "Suche leeren"
  /// ```
  String get clearSearch => """Suche leeren""";
}

class LoginMessagesDe extends LoginMessages {
  final MessagesDe _parent;
  const LoginMessagesDe(this._parent) : super(_parent);

  /// ```dart
  /// "Mit deiner Nextcloud-Instanz verbinden"
  /// ```
  String get connectToNextcloud => """Mit deiner Nextcloud-Instanz verbinden""";

  /// ```dart
  /// "Server-URL"
  /// ```
  String get serverUrl => """Server-URL""";

  /// ```dart
  /// "cloud.example.com"
  /// ```
  String get serverUrlHint => """cloud.example.com""";

  /// ```dart
  /// "Verbinden"
  /// ```
  String get connect => """Verbinden""";

  /// ```dart
  /// """
  /// Warte auf Authentifizierung...
  /// Bitte melde dich in deinem Browser an.
  /// """
  /// ```
  String get waitingForAuth => """Warte auf Authentifizierung...
Bitte melde dich in deinem Browser an.""";

  /// ```dart
  /// "Verbindung zum Server fehlgeschlagen. Bitte überprüfe die URL."
  /// ```
  String get couldNotConnect =>
      """Verbindung zum Server fehlgeschlagen. Bitte überprüfe die URL.""";

  /// ```dart
  /// "Anmeldung fehlgeschlagen. Bitte versuche es erneut."
  /// ```
  String get loginFailed =>
      """Anmeldung fehlgeschlagen. Bitte versuche es erneut.""";

  /// ```dart
  /// "Details anzeigen"
  /// ```
  String get seeDetails => """Details anzeigen""";

  /// ```dart
  /// "Fehlerdetails"
  /// ```
  String get errorDetailsTitle => """Fehlerdetails""";

  /// ```dart
  /// "Nicht vertrauenswürdiges Zertifikat"
  /// ```
  String get untrustedCertTitle => """Nicht vertrauenswürdiges Zertifikat""";

  /// ```dart
  /// "${host} verwendet ein Zertifikat, dem dein Gerät nicht vertraut — meist weil es selbst signiert ist. Vergleiche den Fingerabdruck mit dem, den dir dein Server-Admin gegeben hat, bevor du ihm vertraust."
  /// ```
  String untrustedCertBody(String host) =>
      """${host} verwendet ein Zertifikat, dem dein Gerät nicht vertraut — meist weil es selbst signiert ist. Vergleiche den Fingerabdruck mit dem, den dir dein Server-Admin gegeben hat, bevor du ihm vertraust.""";

  /// ```dart
  /// "Vertraue diesem Zertifikat nur, wenn du den Fingerabdruck wiedererkennst. Einem unerwarteten Zertifikat zu vertrauen kann es einem Angreifer ermöglichen, deinen Datenverkehr mitzulesen."
  /// ```
  String get untrustedCertWarning =>
      """Vertraue diesem Zertifikat nur, wenn du den Fingerabdruck wiedererkennst. Einem unerwarteten Zertifikat zu vertrauen kann es einem Angreifer ermöglichen, deinen Datenverkehr mitzulesen.""";

  /// ```dart
  /// "Zertifikat vertrauen"
  /// ```
  String get trustCertificate => """Zertifikat vertrauen""";

  /// ```dart
  /// "SHA-256-Fingerabdruck"
  /// ```
  String get certFingerprint => """SHA-256-Fingerabdruck""";

  /// ```dart
  /// "Inhaber"
  /// ```
  String get certSubject => """Inhaber""";

  /// ```dart
  /// "Aussteller"
  /// ```
  String get certIssuer => """Aussteller""";

  /// ```dart
  /// "Gültig"
  /// ```
  String get certValidity => """Gültig""";

  /// ```dart
  /// "Stattdessen mit App-Passwort anmelden"
  /// ```
  String get useAppPassword => """Stattdessen mit App-Passwort anmelden""";

  /// ```dart
  /// "Stattdessen im Browser anmelden"
  /// ```
  String get useBrowserLogin => """Stattdessen im Browser anmelden""";

  /// ```dart
  /// "Benutzername"
  /// ```
  String get username => """Benutzername""";

  /// ```dart
  /// "App-Passwort"
  /// ```
  String get appPassword => """App-Passwort""";

  /// ```dart
  /// "Erstelle ein App-Passwort in Nextcloud unter Einstellungen → Sicherheit → Geräte & Sitzungen. Nutze dies, wenn die Browser-Anmeldung nicht startet oder dein Server ein selbstsigniertes Zertifikat verwendet."
  /// ```
  String get appPasswordHelp =>
      """Erstelle ein App-Passwort in Nextcloud unter Einstellungen → Sicherheit → Geräte & Sitzungen. Nutze dies, wenn die Browser-Anmeldung nicht startet oder dein Server ein selbstsigniertes Zertifikat verwendet.""";

  /// ```dart
  /// "Bitte gib deinen Benutzernamen und dein App-Passwort ein."
  /// ```
  String get appPasswordMissing =>
      """Bitte gib deinen Benutzernamen und dein App-Passwort ein.""";

  /// ```dart
  /// "Anmelden"
  /// ```
  String get signIn => """Anmelden""";

  /// ```dart
  /// "Server nicht erreichbar. Prüfe die Adresse sowie deine Netzwerk- oder VPN-Verbindung."
  /// ```
  String get couldNotReachServer =>
      """Server nicht erreichbar. Prüfe die Adresse sowie deine Netzwerk- oder VPN-Verbindung.""";

  /// ```dart
  /// "Der Server hat zu lange nicht geantwortet. Prüfe deine Netzwerk- oder VPN-Verbindung und versuche es erneut."
  /// ```
  String get connectionTimeout =>
      """Der Server hat zu lange nicht geantwortet. Prüfe deine Netzwerk- oder VPN-Verbindung und versuche es erneut.""";

  /// ```dart
  /// "Angemeldet, aber dieses Gerät konnte deine Anmeldung nicht speichern. Lösche den Speicher von Jukebox in den Geräteeinstellungen und melde dich erneut an."
  /// ```
  String get couldNotSaveSignIn =>
      """Angemeldet, aber dieses Gerät konnte deine Anmeldung nicht speichern. Lösche den Speicher von Jukebox in den Geräteeinstellungen und melde dich erneut an.""";

  /// ```dart
  /// "Das Zertifikat des Servers konnte nicht zur Überprüfung gelesen werden. Die Verbindung ist möglicherweise instabil oder der Server nicht erreichbar."
  /// ```
  String get certProbeFailed =>
      """Das Zertifikat des Servers konnte nicht zur Überprüfung gelesen werden. Die Verbindung ist möglicherweise instabil oder der Server nicht erreichbar.""";
}

class HomeMessagesDe extends HomeMessages {
  final MessagesDe _parent;
  const HomeMessagesDe(this._parent) : super(_parent);

  /// ```dart
  /// "Jukebox ist nicht installiert"
  /// ```
  String get serverAppMissingTitle => """Jukebox ist nicht installiert""";

  /// ```dart
  /// "Diese App ist ein Client für die Jukebox-App auf Nextcloud. Es scheint, dass Jukebox noch nicht auf deinem Server installiert ist. Bitte deinen Administrator, es aus dem Nextcloud App Store zu installieren, oder installiere es selbst, wenn du Administratorzugang hast."
  /// ```
  String get serverAppMissingBody =>
      """Diese App ist ein Client für die Jukebox-App auf Nextcloud. Es scheint, dass Jukebox noch nicht auf deinem Server installiert ist. Bitte deinen Administrator, es aus dem Nextcloud App Store zu installieren, oder installiere es selbst, wenn du Administratorzugang hast.""";

  /// ```dart
  /// "Nextcloud-Apps öffnen"
  /// ```
  String get openAppStore => """Nextcloud-Apps öffnen""";

  /// ```dart
  /// "Mehr erfahren"
  /// ```
  String get learnMore => """Mehr erfahren""";

  /// ```dart
  /// "Jukebox braucht ein Update"
  /// ```
  String get serverAppOutdatedTitle => """Jukebox braucht ein Update""";

  /// ```dart
  /// "Diese App braucht Jukebox ${version} oder neuer auf deiner Nextcloud. Bitte deinen Administrator, es im Nextcloud App Store zu aktualisieren, oder aktualisiere es selbst, wenn du Administratorzugang hast."
  /// ```
  String serverAppOutdatedBody(String version) =>
      """Diese App braucht Jukebox ${version} oder neuer auf deiner Nextcloud. Bitte deinen Administrator, es im Nextcloud App Store zu aktualisieren, oder aktualisiere es selbst, wenn du Administratorzugang hast.""";
}

class NavMessagesDe extends NavMessages {
  final MessagesDe _parent;
  const NavMessagesDe(this._parent) : super(_parent);

  /// ```dart
  /// "Podcasts"
  /// ```
  String get podcasts => """Podcasts""";

  /// ```dart
  /// "Hörbücher"
  /// ```
  String get audiobooks => """Hörbücher""";

  /// ```dart
  /// "Musik"
  /// ```
  String get music => """Musik""";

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

class PodcastsMessagesDe extends PodcastsMessages {
  final MessagesDe _parent;
  const PodcastsMessagesDe(this._parent) : super(_parent);

  /// ```dart
  /// "Weiterhören"
  /// ```
  String get continueListening => """Weiterhören""";

  /// ```dart
  /// "Abonnements"
  /// ```
  String get subscriptions => """Abonnements""";

  /// ```dart
  /// "Noch keine Podcasts"
  /// ```
  String get emptyTitle => """Noch keine Podcasts""";

  /// ```dart
  /// "Podcasts, die du in Jukebox auf Nextcloud abonnierst, erscheinen hier."
  /// ```
  String get emptyBody =>
      """Podcasts, die du in Jukebox auf Nextcloud abonnierst, erscheinen hier.""";

  /// ```dart
  /// "Deine Podcasts konnten nicht geladen werden"
  /// ```
  String get loadFailed => """Deine Podcasts konnten nicht geladen werden""";

  /// ```dart
  /// "Die Folgen konnten nicht geladen werden"
  /// ```
  String get episodesLoadFailed =>
      """Die Folgen konnten nicht geladen werden""";

  /// ```dart
  /// "Als Raster anzeigen"
  /// ```
  String get showAsGrid => """Als Raster anzeigen""";

  /// ```dart
  /// "Als Liste anzeigen"
  /// ```
  String get showAsList => """Als Liste anzeigen""";

  /// ```dart
  /// "Favorit"
  /// ```
  String get favorite => """Favorit""";

  /// ```dart
  /// "Gehört"
  /// ```
  String get played => """Gehört""";

  /// ```dart
  /// "Auf dem Server gespeichert"
  /// ```
  String get downloaded => """Auf dem Server gespeichert""";

  /// ```dart
  /// "Noch ${time}"
  /// ```
  String timeLeft(String time) => """Noch ${time}""";

  /// ```dart
  /// "${hours} Std. ${minutes} Min."
  /// ```
  String durationHoursMinutes(int hours, int minutes) =>
      """${hours} Std. ${minutes} Min.""";

  /// ```dart
  /// "${hours} Std."
  /// ```
  String durationHours(int hours) => """${hours} Std.""";

  /// ```dart
  /// "${minutes} Min."
  /// ```
  String durationMinutes(int minutes) => """${minutes} Min.""";

  /// ```dart
  /// "Unter einer Minute"
  /// ```
  String get durationUnderMinute => """Unter einer Minute""";

  /// ```dart
  /// "Neueste zuerst"
  /// ```
  String get newestFirst => """Neueste zuerst""";

  /// ```dart
  /// "Älteste zuerst"
  /// ```
  String get oldestFirst => """Älteste zuerst""";

  /// ```dart
  /// "Gehörte Folgen ausblenden"
  /// ```
  String get hidePlayed => """Gehörte Folgen ausblenden""";

  /// ```dart
  /// "${_plural(count, one: '1 Folge', many: '${count} Folgen')}"
  /// ```
  String episodeCount(int count) =>
      """${_plural(count, one: '1 Folge', many: '${count} Folgen')}""";

  /// ```dart
  /// "Noch keine Folgen"
  /// ```
  String get noEpisodes => """Noch keine Folgen""";

  /// ```dart
  /// "Du hast alle Folgen gehört"
  /// ```
  String get allEpisodesPlayed => """Du hast alle Folgen gehört""";

  /// ```dart
  /// "Mehr anzeigen"
  /// ```
  String get showMore => """Mehr anzeigen""";

  /// ```dart
  /// "Weniger anzeigen"
  /// ```
  String get showLess => """Weniger anzeigen""";

  /// ```dart
  /// "Shownotes"
  /// ```
  String get showNotes => """Shownotes""";

  /// ```dart
  /// "Diese Folge hat keine Shownotes."
  /// ```
  String get noShowNotes => """Diese Folge hat keine Shownotes.""";

  /// ```dart
  /// "Die Shownotes konnten nicht geladen werden"
  /// ```
  String get notesLoadFailed =>
      """Die Shownotes konnten nicht geladen werden""";

  /// ```dart
  /// "Die Einstellung konnte nicht gespeichert werden"
  /// ```
  String get settingFailed =>
      """Die Einstellung konnte nicht gespeichert werden""";

  /// ```dart
  /// "Folge ohne Titel"
  /// ```
  String get untitledEpisode => """Folge ohne Titel""";

  /// ```dart
  /// "Als gehört markieren"
  /// ```
  String get markPlayed => """Als gehört markieren""";

  /// ```dart
  /// "Bis hier als gehört markieren"
  /// ```
  String get markPlayedUpToHere => """Bis hier als gehört markieren""";

  /// ```dart
  /// "Als nicht gehört markieren"
  /// ```
  String get markUnplayed => """Als nicht gehört markieren""";
}

class AudiobooksMessagesDe extends AudiobooksMessages {
  final MessagesDe _parent;
  const AudiobooksMessagesDe(this._parent) : super(_parent);

  /// ```dart
  /// "Weiterhören"
  /// ```
  String get continueListening => """Weiterhören""";

  /// ```dart
  /// "Bibliothek"
  /// ```
  String get library => """Bibliothek""";

  /// ```dart
  /// "Noch keine Hörbücher"
  /// ```
  String get emptyTitle => """Noch keine Hörbücher""";

  /// ```dart
  /// "Hörbücher aus den Ordnern, die Jukebox auf Nextcloud durchsucht, erscheinen hier."
  /// ```
  String get emptyBody =>
      """Hörbücher aus den Ordnern, die Jukebox auf Nextcloud durchsucht, erscheinen hier.""";

  /// ```dart
  /// "Deine Hörbücher konnten nicht geladen werden"
  /// ```
  String get loadFailed => """Deine Hörbücher konnten nicht geladen werden""";

  /// ```dart
  /// "Dieses Hörbuch konnte nicht geladen werden"
  /// ```
  String get bookLoadFailed => """Dieses Hörbuch konnte nicht geladen werden""";

  /// ```dart
  /// "Zuletzt gehört"
  /// ```
  String get sortRecentlyListened => """Zuletzt gehört""";

  /// ```dart
  /// "Titel"
  /// ```
  String get sortTitle => """Titel""";

  /// ```dart
  /// "Autor"
  /// ```
  String get sortAuthor => """Autor""";

  /// ```dart
  /// "Zuletzt hinzugefügt"
  /// ```
  String get sortRecentlyAdded => """Zuletzt hinzugefügt""";

  /// ```dart
  /// "Reihen"
  /// ```
  String get bySeries => """Reihen""";

  /// ```dart
  /// "Autor"
  /// ```
  String get author => """Autor""";

  /// ```dart
  /// "Alle Autoren"
  /// ```
  String get allAuthors => """Alle Autoren""";

  /// ```dart
  /// "Keine Reihe"
  /// ```
  String get noSeries => """Keine Reihe""";

  /// ```dart
  /// "${series} #${index}"
  /// ```
  String seriesNumber(String series, String index) => """${series} #${index}""";

  /// ```dart
  /// "Gelesen von ${narrator}"
  /// ```
  String narratedBy(String narrator) => """Gelesen von ${narrator}""";

  /// ```dart
  /// "Abspielen"
  /// ```
  String get play => """Abspielen""";

  /// ```dart
  /// "Weiterhören"
  /// ```
  String get continueBook => """Weiterhören""";

  /// ```dart
  /// "Erneut hören"
  /// ```
  String get listenAgain => """Erneut hören""";

  /// ```dart
  /// "Fertig gehört"
  /// ```
  String get finished => """Fertig gehört""";

  /// ```dart
  /// "${chapter}, bei ${time}"
  /// ```
  String atChapter(String chapter, String time) =>
      """${chapter}, bei ${time}""";

  /// ```dart
  /// "${_plural(count, one: '1 Kapitel', many: '${count} Kapitel')}"
  /// ```
  String chapterCount(int count) =>
      """${_plural(count, one: '1 Kapitel', many: '${count} Kapitel')}""";

  /// ```dart
  /// "Kapitel ${number}"
  /// ```
  String chapterNumber(int number) => """Kapitel ${number}""";

  /// ```dart
  /// "Gehört"
  /// ```
  String get listened => """Gehört""";

  /// ```dart
  /// "Hier bist du"
  /// ```
  String get currentChapter => """Hier bist du""";

  /// ```dart
  /// "Lesezeichen"
  /// ```
  String get bookmarks => """Lesezeichen""";

  /// ```dart
  /// "Keine Lesezeichen in diesem Buch."
  /// ```
  String get noBookmarks => """Keine Lesezeichen in diesem Buch.""";

  /// ```dart
  /// "Kapitel"
  /// ```
  String get chapters => """Kapitel""";

  /// ```dart
  /// "Noch ${time} im Buch"
  /// ```
  String leftInBook(String time) => """Noch ${time} im Buch""";

  /// ```dart
  /// "Zeit im ganzen Buch zeigen"
  /// ```
  String get showBookTime => """Zeit im ganzen Buch zeigen""";

  /// ```dart
  /// "Zeit in diesem Kapitel zeigen"
  /// ```
  String get showChapterTime => """Zeit in diesem Kapitel zeigen""";

  /// ```dart
  /// "Diese Stelle merken"
  /// ```
  String get addBookmark => """Diese Stelle merken""";

  /// ```dart
  /// "Notiz"
  /// ```
  String get bookmarkNote => """Notiz""";

  /// ```dart
  /// "Optional"
  /// ```
  String get bookmarkNoteHint => """Optional""";

  /// ```dart
  /// "Lesezeichen hinzufügen"
  /// ```
  String get saveBookmark => """Lesezeichen hinzufügen""";

  /// ```dart
  /// "Lesezeichen hinzugefügt"
  /// ```
  String get bookmarkAdded => """Lesezeichen hinzugefügt""";

  /// ```dart
  /// "Notiz bearbeiten"
  /// ```
  String get editNote => """Notiz bearbeiten""";

  /// ```dart
  /// "Speichern"
  /// ```
  String get saveNote => """Speichern""";

  /// ```dart
  /// "Lesezeichen löschen"
  /// ```
  String get deleteBookmark => """Lesezeichen löschen""";

  /// ```dart
  /// "Lesezeichen gelöscht"
  /// ```
  String get bookmarkDeleted => """Lesezeichen gelöscht""";

  /// ```dart
  /// "Als gehört markieren"
  /// ```
  String get markListened => """Als gehört markieren""";

  /// ```dart
  /// "Als nicht gehört markieren"
  /// ```
  String get markNotListened => """Als nicht gehört markieren""";

  /// ```dart
  /// "Bis hier als gehört markieren"
  /// ```
  String get markListenedUpToHere => """Bis hier als gehört markieren""";
}

class MusicMessagesDe extends MusicMessages {
  final MessagesDe _parent;
  const MusicMessagesDe(this._parent) : super(_parent);

  /// ```dart
  /// "Alben"
  /// ```
  String get albums => """Alben""";

  /// ```dart
  /// "Künstler"
  /// ```
  String get artists => """Künstler""";

  /// ```dart
  /// "Titel"
  /// ```
  String get tracks => """Titel""";

  /// ```dart
  /// "Genres"
  /// ```
  String get genres => """Genres""";

  /// ```dart
  /// "Noch keine Musik"
  /// ```
  String get emptyTitle => """Noch keine Musik""";

  /// ```dart
  /// "Musik aus den Ordnern, die Jukebox auf Nextcloud durchsucht, erscheint hier."
  /// ```
  String get emptyBody =>
      """Musik aus den Ordnern, die Jukebox auf Nextcloud durchsucht, erscheint hier.""";

  /// ```dart
  /// "Deine Musik konnte nicht geladen werden"
  /// ```
  String get loadFailed => """Deine Musik konnte nicht geladen werden""";

  /// ```dart
  /// "Dieses Album konnte nicht geladen werden"
  /// ```
  String get albumLoadFailed => """Dieses Album konnte nicht geladen werden""";

  /// ```dart
  /// "Dieser Künstler konnte nicht geladen werden"
  /// ```
  String get artistLoadFailed =>
      """Dieser Künstler konnte nicht geladen werden""";

  /// ```dart
  /// "Dieses Genre konnte nicht geladen werden"
  /// ```
  String get genreLoadFailed => """Dieses Genre konnte nicht geladen werden""";

  /// ```dart
  /// "Titel"
  /// ```
  String get sortTitle => """Titel""";

  /// ```dart
  /// "Künstler"
  /// ```
  String get sortArtist => """Künstler""";

  /// ```dart
  /// "Album"
  /// ```
  String get sortAlbum => """Album""";

  /// ```dart
  /// "Jahr"
  /// ```
  String get sortYear => """Jahr""";

  /// ```dart
  /// "Zuletzt hinzugefügt"
  /// ```
  String get sortRecentlyAdded => """Zuletzt hinzugefügt""";

  /// ```dart
  /// "Als Raster anzeigen"
  /// ```
  String get showAsGrid => """Als Raster anzeigen""";

  /// ```dart
  /// "Als Liste anzeigen"
  /// ```
  String get showAsList => """Als Liste anzeigen""";

  /// ```dart
  /// "Unbekanntes Album"
  /// ```
  String get unknownAlbum => """Unbekanntes Album""";

  /// ```dart
  /// "Unbekannter Künstler"
  /// ```
  String get unknownArtist => """Unbekannter Künstler""";

  /// ```dart
  /// "Ohne Titel"
  /// ```
  String get untitledTrack => """Ohne Titel""";

  /// ```dart
  /// "CD ${number}"
  /// ```
  String disc(int number) => """CD ${number}""";

  /// ```dart
  /// "${_plural(count, one: '1 Titel', many: '${count} Titel')}"
  /// ```
  String trackCount(int count) =>
      """${_plural(count, one: '1 Titel', many: '${count} Titel')}""";
}

class RadioMessagesDe extends RadioMessages {
  final MessagesDe _parent;
  const RadioMessagesDe(this._parent) : super(_parent);

  /// ```dart
  /// "Favoriten"
  /// ```
  String get favorites => """Favoriten""";

  /// ```dart
  /// "Deine Sender"
  /// ```
  String get stations => """Deine Sender""";

  /// ```dart
  /// "Noch keine Sender"
  /// ```
  String get emptyTitle => """Noch keine Sender""";

  /// ```dart
  /// "Finde Radiosender aus aller Welt und behalte die, die dir gefallen, hier."
  /// ```
  String get emptyBody =>
      """Finde Radiosender aus aller Welt und behalte die, die dir gefallen, hier.""";

  /// ```dart
  /// "Deine Radiosender konnten nicht geladen werden"
  /// ```
  String get loadFailed => """Deine Radiosender konnten nicht geladen werden""";

  /// ```dart
  /// "Sender suchen"
  /// ```
  String get search => """Sender suchen""";

  /// ```dart
  /// "Die Suche nach Sendern ist fehlgeschlagen"
  /// ```
  String get searchFailed => """Die Suche nach Sendern ist fehlgeschlagen""";

  /// ```dart
  /// "Keine passenden Sender"
  /// ```
  String get noResults => """Keine passenden Sender""";

  /// ```dart
  /// "Gespeichert"
  /// ```
  String get saved => """Gespeichert""";

  /// ```dart
  /// "Speichern"
  /// ```
  String get save => """Speichern""";

  /// ```dart
  /// "Sender speichern"
  /// ```
  String get saveStation => """Sender speichern""";

  /// ```dart
  /// "Läuft gerade"
  /// ```
  String get nowPlaying => """Läuft gerade""";

  /// ```dart
  /// "Genres"
  /// ```
  String get genres => """Genres""";

  /// ```dart
  /// "Beliebt in deiner Nähe"
  /// ```
  String get popularNearby => """Beliebt in deiner Nähe""";

  /// ```dart
  /// "Beliebte Sender"
  /// ```
  String get popularWorldwide => """Beliebte Sender""";

  /// ```dart
  /// "Beliebte Sender konnten nicht geladen werden"
  /// ```
  String get popularFailed =>
      """Beliebte Sender konnten nicht geladen werden""";

  /// ```dart
  /// "Sender"
  /// ```
  String get results => """Sender""";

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
  /// "Klassik"
  /// ```
  String get genreClassical => """Klassik""";

  /// ```dart
  /// "Nachrichten"
  /// ```
  String get genreNews => """Nachrichten""";

  /// ```dart
  /// "Talk"
  /// ```
  String get genreTalk => """Talk""";

  /// ```dart
  /// "Elektronisch"
  /// ```
  String get genreElectronic => """Elektronisch""";

  /// ```dart
  /// "Hip-Hop"
  /// ```
  String get genreHipHop => """Hip-Hop""";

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
  /// "${name} hinzugefügt"
  /// ```
  String added(String name) => """${name} hinzugefügt""";

  /// ```dart
  /// "${name} konnte nicht hinzugefügt werden"
  /// ```
  String addFailed(String name) =>
      """${name} konnte nicht hinzugefügt werden""";

  /// ```dart
  /// "Sender entfernen"
  /// ```
  String get remove => """Sender entfernen""";

  /// ```dart
  /// "${name} entfernt"
  /// ```
  String removed(String name) => """${name} entfernt""";

  /// ```dart
  /// "${name} konnte nicht entfernt werden"
  /// ```
  String removeFailed(String name) =>
      """${name} konnte nicht entfernt werden""";

  /// ```dart
  /// "Zu Favoriten hinzufügen"
  /// ```
  String get favorite => """Zu Favoriten hinzufügen""";

  /// ```dart
  /// "Aus Favoriten entfernen"
  /// ```
  String get unfavorite => """Aus Favoriten entfernen""";

  /// ```dart
  /// "Deine Favoriten konnten nicht geändert werden"
  /// ```
  String get favoriteFailed =>
      """Deine Favoriten konnten nicht geändert werden""";

  /// ```dart
  /// "Sender ohne Namen"
  /// ```
  String get untitled => """Sender ohne Namen""";

  /// ```dart
  /// "Als Raster anzeigen"
  /// ```
  String get showAsGrid => """Als Raster anzeigen""";

  /// ```dart
  /// "Als Liste anzeigen"
  /// ```
  String get showAsList => """Als Liste anzeigen""";
}

class VideosMessagesDe extends VideosMessages {
  final MessagesDe _parent;
  const VideosMessagesDe(this._parent) : super(_parent);

  /// ```dart
  /// "Weiterschauen"
  /// ```
  String get continueWatching => """Weiterschauen""";

  /// ```dart
  /// "Serien"
  /// ```
  String get shows => """Serien""";

  /// ```dart
  /// "Weitere Videos"
  /// ```
  String get otherVideos => """Weitere Videos""";

  /// ```dart
  /// "Noch keine Videos"
  /// ```
  String get emptyTitle => """Noch keine Videos""";

  /// ```dart
  /// "Videos in deinen Nextcloud-Dateien erscheinen hier, sobald Jukebox sie findet."
  /// ```
  String get emptyBody =>
      """Videos in deinen Nextcloud-Dateien erscheinen hier, sobald Jukebox sie findet.""";

  /// ```dart
  /// "Deine Videos konnten nicht geladen werden"
  /// ```
  String get loadFailed => """Deine Videos konnten nicht geladen werden""";

  /// ```dart
  /// "Diese Serie konnte nicht geladen werden"
  /// ```
  String get seriesLoadFailed => """Diese Serie konnte nicht geladen werden""";

  /// ```dart
  /// "Dieses Video konnte nicht abgespielt werden"
  /// ```
  String get playFailed => """Dieses Video konnte nicht abgespielt werden""";

  /// ```dart
  /// "${_plural(count, one: '1 Staffel', many: '${count} Staffeln')}"
  /// ```
  String seasonCount(int count) =>
      """${_plural(count, one: '1 Staffel', many: '${count} Staffeln')}""";

  /// ```dart
  /// "${_plural(count, one: '1 Folge', many: '${count} Folgen')}"
  /// ```
  String episodeCount(int count) =>
      """${_plural(count, one: '1 Folge', many: '${count} Folgen')}""";

  /// ```dart
  /// "Staffel ${number}"
  /// ```
  String season(int number) => """Staffel ${number}""";

  /// ```dart
  /// "Specials"
  /// ```
  String get specials => """Specials""";

  /// ```dart
  /// "Staffel abspielen"
  /// ```
  String get playSeason => """Staffel abspielen""";

  /// ```dart
  /// "Alle abspielen"
  /// ```
  String get playAll => """Alle abspielen""";

  /// ```dart
  /// "Folge ${number} · ${title}"
  /// ```
  String episodeTitle(int number, String title) =>
      """Folge ${number} · ${title}""";

  /// ```dart
  /// "Folge ${number}"
  /// ```
  String episodeNumber(int number) => """Folge ${number}""";

  /// ```dart
  /// "S${season} F${episode}"
  /// ```
  String seasonEpisode(int season, int episode) => """S${season} F${episode}""";

  /// ```dart
  /// "F${episode}"
  /// ```
  String episodeShort(int episode) => """F${episode}""";

  /// ```dart
  /// "S${season}"
  /// ```
  String seasonShort(int season) => """S${season}""";

  /// ```dart
  /// "Gesehen"
  /// ```
  String get watched => """Gesehen""";

  /// ```dart
  /// "Vollbild"
  /// ```
  String get fullscreen => """Vollbild""";

  /// ```dart
  /// "Vollbild beenden"
  /// ```
  String get exitFullscreen => """Vollbild beenden""";

  /// ```dart
  /// "Untertitel"
  /// ```
  String get subtitles => """Untertitel""";

  /// ```dart
  /// "Aus"
  /// ```
  String get subtitlesOff => """Aus""";

  /// ```dart
  /// "Videos"
  /// ```
  String get tabVideos => """Videos""";

  /// ```dart
  /// "YouTube"
  /// ```
  String get tabYouTube => """YouTube""";
}

class YoutubeMessagesDe extends YoutubeMessages {
  final MessagesDe _parent;
  const YoutubeMessagesDe(this._parent) : super(_parent);

  /// ```dart
  /// "Alle Videos"
  /// ```
  String get allVideos => """Alle Videos""";

  /// ```dart
  /// "Noch keine YouTube-Videos"
  /// ```
  String get emptyTitle => """Noch keine YouTube-Videos""";

  /// ```dart
  /// "Füge einen Link zu einem YouTube-Video ein, um es hinzuzufügen, oder zu einem Kanal, um ihm zu folgen und seine neuen Videos zu bekommen. Sie laufen hier, im eigenen Player von YouTube."
  /// ```
  String get emptyBody =>
      """Füge einen Link zu einem YouTube-Video ein, um es hinzuzufügen, oder zu einem Kanal, um ihm zu folgen und seine neuen Videos zu bekommen. Sie laufen hier, im eigenen Player von YouTube.""";

  /// ```dart
  /// "Deine YouTube-Videos konnten nicht geladen werden"
  /// ```
  String get loadFailed =>
      """Deine YouTube-Videos konnten nicht geladen werden""";

  /// ```dart
  /// "Neu"
  /// ```
  String get newBadge => """Neu""";

  /// ```dart
  /// "Kanäle"
  /// ```
  String get channels => """Kanäle""";

  /// ```dart
  /// "Noch keine Kanäle"
  /// ```
  String get noChannelsTitle => """Noch keine Kanäle""";

  /// ```dart
  /// "Füge den Link eines Kanals hinzu, um ihm zu folgen und seine neuen Videos zu bekommen."
  /// ```
  String get noChannelsBody =>
      """Füge den Link eines Kanals hinzu, um ihm zu folgen und seine neuen Videos zu bekommen.""";

  /// ```dart
  /// "Video oder Kanal hinzufügen"
  /// ```
  String get add => """Video oder Kanal hinzufügen""";

  /// ```dart
  /// "Link zu YouTube-Video oder -Kanal"
  /// ```
  String get linkLabel => """Link zu YouTube-Video oder -Kanal""";

  /// ```dart
  /// "https://www.youtube.com/…"
  /// ```
  String get linkHint => """https://www.youtube.com/…""";

  /// ```dart
  /// "Video hinzufügen"
  /// ```
  String get addVideo => """Video hinzufügen""";

  /// ```dart
  /// "Kanal folgen"
  /// ```
  String get followChannel => """Kanal folgen""";

  /// ```dart
  /// "„${title}“ hinzugefügt"
  /// ```
  String added(String title) => """„${title}“ hinzugefügt""";

  /// ```dart
  /// "Du folgst ${channel}"
  /// ```
  String followingChannel(String channel) => """Du folgst ${channel}""";

  /// ```dart
  /// "Das Video konnte nicht hinzugefügt werden"
  /// ```
  String get addFailed => """Das Video konnte nicht hinzugefügt werden""";

  /// ```dart
  /// "Dem Kanal konnte nicht gefolgt werden"
  /// ```
  String get followFailed => """Dem Kanal konnte nicht gefolgt werden""";

  /// ```dart
  /// "Das ist kein Link zu einem YouTube-Video oder -Kanal"
  /// ```
  String get notYouTube =>
      """Das ist kein Link zu einem YouTube-Video oder -Kanal""";

  /// ```dart
  /// "Kanäle auf neue Videos prüfen"
  /// ```
  String get checkChannels => """Kanäle auf neue Videos prüfen""";

  /// ```dart
  /// "${_plural(count, one: '1 neues Video', many: '${count} neue Videos')}"
  /// ```
  String newVideos(int count) =>
      """${_plural(count, one: '1 neues Video', many: '${count} neue Videos')}""";

  /// ```dart
  /// "Keine neuen Videos"
  /// ```
  String get noNewVideos => """Keine neuen Videos""";

  /// ```dart
  /// "Die Kanäle konnten nicht geprüft werden"
  /// ```
  String get checkFailed => """Die Kanäle konnten nicht geprüft werden""";

  /// ```dart
  /// "Über neue Videos benachrichtigen"
  /// ```
  String get notify => """Über neue Videos benachrichtigen""";

  /// ```dart
  /// "Die Benachrichtigungen für diesen Kanal konnten nicht geändert werden"
  /// ```
  String get notifyFailed =>
      """Die Benachrichtigungen für diesen Kanal konnten nicht geändert werden""";

  /// ```dart
  /// "Nicht mehr folgen"
  /// ```
  String get unfollow => """Nicht mehr folgen""";

  /// ```dart
  /// "${channel} nicht mehr folgen?"
  /// ```
  String unfollowTitle(String channel) => """${channel} nicht mehr folgen?""";

  /// ```dart
  /// "Seine Videos verschwinden auch, außer denen in einer Playlist."
  /// ```
  String get unfollowBody =>
      """Seine Videos verschwinden auch, außer denen in einer Playlist.""";

  /// ```dart
  /// "Dem Kanal konnte nicht entfolgt werden"
  /// ```
  String get unfollowFailed => """Dem Kanal konnte nicht entfolgt werden""";

  /// ```dart
  /// "Auf YouTube öffnen"
  /// ```
  String get openOnYouTube => """Auf YouTube öffnen""";

  /// ```dart
  /// "Entfernen"
  /// ```
  String get remove => """Entfernen""";

  /// ```dart
  /// "Das Video konnte nicht entfernt werden"
  /// ```
  String get removeFailed => """Das Video konnte nicht entfernt werden""";

  /// ```dart
  /// "Dieser Kanal konnte nicht gelesen werden: ${error}"
  /// ```
  String channelProblem(String error) =>
      """Dieser Kanal konnte nicht gelesen werden: ${error}""";

  /// ```dart
  /// "YouTube-Videos können nicht heruntergeladen werden"
  /// ```
  String get notDownloadable =>
      """YouTube-Videos können nicht heruntergeladen werden""";

  /// ```dart
  /// "YouTube-Videos öffnen sich auf diesem Computer in deinem Browser"
  /// ```
  String get opensInBrowser =>
      """YouTube-Videos öffnen sich auf diesem Computer in deinem Browser""";

  /// ```dart
  /// "YouTube in Jukebox"
  /// ```
  String get about => """YouTube in Jukebox""";

  /// ```dart
  /// "Videos laufen im eigenen Player von YouTube, mit den Bedienelementen von YouTube. Sie pausieren, wenn du die App verlässt, und lassen sich weder herunterladen noch streamen."
  /// ```
  String get aboutPlayer =>
      """Videos laufen im eigenen Player von YouTube, mit den Bedienelementen von YouTube. Sie pausieren, wenn du die App verlässt, und lassen sich weder herunterladen noch streamen.""";

  /// ```dart
  /// "Wenn du die App verlässt, läuft ein Video im Bild-im-Bild-Modus weiter."
  /// ```
  String get aboutPip =>
      """Wenn du die App verlässt, läuft ein Video im Bild-im-Bild-Modus weiter.""";

  /// ```dart
  /// "Auf iPhone und iPad gibt es für YouTube-Videos kein Bild-im-Bild."
  /// ```
  String get aboutNoPip =>
      """Auf iPhone und iPad gibt es für YouTube-Videos kein Bild-im-Bild.""";

  /// ```dart
  /// "Auf diesem Computer öffnen sich YouTube-Videos in deinem Browser."
  /// ```
  String get aboutBrowser =>
      """Auf diesem Computer öffnen sich YouTube-Videos in deinem Browser.""";

  /// ```dart
  /// "Das ist kein gültiges YouTube-Video"
  /// ```
  String get errorInvalid => """Das ist kein gültiges YouTube-Video""";

  /// ```dart
  /// "Der Player von YouTube kann dieses Video hier nicht abspielen"
  /// ```
  String get errorPlayer =>
      """Der Player von YouTube kann dieses Video hier nicht abspielen""";

  /// ```dart
  /// "Dieses Video ist privat oder nicht mehr auf YouTube"
  /// ```
  String get errorGone =>
      """Dieses Video ist privat oder nicht mehr auf YouTube""";

  /// ```dart
  /// "Dieses Video kann nur auf YouTube abgespielt werden"
  /// ```
  String get errorEmbedding =>
      """Dieses Video kann nur auf YouTube abgespielt werden""";

  /// ```dart
  /// "YouTube konnte dieses Video nicht abspielen"
  /// ```
  String get errorOther => """YouTube konnte dieses Video nicht abspielen""";

  /// ```dart
  /// "Video schließen"
  /// ```
  String get closePlayer => """Video schließen""";
}

class PlaylistsMessagesDe extends PlaylistsMessages {
  final MessagesDe _parent;
  const PlaylistsMessagesDe(this._parent) : super(_parent);

  /// ```dart
  /// "Deine Playlists"
  /// ```
  String get yours => """Deine Playlists""";

  /// ```dart
  /// "Mit dir geteilt"
  /// ```
  String get sharedWithYou => """Mit dir geteilt""";

  /// ```dart
  /// "Noch keine Playlists"
  /// ```
  String get emptyTitle => """Noch keine Playlists""";

  /// ```dart
  /// "Erstelle hier eine oder nutze „Zur Playlist hinzufügen…“ bei einem Titel, einem Album, einer Folge oder einem Hörbuchkapitel."
  /// ```
  String get emptyBody =>
      """Erstelle hier eine oder nutze „Zur Playlist hinzufügen…“ bei einem Titel, einem Album, einer Folge oder einem Hörbuchkapitel.""";

  /// ```dart
  /// "Deine Playlists konnten nicht geladen werden"
  /// ```
  String get loadFailed => """Deine Playlists konnten nicht geladen werden""";

  /// ```dart
  /// "Diese Playlist konnte nicht geladen werden"
  /// ```
  String get playlistLoadFailed =>
      """Diese Playlist konnte nicht geladen werden""";

  /// ```dart
  /// "Neue Playlist"
  /// ```
  String get newPlaylist => """Neue Playlist""";

  /// ```dart
  /// "Name"
  /// ```
  String get name => """Name""";

  /// ```dart
  /// "Erstellen"
  /// ```
  String get create => """Erstellen""";

  /// ```dart
  /// "Umbenennen"
  /// ```
  String get rename => """Umbenennen""";

  /// ```dart
  /// "Playlist umbenennen"
  /// ```
  String get renameTitle => """Playlist umbenennen""";

  /// ```dart
  /// "Beschreibung bearbeiten"
  /// ```
  String get editDescription => """Beschreibung bearbeiten""";

  /// ```dart
  /// "Beschreibung"
  /// ```
  String get description => """Beschreibung""";

  /// ```dart
  /// "Speichern"
  /// ```
  String get save => """Speichern""";

  /// ```dart
  /// "Playlist löschen"
  /// ```
  String get delete => """Playlist löschen""";

  /// ```dart
  /// "„${name}“ löschen?"
  /// ```
  String deleteTitle(String name) => """„${name}“ löschen?""";

  /// ```dart
  /// "Ihr Inhalt bleibt in deiner Bibliothek."
  /// ```
  String get deleteBody => """Ihr Inhalt bleibt in deiner Bibliothek.""";

  /// ```dart
  /// "Löschen"
  /// ```
  String get deleteConfirm => """Löschen""";

  /// ```dart
  /// "„${name}“ gelöscht"
  /// ```
  String deleted(String name) => """„${name}“ gelöscht""";

  /// ```dart
  /// "„${name}“ erstellt"
  /// ```
  String created(String name) => """„${name}“ erstellt""";

  /// ```dart
  /// "Intelligente Playlist"
  /// ```
  String get smart => """Intelligente Playlist""";

  /// ```dart
  /// "Ihre Regeln bestimmen, was sie enthält. Regeln im Web bearbeiten."
  /// ```
  String get smartNote =>
      """Ihre Regeln bestimmen, was sie enthält. Regeln im Web bearbeiten.""";

  /// ```dart
  /// "Geteilt von ${owner}"
  /// ```
  String sharedBy(String owner) => """Geteilt von ${owner}""";

  /// ```dart
  /// "Nur die Person, der sie gehört, kann sie ändern."
  /// ```
  String get readOnly => """Nur die Person, der sie gehört, kann sie ändern.""";

  /// ```dart
  /// "${_plural(count, one: '1 Eintrag', many: '${count} Einträge')}"
  /// ```
  String itemCount(int count) =>
      """${_plural(count, one: '1 Eintrag', many: '${count} Einträge')}""";

  /// ```dart
  /// "Fortsetzen"
  /// ```
  String get continuePlaying => """Fortsetzen""";

  /// ```dart
  /// "Von vorn"
  /// ```
  String get fromStart => """Von vorn""";

  /// ```dart
  /// "Noch nichts hier"
  /// ```
  String get nothingHere => """Noch nichts hier""";

  /// ```dart
  /// "Nutze „Zur Playlist hinzufügen…“ bei einem Titel, einem Album, einer Folge oder einem Hörbuchkapitel."
  /// ```
  String get nothingHereBody =>
      """Nutze „Zur Playlist hinzufügen…“ bei einem Titel, einem Album, einer Folge oder einem Hörbuchkapitel.""";

  /// ```dart
  /// "Nichts in dieser Playlist lässt sich in der App abspielen"
  /// ```
  String get nothingPlayable =>
      """Nichts in dieser Playlist lässt sich in der App abspielen""";

  /// ```dart
  /// "Im Web abspielbar"
  /// ```
  String get playsOnWeb => """Im Web abspielbar""";

  /// ```dart
  /// "Nicht mehr verfügbar"
  /// ```
  String get unavailable => """Nicht mehr verfügbar""";

  /// ```dart
  /// "Titel"
  /// ```
  String get kindTrack => """Titel""";

  /// ```dart
  /// "Podcast-Folge"
  /// ```
  String get kindEpisode => """Podcast-Folge""";

  /// ```dart
  /// "Video"
  /// ```
  String get kindVideo => """Video""";

  /// ```dart
  /// "YouTube"
  /// ```
  String get kindYouTube => """YouTube""";

  /// ```dart
  /// "Radiosender"
  /// ```
  String get kindRadio => """Radiosender""";

  /// ```dart
  /// "Hörbuchkapitel"
  /// ```
  String get kindChapter => """Hörbuchkapitel""";

  /// ```dart
  /// "Zur Playlist hinzufügen…"
  /// ```
  String get addToPlaylist => """Zur Playlist hinzufügen…""";

  /// ```dart
  /// "Du hast keine Playlists, zu denen du hinzufügen kannst."
  /// ```
  String get noPlaylists =>
      """Du hast keine Playlists, zu denen du hinzufügen kannst.""";

  /// ```dart
  /// "${_plural(count, one: '1 Eintrag zu „${name}“ hinzugefügt', many: '${count} Einträge zu „${name}“ hinzugefügt')}"
  /// ```
  String addedTo(int count, String name) =>
      """${_plural(count, one: '1 Eintrag zu „${name}“ hinzugefügt', many: '${count} Einträge zu „${name}“ hinzugefügt')}""";

  /// ```dart
  /// "Es konnte nichts hinzugefügt werden"
  /// ```
  String get nothingAdded => """Es konnte nichts hinzugefügt werden""";

  /// ```dart
  /// "Hinzufügen zur Playlist fehlgeschlagen"
  /// ```
  String get addFailed => """Hinzufügen zur Playlist fehlgeschlagen""";

  /// ```dart
  /// "Die Playlist konnte nicht erstellt werden"
  /// ```
  String get createFailed => """Die Playlist konnte nicht erstellt werden""";

  /// ```dart
  /// "Die Playlist konnte nicht gespeichert werden"
  /// ```
  String get saveFailed => """Die Playlist konnte nicht gespeichert werden""";

  /// ```dart
  /// "Die Playlist konnte nicht gelöscht werden"
  /// ```
  String get deleteFailed => """Die Playlist konnte nicht gelöscht werden""";

  /// ```dart
  /// "Aus Playlist entfernen"
  /// ```
  String get remove => """Aus Playlist entfernen""";

  /// ```dart
  /// "Aus der Playlist entfernt"
  /// ```
  String get removed => """Aus der Playlist entfernt""";

  /// ```dart
  /// "Entfernen fehlgeschlagen"
  /// ```
  String get removeFailed => """Entfernen fehlgeschlagen""";

  /// ```dart
  /// "Verschieben fehlgeschlagen"
  /// ```
  String get moveFailed => """Verschieben fehlgeschlagen""";

  /// ```dart
  /// "Zum Umsortieren ziehen"
  /// ```
  String get dragToReorder => """Zum Umsortieren ziehen""";
}

class PlayerMessagesDe extends PlayerMessages {
  final MessagesDe _parent;
  const PlayerMessagesDe(this._parent) : super(_parent);

  /// ```dart
  /// "Wiedergabe"
  /// ```
  String get notificationChannel => """Wiedergabe""";

  /// ```dart
  /// "Aktuelle Wiedergabe"
  /// ```
  String get nowPlaying => """Aktuelle Wiedergabe""";

  /// ```dart
  /// "Player"
  /// ```
  String get miniPlayer => """Player""";

  /// ```dart
  /// "Wird abgespielt"
  /// ```
  String get playing => """Wird abgespielt""";

  /// ```dart
  /// "Pausiert"
  /// ```
  String get paused => """Pausiert""";

  /// ```dart
  /// "Abspielen"
  /// ```
  String get play => """Abspielen""";

  /// ```dart
  /// "Pause"
  /// ```
  String get pause => """Pause""";

  /// ```dart
  /// "Fortsetzen"
  /// ```
  String get resume => """Fortsetzen""";

  /// ```dart
  /// "Als Nächstes abspielen"
  /// ```
  String get playNext => """Als Nächstes abspielen""";

  /// ```dart
  /// "Zur Warteschlange hinzufügen"
  /// ```
  String get addToQueue => """Zur Warteschlange hinzufügen""";

  /// ```dart
  /// "Wird als Nächstes abgespielt"
  /// ```
  String get playingNext => """Wird als Nächstes abgespielt""";

  /// ```dart
  /// "Zur Warteschlange hinzugefügt"
  /// ```
  String get addedToQueue => """Zur Warteschlange hinzugefügt""";

  /// ```dart
  /// "Schon in der Warteschlange"
  /// ```
  String get alreadyQueued => """Schon in der Warteschlange""";

  /// ```dart
  /// "Details"
  /// ```
  String get details => """Details""";

  /// ```dart
  /// "Weitere Aktionen"
  /// ```
  String get moreActions => """Weitere Aktionen""";

  /// ```dart
  /// "Zurück"
  /// ```
  String get previous => """Zurück""";

  /// ```dart
  /// "Weiter"
  /// ```
  String get next => """Weiter""";

  /// ```dart
  /// "Lautstärke"
  /// ```
  String get volume => """Lautstärke""";

  /// ```dart
  /// "Stummschalten"
  /// ```
  String get mute => """Stummschalten""";

  /// ```dart
  /// "Ton an"
  /// ```
  String get unmute => """Ton an""";

  /// ```dart
  /// "${seconds} Sekunden zurück"
  /// ```
  String skipBack(int seconds) => """${seconds} Sekunden zurück""";

  /// ```dart
  /// "${seconds} Sekunden vor"
  /// ```
  String skipForward(int seconds) => """${seconds} Sekunden vor""";

  /// ```dart
  /// "Wiedergabegeschwindigkeit"
  /// ```
  String get speed => """Wiedergabegeschwindigkeit""";

  /// ```dart
  /// "Schlaftimer"
  /// ```
  String get sleepTimer => """Schlaftimer""";

  /// ```dart
  /// "${_plural(minutes, one: '1 Minute', many: '${minutes} Minuten')}"
  /// ```
  String sleepMinutes(int minutes) =>
      """${_plural(minutes, one: '1 Minute', many: '${minutes} Minuten')}""";

  /// ```dart
  /// "Ende der Folge"
  /// ```
  String get sleepEndOfEpisode => """Ende der Folge""";

  /// ```dart
  /// "Ende des Kapitels"
  /// ```
  String get sleepEndOfChapter => """Ende des Kapitels""";

  /// ```dart
  /// "Ende"
  /// ```
  String get sleepEndOfEpisodeShort => """Ende""";

  /// ```dart
  /// "Ausschalten"
  /// ```
  String get sleepOff => """Ausschalten""";

  /// ```dart
  /// "Warteschlange"
  /// ```
  String get queue => """Warteschlange""";

  /// ```dart
  /// "Info"
  /// ```
  String get info => """Info""";

  /// ```dart
  /// "Die Warteschlange ist leer."
  /// ```
  String get queueEmpty => """Die Warteschlange ist leer.""";

  /// ```dart
  /// "Verschieben"
  /// ```
  String get reorder => """Verschieben""";

  /// ```dart
  /// "Aus der Warteschlange entfernen"
  /// ```
  String get removeFromQueue => """Aus der Warteschlange entfernen""";

  /// ```dart
  /// "Schließen"
  /// ```
  String get close => """Schließen""";

  /// ```dart
  /// "Größe des Bereichs ändern"
  /// ```
  String get resizePanel => """Größe des Bereichs ändern""";

  /// ```dart
  /// "Diese Folge konnte nicht abgespielt werden"
  /// ```
  String get playFailed => """Diese Folge konnte nicht abgespielt werden""";

  /// ```dart
  /// "Zufallswiedergabe"
  /// ```
  String get shuffle => """Zufallswiedergabe""";

  /// ```dart
  /// "Zufallswiedergabe ist an"
  /// ```
  String get shuffleOn => """Zufallswiedergabe ist an""";

  /// ```dart
  /// "Wiederholen"
  /// ```
  String get repeat => """Wiederholen""";

  /// ```dart
  /// "Wiederholen ist an"
  /// ```
  String get repeatOn => """Wiederholen ist an""";

  /// ```dart
  /// "Songtext"
  /// ```
  String get lyrics => """Songtext""";

  /// ```dart
  /// "Kein Songtext für diesen Song"
  /// ```
  String get lyricsNone => """Kein Songtext für diesen Song""";

  /// ```dart
  /// "Songtexte brauchen deinen Server"
  /// ```
  String get lyricsOffline => """Songtexte brauchen deinen Server""";

  /// ```dart
  /// "Mitlesen"
  /// ```
  String get lyricsFollow => """Mitlesen""";

  /// ```dart
  /// "Live"
  /// ```
  String get live => """Live""";

  /// ```dart
  /// "Die Verbindung zum Sender ist abgebrochen"
  /// ```
  String get liveFailed => """Die Verbindung zum Sender ist abgebrochen""";

  /// ```dart
  /// "${name} ist nicht mehr verfügbar"
  /// ```
  String liveGone(String name) => """${name} ist nicht mehr verfügbar""";
}

class CastMessagesDe extends CastMessages {
  final MessagesDe _parent;
  const CastMessagesDe(this._parent) : super(_parent);

  /// ```dart
  /// "Streamen"
  /// ```
  String get cast => """Streamen""";

  /// ```dart
  /// "Auf ein Gerät streamen"
  /// ```
  String get pickerTitle => """Auf ein Gerät streamen""";

  /// ```dart
  /// "Wird auf ${device} gestreamt"
  /// ```
  String castingTo(String device) => """Wird auf ${device} gestreamt""";

  /// ```dart
  /// "Verbinde mit ${device}"
  /// ```
  String connectingTo(String device) => """Verbinde mit ${device}""";

  /// ```dart
  /// "Auf ${device}"
  /// ```
  String onDevice(String device) => """Auf ${device}""";

  /// ```dart
  /// "Suche nach Geräten in deinem Netzwerk…"
  /// ```
  String get searching => """Suche nach Geräten in deinem Netzwerk…""";

  /// ```dart
  /// "Der Fernseher oder Lautsprecher holt den Ton selbst von deinem Server. Er muss im selben Netzwerk wie dieses Gerät sein, und ${host} muss aus diesem Netzwerk erreichbar sein."
  /// ```
  String requirements(String host) =>
      """Der Fernseher oder Lautsprecher holt den Ton selbst von deinem Server. Er muss im selben Netzwerk wie dieses Gerät sein, und ${host} muss aus diesem Netzwerk erreichbar sein.""";

  /// ```dart
  /// "Der Fernseher oder Lautsprecher holt den Ton selbst von deinem Server. Er muss im selben Netzwerk wie dieses Gerät sein, und dein Server muss aus diesem Netzwerk erreichbar sein."
  /// ```
  String get requirementsNoHost =>
      """Der Fernseher oder Lautsprecher holt den Ton selbst von deinem Server. Er muss im selben Netzwerk wie dieses Gerät sein, und dein Server muss aus diesem Netzwerk erreichbar sein.""";

  /// ```dart
  /// "Streamen beenden"
  /// ```
  String get stopCasting => """Streamen beenden""";

  /// ```dart
  /// "Streamen kann nicht gestartet werden"
  /// ```
  String get cantStart => """Streamen kann nicht gestartet werden""";

  /// ```dart
  /// "YouTube-Videos können nicht gestreamt werden"
  /// ```
  String get notForYouTube =>
      """YouTube-Videos können nicht gestreamt werden""";

  /// ```dart
  /// "Dein Jukebox-Server ist zu alt zum Streamen. Aktualisiere Jukebox auf deinem Server."
  /// ```
  String get errorServerTooOld =>
      """Dein Jukebox-Server ist zu alt zum Streamen. Aktualisiere Jukebox auf deinem Server.""";

  /// ```dart
  /// "Vom Server kam kein Link für den Fernseher. Prüfe deine Verbindung und versuche es erneut."
  /// ```
  String get errorLinkFailed =>
      """Vom Server kam kein Link für den Fernseher. Prüfe deine Verbindung und versuche es erneut.""";

  /// ```dart
  /// "Der Fernseher konnte die Folge nicht abspielen. Wahrscheinlich erreicht er ${host} aus seinem Netzwerk nicht."
  /// ```
  String errorReceiverFailed(String host) =>
      """Der Fernseher konnte die Folge nicht abspielen. Wahrscheinlich erreicht er ${host} aus seinem Netzwerk nicht.""";

  /// ```dart
  /// "Der Fernseher konnte die Folge nicht abspielen. Wahrscheinlich erreicht er deinen Server aus seinem Netzwerk nicht."
  /// ```
  String get errorReceiverFailedNoHost =>
      """Der Fernseher konnte die Folge nicht abspielen. Wahrscheinlich erreicht er deinen Server aus seinem Netzwerk nicht.""";

  /// ```dart
  /// "Verbindung mit ${device} fehlgeschlagen."
  /// ```
  String errorConnectFailed(String device) =>
      """Verbindung mit ${device} fehlgeschlagen.""";

  /// ```dart
  /// "Verbindung mit dem Gerät fehlgeschlagen."
  /// ```
  String get errorConnectFailedNoDevice =>
      """Verbindung mit dem Gerät fehlgeschlagen.""";

  /// ```dart
  /// "Die Verbindung zum Fernseher wurde getrennt. Die Folge ist auf diesem Gerät pausiert."
  /// ```
  String get errorSessionDropped =>
      """Die Verbindung zum Fernseher wurde getrennt. Die Folge ist auf diesem Gerät pausiert.""";
}

class DownloadsMessagesDe extends DownloadsMessages {
  final MessagesDe _parent;
  const DownloadsMessagesDe(this._parent) : super(_parent);

  /// ```dart
  /// "Downloads"
  /// ```
  String get title => """Downloads""";

  /// ```dart
  /// "Herunterladen"
  /// ```
  String get download => """Herunterladen""";

  /// ```dart
  /// "Download entfernen"
  /// ```
  String get removeDownload => """Download entfernen""";

  /// ```dart
  /// "Download abbrechen"
  /// ```
  String get cancelDownload => """Download abbrechen""";

  /// ```dart
  /// "Erneut herunterladen"
  /// ```
  String get retryDownload => """Erneut herunterladen""";

  /// ```dart
  /// "Heruntergeladen"
  /// ```
  String get onDevice => """Heruntergeladen""";

  /// ```dart
  /// "Wartet auf Download"
  /// ```
  String get queued => """Wartet auf Download""";

  /// ```dart
  /// "Wartet auf WLAN"
  /// ```
  String get waitingForWifi => """Wartet auf WLAN""";

  /// ```dart
  /// "Download fehlgeschlagen"
  /// ```
  String get failed => """Download fehlgeschlagen""";

  /// ```dart
  /// "${percent} %"
  /// ```
  String percent(int percent) => """${percent} %""";

  /// ```dart
  /// "Wird heruntergeladen"
  /// ```
  String get started => """Wird heruntergeladen""";

  /// ```dart
  /// "Download entfernt"
  /// ```
  String get removed => """Download entfernt""";

  /// ```dart
  /// "${size} auf diesem Gerät belegt"
  /// ```
  String storageUsed(String size) => """${size} auf diesem Gerät belegt""";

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
  /// "Keine Downloads"
  /// ```
  String get emptyTitle => """Keine Downloads""";

  /// ```dart
  /// "Lade Folgen und Hörbücher herunter, um sie ohne Verbindung zu hören."
  /// ```
  String get emptyBody =>
      """Lade Folgen und Hörbücher herunter, um sie ohne Verbindung zu hören.""";

  /// ```dart
  /// "Wird heruntergeladen"
  /// ```
  String get inProgress => """Wird heruntergeladen""";

  /// ```dart
  /// "Auf diesem Gerät"
  /// ```
  String get onThisDevice => """Auf diesem Gerät""";

  /// ```dart
  /// "Gehörte und beendete löschen"
  /// ```
  String get deletePlayed => """Gehörte und beendete löschen""";

  /// ```dart
  /// "Alle löschen"
  /// ```
  String get deleteAll => """Alle löschen""";

  /// ```dart
  /// "Löschen"
  /// ```
  String get delete => """Löschen""";

  /// ```dart
  /// "Diesen Download löschen?"
  /// ```
  String get deleteOneTitle => """Diesen Download löschen?""";

  /// ```dart
  /// "Die Folge bleibt auf deinem Server und du kannst sie erneut herunterladen."
  /// ```
  String get deleteOneBody =>
      """Die Folge bleibt auf deinem Server und du kannst sie erneut herunterladen.""";

  /// ```dart
  /// "Das Hörbuch bleibt auf deinem Server und du kannst es erneut herunterladen."
  /// ```
  String get deleteBookBody =>
      """Das Hörbuch bleibt auf deinem Server und du kannst es erneut herunterladen.""";

  /// ```dart
  /// "Gehörtes löschen?"
  /// ```
  String get deletePlayedTitle => """Gehörtes löschen?""";

  /// ```dart
  /// "${_plural(count, one: '1 gehörte Folge oder beendetes Hörbuch wird von diesem Gerät gelöscht.', many: '${count} gehörte Folgen und beendete Hörbücher werden von diesem Gerät gelöscht.')}"
  /// ```
  String deletePlayedBody(int count) =>
      """${_plural(count, one: '1 gehörte Folge oder beendetes Hörbuch wird von diesem Gerät gelöscht.', many: '${count} gehörte Folgen und beendete Hörbücher werden von diesem Gerät gelöscht.')}""";

  /// ```dart
  /// "Alle Downloads löschen?"
  /// ```
  String get deleteAllTitle => """Alle Downloads löschen?""";

  /// ```dart
  /// "Alle heruntergeladenen Folgen und Hörbücher werden von diesem Gerät gelöscht. Auf deinem Server bleiben sie erhalten."
  /// ```
  String get deleteAllBody =>
      """Alle heruntergeladenen Folgen und Hörbücher werden von diesem Gerät gelöscht. Auf deinem Server bleiben sie erhalten.""";

  /// ```dart
  /// "Nichts Gehörtes oder Beendetes zum Löschen"
  /// ```
  String get nothingPlayed => """Nichts Gehörtes oder Beendetes zum Löschen""";

  /// ```dart
  /// "Deine Downloads"
  /// ```
  String get offlineDownloads => """Deine Downloads""";

  /// ```dart
  /// "Über mobile Daten herunterladen"
  /// ```
  String get overMobileData => """Über mobile Daten herunterladen""";

  /// ```dart
  /// "Wenn aus, warten Downloads auf WLAN."
  /// ```
  String get overMobileDataBody => """Wenn aus, warten Downloads auf WLAN.""";

  /// ```dart
  /// "Wird zum Offline-Hören heruntergeladen"
  /// ```
  String get notificationRunning =>
      """Wird zum Offline-Hören heruntergeladen""";

  /// ```dart
  /// "${done} von ${total} Dateien"
  /// ```
  String filesDone(int done, int total) => """${done} von ${total} Dateien""";

  /// ```dart
  /// "${_plural(count, one: '1 Datei nicht heruntergeladen', many: '${count} Dateien nicht heruntergeladen')}"
  /// ```
  String filesFailed(int count) =>
      """${_plural(count, one: '1 Datei nicht heruntergeladen', many: '${count} Dateien nicht heruntergeladen')}""";

  /// ```dart
  /// "Datei ${number}"
  /// ```
  String fileNumber(int number) => """Datei ${number}""";
}

class OnboardingMessagesDe extends OnboardingMessages {
  final MessagesDe _parent;
  const OnboardingMessagesDe(this._parent) : super(_parent);

  /// ```dart
  /// "Weiter"
  /// ```
  String get next => """Weiter""";

  /// ```dart
  /// "Zurück"
  /// ```
  String get back => """Zurück""";

  /// ```dart
  /// "Überspringen"
  /// ```
  String get skip => """Überspringen""";

  /// ```dart
  /// "Schritt ${current} von ${total}"
  /// ```
  String stepLabel(int current, int total) =>
      """Schritt ${current} von ${total}""";

  /// ```dart
  /// "Was ist neu"
  /// ```
  String get welcomeUpdateTitle => """Was ist neu""";

  /// ```dart
  /// "* Erfordert Jukebox für Nextcloud v${version}+"
  /// ```
  String serverRequirementNote(String version) =>
      """* Erfordert Jukebox für Nextcloud v${version}+""";
  DevOnboardingMessagesDe get dev => DevOnboardingMessagesDe(this);
}

class DevOnboardingMessagesDe extends DevOnboardingMessages {
  final OnboardingMessagesDe _parent;
  const DevOnboardingMessagesDe(this._parent) : super(_parent);

  /// ```dart
  /// "Alle Funktionen erzwingen"
  /// ```
  String get forceAllFeatures => """Alle Funktionen erzwingen""";
}

class NotificationsIntroMessagesDe extends NotificationsIntroMessages {
  final MessagesDe _parent;
  const NotificationsIntroMessagesDe(this._parent) : super(_parent);

  /// ```dart
  /// "Bleib auf dem Laufenden"
  /// ```
  String get title => """Bleib auf dem Laufenden""";

  /// ```dart
  /// "Jukebox kann dich über Aktivitäten in deinem Nextcloud-Konto benachrichtigen. Benachrichtigungen werden direkt von deinem Nextcloud-Server abgerufen — nichts geht über Google oder Drittanbieter."
  /// ```
  String get body =>
      """Jukebox kann dich über Aktivitäten in deinem Nextcloud-Konto benachrichtigen. Benachrichtigungen werden direkt von deinem Nextcloud-Server abgerufen — nichts geht über Google oder Drittanbieter.""";

  /// ```dart
  /// "Benachrichtigungen über Aktivitäten"
  /// ```
  String get bullet1 => """Benachrichtigungen über Aktivitäten""";

  /// ```dart
  /// "Direkt von deinem Server abgerufen"
  /// ```
  String get bullet2 => """Direkt von deinem Server abgerufen""";

  /// ```dart
  /// "Funktioniert auch bei geschlossener App"
  /// ```
  String get bullet3 => """Funktioniert auch bei geschlossener App""";

  /// ```dart
  /// "Benachrichtigungen aktivieren"
  /// ```
  String get enableButton => """Benachrichtigungen aktivieren""";

  /// ```dart
  /// "Nicht jetzt"
  /// ```
  String get skipButton => """Nicht jetzt""";

  /// ```dart
  /// "Berechtigung verweigert"
  /// ```
  String get permissionDeniedTitle => """Berechtigung verweigert""";

  /// ```dart
  /// "Du kannst Benachrichtigungen später in den App-Einstellungen aktivieren. Wenn dein Gerät sie blockiert, musst du sie zuerst in den Systemeinstellungen erlauben."
  /// ```
  String get permissionDeniedBody =>
      """Du kannst Benachrichtigungen später in den App-Einstellungen aktivieren. Wenn dein Gerät sie blockiert, musst du sie zuerst in den Systemeinstellungen erlauben.""";

  /// ```dart
  /// "OK"
  /// ```
  String get ok => """OK""";
}

class AboutMessagesDe extends AboutMessages {
  final MessagesDe _parent;
  const AboutMessagesDe(this._parent) : super(_parent);

  /// ```dart
  /// "Über"
  /// ```
  String get title => """Über""";

  /// ```dart
  /// "Entwickler"
  /// ```
  String get developer => """Entwickler""";

  /// ```dart
  /// "Was ist neu"
  /// ```
  String get whatsNew => """Was ist neu""";

  /// ```dart
  /// "Quellcode"
  /// ```
  String get repository => """Quellcode""";

  /// ```dart
  /// "Nextcloud-App"
  /// ```
  String get nextcloudApp => """Nextcloud-App""";

  /// ```dart
  /// "Datenschutzerklärung"
  /// ```
  String get privacyPolicy => """Datenschutzerklärung""";

  /// ```dart
  /// "Feedback & Probleme"
  /// ```
  String get feedback => """Feedback & Probleme""";

  /// ```dart
  /// "Nextcloud-Server"
  /// ```
  String get serverVersion => """Nextcloud-Server""";

  /// ```dart
  /// "Jukebox auf Server"
  /// ```
  String get jukeboxServerVersion => """Jukebox auf Server""";

  /// ```dart
  /// "Unbekannt"
  /// ```
  String get versionUnknown => """Unbekannt""";

  /// ```dart
  /// "Spendier mir einen Kaffee"
  /// ```
  String get buyMeACoffee => """Spendier mir einen Kaffee""";
}

class SettingsMessagesDe extends SettingsMessages {
  final MessagesDe _parent;
  const SettingsMessagesDe(this._parent) : super(_parent);

  /// ```dart
  /// "App-Einstellungen"
  /// ```
  String get title => """App-Einstellungen""";

  /// ```dart
  /// "Einstellungen durchsuchen"
  /// ```
  String get searchHint => """Einstellungen durchsuchen""";

  /// ```dart
  /// "Keine Einstellung passt zu deiner Suche."
  /// ```
  String get searchEmpty => """Keine Einstellung passt zu deiner Suche.""";

  /// ```dart
  /// "Allgemein"
  /// ```
  String get generalSection => """Allgemein""";

  /// ```dart
  /// "Sprache, Design und Farben"
  /// ```
  String get generalSectionBody => """Sprache, Design und Farben""";

  /// ```dart
  /// "Sprache"
  /// ```
  String get language => """Sprache""";

  /// ```dart
  /// "Systemstandard"
  /// ```
  String get systemLanguage => """Systemstandard""";

  /// ```dart
  /// "Design"
  /// ```
  String get theme => """Design""";
  ThemeNamesSettingsMessagesDe get themeNames =>
      ThemeNamesSettingsMessagesDe(this);

  /// ```dart
  /// "Nextcloud-Designfarbe verwenden"
  /// ```
  String get useServerThemeColor => """Nextcloud-Designfarbe verwenden""";

  /// ```dart
  /// "Färbt die App mit der Designfarbe deines Nextcloud-Benutzers. Ausschalten, um die eigenen Farben der App zu verwenden."
  /// ```
  String get useServerThemeColorBody =>
      """Färbt die App mit der Designfarbe deines Nextcloud-Benutzers. Ausschalten, um die eigenen Farben der App zu verwenden.""";

  /// ```dart
  /// "Navigation"
  /// ```
  String get navigation => """Navigation""";

  /// ```dart
  /// "Welche Bereiche angezeigt werden, und in welcher Reihenfolge"
  /// ```
  String get navigationBody =>
      """Welche Bereiche angezeigt werden, und in welcher Reihenfolge""";

  /// ```dart
  /// "Zum Umsortieren ziehen. Der erste Bereich öffnet sich beim Start der App."
  /// ```
  String get navigationHint =>
      """Zum Umsortieren ziehen. Der erste Bereich öffnet sich beim Start der App.""";

  /// ```dart
  /// "Mindestens ein Bereich bleibt sichtbar"
  /// ```
  String get navigationLastSection =>
      """Mindestens ein Bereich bleibt sichtbar""";

  /// ```dart
  /// "Benachrichtigungen"
  /// ```
  String get notificationsSection => """Benachrichtigungen""";

  /// ```dart
  /// "Hinweise und wie oft nach Aktivität gesucht wird"
  /// ```
  String get notificationsSectionBody =>
      """Hinweise und wie oft nach Aktivität gesucht wird""";

  /// ```dart
  /// "Benachrichtigungen aktivieren"
  /// ```
  String get enableNotifications => """Benachrichtigungen aktivieren""";

  /// ```dart
  /// "Zeige Benachrichtigungen über Aktivitäten in deinem Nextcloud-Konto."
  /// ```
  String get enableNotificationsBody =>
      """Zeige Benachrichtigungen über Aktivitäten in deinem Nextcloud-Konto.""";

  /// ```dart
  /// "Auf neue Aktivität prüfen"
  /// ```
  String get pollInterval => """Auf neue Aktivität prüfen""";

  /// ```dart
  /// "Alle 15 Minuten"
  /// ```
  String get pollInterval15m => """Alle 15 Minuten""";

  /// ```dart
  /// "Alle 30 Minuten"
  /// ```
  String get pollInterval30m => """Alle 30 Minuten""";

  /// ```dart
  /// "Stündlich"
  /// ```
  String get pollInterval1h => """Stündlich""";

  /// ```dart
  /// "Alle 2 Stunden"
  /// ```
  String get pollInterval2h => """Alle 2 Stunden""";

  /// ```dart
  /// "Alle 6 Stunden"
  /// ```
  String get pollInterval6h => """Alle 6 Stunden""";

  /// ```dart
  /// "Benachrichtigungsberechtigung wurde verweigert. Aktiviere sie in den Systemeinstellungen."
  /// ```
  String get permissionDenied =>
      """Benachrichtigungsberechtigung wurde verweigert. Aktiviere sie in den Systemeinstellungen.""";

  /// ```dart
  /// "Zustellung"
  /// ```
  String get delivery => """Zustellung""";

  /// ```dart
  /// "Regelmäßige Abfrage"
  /// ```
  String get deliveryPolling => """Regelmäßige Abfrage""";

  /// ```dart
  /// "UnifiedPush"
  /// ```
  String get deliveryUnifiedPush => """UnifiedPush""";

  /// ```dart
  /// "Jukebox fragt deinen Server regelmäßig nach neuen Aktivitäten ab."
  /// ```
  String get deliveryPollingBody =>
      """Jukebox fragt deinen Server regelmäßig nach neuen Aktivitäten ab.""";

  /// ```dart
  /// "Verbindung über ${distributor} wird hergestellt…"
  /// ```
  String deliveryConnecting(String distributor) =>
      """Verbindung über ${distributor} wird hergestellt…""";

  /// ```dart
  /// "Benachrichtigungen kommen sofort über ${distributor} an."
  /// ```
  String deliveryActive(String distributor) =>
      """Benachrichtigungen kommen sofort über ${distributor} an.""";

  /// ```dart
  /// "Kein UnifiedPush-Distributor verfügbar. Jukebox fragt regelmäßig ab, bis einer eingerichtet ist."
  /// ```
  String get deliveryNoDistributor =>
      """Kein UnifiedPush-Distributor verfügbar. Jukebox fragt regelmäßig ab, bis einer eingerichtet ist.""";

  /// ```dart
  /// "Dein Server unterstützt kein Web Push. Jukebox fragt stattdessen regelmäßig ab."
  /// ```
  String get deliveryServerUnsupported =>
      """Dein Server unterstützt kein Web Push. Jukebox fragt stattdessen regelmäßig ab.""";

  /// ```dart
  /// "Push-Benachrichtigungen konnten nicht abonniert werden. Jukebox fragt stattdessen regelmäßig ab."
  /// ```
  String get deliveryFailed =>
      """Push-Benachrichtigungen konnten nicht abonniert werden. Jukebox fragt stattdessen regelmäßig ab.""";

  /// ```dart
  /// "Distributor installieren"
  /// ```
  String get noDistributorTitle => """Distributor installieren""";

  /// ```dart
  /// "UnifiedPush stellt Benachrichtigungen über eine separate Distributor-App zu, etwa ntfy, NextPush oder Sunup. Installiere eine davon und wähle dann erneut UnifiedPush."
  /// ```
  String get noDistributorBody =>
      """UnifiedPush stellt Benachrichtigungen über eine separate Distributor-App zu, etwa ntfy, NextPush oder Sunup. Installiere eine davon und wähle dann erneut UnifiedPush.""";

  /// ```dart
  /// "Distributor auswählen"
  /// ```
  String get chooseDistributor => """Distributor auswählen""";

  /// ```dart
  /// "Mehr erfahren"
  /// ```
  String get learnMore => """Mehr erfahren""";

  /// ```dart
  /// "Dein Server unterstützt kein Web Push. Dafür ist Nextcloud 34 oder neuer nötig, mit erlaubtem Web Push unter Verwaltungseinstellungen → Benachrichtigungen."
  /// ```
  String get serverNoWebPush =>
      """Dein Server unterstützt kein Web Push. Dafür ist Nextcloud 34 oder neuer nötig, mit erlaubtem Web Push unter Verwaltungseinstellungen → Benachrichtigungen.""";

  /// ```dart
  /// "Das dauert länger als üblich. Prüfe, ob ${distributor} läuft und mit seinem Server verbunden ist."
  /// ```
  String connectingSlow(String distributor) =>
      """Das dauert länger als üblich. Prüfe, ob ${distributor} läuft und mit seinem Server verbunden ist.""";

  /// ```dart
  /// "Sofortige Benachrichtigungen sind aktiv."
  /// ```
  String get deliveryEnabled => """Sofortige Benachrichtigungen sind aktiv.""";

  /// ```dart
  /// "UnifiedPush einrichten"
  /// ```
  String get pushSetup => """UnifiedPush einrichten""";

  /// ```dart
  /// "Was sofortige Benachrichtigungen brauchen"
  /// ```
  String get pushSetupSubtitle =>
      """Was sofortige Benachrichtigungen brauchen""";

  /// ```dart
  /// "Installiere eine UnifiedPush-Distributor-App, etwa ntfy, NextPush oder Sunup."
  /// ```
  String get pushSetupStep1 =>
      """Installiere eine UnifiedPush-Distributor-App, etwa ntfy, NextPush oder Sunup.""";

  /// ```dart
  /// "Dein Server braucht Nextcloud 34 oder neuer, mit Web Push, das eine Administratorin oder ein Administrator unter Verwaltungseinstellungen → Benachrichtigungen erlaubt hat."
  /// ```
  String get pushSetupStep2 =>
      """Dein Server braucht Nextcloud 34 oder neuer, mit Web Push, das eine Administratorin oder ein Administrator unter Verwaltungseinstellungen → Benachrichtigungen erlaubt hat.""";

  /// ```dart
  /// "Wähle unter Zustellung UnifiedPush und dann deinen Distributor."
  /// ```
  String get pushSetupStep3 =>
      """Wähle unter Zustellung UnifiedPush und dann deinen Distributor.""";

  /// ```dart
  /// "Bis dein Server das Abonnement bestätigt, prüft Jukebox weiterhin nach Zeitplan."
  /// ```
  String get pushSetupNote =>
      """Bis dein Server das Abonnement bestätigt, prüft Jukebox weiterhin nach Zeitplan.""";

  /// ```dart
  /// "Eine Wear OS Uhr koppeln und anmelden"
  /// ```
  String get watchSubtitle => """Eine Wear OS Uhr koppeln und anmelden""";
  DiagnosticsSettingsMessagesDe get diagnostics =>
      DiagnosticsSettingsMessagesDe(this);
}

class ThemeNamesSettingsMessagesDe extends ThemeNamesSettingsMessages {
  final SettingsMessagesDe _parent;
  const ThemeNamesSettingsMessagesDe(this._parent) : super(_parent);

  /// ```dart
  /// "Systemstandard"
  /// ```
  String get system => """Systemstandard""";

  /// ```dart
  /// "Hell"
  /// ```
  String get light => """Hell""";

  /// ```dart
  /// "Dunkel"
  /// ```
  String get dark => """Dunkel""";
}

class DiagnosticsSettingsMessagesDe extends DiagnosticsSettingsMessages {
  final SettingsMessagesDe _parent;
  const DiagnosticsSettingsMessagesDe(this._parent) : super(_parent);

  /// ```dart
  /// "Diagnoseprotokoll"
  /// ```
  String get title => """Diagnoseprotokoll""";

  /// ```dart
  /// "Ein anonymisiertes Protokoll für Fehlerberichte ansehen und teilen"
  /// ```
  String get subtitle =>
      """Ein anonymisiertes Protokoll für Fehlerberichte ansehen und teilen""";

  /// ```dart
  /// "Jukebox führt auf diesem Gerät ein kurzes Protokoll seiner Anfragen, Synchronisierungen und Fehler. Serveradressen, Benutzernamen, Passwörter und Tokens werden maskiert, und der Inhalt deiner Mediathek wird nie aufgezeichnet. Teile es, wenn du ein Problem meldest."
  /// ```
  String get body =>
      """Jukebox führt auf diesem Gerät ein kurzes Protokoll seiner Anfragen, Synchronisierungen und Fehler. Serveradressen, Benutzernamen, Passwörter und Tokens werden maskiert, und der Inhalt deiner Mediathek wird nie aufgezeichnet. Teile es, wenn du ein Problem meldest.""";

  /// ```dart
  /// "Dieses Gerät"
  /// ```
  String get thisDevice => """Dieses Gerät""";

  /// ```dart
  /// "Uhr"
  /// ```
  String get watch => """Uhr""";

  /// ```dart
  /// "Nur Probleme"
  /// ```
  String get problemsOnly => """Nur Probleme""";

  /// ```dart
  /// "Noch nichts protokolliert"
  /// ```
  String get empty => """Noch nichts protokolliert""";

  /// ```dart
  /// "Protokoll kopiert"
  /// ```
  String get copied => """Protokoll kopiert""";

  /// ```dart
  /// "Teilen"
  /// ```
  String get share => """Teilen""";

  /// ```dart
  /// "Protokoll konnte nicht geteilt werden"
  /// ```
  String get shareFailed => """Protokoll konnte nicht geteilt werden""";

  /// ```dart
  /// "Protokoll löschen?"
  /// ```
  String get clearTitle => """Protokoll löschen?""";

  /// ```dart
  /// "Dadurch wird alles gelöscht, was bisher auf diesem Gerät protokolliert wurde."
  /// ```
  String get clearBody =>
      """Dadurch wird alles gelöscht, was bisher auf diesem Gerät protokolliert wurde.""";

  /// ```dart
  /// "Uhr wird abgefragt…"
  /// ```
  String get watchLoading => """Uhr wird abgefragt…""";

  /// ```dart
  /// "Deine Uhr ist nicht erreichbar. Öffne Jukebox auf der Uhr und versuche es erneut."
  /// ```
  String get watchUnavailable =>
      """Deine Uhr ist nicht erreichbar. Öffne Jukebox auf der Uhr und versuche es erneut.""";
}

class NotificationsMessagesDe extends NotificationsMessages {
  final MessagesDe _parent;
  const NotificationsMessagesDe(this._parent) : super(_parent);

  /// ```dart
  /// "Benachrichtigungen"
  /// ```
  String get title => """Benachrichtigungen""";

  /// ```dart
  /// "Keine neuen Benachrichtigungen."
  /// ```
  String get empty => """Keine neuen Benachrichtigungen.""";

  /// ```dart
  /// "Benachrichtigungen konnten nicht geladen werden."
  /// ```
  String get failedToLoad =>
      """Benachrichtigungen konnten nicht geladen werden.""";

  /// ```dart
  /// "Alle verwerfen"
  /// ```
  String get dismissAll => """Alle verwerfen""";

  /// ```dart
  /// "gerade eben"
  /// ```
  String get justNow => """gerade eben""";

  /// ```dart
  /// "Benachrichtigung verworfen"
  /// ```
  String get dismissed => """Benachrichtigung verworfen""";

  /// ```dart
  /// "vor ${count} Min."
  /// ```
  String minutesAgo(int count) => """vor ${count} Min.""";

  /// ```dart
  /// "vor ${count} Std."
  /// ```
  String hoursAgo(int count) => """vor ${count} Std.""";

  /// ```dart
  /// "vor ${count} T."
  /// ```
  String daysAgo(int count) => """vor ${count} T.""";
}

class ShareMessagesDe extends ShareMessages {
  final MessagesDe _parent;
  const ShareMessagesDe(this._parent) : super(_parent);

  /// ```dart
  /// "An Jukebox senden"
  /// ```
  String get title => """An Jukebox senden""";

  /// ```dart
  /// "Abonnieren"
  /// ```
  String get subscribe => """Abonnieren""";

  /// ```dart
  /// "In Jukebox speichern"
  /// ```
  String get save => """In Jukebox speichern""";

  /// ```dart
  /// "Kanal folgen"
  /// ```
  String get follow => """Kanal folgen""";

  /// ```dart
  /// "Zur Playlist hinzufügen"
  /// ```
  String get addToPlaylist => """Zur Playlist hinzufügen""";

  /// ```dart
  /// "Podcast"
  /// ```
  String get kindPodcast => """Podcast""";

  /// ```dart
  /// "YouTube-Video"
  /// ```
  String get kindYouTubeVideo => """YouTube-Video""";

  /// ```dart
  /// "YouTube-Kanal"
  /// ```
  String get kindYouTubeChannel => """YouTube-Kanal""";

  /// ```dart
  /// "YouTube-Playlist"
  /// ```
  String get kindYouTubePlaylist => """YouTube-Playlist""";

  /// ```dart
  /// "Radiostream"
  /// ```
  String get kindRadio => """Radiostream""";

  /// ```dart
  /// "Jukebox kann mit diesem Link nichts anfangen"
  /// ```
  String get unsupported => """Jukebox kann mit diesem Link nichts anfangen""";

  /// ```dart
  /// "Teile einen Podcast-Feed, ein YouTube-Video, einen YouTube-Kanal oder einen Radiostream mit Jukebox."
  /// ```
  String get unsupportedHint =>
      """Teile einen Podcast-Feed, ein YouTube-Video, einen YouTube-Kanal oder einen Radiostream mit Jukebox.""";

  /// ```dart
  /// "Jukebox speichert YouTube-Videos und -Kanäle, keine Playlists. Teile ein Video aus dieser Playlist oder ihren Kanal."
  /// ```
  String get youtubePlaylistHint =>
      """Jukebox speichert YouTube-Videos und -Kanäle, keine Playlists. Teile ein Video aus dieser Playlist oder ihren Kanal.""";

  /// ```dart
  /// "Füge diesen Sender über die Radiosuche hinzu"
  /// ```
  String get radioTitle => """Füge diesen Sender über die Radiosuche hinzu""";

  /// ```dart
  /// "Jukebox fügt Radiosender aus seinem Senderverzeichnis hinzu. Suche diesen Sender unter Radio in Jukebox im Web."
  /// ```
  String get radioHint =>
      """Jukebox fügt Radiosender aus seinem Senderverzeichnis hinzu. Suche diesen Sender unter Radio in Jukebox im Web.""";

  /// ```dart
  /// "Abonniert"
  /// ```
  String get subscribed => """Abonniert""";

  /// ```dart
  /// "Du hast ihn bereits abonniert"
  /// ```
  String get alreadySubscribed => """Du hast ihn bereits abonniert""";

  /// ```dart
  /// "In Jukebox gespeichert"
  /// ```
  String get saved => """In Jukebox gespeichert""";

  /// ```dart
  /// "Du folgst diesem Kanal"
  /// ```
  String get following => """Du folgst diesem Kanal""";

  /// ```dart
  /// "Zu „${name}“ hinzugefügt"
  /// ```
  String addedTo(String name) => """Zu „${name}“ hinzugefügt""";

  /// ```dart
  /// "Du hast keine Playlists, zu denen du etwas hinzufügen kannst."
  /// ```
  String get noPlaylists =>
      """Du hast keine Playlists, zu denen du etwas hinzufügen kannst.""";

  /// ```dart
  /// "Dafür wird dein Server gebraucht. Prüfe deine Verbindung und versuche es erneut."
  /// ```
  String get needsServer =>
      """Dafür wird dein Server gebraucht. Prüfe deine Verbindung und versuche es erneut.""";

  /// ```dart
  /// "Etwas ist schiefgelaufen. Versuche es erneut."
  /// ```
  String get failed => """Etwas ist schiefgelaufen. Versuche es erneut.""";

  /// ```dart
  /// "Ansehen"
  /// ```
  String get watch => """Ansehen""";
}

class SearchMessagesDe extends SearchMessages {
  final MessagesDe _parent;
  const SearchMessagesDe(this._parent) : super(_parent);

  /// ```dart
  /// "Suche"
  /// ```
  String get title => """Suche""";

  /// ```dart
  /// "Deine Mediathek durchsuchen"
  /// ```
  String get hint => """Deine Mediathek durchsuchen""";

  /// ```dart
  /// "Musik"
  /// ```
  String get kindMusic => """Musik""";

  /// ```dart
  /// "Videos"
  /// ```
  String get kindVideos => """Videos""";

  /// ```dart
  /// "Podcasts"
  /// ```
  String get kindPodcasts => """Podcasts""";

  /// ```dart
  /// "Hörbücher"
  /// ```
  String get kindAudiobooks => """Hörbücher""";

  /// ```dart
  /// "Radio"
  /// ```
  String get kindRadio => """Radio""";

  /// ```dart
  /// "Titel"
  /// ```
  String get groupTracks => """Titel""";

  /// ```dart
  /// "Alben"
  /// ```
  String get groupAlbums => """Alben""";

  /// ```dart
  /// "Künstler"
  /// ```
  String get groupArtists => """Künstler""";

  /// ```dart
  /// "Podcasts"
  /// ```
  String get groupPodcasts => """Podcasts""";

  /// ```dart
  /// "Podcast-Folgen"
  /// ```
  String get groupEpisodes => """Podcast-Folgen""";

  /// ```dart
  /// "Hörbücher"
  /// ```
  String get groupAudiobooks => """Hörbücher""";

  /// ```dart
  /// "Videos"
  /// ```
  String get groupVideos => """Videos""";

  /// ```dart
  /// "Radiosender"
  /// ```
  String get groupStations => """Radiosender""";

  /// ```dart
  /// "Gib mindestens zwei Zeichen ein, um zu suchen."
  /// ```
  String get typeMore => """Gib mindestens zwei Zeichen ein, um zu suchen.""";

  /// ```dart
  /// "Nichts in deiner Mediathek passt zu „${query}“."
  /// ```
  String nothingFound(String query) =>
      """Nichts in deiner Mediathek passt zu „${query}“.""";

  /// ```dart
  /// "Deine Mediathek konnte nicht durchsucht werden"
  /// ```
  String get failed => """Deine Mediathek konnte nicht durchsucht werden""";

  /// ```dart
  /// "Letzte Suchen"
  /// ```
  String get recent => """Letzte Suchen""";

  /// ```dart
  /// "Letzte Suchen löschen"
  /// ```
  String get clearRecent => """Letzte Suchen löschen""";

  /// ```dart
  /// "Aus den letzten Suchen entfernen"
  /// ```
  String get forgetRecent => """Aus den letzten Suchen entfernen""";

  /// ```dart
  /// "Im Web öffnen"
  /// ```
  String get openOnWeb => """Im Web öffnen""";

  /// ```dart
  /// "Zum Album"
  /// ```
  String get goToAlbum => """Zum Album""";

  /// ```dart
  /// "Dieser Titel wurde nicht gefunden"
  /// ```
  String get trackFailed => """Dieser Titel wurde nicht gefunden""";
}

class SyncMessagesDe extends SyncMessages {
  final MessagesDe _parent;
  const SyncMessagesDe(this._parent) : super(_parent);

  /// ```dart
  /// "Offline"
  /// ```
  String get offline => """Offline""";

  /// ```dart
  /// "Änderungen werden synchronisiert…"
  /// ```
  String get syncing => """Änderungen werden synchronisiert…""";

  /// ```dart
  /// "Alle Änderungen gespeichert"
  /// ```
  String get synced => """Alle Änderungen gespeichert""";

  /// ```dart
  /// "${_plural(count, one: '1 Änderung wartet auf Synchronisierung', many: '${count} Änderungen warten auf Synchronisierung')}"
  /// ```
  String pendingChanges(int count) =>
      """${_plural(count, one: '1 Änderung wartet auf Synchronisierung', many: '${count} Änderungen warten auf Synchronisierung')}""";

  /// ```dart
  /// "Synchronisierung fehlgeschlagen"
  /// ```
  String get syncError => """Synchronisierung fehlgeschlagen""";

  /// ```dart
  /// "„${name}“ konnte nicht gespeichert werden: Der Server hat die Änderung abgelehnt (${status})."
  /// ```
  String refusedNamed(String name, int status) =>
      """„${name}“ konnte nicht gespeichert werden: Der Server hat die Änderung abgelehnt (${status}).""";

  /// ```dart
  /// "Eine Änderung konnte nicht gespeichert werden: Der Server hat sie abgelehnt (${status})."
  /// ```
  String refusedOne(int status) =>
      """Eine Änderung konnte nicht gespeichert werden: Der Server hat sie abgelehnt (${status}).""";

  /// ```dart
  /// "${count} Änderungen konnten nicht gespeichert werden: Der Server hat sie abgelehnt (${status})."
  /// ```
  String refusedMany(int count, int status) =>
      """${count} Änderungen konnten nicht gespeichert werden: Der Server hat sie abgelehnt (${status}).""";

  /// ```dart
  /// "„${name}“ konnte nicht gespeichert werden. Der Server meldet: ${reason}"
  /// ```
  String refusedNamedSaying(String name, String reason) =>
      """„${name}“ konnte nicht gespeichert werden. Der Server meldet: ${reason}""";

  /// ```dart
  /// "Eine Änderung konnte nicht gespeichert werden. Der Server meldet: ${reason}"
  /// ```
  String refusedOneSaying(String reason) =>
      """Eine Änderung konnte nicht gespeichert werden. Der Server meldet: ${reason}""";

  /// ```dart
  /// "${count} Änderungen konnten nicht gespeichert werden. Der Server meldet: ${reason}"
  /// ```
  String refusedManySaying(int count, String reason) =>
      """${count} Änderungen konnten nicht gespeichert werden. Der Server meldet: ${reason}""";

  /// ```dart
  /// "„${name}“ konnte nicht gespeichert werden: Der Server hat wiederholt Fehler gemeldet."
  /// ```
  String failedNamed(String name) =>
      """„${name}“ konnte nicht gespeichert werden: Der Server hat wiederholt Fehler gemeldet.""";

  /// ```dart
  /// "Eine Änderung konnte nicht gespeichert werden: Der Server hat wiederholt Fehler gemeldet."
  /// ```
  String get failedOne =>
      """Eine Änderung konnte nicht gespeichert werden: Der Server hat wiederholt Fehler gemeldet.""";

  /// ```dart
  /// "${count} Änderungen konnten nicht gespeichert werden: Der Server hat wiederholt Fehler gemeldet."
  /// ```
  String failedMany(int count) =>
      """${count} Änderungen konnten nicht gespeichert werden: Der Server hat wiederholt Fehler gemeldet.""";

  /// ```dart
  /// "Erneut versuchen"
  /// ```
  String get retry => """Erneut versuchen""";
}

class WearMessagesDe extends WearMessages {
  final MessagesDe _parent;
  const WearMessagesDe(this._parent) : super(_parent);

  /// ```dart
  /// "Angemeldet als ${name}"
  /// ```
  String signedInAs(String name) => """Angemeldet als ${name}""";

  /// ```dart
  /// "Melde dich auf deinem Telefon an"
  /// ```
  String get notSignedIn => """Melde dich auf deinem Telefon an""";

  /// ```dart
  /// "Konto"
  /// ```
  String get account => """Konto""";

  /// ```dart
  /// "Auf dem Telefon öffnen"
  /// ```
  String get openOnPhone => """Auf dem Telefon öffnen""";

  /// ```dart
  /// "Schau auf dein Telefon"
  /// ```
  String get openedOnPhone => """Schau auf dein Telefon""";

  /// ```dart
  /// "Telefon nicht erreichbar"
  /// ```
  String get openOnPhoneFailed => """Telefon nicht erreichbar""";

  /// ```dart
  /// "$count wartet"
  /// ```
  String queued(int count) => """$count wartet""";

  /// ```dart
  /// "Jukebox einrichten"
  /// ```
  String get setupTitle => """Jukebox einrichten""";

  /// ```dart
  /// "Melde dich vom Telefon aus an — hier musst du nichts tippen."
  /// ```
  String get setupBody =>
      """Melde dich vom Telefon aus an — hier musst du nichts tippen.""";

  /// ```dart
  /// "Keine Telefonverbindung"
  /// ```
  String get setupNoLink => """Keine Telefonverbindung""";

  /// ```dart
  /// "Diese Uhr erreicht kein Telefon. Jukebox braucht eins zum Anmelden."
  /// ```
  String get setupNoLinkBody =>
      """Diese Uhr erreicht kein Telefon. Jukebox braucht eins zum Anmelden.""";

  /// ```dart
  /// "Telefon verbinden"
  /// ```
  String get setupNoPhone => """Telefon verbinden""";

  /// ```dart
  /// "Nimm dein Telefon näher und lass diesen Bildschirm offen."
  /// ```
  String get setupNoPhoneBody =>
      """Nimm dein Telefon näher und lass diesen Bildschirm offen.""";

  /// ```dart
  /// "Melde dich zuerst auf dem Telefon an"
  /// ```
  String get setupPhoneSignedOut => """Melde dich zuerst auf dem Telefon an""";

  /// ```dart
  /// "Dein Telefon ist noch nicht bei Jukebox angemeldet."
  /// ```
  String get setupPhoneSignedOutBody =>
      """Dein Telefon ist noch nicht bei Jukebox angemeldet.""";

  /// ```dart
  /// "Deine Mediathek kommt"
  /// ```
  String get setupSyncing => """Deine Mediathek kommt""";

  /// ```dart
  /// "Fast fertig."
  /// ```
  String get setupSyncingBody => """Fast fertig.""";

  /// ```dart
  /// "$count noch nicht gesendet"
  /// ```
  String signOutPending(int count) => """$count noch nicht gesendet""";

  /// ```dart
  /// "Erst senden"
  /// ```
  String get signOutWait => """Erst senden""";

  /// ```dart
  /// "Wird gesendet …"
  /// ```
  String get signOutSending => """Wird gesendet …""";

  /// ```dart
  /// "Trotzdem abmelden"
  /// ```
  String get signOutAnyway => """Trotzdem abmelden""";

  /// ```dart
  /// "Abmelden?"
  /// ```
  String get signOutTitle => """Abmelden?""";

  /// ```dart
  /// "Diese Uhr meldet sich ab. Dein Telefon bleibt angemeldet."
  /// ```
  String get signOutBody =>
      """Diese Uhr meldet sich ab. Dein Telefon bleibt angemeldet.""";

  /// ```dart
  /// "Einstellungen"
  /// ```
  String get settings => """Einstellungen""";

  /// ```dart
  /// "Aktualisieren"
  /// ```
  String get refreshInterval => """Aktualisieren""";

  /// ```dart
  /// "Aus"
  /// ```
  String get refreshOff => """Aus""";

  /// ```dart
  /// "$count Sekunden"
  /// ```
  String refreshSeconds(int count) => """$count Sekunden""";

  /// ```dart
  /// "$count Minuten"
  /// ```
  String refreshMinutes(int count) => """$count Minuten""";

  /// ```dart
  /// "Alles gesichert"
  /// ```
  String get allSaved => """Alles gesichert""";

  /// ```dart
  /// "synchronisiert ${when}"
  /// ```
  String syncedAgo(String when) => """synchronisiert ${when}""";

  /// ```dart
  /// "gerade eben"
  /// ```
  String get agoJustNow => """gerade eben""";

  /// ```dart
  /// "vor $count Min."
  /// ```
  String agoMinutes(int count) => """vor $count Min.""";

  /// ```dart
  /// "vor $count Std."
  /// ```
  String agoHours(int count) => """vor $count Std.""";

  /// ```dart
  /// "vor $count T."
  /// ```
  String agoDays(int count) => """vor $count T.""";

  /// ```dart
  /// "Neu einrichten"
  /// ```
  String get setUpAgain => """Neu einrichten""";

  /// ```dart
  /// "Dein Telefon muss diese Uhr erneut anmelden."
  /// ```
  String get sessionExpiredShort =>
      """Dein Telefon muss diese Uhr erneut anmelden.""";

  /// ```dart
  /// "Braucht eine Verbindung"
  /// ```
  String get needsConnection => """Braucht eine Verbindung""";

  /// ```dart
  /// "Server braucht WLAN"
  /// ```
  String get needsWifi => """Server braucht WLAN""";

  /// ```dart
  /// "Krone"
  /// ```
  String get crown => """Krone""";

  /// ```dart
  /// "Liste scrollen"
  /// ```
  String get crownScrollsList => """Liste scrollen""";

  /// ```dart
  /// "Seiten wechseln"
  /// ```
  String get crownTurnsPages => """Seiten wechseln""";

  /// ```dart
  /// "Mit QR anmelden"
  /// ```
  String get qrSignIn => """Mit QR anmelden""";

  /// ```dart
  /// "Dein Server"
  /// ```
  String get qrServer => """Dein Server""";

  /// ```dart
  /// "Code zeigen"
  /// ```
  String get qrShowCode => """Code zeigen""";

  /// ```dart
  /// "Server nicht erreichbar"
  /// ```
  String get qrUnreachable => """Server nicht erreichbar""";

  /// ```dart
  /// "Der Code ist abgelaufen"
  /// ```
  String get qrExpired => """Der Code ist abgelaufen""";

  /// ```dart
  /// "Anmeldung konnte auf dieser Uhr nicht gespeichert werden"
  /// ```
  String get qrNotSaved =>
      """Anmeldung konnte auf dieser Uhr nicht gespeichert werden""";

  /// ```dart
  /// "Neu beginnen"
  /// ```
  String get qrStartOver => """Neu beginnen""";

  /// ```dart
  /// "${host} sendet ein Zertifikat, das diese Uhr nicht prüfen kann. Vertraue ihm nur, wenn der Fingerabdruck der erwartete ist."
  /// ```
  String certUntrustedBody(String host) =>
      """${host} sendet ein Zertifikat, das diese Uhr nicht prüfen kann. Vertraue ihm nur, wenn der Fingerabdruck der erwartete ist.""";

  /// ```dart
  /// "Server nicht geprüft"
  /// ```
  String get certUntrustedShort => """Server nicht geprüft""";

  /// ```dart
  /// "Serveradresse geändert"
  /// ```
  String get serverMovedShort => """Serveradresse geändert""";

  /// ```dart
  /// "Zertifikat vertrauen"
  /// ```
  String get trustCertificate => """Zertifikat vertrauen""";

  /// ```dart
  /// "Vertrauen"
  /// ```
  String get certTrust => """Vertrauen""";

  /// ```dart
  /// "Zertifikat des Servers nicht lesbar"
  /// ```
  String get certUnreadable => """Zertifikat des Servers nicht lesbar""";

  /// ```dart
  /// "Mitteilungen"
  /// ```
  String get notifications => """Mitteilungen""";

  /// ```dart
  /// "Erlaubt"
  /// ```
  String get notificationsAllowed => """Erlaubt""";

  /// ```dart
  /// "Blockiert"
  /// ```
  String get notificationsBlocked => """Blockiert""";

  /// ```dart
  /// "Wie auf dem Handy"
  /// ```
  String get followPhone => """Wie auf dem Handy""";

  /// ```dart
  /// "Akzentfarbe"
  /// ```
  String get accent => """Akzentfarbe""";

  /// ```dart
  /// "Deine Nextcloud-Farbe"
  /// ```
  String get accentServer => """Deine Nextcloud-Farbe""";

  /// ```dart
  /// "Jukebox-Farbe"
  /// ```
  String get accentApp => """Jukebox-Farbe""";

  /// ```dart
  /// "Start"
  /// ```
  String get home => """Start""";

  /// ```dart
  /// "Nichts anzuzeigen"
  /// ```
  String get homeEmpty => """Nichts anzuzeigen""";
}

class WatchMessagesDe extends WatchMessages {
  final MessagesDe _parent;
  const WatchMessagesDe(this._parent) : super(_parent);

  /// ```dart
  /// "Uhr"
  /// ```
  String get title => """Uhr""";

  /// ```dart
  /// "${name} möchte sich anmelden"
  /// ```
  String requestTitle(String name) => """${name} möchte sich anmelden""";

  /// ```dart
  /// "Dabei wird dein Konto ${account} auf ${server} verwendet."
  /// ```
  String requestBody(String account, String server) =>
      """Dabei wird dein Konto ${account} auf ${server} verwendet.""";

  /// ```dart
  /// "Erlaube das nur, wenn die Uhr dir gehört. Sie erhält denselben Zugriff auf dein Konto wie dieses Telefon."
  /// ```
  String get requestWarning =>
      """Erlaube das nur, wenn die Uhr dir gehört. Sie erhält denselben Zugriff auf dein Konto wie dieses Telefon.""";

  /// ```dart
  /// "Erlauben"
  /// ```
  String get allow => """Erlauben""";

  /// ```dart
  /// "Ablehnen"
  /// ```
  String get deny => """Ablehnen""";

  /// ```dart
  /// "Uhr wird angemeldet"
  /// ```
  String get transferring => """Uhr wird angemeldet""";

  /// ```dart
  /// "Lass diesen Bildschirm offen, bis es fertig ist."
  /// ```
  String get transferringBody =>
      """Lass diesen Bildschirm offen, bis es fertig ist.""";

  /// ```dart
  /// "Deine Uhr ist angemeldet"
  /// ```
  String get pairedSnack => """Deine Uhr ist angemeldet""";

  /// ```dart
  /// "Uhr nicht erreichbar"
  /// ```
  String get pairFailedSnack => """Uhr nicht erreichbar""";

  /// ```dart
  /// "Öffne Jukebox auf deiner Uhr und tippe auf „Auf dem Telefon öffnen“. Die Anfrage erscheint dann hier."
  /// ```
  String get waitingBody =>
      """Öffne Jukebox auf deiner Uhr und tippe auf „Auf dem Telefon öffnen“. Die Anfrage erscheint dann hier.""";

  /// ```dart
  /// "Deine Uhr ist angemeldet und bleibt mit diesem Telefon im Gleichschritt."
  /// ```
  String get pairedBody =>
      """Deine Uhr ist angemeldet und bleibt mit diesem Telefon im Gleichschritt.""";

  /// ```dart
  /// "Angemeldet"
  /// ```
  String get pairedStatus => """Angemeldet""";

  /// ```dart
  /// "Deine Uhr"
  /// ```
  String get unnamedWatch => """Deine Uhr""";

  /// ```dart
  /// "Uhr entkoppeln"
  /// ```
  String get unpair => """Uhr entkoppeln""";

  /// ```dart
  /// "Diese Uhr abmelden und nicht mehr mit ihr synchronisieren"
  /// ```
  String get unpairSubtitle =>
      """Diese Uhr abmelden und nicht mehr mit ihr synchronisieren""";

  /// ```dart
  /// "Diese Uhr entkoppeln?"
  /// ```
  String get unpairTitle => """Diese Uhr entkoppeln?""";

  /// ```dart
  /// "Die Uhr meldet sich ab und vergisst dein Konto. Du kannst sie jederzeit neu einrichten."
  /// ```
  String get unpairBody =>
      """Die Uhr meldet sich ab und vergisst dein Konto. Du kannst sie jederzeit neu einrichten.""";
}

Map<String, String> get messagesDeMap => {
  """common.appTitle""": """Jukebox""",
  """common.add""": """Hinzufügen""",
  """common.cancel""": """Abbrechen""",
  """common.retry""": """Erneut versuchen""",
  """common.refresh""": """Aktualisieren""",
  """common.logout""": """Abmelden""",
  """common.copy""": """Kopieren""",
  """common.copied""": """Kopiert""",
  """common.closeDialog""": """Fertig""",
  """common.dismiss""": """Ausblenden""",
  """common.selectAll""": """Alle auswählen""",
  """common.clearSelection""": """Auswahl aufheben""",
  """common.search""": """Suchen""",
  """common.clear""": """Leeren""",
  """common.more""": """Mehr""",
  """common.sort""": """Sortieren""",
  """common.sortName""": """Name""",
  """common.sortTitle""": """Titel""",
  """common.sortArtist""": """Künstler""",
  """common.sortAuthor""": """Autor""",
  """common.sortChannel""": """Kanal""",
  """common.sortCountry""": """Land""",
  """common.sortNewest""": """Neueste zuerst""",
  """common.sortMostSongs""": """Meiste Titel""",
  """common.sortMostItems""": """Meiste Einträge""",
  """common.sortRecentlyAdded""": """Zuletzt hinzugefügt""",
  """common.sortRecentlyChanged""": """Zuletzt geändert""",
  """common.sortYear""": """Jahr""",
  """common.permissionDenied""": """Dazu hast du keine Berechtigung""",
  """common.sessionExpiredTitle""": """Anmeldung abgelaufen""",
  """common.sessionExpiredBody""":
      """Der Server akzeptiert deine Anmeldung nicht mehr. Deine Daten sind weiterhin vorhanden, und alle Änderungen warten, bis du dich erneut anmeldest.""",
  """common.signInAgain""": """Erneut anmelden""",
  """common.serverMovedTitle""": """Serveradresse hat sich geändert""",
  """common.serverMovedUnknownBody""":
      """Dein Server leitet Änderungen an eine andere Adresse weiter, daher können sie nicht gespeichert werden. Sie warten hier, bis du dich mit der aktuellen Serveradresse erneut anmeldest.""",
  """common.useNewAddress""": """Neue Adresse verwenden""",
  """common.undo""": """Rückgängig""",
  """common.searchHint""": """Zum Filtern tippen...""",
  """common.clearSearch""": """Suche leeren""",
  """login.connectToNextcloud""": """Mit deiner Nextcloud-Instanz verbinden""",
  """login.serverUrl""": """Server-URL""",
  """login.serverUrlHint""": """cloud.example.com""",
  """login.connect""": """Verbinden""",
  """login.waitingForAuth""": """Warte auf Authentifizierung...
Bitte melde dich in deinem Browser an.""",
  """login.couldNotConnect""":
      """Verbindung zum Server fehlgeschlagen. Bitte überprüfe die URL.""",
  """login.loginFailed""":
      """Anmeldung fehlgeschlagen. Bitte versuche es erneut.""",
  """login.seeDetails""": """Details anzeigen""",
  """login.errorDetailsTitle""": """Fehlerdetails""",
  """login.untrustedCertTitle""": """Nicht vertrauenswürdiges Zertifikat""",
  """login.untrustedCertWarning""":
      """Vertraue diesem Zertifikat nur, wenn du den Fingerabdruck wiedererkennst. Einem unerwarteten Zertifikat zu vertrauen kann es einem Angreifer ermöglichen, deinen Datenverkehr mitzulesen.""",
  """login.trustCertificate""": """Zertifikat vertrauen""",
  """login.certFingerprint""": """SHA-256-Fingerabdruck""",
  """login.certSubject""": """Inhaber""",
  """login.certIssuer""": """Aussteller""",
  """login.certValidity""": """Gültig""",
  """login.useAppPassword""": """Stattdessen mit App-Passwort anmelden""",
  """login.useBrowserLogin""": """Stattdessen im Browser anmelden""",
  """login.username""": """Benutzername""",
  """login.appPassword""": """App-Passwort""",
  """login.appPasswordHelp""":
      """Erstelle ein App-Passwort in Nextcloud unter Einstellungen → Sicherheit → Geräte & Sitzungen. Nutze dies, wenn die Browser-Anmeldung nicht startet oder dein Server ein selbstsigniertes Zertifikat verwendet.""",
  """login.appPasswordMissing""":
      """Bitte gib deinen Benutzernamen und dein App-Passwort ein.""",
  """login.signIn""": """Anmelden""",
  """login.couldNotReachServer""":
      """Server nicht erreichbar. Prüfe die Adresse sowie deine Netzwerk- oder VPN-Verbindung.""",
  """login.connectionTimeout""":
      """Der Server hat zu lange nicht geantwortet. Prüfe deine Netzwerk- oder VPN-Verbindung und versuche es erneut.""",
  """login.couldNotSaveSignIn""":
      """Angemeldet, aber dieses Gerät konnte deine Anmeldung nicht speichern. Lösche den Speicher von Jukebox in den Geräteeinstellungen und melde dich erneut an.""",
  """login.certProbeFailed""":
      """Das Zertifikat des Servers konnte nicht zur Überprüfung gelesen werden. Die Verbindung ist möglicherweise instabil oder der Server nicht erreichbar.""",
  """home.serverAppMissingTitle""": """Jukebox ist nicht installiert""",
  """home.serverAppMissingBody""":
      """Diese App ist ein Client für die Jukebox-App auf Nextcloud. Es scheint, dass Jukebox noch nicht auf deinem Server installiert ist. Bitte deinen Administrator, es aus dem Nextcloud App Store zu installieren, oder installiere es selbst, wenn du Administratorzugang hast.""",
  """home.openAppStore""": """Nextcloud-Apps öffnen""",
  """home.learnMore""": """Mehr erfahren""",
  """home.serverAppOutdatedTitle""": """Jukebox braucht ein Update""",
  """nav.podcasts""": """Podcasts""",
  """nav.audiobooks""": """Hörbücher""",
  """nav.music""": """Musik""",
  """nav.videos""": """Videos""",
  """nav.radio""": """Radio""",
  """nav.playlists""": """Playlists""",
  """podcasts.continueListening""": """Weiterhören""",
  """podcasts.subscriptions""": """Abonnements""",
  """podcasts.emptyTitle""": """Noch keine Podcasts""",
  """podcasts.emptyBody""":
      """Podcasts, die du in Jukebox auf Nextcloud abonnierst, erscheinen hier.""",
  """podcasts.loadFailed""": """Deine Podcasts konnten nicht geladen werden""",
  """podcasts.episodesLoadFailed""":
      """Die Folgen konnten nicht geladen werden""",
  """podcasts.showAsGrid""": """Als Raster anzeigen""",
  """podcasts.showAsList""": """Als Liste anzeigen""",
  """podcasts.favorite""": """Favorit""",
  """podcasts.played""": """Gehört""",
  """podcasts.downloaded""": """Auf dem Server gespeichert""",
  """podcasts.durationUnderMinute""": """Unter einer Minute""",
  """podcasts.newestFirst""": """Neueste zuerst""",
  """podcasts.oldestFirst""": """Älteste zuerst""",
  """podcasts.hidePlayed""": """Gehörte Folgen ausblenden""",
  """podcasts.noEpisodes""": """Noch keine Folgen""",
  """podcasts.allEpisodesPlayed""": """Du hast alle Folgen gehört""",
  """podcasts.showMore""": """Mehr anzeigen""",
  """podcasts.showLess""": """Weniger anzeigen""",
  """podcasts.showNotes""": """Shownotes""",
  """podcasts.noShowNotes""": """Diese Folge hat keine Shownotes.""",
  """podcasts.notesLoadFailed""":
      """Die Shownotes konnten nicht geladen werden""",
  """podcasts.settingFailed""":
      """Die Einstellung konnte nicht gespeichert werden""",
  """podcasts.untitledEpisode""": """Folge ohne Titel""",
  """podcasts.markPlayed""": """Als gehört markieren""",
  """podcasts.markPlayedUpToHere""": """Bis hier als gehört markieren""",
  """podcasts.markUnplayed""": """Als nicht gehört markieren""",
  """audiobooks.continueListening""": """Weiterhören""",
  """audiobooks.library""": """Bibliothek""",
  """audiobooks.emptyTitle""": """Noch keine Hörbücher""",
  """audiobooks.emptyBody""":
      """Hörbücher aus den Ordnern, die Jukebox auf Nextcloud durchsucht, erscheinen hier.""",
  """audiobooks.loadFailed""":
      """Deine Hörbücher konnten nicht geladen werden""",
  """audiobooks.bookLoadFailed""":
      """Dieses Hörbuch konnte nicht geladen werden""",
  """audiobooks.sortRecentlyListened""": """Zuletzt gehört""",
  """audiobooks.sortTitle""": """Titel""",
  """audiobooks.sortAuthor""": """Autor""",
  """audiobooks.sortRecentlyAdded""": """Zuletzt hinzugefügt""",
  """audiobooks.bySeries""": """Reihen""",
  """audiobooks.author""": """Autor""",
  """audiobooks.allAuthors""": """Alle Autoren""",
  """audiobooks.noSeries""": """Keine Reihe""",
  """audiobooks.play""": """Abspielen""",
  """audiobooks.continueBook""": """Weiterhören""",
  """audiobooks.listenAgain""": """Erneut hören""",
  """audiobooks.finished""": """Fertig gehört""",
  """audiobooks.listened""": """Gehört""",
  """audiobooks.currentChapter""": """Hier bist du""",
  """audiobooks.bookmarks""": """Lesezeichen""",
  """audiobooks.noBookmarks""": """Keine Lesezeichen in diesem Buch.""",
  """audiobooks.chapters""": """Kapitel""",
  """audiobooks.showBookTime""": """Zeit im ganzen Buch zeigen""",
  """audiobooks.showChapterTime""": """Zeit in diesem Kapitel zeigen""",
  """audiobooks.addBookmark""": """Diese Stelle merken""",
  """audiobooks.bookmarkNote""": """Notiz""",
  """audiobooks.bookmarkNoteHint""": """Optional""",
  """audiobooks.saveBookmark""": """Lesezeichen hinzufügen""",
  """audiobooks.bookmarkAdded""": """Lesezeichen hinzugefügt""",
  """audiobooks.editNote""": """Notiz bearbeiten""",
  """audiobooks.saveNote""": """Speichern""",
  """audiobooks.deleteBookmark""": """Lesezeichen löschen""",
  """audiobooks.bookmarkDeleted""": """Lesezeichen gelöscht""",
  """audiobooks.markListened""": """Als gehört markieren""",
  """audiobooks.markNotListened""": """Als nicht gehört markieren""",
  """audiobooks.markListenedUpToHere""": """Bis hier als gehört markieren""",
  """music.albums""": """Alben""",
  """music.artists""": """Künstler""",
  """music.tracks""": """Titel""",
  """music.genres""": """Genres""",
  """music.emptyTitle""": """Noch keine Musik""",
  """music.emptyBody""":
      """Musik aus den Ordnern, die Jukebox auf Nextcloud durchsucht, erscheint hier.""",
  """music.loadFailed""": """Deine Musik konnte nicht geladen werden""",
  """music.albumLoadFailed""": """Dieses Album konnte nicht geladen werden""",
  """music.artistLoadFailed""":
      """Dieser Künstler konnte nicht geladen werden""",
  """music.genreLoadFailed""": """Dieses Genre konnte nicht geladen werden""",
  """music.sortTitle""": """Titel""",
  """music.sortArtist""": """Künstler""",
  """music.sortAlbum""": """Album""",
  """music.sortYear""": """Jahr""",
  """music.sortRecentlyAdded""": """Zuletzt hinzugefügt""",
  """music.showAsGrid""": """Als Raster anzeigen""",
  """music.showAsList""": """Als Liste anzeigen""",
  """music.unknownAlbum""": """Unbekanntes Album""",
  """music.unknownArtist""": """Unbekannter Künstler""",
  """music.untitledTrack""": """Ohne Titel""",
  """radio.favorites""": """Favoriten""",
  """radio.stations""": """Deine Sender""",
  """radio.emptyTitle""": """Noch keine Sender""",
  """radio.emptyBody""":
      """Finde Radiosender aus aller Welt und behalte die, die dir gefallen, hier.""",
  """radio.loadFailed""": """Deine Radiosender konnten nicht geladen werden""",
  """radio.search""": """Sender suchen""",
  """radio.searchFailed""": """Die Suche nach Sendern ist fehlgeschlagen""",
  """radio.noResults""": """Keine passenden Sender""",
  """radio.saved""": """Gespeichert""",
  """radio.save""": """Speichern""",
  """radio.saveStation""": """Sender speichern""",
  """radio.nowPlaying""": """Läuft gerade""",
  """radio.genres""": """Genres""",
  """radio.popularNearby""": """Beliebt in deiner Nähe""",
  """radio.popularWorldwide""": """Beliebte Sender""",
  """radio.popularFailed""": """Beliebte Sender konnten nicht geladen werden""",
  """radio.results""": """Sender""",
  """radio.genrePop""": """Pop""",
  """radio.genreRock""": """Rock""",
  """radio.genreJazz""": """Jazz""",
  """radio.genreClassical""": """Klassik""",
  """radio.genreNews""": """Nachrichten""",
  """radio.genreTalk""": """Talk""",
  """radio.genreElectronic""": """Elektronisch""",
  """radio.genreHipHop""": """Hip-Hop""",
  """radio.genreCountry""": """Country""",
  """radio.genreOldies""": """Oldies""",
  """radio.genreAmbient""": """Ambient""",
  """radio.genreChillout""": """Chillout""",
  """radio.remove""": """Sender entfernen""",
  """radio.favorite""": """Zu Favoriten hinzufügen""",
  """radio.unfavorite""": """Aus Favoriten entfernen""",
  """radio.favoriteFailed""":
      """Deine Favoriten konnten nicht geändert werden""",
  """radio.untitled""": """Sender ohne Namen""",
  """radio.showAsGrid""": """Als Raster anzeigen""",
  """radio.showAsList""": """Als Liste anzeigen""",
  """videos.continueWatching""": """Weiterschauen""",
  """videos.shows""": """Serien""",
  """videos.otherVideos""": """Weitere Videos""",
  """videos.emptyTitle""": """Noch keine Videos""",
  """videos.emptyBody""":
      """Videos in deinen Nextcloud-Dateien erscheinen hier, sobald Jukebox sie findet.""",
  """videos.loadFailed""": """Deine Videos konnten nicht geladen werden""",
  """videos.seriesLoadFailed""": """Diese Serie konnte nicht geladen werden""",
  """videos.playFailed""": """Dieses Video konnte nicht abgespielt werden""",
  """videos.specials""": """Specials""",
  """videos.playSeason""": """Staffel abspielen""",
  """videos.playAll""": """Alle abspielen""",
  """videos.watched""": """Gesehen""",
  """videos.fullscreen""": """Vollbild""",
  """videos.exitFullscreen""": """Vollbild beenden""",
  """videos.subtitles""": """Untertitel""",
  """videos.subtitlesOff""": """Aus""",
  """videos.tabVideos""": """Videos""",
  """videos.tabYouTube""": """YouTube""",
  """youtube.allVideos""": """Alle Videos""",
  """youtube.emptyTitle""": """Noch keine YouTube-Videos""",
  """youtube.emptyBody""":
      """Füge einen Link zu einem YouTube-Video ein, um es hinzuzufügen, oder zu einem Kanal, um ihm zu folgen und seine neuen Videos zu bekommen. Sie laufen hier, im eigenen Player von YouTube.""",
  """youtube.loadFailed""":
      """Deine YouTube-Videos konnten nicht geladen werden""",
  """youtube.newBadge""": """Neu""",
  """youtube.channels""": """Kanäle""",
  """youtube.noChannelsTitle""": """Noch keine Kanäle""",
  """youtube.noChannelsBody""":
      """Füge den Link eines Kanals hinzu, um ihm zu folgen und seine neuen Videos zu bekommen.""",
  """youtube.add""": """Video oder Kanal hinzufügen""",
  """youtube.linkLabel""": """Link zu YouTube-Video oder -Kanal""",
  """youtube.linkHint""": """https://www.youtube.com/…""",
  """youtube.addVideo""": """Video hinzufügen""",
  """youtube.followChannel""": """Kanal folgen""",
  """youtube.addFailed""": """Das Video konnte nicht hinzugefügt werden""",
  """youtube.followFailed""": """Dem Kanal konnte nicht gefolgt werden""",
  """youtube.notYouTube""":
      """Das ist kein Link zu einem YouTube-Video oder -Kanal""",
  """youtube.checkChannels""": """Kanäle auf neue Videos prüfen""",
  """youtube.noNewVideos""": """Keine neuen Videos""",
  """youtube.checkFailed""": """Die Kanäle konnten nicht geprüft werden""",
  """youtube.notify""": """Über neue Videos benachrichtigen""",
  """youtube.notifyFailed""":
      """Die Benachrichtigungen für diesen Kanal konnten nicht geändert werden""",
  """youtube.unfollow""": """Nicht mehr folgen""",
  """youtube.unfollowBody""":
      """Seine Videos verschwinden auch, außer denen in einer Playlist.""",
  """youtube.unfollowFailed""": """Dem Kanal konnte nicht entfolgt werden""",
  """youtube.openOnYouTube""": """Auf YouTube öffnen""",
  """youtube.remove""": """Entfernen""",
  """youtube.removeFailed""": """Das Video konnte nicht entfernt werden""",
  """youtube.notDownloadable""":
      """YouTube-Videos können nicht heruntergeladen werden""",
  """youtube.opensInBrowser""":
      """YouTube-Videos öffnen sich auf diesem Computer in deinem Browser""",
  """youtube.about""": """YouTube in Jukebox""",
  """youtube.aboutPlayer""":
      """Videos laufen im eigenen Player von YouTube, mit den Bedienelementen von YouTube. Sie pausieren, wenn du die App verlässt, und lassen sich weder herunterladen noch streamen.""",
  """youtube.aboutPip""":
      """Wenn du die App verlässt, läuft ein Video im Bild-im-Bild-Modus weiter.""",
  """youtube.aboutNoPip""":
      """Auf iPhone und iPad gibt es für YouTube-Videos kein Bild-im-Bild.""",
  """youtube.aboutBrowser""":
      """Auf diesem Computer öffnen sich YouTube-Videos in deinem Browser.""",
  """youtube.errorInvalid""": """Das ist kein gültiges YouTube-Video""",
  """youtube.errorPlayer""":
      """Der Player von YouTube kann dieses Video hier nicht abspielen""",
  """youtube.errorGone""":
      """Dieses Video ist privat oder nicht mehr auf YouTube""",
  """youtube.errorEmbedding""":
      """Dieses Video kann nur auf YouTube abgespielt werden""",
  """youtube.errorOther""": """YouTube konnte dieses Video nicht abspielen""",
  """youtube.closePlayer""": """Video schließen""",
  """playlists.yours""": """Deine Playlists""",
  """playlists.sharedWithYou""": """Mit dir geteilt""",
  """playlists.emptyTitle""": """Noch keine Playlists""",
  """playlists.emptyBody""":
      """Erstelle hier eine oder nutze „Zur Playlist hinzufügen…“ bei einem Titel, einem Album, einer Folge oder einem Hörbuchkapitel.""",
  """playlists.loadFailed""":
      """Deine Playlists konnten nicht geladen werden""",
  """playlists.playlistLoadFailed""":
      """Diese Playlist konnte nicht geladen werden""",
  """playlists.newPlaylist""": """Neue Playlist""",
  """playlists.name""": """Name""",
  """playlists.create""": """Erstellen""",
  """playlists.rename""": """Umbenennen""",
  """playlists.renameTitle""": """Playlist umbenennen""",
  """playlists.editDescription""": """Beschreibung bearbeiten""",
  """playlists.description""": """Beschreibung""",
  """playlists.save""": """Speichern""",
  """playlists.delete""": """Playlist löschen""",
  """playlists.deleteBody""": """Ihr Inhalt bleibt in deiner Bibliothek.""",
  """playlists.deleteConfirm""": """Löschen""",
  """playlists.smart""": """Intelligente Playlist""",
  """playlists.smartNote""":
      """Ihre Regeln bestimmen, was sie enthält. Regeln im Web bearbeiten.""",
  """playlists.readOnly""":
      """Nur die Person, der sie gehört, kann sie ändern.""",
  """playlists.continuePlaying""": """Fortsetzen""",
  """playlists.fromStart""": """Von vorn""",
  """playlists.nothingHere""": """Noch nichts hier""",
  """playlists.nothingHereBody""":
      """Nutze „Zur Playlist hinzufügen…“ bei einem Titel, einem Album, einer Folge oder einem Hörbuchkapitel.""",
  """playlists.nothingPlayable""":
      """Nichts in dieser Playlist lässt sich in der App abspielen""",
  """playlists.playsOnWeb""": """Im Web abspielbar""",
  """playlists.unavailable""": """Nicht mehr verfügbar""",
  """playlists.kindTrack""": """Titel""",
  """playlists.kindEpisode""": """Podcast-Folge""",
  """playlists.kindVideo""": """Video""",
  """playlists.kindYouTube""": """YouTube""",
  """playlists.kindRadio""": """Radiosender""",
  """playlists.kindChapter""": """Hörbuchkapitel""",
  """playlists.addToPlaylist""": """Zur Playlist hinzufügen…""",
  """playlists.noPlaylists""":
      """Du hast keine Playlists, zu denen du hinzufügen kannst.""",
  """playlists.nothingAdded""": """Es konnte nichts hinzugefügt werden""",
  """playlists.addFailed""": """Hinzufügen zur Playlist fehlgeschlagen""",
  """playlists.createFailed""": """Die Playlist konnte nicht erstellt werden""",
  """playlists.saveFailed""":
      """Die Playlist konnte nicht gespeichert werden""",
  """playlists.deleteFailed""": """Die Playlist konnte nicht gelöscht werden""",
  """playlists.remove""": """Aus Playlist entfernen""",
  """playlists.removed""": """Aus der Playlist entfernt""",
  """playlists.removeFailed""": """Entfernen fehlgeschlagen""",
  """playlists.moveFailed""": """Verschieben fehlgeschlagen""",
  """playlists.dragToReorder""": """Zum Umsortieren ziehen""",
  """player.notificationChannel""": """Wiedergabe""",
  """player.nowPlaying""": """Aktuelle Wiedergabe""",
  """player.miniPlayer""": """Player""",
  """player.playing""": """Wird abgespielt""",
  """player.paused""": """Pausiert""",
  """player.play""": """Abspielen""",
  """player.pause""": """Pause""",
  """player.resume""": """Fortsetzen""",
  """player.playNext""": """Als Nächstes abspielen""",
  """player.addToQueue""": """Zur Warteschlange hinzufügen""",
  """player.playingNext""": """Wird als Nächstes abgespielt""",
  """player.addedToQueue""": """Zur Warteschlange hinzugefügt""",
  """player.alreadyQueued""": """Schon in der Warteschlange""",
  """player.details""": """Details""",
  """player.moreActions""": """Weitere Aktionen""",
  """player.previous""": """Zurück""",
  """player.next""": """Weiter""",
  """player.volume""": """Lautstärke""",
  """player.mute""": """Stummschalten""",
  """player.unmute""": """Ton an""",
  """player.speed""": """Wiedergabegeschwindigkeit""",
  """player.sleepTimer""": """Schlaftimer""",
  """player.sleepEndOfEpisode""": """Ende der Folge""",
  """player.sleepEndOfChapter""": """Ende des Kapitels""",
  """player.sleepEndOfEpisodeShort""": """Ende""",
  """player.sleepOff""": """Ausschalten""",
  """player.queue""": """Warteschlange""",
  """player.info""": """Info""",
  """player.queueEmpty""": """Die Warteschlange ist leer.""",
  """player.reorder""": """Verschieben""",
  """player.removeFromQueue""": """Aus der Warteschlange entfernen""",
  """player.close""": """Schließen""",
  """player.resizePanel""": """Größe des Bereichs ändern""",
  """player.playFailed""": """Diese Folge konnte nicht abgespielt werden""",
  """player.shuffle""": """Zufallswiedergabe""",
  """player.shuffleOn""": """Zufallswiedergabe ist an""",
  """player.repeat""": """Wiederholen""",
  """player.repeatOn""": """Wiederholen ist an""",
  """player.lyrics""": """Songtext""",
  """player.lyricsNone""": """Kein Songtext für diesen Song""",
  """player.lyricsOffline""": """Songtexte brauchen deinen Server""",
  """player.lyricsFollow""": """Mitlesen""",
  """player.live""": """Live""",
  """player.liveFailed""": """Die Verbindung zum Sender ist abgebrochen""",
  """cast.cast""": """Streamen""",
  """cast.pickerTitle""": """Auf ein Gerät streamen""",
  """cast.searching""": """Suche nach Geräten in deinem Netzwerk…""",
  """cast.requirementsNoHost""":
      """Der Fernseher oder Lautsprecher holt den Ton selbst von deinem Server. Er muss im selben Netzwerk wie dieses Gerät sein, und dein Server muss aus diesem Netzwerk erreichbar sein.""",
  """cast.stopCasting""": """Streamen beenden""",
  """cast.cantStart""": """Streamen kann nicht gestartet werden""",
  """cast.notForYouTube""": """YouTube-Videos können nicht gestreamt werden""",
  """cast.errorServerTooOld""":
      """Dein Jukebox-Server ist zu alt zum Streamen. Aktualisiere Jukebox auf deinem Server.""",
  """cast.errorLinkFailed""":
      """Vom Server kam kein Link für den Fernseher. Prüfe deine Verbindung und versuche es erneut.""",
  """cast.errorReceiverFailedNoHost""":
      """Der Fernseher konnte die Folge nicht abspielen. Wahrscheinlich erreicht er deinen Server aus seinem Netzwerk nicht.""",
  """cast.errorConnectFailedNoDevice""":
      """Verbindung mit dem Gerät fehlgeschlagen.""",
  """cast.errorSessionDropped""":
      """Die Verbindung zum Fernseher wurde getrennt. Die Folge ist auf diesem Gerät pausiert.""",
  """downloads.title""": """Downloads""",
  """downloads.download""": """Herunterladen""",
  """downloads.removeDownload""": """Download entfernen""",
  """downloads.cancelDownload""": """Download abbrechen""",
  """downloads.retryDownload""": """Erneut herunterladen""",
  """downloads.onDevice""": """Heruntergeladen""",
  """downloads.queued""": """Wartet auf Download""",
  """downloads.waitingForWifi""": """Wartet auf WLAN""",
  """downloads.failed""": """Download fehlgeschlagen""",
  """downloads.started""": """Wird heruntergeladen""",
  """downloads.removed""": """Download entfernt""",
  """downloads.emptyTitle""": """Keine Downloads""",
  """downloads.emptyBody""":
      """Lade Folgen und Hörbücher herunter, um sie ohne Verbindung zu hören.""",
  """downloads.inProgress""": """Wird heruntergeladen""",
  """downloads.onThisDevice""": """Auf diesem Gerät""",
  """downloads.deletePlayed""": """Gehörte und beendete löschen""",
  """downloads.deleteAll""": """Alle löschen""",
  """downloads.delete""": """Löschen""",
  """downloads.deleteOneTitle""": """Diesen Download löschen?""",
  """downloads.deleteOneBody""":
      """Die Folge bleibt auf deinem Server und du kannst sie erneut herunterladen.""",
  """downloads.deleteBookBody""":
      """Das Hörbuch bleibt auf deinem Server und du kannst es erneut herunterladen.""",
  """downloads.deletePlayedTitle""": """Gehörtes löschen?""",
  """downloads.deleteAllTitle""": """Alle Downloads löschen?""",
  """downloads.deleteAllBody""":
      """Alle heruntergeladenen Folgen und Hörbücher werden von diesem Gerät gelöscht. Auf deinem Server bleiben sie erhalten.""",
  """downloads.nothingPlayed""":
      """Nichts Gehörtes oder Beendetes zum Löschen""",
  """downloads.offlineDownloads""": """Deine Downloads""",
  """downloads.overMobileData""": """Über mobile Daten herunterladen""",
  """downloads.overMobileDataBody""":
      """Wenn aus, warten Downloads auf WLAN.""",
  """downloads.notificationRunning""":
      """Wird zum Offline-Hören heruntergeladen""",
  """onboarding.next""": """Weiter""",
  """onboarding.back""": """Zurück""",
  """onboarding.skip""": """Überspringen""",
  """onboarding.welcomeUpdateTitle""": """Was ist neu""",
  """onboarding.dev.forceAllFeatures""": """Alle Funktionen erzwingen""",
  """notificationsIntro.title""": """Bleib auf dem Laufenden""",
  """notificationsIntro.body""":
      """Jukebox kann dich über Aktivitäten in deinem Nextcloud-Konto benachrichtigen. Benachrichtigungen werden direkt von deinem Nextcloud-Server abgerufen — nichts geht über Google oder Drittanbieter.""",
  """notificationsIntro.bullet1""": """Benachrichtigungen über Aktivitäten""",
  """notificationsIntro.bullet2""": """Direkt von deinem Server abgerufen""",
  """notificationsIntro.bullet3""":
      """Funktioniert auch bei geschlossener App""",
  """notificationsIntro.enableButton""": """Benachrichtigungen aktivieren""",
  """notificationsIntro.skipButton""": """Nicht jetzt""",
  """notificationsIntro.permissionDeniedTitle""": """Berechtigung verweigert""",
  """notificationsIntro.permissionDeniedBody""":
      """Du kannst Benachrichtigungen später in den App-Einstellungen aktivieren. Wenn dein Gerät sie blockiert, musst du sie zuerst in den Systemeinstellungen erlauben.""",
  """notificationsIntro.ok""": """OK""",
  """about.title""": """Über""",
  """about.developer""": """Entwickler""",
  """about.whatsNew""": """Was ist neu""",
  """about.repository""": """Quellcode""",
  """about.nextcloudApp""": """Nextcloud-App""",
  """about.privacyPolicy""": """Datenschutzerklärung""",
  """about.feedback""": """Feedback & Probleme""",
  """about.serverVersion""": """Nextcloud-Server""",
  """about.jukeboxServerVersion""": """Jukebox auf Server""",
  """about.versionUnknown""": """Unbekannt""",
  """about.buyMeACoffee""": """Spendier mir einen Kaffee""",
  """settings.title""": """App-Einstellungen""",
  """settings.searchHint""": """Einstellungen durchsuchen""",
  """settings.searchEmpty""": """Keine Einstellung passt zu deiner Suche.""",
  """settings.generalSection""": """Allgemein""",
  """settings.generalSectionBody""": """Sprache, Design und Farben""",
  """settings.language""": """Sprache""",
  """settings.systemLanguage""": """Systemstandard""",
  """settings.theme""": """Design""",
  """settings.themeNames.system""": """Systemstandard""",
  """settings.themeNames.light""": """Hell""",
  """settings.themeNames.dark""": """Dunkel""",
  """settings.useServerThemeColor""": """Nextcloud-Designfarbe verwenden""",
  """settings.useServerThemeColorBody""":
      """Färbt die App mit der Designfarbe deines Nextcloud-Benutzers. Ausschalten, um die eigenen Farben der App zu verwenden.""",
  """settings.navigation""": """Navigation""",
  """settings.navigationBody""":
      """Welche Bereiche angezeigt werden, und in welcher Reihenfolge""",
  """settings.navigationHint""":
      """Zum Umsortieren ziehen. Der erste Bereich öffnet sich beim Start der App.""",
  """settings.navigationLastSection""":
      """Mindestens ein Bereich bleibt sichtbar""",
  """settings.notificationsSection""": """Benachrichtigungen""",
  """settings.notificationsSectionBody""":
      """Hinweise und wie oft nach Aktivität gesucht wird""",
  """settings.enableNotifications""": """Benachrichtigungen aktivieren""",
  """settings.enableNotificationsBody""":
      """Zeige Benachrichtigungen über Aktivitäten in deinem Nextcloud-Konto.""",
  """settings.pollInterval""": """Auf neue Aktivität prüfen""",
  """settings.pollInterval15m""": """Alle 15 Minuten""",
  """settings.pollInterval30m""": """Alle 30 Minuten""",
  """settings.pollInterval1h""": """Stündlich""",
  """settings.pollInterval2h""": """Alle 2 Stunden""",
  """settings.pollInterval6h""": """Alle 6 Stunden""",
  """settings.permissionDenied""":
      """Benachrichtigungsberechtigung wurde verweigert. Aktiviere sie in den Systemeinstellungen.""",
  """settings.delivery""": """Zustellung""",
  """settings.deliveryPolling""": """Regelmäßige Abfrage""",
  """settings.deliveryUnifiedPush""": """UnifiedPush""",
  """settings.deliveryPollingBody""":
      """Jukebox fragt deinen Server regelmäßig nach neuen Aktivitäten ab.""",
  """settings.deliveryNoDistributor""":
      """Kein UnifiedPush-Distributor verfügbar. Jukebox fragt regelmäßig ab, bis einer eingerichtet ist.""",
  """settings.deliveryServerUnsupported""":
      """Dein Server unterstützt kein Web Push. Jukebox fragt stattdessen regelmäßig ab.""",
  """settings.deliveryFailed""":
      """Push-Benachrichtigungen konnten nicht abonniert werden. Jukebox fragt stattdessen regelmäßig ab.""",
  """settings.noDistributorTitle""": """Distributor installieren""",
  """settings.noDistributorBody""":
      """UnifiedPush stellt Benachrichtigungen über eine separate Distributor-App zu, etwa ntfy, NextPush oder Sunup. Installiere eine davon und wähle dann erneut UnifiedPush.""",
  """settings.chooseDistributor""": """Distributor auswählen""",
  """settings.learnMore""": """Mehr erfahren""",
  """settings.serverNoWebPush""":
      """Dein Server unterstützt kein Web Push. Dafür ist Nextcloud 34 oder neuer nötig, mit erlaubtem Web Push unter Verwaltungseinstellungen → Benachrichtigungen.""",
  """settings.deliveryEnabled""":
      """Sofortige Benachrichtigungen sind aktiv.""",
  """settings.pushSetup""": """UnifiedPush einrichten""",
  """settings.pushSetupSubtitle""":
      """Was sofortige Benachrichtigungen brauchen""",
  """settings.pushSetupStep1""":
      """Installiere eine UnifiedPush-Distributor-App, etwa ntfy, NextPush oder Sunup.""",
  """settings.pushSetupStep2""":
      """Dein Server braucht Nextcloud 34 oder neuer, mit Web Push, das eine Administratorin oder ein Administrator unter Verwaltungseinstellungen → Benachrichtigungen erlaubt hat.""",
  """settings.pushSetupStep3""":
      """Wähle unter Zustellung UnifiedPush und dann deinen Distributor.""",
  """settings.pushSetupNote""":
      """Bis dein Server das Abonnement bestätigt, prüft Jukebox weiterhin nach Zeitplan.""",
  """settings.watchSubtitle""": """Eine Wear OS Uhr koppeln und anmelden""",
  """settings.diagnostics.title""": """Diagnoseprotokoll""",
  """settings.diagnostics.subtitle""":
      """Ein anonymisiertes Protokoll für Fehlerberichte ansehen und teilen""",
  """settings.diagnostics.body""":
      """Jukebox führt auf diesem Gerät ein kurzes Protokoll seiner Anfragen, Synchronisierungen und Fehler. Serveradressen, Benutzernamen, Passwörter und Tokens werden maskiert, und der Inhalt deiner Mediathek wird nie aufgezeichnet. Teile es, wenn du ein Problem meldest.""",
  """settings.diagnostics.thisDevice""": """Dieses Gerät""",
  """settings.diagnostics.watch""": """Uhr""",
  """settings.diagnostics.problemsOnly""": """Nur Probleme""",
  """settings.diagnostics.empty""": """Noch nichts protokolliert""",
  """settings.diagnostics.copied""": """Protokoll kopiert""",
  """settings.diagnostics.share""": """Teilen""",
  """settings.diagnostics.shareFailed""":
      """Protokoll konnte nicht geteilt werden""",
  """settings.diagnostics.clearTitle""": """Protokoll löschen?""",
  """settings.diagnostics.clearBody""":
      """Dadurch wird alles gelöscht, was bisher auf diesem Gerät protokolliert wurde.""",
  """settings.diagnostics.watchLoading""": """Uhr wird abgefragt…""",
  """settings.diagnostics.watchUnavailable""":
      """Deine Uhr ist nicht erreichbar. Öffne Jukebox auf der Uhr und versuche es erneut.""",
  """notifications.title""": """Benachrichtigungen""",
  """notifications.empty""": """Keine neuen Benachrichtigungen.""",
  """notifications.failedToLoad""":
      """Benachrichtigungen konnten nicht geladen werden.""",
  """notifications.dismissAll""": """Alle verwerfen""",
  """notifications.justNow""": """gerade eben""",
  """notifications.dismissed""": """Benachrichtigung verworfen""",
  """share.title""": """An Jukebox senden""",
  """share.subscribe""": """Abonnieren""",
  """share.save""": """In Jukebox speichern""",
  """share.follow""": """Kanal folgen""",
  """share.addToPlaylist""": """Zur Playlist hinzufügen""",
  """share.kindPodcast""": """Podcast""",
  """share.kindYouTubeVideo""": """YouTube-Video""",
  """share.kindYouTubeChannel""": """YouTube-Kanal""",
  """share.kindYouTubePlaylist""": """YouTube-Playlist""",
  """share.kindRadio""": """Radiostream""",
  """share.unsupported""": """Jukebox kann mit diesem Link nichts anfangen""",
  """share.unsupportedHint""":
      """Teile einen Podcast-Feed, ein YouTube-Video, einen YouTube-Kanal oder einen Radiostream mit Jukebox.""",
  """share.youtubePlaylistHint""":
      """Jukebox speichert YouTube-Videos und -Kanäle, keine Playlists. Teile ein Video aus dieser Playlist oder ihren Kanal.""",
  """share.radioTitle""": """Füge diesen Sender über die Radiosuche hinzu""",
  """share.radioHint""":
      """Jukebox fügt Radiosender aus seinem Senderverzeichnis hinzu. Suche diesen Sender unter Radio in Jukebox im Web.""",
  """share.subscribed""": """Abonniert""",
  """share.alreadySubscribed""": """Du hast ihn bereits abonniert""",
  """share.saved""": """In Jukebox gespeichert""",
  """share.following""": """Du folgst diesem Kanal""",
  """share.noPlaylists""":
      """Du hast keine Playlists, zu denen du etwas hinzufügen kannst.""",
  """share.needsServer""":
      """Dafür wird dein Server gebraucht. Prüfe deine Verbindung und versuche es erneut.""",
  """share.failed""": """Etwas ist schiefgelaufen. Versuche es erneut.""",
  """share.watch""": """Ansehen""",
  """search.title""": """Suche""",
  """search.hint""": """Deine Mediathek durchsuchen""",
  """search.kindMusic""": """Musik""",
  """search.kindVideos""": """Videos""",
  """search.kindPodcasts""": """Podcasts""",
  """search.kindAudiobooks""": """Hörbücher""",
  """search.kindRadio""": """Radio""",
  """search.groupTracks""": """Titel""",
  """search.groupAlbums""": """Alben""",
  """search.groupArtists""": """Künstler""",
  """search.groupPodcasts""": """Podcasts""",
  """search.groupEpisodes""": """Podcast-Folgen""",
  """search.groupAudiobooks""": """Hörbücher""",
  """search.groupVideos""": """Videos""",
  """search.groupStations""": """Radiosender""",
  """search.typeMore""": """Gib mindestens zwei Zeichen ein, um zu suchen.""",
  """search.failed""": """Deine Mediathek konnte nicht durchsucht werden""",
  """search.recent""": """Letzte Suchen""",
  """search.clearRecent""": """Letzte Suchen löschen""",
  """search.forgetRecent""": """Aus den letzten Suchen entfernen""",
  """search.openOnWeb""": """Im Web öffnen""",
  """search.goToAlbum""": """Zum Album""",
  """search.trackFailed""": """Dieser Titel wurde nicht gefunden""",
  """sync.offline""": """Offline""",
  """sync.syncing""": """Änderungen werden synchronisiert…""",
  """sync.synced""": """Alle Änderungen gespeichert""",
  """sync.syncError""": """Synchronisierung fehlgeschlagen""",
  """sync.failedOne""":
      """Eine Änderung konnte nicht gespeichert werden: Der Server hat wiederholt Fehler gemeldet.""",
  """sync.retry""": """Erneut versuchen""",
  """wear.notSignedIn""": """Melde dich auf deinem Telefon an""",
  """wear.account""": """Konto""",
  """wear.openOnPhone""": """Auf dem Telefon öffnen""",
  """wear.openedOnPhone""": """Schau auf dein Telefon""",
  """wear.openOnPhoneFailed""": """Telefon nicht erreichbar""",
  """wear.setupTitle""": """Jukebox einrichten""",
  """wear.setupBody""":
      """Melde dich vom Telefon aus an — hier musst du nichts tippen.""",
  """wear.setupNoLink""": """Keine Telefonverbindung""",
  """wear.setupNoLinkBody""":
      """Diese Uhr erreicht kein Telefon. Jukebox braucht eins zum Anmelden.""",
  """wear.setupNoPhone""": """Telefon verbinden""",
  """wear.setupNoPhoneBody""":
      """Nimm dein Telefon näher und lass diesen Bildschirm offen.""",
  """wear.setupPhoneSignedOut""": """Melde dich zuerst auf dem Telefon an""",
  """wear.setupPhoneSignedOutBody""":
      """Dein Telefon ist noch nicht bei Jukebox angemeldet.""",
  """wear.setupSyncing""": """Deine Mediathek kommt""",
  """wear.setupSyncingBody""": """Fast fertig.""",
  """wear.signOutWait""": """Erst senden""",
  """wear.signOutSending""": """Wird gesendet …""",
  """wear.signOutAnyway""": """Trotzdem abmelden""",
  """wear.signOutTitle""": """Abmelden?""",
  """wear.signOutBody""":
      """Diese Uhr meldet sich ab. Dein Telefon bleibt angemeldet.""",
  """wear.settings""": """Einstellungen""",
  """wear.refreshInterval""": """Aktualisieren""",
  """wear.refreshOff""": """Aus""",
  """wear.allSaved""": """Alles gesichert""",
  """wear.agoJustNow""": """gerade eben""",
  """wear.setUpAgain""": """Neu einrichten""",
  """wear.sessionExpiredShort""":
      """Dein Telefon muss diese Uhr erneut anmelden.""",
  """wear.needsConnection""": """Braucht eine Verbindung""",
  """wear.needsWifi""": """Server braucht WLAN""",
  """wear.crown""": """Krone""",
  """wear.crownScrollsList""": """Liste scrollen""",
  """wear.crownTurnsPages""": """Seiten wechseln""",
  """wear.qrSignIn""": """Mit QR anmelden""",
  """wear.qrServer""": """Dein Server""",
  """wear.qrShowCode""": """Code zeigen""",
  """wear.qrUnreachable""": """Server nicht erreichbar""",
  """wear.qrExpired""": """Der Code ist abgelaufen""",
  """wear.qrNotSaved""":
      """Anmeldung konnte auf dieser Uhr nicht gespeichert werden""",
  """wear.qrStartOver""": """Neu beginnen""",
  """wear.certUntrustedShort""": """Server nicht geprüft""",
  """wear.serverMovedShort""": """Serveradresse geändert""",
  """wear.trustCertificate""": """Zertifikat vertrauen""",
  """wear.certTrust""": """Vertrauen""",
  """wear.certUnreadable""": """Zertifikat des Servers nicht lesbar""",
  """wear.notifications""": """Mitteilungen""",
  """wear.notificationsAllowed""": """Erlaubt""",
  """wear.notificationsBlocked""": """Blockiert""",
  """wear.followPhone""": """Wie auf dem Handy""",
  """wear.accent""": """Akzentfarbe""",
  """wear.accentServer""": """Deine Nextcloud-Farbe""",
  """wear.accentApp""": """Jukebox-Farbe""",
  """wear.home""": """Start""",
  """wear.homeEmpty""": """Nichts anzuzeigen""",
  """watch.title""": """Uhr""",
  """watch.requestWarning""":
      """Erlaube das nur, wenn die Uhr dir gehört. Sie erhält denselben Zugriff auf dein Konto wie dieses Telefon.""",
  """watch.allow""": """Erlauben""",
  """watch.deny""": """Ablehnen""",
  """watch.transferring""": """Uhr wird angemeldet""",
  """watch.transferringBody""":
      """Lass diesen Bildschirm offen, bis es fertig ist.""",
  """watch.pairedSnack""": """Deine Uhr ist angemeldet""",
  """watch.pairFailedSnack""": """Uhr nicht erreichbar""",
  """watch.waitingBody""":
      """Öffne Jukebox auf deiner Uhr und tippe auf „Auf dem Telefon öffnen“. Die Anfrage erscheint dann hier.""",
  """watch.pairedBody""":
      """Deine Uhr ist angemeldet und bleibt mit diesem Telefon im Gleichschritt.""",
  """watch.pairedStatus""": """Angemeldet""",
  """watch.unnamedWatch""": """Deine Uhr""",
  """watch.unpair""": """Uhr entkoppeln""",
  """watch.unpairSubtitle""":
      """Diese Uhr abmelden und nicht mehr mit ihr synchronisieren""",
  """watch.unpairTitle""": """Diese Uhr entkoppeln?""",
  """watch.unpairBody""":
      """Die Uhr meldet sich ab und vergisst dein Konto. Du kannst sie jederzeit neu einrichten.""",
};
