// GENERATED FILE, do not edit!
// ignore_for_file: annotate_overrides, non_constant_identifier_names, prefer_single_quotes, unused_element, unused_field, unnecessary_string_interpolations, unnecessary_brace_in_string_interps
import 'package:i18n/i18n.dart' as i18n;
import 'messages.i18n.dart';

String get _languageCode => 'nn';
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

class MessagesNn extends Messages {
  const MessagesNn();
  String get locale => "nn";
  String get languageCode => "nn";
  CommonMessagesNn get common => CommonMessagesNn(this);
  LoginMessagesNn get login => LoginMessagesNn(this);
  HomeMessagesNn get home => HomeMessagesNn(this);
  NavMessagesNn get nav => NavMessagesNn(this);
  PodcastsMessagesNn get podcasts => PodcastsMessagesNn(this);
  AudiobooksMessagesNn get audiobooks => AudiobooksMessagesNn(this);
  MusicMessagesNn get music => MusicMessagesNn(this);
  RadioMessagesNn get radio => RadioMessagesNn(this);
  VideosMessagesNn get videos => VideosMessagesNn(this);
  YoutubeMessagesNn get youtube => YoutubeMessagesNn(this);
  PlaylistsMessagesNn get playlists => PlaylistsMessagesNn(this);
  PlayerMessagesNn get player => PlayerMessagesNn(this);
  CastMessagesNn get cast => CastMessagesNn(this);
  DownloadsMessagesNn get downloads => DownloadsMessagesNn(this);
  OnboardingMessagesNn get onboarding => OnboardingMessagesNn(this);
  NotificationsIntroMessagesNn get notificationsIntro =>
      NotificationsIntroMessagesNn(this);
  AboutMessagesNn get about => AboutMessagesNn(this);
  SettingsMessagesNn get settings => SettingsMessagesNn(this);
  NotificationsMessagesNn get notifications => NotificationsMessagesNn(this);
  ShareMessagesNn get share => ShareMessagesNn(this);
  SearchMessagesNn get search => SearchMessagesNn(this);
  SyncMessagesNn get sync => SyncMessagesNn(this);
  WearMessagesNn get wear => WearMessagesNn(this);
  WatchMessagesNn get watch => WatchMessagesNn(this);
}

class CommonMessagesNn extends CommonMessages {
  final MessagesNn _parent;
  const CommonMessagesNn(this._parent) : super(_parent);

  /// ```dart
  /// "Jukebox"
  /// ```
  String get appTitle => """Jukebox""";

  /// ```dart
  /// "Legg til"
  /// ```
  String get add => """Legg til""";

  /// ```dart
  /// "Avbryt"
  /// ```
  String get cancel => """Avbryt""";

  /// ```dart
  /// "Prøv på nytt"
  /// ```
  String get retry => """Prøv på nytt""";

  /// ```dart
  /// "Oppfrisk"
  /// ```
  String get refresh => """Oppfrisk""";

  /// ```dart
  /// "Logg ut"
  /// ```
  String get logout => """Logg ut""";

  /// ```dart
  /// "Kopier"
  /// ```
  String get copy => """Kopier""";

  /// ```dart
  /// "Kopiert"
  /// ```
  String get copied => """Kopiert""";

  /// ```dart
  /// "Ferdig"
  /// ```
  String get closeDialog => """Ferdig""";

  /// ```dart
  /// "Lukk"
  /// ```
  String get dismiss => """Lukk""";

  /// ```dart
  /// "Vel alle"
  /// ```
  String get selectAll => """Vel alle""";

  /// ```dart
  /// "Fjern utvalet"
  /// ```
  String get clearSelection => """Fjern utvalet""";

  /// ```dart
  /// "Søk"
  /// ```
  String get search => """Søk""";

  /// ```dart
  /// "Tøm"
  /// ```
  String get clear => """Tøm""";

  /// ```dart
  /// "Meir"
  /// ```
  String get more => """Meir""";

  /// ```dart
  /// "Sorter"
  /// ```
  String get sort => """Sorter""";

  /// ```dart
  /// "Namn"
  /// ```
  String get sortName => """Namn""";

  /// ```dart
  /// "Tittel"
  /// ```
  String get sortTitle => """Tittel""";

  /// ```dart
  /// "Artist"
  /// ```
  String get sortArtist => """Artist""";

  /// ```dart
  /// "Forfattar"
  /// ```
  String get sortAuthor => """Forfattar""";

  /// ```dart
  /// "Kanal"
  /// ```
  String get sortChannel => """Kanal""";

  /// ```dart
  /// "Land"
  /// ```
  String get sortCountry => """Land""";

  /// ```dart
  /// "Nyaste først"
  /// ```
  String get sortNewest => """Nyaste først""";

  /// ```dart
  /// "Flest songar"
  /// ```
  String get sortMostSongs => """Flest songar""";

  /// ```dart
  /// "Flest element"
  /// ```
  String get sortMostItems => """Flest element""";

  /// ```dart
  /// "Nyleg lagt til"
  /// ```
  String get sortRecentlyAdded => """Nyleg lagt til""";

  /// ```dart
  /// "Nyleg endra"
  /// ```
  String get sortRecentlyChanged => """Nyleg endra""";

  /// ```dart
  /// "År"
  /// ```
  String get sortYear => """År""";

  /// ```dart
  /// "Du har ikkje tilgang til å gjere det"
  /// ```
  String get permissionDenied => """Du har ikkje tilgang til å gjere det""";

  /// ```dart
  /// "Innlogginga har gått ut"
  /// ```
  String get sessionExpiredTitle => """Innlogginga har gått ut""";

  /// ```dart
  /// "Tenaren godtek ikkje innlogginga di lenger. Dataa dine er framleis her, og alle endringar ventar til du loggar inn att."
  /// ```
  String get sessionExpiredBody =>
      """Tenaren godtek ikkje innlogginga di lenger. Dataa dine er framleis her, og alle endringar ventar til du loggar inn att.""";

  /// ```dart
  /// "Logg inn att"
  /// ```
  String get signInAgain => """Logg inn att""";

  /// ```dart
  /// "Tenaradressa er endra"
  /// ```
  String get serverMovedTitle => """Tenaradressa er endra""";

  /// ```dart
  /// "Tenaren din svarar no på ${address}. Endringane dine ventar her til appen brukar den nye adressa."
  /// ```
  String serverMovedBody(String address) =>
      """Tenaren din svarar no på ${address}. Endringane dine ventar her til appen brukar den nye adressa.""";

  /// ```dart
  /// "Tenaren din sender endringar vidare til ei anna adresse, så dei kan ikkje lagrast. Dei ventar her til du loggar inn att med den gjeldande adressa til tenaren."
  /// ```
  String get serverMovedUnknownBody =>
      """Tenaren din sender endringar vidare til ei anna adresse, så dei kan ikkje lagrast. Dei ventar her til du loggar inn att med den gjeldande adressa til tenaren.""";

  /// ```dart
  /// "Bruk ny adresse"
  /// ```
  String get useNewAddress => """Bruk ny adresse""";

  /// ```dart
  /// "Angre"
  /// ```
  String get undo => """Angre""";

  /// ```dart
  /// "Skriv for å filtrere…"
  /// ```
  String get searchHint => """Skriv for å filtrere…""";

  /// ```dart
  /// "Tøm søket"
  /// ```
  String get clearSearch => """Tøm søket""";
}

class LoginMessagesNn extends LoginMessages {
  final MessagesNn _parent;
  const LoginMessagesNn(this._parent) : super(_parent);

  /// ```dart
  /// "Koble til Nextcloud-instansen din"
  /// ```
  String get connectToNextcloud => """Koble til Nextcloud-instansen din""";

  /// ```dart
  /// "Tenaradresse"
  /// ```
  String get serverUrl => """Tenaradresse""";

  /// ```dart
  /// "sky.example.com"
  /// ```
  String get serverUrlHint => """sky.example.com""";

  /// ```dart
  /// "Koble til"
  /// ```
  String get connect => """Koble til""";

  /// ```dart
  /// """
  /// Ventar på autentisering...
  /// Fullfør innlogginga i nettlesaren din.
  /// """
  /// ```
  String get waitingForAuth => """Ventar på autentisering...
Fullfør innlogginga i nettlesaren din.""";

  /// ```dart
  /// "Kunne ikkje koble til tenaren. Sjekk at adressa er korrekt."
  /// ```
  String get couldNotConnect =>
      """Kunne ikkje koble til tenaren. Sjekk at adressa er korrekt.""";

  /// ```dart
  /// "Innlogginga mislukkast. Prøv igjen."
  /// ```
  String get loginFailed => """Innlogginga mislukkast. Prøv igjen.""";

  /// ```dart
  /// "Sjå detaljar"
  /// ```
  String get seeDetails => """Sjå detaljar""";

  /// ```dart
  /// "Feildetaljar"
  /// ```
  String get errorDetailsTitle => """Feildetaljar""";

  /// ```dart
  /// "Sertifikat ikkje godkjent"
  /// ```
  String get untrustedCertTitle => """Sertifikat ikkje godkjent""";

  /// ```dart
  /// "${host} brukar eit sertifikat som ikkje er godkjent av eininga di - som oftast er dette fordi det ikkje er sjølvsignert. Bekreft at fingeravtrykket stemmar med det administratoren av tenaren ga til deg før du vel å stole på det."
  /// ```
  String untrustedCertBody(String host) =>
      """${host} brukar eit sertifikat som ikkje er godkjent av eininga di - som oftast er dette fordi det ikkje er sjølvsignert. Bekreft at fingeravtrykket stemmar med det administratoren av tenaren ga til deg før du vel å stole på det.""";

  /// ```dart
  /// "Berre stol på sertifikatet viss du kjennar att fingeravtrykket. Å stole på eit sertifikat frå nokon uvedkommande kan la ein angripar lese trafikken din."
  /// ```
  String get untrustedCertWarning =>
      """Berre stol på sertifikatet viss du kjennar att fingeravtrykket. Å stole på eit sertifikat frå nokon uvedkommande kan la ein angripar lese trafikken din.""";

  /// ```dart
  /// "Stol på sertifikat"
  /// ```
  String get trustCertificate => """Stol på sertifikat""";

  /// ```dart
  /// "SHA-256 fingeravtrykk"
  /// ```
  String get certFingerprint => """SHA-256 fingeravtrykk""";

  /// ```dart
  /// "Emne"
  /// ```
  String get certSubject => """Emne""";

  /// ```dart
  /// "Utstedt av"
  /// ```
  String get certIssuer => """Utstedt av""";

  /// ```dart
  /// "Gyldig"
  /// ```
  String get certValidity => """Gyldig""";

  /// ```dart
  /// "Logg inn med eit app-passord i stadenfor"
  /// ```
  String get useAppPassword => """Logg inn med eit app-passord i stadenfor""";

  /// ```dart
  /// "Logg inn med nettlesaren i stadenfor"
  /// ```
  String get useBrowserLogin => """Logg inn med nettlesaren i stadenfor""";

  /// ```dart
  /// "Brukarnamn"
  /// ```
  String get username => """Brukarnamn""";

  /// ```dart
  /// "App passord"
  /// ```
  String get appPassword => """App passord""";

  /// ```dart
  /// "Lag eit app passord i Nextcloud under Innstillingar → Sikkerheit → Einingar & sesjonar. Bruk dette viss nettlesaren ikkje vil opne eller tenaren brukar eit sjølvsignert sertifikat."
  /// ```
  String get appPasswordHelp =>
      """Lag eit app passord i Nextcloud under Innstillingar → Sikkerheit → Einingar & sesjonar. Bruk dette viss nettlesaren ikkje vil opne eller tenaren brukar eit sjølvsignert sertifikat.""";

  /// ```dart
  /// "Skriv inn brukarnamn og app passord."
  /// ```
  String get appPasswordMissing => """Skriv inn brukarnamn og app passord.""";

  /// ```dart
  /// "Logg inn"
  /// ```
  String get signIn => """Logg inn""";

  /// ```dart
  /// "Kunne ikkje kople til tenaren. Sjekk adressa og nettverk- eller VPN-tilkoblinga di."
  /// ```
  String get couldNotReachServer =>
      """Kunne ikkje kople til tenaren. Sjekk adressa og nettverk- eller VPN-tilkoblinga di.""";

  /// ```dart
  /// "Tenaren tok for lang tid til å svare. Sjekk adressa og nettverk- eller VPN-tilkoblinga di."
  /// ```
  String get connectionTimeout =>
      """Tenaren tok for lang tid til å svare. Sjekk adressa og nettverk- eller VPN-tilkoblinga di.""";

  /// ```dart
  /// "Du er logga inn, men denne eininga klarte ikkje å lagre innlogginga. Tøm lagringa til Jukebox i innstillingane på eininga, og logg inn på nytt."
  /// ```
  String get couldNotSaveSignIn =>
      """Du er logga inn, men denne eininga klarte ikkje å lagre innlogginga. Tøm lagringa til Jukebox i innstillingane på eininga, og logg inn på nytt.""";

  /// ```dart
  /// "Klarte ikkje å lese sertifikatet til tenaren for å bekrefte det. Tilkoblinga kan vere ustabil, eller tenaren kan vere utilgjengeleg."
  /// ```
  String get certProbeFailed =>
      """Klarte ikkje å lese sertifikatet til tenaren for å bekrefte det. Tilkoblinga kan vere ustabil, eller tenaren kan vere utilgjengeleg.""";
}

class HomeMessagesNn extends HomeMessages {
  final MessagesNn _parent;
  const HomeMessagesNn(this._parent) : super(_parent);

  /// ```dart
  /// "Jukebox er ikkje installert"
  /// ```
  String get serverAppMissingTitle => """Jukebox er ikkje installert""";

  /// ```dart
  /// "Denne appen er ein klient for Jukebox-appen i Nextcloud. Det ser ut til at Jukebox ikkje er installert på tenaren din enno. Spør administratoren om dei kan installere den frå Nextcloud app-butikken, eller installer den sjølv viss du har administratortilgang."
  /// ```
  String get serverAppMissingBody =>
      """Denne appen er ein klient for Jukebox-appen i Nextcloud. Det ser ut til at Jukebox ikkje er installert på tenaren din enno. Spør administratoren om dei kan installere den frå Nextcloud app-butikken, eller installer den sjølv viss du har administratortilgang.""";

  /// ```dart
  /// "Opne Nextcloud appar"
  /// ```
  String get openAppStore => """Opne Nextcloud appar""";

  /// ```dart
  /// "Lær meir"
  /// ```
  String get learnMore => """Lær meir""";

  /// ```dart
  /// "Jukebox må oppdaterast"
  /// ```
  String get serverAppOutdatedTitle => """Jukebox må oppdaterast""";

  /// ```dart
  /// "Denne appen treng Jukebox ${version} eller nyare på Nextcloud-en din. Spør administratoren om å oppdatere han frå Nextcloud app-butikken, eller oppdater han sjølv viss du har administratortilgang."
  /// ```
  String serverAppOutdatedBody(String version) =>
      """Denne appen treng Jukebox ${version} eller nyare på Nextcloud-en din. Spør administratoren om å oppdatere han frå Nextcloud app-butikken, eller oppdater han sjølv viss du har administratortilgang.""";
}

class NavMessagesNn extends NavMessages {
  final MessagesNn _parent;
  const NavMessagesNn(this._parent) : super(_parent);

  /// ```dart
  /// "Podkastar"
  /// ```
  String get podcasts => """Podkastar""";

  /// ```dart
  /// "Lydbøker"
  /// ```
  String get audiobooks => """Lydbøker""";

  /// ```dart
  /// "Musikk"
  /// ```
  String get music => """Musikk""";

  /// ```dart
  /// "Videoar"
  /// ```
  String get videos => """Videoar""";

  /// ```dart
  /// "Radio"
  /// ```
  String get radio => """Radio""";

  /// ```dart
  /// "Spelelister"
  /// ```
  String get playlists => """Spelelister""";
}

class PodcastsMessagesNn extends PodcastsMessages {
  final MessagesNn _parent;
  const PodcastsMessagesNn(this._parent) : super(_parent);

  /// ```dart
  /// "Lytt vidare"
  /// ```
  String get continueListening => """Lytt vidare""";

  /// ```dart
  /// "Abonnement"
  /// ```
  String get subscriptions => """Abonnement""";

  /// ```dart
  /// "Ingen podkastar enno"
  /// ```
  String get emptyTitle => """Ingen podkastar enno""";

  /// ```dart
  /// "Podkastar du abonnerer på i Jukebox på Nextcloud, dukkar opp her."
  /// ```
  String get emptyBody =>
      """Podkastar du abonnerer på i Jukebox på Nextcloud, dukkar opp her.""";

  /// ```dart
  /// "Kunne ikkje laste podkastane dine"
  /// ```
  String get loadFailed => """Kunne ikkje laste podkastane dine""";

  /// ```dart
  /// "Kunne ikkje laste episodane"
  /// ```
  String get episodesLoadFailed => """Kunne ikkje laste episodane""";

  /// ```dart
  /// "Vis som rutenett"
  /// ```
  String get showAsGrid => """Vis som rutenett""";

  /// ```dart
  /// "Vis som liste"
  /// ```
  String get showAsList => """Vis som liste""";

  /// ```dart
  /// "Favoritt"
  /// ```
  String get favorite => """Favoritt""";

  /// ```dart
  /// "Lytta til"
  /// ```
  String get played => """Lytta til""";

  /// ```dart
  /// "Lagra på tenaren"
  /// ```
  String get downloaded => """Lagra på tenaren""";

  /// ```dart
  /// "${time} att"
  /// ```
  String timeLeft(String time) => """${time} att""";

  /// ```dart
  /// "${hours} t ${minutes} min"
  /// ```
  String durationHoursMinutes(int hours, int minutes) =>
      """${hours} t ${minutes} min""";

  /// ```dart
  /// "${hours} t"
  /// ```
  String durationHours(int hours) => """${hours} t""";

  /// ```dart
  /// "${minutes} min"
  /// ```
  String durationMinutes(int minutes) => """${minutes} min""";

  /// ```dart
  /// "Under eitt minutt"
  /// ```
  String get durationUnderMinute => """Under eitt minutt""";

  /// ```dart
  /// "Nyaste først"
  /// ```
  String get newestFirst => """Nyaste først""";

  /// ```dart
  /// "Eldste først"
  /// ```
  String get oldestFirst => """Eldste først""";

  /// ```dart
  /// "Gøym episodar du har lytta til"
  /// ```
  String get hidePlayed => """Gøym episodar du har lytta til""";

  /// ```dart
  /// "${_plural(count, one: '1 episode', many: '${count} episodar')}"
  /// ```
  String episodeCount(int count) =>
      """${_plural(count, one: '1 episode', many: '${count} episodar')}""";

  /// ```dart
  /// "Ingen episodar enno"
  /// ```
  String get noEpisodes => """Ingen episodar enno""";

  /// ```dart
  /// "Du har lytta til alle episodane"
  /// ```
  String get allEpisodesPlayed => """Du har lytta til alle episodane""";

  /// ```dart
  /// "Vis meir"
  /// ```
  String get showMore => """Vis meir""";

  /// ```dart
  /// "Vis mindre"
  /// ```
  String get showLess => """Vis mindre""";

  /// ```dart
  /// "Programnotat"
  /// ```
  String get showNotes => """Programnotat""";

  /// ```dart
  /// "Denne episoden har ingen programnotat."
  /// ```
  String get noShowNotes => """Denne episoden har ingen programnotat.""";

  /// ```dart
  /// "Kunne ikkje laste programnotata"
  /// ```
  String get notesLoadFailed => """Kunne ikkje laste programnotata""";

  /// ```dart
  /// "Kunne ikkje lagre innstillinga"
  /// ```
  String get settingFailed => """Kunne ikkje lagre innstillinga""";

  /// ```dart
  /// "Episode utan tittel"
  /// ```
  String get untitledEpisode => """Episode utan tittel""";

  /// ```dart
  /// "Merk som lytta til"
  /// ```
  String get markPlayed => """Merk som lytta til""";

  /// ```dart
  /// "Merk som lytta til hit"
  /// ```
  String get markPlayedUpToHere => """Merk som lytta til hit""";

  /// ```dart
  /// "Merk som ikkje lytta til"
  /// ```
  String get markUnplayed => """Merk som ikkje lytta til""";
}

class AudiobooksMessagesNn extends AudiobooksMessages {
  final MessagesNn _parent;
  const AudiobooksMessagesNn(this._parent) : super(_parent);

  /// ```dart
  /// "Lytt vidare"
  /// ```
  String get continueListening => """Lytt vidare""";

  /// ```dart
  /// "Bibliotek"
  /// ```
  String get library => """Bibliotek""";

  /// ```dart
  /// "Ingen lydbøker enno"
  /// ```
  String get emptyTitle => """Ingen lydbøker enno""";

  /// ```dart
  /// "Lydbøker frå mappene Jukebox på Nextcloud skannar, kjem opp her."
  /// ```
  String get emptyBody =>
      """Lydbøker frå mappene Jukebox på Nextcloud skannar, kjem opp her.""";

  /// ```dart
  /// "Kunne ikkje laste lydbøkene dine"
  /// ```
  String get loadFailed => """Kunne ikkje laste lydbøkene dine""";

  /// ```dart
  /// "Kunne ikkje laste denne lydboka"
  /// ```
  String get bookLoadFailed => """Kunne ikkje laste denne lydboka""";

  /// ```dart
  /// "Nyleg lytta til"
  /// ```
  String get sortRecentlyListened => """Nyleg lytta til""";

  /// ```dart
  /// "Tittel"
  /// ```
  String get sortTitle => """Tittel""";

  /// ```dart
  /// "Forfattar"
  /// ```
  String get sortAuthor => """Forfattar""";

  /// ```dart
  /// "Nyleg lagt til"
  /// ```
  String get sortRecentlyAdded => """Nyleg lagt til""";

  /// ```dart
  /// "Seriar"
  /// ```
  String get bySeries => """Seriar""";

  /// ```dart
  /// "Forfattar"
  /// ```
  String get author => """Forfattar""";

  /// ```dart
  /// "Alle forfattarar"
  /// ```
  String get allAuthors => """Alle forfattarar""";

  /// ```dart
  /// "Ikkje i ein serie"
  /// ```
  String get noSeries => """Ikkje i ein serie""";

  /// ```dart
  /// "${series} #${index}"
  /// ```
  String seriesNumber(String series, String index) => """${series} #${index}""";

  /// ```dart
  /// "Lesen av ${narrator}"
  /// ```
  String narratedBy(String narrator) => """Lesen av ${narrator}""";

  /// ```dart
  /// "Spel"
  /// ```
  String get play => """Spel""";

  /// ```dart
  /// "Hald fram"
  /// ```
  String get continueBook => """Hald fram""";

  /// ```dart
  /// "Lytt på nytt"
  /// ```
  String get listenAgain => """Lytt på nytt""";

  /// ```dart
  /// "Ferdig"
  /// ```
  String get finished => """Ferdig""";

  /// ```dart
  /// "${chapter}, ved ${time}"
  /// ```
  String atChapter(String chapter, String time) =>
      """${chapter}, ved ${time}""";

  /// ```dart
  /// "${_plural(count, one: '1 kapittel', many: '${count} kapittel')}"
  /// ```
  String chapterCount(int count) =>
      """${_plural(count, one: '1 kapittel', many: '${count} kapittel')}""";

  /// ```dart
  /// "Kapittel ${number}"
  /// ```
  String chapterNumber(int number) => """Kapittel ${number}""";

  /// ```dart
  /// "Lytta til"
  /// ```
  String get listened => """Lytta til""";

  /// ```dart
  /// "Her er du"
  /// ```
  String get currentChapter => """Her er du""";

  /// ```dart
  /// "Bokmerke"
  /// ```
  String get bookmarks => """Bokmerke""";

  /// ```dart
  /// "Ingen bokmerke i denne boka."
  /// ```
  String get noBookmarks => """Ingen bokmerke i denne boka.""";

  /// ```dart
  /// "Kapittel"
  /// ```
  String get chapters => """Kapittel""";

  /// ```dart
  /// "${time} att i boka"
  /// ```
  String leftInBook(String time) => """${time} att i boka""";

  /// ```dart
  /// "Vis tida i heile boka"
  /// ```
  String get showBookTime => """Vis tida i heile boka""";

  /// ```dart
  /// "Vis tida i dette kapittelet"
  /// ```
  String get showChapterTime => """Vis tida i dette kapittelet""";

  /// ```dart
  /// "Bokmerk denne staden"
  /// ```
  String get addBookmark => """Bokmerk denne staden""";

  /// ```dart
  /// "Notat"
  /// ```
  String get bookmarkNote => """Notat""";

  /// ```dart
  /// "Valfritt"
  /// ```
  String get bookmarkNoteHint => """Valfritt""";

  /// ```dart
  /// "Legg til bokmerke"
  /// ```
  String get saveBookmark => """Legg til bokmerke""";

  /// ```dart
  /// "Bokmerket er lagt til"
  /// ```
  String get bookmarkAdded => """Bokmerket er lagt til""";

  /// ```dart
  /// "Rediger notat"
  /// ```
  String get editNote => """Rediger notat""";

  /// ```dart
  /// "Lagra"
  /// ```
  String get saveNote => """Lagra""";

  /// ```dart
  /// "Slett bokmerke"
  /// ```
  String get deleteBookmark => """Slett bokmerke""";

  /// ```dart
  /// "Bokmerket er sletta"
  /// ```
  String get bookmarkDeleted => """Bokmerket er sletta""";

  /// ```dart
  /// "Merk som høyrt"
  /// ```
  String get markListened => """Merk som høyrt""";

  /// ```dart
  /// "Merk som ikkje høyrt"
  /// ```
  String get markNotListened => """Merk som ikkje høyrt""";

  /// ```dart
  /// "Merk som høyrt hit"
  /// ```
  String get markListenedUpToHere => """Merk som høyrt hit""";
}

class MusicMessagesNn extends MusicMessages {
  final MessagesNn _parent;
  const MusicMessagesNn(this._parent) : super(_parent);

  /// ```dart
  /// "Album"
  /// ```
  String get albums => """Album""";

  /// ```dart
  /// "Artistar"
  /// ```
  String get artists => """Artistar""";

  /// ```dart
  /// "Spor"
  /// ```
  String get tracks => """Spor""";

  /// ```dart
  /// "Sjangrar"
  /// ```
  String get genres => """Sjangrar""";

  /// ```dart
  /// "Ingen musikk enno"
  /// ```
  String get emptyTitle => """Ingen musikk enno""";

  /// ```dart
  /// "Musikk frå mappene Jukebox på Nextcloud skannar, kjem opp her."
  /// ```
  String get emptyBody =>
      """Musikk frå mappene Jukebox på Nextcloud skannar, kjem opp her.""";

  /// ```dart
  /// "Kunne ikkje laste musikken din"
  /// ```
  String get loadFailed => """Kunne ikkje laste musikken din""";

  /// ```dart
  /// "Kunne ikkje laste dette albumet"
  /// ```
  String get albumLoadFailed => """Kunne ikkje laste dette albumet""";

  /// ```dart
  /// "Kunne ikkje laste denne artisten"
  /// ```
  String get artistLoadFailed => """Kunne ikkje laste denne artisten""";

  /// ```dart
  /// "Kunne ikkje laste denne sjangeren"
  /// ```
  String get genreLoadFailed => """Kunne ikkje laste denne sjangeren""";

  /// ```dart
  /// "Tittel"
  /// ```
  String get sortTitle => """Tittel""";

  /// ```dart
  /// "Artist"
  /// ```
  String get sortArtist => """Artist""";

  /// ```dart
  /// "Album"
  /// ```
  String get sortAlbum => """Album""";

  /// ```dart
  /// "År"
  /// ```
  String get sortYear => """År""";

  /// ```dart
  /// "Nyleg lagt til"
  /// ```
  String get sortRecentlyAdded => """Nyleg lagt til""";

  /// ```dart
  /// "Vis som rutenett"
  /// ```
  String get showAsGrid => """Vis som rutenett""";

  /// ```dart
  /// "Vis som liste"
  /// ```
  String get showAsList => """Vis som liste""";

  /// ```dart
  /// "Ukjend album"
  /// ```
  String get unknownAlbum => """Ukjend album""";

  /// ```dart
  /// "Ukjend artist"
  /// ```
  String get unknownArtist => """Ukjend artist""";

  /// ```dart
  /// "Utan tittel"
  /// ```
  String get untitledTrack => """Utan tittel""";

  /// ```dart
  /// "Plate ${number}"
  /// ```
  String disc(int number) => """Plate ${number}""";

  /// ```dart
  /// "${_plural(count, one: '1 spor', many: '${count} spor')}"
  /// ```
  String trackCount(int count) =>
      """${_plural(count, one: '1 spor', many: '${count} spor')}""";
}

class RadioMessagesNn extends RadioMessages {
  final MessagesNn _parent;
  const RadioMessagesNn(this._parent) : super(_parent);

  /// ```dart
  /// "Favorittar"
  /// ```
  String get favorites => """Favorittar""";

  /// ```dart
  /// "Kanalane dine"
  /// ```
  String get stations => """Kanalane dine""";

  /// ```dart
  /// "Ingen kanalar enno"
  /// ```
  String get emptyTitle => """Ingen kanalar enno""";

  /// ```dart
  /// "Finn radiokanalar frå heile verda og ta vare på dei du likar her."
  /// ```
  String get emptyBody =>
      """Finn radiokanalar frå heile verda og ta vare på dei du likar her.""";

  /// ```dart
  /// "Kunne ikkje laste radiokanalane dine"
  /// ```
  String get loadFailed => """Kunne ikkje laste radiokanalane dine""";

  /// ```dart
  /// "Søk etter kanalar"
  /// ```
  String get search => """Søk etter kanalar""";

  /// ```dart
  /// "Kunne ikkje søkje etter kanalar"
  /// ```
  String get searchFailed => """Kunne ikkje søkje etter kanalar""";

  /// ```dart
  /// "Ingen kanalar passar"
  /// ```
  String get noResults => """Ingen kanalar passar""";

  /// ```dart
  /// "Lagra"
  /// ```
  String get saved => """Lagra""";

  /// ```dart
  /// "Lagre"
  /// ```
  String get save => """Lagre""";

  /// ```dart
  /// "Lagre kanalen"
  /// ```
  String get saveStation => """Lagre kanalen""";

  /// ```dart
  /// "Spelar no"
  /// ```
  String get nowPlaying => """Spelar no""";

  /// ```dart
  /// "Sjangrar"
  /// ```
  String get genres => """Sjangrar""";

  /// ```dart
  /// "Populært nær deg"
  /// ```
  String get popularNearby => """Populært nær deg""";

  /// ```dart
  /// "Populære kanalar"
  /// ```
  String get popularWorldwide => """Populære kanalar""";

  /// ```dart
  /// "Klarte ikkje å laste populære kanalar"
  /// ```
  String get popularFailed => """Klarte ikkje å laste populære kanalar""";

  /// ```dart
  /// "Kanalar"
  /// ```
  String get results => """Kanalar""";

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
  /// "Klassisk"
  /// ```
  String get genreClassical => """Klassisk""";

  /// ```dart
  /// "Nyheiter"
  /// ```
  String get genreNews => """Nyheiter""";

  /// ```dart
  /// "Prat"
  /// ```
  String get genreTalk => """Prat""";

  /// ```dart
  /// "Elektronisk"
  /// ```
  String get genreElectronic => """Elektronisk""";

  /// ```dart
  /// "Hiphop"
  /// ```
  String get genreHipHop => """Hiphop""";

  /// ```dart
  /// "Country"
  /// ```
  String get genreCountry => """Country""";

  /// ```dart
  /// "Gamle godbitar"
  /// ```
  String get genreOldies => """Gamle godbitar""";

  /// ```dart
  /// "Ambient"
  /// ```
  String get genreAmbient => """Ambient""";

  /// ```dart
  /// "Chillout"
  /// ```
  String get genreChillout => """Chillout""";

  /// ```dart
  /// "La til ${name}"
  /// ```
  String added(String name) => """La til ${name}""";

  /// ```dart
  /// "Kunne ikkje leggje til ${name}"
  /// ```
  String addFailed(String name) => """Kunne ikkje leggje til ${name}""";

  /// ```dart
  /// "Fjern kanalen"
  /// ```
  String get remove => """Fjern kanalen""";

  /// ```dart
  /// "Fjerna ${name}"
  /// ```
  String removed(String name) => """Fjerna ${name}""";

  /// ```dart
  /// "Kunne ikkje fjerne ${name}"
  /// ```
  String removeFailed(String name) => """Kunne ikkje fjerne ${name}""";

  /// ```dart
  /// "Legg til i favorittar"
  /// ```
  String get favorite => """Legg til i favorittar""";

  /// ```dart
  /// "Fjern frå favorittar"
  /// ```
  String get unfavorite => """Fjern frå favorittar""";

  /// ```dart
  /// "Kunne ikkje endre favorittane dine"
  /// ```
  String get favoriteFailed => """Kunne ikkje endre favorittane dine""";

  /// ```dart
  /// "Kanal utan namn"
  /// ```
  String get untitled => """Kanal utan namn""";

  /// ```dart
  /// "Vis som rutenett"
  /// ```
  String get showAsGrid => """Vis som rutenett""";

  /// ```dart
  /// "Vis som liste"
  /// ```
  String get showAsList => """Vis som liste""";
}

class VideosMessagesNn extends VideosMessages {
  final MessagesNn _parent;
  const VideosMessagesNn(this._parent) : super(_parent);

  /// ```dart
  /// "Hald fram med å sjå"
  /// ```
  String get continueWatching => """Hald fram med å sjå""";

  /// ```dart
  /// "Seriar"
  /// ```
  String get shows => """Seriar""";

  /// ```dart
  /// "Andre videoar"
  /// ```
  String get otherVideos => """Andre videoar""";

  /// ```dart
  /// "Ingen videoar enno"
  /// ```
  String get emptyTitle => """Ingen videoar enno""";

  /// ```dart
  /// "Videoar i Nextcloud-filene dine kjem hit så snart Jukebox finn dei."
  /// ```
  String get emptyBody =>
      """Videoar i Nextcloud-filene dine kjem hit så snart Jukebox finn dei.""";

  /// ```dart
  /// "Klarte ikkje å laste videoane dine"
  /// ```
  String get loadFailed => """Klarte ikkje å laste videoane dine""";

  /// ```dart
  /// "Klarte ikkje å laste denne serien"
  /// ```
  String get seriesLoadFailed => """Klarte ikkje å laste denne serien""";

  /// ```dart
  /// "Klarte ikkje å spele av denne videoen"
  /// ```
  String get playFailed => """Klarte ikkje å spele av denne videoen""";

  /// ```dart
  /// "${_plural(count, one: '1 sesong', many: '${count} sesongar')}"
  /// ```
  String seasonCount(int count) =>
      """${_plural(count, one: '1 sesong', many: '${count} sesongar')}""";

  /// ```dart
  /// "${_plural(count, one: '1 episode', many: '${count} episodar')}"
  /// ```
  String episodeCount(int count) =>
      """${_plural(count, one: '1 episode', many: '${count} episodar')}""";

  /// ```dart
  /// "Sesong ${number}"
  /// ```
  String season(int number) => """Sesong ${number}""";

  /// ```dart
  /// "Spesialepisodar"
  /// ```
  String get specials => """Spesialepisodar""";

  /// ```dart
  /// "Spel av sesongen"
  /// ```
  String get playSeason => """Spel av sesongen""";

  /// ```dart
  /// "Spel av alle"
  /// ```
  String get playAll => """Spel av alle""";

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
  /// "Sett"
  /// ```
  String get watched => """Sett""";

  /// ```dart
  /// "Fullskjerm"
  /// ```
  String get fullscreen => """Fullskjerm""";

  /// ```dart
  /// "Gå ut av fullskjerm"
  /// ```
  String get exitFullscreen => """Gå ut av fullskjerm""";

  /// ```dart
  /// "Undertekstar"
  /// ```
  String get subtitles => """Undertekstar""";

  /// ```dart
  /// "Av"
  /// ```
  String get subtitlesOff => """Av""";

  /// ```dart
  /// "Videoar"
  /// ```
  String get tabVideos => """Videoar""";

  /// ```dart
  /// "YouTube"
  /// ```
  String get tabYouTube => """YouTube""";
}

class YoutubeMessagesNn extends YoutubeMessages {
  final MessagesNn _parent;
  const YoutubeMessagesNn(this._parent) : super(_parent);

  /// ```dart
  /// "Alle videoar"
  /// ```
  String get allVideos => """Alle videoar""";

  /// ```dart
  /// "Ingen YouTube-videoar enno"
  /// ```
  String get emptyTitle => """Ingen YouTube-videoar enno""";

  /// ```dart
  /// "Lim inn ei lenkje til ein YouTube-video for å leggja han til, eller til ein kanal for å følgja han og få dei nye videoane hans. Dei spelar her, i YouTube sin eigen spelar."
  /// ```
  String get emptyBody =>
      """Lim inn ei lenkje til ein YouTube-video for å leggja han til, eller til ein kanal for å følgja han og få dei nye videoane hans. Dei spelar her, i YouTube sin eigen spelar.""";

  /// ```dart
  /// "Klarte ikkje å lasta YouTube-videoane dine"
  /// ```
  String get loadFailed => """Klarte ikkje å lasta YouTube-videoane dine""";

  /// ```dart
  /// "Ny"
  /// ```
  String get newBadge => """Ny""";

  /// ```dart
  /// "Kanalar"
  /// ```
  String get channels => """Kanalar""";

  /// ```dart
  /// "Ingen kanalar enno"
  /// ```
  String get noChannelsTitle => """Ingen kanalar enno""";

  /// ```dart
  /// "Legg til lenkja til ein kanal for å følgja han og få dei nye videoane hans."
  /// ```
  String get noChannelsBody =>
      """Legg til lenkja til ein kanal for å følgja han og få dei nye videoane hans.""";

  /// ```dart
  /// "Legg til ein video eller kanal"
  /// ```
  String get add => """Legg til ein video eller kanal""";

  /// ```dart
  /// "Lenkje til YouTube-video eller -kanal"
  /// ```
  String get linkLabel => """Lenkje til YouTube-video eller -kanal""";

  /// ```dart
  /// "https://www.youtube.com/…"
  /// ```
  String get linkHint => """https://www.youtube.com/…""";

  /// ```dart
  /// "Legg til video"
  /// ```
  String get addVideo => """Legg til video""";

  /// ```dart
  /// "Følg kanal"
  /// ```
  String get followChannel => """Følg kanal""";

  /// ```dart
  /// "La til «${title}»"
  /// ```
  String added(String title) => """La til «${title}»""";

  /// ```dart
  /// "Følgjer ${channel}"
  /// ```
  String followingChannel(String channel) => """Følgjer ${channel}""";

  /// ```dart
  /// "Klarte ikkje å leggja til videoen"
  /// ```
  String get addFailed => """Klarte ikkje å leggja til videoen""";

  /// ```dart
  /// "Klarte ikkje å følgja kanalen"
  /// ```
  String get followFailed => """Klarte ikkje å følgja kanalen""";

  /// ```dart
  /// "Det er ikkje ei lenkje til ein YouTube-video eller -kanal"
  /// ```
  String get notYouTube =>
      """Det er ikkje ei lenkje til ein YouTube-video eller -kanal""";

  /// ```dart
  /// "Sjå etter nye videoar på kanalane"
  /// ```
  String get checkChannels => """Sjå etter nye videoar på kanalane""";

  /// ```dart
  /// "${_plural(count, one: '1 ny video', many: '${count} nye videoar')}"
  /// ```
  String newVideos(int count) =>
      """${_plural(count, one: '1 ny video', many: '${count} nye videoar')}""";

  /// ```dart
  /// "Ingen nye videoar"
  /// ```
  String get noNewVideos => """Ingen nye videoar""";

  /// ```dart
  /// "Klarte ikkje å sjekka kanalane"
  /// ```
  String get checkFailed => """Klarte ikkje å sjekka kanalane""";

  /// ```dart
  /// "Varsle om nye videoar"
  /// ```
  String get notify => """Varsle om nye videoar""";

  /// ```dart
  /// "Klarte ikkje å endra varsla for denne kanalen"
  /// ```
  String get notifyFailed =>
      """Klarte ikkje å endra varsla for denne kanalen""";

  /// ```dart
  /// "Slutt å følgja"
  /// ```
  String get unfollow => """Slutt å følgja""";

  /// ```dart
  /// "Slutta å følgja ${channel}?"
  /// ```
  String unfollowTitle(String channel) => """Slutta å følgja ${channel}?""";

  /// ```dart
  /// "Videoane hans forsvinn òg, bortsett frå dei som er i ei speleliste."
  /// ```
  String get unfollowBody =>
      """Videoane hans forsvinn òg, bortsett frå dei som er i ei speleliste.""";

  /// ```dart
  /// "Klarte ikkje å slutta å følgja kanalen"
  /// ```
  String get unfollowFailed => """Klarte ikkje å slutta å følgja kanalen""";

  /// ```dart
  /// "Opne på YouTube"
  /// ```
  String get openOnYouTube => """Opne på YouTube""";

  /// ```dart
  /// "Fjern"
  /// ```
  String get remove => """Fjern""";

  /// ```dart
  /// "Klarte ikkje å fjerna videoen"
  /// ```
  String get removeFailed => """Klarte ikkje å fjerna videoen""";

  /// ```dart
  /// "Klarte ikkje å lesa denne kanalen: ${error}"
  /// ```
  String channelProblem(String error) =>
      """Klarte ikkje å lesa denne kanalen: ${error}""";

  /// ```dart
  /// "YouTube-videoar kan ikkje lastast ned"
  /// ```
  String get notDownloadable => """YouTube-videoar kan ikkje lastast ned""";

  /// ```dart
  /// "På denne datamaskina opnar YouTube-videoar seg i nettlesaren"
  /// ```
  String get opensInBrowser =>
      """På denne datamaskina opnar YouTube-videoar seg i nettlesaren""";

  /// ```dart
  /// "Om YouTube i Jukebox"
  /// ```
  String get about => """Om YouTube i Jukebox""";

  /// ```dart
  /// "Videoar spelar i YouTube sin eigen spelar, med YouTube sine kontrollar. Dei stoppar når du går ut av appen, og kan ikkje lastast ned eller strøymast til ei anna eining."
  /// ```
  String get aboutPlayer =>
      """Videoar spelar i YouTube sin eigen spelar, med YouTube sine kontrollar. Dei stoppar når du går ut av appen, og kan ikkje lastast ned eller strøymast til ei anna eining.""";

  /// ```dart
  /// "Når du går ut av appen, held videoen fram i bilete-i-bilete."
  /// ```
  String get aboutPip =>
      """Når du går ut av appen, held videoen fram i bilete-i-bilete.""";

  /// ```dart
  /// "På iPhone og iPad har YouTube-videoar ikkje bilete-i-bilete."
  /// ```
  String get aboutNoPip =>
      """På iPhone og iPad har YouTube-videoar ikkje bilete-i-bilete.""";

  /// ```dart
  /// "På denne datamaskina opnar YouTube-videoar seg i nettlesaren."
  /// ```
  String get aboutBrowser =>
      """På denne datamaskina opnar YouTube-videoar seg i nettlesaren.""";

  /// ```dart
  /// "Dette er ikkje ein gyldig YouTube-video"
  /// ```
  String get errorInvalid => """Dette er ikkje ein gyldig YouTube-video""";

  /// ```dart
  /// "YouTube sin spelar kan ikkje spela denne videoen her"
  /// ```
  String get errorPlayer =>
      """YouTube sin spelar kan ikkje spela denne videoen her""";

  /// ```dart
  /// "Denne videoen er privat eller ikkje lenger på YouTube"
  /// ```
  String get errorGone =>
      """Denne videoen er privat eller ikkje lenger på YouTube""";

  /// ```dart
  /// "Denne videoen kan ikkje spelast utanfor YouTube"
  /// ```
  String get errorEmbedding =>
      """Denne videoen kan ikkje spelast utanfor YouTube""";

  /// ```dart
  /// "YouTube klarte ikkje å spela denne videoen"
  /// ```
  String get errorOther => """YouTube klarte ikkje å spela denne videoen""";

  /// ```dart
  /// "Lukk videoen"
  /// ```
  String get closePlayer => """Lukk videoen""";
}

class PlaylistsMessagesNn extends PlaylistsMessages {
  final MessagesNn _parent;
  const PlaylistsMessagesNn(this._parent) : super(_parent);

  /// ```dart
  /// "Speleliste dine"
  /// ```
  String get yours => """Speleliste dine""";

  /// ```dart
  /// "Delte med deg"
  /// ```
  String get sharedWithYou => """Delte med deg""";

  /// ```dart
  /// "Ingen spelelister enno"
  /// ```
  String get emptyTitle => """Ingen spelelister enno""";

  /// ```dart
  /// "Lag ei her, eller bruk «Legg til i speleliste…» på ein song, eit album, ein episode eller eit lydbokkapittel."
  /// ```
  String get emptyBody =>
      """Lag ei her, eller bruk «Legg til i speleliste…» på ein song, eit album, ein episode eller eit lydbokkapittel.""";

  /// ```dart
  /// "Klarte ikkje å laste speleliste dine"
  /// ```
  String get loadFailed => """Klarte ikkje å laste speleliste dine""";

  /// ```dart
  /// "Klarte ikkje å laste denne spelelista"
  /// ```
  String get playlistLoadFailed => """Klarte ikkje å laste denne spelelista""";

  /// ```dart
  /// "Ny speleliste"
  /// ```
  String get newPlaylist => """Ny speleliste""";

  /// ```dart
  /// "Namn"
  /// ```
  String get name => """Namn""";

  /// ```dart
  /// "Lag"
  /// ```
  String get create => """Lag""";

  /// ```dart
  /// "Endre namn"
  /// ```
  String get rename => """Endre namn""";

  /// ```dart
  /// "Endre namn på spelelista"
  /// ```
  String get renameTitle => """Endre namn på spelelista""";

  /// ```dart
  /// "Rediger skildringa"
  /// ```
  String get editDescription => """Rediger skildringa""";

  /// ```dart
  /// "Skildring"
  /// ```
  String get description => """Skildring""";

  /// ```dart
  /// "Lagre"
  /// ```
  String get save => """Lagre""";

  /// ```dart
  /// "Slett spelelista"
  /// ```
  String get delete => """Slett spelelista""";

  /// ```dart
  /// "Slette «${name}»?"
  /// ```
  String deleteTitle(String name) => """Slette «${name}»?""";

  /// ```dart
  /// "Innhaldet blir verande i biblioteket ditt."
  /// ```
  String get deleteBody => """Innhaldet blir verande i biblioteket ditt.""";

  /// ```dart
  /// "Slett"
  /// ```
  String get deleteConfirm => """Slett""";

  /// ```dart
  /// "«${name}» sletta"
  /// ```
  String deleted(String name) => """«${name}» sletta""";

  /// ```dart
  /// "«${name}» laga"
  /// ```
  String created(String name) => """«${name}» laga""";

  /// ```dart
  /// "Smart speleliste"
  /// ```
  String get smart => """Smart speleliste""";

  /// ```dart
  /// "Reglane vel kva ho inneheld. Rediger reglane på nettet."
  /// ```
  String get smartNote =>
      """Reglane vel kva ho inneheld. Rediger reglane på nettet.""";

  /// ```dart
  /// "Delt av ${owner}"
  /// ```
  String sharedBy(String owner) => """Delt av ${owner}""";

  /// ```dart
  /// "Berre eigaren kan endre ho."
  /// ```
  String get readOnly => """Berre eigaren kan endre ho.""";

  /// ```dart
  /// "${_plural(count, one: '1 element', many: '${count} element')}"
  /// ```
  String itemCount(int count) =>
      """${_plural(count, one: '1 element', many: '${count} element')}""";

  /// ```dart
  /// "Hald fram"
  /// ```
  String get continuePlaying => """Hald fram""";

  /// ```dart
  /// "Frå starten"
  /// ```
  String get fromStart => """Frå starten""";

  /// ```dart
  /// "Ingenting her enno"
  /// ```
  String get nothingHere => """Ingenting her enno""";

  /// ```dart
  /// "Bruk «Legg til i speleliste…» på ein song, eit album, ein episode eller eit lydbokkapittel."
  /// ```
  String get nothingHereBody =>
      """Bruk «Legg til i speleliste…» på ein song, eit album, ein episode eller eit lydbokkapittel.""";

  /// ```dart
  /// "Ingenting i denne spelelista kan spelast i appen"
  /// ```
  String get nothingPlayable =>
      """Ingenting i denne spelelista kan spelast i appen""";

  /// ```dart
  /// "Kan spelast på nettet"
  /// ```
  String get playsOnWeb => """Kan spelast på nettet""";

  /// ```dart
  /// "Ikkje lenger tilgjengeleg"
  /// ```
  String get unavailable => """Ikkje lenger tilgjengeleg""";

  /// ```dart
  /// "Song"
  /// ```
  String get kindTrack => """Song""";

  /// ```dart
  /// "Podkastepisode"
  /// ```
  String get kindEpisode => """Podkastepisode""";

  /// ```dart
  /// "Video"
  /// ```
  String get kindVideo => """Video""";

  /// ```dart
  /// "YouTube"
  /// ```
  String get kindYouTube => """YouTube""";

  /// ```dart
  /// "Radiostasjon"
  /// ```
  String get kindRadio => """Radiostasjon""";

  /// ```dart
  /// "Lydbokkapittel"
  /// ```
  String get kindChapter => """Lydbokkapittel""";

  /// ```dart
  /// "Legg til i speleliste…"
  /// ```
  String get addToPlaylist => """Legg til i speleliste…""";

  /// ```dart
  /// "Du har ingen spelelister å legge til i."
  /// ```
  String get noPlaylists => """Du har ingen spelelister å legge til i.""";

  /// ```dart
  /// "${_plural(count, one: 'La 1 element til i «${name}»', many: 'La ${count} element til i «${name}»')}"
  /// ```
  String addedTo(int count, String name) =>
      """${_plural(count, one: 'La 1 element til i «${name}»', many: 'La ${count} element til i «${name}»')}""";

  /// ```dart
  /// "Ingenting kunne leggjast til"
  /// ```
  String get nothingAdded => """Ingenting kunne leggjast til""";

  /// ```dart
  /// "Klarte ikkje å legge til i spelelista"
  /// ```
  String get addFailed => """Klarte ikkje å legge til i spelelista""";

  /// ```dart
  /// "Klarte ikkje å lage spelelista"
  /// ```
  String get createFailed => """Klarte ikkje å lage spelelista""";

  /// ```dart
  /// "Klarte ikkje å lagre spelelista"
  /// ```
  String get saveFailed => """Klarte ikkje å lagre spelelista""";

  /// ```dart
  /// "Klarte ikkje å slette spelelista"
  /// ```
  String get deleteFailed => """Klarte ikkje å slette spelelista""";

  /// ```dart
  /// "Fjern frå spelelista"
  /// ```
  String get remove => """Fjern frå spelelista""";

  /// ```dart
  /// "Fjerna frå spelelista"
  /// ```
  String get removed => """Fjerna frå spelelista""";

  /// ```dart
  /// "Klarte ikkje å fjerne det"
  /// ```
  String get removeFailed => """Klarte ikkje å fjerne det""";

  /// ```dart
  /// "Klarte ikkje å flytte det"
  /// ```
  String get moveFailed => """Klarte ikkje å flytte det""";

  /// ```dart
  /// "Dra for å endre rekkjefølgja"
  /// ```
  String get dragToReorder => """Dra for å endre rekkjefølgja""";
}

class PlayerMessagesNn extends PlayerMessages {
  final MessagesNn _parent;
  const PlayerMessagesNn(this._parent) : super(_parent);

  /// ```dart
  /// "Avspeling"
  /// ```
  String get notificationChannel => """Avspeling""";

  /// ```dart
  /// "Spelar no"
  /// ```
  String get nowPlaying => """Spelar no""";

  /// ```dart
  /// "Spelar"
  /// ```
  String get miniPlayer => """Spelar""";

  /// ```dart
  /// "Spelar"
  /// ```
  String get playing => """Spelar""";

  /// ```dart
  /// "Pausa"
  /// ```
  String get paused => """Pausa""";

  /// ```dart
  /// "Spel av"
  /// ```
  String get play => """Spel av""";

  /// ```dart
  /// "Pause"
  /// ```
  String get pause => """Pause""";

  /// ```dart
  /// "Hald fram"
  /// ```
  String get resume => """Hald fram""";

  /// ```dart
  /// "Spel av som neste"
  /// ```
  String get playNext => """Spel av som neste""";

  /// ```dart
  /// "Legg til i køen"
  /// ```
  String get addToQueue => """Legg til i køen""";

  /// ```dart
  /// "Blir spela som neste"
  /// ```
  String get playingNext => """Blir spela som neste""";

  /// ```dart
  /// "Lagt til i køen"
  /// ```
  String get addedToQueue => """Lagt til i køen""";

  /// ```dart
  /// "Allereie i køen"
  /// ```
  String get alreadyQueued => """Allereie i køen""";

  /// ```dart
  /// "Detaljar"
  /// ```
  String get details => """Detaljar""";

  /// ```dart
  /// "Fleire handlingar"
  /// ```
  String get moreActions => """Fleire handlingar""";

  /// ```dart
  /// "Førre"
  /// ```
  String get previous => """Førre""";

  /// ```dart
  /// "Neste"
  /// ```
  String get next => """Neste""";

  /// ```dart
  /// "Volum"
  /// ```
  String get volume => """Volum""";

  /// ```dart
  /// "Slå av lyden"
  /// ```
  String get mute => """Slå av lyden""";

  /// ```dart
  /// "Slå på lyden"
  /// ```
  String get unmute => """Slå på lyden""";

  /// ```dart
  /// "${seconds} sekund tilbake"
  /// ```
  String skipBack(int seconds) => """${seconds} sekund tilbake""";

  /// ```dart
  /// "${seconds} sekund fram"
  /// ```
  String skipForward(int seconds) => """${seconds} sekund fram""";

  /// ```dart
  /// "Avspelingsfart"
  /// ```
  String get speed => """Avspelingsfart""";

  /// ```dart
  /// "Sovetidtakar"
  /// ```
  String get sleepTimer => """Sovetidtakar""";

  /// ```dart
  /// "${_plural(minutes, one: '1 minutt', many: '${minutes} minutt')}"
  /// ```
  String sleepMinutes(int minutes) =>
      """${_plural(minutes, one: '1 minutt', many: '${minutes} minutt')}""";

  /// ```dart
  /// "Slutten av episoden"
  /// ```
  String get sleepEndOfEpisode => """Slutten av episoden""";

  /// ```dart
  /// "Slutten av kapittelet"
  /// ```
  String get sleepEndOfChapter => """Slutten av kapittelet""";

  /// ```dart
  /// "Slutt"
  /// ```
  String get sleepEndOfEpisodeShort => """Slutt""";

  /// ```dart
  /// "Slå av"
  /// ```
  String get sleepOff => """Slå av""";

  /// ```dart
  /// "Kø"
  /// ```
  String get queue => """Kø""";

  /// ```dart
  /// "Info"
  /// ```
  String get info => """Info""";

  /// ```dart
  /// "Ingenting i køen."
  /// ```
  String get queueEmpty => """Ingenting i køen.""";

  /// ```dart
  /// "Endre rekkjefølgje"
  /// ```
  String get reorder => """Endre rekkjefølgje""";

  /// ```dart
  /// "Fjern frå køen"
  /// ```
  String get removeFromQueue => """Fjern frå køen""";

  /// ```dart
  /// "Lukk"
  /// ```
  String get close => """Lukk""";

  /// ```dart
  /// "Endre storleiken på panelet"
  /// ```
  String get resizePanel => """Endre storleiken på panelet""";

  /// ```dart
  /// "Kunne ikkje spele av denne episoden"
  /// ```
  String get playFailed => """Kunne ikkje spele av denne episoden""";

  /// ```dart
  /// "Stokk om"
  /// ```
  String get shuffle => """Stokk om""";

  /// ```dart
  /// "Stokking er på"
  /// ```
  String get shuffleOn => """Stokking er på""";

  /// ```dart
  /// "Gjenta"
  /// ```
  String get repeat => """Gjenta""";

  /// ```dart
  /// "Gjentaking er på"
  /// ```
  String get repeatOn => """Gjentaking er på""";

  /// ```dart
  /// "Songtekst"
  /// ```
  String get lyrics => """Songtekst""";

  /// ```dart
  /// "Ingen songtekst til denne songen"
  /// ```
  String get lyricsNone => """Ingen songtekst til denne songen""";

  /// ```dart
  /// "Songtekstar treng tenaren din"
  /// ```
  String get lyricsOffline => """Songtekstar treng tenaren din""";

  /// ```dart
  /// "Følg med"
  /// ```
  String get lyricsFollow => """Følg med""";

  /// ```dart
  /// "Direkte"
  /// ```
  String get live => """Direkte""";

  /// ```dart
  /// "Mista sambandet med kanalen"
  /// ```
  String get liveFailed => """Mista sambandet med kanalen""";

  /// ```dart
  /// "${name} er ikkje tilgjengeleg lenger"
  /// ```
  String liveGone(String name) => """${name} er ikkje tilgjengeleg lenger""";
}

class CastMessagesNn extends CastMessages {
  final MessagesNn _parent;
  const CastMessagesNn(this._parent) : super(_parent);

  /// ```dart
  /// "Cast"
  /// ```
  String get cast => """Cast""";

  /// ```dart
  /// "Cast til ei eining"
  /// ```
  String get pickerTitle => """Cast til ei eining""";

  /// ```dart
  /// "Castar til ${device}"
  /// ```
  String castingTo(String device) => """Castar til ${device}""";

  /// ```dart
  /// "Koplar til ${device}"
  /// ```
  String connectingTo(String device) => """Koplar til ${device}""";

  /// ```dart
  /// "På ${device}"
  /// ```
  String onDevice(String device) => """På ${device}""";

  /// ```dart
  /// "Ser etter einingar på nettverket ditt…"
  /// ```
  String get searching => """Ser etter einingar på nettverket ditt…""";

  /// ```dart
  /// "TV-en eller høgtalaren hentar lyden sjølv frå tenaren din. Han må vere på same nettverk som denne eininga, og ${host} må kunne nåast frå det nettverket."
  /// ```
  String requirements(String host) =>
      """TV-en eller høgtalaren hentar lyden sjølv frå tenaren din. Han må vere på same nettverk som denne eininga, og ${host} må kunne nåast frå det nettverket.""";

  /// ```dart
  /// "TV-en eller høgtalaren hentar lyden sjølv frå tenaren din. Han må vere på same nettverk som denne eininga, og tenaren din må kunne nåast frå det nettverket."
  /// ```
  String get requirementsNoHost =>
      """TV-en eller høgtalaren hentar lyden sjølv frå tenaren din. Han må vere på same nettverk som denne eininga, og tenaren din må kunne nåast frå det nettverket.""";

  /// ```dart
  /// "Stopp casting"
  /// ```
  String get stopCasting => """Stopp casting""";

  /// ```dart
  /// "Kan ikkje starte casting"
  /// ```
  String get cantStart => """Kan ikkje starte casting""";

  /// ```dart
  /// "YouTube-videoar kan ikkje castast"
  /// ```
  String get notForYouTube => """YouTube-videoar kan ikkje castast""";

  /// ```dart
  /// "Jukebox-tenaren din er for gammal til casting. Oppdater Jukebox på tenaren."
  /// ```
  String get errorServerTooOld =>
      """Jukebox-tenaren din er for gammal til casting. Oppdater Jukebox på tenaren.""";

  /// ```dart
  /// "Fekk ikkje lenkje til TV-en frå tenaren. Sjekk tilkoplinga og prøv igjen."
  /// ```
  String get errorLinkFailed =>
      """Fekk ikkje lenkje til TV-en frå tenaren. Sjekk tilkoplinga og prøv igjen.""";

  /// ```dart
  /// "TV-en kunne ikkje spele av episoden. Han når truleg ikkje ${host} frå nettverket sitt."
  /// ```
  String errorReceiverFailed(String host) =>
      """TV-en kunne ikkje spele av episoden. Han når truleg ikkje ${host} frå nettverket sitt.""";

  /// ```dart
  /// "TV-en kunne ikkje spele av episoden. Han når truleg ikkje tenaren din frå nettverket sitt."
  /// ```
  String get errorReceiverFailedNoHost =>
      """TV-en kunne ikkje spele av episoden. Han når truleg ikkje tenaren din frå nettverket sitt.""";

  /// ```dart
  /// "Kunne ikkje kople til ${device}."
  /// ```
  String errorConnectFailed(String device) =>
      """Kunne ikkje kople til ${device}.""";

  /// ```dart
  /// "Kunne ikkje kople til eininga."
  /// ```
  String get errorConnectFailedNoDevice => """Kunne ikkje kople til eininga.""";

  /// ```dart
  /// "Tilkoplinga til TV-en vart broten. Episoden er pausa på denne eininga."
  /// ```
  String get errorSessionDropped =>
      """Tilkoplinga til TV-en vart broten. Episoden er pausa på denne eininga.""";
}

class DownloadsMessagesNn extends DownloadsMessages {
  final MessagesNn _parent;
  const DownloadsMessagesNn(this._parent) : super(_parent);

  /// ```dart
  /// "Nedlastingar"
  /// ```
  String get title => """Nedlastingar""";

  /// ```dart
  /// "Last ned"
  /// ```
  String get download => """Last ned""";

  /// ```dart
  /// "Fjern nedlastinga"
  /// ```
  String get removeDownload => """Fjern nedlastinga""";

  /// ```dart
  /// "Avbryt nedlastinga"
  /// ```
  String get cancelDownload => """Avbryt nedlastinga""";

  /// ```dart
  /// "Prøv å laste ned på nytt"
  /// ```
  String get retryDownload => """Prøv å laste ned på nytt""";

  /// ```dart
  /// "Lasta ned"
  /// ```
  String get onDevice => """Lasta ned""";

  /// ```dart
  /// "Ventar på nedlasting"
  /// ```
  String get queued => """Ventar på nedlasting""";

  /// ```dart
  /// "Ventar på Wi-Fi"
  /// ```
  String get waitingForWifi => """Ventar på Wi-Fi""";

  /// ```dart
  /// "Nedlastinga feila"
  /// ```
  String get failed => """Nedlastinga feila""";

  /// ```dart
  /// "${percent} %"
  /// ```
  String percent(int percent) => """${percent} %""";

  /// ```dart
  /// "Lastar ned"
  /// ```
  String get started => """Lastar ned""";

  /// ```dart
  /// "Nedlastinga er fjerna"
  /// ```
  String get removed => """Nedlastinga er fjerna""";

  /// ```dart
  /// "${size} brukt på denne eininga"
  /// ```
  String storageUsed(String size) => """${size} brukt på denne eininga""";

  /// ```dart
  /// "${size} kB"
  /// ```
  String sizeKilobytes(String size) => """${size} kB""";

  /// ```dart
  /// "${size} MB"
  /// ```
  String sizeMegabytes(String size) => """${size} MB""";

  /// ```dart
  /// "${size} GB"
  /// ```
  String sizeGigabytes(String size) => """${size} GB""";

  /// ```dart
  /// "Ingen nedlastingar"
  /// ```
  String get emptyTitle => """Ingen nedlastingar""";

  /// ```dart
  /// "Last ned episodar og lydbøker for å lytte utan samband."
  /// ```
  String get emptyBody =>
      """Last ned episodar og lydbøker for å lytte utan samband.""";

  /// ```dart
  /// "Lastar ned"
  /// ```
  String get inProgress => """Lastar ned""";

  /// ```dart
  /// "På denne eininga"
  /// ```
  String get onThisDevice => """På denne eininga""";

  /// ```dart
  /// "Slett det du har lytta ferdig til"
  /// ```
  String get deletePlayed => """Slett det du har lytta ferdig til""";

  /// ```dart
  /// "Slett alle"
  /// ```
  String get deleteAll => """Slett alle""";

  /// ```dart
  /// "Slett"
  /// ```
  String get delete => """Slett""";

  /// ```dart
  /// "Slette denne nedlastinga?"
  /// ```
  String get deleteOneTitle => """Slette denne nedlastinga?""";

  /// ```dart
  /// "Episoden blir verande på tenaren din, og du kan laste han ned på nytt."
  /// ```
  String get deleteOneBody =>
      """Episoden blir verande på tenaren din, og du kan laste han ned på nytt.""";

  /// ```dart
  /// "Lydboka blir verande på tenaren din, og du kan laste ho ned på nytt."
  /// ```
  String get deleteBookBody =>
      """Lydboka blir verande på tenaren din, og du kan laste ho ned på nytt.""";

  /// ```dart
  /// "Slette det du har lytta ferdig til?"
  /// ```
  String get deletePlayedTitle => """Slette det du har lytta ferdig til?""";

  /// ```dart
  /// "${_plural(count, one: '1 episode eller lydbok du har lytta ferdig til blir sletta frå denne eininga.', many: '${count} episodar og lydbøker du har lytta ferdig til blir sletta frå denne eininga.')}"
  /// ```
  String deletePlayedBody(int count) =>
      """${_plural(count, one: '1 episode eller lydbok du har lytta ferdig til blir sletta frå denne eininga.', many: '${count} episodar og lydbøker du har lytta ferdig til blir sletta frå denne eininga.')}""";

  /// ```dart
  /// "Slette alle nedlastingar?"
  /// ```
  String get deleteAllTitle => """Slette alle nedlastingar?""";

  /// ```dart
  /// "Alle nedlasta episodar og lydbøker blir sletta frå denne eininga. Dei blir verande på tenaren din."
  /// ```
  String get deleteAllBody =>
      """Alle nedlasta episodar og lydbøker blir sletta frå denne eininga. Dei blir verande på tenaren din.""";

  /// ```dart
  /// "Ingenting du har lytta ferdig til å slette"
  /// ```
  String get nothingPlayed => """Ingenting du har lytta ferdig til å slette""";

  /// ```dart
  /// "Nedlastingane dine"
  /// ```
  String get offlineDownloads => """Nedlastingane dine""";

  /// ```dart
  /// "Last ned over mobildata"
  /// ```
  String get overMobileData => """Last ned over mobildata""";

  /// ```dart
  /// "Når dette er av, ventar nedlastingar på Wi-Fi."
  /// ```
  String get overMobileDataBody =>
      """Når dette er av, ventar nedlastingar på Wi-Fi.""";

  /// ```dart
  /// "Lastar ned for lytting utan samband"
  /// ```
  String get notificationRunning => """Lastar ned for lytting utan samband""";

  /// ```dart
  /// "${done} av ${total} filer"
  /// ```
  String filesDone(int done, int total) => """${done} av ${total} filer""";

  /// ```dart
  /// "${_plural(count, one: '1 fil vart ikkje lasta ned', many: '${count} filer vart ikkje lasta ned')}"
  /// ```
  String filesFailed(int count) =>
      """${_plural(count, one: '1 fil vart ikkje lasta ned', many: '${count} filer vart ikkje lasta ned')}""";

  /// ```dart
  /// "Fil ${number}"
  /// ```
  String fileNumber(int number) => """Fil ${number}""";
}

class OnboardingMessagesNn extends OnboardingMessages {
  final MessagesNn _parent;
  const OnboardingMessagesNn(this._parent) : super(_parent);

  /// ```dart
  /// "Neste"
  /// ```
  String get next => """Neste""";

  /// ```dart
  /// "Tilbake"
  /// ```
  String get back => """Tilbake""";

  /// ```dart
  /// "Hopp over"
  /// ```
  String get skip => """Hopp over""";

  /// ```dart
  /// "Steg ${current} av ${total}"
  /// ```
  String stepLabel(int current, int total) => """Steg ${current} av ${total}""";

  /// ```dart
  /// "Kva er nytt"
  /// ```
  String get welcomeUpdateTitle => """Kva er nytt""";

  /// ```dart
  /// "* Krev Jukebox for Nextcloud v${version}+"
  /// ```
  String serverRequirementNote(String version) =>
      """* Krev Jukebox for Nextcloud v${version}+""";
  DevOnboardingMessagesNn get dev => DevOnboardingMessagesNn(this);
}

class DevOnboardingMessagesNn extends DevOnboardingMessages {
  final OnboardingMessagesNn _parent;
  const DevOnboardingMessagesNn(this._parent) : super(_parent);

  /// ```dart
  /// "Tving alle funksjonar på"
  /// ```
  String get forceAllFeatures => """Tving alle funksjonar på""";
}

class NotificationsIntroMessagesNn extends NotificationsIntroMessages {
  final MessagesNn _parent;
  const NotificationsIntroMessagesNn(this._parent) : super(_parent);

  /// ```dart
  /// "Hald deg oppdatert"
  /// ```
  String get title => """Hald deg oppdatert""";

  /// ```dart
  /// "Jukebox kan varsle deg om aktivitet på Nextcloud-kontoen din. Varsla vert henta frå din eigen Nextcloud-tenar — ingenting går gjennom Google eller tredjepartar."
  /// ```
  String get body =>
      """Jukebox kan varsle deg om aktivitet på Nextcloud-kontoen din. Varsla vert henta frå din eigen Nextcloud-tenar — ingenting går gjennom Google eller tredjepartar.""";

  /// ```dart
  /// "Varsel om aktivitet"
  /// ```
  String get bullet1 => """Varsel om aktivitet""";

  /// ```dart
  /// "Henta direkte frå tenaren"
  /// ```
  String get bullet2 => """Henta direkte frå tenaren""";

  /// ```dart
  /// "Fungerer sjølv om appen er lukka"
  /// ```
  String get bullet3 => """Fungerer sjølv om appen er lukka""";

  /// ```dart
  /// "Slå på varslingar"
  /// ```
  String get enableButton => """Slå på varslingar""";

  /// ```dart
  /// "Ikkje no"
  /// ```
  String get skipButton => """Ikkje no""";

  /// ```dart
  /// "Tilgang nekta"
  /// ```
  String get permissionDeniedTitle => """Tilgang nekta""";

  /// ```dart
  /// "Du kan slå på varslingar seinare i innstillingane til appen. Om eininga di blokkerer varslingane må du endre det i innstillingane til eininga di."
  /// ```
  String get permissionDeniedBody =>
      """Du kan slå på varslingar seinare i innstillingane til appen. Om eininga di blokkerer varslingane må du endre det i innstillingane til eininga di.""";

  /// ```dart
  /// "Ok"
  /// ```
  String get ok => """Ok""";
}

class AboutMessagesNn extends AboutMessages {
  final MessagesNn _parent;
  const AboutMessagesNn(this._parent) : super(_parent);

  /// ```dart
  /// "Om"
  /// ```
  String get title => """Om""";

  /// ```dart
  /// "Utviklar"
  /// ```
  String get developer => """Utviklar""";

  /// ```dart
  /// "Kva er nytt"
  /// ```
  String get whatsNew => """Kva er nytt""";

  /// ```dart
  /// "Kjeldekode"
  /// ```
  String get repository => """Kjeldekode""";

  /// ```dart
  /// "Nextcloud-app"
  /// ```
  String get nextcloudApp => """Nextcloud-app""";

  /// ```dart
  /// "Personvern"
  /// ```
  String get privacyPolicy => """Personvern""";

  /// ```dart
  /// "Tilbakemelding og problemrapportar"
  /// ```
  String get feedback => """Tilbakemelding og problemrapportar""";

  /// ```dart
  /// "Nextcloud tenar"
  /// ```
  String get serverVersion => """Nextcloud tenar""";

  /// ```dart
  /// "Jukebox på tenar"
  /// ```
  String get jukeboxServerVersion => """Jukebox på tenar""";

  /// ```dart
  /// "Ukjend"
  /// ```
  String get versionUnknown => """Ukjend""";

  /// ```dart
  /// "Kjøp ein kaffi"
  /// ```
  String get buyMeACoffee => """Kjøp ein kaffi""";
}

class SettingsMessagesNn extends SettingsMessages {
  final MessagesNn _parent;
  const SettingsMessagesNn(this._parent) : super(_parent);

  /// ```dart
  /// "Innstillingar"
  /// ```
  String get title => """Innstillingar""";

  /// ```dart
  /// "Søk i innstillingane"
  /// ```
  String get searchHint => """Søk i innstillingane""";

  /// ```dart
  /// "Ingen innstillingar passar til søket."
  /// ```
  String get searchEmpty => """Ingen innstillingar passar til søket.""";

  /// ```dart
  /// "Generelt"
  /// ```
  String get generalSection => """Generelt""";

  /// ```dart
  /// "Språk, tema og fargar"
  /// ```
  String get generalSectionBody => """Språk, tema og fargar""";

  /// ```dart
  /// "Språk"
  /// ```
  String get language => """Språk""";

  /// ```dart
  /// "Systemstandard"
  /// ```
  String get systemLanguage => """Systemstandard""";

  /// ```dart
  /// "Drakt"
  /// ```
  String get theme => """Drakt""";
  ThemeNamesSettingsMessagesNn get themeNames =>
      ThemeNamesSettingsMessagesNn(this);

  /// ```dart
  /// "Bruk Nextcloud-temafarge"
  /// ```
  String get useServerThemeColor => """Bruk Nextcloud-temafarge""";

  /// ```dart
  /// "Fargelegg appen med temafargen til Nextcloud-brukaren din. Slå av for å bruke appen sine eigne fargar."
  /// ```
  String get useServerThemeColorBody =>
      """Fargelegg appen med temafargen til Nextcloud-brukaren din. Slå av for å bruke appen sine eigne fargar.""";

  /// ```dart
  /// "Navigasjon"
  /// ```
  String get navigation => """Navigasjon""";

  /// ```dart
  /// "Kva for seksjonar som visest, og i kva rekkjefølgje"
  /// ```
  String get navigationBody =>
      """Kva for seksjonar som visest, og i kva rekkjefølgje""";

  /// ```dart
  /// "Dra for å endre rekkjefølgja. Den første seksjonen opnar når appen startar."
  /// ```
  String get navigationHint =>
      """Dra for å endre rekkjefølgja. Den første seksjonen opnar når appen startar.""";

  /// ```dart
  /// "Minst éin seksjon blir verande synleg"
  /// ```
  String get navigationLastSection =>
      """Minst éin seksjon blir verande synleg""";

  /// ```dart
  /// "Varsel"
  /// ```
  String get notificationsSection => """Varsel""";

  /// ```dart
  /// "Varsel og kor ofte det blir sett etter aktivitet"
  /// ```
  String get notificationsSectionBody =>
      """Varsel og kor ofte det blir sett etter aktivitet""";

  /// ```dart
  /// "Slå på varsel"
  /// ```
  String get enableNotifications => """Slå på varsel""";

  /// ```dart
  /// "Vis varsel om aktivitet på Nextcloud-kontoen din."
  /// ```
  String get enableNotificationsBody =>
      """Vis varsel om aktivitet på Nextcloud-kontoen din.""";

  /// ```dart
  /// "Sjå etter ny aktivitet"
  /// ```
  String get pollInterval => """Sjå etter ny aktivitet""";

  /// ```dart
  /// "Kvart 15. minutt"
  /// ```
  String get pollInterval15m => """Kvart 15. minutt""";

  /// ```dart
  /// "Kvart 30. minutt"
  /// ```
  String get pollInterval30m => """Kvart 30. minutt""";

  /// ```dart
  /// "Kvar time"
  /// ```
  String get pollInterval1h => """Kvar time""";

  /// ```dart
  /// "Kvart 2. time"
  /// ```
  String get pollInterval2h => """Kvart 2. time""";

  /// ```dart
  /// "Kvart 6. time"
  /// ```
  String get pollInterval6h => """Kvart 6. time""";

  /// ```dart
  /// "Tilgang til å sende varslar vart ikkje gitt. Slå det på i systeminnstillingane."
  /// ```
  String get permissionDenied =>
      """Tilgang til å sende varslar vart ikkje gitt. Slå det på i systeminnstillingane.""";

  /// ```dart
  /// "Levering"
  /// ```
  String get delivery => """Levering""";

  /// ```dart
  /// "Faste kontrollar"
  /// ```
  String get deliveryPolling => """Faste kontrollar""";

  /// ```dart
  /// "UnifiedPush"
  /// ```
  String get deliveryUnifiedPush => """UnifiedPush""";

  /// ```dart
  /// "Jukebox ser etter ny aktivitet på tenaren din med faste mellomrom."
  /// ```
  String get deliveryPollingBody =>
      """Jukebox ser etter ny aktivitet på tenaren din med faste mellomrom.""";

  /// ```dart
  /// "Koplar til gjennom ${distributor}…"
  /// ```
  String deliveryConnecting(String distributor) =>
      """Koplar til gjennom ${distributor}…""";

  /// ```dart
  /// "Varslar kjem med ein gong gjennom ${distributor}."
  /// ```
  String deliveryActive(String distributor) =>
      """Varslar kjem med ein gong gjennom ${distributor}.""";

  /// ```dart
  /// "Ingen UnifiedPush-distributør er tilgjengeleg. Jukebox ser etter med faste mellomrom til ein er sett opp."
  /// ```
  String get deliveryNoDistributor =>
      """Ingen UnifiedPush-distributør er tilgjengeleg. Jukebox ser etter med faste mellomrom til ein er sett opp.""";

  /// ```dart
  /// "Tenaren din tek ikkje imot web push. Jukebox ser etter med faste mellomrom i staden."
  /// ```
  String get deliveryServerUnsupported =>
      """Tenaren din tek ikkje imot web push. Jukebox ser etter med faste mellomrom i staden.""";

  /// ```dart
  /// "Klarte ikkje å abonnere på push-varslar. Jukebox ser etter med faste mellomrom i staden."
  /// ```
  String get deliveryFailed =>
      """Klarte ikkje å abonnere på push-varslar. Jukebox ser etter med faste mellomrom i staden.""";

  /// ```dart
  /// "Installer ein distributør"
  /// ```
  String get noDistributorTitle => """Installer ein distributør""";

  /// ```dart
  /// "UnifiedPush leverer varslar gjennom ein eigen distributør-app, som ntfy, NextPush eller Sunup. Installer ein, og vel UnifiedPush på nytt."
  /// ```
  String get noDistributorBody =>
      """UnifiedPush leverer varslar gjennom ein eigen distributør-app, som ntfy, NextPush eller Sunup. Installer ein, og vel UnifiedPush på nytt.""";

  /// ```dart
  /// "Vel ein distributør"
  /// ```
  String get chooseDistributor => """Vel ein distributør""";

  /// ```dart
  /// "Les meir"
  /// ```
  String get learnMore => """Les meir""";

  /// ```dart
  /// "Tenaren din tek ikkje imot web push. Han treng Nextcloud 34 eller nyare, med web push tillate under Administrasjonsinnstillingar → Varslar."
  /// ```
  String get serverNoWebPush =>
      """Tenaren din tek ikkje imot web push. Han treng Nextcloud 34 eller nyare, med web push tillate under Administrasjonsinnstillingar → Varslar.""";

  /// ```dart
  /// "Dette tek lengre tid enn vanleg. Sjå til at ${distributor} køyrer og er kopla til tenaren sin."
  /// ```
  String connectingSlow(String distributor) =>
      """Dette tek lengre tid enn vanleg. Sjå til at ${distributor} køyrer og er kopla til tenaren sin.""";

  /// ```dart
  /// "Augneblinksvarsel er slått på."
  /// ```
  String get deliveryEnabled => """Augneblinksvarsel er slått på.""";

  /// ```dart
  /// "Set opp UnifiedPush"
  /// ```
  String get pushSetup => """Set opp UnifiedPush""";

  /// ```dart
  /// "Kva augneblinksvarsel treng"
  /// ```
  String get pushSetupSubtitle => """Kva augneblinksvarsel treng""";

  /// ```dart
  /// "Installer ein UnifiedPush-distributør, som ntfy, NextPush eller Sunup."
  /// ```
  String get pushSetupStep1 =>
      """Installer ein UnifiedPush-distributør, som ntfy, NextPush eller Sunup.""";

  /// ```dart
  /// "Tenaren treng Nextcloud 34 eller nyare, med web push tillate av ein administrator under Administrasjonsinnstillingar → Varslar."
  /// ```
  String get pushSetupStep2 =>
      """Tenaren treng Nextcloud 34 eller nyare, med web push tillate av ein administrator under Administrasjonsinnstillingar → Varslar.""";

  /// ```dart
  /// "Vel UnifiedPush under Levering, og vel så distributøren din."
  /// ```
  String get pushSetupStep3 =>
      """Vel UnifiedPush under Levering, og vel så distributøren din.""";

  /// ```dart
  /// "Jukebox held fram med å sjekke etter tidsplan til tenaren stadfestar abonnementet."
  /// ```
  String get pushSetupNote =>
      """Jukebox held fram med å sjekke etter tidsplan til tenaren stadfestar abonnementet.""";

  /// ```dart
  /// "Kople til ei Wear OS-klokke og logg henne inn"
  /// ```
  String get watchSubtitle =>
      """Kople til ei Wear OS-klokke og logg henne inn""";
  DiagnosticsSettingsMessagesNn get diagnostics =>
      DiagnosticsSettingsMessagesNn(this);
}

class ThemeNamesSettingsMessagesNn extends ThemeNamesSettingsMessages {
  final SettingsMessagesNn _parent;
  const ThemeNamesSettingsMessagesNn(this._parent) : super(_parent);

  /// ```dart
  /// "Systemstandard"
  /// ```
  String get system => """Systemstandard""";

  /// ```dart
  /// "Lys"
  /// ```
  String get light => """Lys""";

  /// ```dart
  /// "Mørk"
  /// ```
  String get dark => """Mørk""";
}

class DiagnosticsSettingsMessagesNn extends DiagnosticsSettingsMessages {
  final SettingsMessagesNn _parent;
  const DiagnosticsSettingsMessagesNn(this._parent) : super(_parent);

  /// ```dart
  /// "Diagnoselogg"
  /// ```
  String get title => """Diagnoselogg""";

  /// ```dart
  /// "Sjå og del ein anonymisert logg for feilrapportar"
  /// ```
  String get subtitle =>
      """Sjå og del ein anonymisert logg for feilrapportar""";

  /// ```dart
  /// "Jukebox held ein kort logg over førespurnader, synkronisering og feil på denne eininga. Tenaradresser, brukarnamn, passord og token vert maskerte, og innhaldet i biblioteket ditt vert aldri registrert. Del han når du melder frå om eit problem."
  /// ```
  String get body =>
      """Jukebox held ein kort logg over førespurnader, synkronisering og feil på denne eininga. Tenaradresser, brukarnamn, passord og token vert maskerte, og innhaldet i biblioteket ditt vert aldri registrert. Del han når du melder frå om eit problem.""";

  /// ```dart
  /// "Denne eininga"
  /// ```
  String get thisDevice => """Denne eininga""";

  /// ```dart
  /// "Klokke"
  /// ```
  String get watch => """Klokke""";

  /// ```dart
  /// "Berre problem"
  /// ```
  String get problemsOnly => """Berre problem""";

  /// ```dart
  /// "Ingenting er logga enno"
  /// ```
  String get empty => """Ingenting er logga enno""";

  /// ```dart
  /// "Loggen er kopiert"
  /// ```
  String get copied => """Loggen er kopiert""";

  /// ```dart
  /// "Del"
  /// ```
  String get share => """Del""";

  /// ```dart
  /// "Klarte ikkje å dele loggen"
  /// ```
  String get shareFailed => """Klarte ikkje å dele loggen""";

  /// ```dart
  /// "Tøm loggen?"
  /// ```
  String get clearTitle => """Tøm loggen?""";

  /// ```dart
  /// "Dette slettar alt som er logga på denne eininga så langt."
  /// ```
  String get clearBody =>
      """Dette slettar alt som er logga på denne eininga så langt.""";

  /// ```dart
  /// "Spør klokka…"
  /// ```
  String get watchLoading => """Spør klokka…""";

  /// ```dart
  /// "Fekk ikkje kontakt med klokka. Opne Jukebox på klokka og prøv igjen."
  /// ```
  String get watchUnavailable =>
      """Fekk ikkje kontakt med klokka. Opne Jukebox på klokka og prøv igjen.""";
}

class NotificationsMessagesNn extends NotificationsMessages {
  final MessagesNn _parent;
  const NotificationsMessagesNn(this._parent) : super(_parent);

  /// ```dart
  /// "Varsel"
  /// ```
  String get title => """Varsel""";

  /// ```dart
  /// "Ingen nye varsel."
  /// ```
  String get empty => """Ingen nye varsel.""";

  /// ```dart
  /// "Klart ikkje laste varslingar."
  /// ```
  String get failedToLoad => """Klart ikkje laste varslingar.""";

  /// ```dart
  /// "Avvis alle"
  /// ```
  String get dismissAll => """Avvis alle""";

  /// ```dart
  /// "nett no"
  /// ```
  String get justNow => """nett no""";

  /// ```dart
  /// "Varsel avvist"
  /// ```
  String get dismissed => """Varsel avvist""";

  /// ```dart
  /// "${count}m sidan"
  /// ```
  String minutesAgo(int count) => """${count}m sidan""";

  /// ```dart
  /// "${count}t sidan"
  /// ```
  String hoursAgo(int count) => """${count}t sidan""";

  /// ```dart
  /// "${count}d sidan"
  /// ```
  String daysAgo(int count) => """${count}d sidan""";
}

class ShareMessagesNn extends ShareMessages {
  final MessagesNn _parent;
  const ShareMessagesNn(this._parent) : super(_parent);

  /// ```dart
  /// "Del til Jukebox"
  /// ```
  String get title => """Del til Jukebox""";

  /// ```dart
  /// "Abonner"
  /// ```
  String get subscribe => """Abonner""";

  /// ```dart
  /// "Lagra i Jukebox"
  /// ```
  String get save => """Lagra i Jukebox""";

  /// ```dart
  /// "Følg kanalen"
  /// ```
  String get follow => """Følg kanalen""";

  /// ```dart
  /// "Legg til i speleliste"
  /// ```
  String get addToPlaylist => """Legg til i speleliste""";

  /// ```dart
  /// "Podkast"
  /// ```
  String get kindPodcast => """Podkast""";

  /// ```dart
  /// "YouTube-video"
  /// ```
  String get kindYouTubeVideo => """YouTube-video""";

  /// ```dart
  /// "YouTube-kanal"
  /// ```
  String get kindYouTubeChannel => """YouTube-kanal""";

  /// ```dart
  /// "YouTube-speleliste"
  /// ```
  String get kindYouTubePlaylist => """YouTube-speleliste""";

  /// ```dart
  /// "Radiostraum"
  /// ```
  String get kindRadio => """Radiostraum""";

  /// ```dart
  /// "Jukebox kan ikkje bruka denne lenkja"
  /// ```
  String get unsupported => """Jukebox kan ikkje bruka denne lenkja""";

  /// ```dart
  /// "Del ein podkast-feed, ein YouTube-video eller -kanal, eller ein radiostraum med Jukebox."
  /// ```
  String get unsupportedHint =>
      """Del ein podkast-feed, ein YouTube-video eller -kanal, eller ein radiostraum med Jukebox.""";

  /// ```dart
  /// "Jukebox lagrar YouTube-videoar og -kanalar, ikkje spelelister. Del ein video frå denne spelelista, eller kanalen hennar."
  /// ```
  String get youtubePlaylistHint =>
      """Jukebox lagrar YouTube-videoar og -kanalar, ikkje spelelister. Del ein video frå denne spelelista, eller kanalen hennar.""";

  /// ```dart
  /// "Legg til denne stasjonen frå radiosøket"
  /// ```
  String get radioTitle => """Legg til denne stasjonen frå radiosøket""";

  /// ```dart
  /// "Jukebox legg til radiostasjonar han finn i stasjonskatalogen sin. Søk etter stasjonen under Radio i Jukebox på nettet."
  /// ```
  String get radioHint =>
      """Jukebox legg til radiostasjonar han finn i stasjonskatalogen sin. Søk etter stasjonen under Radio i Jukebox på nettet.""";

  /// ```dart
  /// "Abonnert"
  /// ```
  String get subscribed => """Abonnert""";

  /// ```dart
  /// "Du abonnerer alt"
  /// ```
  String get alreadySubscribed => """Du abonnerer alt""";

  /// ```dart
  /// "Lagra i Jukebox"
  /// ```
  String get saved => """Lagra i Jukebox""";

  /// ```dart
  /// "Du følgjer denne kanalen"
  /// ```
  String get following => """Du følgjer denne kanalen""";

  /// ```dart
  /// "Lagt til i «${name}»"
  /// ```
  String addedTo(String name) => """Lagt til i «${name}»""";

  /// ```dart
  /// "Du har ingen spelelister å leggja til i."
  /// ```
  String get noPlaylists => """Du har ingen spelelister å leggja til i.""";

  /// ```dart
  /// "Dette treng tenaren din. Sjekk tilkoplinga og prøv igjen."
  /// ```
  String get needsServer =>
      """Dette treng tenaren din. Sjekk tilkoplinga og prøv igjen.""";

  /// ```dart
  /// "Noko gjekk gale. Prøv igjen."
  /// ```
  String get failed => """Noko gjekk gale. Prøv igjen.""";

  /// ```dart
  /// "Sjå"
  /// ```
  String get watch => """Sjå""";
}

class SearchMessagesNn extends SearchMessages {
  final MessagesNn _parent;
  const SearchMessagesNn(this._parent) : super(_parent);

  /// ```dart
  /// "Søk"
  /// ```
  String get title => """Søk""";

  /// ```dart
  /// "Søk i biblioteket ditt"
  /// ```
  String get hint => """Søk i biblioteket ditt""";

  /// ```dart
  /// "Musikk"
  /// ```
  String get kindMusic => """Musikk""";

  /// ```dart
  /// "Videoar"
  /// ```
  String get kindVideos => """Videoar""";

  /// ```dart
  /// "Podkastar"
  /// ```
  String get kindPodcasts => """Podkastar""";

  /// ```dart
  /// "Lydbøker"
  /// ```
  String get kindAudiobooks => """Lydbøker""";

  /// ```dart
  /// "Radio"
  /// ```
  String get kindRadio => """Radio""";

  /// ```dart
  /// "Spor"
  /// ```
  String get groupTracks => """Spor""";

  /// ```dart
  /// "Album"
  /// ```
  String get groupAlbums => """Album""";

  /// ```dart
  /// "Artistar"
  /// ```
  String get groupArtists => """Artistar""";

  /// ```dart
  /// "Podkastar"
  /// ```
  String get groupPodcasts => """Podkastar""";

  /// ```dart
  /// "Podkastepisodar"
  /// ```
  String get groupEpisodes => """Podkastepisodar""";

  /// ```dart
  /// "Lydbøker"
  /// ```
  String get groupAudiobooks => """Lydbøker""";

  /// ```dart
  /// "Videoar"
  /// ```
  String get groupVideos => """Videoar""";

  /// ```dart
  /// "Radiokanalar"
  /// ```
  String get groupStations => """Radiokanalar""";

  /// ```dart
  /// "Skriv minst to teikn for å søkja."
  /// ```
  String get typeMore => """Skriv minst to teikn for å søkja.""";

  /// ```dart
  /// "Ingenting i biblioteket ditt passar med «${query}»."
  /// ```
  String nothingFound(String query) =>
      """Ingenting i biblioteket ditt passar med «${query}».""";

  /// ```dart
  /// "Kunne ikkje søkja i biblioteket ditt"
  /// ```
  String get failed => """Kunne ikkje søkja i biblioteket ditt""";

  /// ```dart
  /// "Nylege søk"
  /// ```
  String get recent => """Nylege søk""";

  /// ```dart
  /// "Tøm nylege søk"
  /// ```
  String get clearRecent => """Tøm nylege søk""";

  /// ```dart
  /// "Fjern frå nylege søk"
  /// ```
  String get forgetRecent => """Fjern frå nylege søk""";

  /// ```dart
  /// "Opne på nettet"
  /// ```
  String get openOnWeb => """Opne på nettet""";

  /// ```dart
  /// "Gå til albumet"
  /// ```
  String get goToAlbum => """Gå til albumet""";

  /// ```dart
  /// "Fann ikkje dette sporet"
  /// ```
  String get trackFailed => """Fann ikkje dette sporet""";
}

class SyncMessagesNn extends SyncMessages {
  final MessagesNn _parent;
  const SyncMessagesNn(this._parent) : super(_parent);

  /// ```dart
  /// "Fråkobla"
  /// ```
  String get offline => """Fråkobla""";

  /// ```dart
  /// "Synkroniserer endringar…"
  /// ```
  String get syncing => """Synkroniserer endringar…""";

  /// ```dart
  /// "Alle endringar er lagra"
  /// ```
  String get synced => """Alle endringar er lagra""";

  /// ```dart
  /// "${_plural(count, one: '1 endring ventar på synkronisering', many: '${count} endringar venter på synkronisering')}"
  /// ```
  String pendingChanges(int count) =>
      """${_plural(count, one: '1 endring ventar på synkronisering', many: '${count} endringar venter på synkronisering')}""";

  /// ```dart
  /// "Kunne ikkje synkronisere endringar"
  /// ```
  String get syncError => """Kunne ikkje synkronisere endringar""";

  /// ```dart
  /// "Kunne ikkje lagre «${name}»: tenaren avviste endringa (${status})."
  /// ```
  String refusedNamed(String name, int status) =>
      """Kunne ikkje lagre «${name}»: tenaren avviste endringa (${status}).""";

  /// ```dart
  /// "Kunne ikkje lagre ei endring: tenaren avviste ho (${status})."
  /// ```
  String refusedOne(int status) =>
      """Kunne ikkje lagre ei endring: tenaren avviste ho (${status}).""";

  /// ```dart
  /// "Kunne ikkje lagre ${count} endringar: tenaren avviste dei (${status})."
  /// ```
  String refusedMany(int count, int status) =>
      """Kunne ikkje lagre ${count} endringar: tenaren avviste dei (${status}).""";

  /// ```dart
  /// "Kunne ikkje lagre «${name}». Tenaren svarte: ${reason}"
  /// ```
  String refusedNamedSaying(String name, String reason) =>
      """Kunne ikkje lagre «${name}». Tenaren svarte: ${reason}""";

  /// ```dart
  /// "Kunne ikkje lagre ei endring. Tenaren svarte: ${reason}"
  /// ```
  String refusedOneSaying(String reason) =>
      """Kunne ikkje lagre ei endring. Tenaren svarte: ${reason}""";

  /// ```dart
  /// "Kunne ikkje lagre ${count} endringar. Tenaren svarte: ${reason}"
  /// ```
  String refusedManySaying(int count, String reason) =>
      """Kunne ikkje lagre ${count} endringar. Tenaren svarte: ${reason}""";

  /// ```dart
  /// "Kunne ikkje lagre «${name}»: tenaren feila gong på gong."
  /// ```
  String failedNamed(String name) =>
      """Kunne ikkje lagre «${name}»: tenaren feila gong på gong.""";

  /// ```dart
  /// "Kunne ikkje lagre ei endring: tenaren feila gong på gong."
  /// ```
  String get failedOne =>
      """Kunne ikkje lagre ei endring: tenaren feila gong på gong.""";

  /// ```dart
  /// "Kunne ikkje lagre ${count} endringar: tenaren feila gong på gong."
  /// ```
  String failedMany(int count) =>
      """Kunne ikkje lagre ${count} endringar: tenaren feila gong på gong.""";

  /// ```dart
  /// "Prøv igjen no"
  /// ```
  String get retry => """Prøv igjen no""";
}

class WearMessagesNn extends WearMessages {
  final MessagesNn _parent;
  const WearMessagesNn(this._parent) : super(_parent);

  /// ```dart
  /// "Innlogga som ${name}"
  /// ```
  String signedInAs(String name) => """Innlogga som ${name}""";

  /// ```dart
  /// "Logg inn på telefonen din"
  /// ```
  String get notSignedIn => """Logg inn på telefonen din""";

  /// ```dart
  /// "Konto"
  /// ```
  String get account => """Konto""";

  /// ```dart
  /// "Opna på telefonen"
  /// ```
  String get openOnPhone => """Opna på telefonen""";

  /// ```dart
  /// "Sjå på telefonen din"
  /// ```
  String get openedOnPhone => """Sjå på telefonen din""";

  /// ```dart
  /// "Fekk ikkje kontakt med telefonen"
  /// ```
  String get openOnPhoneFailed => """Fekk ikkje kontakt med telefonen""";

  /// ```dart
  /// "$count ventar"
  /// ```
  String queued(int count) => """$count ventar""";

  /// ```dart
  /// "Set opp Jukebox"
  /// ```
  String get setupTitle => """Set opp Jukebox""";

  /// ```dart
  /// "Logg inn frå telefonen — ingenting å skrive her."
  /// ```
  String get setupBody =>
      """Logg inn frå telefonen — ingenting å skrive her.""";

  /// ```dart
  /// "Inga telefonkopling"
  /// ```
  String get setupNoLink => """Inga telefonkopling""";

  /// ```dart
  /// "Denne klokka når ingen telefon. Jukebox treng ein for å logge inn."
  /// ```
  String get setupNoLinkBody =>
      """Denne klokka når ingen telefon. Jukebox treng ein for å logge inn.""";

  /// ```dart
  /// "Kople til telefonen din"
  /// ```
  String get setupNoPhone => """Kople til telefonen din""";

  /// ```dart
  /// "Ha telefonen nærare og lat denne skjermen stå open."
  /// ```
  String get setupNoPhoneBody =>
      """Ha telefonen nærare og lat denne skjermen stå open.""";

  /// ```dart
  /// "Logg inn på telefonen først"
  /// ```
  String get setupPhoneSignedOut => """Logg inn på telefonen først""";

  /// ```dart
  /// "Telefonen din er ikkje logga inn i Jukebox enno."
  /// ```
  String get setupPhoneSignedOutBody =>
      """Telefonen din er ikkje logga inn i Jukebox enno.""";

  /// ```dart
  /// "Hentar biblioteket ditt"
  /// ```
  String get setupSyncing => """Hentar biblioteket ditt""";

  /// ```dart
  /// "Straks ferdig."
  /// ```
  String get setupSyncingBody => """Straks ferdig.""";

  /// ```dart
  /// "$count ikkje sendt enno"
  /// ```
  String signOutPending(int count) => """$count ikkje sendt enno""";

  /// ```dart
  /// "Send fyrst"
  /// ```
  String get signOutWait => """Send fyrst""";

  /// ```dart
  /// "Sender …"
  /// ```
  String get signOutSending => """Sender …""";

  /// ```dart
  /// "Logg ut likevel"
  /// ```
  String get signOutAnyway => """Logg ut likevel""";

  /// ```dart
  /// "Logge ut?"
  /// ```
  String get signOutTitle => """Logge ut?""";

  /// ```dart
  /// "Denne klokka loggar ut. Telefonen din held fram å vere innlogga."
  /// ```
  String get signOutBody =>
      """Denne klokka loggar ut. Telefonen din held fram å vere innlogga.""";

  /// ```dart
  /// "Innstillingar"
  /// ```
  String get settings => """Innstillingar""";

  /// ```dart
  /// "Oppdater"
  /// ```
  String get refreshInterval => """Oppdater""";

  /// ```dart
  /// "Av"
  /// ```
  String get refreshOff => """Av""";

  /// ```dart
  /// "$count sekund"
  /// ```
  String refreshSeconds(int count) => """$count sekund""";

  /// ```dart
  /// "$count minutt"
  /// ```
  String refreshMinutes(int count) => """$count minutt""";

  /// ```dart
  /// "Alt er lagra"
  /// ```
  String get allSaved => """Alt er lagra""";

  /// ```dart
  /// "synkronisert ${when}"
  /// ```
  String syncedAgo(String when) => """synkronisert ${when}""";

  /// ```dart
  /// "nettopp"
  /// ```
  String get agoJustNow => """nettopp""";

  /// ```dart
  /// "for $count min sidan"
  /// ```
  String agoMinutes(int count) => """for $count min sidan""";

  /// ```dart
  /// "for $count t sidan"
  /// ```
  String agoHours(int count) => """for $count t sidan""";

  /// ```dart
  /// "for $count d sidan"
  /// ```
  String agoDays(int count) => """for $count d sidan""";

  /// ```dart
  /// "Set opp på nytt"
  /// ```
  String get setUpAgain => """Set opp på nytt""";

  /// ```dart
  /// "Telefonen din må logge inn denne klokka på nytt."
  /// ```
  String get sessionExpiredShort =>
      """Telefonen din må logge inn denne klokka på nytt.""";

  /// ```dart
  /// "Treng ei tilkopling"
  /// ```
  String get needsConnection => """Treng ei tilkopling""";

  /// ```dart
  /// "Tenaren treng Wi-Fi"
  /// ```
  String get needsWifi => """Tenaren treng Wi-Fi""";

  /// ```dart
  /// "Krone"
  /// ```
  String get crown => """Krone""";

  /// ```dart
  /// "Bla i lista"
  /// ```
  String get crownScrollsList => """Bla i lista""";

  /// ```dart
  /// "Byt side"
  /// ```
  String get crownTurnsPages => """Byt side""";

  /// ```dart
  /// "Logg inn med QR"
  /// ```
  String get qrSignIn => """Logg inn med QR""";

  /// ```dart
  /// "Tenaren din"
  /// ```
  String get qrServer => """Tenaren din""";

  /// ```dart
  /// "Vis kode"
  /// ```
  String get qrShowCode => """Vis kode""";

  /// ```dart
  /// "Fekk ikkje kontakt med tenaren"
  /// ```
  String get qrUnreachable => """Fekk ikkje kontakt med tenaren""";

  /// ```dart
  /// "Koden gjekk ut"
  /// ```
  String get qrExpired => """Koden gjekk ut""";

  /// ```dart
  /// "Klarte ikkje å lagre innlogginga på denne klokka"
  /// ```
  String get qrNotSaved =>
      """Klarte ikkje å lagre innlogginga på denne klokka""";

  /// ```dart
  /// "Byrj på nytt"
  /// ```
  String get qrStartOver => """Byrj på nytt""";

  /// ```dart
  /// "${host} sender eit sertifikat denne klokka ikkje kan stadfeste. Stol på det berre om fingeravtrykket er det du ventar."
  /// ```
  String certUntrustedBody(String host) =>
      """${host} sender eit sertifikat denne klokka ikkje kan stadfeste. Stol på det berre om fingeravtrykket er det du ventar.""";

  /// ```dart
  /// "Tenaren er ikkje stadfesta"
  /// ```
  String get certUntrustedShort => """Tenaren er ikkje stadfesta""";

  /// ```dart
  /// "Tenaradressa er endra"
  /// ```
  String get serverMovedShort => """Tenaradressa er endra""";

  /// ```dart
  /// "Stol på sertifikatet"
  /// ```
  String get trustCertificate => """Stol på sertifikatet""";

  /// ```dart
  /// "Stol på det"
  /// ```
  String get certTrust => """Stol på det""";

  /// ```dart
  /// "Fekk ikkje lese sertifikatet til tenaren"
  /// ```
  String get certUnreadable => """Fekk ikkje lese sertifikatet til tenaren""";

  /// ```dart
  /// "Varsel"
  /// ```
  String get notifications => """Varsel""";

  /// ```dart
  /// "Tillate"
  /// ```
  String get notificationsAllowed => """Tillate""";

  /// ```dart
  /// "Blokkerte"
  /// ```
  String get notificationsBlocked => """Blokkerte""";

  /// ```dart
  /// "Følg telefonen"
  /// ```
  String get followPhone => """Følg telefonen""";

  /// ```dart
  /// "Aksentfarge"
  /// ```
  String get accent => """Aksentfarge""";

  /// ```dart
  /// "Nextcloud-fargen din"
  /// ```
  String get accentServer => """Nextcloud-fargen din""";

  /// ```dart
  /// "Jukebox-fargen"
  /// ```
  String get accentApp => """Jukebox-fargen""";

  /// ```dart
  /// "Heim"
  /// ```
  String get home => """Heim""";

  /// ```dart
  /// "Ingenting å vise"
  /// ```
  String get homeEmpty => """Ingenting å vise""";
}

class WatchMessagesNn extends WatchMessages {
  final MessagesNn _parent;
  const WatchMessagesNn(this._parent) : super(_parent);

  /// ```dart
  /// "Klokke"
  /// ```
  String get title => """Klokke""";

  /// ```dart
  /// "${name} vil logge inn"
  /// ```
  String requestTitle(String name) => """${name} vil logge inn""";

  /// ```dart
  /// "Ho vil bruke kontoen din ${account} på ${server}."
  /// ```
  String requestBody(String account, String server) =>
      """Ho vil bruke kontoen din ${account} på ${server}.""";

  /// ```dart
  /// "Tillat dette berre om klokka er di. Ho får same tilgang til kontoen din som denne telefonen."
  /// ```
  String get requestWarning =>
      """Tillat dette berre om klokka er di. Ho får same tilgang til kontoen din som denne telefonen.""";

  /// ```dart
  /// "Tillat"
  /// ```
  String get allow => """Tillat""";

  /// ```dart
  /// "Avslå"
  /// ```
  String get deny => """Avslå""";

  /// ```dart
  /// "Loggar inn klokka di"
  /// ```
  String get transferring => """Loggar inn klokka di""";

  /// ```dart
  /// "Lat denne skjermen stå open til det er ferdig."
  /// ```
  String get transferringBody =>
      """Lat denne skjermen stå open til det er ferdig.""";

  /// ```dart
  /// "Klokka di er logga inn"
  /// ```
  String get pairedSnack => """Klokka di er logga inn""";

  /// ```dart
  /// "Fekk ikkje kontakt med klokka"
  /// ```
  String get pairFailedSnack => """Fekk ikkje kontakt med klokka""";

  /// ```dart
  /// "Opna Jukebox på klokka og trykk «Opna på telefonen». Førespurnaden dukkar opp her."
  /// ```
  String get waitingBody =>
      """Opna Jukebox på klokka og trykk «Opna på telefonen». Førespurnaden dukkar opp her.""";

  /// ```dart
  /// "Klokka di er logga inn og held følgje med denne telefonen."
  /// ```
  String get pairedBody =>
      """Klokka di er logga inn og held følgje med denne telefonen.""";

  /// ```dart
  /// "Logga inn"
  /// ```
  String get pairedStatus => """Logga inn""";

  /// ```dart
  /// "Klokka di"
  /// ```
  String get unnamedWatch => """Klokka di""";

  /// ```dart
  /// "Kople frå klokka"
  /// ```
  String get unpair => """Kople frå klokka""";

  /// ```dart
  /// "Logg ut denne klokka og slutt å synkronisere til henne"
  /// ```
  String get unpairSubtitle =>
      """Logg ut denne klokka og slutt å synkronisere til henne""";

  /// ```dart
  /// "Kople frå denne klokka?"
  /// ```
  String get unpairTitle => """Kople frå denne klokka?""";

  /// ```dart
  /// "Klokka loggar ut og gløymer kontoen din. Du kan setje henne opp att når som helst."
  /// ```
  String get unpairBody =>
      """Klokka loggar ut og gløymer kontoen din. Du kan setje henne opp att når som helst.""";
}

Map<String, String> get messagesNnMap => {
  """common.appTitle""": """Jukebox""",
  """common.add""": """Legg til""",
  """common.cancel""": """Avbryt""",
  """common.retry""": """Prøv på nytt""",
  """common.refresh""": """Oppfrisk""",
  """common.logout""": """Logg ut""",
  """common.copy""": """Kopier""",
  """common.copied""": """Kopiert""",
  """common.closeDialog""": """Ferdig""",
  """common.dismiss""": """Lukk""",
  """common.selectAll""": """Vel alle""",
  """common.clearSelection""": """Fjern utvalet""",
  """common.search""": """Søk""",
  """common.clear""": """Tøm""",
  """common.more""": """Meir""",
  """common.sort""": """Sorter""",
  """common.sortName""": """Namn""",
  """common.sortTitle""": """Tittel""",
  """common.sortArtist""": """Artist""",
  """common.sortAuthor""": """Forfattar""",
  """common.sortChannel""": """Kanal""",
  """common.sortCountry""": """Land""",
  """common.sortNewest""": """Nyaste først""",
  """common.sortMostSongs""": """Flest songar""",
  """common.sortMostItems""": """Flest element""",
  """common.sortRecentlyAdded""": """Nyleg lagt til""",
  """common.sortRecentlyChanged""": """Nyleg endra""",
  """common.sortYear""": """År""",
  """common.permissionDenied""": """Du har ikkje tilgang til å gjere det""",
  """common.sessionExpiredTitle""": """Innlogginga har gått ut""",
  """common.sessionExpiredBody""":
      """Tenaren godtek ikkje innlogginga di lenger. Dataa dine er framleis her, og alle endringar ventar til du loggar inn att.""",
  """common.signInAgain""": """Logg inn att""",
  """common.serverMovedTitle""": """Tenaradressa er endra""",
  """common.serverMovedUnknownBody""":
      """Tenaren din sender endringar vidare til ei anna adresse, så dei kan ikkje lagrast. Dei ventar her til du loggar inn att med den gjeldande adressa til tenaren.""",
  """common.useNewAddress""": """Bruk ny adresse""",
  """common.undo""": """Angre""",
  """common.searchHint""": """Skriv for å filtrere…""",
  """common.clearSearch""": """Tøm søket""",
  """login.connectToNextcloud""": """Koble til Nextcloud-instansen din""",
  """login.serverUrl""": """Tenaradresse""",
  """login.serverUrlHint""": """sky.example.com""",
  """login.connect""": """Koble til""",
  """login.waitingForAuth""": """Ventar på autentisering...
Fullfør innlogginga i nettlesaren din.""",
  """login.couldNotConnect""":
      """Kunne ikkje koble til tenaren. Sjekk at adressa er korrekt.""",
  """login.loginFailed""": """Innlogginga mislukkast. Prøv igjen.""",
  """login.seeDetails""": """Sjå detaljar""",
  """login.errorDetailsTitle""": """Feildetaljar""",
  """login.untrustedCertTitle""": """Sertifikat ikkje godkjent""",
  """login.untrustedCertWarning""":
      """Berre stol på sertifikatet viss du kjennar att fingeravtrykket. Å stole på eit sertifikat frå nokon uvedkommande kan la ein angripar lese trafikken din.""",
  """login.trustCertificate""": """Stol på sertifikat""",
  """login.certFingerprint""": """SHA-256 fingeravtrykk""",
  """login.certSubject""": """Emne""",
  """login.certIssuer""": """Utstedt av""",
  """login.certValidity""": """Gyldig""",
  """login.useAppPassword""": """Logg inn med eit app-passord i stadenfor""",
  """login.useBrowserLogin""": """Logg inn med nettlesaren i stadenfor""",
  """login.username""": """Brukarnamn""",
  """login.appPassword""": """App passord""",
  """login.appPasswordHelp""":
      """Lag eit app passord i Nextcloud under Innstillingar → Sikkerheit → Einingar & sesjonar. Bruk dette viss nettlesaren ikkje vil opne eller tenaren brukar eit sjølvsignert sertifikat.""",
  """login.appPasswordMissing""": """Skriv inn brukarnamn og app passord.""",
  """login.signIn""": """Logg inn""",
  """login.couldNotReachServer""":
      """Kunne ikkje kople til tenaren. Sjekk adressa og nettverk- eller VPN-tilkoblinga di.""",
  """login.connectionTimeout""":
      """Tenaren tok for lang tid til å svare. Sjekk adressa og nettverk- eller VPN-tilkoblinga di.""",
  """login.couldNotSaveSignIn""":
      """Du er logga inn, men denne eininga klarte ikkje å lagre innlogginga. Tøm lagringa til Jukebox i innstillingane på eininga, og logg inn på nytt.""",
  """login.certProbeFailed""":
      """Klarte ikkje å lese sertifikatet til tenaren for å bekrefte det. Tilkoblinga kan vere ustabil, eller tenaren kan vere utilgjengeleg.""",
  """home.serverAppMissingTitle""": """Jukebox er ikkje installert""",
  """home.serverAppMissingBody""":
      """Denne appen er ein klient for Jukebox-appen i Nextcloud. Det ser ut til at Jukebox ikkje er installert på tenaren din enno. Spør administratoren om dei kan installere den frå Nextcloud app-butikken, eller installer den sjølv viss du har administratortilgang.""",
  """home.openAppStore""": """Opne Nextcloud appar""",
  """home.learnMore""": """Lær meir""",
  """home.serverAppOutdatedTitle""": """Jukebox må oppdaterast""",
  """nav.podcasts""": """Podkastar""",
  """nav.audiobooks""": """Lydbøker""",
  """nav.music""": """Musikk""",
  """nav.videos""": """Videoar""",
  """nav.radio""": """Radio""",
  """nav.playlists""": """Spelelister""",
  """podcasts.continueListening""": """Lytt vidare""",
  """podcasts.subscriptions""": """Abonnement""",
  """podcasts.emptyTitle""": """Ingen podkastar enno""",
  """podcasts.emptyBody""":
      """Podkastar du abonnerer på i Jukebox på Nextcloud, dukkar opp her.""",
  """podcasts.loadFailed""": """Kunne ikkje laste podkastane dine""",
  """podcasts.episodesLoadFailed""": """Kunne ikkje laste episodane""",
  """podcasts.showAsGrid""": """Vis som rutenett""",
  """podcasts.showAsList""": """Vis som liste""",
  """podcasts.favorite""": """Favoritt""",
  """podcasts.played""": """Lytta til""",
  """podcasts.downloaded""": """Lagra på tenaren""",
  """podcasts.durationUnderMinute""": """Under eitt minutt""",
  """podcasts.newestFirst""": """Nyaste først""",
  """podcasts.oldestFirst""": """Eldste først""",
  """podcasts.hidePlayed""": """Gøym episodar du har lytta til""",
  """podcasts.noEpisodes""": """Ingen episodar enno""",
  """podcasts.allEpisodesPlayed""": """Du har lytta til alle episodane""",
  """podcasts.showMore""": """Vis meir""",
  """podcasts.showLess""": """Vis mindre""",
  """podcasts.showNotes""": """Programnotat""",
  """podcasts.noShowNotes""": """Denne episoden har ingen programnotat.""",
  """podcasts.notesLoadFailed""": """Kunne ikkje laste programnotata""",
  """podcasts.settingFailed""": """Kunne ikkje lagre innstillinga""",
  """podcasts.untitledEpisode""": """Episode utan tittel""",
  """podcasts.markPlayed""": """Merk som lytta til""",
  """podcasts.markPlayedUpToHere""": """Merk som lytta til hit""",
  """podcasts.markUnplayed""": """Merk som ikkje lytta til""",
  """audiobooks.continueListening""": """Lytt vidare""",
  """audiobooks.library""": """Bibliotek""",
  """audiobooks.emptyTitle""": """Ingen lydbøker enno""",
  """audiobooks.emptyBody""":
      """Lydbøker frå mappene Jukebox på Nextcloud skannar, kjem opp her.""",
  """audiobooks.loadFailed""": """Kunne ikkje laste lydbøkene dine""",
  """audiobooks.bookLoadFailed""": """Kunne ikkje laste denne lydboka""",
  """audiobooks.sortRecentlyListened""": """Nyleg lytta til""",
  """audiobooks.sortTitle""": """Tittel""",
  """audiobooks.sortAuthor""": """Forfattar""",
  """audiobooks.sortRecentlyAdded""": """Nyleg lagt til""",
  """audiobooks.bySeries""": """Seriar""",
  """audiobooks.author""": """Forfattar""",
  """audiobooks.allAuthors""": """Alle forfattarar""",
  """audiobooks.noSeries""": """Ikkje i ein serie""",
  """audiobooks.play""": """Spel""",
  """audiobooks.continueBook""": """Hald fram""",
  """audiobooks.listenAgain""": """Lytt på nytt""",
  """audiobooks.finished""": """Ferdig""",
  """audiobooks.listened""": """Lytta til""",
  """audiobooks.currentChapter""": """Her er du""",
  """audiobooks.bookmarks""": """Bokmerke""",
  """audiobooks.noBookmarks""": """Ingen bokmerke i denne boka.""",
  """audiobooks.chapters""": """Kapittel""",
  """audiobooks.showBookTime""": """Vis tida i heile boka""",
  """audiobooks.showChapterTime""": """Vis tida i dette kapittelet""",
  """audiobooks.addBookmark""": """Bokmerk denne staden""",
  """audiobooks.bookmarkNote""": """Notat""",
  """audiobooks.bookmarkNoteHint""": """Valfritt""",
  """audiobooks.saveBookmark""": """Legg til bokmerke""",
  """audiobooks.bookmarkAdded""": """Bokmerket er lagt til""",
  """audiobooks.editNote""": """Rediger notat""",
  """audiobooks.saveNote""": """Lagra""",
  """audiobooks.deleteBookmark""": """Slett bokmerke""",
  """audiobooks.bookmarkDeleted""": """Bokmerket er sletta""",
  """audiobooks.markListened""": """Merk som høyrt""",
  """audiobooks.markNotListened""": """Merk som ikkje høyrt""",
  """audiobooks.markListenedUpToHere""": """Merk som høyrt hit""",
  """music.albums""": """Album""",
  """music.artists""": """Artistar""",
  """music.tracks""": """Spor""",
  """music.genres""": """Sjangrar""",
  """music.emptyTitle""": """Ingen musikk enno""",
  """music.emptyBody""":
      """Musikk frå mappene Jukebox på Nextcloud skannar, kjem opp her.""",
  """music.loadFailed""": """Kunne ikkje laste musikken din""",
  """music.albumLoadFailed""": """Kunne ikkje laste dette albumet""",
  """music.artistLoadFailed""": """Kunne ikkje laste denne artisten""",
  """music.genreLoadFailed""": """Kunne ikkje laste denne sjangeren""",
  """music.sortTitle""": """Tittel""",
  """music.sortArtist""": """Artist""",
  """music.sortAlbum""": """Album""",
  """music.sortYear""": """År""",
  """music.sortRecentlyAdded""": """Nyleg lagt til""",
  """music.showAsGrid""": """Vis som rutenett""",
  """music.showAsList""": """Vis som liste""",
  """music.unknownAlbum""": """Ukjend album""",
  """music.unknownArtist""": """Ukjend artist""",
  """music.untitledTrack""": """Utan tittel""",
  """radio.favorites""": """Favorittar""",
  """radio.stations""": """Kanalane dine""",
  """radio.emptyTitle""": """Ingen kanalar enno""",
  """radio.emptyBody""":
      """Finn radiokanalar frå heile verda og ta vare på dei du likar her.""",
  """radio.loadFailed""": """Kunne ikkje laste radiokanalane dine""",
  """radio.search""": """Søk etter kanalar""",
  """radio.searchFailed""": """Kunne ikkje søkje etter kanalar""",
  """radio.noResults""": """Ingen kanalar passar""",
  """radio.saved""": """Lagra""",
  """radio.save""": """Lagre""",
  """radio.saveStation""": """Lagre kanalen""",
  """radio.nowPlaying""": """Spelar no""",
  """radio.genres""": """Sjangrar""",
  """radio.popularNearby""": """Populært nær deg""",
  """radio.popularWorldwide""": """Populære kanalar""",
  """radio.popularFailed""": """Klarte ikkje å laste populære kanalar""",
  """radio.results""": """Kanalar""",
  """radio.genrePop""": """Pop""",
  """radio.genreRock""": """Rock""",
  """radio.genreJazz""": """Jazz""",
  """radio.genreClassical""": """Klassisk""",
  """radio.genreNews""": """Nyheiter""",
  """radio.genreTalk""": """Prat""",
  """radio.genreElectronic""": """Elektronisk""",
  """radio.genreHipHop""": """Hiphop""",
  """radio.genreCountry""": """Country""",
  """radio.genreOldies""": """Gamle godbitar""",
  """radio.genreAmbient""": """Ambient""",
  """radio.genreChillout""": """Chillout""",
  """radio.remove""": """Fjern kanalen""",
  """radio.favorite""": """Legg til i favorittar""",
  """radio.unfavorite""": """Fjern frå favorittar""",
  """radio.favoriteFailed""": """Kunne ikkje endre favorittane dine""",
  """radio.untitled""": """Kanal utan namn""",
  """radio.showAsGrid""": """Vis som rutenett""",
  """radio.showAsList""": """Vis som liste""",
  """videos.continueWatching""": """Hald fram med å sjå""",
  """videos.shows""": """Seriar""",
  """videos.otherVideos""": """Andre videoar""",
  """videos.emptyTitle""": """Ingen videoar enno""",
  """videos.emptyBody""":
      """Videoar i Nextcloud-filene dine kjem hit så snart Jukebox finn dei.""",
  """videos.loadFailed""": """Klarte ikkje å laste videoane dine""",
  """videos.seriesLoadFailed""": """Klarte ikkje å laste denne serien""",
  """videos.playFailed""": """Klarte ikkje å spele av denne videoen""",
  """videos.specials""": """Spesialepisodar""",
  """videos.playSeason""": """Spel av sesongen""",
  """videos.playAll""": """Spel av alle""",
  """videos.watched""": """Sett""",
  """videos.fullscreen""": """Fullskjerm""",
  """videos.exitFullscreen""": """Gå ut av fullskjerm""",
  """videos.subtitles""": """Undertekstar""",
  """videos.subtitlesOff""": """Av""",
  """videos.tabVideos""": """Videoar""",
  """videos.tabYouTube""": """YouTube""",
  """youtube.allVideos""": """Alle videoar""",
  """youtube.emptyTitle""": """Ingen YouTube-videoar enno""",
  """youtube.emptyBody""":
      """Lim inn ei lenkje til ein YouTube-video for å leggja han til, eller til ein kanal for å følgja han og få dei nye videoane hans. Dei spelar her, i YouTube sin eigen spelar.""",
  """youtube.loadFailed""": """Klarte ikkje å lasta YouTube-videoane dine""",
  """youtube.newBadge""": """Ny""",
  """youtube.channels""": """Kanalar""",
  """youtube.noChannelsTitle""": """Ingen kanalar enno""",
  """youtube.noChannelsBody""":
      """Legg til lenkja til ein kanal for å følgja han og få dei nye videoane hans.""",
  """youtube.add""": """Legg til ein video eller kanal""",
  """youtube.linkLabel""": """Lenkje til YouTube-video eller -kanal""",
  """youtube.linkHint""": """https://www.youtube.com/…""",
  """youtube.addVideo""": """Legg til video""",
  """youtube.followChannel""": """Følg kanal""",
  """youtube.addFailed""": """Klarte ikkje å leggja til videoen""",
  """youtube.followFailed""": """Klarte ikkje å følgja kanalen""",
  """youtube.notYouTube""":
      """Det er ikkje ei lenkje til ein YouTube-video eller -kanal""",
  """youtube.checkChannels""": """Sjå etter nye videoar på kanalane""",
  """youtube.noNewVideos""": """Ingen nye videoar""",
  """youtube.checkFailed""": """Klarte ikkje å sjekka kanalane""",
  """youtube.notify""": """Varsle om nye videoar""",
  """youtube.notifyFailed""":
      """Klarte ikkje å endra varsla for denne kanalen""",
  """youtube.unfollow""": """Slutt å følgja""",
  """youtube.unfollowBody""":
      """Videoane hans forsvinn òg, bortsett frå dei som er i ei speleliste.""",
  """youtube.unfollowFailed""": """Klarte ikkje å slutta å følgja kanalen""",
  """youtube.openOnYouTube""": """Opne på YouTube""",
  """youtube.remove""": """Fjern""",
  """youtube.removeFailed""": """Klarte ikkje å fjerna videoen""",
  """youtube.notDownloadable""": """YouTube-videoar kan ikkje lastast ned""",
  """youtube.opensInBrowser""":
      """På denne datamaskina opnar YouTube-videoar seg i nettlesaren""",
  """youtube.about""": """Om YouTube i Jukebox""",
  """youtube.aboutPlayer""":
      """Videoar spelar i YouTube sin eigen spelar, med YouTube sine kontrollar. Dei stoppar når du går ut av appen, og kan ikkje lastast ned eller strøymast til ei anna eining.""",
  """youtube.aboutPip""":
      """Når du går ut av appen, held videoen fram i bilete-i-bilete.""",
  """youtube.aboutNoPip""":
      """På iPhone og iPad har YouTube-videoar ikkje bilete-i-bilete.""",
  """youtube.aboutBrowser""":
      """På denne datamaskina opnar YouTube-videoar seg i nettlesaren.""",
  """youtube.errorInvalid""": """Dette er ikkje ein gyldig YouTube-video""",
  """youtube.errorPlayer""":
      """YouTube sin spelar kan ikkje spela denne videoen her""",
  """youtube.errorGone""":
      """Denne videoen er privat eller ikkje lenger på YouTube""",
  """youtube.errorEmbedding""":
      """Denne videoen kan ikkje spelast utanfor YouTube""",
  """youtube.errorOther""": """YouTube klarte ikkje å spela denne videoen""",
  """youtube.closePlayer""": """Lukk videoen""",
  """playlists.yours""": """Speleliste dine""",
  """playlists.sharedWithYou""": """Delte med deg""",
  """playlists.emptyTitle""": """Ingen spelelister enno""",
  """playlists.emptyBody""":
      """Lag ei her, eller bruk «Legg til i speleliste…» på ein song, eit album, ein episode eller eit lydbokkapittel.""",
  """playlists.loadFailed""": """Klarte ikkje å laste speleliste dine""",
  """playlists.playlistLoadFailed""":
      """Klarte ikkje å laste denne spelelista""",
  """playlists.newPlaylist""": """Ny speleliste""",
  """playlists.name""": """Namn""",
  """playlists.create""": """Lag""",
  """playlists.rename""": """Endre namn""",
  """playlists.renameTitle""": """Endre namn på spelelista""",
  """playlists.editDescription""": """Rediger skildringa""",
  """playlists.description""": """Skildring""",
  """playlists.save""": """Lagre""",
  """playlists.delete""": """Slett spelelista""",
  """playlists.deleteBody""": """Innhaldet blir verande i biblioteket ditt.""",
  """playlists.deleteConfirm""": """Slett""",
  """playlists.smart""": """Smart speleliste""",
  """playlists.smartNote""":
      """Reglane vel kva ho inneheld. Rediger reglane på nettet.""",
  """playlists.readOnly""": """Berre eigaren kan endre ho.""",
  """playlists.continuePlaying""": """Hald fram""",
  """playlists.fromStart""": """Frå starten""",
  """playlists.nothingHere""": """Ingenting her enno""",
  """playlists.nothingHereBody""":
      """Bruk «Legg til i speleliste…» på ein song, eit album, ein episode eller eit lydbokkapittel.""",
  """playlists.nothingPlayable""":
      """Ingenting i denne spelelista kan spelast i appen""",
  """playlists.playsOnWeb""": """Kan spelast på nettet""",
  """playlists.unavailable""": """Ikkje lenger tilgjengeleg""",
  """playlists.kindTrack""": """Song""",
  """playlists.kindEpisode""": """Podkastepisode""",
  """playlists.kindVideo""": """Video""",
  """playlists.kindYouTube""": """YouTube""",
  """playlists.kindRadio""": """Radiostasjon""",
  """playlists.kindChapter""": """Lydbokkapittel""",
  """playlists.addToPlaylist""": """Legg til i speleliste…""",
  """playlists.noPlaylists""": """Du har ingen spelelister å legge til i.""",
  """playlists.nothingAdded""": """Ingenting kunne leggjast til""",
  """playlists.addFailed""": """Klarte ikkje å legge til i spelelista""",
  """playlists.createFailed""": """Klarte ikkje å lage spelelista""",
  """playlists.saveFailed""": """Klarte ikkje å lagre spelelista""",
  """playlists.deleteFailed""": """Klarte ikkje å slette spelelista""",
  """playlists.remove""": """Fjern frå spelelista""",
  """playlists.removed""": """Fjerna frå spelelista""",
  """playlists.removeFailed""": """Klarte ikkje å fjerne det""",
  """playlists.moveFailed""": """Klarte ikkje å flytte det""",
  """playlists.dragToReorder""": """Dra for å endre rekkjefølgja""",
  """player.notificationChannel""": """Avspeling""",
  """player.nowPlaying""": """Spelar no""",
  """player.miniPlayer""": """Spelar""",
  """player.playing""": """Spelar""",
  """player.paused""": """Pausa""",
  """player.play""": """Spel av""",
  """player.pause""": """Pause""",
  """player.resume""": """Hald fram""",
  """player.playNext""": """Spel av som neste""",
  """player.addToQueue""": """Legg til i køen""",
  """player.playingNext""": """Blir spela som neste""",
  """player.addedToQueue""": """Lagt til i køen""",
  """player.alreadyQueued""": """Allereie i køen""",
  """player.details""": """Detaljar""",
  """player.moreActions""": """Fleire handlingar""",
  """player.previous""": """Førre""",
  """player.next""": """Neste""",
  """player.volume""": """Volum""",
  """player.mute""": """Slå av lyden""",
  """player.unmute""": """Slå på lyden""",
  """player.speed""": """Avspelingsfart""",
  """player.sleepTimer""": """Sovetidtakar""",
  """player.sleepEndOfEpisode""": """Slutten av episoden""",
  """player.sleepEndOfChapter""": """Slutten av kapittelet""",
  """player.sleepEndOfEpisodeShort""": """Slutt""",
  """player.sleepOff""": """Slå av""",
  """player.queue""": """Kø""",
  """player.info""": """Info""",
  """player.queueEmpty""": """Ingenting i køen.""",
  """player.reorder""": """Endre rekkjefølgje""",
  """player.removeFromQueue""": """Fjern frå køen""",
  """player.close""": """Lukk""",
  """player.resizePanel""": """Endre storleiken på panelet""",
  """player.playFailed""": """Kunne ikkje spele av denne episoden""",
  """player.shuffle""": """Stokk om""",
  """player.shuffleOn""": """Stokking er på""",
  """player.repeat""": """Gjenta""",
  """player.repeatOn""": """Gjentaking er på""",
  """player.lyrics""": """Songtekst""",
  """player.lyricsNone""": """Ingen songtekst til denne songen""",
  """player.lyricsOffline""": """Songtekstar treng tenaren din""",
  """player.lyricsFollow""": """Følg med""",
  """player.live""": """Direkte""",
  """player.liveFailed""": """Mista sambandet med kanalen""",
  """cast.cast""": """Cast""",
  """cast.pickerTitle""": """Cast til ei eining""",
  """cast.searching""": """Ser etter einingar på nettverket ditt…""",
  """cast.requirementsNoHost""":
      """TV-en eller høgtalaren hentar lyden sjølv frå tenaren din. Han må vere på same nettverk som denne eininga, og tenaren din må kunne nåast frå det nettverket.""",
  """cast.stopCasting""": """Stopp casting""",
  """cast.cantStart""": """Kan ikkje starte casting""",
  """cast.notForYouTube""": """YouTube-videoar kan ikkje castast""",
  """cast.errorServerTooOld""":
      """Jukebox-tenaren din er for gammal til casting. Oppdater Jukebox på tenaren.""",
  """cast.errorLinkFailed""":
      """Fekk ikkje lenkje til TV-en frå tenaren. Sjekk tilkoplinga og prøv igjen.""",
  """cast.errorReceiverFailedNoHost""":
      """TV-en kunne ikkje spele av episoden. Han når truleg ikkje tenaren din frå nettverket sitt.""",
  """cast.errorConnectFailedNoDevice""": """Kunne ikkje kople til eininga.""",
  """cast.errorSessionDropped""":
      """Tilkoplinga til TV-en vart broten. Episoden er pausa på denne eininga.""",
  """downloads.title""": """Nedlastingar""",
  """downloads.download""": """Last ned""",
  """downloads.removeDownload""": """Fjern nedlastinga""",
  """downloads.cancelDownload""": """Avbryt nedlastinga""",
  """downloads.retryDownload""": """Prøv å laste ned på nytt""",
  """downloads.onDevice""": """Lasta ned""",
  """downloads.queued""": """Ventar på nedlasting""",
  """downloads.waitingForWifi""": """Ventar på Wi-Fi""",
  """downloads.failed""": """Nedlastinga feila""",
  """downloads.started""": """Lastar ned""",
  """downloads.removed""": """Nedlastinga er fjerna""",
  """downloads.emptyTitle""": """Ingen nedlastingar""",
  """downloads.emptyBody""":
      """Last ned episodar og lydbøker for å lytte utan samband.""",
  """downloads.inProgress""": """Lastar ned""",
  """downloads.onThisDevice""": """På denne eininga""",
  """downloads.deletePlayed""": """Slett det du har lytta ferdig til""",
  """downloads.deleteAll""": """Slett alle""",
  """downloads.delete""": """Slett""",
  """downloads.deleteOneTitle""": """Slette denne nedlastinga?""",
  """downloads.deleteOneBody""":
      """Episoden blir verande på tenaren din, og du kan laste han ned på nytt.""",
  """downloads.deleteBookBody""":
      """Lydboka blir verande på tenaren din, og du kan laste ho ned på nytt.""",
  """downloads.deletePlayedTitle""": """Slette det du har lytta ferdig til?""",
  """downloads.deleteAllTitle""": """Slette alle nedlastingar?""",
  """downloads.deleteAllBody""":
      """Alle nedlasta episodar og lydbøker blir sletta frå denne eininga. Dei blir verande på tenaren din.""",
  """downloads.nothingPlayed""":
      """Ingenting du har lytta ferdig til å slette""",
  """downloads.offlineDownloads""": """Nedlastingane dine""",
  """downloads.overMobileData""": """Last ned over mobildata""",
  """downloads.overMobileDataBody""":
      """Når dette er av, ventar nedlastingar på Wi-Fi.""",
  """downloads.notificationRunning""":
      """Lastar ned for lytting utan samband""",
  """onboarding.next""": """Neste""",
  """onboarding.back""": """Tilbake""",
  """onboarding.skip""": """Hopp over""",
  """onboarding.welcomeUpdateTitle""": """Kva er nytt""",
  """onboarding.dev.forceAllFeatures""": """Tving alle funksjonar på""",
  """notificationsIntro.title""": """Hald deg oppdatert""",
  """notificationsIntro.body""":
      """Jukebox kan varsle deg om aktivitet på Nextcloud-kontoen din. Varsla vert henta frå din eigen Nextcloud-tenar — ingenting går gjennom Google eller tredjepartar.""",
  """notificationsIntro.bullet1""": """Varsel om aktivitet""",
  """notificationsIntro.bullet2""": """Henta direkte frå tenaren""",
  """notificationsIntro.bullet3""": """Fungerer sjølv om appen er lukka""",
  """notificationsIntro.enableButton""": """Slå på varslingar""",
  """notificationsIntro.skipButton""": """Ikkje no""",
  """notificationsIntro.permissionDeniedTitle""": """Tilgang nekta""",
  """notificationsIntro.permissionDeniedBody""":
      """Du kan slå på varslingar seinare i innstillingane til appen. Om eininga di blokkerer varslingane må du endre det i innstillingane til eininga di.""",
  """notificationsIntro.ok""": """Ok""",
  """about.title""": """Om""",
  """about.developer""": """Utviklar""",
  """about.whatsNew""": """Kva er nytt""",
  """about.repository""": """Kjeldekode""",
  """about.nextcloudApp""": """Nextcloud-app""",
  """about.privacyPolicy""": """Personvern""",
  """about.feedback""": """Tilbakemelding og problemrapportar""",
  """about.serverVersion""": """Nextcloud tenar""",
  """about.jukeboxServerVersion""": """Jukebox på tenar""",
  """about.versionUnknown""": """Ukjend""",
  """about.buyMeACoffee""": """Kjøp ein kaffi""",
  """settings.title""": """Innstillingar""",
  """settings.searchHint""": """Søk i innstillingane""",
  """settings.searchEmpty""": """Ingen innstillingar passar til søket.""",
  """settings.generalSection""": """Generelt""",
  """settings.generalSectionBody""": """Språk, tema og fargar""",
  """settings.language""": """Språk""",
  """settings.systemLanguage""": """Systemstandard""",
  """settings.theme""": """Drakt""",
  """settings.themeNames.system""": """Systemstandard""",
  """settings.themeNames.light""": """Lys""",
  """settings.themeNames.dark""": """Mørk""",
  """settings.useServerThemeColor""": """Bruk Nextcloud-temafarge""",
  """settings.useServerThemeColorBody""":
      """Fargelegg appen med temafargen til Nextcloud-brukaren din. Slå av for å bruke appen sine eigne fargar.""",
  """settings.navigation""": """Navigasjon""",
  """settings.navigationBody""":
      """Kva for seksjonar som visest, og i kva rekkjefølgje""",
  """settings.navigationHint""":
      """Dra for å endre rekkjefølgja. Den første seksjonen opnar når appen startar.""",
  """settings.navigationLastSection""":
      """Minst éin seksjon blir verande synleg""",
  """settings.notificationsSection""": """Varsel""",
  """settings.notificationsSectionBody""":
      """Varsel og kor ofte det blir sett etter aktivitet""",
  """settings.enableNotifications""": """Slå på varsel""",
  """settings.enableNotificationsBody""":
      """Vis varsel om aktivitet på Nextcloud-kontoen din.""",
  """settings.pollInterval""": """Sjå etter ny aktivitet""",
  """settings.pollInterval15m""": """Kvart 15. minutt""",
  """settings.pollInterval30m""": """Kvart 30. minutt""",
  """settings.pollInterval1h""": """Kvar time""",
  """settings.pollInterval2h""": """Kvart 2. time""",
  """settings.pollInterval6h""": """Kvart 6. time""",
  """settings.permissionDenied""":
      """Tilgang til å sende varslar vart ikkje gitt. Slå det på i systeminnstillingane.""",
  """settings.delivery""": """Levering""",
  """settings.deliveryPolling""": """Faste kontrollar""",
  """settings.deliveryUnifiedPush""": """UnifiedPush""",
  """settings.deliveryPollingBody""":
      """Jukebox ser etter ny aktivitet på tenaren din med faste mellomrom.""",
  """settings.deliveryNoDistributor""":
      """Ingen UnifiedPush-distributør er tilgjengeleg. Jukebox ser etter med faste mellomrom til ein er sett opp.""",
  """settings.deliveryServerUnsupported""":
      """Tenaren din tek ikkje imot web push. Jukebox ser etter med faste mellomrom i staden.""",
  """settings.deliveryFailed""":
      """Klarte ikkje å abonnere på push-varslar. Jukebox ser etter med faste mellomrom i staden.""",
  """settings.noDistributorTitle""": """Installer ein distributør""",
  """settings.noDistributorBody""":
      """UnifiedPush leverer varslar gjennom ein eigen distributør-app, som ntfy, NextPush eller Sunup. Installer ein, og vel UnifiedPush på nytt.""",
  """settings.chooseDistributor""": """Vel ein distributør""",
  """settings.learnMore""": """Les meir""",
  """settings.serverNoWebPush""":
      """Tenaren din tek ikkje imot web push. Han treng Nextcloud 34 eller nyare, med web push tillate under Administrasjonsinnstillingar → Varslar.""",
  """settings.deliveryEnabled""": """Augneblinksvarsel er slått på.""",
  """settings.pushSetup""": """Set opp UnifiedPush""",
  """settings.pushSetupSubtitle""": """Kva augneblinksvarsel treng""",
  """settings.pushSetupStep1""":
      """Installer ein UnifiedPush-distributør, som ntfy, NextPush eller Sunup.""",
  """settings.pushSetupStep2""":
      """Tenaren treng Nextcloud 34 eller nyare, med web push tillate av ein administrator under Administrasjonsinnstillingar → Varslar.""",
  """settings.pushSetupStep3""":
      """Vel UnifiedPush under Levering, og vel så distributøren din.""",
  """settings.pushSetupNote""":
      """Jukebox held fram med å sjekke etter tidsplan til tenaren stadfestar abonnementet.""",
  """settings.watchSubtitle""":
      """Kople til ei Wear OS-klokke og logg henne inn""",
  """settings.diagnostics.title""": """Diagnoselogg""",
  """settings.diagnostics.subtitle""":
      """Sjå og del ein anonymisert logg for feilrapportar""",
  """settings.diagnostics.body""":
      """Jukebox held ein kort logg over førespurnader, synkronisering og feil på denne eininga. Tenaradresser, brukarnamn, passord og token vert maskerte, og innhaldet i biblioteket ditt vert aldri registrert. Del han når du melder frå om eit problem.""",
  """settings.diagnostics.thisDevice""": """Denne eininga""",
  """settings.diagnostics.watch""": """Klokke""",
  """settings.diagnostics.problemsOnly""": """Berre problem""",
  """settings.diagnostics.empty""": """Ingenting er logga enno""",
  """settings.diagnostics.copied""": """Loggen er kopiert""",
  """settings.diagnostics.share""": """Del""",
  """settings.diagnostics.shareFailed""": """Klarte ikkje å dele loggen""",
  """settings.diagnostics.clearTitle""": """Tøm loggen?""",
  """settings.diagnostics.clearBody""":
      """Dette slettar alt som er logga på denne eininga så langt.""",
  """settings.diagnostics.watchLoading""": """Spør klokka…""",
  """settings.diagnostics.watchUnavailable""":
      """Fekk ikkje kontakt med klokka. Opne Jukebox på klokka og prøv igjen.""",
  """notifications.title""": """Varsel""",
  """notifications.empty""": """Ingen nye varsel.""",
  """notifications.failedToLoad""": """Klart ikkje laste varslingar.""",
  """notifications.dismissAll""": """Avvis alle""",
  """notifications.justNow""": """nett no""",
  """notifications.dismissed""": """Varsel avvist""",
  """share.title""": """Del til Jukebox""",
  """share.subscribe""": """Abonner""",
  """share.save""": """Lagra i Jukebox""",
  """share.follow""": """Følg kanalen""",
  """share.addToPlaylist""": """Legg til i speleliste""",
  """share.kindPodcast""": """Podkast""",
  """share.kindYouTubeVideo""": """YouTube-video""",
  """share.kindYouTubeChannel""": """YouTube-kanal""",
  """share.kindYouTubePlaylist""": """YouTube-speleliste""",
  """share.kindRadio""": """Radiostraum""",
  """share.unsupported""": """Jukebox kan ikkje bruka denne lenkja""",
  """share.unsupportedHint""":
      """Del ein podkast-feed, ein YouTube-video eller -kanal, eller ein radiostraum med Jukebox.""",
  """share.youtubePlaylistHint""":
      """Jukebox lagrar YouTube-videoar og -kanalar, ikkje spelelister. Del ein video frå denne spelelista, eller kanalen hennar.""",
  """share.radioTitle""": """Legg til denne stasjonen frå radiosøket""",
  """share.radioHint""":
      """Jukebox legg til radiostasjonar han finn i stasjonskatalogen sin. Søk etter stasjonen under Radio i Jukebox på nettet.""",
  """share.subscribed""": """Abonnert""",
  """share.alreadySubscribed""": """Du abonnerer alt""",
  """share.saved""": """Lagra i Jukebox""",
  """share.following""": """Du følgjer denne kanalen""",
  """share.noPlaylists""": """Du har ingen spelelister å leggja til i.""",
  """share.needsServer""":
      """Dette treng tenaren din. Sjekk tilkoplinga og prøv igjen.""",
  """share.failed""": """Noko gjekk gale. Prøv igjen.""",
  """share.watch""": """Sjå""",
  """search.title""": """Søk""",
  """search.hint""": """Søk i biblioteket ditt""",
  """search.kindMusic""": """Musikk""",
  """search.kindVideos""": """Videoar""",
  """search.kindPodcasts""": """Podkastar""",
  """search.kindAudiobooks""": """Lydbøker""",
  """search.kindRadio""": """Radio""",
  """search.groupTracks""": """Spor""",
  """search.groupAlbums""": """Album""",
  """search.groupArtists""": """Artistar""",
  """search.groupPodcasts""": """Podkastar""",
  """search.groupEpisodes""": """Podkastepisodar""",
  """search.groupAudiobooks""": """Lydbøker""",
  """search.groupVideos""": """Videoar""",
  """search.groupStations""": """Radiokanalar""",
  """search.typeMore""": """Skriv minst to teikn for å søkja.""",
  """search.failed""": """Kunne ikkje søkja i biblioteket ditt""",
  """search.recent""": """Nylege søk""",
  """search.clearRecent""": """Tøm nylege søk""",
  """search.forgetRecent""": """Fjern frå nylege søk""",
  """search.openOnWeb""": """Opne på nettet""",
  """search.goToAlbum""": """Gå til albumet""",
  """search.trackFailed""": """Fann ikkje dette sporet""",
  """sync.offline""": """Fråkobla""",
  """sync.syncing""": """Synkroniserer endringar…""",
  """sync.synced""": """Alle endringar er lagra""",
  """sync.syncError""": """Kunne ikkje synkronisere endringar""",
  """sync.failedOne""":
      """Kunne ikkje lagre ei endring: tenaren feila gong på gong.""",
  """sync.retry""": """Prøv igjen no""",
  """wear.notSignedIn""": """Logg inn på telefonen din""",
  """wear.account""": """Konto""",
  """wear.openOnPhone""": """Opna på telefonen""",
  """wear.openedOnPhone""": """Sjå på telefonen din""",
  """wear.openOnPhoneFailed""": """Fekk ikkje kontakt med telefonen""",
  """wear.setupTitle""": """Set opp Jukebox""",
  """wear.setupBody""": """Logg inn frå telefonen — ingenting å skrive her.""",
  """wear.setupNoLink""": """Inga telefonkopling""",
  """wear.setupNoLinkBody""":
      """Denne klokka når ingen telefon. Jukebox treng ein for å logge inn.""",
  """wear.setupNoPhone""": """Kople til telefonen din""",
  """wear.setupNoPhoneBody""":
      """Ha telefonen nærare og lat denne skjermen stå open.""",
  """wear.setupPhoneSignedOut""": """Logg inn på telefonen først""",
  """wear.setupPhoneSignedOutBody""":
      """Telefonen din er ikkje logga inn i Jukebox enno.""",
  """wear.setupSyncing""": """Hentar biblioteket ditt""",
  """wear.setupSyncingBody""": """Straks ferdig.""",
  """wear.signOutWait""": """Send fyrst""",
  """wear.signOutSending""": """Sender …""",
  """wear.signOutAnyway""": """Logg ut likevel""",
  """wear.signOutTitle""": """Logge ut?""",
  """wear.signOutBody""":
      """Denne klokka loggar ut. Telefonen din held fram å vere innlogga.""",
  """wear.settings""": """Innstillingar""",
  """wear.refreshInterval""": """Oppdater""",
  """wear.refreshOff""": """Av""",
  """wear.allSaved""": """Alt er lagra""",
  """wear.agoJustNow""": """nettopp""",
  """wear.setUpAgain""": """Set opp på nytt""",
  """wear.sessionExpiredShort""":
      """Telefonen din må logge inn denne klokka på nytt.""",
  """wear.needsConnection""": """Treng ei tilkopling""",
  """wear.needsWifi""": """Tenaren treng Wi-Fi""",
  """wear.crown""": """Krone""",
  """wear.crownScrollsList""": """Bla i lista""",
  """wear.crownTurnsPages""": """Byt side""",
  """wear.qrSignIn""": """Logg inn med QR""",
  """wear.qrServer""": """Tenaren din""",
  """wear.qrShowCode""": """Vis kode""",
  """wear.qrUnreachable""": """Fekk ikkje kontakt med tenaren""",
  """wear.qrExpired""": """Koden gjekk ut""",
  """wear.qrNotSaved""": """Klarte ikkje å lagre innlogginga på denne klokka""",
  """wear.qrStartOver""": """Byrj på nytt""",
  """wear.certUntrustedShort""": """Tenaren er ikkje stadfesta""",
  """wear.serverMovedShort""": """Tenaradressa er endra""",
  """wear.trustCertificate""": """Stol på sertifikatet""",
  """wear.certTrust""": """Stol på det""",
  """wear.certUnreadable""": """Fekk ikkje lese sertifikatet til tenaren""",
  """wear.notifications""": """Varsel""",
  """wear.notificationsAllowed""": """Tillate""",
  """wear.notificationsBlocked""": """Blokkerte""",
  """wear.followPhone""": """Følg telefonen""",
  """wear.accent""": """Aksentfarge""",
  """wear.accentServer""": """Nextcloud-fargen din""",
  """wear.accentApp""": """Jukebox-fargen""",
  """wear.home""": """Heim""",
  """wear.homeEmpty""": """Ingenting å vise""",
  """watch.title""": """Klokke""",
  """watch.requestWarning""":
      """Tillat dette berre om klokka er di. Ho får same tilgang til kontoen din som denne telefonen.""",
  """watch.allow""": """Tillat""",
  """watch.deny""": """Avslå""",
  """watch.transferring""": """Loggar inn klokka di""",
  """watch.transferringBody""":
      """Lat denne skjermen stå open til det er ferdig.""",
  """watch.pairedSnack""": """Klokka di er logga inn""",
  """watch.pairFailedSnack""": """Fekk ikkje kontakt med klokka""",
  """watch.waitingBody""":
      """Opna Jukebox på klokka og trykk «Opna på telefonen». Førespurnaden dukkar opp her.""",
  """watch.pairedBody""":
      """Klokka di er logga inn og held følgje med denne telefonen.""",
  """watch.pairedStatus""": """Logga inn""",
  """watch.unnamedWatch""": """Klokka di""",
  """watch.unpair""": """Kople frå klokka""",
  """watch.unpairSubtitle""":
      """Logg ut denne klokka og slutt å synkronisere til henne""",
  """watch.unpairTitle""": """Kople frå denne klokka?""",
  """watch.unpairBody""":
      """Klokka loggar ut og gløymer kontoen din. Du kan setje henne opp att når som helst.""",
};
