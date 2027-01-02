// GENERATED FILE, do not edit!
// ignore_for_file: annotate_overrides, non_constant_identifier_names, prefer_single_quotes, unused_element, unused_field, unnecessary_string_interpolations, unnecessary_brace_in_string_interps
import 'package:i18n/i18n.dart' as i18n;
import 'messages.i18n.dart';

String get _languageCode => 'fr';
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

class MessagesFr extends Messages {
  const MessagesFr();
  String get locale => "fr";
  String get languageCode => "fr";
  CommonMessagesFr get common => CommonMessagesFr(this);
  LoginMessagesFr get login => LoginMessagesFr(this);
  HomeMessagesFr get home => HomeMessagesFr(this);
  NavMessagesFr get nav => NavMessagesFr(this);
  PodcastsMessagesFr get podcasts => PodcastsMessagesFr(this);
  AudiobooksMessagesFr get audiobooks => AudiobooksMessagesFr(this);
  MusicMessagesFr get music => MusicMessagesFr(this);
  RadioMessagesFr get radio => RadioMessagesFr(this);
  VideosMessagesFr get videos => VideosMessagesFr(this);
  YoutubeMessagesFr get youtube => YoutubeMessagesFr(this);
  PlaylistsMessagesFr get playlists => PlaylistsMessagesFr(this);
  PlayerMessagesFr get player => PlayerMessagesFr(this);
  CastMessagesFr get cast => CastMessagesFr(this);
  DownloadsMessagesFr get downloads => DownloadsMessagesFr(this);
  OnboardingMessagesFr get onboarding => OnboardingMessagesFr(this);
  NotificationsIntroMessagesFr get notificationsIntro =>
      NotificationsIntroMessagesFr(this);
  AboutMessagesFr get about => AboutMessagesFr(this);
  SettingsMessagesFr get settings => SettingsMessagesFr(this);
  NotificationsMessagesFr get notifications => NotificationsMessagesFr(this);
  ShareMessagesFr get share => ShareMessagesFr(this);
  SearchMessagesFr get search => SearchMessagesFr(this);
  SyncMessagesFr get sync => SyncMessagesFr(this);
  WearMessagesFr get wear => WearMessagesFr(this);
  WatchMessagesFr get watch => WatchMessagesFr(this);
}

class CommonMessagesFr extends CommonMessages {
  final MessagesFr _parent;
  const CommonMessagesFr(this._parent) : super(_parent);

  /// ```dart
  /// "Jukebox"
  /// ```
  String get appTitle => """Jukebox""";

  /// ```dart
  /// "Ajouter"
  /// ```
  String get add => """Ajouter""";

  /// ```dart
  /// "Annuler"
  /// ```
  String get cancel => """Annuler""";

  /// ```dart
  /// "Réessayer"
  /// ```
  String get retry => """Réessayer""";

  /// ```dart
  /// "Actualiser"
  /// ```
  String get refresh => """Actualiser""";

  /// ```dart
  /// "Déconnexion"
  /// ```
  String get logout => """Déconnexion""";

  /// ```dart
  /// "Copier"
  /// ```
  String get copy => """Copier""";

  /// ```dart
  /// "Copié"
  /// ```
  String get copied => """Copié""";

  /// ```dart
  /// "Terminé"
  /// ```
  String get closeDialog => """Terminé""";

  /// ```dart
  /// "Masquer"
  /// ```
  String get dismiss => """Masquer""";

  /// ```dart
  /// "Tout sélectionner"
  /// ```
  String get selectAll => """Tout sélectionner""";

  /// ```dart
  /// "Effacer la sélection"
  /// ```
  String get clearSelection => """Effacer la sélection""";

  /// ```dart
  /// "Rechercher"
  /// ```
  String get search => """Rechercher""";

  /// ```dart
  /// "Effacer"
  /// ```
  String get clear => """Effacer""";

  /// ```dart
  /// "Plus"
  /// ```
  String get more => """Plus""";

  /// ```dart
  /// "Trier"
  /// ```
  String get sort => """Trier""";

  /// ```dart
  /// "Nom"
  /// ```
  String get sortName => """Nom""";

  /// ```dart
  /// "Titre"
  /// ```
  String get sortTitle => """Titre""";

  /// ```dart
  /// "Artiste"
  /// ```
  String get sortArtist => """Artiste""";

  /// ```dart
  /// "Auteur"
  /// ```
  String get sortAuthor => """Auteur""";

  /// ```dart
  /// "Chaîne"
  /// ```
  String get sortChannel => """Chaîne""";

  /// ```dart
  /// "Pays"
  /// ```
  String get sortCountry => """Pays""";

  /// ```dart
  /// "Plus récents d'abord"
  /// ```
  String get sortNewest => """Plus récents d'abord""";

  /// ```dart
  /// "Plus de titres"
  /// ```
  String get sortMostSongs => """Plus de titres""";

  /// ```dart
  /// "Plus d'éléments"
  /// ```
  String get sortMostItems => """Plus d'éléments""";

  /// ```dart
  /// "Ajoutés récemment"
  /// ```
  String get sortRecentlyAdded => """Ajoutés récemment""";

  /// ```dart
  /// "Modifiés récemment"
  /// ```
  String get sortRecentlyChanged => """Modifiés récemment""";

  /// ```dart
  /// "Année"
  /// ```
  String get sortYear => """Année""";

  /// ```dart
  /// "Vous n'avez pas la permission de faire cela"
  /// ```
  String get permissionDenied =>
      """Vous n'avez pas la permission de faire cela""";

  /// ```dart
  /// "Connexion expirée"
  /// ```
  String get sessionExpiredTitle => """Connexion expirée""";

  /// ```dart
  /// "Le serveur n'accepte plus votre connexion. Vos données sont toujours là, et toute modification attendra que vous vous reconnectiez."
  /// ```
  String get sessionExpiredBody =>
      """Le serveur n'accepte plus votre connexion. Vos données sont toujours là, et toute modification attendra que vous vous reconnectiez.""";

  /// ```dart
  /// "Se reconnecter"
  /// ```
  String get signInAgain => """Se reconnecter""";

  /// ```dart
  /// "L'adresse du serveur a changé"
  /// ```
  String get serverMovedTitle => """L'adresse du serveur a changé""";

  /// ```dart
  /// "Votre serveur répond désormais à ${address}. Vos modifications attendent ici jusqu'à ce que l'app utilise la nouvelle adresse."
  /// ```
  String serverMovedBody(String address) =>
      """Votre serveur répond désormais à ${address}. Vos modifications attendent ici jusqu'à ce que l'app utilise la nouvelle adresse.""";

  /// ```dart
  /// "Votre serveur redirige les modifications vers une autre adresse, elles ne peuvent donc pas être enregistrées. Elles attendent ici jusqu'à ce que vous vous reconnectiez avec l'adresse actuelle du serveur."
  /// ```
  String get serverMovedUnknownBody =>
      """Votre serveur redirige les modifications vers une autre adresse, elles ne peuvent donc pas être enregistrées. Elles attendent ici jusqu'à ce que vous vous reconnectiez avec l'adresse actuelle du serveur.""";

  /// ```dart
  /// "Utiliser la nouvelle adresse"
  /// ```
  String get useNewAddress => """Utiliser la nouvelle adresse""";

  /// ```dart
  /// "Annuler"
  /// ```
  String get undo => """Annuler""";

  /// ```dart
  /// "Filtrer..."
  /// ```
  String get searchHint => """Filtrer...""";

  /// ```dart
  /// "Effacer la recherche"
  /// ```
  String get clearSearch => """Effacer la recherche""";
}

class LoginMessagesFr extends LoginMessages {
  final MessagesFr _parent;
  const LoginMessagesFr(this._parent) : super(_parent);

  /// ```dart
  /// "Connectez-vous à votre instance Nextcloud"
  /// ```
  String get connectToNextcloud =>
      """Connectez-vous à votre instance Nextcloud""";

  /// ```dart
  /// "URL du serveur"
  /// ```
  String get serverUrl => """URL du serveur""";

  /// ```dart
  /// "cloud.example.com"
  /// ```
  String get serverUrlHint => """cloud.example.com""";

  /// ```dart
  /// "Connexion"
  /// ```
  String get connect => """Connexion""";

  /// ```dart
  /// """
  /// En attente d'authentification...
  /// Veuillez terminer la connexion dans votre navigateur.
  /// """
  /// ```
  String get waitingForAuth => """En attente d'authentification...
Veuillez terminer la connexion dans votre navigateur.""";

  /// ```dart
  /// "Impossible de se connecter au serveur. Veuillez vérifier l'URL."
  /// ```
  String get couldNotConnect =>
      """Impossible de se connecter au serveur. Veuillez vérifier l'URL.""";

  /// ```dart
  /// "Échec de la connexion. Veuillez réessayer."
  /// ```
  String get loginFailed => """Échec de la connexion. Veuillez réessayer.""";

  /// ```dart
  /// "Voir les détails"
  /// ```
  String get seeDetails => """Voir les détails""";

  /// ```dart
  /// "Détails de l'erreur"
  /// ```
  String get errorDetailsTitle => """Détails de l'erreur""";

  /// ```dart
  /// "Certificat non approuvé"
  /// ```
  String get untrustedCertTitle => """Certificat non approuvé""";

  /// ```dart
  /// "${host} utilise un certificat que votre appareil ne reconnaît pas — généralement parce qu'il est auto-signé. Vérifiez que l'empreinte correspond à celle fournie par votre administrateur avant de l'approuver."
  /// ```
  String untrustedCertBody(String host) =>
      """${host} utilise un certificat que votre appareil ne reconnaît pas — généralement parce qu'il est auto-signé. Vérifiez que l'empreinte correspond à celle fournie par votre administrateur avant de l'approuver.""";

  /// ```dart
  /// "N'approuvez ce certificat que si vous reconnaissez l'empreinte. Approuver un certificat inattendu peut permettre à un attaquant de lire votre trafic."
  /// ```
  String get untrustedCertWarning =>
      """N'approuvez ce certificat que si vous reconnaissez l'empreinte. Approuver un certificat inattendu peut permettre à un attaquant de lire votre trafic.""";

  /// ```dart
  /// "Approuver le certificat"
  /// ```
  String get trustCertificate => """Approuver le certificat""";

  /// ```dart
  /// "Empreinte SHA-256"
  /// ```
  String get certFingerprint => """Empreinte SHA-256""";

  /// ```dart
  /// "Sujet"
  /// ```
  String get certSubject => """Sujet""";

  /// ```dart
  /// "Émetteur"
  /// ```
  String get certIssuer => """Émetteur""";

  /// ```dart
  /// "Validité"
  /// ```
  String get certValidity => """Validité""";

  /// ```dart
  /// "Se connecter avec un mot de passe d'application"
  /// ```
  String get useAppPassword =>
      """Se connecter avec un mot de passe d'application""";

  /// ```dart
  /// "Se connecter avec le navigateur"
  /// ```
  String get useBrowserLogin => """Se connecter avec le navigateur""";

  /// ```dart
  /// "Nom d'utilisateur"
  /// ```
  String get username => """Nom d'utilisateur""";

  /// ```dart
  /// "Mot de passe d'application"
  /// ```
  String get appPassword => """Mot de passe d'application""";

  /// ```dart
  /// "Créez un mot de passe d'application dans Nextcloud sous Paramètres → Sécurité → Appareils et sessions. Utilisez-le si la connexion par navigateur ne s'ouvre pas ou si votre serveur utilise un certificat auto-signé."
  /// ```
  String get appPasswordHelp =>
      """Créez un mot de passe d'application dans Nextcloud sous Paramètres → Sécurité → Appareils et sessions. Utilisez-le si la connexion par navigateur ne s'ouvre pas ou si votre serveur utilise un certificat auto-signé.""";

  /// ```dart
  /// "Veuillez saisir votre nom d'utilisateur et votre mot de passe d'application."
  /// ```
  String get appPasswordMissing =>
      """Veuillez saisir votre nom d'utilisateur et votre mot de passe d'application.""";

  /// ```dart
  /// "Se connecter"
  /// ```
  String get signIn => """Se connecter""";

  /// ```dart
  /// "Impossible de joindre le serveur. Vérifiez l'adresse ainsi que votre connexion réseau ou VPN."
  /// ```
  String get couldNotReachServer =>
      """Impossible de joindre le serveur. Vérifiez l'adresse ainsi que votre connexion réseau ou VPN.""";

  /// ```dart
  /// "Le serveur a mis trop de temps à répondre. Vérifiez votre connexion réseau ou VPN et réessayez."
  /// ```
  String get connectionTimeout =>
      """Le serveur a mis trop de temps à répondre. Vérifiez votre connexion réseau ou VPN et réessayez.""";

  /// ```dart
  /// "Connexion réussie, mais cet appareil n'a pas pu l'enregistrer. Effacez le stockage de Jukebox dans les réglages de l'appareil, puis reconnectez-vous."
  /// ```
  String get couldNotSaveSignIn =>
      """Connexion réussie, mais cet appareil n'a pas pu l'enregistrer. Effacez le stockage de Jukebox dans les réglages de l'appareil, puis reconnectez-vous.""";

  /// ```dart
  /// "Impossible de lire le certificat du serveur pour le vérifier. La connexion est peut-être instable ou le serveur injoignable."
  /// ```
  String get certProbeFailed =>
      """Impossible de lire le certificat du serveur pour le vérifier. La connexion est peut-être instable ou le serveur injoignable.""";
}

class HomeMessagesFr extends HomeMessages {
  final MessagesFr _parent;
  const HomeMessagesFr(this._parent) : super(_parent);

  /// ```dart
  /// "Jukebox n'est pas installé"
  /// ```
  String get serverAppMissingTitle => """Jukebox n'est pas installé""";

  /// ```dart
  /// "Cette application est un client pour l'application Jukebox sur Nextcloud. Il semble que Jukebox ne soit pas encore installé sur votre serveur. Demandez à votre administrateur de l'installer depuis le magasin d'applications Nextcloud, ou installez-le vous-même si vous avez un accès administrateur."
  /// ```
  String get serverAppMissingBody =>
      """Cette application est un client pour l'application Jukebox sur Nextcloud. Il semble que Jukebox ne soit pas encore installé sur votre serveur. Demandez à votre administrateur de l'installer depuis le magasin d'applications Nextcloud, ou installez-le vous-même si vous avez un accès administrateur.""";

  /// ```dart
  /// "Ouvrir les apps Nextcloud"
  /// ```
  String get openAppStore => """Ouvrir les apps Nextcloud""";

  /// ```dart
  /// "En savoir plus"
  /// ```
  String get learnMore => """En savoir plus""";

  /// ```dart
  /// "Jukebox doit être mis à jour"
  /// ```
  String get serverAppOutdatedTitle => """Jukebox doit être mis à jour""";

  /// ```dart
  /// "Cette application nécessite Jukebox ${version} ou une version plus récente sur votre Nextcloud. Demandez à votre administrateur de le mettre à jour depuis le magasin d'applications Nextcloud, ou faites-le vous-même si vous avez un accès administrateur."
  /// ```
  String serverAppOutdatedBody(String version) =>
      """Cette application nécessite Jukebox ${version} ou une version plus récente sur votre Nextcloud. Demandez à votre administrateur de le mettre à jour depuis le magasin d'applications Nextcloud, ou faites-le vous-même si vous avez un accès administrateur.""";
}

class NavMessagesFr extends NavMessages {
  final MessagesFr _parent;
  const NavMessagesFr(this._parent) : super(_parent);

  /// ```dart
  /// "Podcasts"
  /// ```
  String get podcasts => """Podcasts""";

  /// ```dart
  /// "Livres audio"
  /// ```
  String get audiobooks => """Livres audio""";

  /// ```dart
  /// "Musique"
  /// ```
  String get music => """Musique""";

  /// ```dart
  /// "Vidéos"
  /// ```
  String get videos => """Vidéos""";

  /// ```dart
  /// "Radio"
  /// ```
  String get radio => """Radio""";

  /// ```dart
  /// "Playlists"
  /// ```
  String get playlists => """Playlists""";
}

class PodcastsMessagesFr extends PodcastsMessages {
  final MessagesFr _parent;
  const PodcastsMessagesFr(this._parent) : super(_parent);

  /// ```dart
  /// "Reprendre l'écoute"
  /// ```
  String get continueListening => """Reprendre l'écoute""";

  /// ```dart
  /// "Abonnements"
  /// ```
  String get subscriptions => """Abonnements""";

  /// ```dart
  /// "Aucun podcast pour le moment"
  /// ```
  String get emptyTitle => """Aucun podcast pour le moment""";

  /// ```dart
  /// "Les podcasts auxquels vous vous abonnez dans Jukebox sur Nextcloud apparaissent ici."
  /// ```
  String get emptyBody =>
      """Les podcasts auxquels vous vous abonnez dans Jukebox sur Nextcloud apparaissent ici.""";

  /// ```dart
  /// "Impossible de charger vos podcasts"
  /// ```
  String get loadFailed => """Impossible de charger vos podcasts""";

  /// ```dart
  /// "Impossible de charger les épisodes"
  /// ```
  String get episodesLoadFailed => """Impossible de charger les épisodes""";

  /// ```dart
  /// "Afficher en grille"
  /// ```
  String get showAsGrid => """Afficher en grille""";

  /// ```dart
  /// "Afficher en liste"
  /// ```
  String get showAsList => """Afficher en liste""";

  /// ```dart
  /// "Favori"
  /// ```
  String get favorite => """Favori""";

  /// ```dart
  /// "Écouté"
  /// ```
  String get played => """Écouté""";

  /// ```dart
  /// "Enregistré sur le serveur"
  /// ```
  String get downloaded => """Enregistré sur le serveur""";

  /// ```dart
  /// "Encore ${time}"
  /// ```
  String timeLeft(String time) => """Encore ${time}""";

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
  /// "Moins d'une minute"
  /// ```
  String get durationUnderMinute => """Moins d'une minute""";

  /// ```dart
  /// "Les plus récents d'abord"
  /// ```
  String get newestFirst => """Les plus récents d'abord""";

  /// ```dart
  /// "Les plus anciens d'abord"
  /// ```
  String get oldestFirst => """Les plus anciens d'abord""";

  /// ```dart
  /// "Masquer les épisodes écoutés"
  /// ```
  String get hidePlayed => """Masquer les épisodes écoutés""";

  /// ```dart
  /// "${_plural(count, one: '1 épisode', many: '${count} épisodes')}"
  /// ```
  String episodeCount(int count) =>
      """${_plural(count, one: '1 épisode', many: '${count} épisodes')}""";

  /// ```dart
  /// "Aucun épisode pour le moment"
  /// ```
  String get noEpisodes => """Aucun épisode pour le moment""";

  /// ```dart
  /// "Vous avez écouté tous les épisodes"
  /// ```
  String get allEpisodesPlayed => """Vous avez écouté tous les épisodes""";

  /// ```dart
  /// "Afficher plus"
  /// ```
  String get showMore => """Afficher plus""";

  /// ```dart
  /// "Afficher moins"
  /// ```
  String get showLess => """Afficher moins""";

  /// ```dart
  /// "Notes de l'épisode"
  /// ```
  String get showNotes => """Notes de l'épisode""";

  /// ```dart
  /// "Cet épisode n'a pas de notes."
  /// ```
  String get noShowNotes => """Cet épisode n'a pas de notes.""";

  /// ```dart
  /// "Impossible de charger les notes"
  /// ```
  String get notesLoadFailed => """Impossible de charger les notes""";

  /// ```dart
  /// "Impossible d'enregistrer le réglage"
  /// ```
  String get settingFailed => """Impossible d'enregistrer le réglage""";

  /// ```dart
  /// "Épisode sans titre"
  /// ```
  String get untitledEpisode => """Épisode sans titre""";

  /// ```dart
  /// "Marquer comme écouté"
  /// ```
  String get markPlayed => """Marquer comme écouté""";

  /// ```dart
  /// "Marquer comme écouté jusqu'ici"
  /// ```
  String get markPlayedUpToHere => """Marquer comme écouté jusqu'ici""";

  /// ```dart
  /// "Marquer comme non écouté"
  /// ```
  String get markUnplayed => """Marquer comme non écouté""";
}

class AudiobooksMessagesFr extends AudiobooksMessages {
  final MessagesFr _parent;
  const AudiobooksMessagesFr(this._parent) : super(_parent);

  /// ```dart
  /// "Reprendre l'écoute"
  /// ```
  String get continueListening => """Reprendre l'écoute""";

  /// ```dart
  /// "Bibliothèque"
  /// ```
  String get library => """Bibliothèque""";

  /// ```dart
  /// "Aucun livre audio pour le moment"
  /// ```
  String get emptyTitle => """Aucun livre audio pour le moment""";

  /// ```dart
  /// "Les livres audio des dossiers analysés par Jukebox sur Nextcloud apparaissent ici."
  /// ```
  String get emptyBody =>
      """Les livres audio des dossiers analysés par Jukebox sur Nextcloud apparaissent ici.""";

  /// ```dart
  /// "Impossible de charger vos livres audio"
  /// ```
  String get loadFailed => """Impossible de charger vos livres audio""";

  /// ```dart
  /// "Impossible de charger ce livre audio"
  /// ```
  String get bookLoadFailed => """Impossible de charger ce livre audio""";

  /// ```dart
  /// "Écoutés récemment"
  /// ```
  String get sortRecentlyListened => """Écoutés récemment""";

  /// ```dart
  /// "Titre"
  /// ```
  String get sortTitle => """Titre""";

  /// ```dart
  /// "Auteur"
  /// ```
  String get sortAuthor => """Auteur""";

  /// ```dart
  /// "Ajoutés récemment"
  /// ```
  String get sortRecentlyAdded => """Ajoutés récemment""";

  /// ```dart
  /// "Séries"
  /// ```
  String get bySeries => """Séries""";

  /// ```dart
  /// "Auteur"
  /// ```
  String get author => """Auteur""";

  /// ```dart
  /// "Tous les auteurs"
  /// ```
  String get allAuthors => """Tous les auteurs""";

  /// ```dart
  /// "Hors série"
  /// ```
  String get noSeries => """Hors série""";

  /// ```dart
  /// "${series} n° ${index}"
  /// ```
  String seriesNumber(String series, String index) =>
      """${series} n° ${index}""";

  /// ```dart
  /// "Lu par ${narrator}"
  /// ```
  String narratedBy(String narrator) => """Lu par ${narrator}""";

  /// ```dart
  /// "Lire"
  /// ```
  String get play => """Lire""";

  /// ```dart
  /// "Reprendre"
  /// ```
  String get continueBook => """Reprendre""";

  /// ```dart
  /// "Réécouter"
  /// ```
  String get listenAgain => """Réécouter""";

  /// ```dart
  /// "Terminé"
  /// ```
  String get finished => """Terminé""";

  /// ```dart
  /// "${chapter}, à ${time}"
  /// ```
  String atChapter(String chapter, String time) => """${chapter}, à ${time}""";

  /// ```dart
  /// "${_plural(count, one: '1 chapitre', many: '${count} chapitres')}"
  /// ```
  String chapterCount(int count) =>
      """${_plural(count, one: '1 chapitre', many: '${count} chapitres')}""";

  /// ```dart
  /// "Chapitre ${number}"
  /// ```
  String chapterNumber(int number) => """Chapitre ${number}""";

  /// ```dart
  /// "Écouté"
  /// ```
  String get listened => """Écouté""";

  /// ```dart
  /// "Vous en êtes ici"
  /// ```
  String get currentChapter => """Vous en êtes ici""";

  /// ```dart
  /// "Signets"
  /// ```
  String get bookmarks => """Signets""";

  /// ```dart
  /// "Aucun signet dans ce livre."
  /// ```
  String get noBookmarks => """Aucun signet dans ce livre.""";

  /// ```dart
  /// "Chapitres"
  /// ```
  String get chapters => """Chapitres""";

  /// ```dart
  /// "Encore ${time} dans le livre"
  /// ```
  String leftInBook(String time) => """Encore ${time} dans le livre""";

  /// ```dart
  /// "Afficher le temps du livre entier"
  /// ```
  String get showBookTime => """Afficher le temps du livre entier""";

  /// ```dart
  /// "Afficher le temps de ce chapitre"
  /// ```
  String get showChapterTime => """Afficher le temps de ce chapitre""";

  /// ```dart
  /// "Marquer ce passage"
  /// ```
  String get addBookmark => """Marquer ce passage""";

  /// ```dart
  /// "Note"
  /// ```
  String get bookmarkNote => """Note""";

  /// ```dart
  /// "Facultatif"
  /// ```
  String get bookmarkNoteHint => """Facultatif""";

  /// ```dart
  /// "Ajouter le signet"
  /// ```
  String get saveBookmark => """Ajouter le signet""";

  /// ```dart
  /// "Signet ajouté"
  /// ```
  String get bookmarkAdded => """Signet ajouté""";

  /// ```dart
  /// "Modifier la note"
  /// ```
  String get editNote => """Modifier la note""";

  /// ```dart
  /// "Enregistrer"
  /// ```
  String get saveNote => """Enregistrer""";

  /// ```dart
  /// "Supprimer le signet"
  /// ```
  String get deleteBookmark => """Supprimer le signet""";

  /// ```dart
  /// "Signet supprimé"
  /// ```
  String get bookmarkDeleted => """Signet supprimé""";

  /// ```dart
  /// "Marquer comme écouté"
  /// ```
  String get markListened => """Marquer comme écouté""";

  /// ```dart
  /// "Marquer comme non écouté"
  /// ```
  String get markNotListened => """Marquer comme non écouté""";

  /// ```dart
  /// "Marquer comme écouté jusqu'ici"
  /// ```
  String get markListenedUpToHere => """Marquer comme écouté jusqu'ici""";
}

class MusicMessagesFr extends MusicMessages {
  final MessagesFr _parent;
  const MusicMessagesFr(this._parent) : super(_parent);

  /// ```dart
  /// "Albums"
  /// ```
  String get albums => """Albums""";

  /// ```dart
  /// "Artistes"
  /// ```
  String get artists => """Artistes""";

  /// ```dart
  /// "Titres"
  /// ```
  String get tracks => """Titres""";

  /// ```dart
  /// "Genres"
  /// ```
  String get genres => """Genres""";

  /// ```dart
  /// "Aucune musique pour le moment"
  /// ```
  String get emptyTitle => """Aucune musique pour le moment""";

  /// ```dart
  /// "La musique des dossiers analysés par Jukebox sur Nextcloud apparaît ici."
  /// ```
  String get emptyBody =>
      """La musique des dossiers analysés par Jukebox sur Nextcloud apparaît ici.""";

  /// ```dart
  /// "Impossible de charger votre musique"
  /// ```
  String get loadFailed => """Impossible de charger votre musique""";

  /// ```dart
  /// "Impossible de charger cet album"
  /// ```
  String get albumLoadFailed => """Impossible de charger cet album""";

  /// ```dart
  /// "Impossible de charger cet artiste"
  /// ```
  String get artistLoadFailed => """Impossible de charger cet artiste""";

  /// ```dart
  /// "Impossible de charger ce genre"
  /// ```
  String get genreLoadFailed => """Impossible de charger ce genre""";

  /// ```dart
  /// "Titre"
  /// ```
  String get sortTitle => """Titre""";

  /// ```dart
  /// "Artiste"
  /// ```
  String get sortArtist => """Artiste""";

  /// ```dart
  /// "Album"
  /// ```
  String get sortAlbum => """Album""";

  /// ```dart
  /// "Année"
  /// ```
  String get sortYear => """Année""";

  /// ```dart
  /// "Ajoutés récemment"
  /// ```
  String get sortRecentlyAdded => """Ajoutés récemment""";

  /// ```dart
  /// "Afficher en grille"
  /// ```
  String get showAsGrid => """Afficher en grille""";

  /// ```dart
  /// "Afficher en liste"
  /// ```
  String get showAsList => """Afficher en liste""";

  /// ```dart
  /// "Album inconnu"
  /// ```
  String get unknownAlbum => """Album inconnu""";

  /// ```dart
  /// "Artiste inconnu"
  /// ```
  String get unknownArtist => """Artiste inconnu""";

  /// ```dart
  /// "Sans titre"
  /// ```
  String get untitledTrack => """Sans titre""";

  /// ```dart
  /// "Disque ${number}"
  /// ```
  String disc(int number) => """Disque ${number}""";

  /// ```dart
  /// "${_plural(count, one: '1 titre', many: '${count} titres')}"
  /// ```
  String trackCount(int count) =>
      """${_plural(count, one: '1 titre', many: '${count} titres')}""";
}

class RadioMessagesFr extends RadioMessages {
  final MessagesFr _parent;
  const RadioMessagesFr(this._parent) : super(_parent);

  /// ```dart
  /// "Favoris"
  /// ```
  String get favorites => """Favoris""";

  /// ```dart
  /// "Vos stations"
  /// ```
  String get stations => """Vos stations""";

  /// ```dart
  /// "Aucune station pour le moment"
  /// ```
  String get emptyTitle => """Aucune station pour le moment""";

  /// ```dart
  /// "Trouvez des stations de radio du monde entier et gardez ici celles qui vous plaisent."
  /// ```
  String get emptyBody =>
      """Trouvez des stations de radio du monde entier et gardez ici celles qui vous plaisent.""";

  /// ```dart
  /// "Impossible de charger vos stations de radio"
  /// ```
  String get loadFailed => """Impossible de charger vos stations de radio""";

  /// ```dart
  /// "Rechercher des stations"
  /// ```
  String get search => """Rechercher des stations""";

  /// ```dart
  /// "Impossible de rechercher des stations"
  /// ```
  String get searchFailed => """Impossible de rechercher des stations""";

  /// ```dart
  /// "Aucune station ne correspond"
  /// ```
  String get noResults => """Aucune station ne correspond""";

  /// ```dart
  /// "Enregistrée"
  /// ```
  String get saved => """Enregistrée""";

  /// ```dart
  /// "Enregistrer"
  /// ```
  String get save => """Enregistrer""";

  /// ```dart
  /// "Enregistrer la station"
  /// ```
  String get saveStation => """Enregistrer la station""";

  /// ```dart
  /// "En cours de lecture"
  /// ```
  String get nowPlaying => """En cours de lecture""";

  /// ```dart
  /// "Genres"
  /// ```
  String get genres => """Genres""";

  /// ```dart
  /// "Populaires près de chez vous"
  /// ```
  String get popularNearby => """Populaires près de chez vous""";

  /// ```dart
  /// "Stations populaires"
  /// ```
  String get popularWorldwide => """Stations populaires""";

  /// ```dart
  /// "Impossible de charger les stations populaires"
  /// ```
  String get popularFailed =>
      """Impossible de charger les stations populaires""";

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
  /// "Classique"
  /// ```
  String get genreClassical => """Classique""";

  /// ```dart
  /// "Actualités"
  /// ```
  String get genreNews => """Actualités""";

  /// ```dart
  /// "Débats"
  /// ```
  String get genreTalk => """Débats""";

  /// ```dart
  /// "Électronique"
  /// ```
  String get genreElectronic => """Électronique""";

  /// ```dart
  /// "Hip-hop"
  /// ```
  String get genreHipHop => """Hip-hop""";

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
  /// "Chill-out"
  /// ```
  String get genreChillout => """Chill-out""";

  /// ```dart
  /// "${name} ajoutée"
  /// ```
  String added(String name) => """${name} ajoutée""";

  /// ```dart
  /// "Impossible d'ajouter ${name}"
  /// ```
  String addFailed(String name) => """Impossible d'ajouter ${name}""";

  /// ```dart
  /// "Retirer la station"
  /// ```
  String get remove => """Retirer la station""";

  /// ```dart
  /// "${name} retirée"
  /// ```
  String removed(String name) => """${name} retirée""";

  /// ```dart
  /// "Impossible de retirer ${name}"
  /// ```
  String removeFailed(String name) => """Impossible de retirer ${name}""";

  /// ```dart
  /// "Ajouter aux favoris"
  /// ```
  String get favorite => """Ajouter aux favoris""";

  /// ```dart
  /// "Retirer des favoris"
  /// ```
  String get unfavorite => """Retirer des favoris""";

  /// ```dart
  /// "Impossible de modifier vos favoris"
  /// ```
  String get favoriteFailed => """Impossible de modifier vos favoris""";

  /// ```dart
  /// "Station sans nom"
  /// ```
  String get untitled => """Station sans nom""";

  /// ```dart
  /// "Afficher en grille"
  /// ```
  String get showAsGrid => """Afficher en grille""";

  /// ```dart
  /// "Afficher en liste"
  /// ```
  String get showAsList => """Afficher en liste""";
}

class VideosMessagesFr extends VideosMessages {
  final MessagesFr _parent;
  const VideosMessagesFr(this._parent) : super(_parent);

  /// ```dart
  /// "Reprendre"
  /// ```
  String get continueWatching => """Reprendre""";

  /// ```dart
  /// "Séries"
  /// ```
  String get shows => """Séries""";

  /// ```dart
  /// "Autres vidéos"
  /// ```
  String get otherVideos => """Autres vidéos""";

  /// ```dart
  /// "Aucune vidéo pour l’instant"
  /// ```
  String get emptyTitle => """Aucune vidéo pour l’instant""";

  /// ```dart
  /// "Les vidéos de vos fichiers Nextcloud apparaissent ici dès que Jukebox les trouve."
  /// ```
  String get emptyBody =>
      """Les vidéos de vos fichiers Nextcloud apparaissent ici dès que Jukebox les trouve.""";

  /// ```dart
  /// "Impossible de charger vos vidéos"
  /// ```
  String get loadFailed => """Impossible de charger vos vidéos""";

  /// ```dart
  /// "Impossible de charger cette série"
  /// ```
  String get seriesLoadFailed => """Impossible de charger cette série""";

  /// ```dart
  /// "Impossible de lire cette vidéo"
  /// ```
  String get playFailed => """Impossible de lire cette vidéo""";

  /// ```dart
  /// "${_plural(count, one: '1 saison', many: '${count} saisons')}"
  /// ```
  String seasonCount(int count) =>
      """${_plural(count, one: '1 saison', many: '${count} saisons')}""";

  /// ```dart
  /// "${_plural(count, one: '1 épisode', many: '${count} épisodes')}"
  /// ```
  String episodeCount(int count) =>
      """${_plural(count, one: '1 épisode', many: '${count} épisodes')}""";

  /// ```dart
  /// "Saison ${number}"
  /// ```
  String season(int number) => """Saison ${number}""";

  /// ```dart
  /// "Épisodes spéciaux"
  /// ```
  String get specials => """Épisodes spéciaux""";

  /// ```dart
  /// "Lire la saison"
  /// ```
  String get playSeason => """Lire la saison""";

  /// ```dart
  /// "Tout lire"
  /// ```
  String get playAll => """Tout lire""";

  /// ```dart
  /// "Épisode ${number} · ${title}"
  /// ```
  String episodeTitle(int number, String title) =>
      """Épisode ${number} · ${title}""";

  /// ```dart
  /// "Épisode ${number}"
  /// ```
  String episodeNumber(int number) => """Épisode ${number}""";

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
  /// "Vu"
  /// ```
  String get watched => """Vu""";

  /// ```dart
  /// "Plein écran"
  /// ```
  String get fullscreen => """Plein écran""";

  /// ```dart
  /// "Quitter le plein écran"
  /// ```
  String get exitFullscreen => """Quitter le plein écran""";

  /// ```dart
  /// "Sous-titres"
  /// ```
  String get subtitles => """Sous-titres""";

  /// ```dart
  /// "Désactivés"
  /// ```
  String get subtitlesOff => """Désactivés""";

  /// ```dart
  /// "Vidéos"
  /// ```
  String get tabVideos => """Vidéos""";

  /// ```dart
  /// "YouTube"
  /// ```
  String get tabYouTube => """YouTube""";
}

class YoutubeMessagesFr extends YoutubeMessages {
  final MessagesFr _parent;
  const YoutubeMessagesFr(this._parent) : super(_parent);

  /// ```dart
  /// "Toutes les vidéos"
  /// ```
  String get allVideos => """Toutes les vidéos""";

  /// ```dart
  /// "Pas encore de vidéos YouTube"
  /// ```
  String get emptyTitle => """Pas encore de vidéos YouTube""";

  /// ```dart
  /// "Collez le lien d’une vidéo YouTube pour l’ajouter, ou d’une chaîne pour la suivre et recevoir ses nouvelles vidéos. Elles se lisent ici, dans le lecteur de YouTube."
  /// ```
  String get emptyBody =>
      """Collez le lien d’une vidéo YouTube pour l’ajouter, ou d’une chaîne pour la suivre et recevoir ses nouvelles vidéos. Elles se lisent ici, dans le lecteur de YouTube.""";

  /// ```dart
  /// "Impossible de charger vos vidéos YouTube"
  /// ```
  String get loadFailed => """Impossible de charger vos vidéos YouTube""";

  /// ```dart
  /// "Nouveau"
  /// ```
  String get newBadge => """Nouveau""";

  /// ```dart
  /// "Chaînes"
  /// ```
  String get channels => """Chaînes""";

  /// ```dart
  /// "Pas encore de chaînes"
  /// ```
  String get noChannelsTitle => """Pas encore de chaînes""";

  /// ```dart
  /// "Ajoutez le lien d’une chaîne pour la suivre et recevoir ses nouvelles vidéos."
  /// ```
  String get noChannelsBody =>
      """Ajoutez le lien d’une chaîne pour la suivre et recevoir ses nouvelles vidéos.""";

  /// ```dart
  /// "Ajouter une vidéo ou une chaîne"
  /// ```
  String get add => """Ajouter une vidéo ou une chaîne""";

  /// ```dart
  /// "Lien d’une vidéo ou d’une chaîne YouTube"
  /// ```
  String get linkLabel => """Lien d’une vidéo ou d’une chaîne YouTube""";

  /// ```dart
  /// "https://www.youtube.com/…"
  /// ```
  String get linkHint => """https://www.youtube.com/…""";

  /// ```dart
  /// "Ajouter la vidéo"
  /// ```
  String get addVideo => """Ajouter la vidéo""";

  /// ```dart
  /// "Suivre la chaîne"
  /// ```
  String get followChannel => """Suivre la chaîne""";

  /// ```dart
  /// "« ${title} » ajoutée"
  /// ```
  String added(String title) => """« ${title} » ajoutée""";

  /// ```dart
  /// "Vous suivez ${channel}"
  /// ```
  String followingChannel(String channel) => """Vous suivez ${channel}""";

  /// ```dart
  /// "Impossible d’ajouter la vidéo"
  /// ```
  String get addFailed => """Impossible d’ajouter la vidéo""";

  /// ```dart
  /// "Impossible de suivre la chaîne"
  /// ```
  String get followFailed => """Impossible de suivre la chaîne""";

  /// ```dart
  /// "Ce n’est pas un lien vers une vidéo ou une chaîne YouTube"
  /// ```
  String get notYouTube =>
      """Ce n’est pas un lien vers une vidéo ou une chaîne YouTube""";

  /// ```dart
  /// "Chercher de nouvelles vidéos sur les chaînes"
  /// ```
  String get checkChannels =>
      """Chercher de nouvelles vidéos sur les chaînes""";

  /// ```dart
  /// "${_plural(count, one: '1 nouvelle vidéo', many: '${count} nouvelles vidéos')}"
  /// ```
  String newVideos(int count) =>
      """${_plural(count, one: '1 nouvelle vidéo', many: '${count} nouvelles vidéos')}""";

  /// ```dart
  /// "Aucune nouvelle vidéo"
  /// ```
  String get noNewVideos => """Aucune nouvelle vidéo""";

  /// ```dart
  /// "Impossible de vérifier les chaînes"
  /// ```
  String get checkFailed => """Impossible de vérifier les chaînes""";

  /// ```dart
  /// "Prévenir des nouvelles vidéos"
  /// ```
  String get notify => """Prévenir des nouvelles vidéos""";

  /// ```dart
  /// "Impossible de modifier les notifications de cette chaîne"
  /// ```
  String get notifyFailed =>
      """Impossible de modifier les notifications de cette chaîne""";

  /// ```dart
  /// "Ne plus suivre"
  /// ```
  String get unfollow => """Ne plus suivre""";

  /// ```dart
  /// "Ne plus suivre ${channel} ?"
  /// ```
  String unfollowTitle(String channel) => """Ne plus suivre ${channel} ?""";

  /// ```dart
  /// "Ses vidéos partent aussi, sauf celles qui sont dans une playlist."
  /// ```
  String get unfollowBody =>
      """Ses vidéos partent aussi, sauf celles qui sont dans une playlist.""";

  /// ```dart
  /// "Impossible de ne plus suivre la chaîne"
  /// ```
  String get unfollowFailed => """Impossible de ne plus suivre la chaîne""";

  /// ```dart
  /// "Ouvrir sur YouTube"
  /// ```
  String get openOnYouTube => """Ouvrir sur YouTube""";

  /// ```dart
  /// "Retirer"
  /// ```
  String get remove => """Retirer""";

  /// ```dart
  /// "Impossible de retirer la vidéo"
  /// ```
  String get removeFailed => """Impossible de retirer la vidéo""";

  /// ```dart
  /// "Impossible de lire cette chaîne : ${error}"
  /// ```
  String channelProblem(String error) =>
      """Impossible de lire cette chaîne : ${error}""";

  /// ```dart
  /// "Les vidéos YouTube ne peuvent pas être téléchargées"
  /// ```
  String get notDownloadable =>
      """Les vidéos YouTube ne peuvent pas être téléchargées""";

  /// ```dart
  /// "Sur cet ordinateur, les vidéos YouTube s’ouvrent dans votre navigateur"
  /// ```
  String get opensInBrowser =>
      """Sur cet ordinateur, les vidéos YouTube s’ouvrent dans votre navigateur""";

  /// ```dart
  /// "YouTube dans Jukebox"
  /// ```
  String get about => """YouTube dans Jukebox""";

  /// ```dart
  /// "Les vidéos se lisent dans le lecteur de YouTube, avec ses commandes. Elles se mettent en pause quand vous quittez l’app, et ne peuvent être ni téléchargées ni diffusées."
  /// ```
  String get aboutPlayer =>
      """Les vidéos se lisent dans le lecteur de YouTube, avec ses commandes. Elles se mettent en pause quand vous quittez l’app, et ne peuvent être ni téléchargées ni diffusées.""";

  /// ```dart
  /// "Quand vous quittez l’app, la vidéo continue en image dans l’image."
  /// ```
  String get aboutPip =>
      """Quand vous quittez l’app, la vidéo continue en image dans l’image.""";

  /// ```dart
  /// "Sur iPhone et iPad, les vidéos YouTube n’ont pas d’image dans l’image."
  /// ```
  String get aboutNoPip =>
      """Sur iPhone et iPad, les vidéos YouTube n’ont pas d’image dans l’image.""";

  /// ```dart
  /// "Sur cet ordinateur, les vidéos YouTube s’ouvrent dans votre navigateur."
  /// ```
  String get aboutBrowser =>
      """Sur cet ordinateur, les vidéos YouTube s’ouvrent dans votre navigateur.""";

  /// ```dart
  /// "Ce n’est pas une vidéo YouTube valide"
  /// ```
  String get errorInvalid => """Ce n’est pas une vidéo YouTube valide""";

  /// ```dart
  /// "Le lecteur de YouTube ne peut pas lire cette vidéo ici"
  /// ```
  String get errorPlayer =>
      """Le lecteur de YouTube ne peut pas lire cette vidéo ici""";

  /// ```dart
  /// "Cette vidéo est privée ou n’est plus sur YouTube"
  /// ```
  String get errorGone =>
      """Cette vidéo est privée ou n’est plus sur YouTube""";

  /// ```dart
  /// "Cette vidéo ne peut pas être lue en dehors de YouTube"
  /// ```
  String get errorEmbedding =>
      """Cette vidéo ne peut pas être lue en dehors de YouTube""";

  /// ```dart
  /// "YouTube n’a pas pu lire cette vidéo"
  /// ```
  String get errorOther => """YouTube n’a pas pu lire cette vidéo""";

  /// ```dart
  /// "Fermer la vidéo"
  /// ```
  String get closePlayer => """Fermer la vidéo""";
}

class PlaylistsMessagesFr extends PlaylistsMessages {
  final MessagesFr _parent;
  const PlaylistsMessagesFr(this._parent) : super(_parent);

  /// ```dart
  /// "Vos playlists"
  /// ```
  String get yours => """Vos playlists""";

  /// ```dart
  /// "Partagées avec vous"
  /// ```
  String get sharedWithYou => """Partagées avec vous""";

  /// ```dart
  /// "Aucune playlist"
  /// ```
  String get emptyTitle => """Aucune playlist""";

  /// ```dart
  /// "Créez-en une ici, ou utilisez « Ajouter à une playlist… » sur un titre, un album, un épisode ou un chapitre de livre audio."
  /// ```
  String get emptyBody =>
      """Créez-en une ici, ou utilisez « Ajouter à une playlist… » sur un titre, un album, un épisode ou un chapitre de livre audio.""";

  /// ```dart
  /// "Impossible de charger vos playlists"
  /// ```
  String get loadFailed => """Impossible de charger vos playlists""";

  /// ```dart
  /// "Impossible de charger cette playlist"
  /// ```
  String get playlistLoadFailed => """Impossible de charger cette playlist""";

  /// ```dart
  /// "Nouvelle playlist"
  /// ```
  String get newPlaylist => """Nouvelle playlist""";

  /// ```dart
  /// "Nom"
  /// ```
  String get name => """Nom""";

  /// ```dart
  /// "Créer"
  /// ```
  String get create => """Créer""";

  /// ```dart
  /// "Renommer"
  /// ```
  String get rename => """Renommer""";

  /// ```dart
  /// "Renommer la playlist"
  /// ```
  String get renameTitle => """Renommer la playlist""";

  /// ```dart
  /// "Modifier la description"
  /// ```
  String get editDescription => """Modifier la description""";

  /// ```dart
  /// "Description"
  /// ```
  String get description => """Description""";

  /// ```dart
  /// "Enregistrer"
  /// ```
  String get save => """Enregistrer""";

  /// ```dart
  /// "Supprimer la playlist"
  /// ```
  String get delete => """Supprimer la playlist""";

  /// ```dart
  /// "Supprimer « ${name} » ?"
  /// ```
  String deleteTitle(String name) => """Supprimer « ${name} » ?""";

  /// ```dart
  /// "Son contenu reste dans votre bibliothèque."
  /// ```
  String get deleteBody => """Son contenu reste dans votre bibliothèque.""";

  /// ```dart
  /// "Supprimer"
  /// ```
  String get deleteConfirm => """Supprimer""";

  /// ```dart
  /// "« ${name} » supprimée"
  /// ```
  String deleted(String name) => """« ${name} » supprimée""";

  /// ```dart
  /// "« ${name} » créée"
  /// ```
  String created(String name) => """« ${name} » créée""";

  /// ```dart
  /// "Playlist intelligente"
  /// ```
  String get smart => """Playlist intelligente""";

  /// ```dart
  /// "Ses règles choisissent son contenu. Modifiez les règles sur le web."
  /// ```
  String get smartNote =>
      """Ses règles choisissent son contenu. Modifiez les règles sur le web.""";

  /// ```dart
  /// "Partagée par ${owner}"
  /// ```
  String sharedBy(String owner) => """Partagée par ${owner}""";

  /// ```dart
  /// "Seule la personne à qui elle appartient peut la modifier."
  /// ```
  String get readOnly =>
      """Seule la personne à qui elle appartient peut la modifier.""";

  /// ```dart
  /// "${_plural(count, one: '1 élément', many: '${count} éléments')}"
  /// ```
  String itemCount(int count) =>
      """${_plural(count, one: '1 élément', many: '${count} éléments')}""";

  /// ```dart
  /// "Reprendre"
  /// ```
  String get continuePlaying => """Reprendre""";

  /// ```dart
  /// "Depuis le début"
  /// ```
  String get fromStart => """Depuis le début""";

  /// ```dart
  /// "Rien ici"
  /// ```
  String get nothingHere => """Rien ici""";

  /// ```dart
  /// "Utilisez « Ajouter à une playlist… » sur un titre, un album, un épisode ou un chapitre de livre audio."
  /// ```
  String get nothingHereBody =>
      """Utilisez « Ajouter à une playlist… » sur un titre, un album, un épisode ou un chapitre de livre audio.""";

  /// ```dart
  /// "Rien dans cette playlist ne se lit dans l'app"
  /// ```
  String get nothingPlayable =>
      """Rien dans cette playlist ne se lit dans l'app""";

  /// ```dart
  /// "Se lit sur le web"
  /// ```
  String get playsOnWeb => """Se lit sur le web""";

  /// ```dart
  /// "N'est plus disponible"
  /// ```
  String get unavailable => """N'est plus disponible""";

  /// ```dart
  /// "Titre"
  /// ```
  String get kindTrack => """Titre""";

  /// ```dart
  /// "Épisode de podcast"
  /// ```
  String get kindEpisode => """Épisode de podcast""";

  /// ```dart
  /// "Vidéo"
  /// ```
  String get kindVideo => """Vidéo""";

  /// ```dart
  /// "YouTube"
  /// ```
  String get kindYouTube => """YouTube""";

  /// ```dart
  /// "Station de radio"
  /// ```
  String get kindRadio => """Station de radio""";

  /// ```dart
  /// "Chapitre de livre audio"
  /// ```
  String get kindChapter => """Chapitre de livre audio""";

  /// ```dart
  /// "Ajouter à une playlist…"
  /// ```
  String get addToPlaylist => """Ajouter à une playlist…""";

  /// ```dart
  /// "Vous n'avez aucune playlist à laquelle ajouter."
  /// ```
  String get noPlaylists =>
      """Vous n'avez aucune playlist à laquelle ajouter.""";

  /// ```dart
  /// "${_plural(count, one: '1 élément ajouté à « ${name} »', many: '${count} éléments ajoutés à « ${name} »')}"
  /// ```
  String addedTo(int count, String name) =>
      """${_plural(count, one: '1 élément ajouté à « ${name} »', many: '${count} éléments ajoutés à « ${name} »')}""";

  /// ```dart
  /// "Rien n'a pu être ajouté"
  /// ```
  String get nothingAdded => """Rien n'a pu être ajouté""";

  /// ```dart
  /// "Impossible d'ajouter à la playlist"
  /// ```
  String get addFailed => """Impossible d'ajouter à la playlist""";

  /// ```dart
  /// "Impossible de créer la playlist"
  /// ```
  String get createFailed => """Impossible de créer la playlist""";

  /// ```dart
  /// "Impossible d'enregistrer la playlist"
  /// ```
  String get saveFailed => """Impossible d'enregistrer la playlist""";

  /// ```dart
  /// "Impossible de supprimer la playlist"
  /// ```
  String get deleteFailed => """Impossible de supprimer la playlist""";

  /// ```dart
  /// "Retirer de la playlist"
  /// ```
  String get remove => """Retirer de la playlist""";

  /// ```dart
  /// "Retiré de la playlist"
  /// ```
  String get removed => """Retiré de la playlist""";

  /// ```dart
  /// "Impossible de le retirer"
  /// ```
  String get removeFailed => """Impossible de le retirer""";

  /// ```dart
  /// "Impossible de le déplacer"
  /// ```
  String get moveFailed => """Impossible de le déplacer""";

  /// ```dart
  /// "Faites glisser pour réordonner"
  /// ```
  String get dragToReorder => """Faites glisser pour réordonner""";
}

class PlayerMessagesFr extends PlayerMessages {
  final MessagesFr _parent;
  const PlayerMessagesFr(this._parent) : super(_parent);

  /// ```dart
  /// "Lecture"
  /// ```
  String get notificationChannel => """Lecture""";

  /// ```dart
  /// "En cours de lecture"
  /// ```
  String get nowPlaying => """En cours de lecture""";

  /// ```dart
  /// "Lecteur"
  /// ```
  String get miniPlayer => """Lecteur""";

  /// ```dart
  /// "En lecture"
  /// ```
  String get playing => """En lecture""";

  /// ```dart
  /// "En pause"
  /// ```
  String get paused => """En pause""";

  /// ```dart
  /// "Lire"
  /// ```
  String get play => """Lire""";

  /// ```dart
  /// "Pause"
  /// ```
  String get pause => """Pause""";

  /// ```dart
  /// "Reprendre"
  /// ```
  String get resume => """Reprendre""";

  /// ```dart
  /// "Lire ensuite"
  /// ```
  String get playNext => """Lire ensuite""";

  /// ```dart
  /// "Ajouter à la file d'attente"
  /// ```
  String get addToQueue => """Ajouter à la file d'attente""";

  /// ```dart
  /// "Sera lu ensuite"
  /// ```
  String get playingNext => """Sera lu ensuite""";

  /// ```dart
  /// "Ajouté à la file d'attente"
  /// ```
  String get addedToQueue => """Ajouté à la file d'attente""";

  /// ```dart
  /// "Déjà dans la file d'attente"
  /// ```
  String get alreadyQueued => """Déjà dans la file d'attente""";

  /// ```dart
  /// "Détails"
  /// ```
  String get details => """Détails""";

  /// ```dart
  /// "Plus d'actions"
  /// ```
  String get moreActions => """Plus d'actions""";

  /// ```dart
  /// "Précédent"
  /// ```
  String get previous => """Précédent""";

  /// ```dart
  /// "Suivant"
  /// ```
  String get next => """Suivant""";

  /// ```dart
  /// "Volume"
  /// ```
  String get volume => """Volume""";

  /// ```dart
  /// "Couper le son"
  /// ```
  String get mute => """Couper le son""";

  /// ```dart
  /// "Rétablir le son"
  /// ```
  String get unmute => """Rétablir le son""";

  /// ```dart
  /// "Reculer de ${seconds} secondes"
  /// ```
  String skipBack(int seconds) => """Reculer de ${seconds} secondes""";

  /// ```dart
  /// "Avancer de ${seconds} secondes"
  /// ```
  String skipForward(int seconds) => """Avancer de ${seconds} secondes""";

  /// ```dart
  /// "Vitesse de lecture"
  /// ```
  String get speed => """Vitesse de lecture""";

  /// ```dart
  /// "Minuteur de veille"
  /// ```
  String get sleepTimer => """Minuteur de veille""";

  /// ```dart
  /// "${_plural(minutes, one: '1 minute', many: '${minutes} minutes')}"
  /// ```
  String sleepMinutes(int minutes) =>
      """${_plural(minutes, one: '1 minute', many: '${minutes} minutes')}""";

  /// ```dart
  /// "Fin de l'épisode"
  /// ```
  String get sleepEndOfEpisode => """Fin de l'épisode""";

  /// ```dart
  /// "Fin du chapitre"
  /// ```
  String get sleepEndOfChapter => """Fin du chapitre""";

  /// ```dart
  /// "Fin"
  /// ```
  String get sleepEndOfEpisodeShort => """Fin""";

  /// ```dart
  /// "Désactiver"
  /// ```
  String get sleepOff => """Désactiver""";

  /// ```dart
  /// "File d'attente"
  /// ```
  String get queue => """File d'attente""";

  /// ```dart
  /// "Infos"
  /// ```
  String get info => """Infos""";

  /// ```dart
  /// "La file d'attente est vide."
  /// ```
  String get queueEmpty => """La file d'attente est vide.""";

  /// ```dart
  /// "Réorganiser"
  /// ```
  String get reorder => """Réorganiser""";

  /// ```dart
  /// "Retirer de la file d'attente"
  /// ```
  String get removeFromQueue => """Retirer de la file d'attente""";

  /// ```dart
  /// "Fermer"
  /// ```
  String get close => """Fermer""";

  /// ```dart
  /// "Redimensionner le panneau"
  /// ```
  String get resizePanel => """Redimensionner le panneau""";

  /// ```dart
  /// "Impossible de lire cet épisode"
  /// ```
  String get playFailed => """Impossible de lire cet épisode""";

  /// ```dart
  /// "Lecture aléatoire"
  /// ```
  String get shuffle => """Lecture aléatoire""";

  /// ```dart
  /// "Lecture aléatoire activée"
  /// ```
  String get shuffleOn => """Lecture aléatoire activée""";

  /// ```dart
  /// "Répéter"
  /// ```
  String get repeat => """Répéter""";

  /// ```dart
  /// "Répétition activée"
  /// ```
  String get repeatOn => """Répétition activée""";

  /// ```dart
  /// "Paroles"
  /// ```
  String get lyrics => """Paroles""";

  /// ```dart
  /// "Pas de paroles pour cette chanson"
  /// ```
  String get lyricsNone => """Pas de paroles pour cette chanson""";

  /// ```dart
  /// "Les paroles ont besoin de votre serveur"
  /// ```
  String get lyricsOffline => """Les paroles ont besoin de votre serveur""";

  /// ```dart
  /// "Suivre les paroles"
  /// ```
  String get lyricsFollow => """Suivre les paroles""";

  /// ```dart
  /// "En direct"
  /// ```
  String get live => """En direct""";

  /// ```dart
  /// "La connexion à la station a été perdue"
  /// ```
  String get liveFailed => """La connexion à la station a été perdue""";

  /// ```dart
  /// "${name} n'est plus disponible"
  /// ```
  String liveGone(String name) => """${name} n'est plus disponible""";
}

class CastMessagesFr extends CastMessages {
  final MessagesFr _parent;
  const CastMessagesFr(this._parent) : super(_parent);

  /// ```dart
  /// "Caster"
  /// ```
  String get cast => """Caster""";

  /// ```dart
  /// "Caster vers un appareil"
  /// ```
  String get pickerTitle => """Caster vers un appareil""";

  /// ```dart
  /// "Cast vers ${device}"
  /// ```
  String castingTo(String device) => """Cast vers ${device}""";

  /// ```dart
  /// "Connexion à ${device}"
  /// ```
  String connectingTo(String device) => """Connexion à ${device}""";

  /// ```dart
  /// "Sur ${device}"
  /// ```
  String onDevice(String device) => """Sur ${device}""";

  /// ```dart
  /// "Recherche d'appareils sur votre réseau…"
  /// ```
  String get searching => """Recherche d'appareils sur votre réseau…""";

  /// ```dart
  /// "La TV ou l'enceinte récupère l'audio directement depuis votre serveur. Elle doit être sur le même réseau que cet appareil, et ${host} doit être joignable depuis ce réseau."
  /// ```
  String requirements(String host) =>
      """La TV ou l'enceinte récupère l'audio directement depuis votre serveur. Elle doit être sur le même réseau que cet appareil, et ${host} doit être joignable depuis ce réseau.""";

  /// ```dart
  /// "La TV ou l'enceinte récupère l'audio directement depuis votre serveur. Elle doit être sur le même réseau que cet appareil, et votre serveur doit être joignable depuis ce réseau."
  /// ```
  String get requirementsNoHost =>
      """La TV ou l'enceinte récupère l'audio directement depuis votre serveur. Elle doit être sur le même réseau que cet appareil, et votre serveur doit être joignable depuis ce réseau.""";

  /// ```dart
  /// "Arrêter le cast"
  /// ```
  String get stopCasting => """Arrêter le cast""";

  /// ```dart
  /// "Impossible de lancer le cast"
  /// ```
  String get cantStart => """Impossible de lancer le cast""";

  /// ```dart
  /// "Les vidéos YouTube ne peuvent pas être castées"
  /// ```
  String get notForYouTube =>
      """Les vidéos YouTube ne peuvent pas être castées""";

  /// ```dart
  /// "Votre serveur Jukebox est trop ancien pour le cast. Mettez Jukebox à jour sur votre serveur."
  /// ```
  String get errorServerTooOld =>
      """Votre serveur Jukebox est trop ancien pour le cast. Mettez Jukebox à jour sur votre serveur.""";

  /// ```dart
  /// "Impossible d'obtenir un lien pour la TV depuis votre serveur. Vérifiez votre connexion et réessayez."
  /// ```
  String get errorLinkFailed =>
      """Impossible d'obtenir un lien pour la TV depuis votre serveur. Vérifiez votre connexion et réessayez.""";

  /// ```dart
  /// "La TV n'a pas pu lire l'épisode. Elle ne peut probablement pas joindre ${host} depuis son réseau."
  /// ```
  String errorReceiverFailed(String host) =>
      """La TV n'a pas pu lire l'épisode. Elle ne peut probablement pas joindre ${host} depuis son réseau.""";

  /// ```dart
  /// "La TV n'a pas pu lire l'épisode. Elle ne peut probablement pas joindre votre serveur depuis son réseau."
  /// ```
  String get errorReceiverFailedNoHost =>
      """La TV n'a pas pu lire l'épisode. Elle ne peut probablement pas joindre votre serveur depuis son réseau.""";

  /// ```dart
  /// "Impossible de se connecter à ${device}."
  /// ```
  String errorConnectFailed(String device) =>
      """Impossible de se connecter à ${device}.""";

  /// ```dart
  /// "Impossible de se connecter à l'appareil."
  /// ```
  String get errorConnectFailedNoDevice =>
      """Impossible de se connecter à l'appareil.""";

  /// ```dart
  /// "La connexion à la TV a été perdue. L'épisode est en pause sur cet appareil."
  /// ```
  String get errorSessionDropped =>
      """La connexion à la TV a été perdue. L'épisode est en pause sur cet appareil.""";
}

class DownloadsMessagesFr extends DownloadsMessages {
  final MessagesFr _parent;
  const DownloadsMessagesFr(this._parent) : super(_parent);

  /// ```dart
  /// "Téléchargements"
  /// ```
  String get title => """Téléchargements""";

  /// ```dart
  /// "Télécharger"
  /// ```
  String get download => """Télécharger""";

  /// ```dart
  /// "Supprimer le téléchargement"
  /// ```
  String get removeDownload => """Supprimer le téléchargement""";

  /// ```dart
  /// "Annuler le téléchargement"
  /// ```
  String get cancelDownload => """Annuler le téléchargement""";

  /// ```dart
  /// "Réessayer le téléchargement"
  /// ```
  String get retryDownload => """Réessayer le téléchargement""";

  /// ```dart
  /// "Téléchargé"
  /// ```
  String get onDevice => """Téléchargé""";

  /// ```dart
  /// "En attente de téléchargement"
  /// ```
  String get queued => """En attente de téléchargement""";

  /// ```dart
  /// "En attente du Wi-Fi"
  /// ```
  String get waitingForWifi => """En attente du Wi-Fi""";

  /// ```dart
  /// "Échec du téléchargement"
  /// ```
  String get failed => """Échec du téléchargement""";

  /// ```dart
  /// "${percent} %"
  /// ```
  String percent(int percent) => """${percent} %""";

  /// ```dart
  /// "Téléchargement en cours"
  /// ```
  String get started => """Téléchargement en cours""";

  /// ```dart
  /// "Téléchargement supprimé"
  /// ```
  String get removed => """Téléchargement supprimé""";

  /// ```dart
  /// "${size} utilisés sur cet appareil"
  /// ```
  String storageUsed(String size) => """${size} utilisés sur cet appareil""";

  /// ```dart
  /// "${size} Ko"
  /// ```
  String sizeKilobytes(String size) => """${size} Ko""";

  /// ```dart
  /// "${size} Mo"
  /// ```
  String sizeMegabytes(String size) => """${size} Mo""";

  /// ```dart
  /// "${size} Go"
  /// ```
  String sizeGigabytes(String size) => """${size} Go""";

  /// ```dart
  /// "Aucun téléchargement"
  /// ```
  String get emptyTitle => """Aucun téléchargement""";

  /// ```dart
  /// "Téléchargez des épisodes et des livres audio pour les écouter sans connexion."
  /// ```
  String get emptyBody =>
      """Téléchargez des épisodes et des livres audio pour les écouter sans connexion.""";

  /// ```dart
  /// "Téléchargement en cours"
  /// ```
  String get inProgress => """Téléchargement en cours""";

  /// ```dart
  /// "Sur cet appareil"
  /// ```
  String get onThisDevice => """Sur cet appareil""";

  /// ```dart
  /// "Supprimer les écoutés et terminés"
  /// ```
  String get deletePlayed => """Supprimer les écoutés et terminés""";

  /// ```dart
  /// "Tout supprimer"
  /// ```
  String get deleteAll => """Tout supprimer""";

  /// ```dart
  /// "Supprimer"
  /// ```
  String get delete => """Supprimer""";

  /// ```dart
  /// "Supprimer ce téléchargement ?"
  /// ```
  String get deleteOneTitle => """Supprimer ce téléchargement ?""";

  /// ```dart
  /// "L'épisode reste sur votre serveur et vous pouvez le télécharger à nouveau."
  /// ```
  String get deleteOneBody =>
      """L'épisode reste sur votre serveur et vous pouvez le télécharger à nouveau.""";

  /// ```dart
  /// "Le livre audio reste sur votre serveur et vous pouvez le télécharger à nouveau."
  /// ```
  String get deleteBookBody =>
      """Le livre audio reste sur votre serveur et vous pouvez le télécharger à nouveau.""";

  /// ```dart
  /// "Supprimer ce que vous avez terminé ?"
  /// ```
  String get deletePlayedTitle => """Supprimer ce que vous avez terminé ?""";

  /// ```dart
  /// "${_plural(count, one: '1 épisode écouté ou livre audio terminé est supprimé de cet appareil.', many: '${count} épisodes écoutés et livres audio terminés sont supprimés de cet appareil.')}"
  /// ```
  String deletePlayedBody(int count) =>
      """${_plural(count, one: '1 épisode écouté ou livre audio terminé est supprimé de cet appareil.', many: '${count} épisodes écoutés et livres audio terminés sont supprimés de cet appareil.')}""";

  /// ```dart
  /// "Supprimer tous les téléchargements ?"
  /// ```
  String get deleteAllTitle => """Supprimer tous les téléchargements ?""";

  /// ```dart
  /// "Tous les épisodes et livres audio téléchargés sont supprimés de cet appareil. Ils restent sur votre serveur."
  /// ```
  String get deleteAllBody =>
      """Tous les épisodes et livres audio téléchargés sont supprimés de cet appareil. Ils restent sur votre serveur.""";

  /// ```dart
  /// "Rien d'écouté ni de terminé à supprimer"
  /// ```
  String get nothingPlayed => """Rien d'écouté ni de terminé à supprimer""";

  /// ```dart
  /// "Vos téléchargements"
  /// ```
  String get offlineDownloads => """Vos téléchargements""";

  /// ```dart
  /// "Télécharger avec les données mobiles"
  /// ```
  String get overMobileData => """Télécharger avec les données mobiles""";

  /// ```dart
  /// "Désactivé, les téléchargements attendent le Wi-Fi."
  /// ```
  String get overMobileDataBody =>
      """Désactivé, les téléchargements attendent le Wi-Fi.""";

  /// ```dart
  /// "Téléchargement pour une écoute hors ligne"
  /// ```
  String get notificationRunning =>
      """Téléchargement pour une écoute hors ligne""";

  /// ```dart
  /// "${done} fichiers sur ${total}"
  /// ```
  String filesDone(int done, int total) => """${done} fichiers sur ${total}""";

  /// ```dart
  /// "${_plural(count, one: '1 fichier non téléchargé', many: '${count} fichiers non téléchargés')}"
  /// ```
  String filesFailed(int count) =>
      """${_plural(count, one: '1 fichier non téléchargé', many: '${count} fichiers non téléchargés')}""";

  /// ```dart
  /// "Fichier ${number}"
  /// ```
  String fileNumber(int number) => """Fichier ${number}""";
}

class OnboardingMessagesFr extends OnboardingMessages {
  final MessagesFr _parent;
  const OnboardingMessagesFr(this._parent) : super(_parent);

  /// ```dart
  /// "Suivant"
  /// ```
  String get next => """Suivant""";

  /// ```dart
  /// "Retour"
  /// ```
  String get back => """Retour""";

  /// ```dart
  /// "Ignorer"
  /// ```
  String get skip => """Ignorer""";

  /// ```dart
  /// "Étape ${current} sur ${total}"
  /// ```
  String stepLabel(int current, int total) =>
      """Étape ${current} sur ${total}""";

  /// ```dart
  /// "Nouveautés"
  /// ```
  String get welcomeUpdateTitle => """Nouveautés""";

  /// ```dart
  /// "* Nécessite Jukebox pour Nextcloud v${version}+"
  /// ```
  String serverRequirementNote(String version) =>
      """* Nécessite Jukebox pour Nextcloud v${version}+""";
  DevOnboardingMessagesFr get dev => DevOnboardingMessagesFr(this);
}

class DevOnboardingMessagesFr extends DevOnboardingMessages {
  final OnboardingMessagesFr _parent;
  const DevOnboardingMessagesFr(this._parent) : super(_parent);

  /// ```dart
  /// "Forcer toutes les fonctionnalités"
  /// ```
  String get forceAllFeatures => """Forcer toutes les fonctionnalités""";
}

class NotificationsIntroMessagesFr extends NotificationsIntroMessages {
  final MessagesFr _parent;
  const NotificationsIntroMessagesFr(this._parent) : super(_parent);

  /// ```dart
  /// "Restez informé"
  /// ```
  String get title => """Restez informé""";

  /// ```dart
  /// "Jukebox peut vous avertir de l'activité de votre compte Nextcloud. Les notifications sont récupérées depuis votre propre serveur Nextcloud — rien ne passe par Google ni par des tiers."
  /// ```
  String get body =>
      """Jukebox peut vous avertir de l'activité de votre compte Nextcloud. Les notifications sont récupérées depuis votre propre serveur Nextcloud — rien ne passe par Google ni par des tiers.""";

  /// ```dart
  /// "Alertes d'activité"
  /// ```
  String get bullet1 => """Alertes d'activité""";

  /// ```dart
  /// "Récupérées directement depuis votre serveur"
  /// ```
  String get bullet2 => """Récupérées directement depuis votre serveur""";

  /// ```dart
  /// "Fonctionne même lorsque l'app est fermée"
  /// ```
  String get bullet3 => """Fonctionne même lorsque l'app est fermée""";

  /// ```dart
  /// "Activer les notifications"
  /// ```
  String get enableButton => """Activer les notifications""";

  /// ```dart
  /// "Pas maintenant"
  /// ```
  String get skipButton => """Pas maintenant""";

  /// ```dart
  /// "Permission refusée"
  /// ```
  String get permissionDeniedTitle => """Permission refusée""";

  /// ```dart
  /// "Vous pourrez activer les notifications plus tard dans les réglages de l'app. Si votre appareil les bloque, vous devrez d'abord les autoriser dans les réglages système."
  /// ```
  String get permissionDeniedBody =>
      """Vous pourrez activer les notifications plus tard dans les réglages de l'app. Si votre appareil les bloque, vous devrez d'abord les autoriser dans les réglages système.""";

  /// ```dart
  /// "OK"
  /// ```
  String get ok => """OK""";
}

class AboutMessagesFr extends AboutMessages {
  final MessagesFr _parent;
  const AboutMessagesFr(this._parent) : super(_parent);

  /// ```dart
  /// "À propos"
  /// ```
  String get title => """À propos""";

  /// ```dart
  /// "Développeur"
  /// ```
  String get developer => """Développeur""";

  /// ```dart
  /// "Nouveautés"
  /// ```
  String get whatsNew => """Nouveautés""";

  /// ```dart
  /// "Code source"
  /// ```
  String get repository => """Code source""";

  /// ```dart
  /// "App Nextcloud"
  /// ```
  String get nextcloudApp => """App Nextcloud""";

  /// ```dart
  /// "Politique de confidentialité"
  /// ```
  String get privacyPolicy => """Politique de confidentialité""";

  /// ```dart
  /// "Commentaires & problèmes"
  /// ```
  String get feedback => """Commentaires & problèmes""";

  /// ```dart
  /// "Serveur Nextcloud"
  /// ```
  String get serverVersion => """Serveur Nextcloud""";

  /// ```dart
  /// "Jukebox sur le serveur"
  /// ```
  String get jukeboxServerVersion => """Jukebox sur le serveur""";

  /// ```dart
  /// "Inconnu"
  /// ```
  String get versionUnknown => """Inconnu""";

  /// ```dart
  /// "Offrez-moi un café"
  /// ```
  String get buyMeACoffee => """Offrez-moi un café""";
}

class SettingsMessagesFr extends SettingsMessages {
  final MessagesFr _parent;
  const SettingsMessagesFr(this._parent) : super(_parent);

  /// ```dart
  /// "Réglages de l'app"
  /// ```
  String get title => """Réglages de l'app""";

  /// ```dart
  /// "Rechercher dans les réglages"
  /// ```
  String get searchHint => """Rechercher dans les réglages""";

  /// ```dart
  /// "Aucun réglage ne correspond à votre recherche."
  /// ```
  String get searchEmpty =>
      """Aucun réglage ne correspond à votre recherche.""";

  /// ```dart
  /// "Général"
  /// ```
  String get generalSection => """Général""";

  /// ```dart
  /// "Langue, thème et couleurs"
  /// ```
  String get generalSectionBody => """Langue, thème et couleurs""";

  /// ```dart
  /// "Langue"
  /// ```
  String get language => """Langue""";

  /// ```dart
  /// "Par défaut du système"
  /// ```
  String get systemLanguage => """Par défaut du système""";

  /// ```dart
  /// "Thème"
  /// ```
  String get theme => """Thème""";
  ThemeNamesSettingsMessagesFr get themeNames =>
      ThemeNamesSettingsMessagesFr(this);

  /// ```dart
  /// "Utiliser la couleur du thème Nextcloud"
  /// ```
  String get useServerThemeColor =>
      """Utiliser la couleur du thème Nextcloud""";

  /// ```dart
  /// "Teinte l'application avec la couleur du thème de votre utilisateur Nextcloud. Désactivez pour utiliser les couleurs propres à l'application."
  /// ```
  String get useServerThemeColorBody =>
      """Teinte l'application avec la couleur du thème de votre utilisateur Nextcloud. Désactivez pour utiliser les couleurs propres à l'application.""";

  /// ```dart
  /// "Navigation"
  /// ```
  String get navigation => """Navigation""";

  /// ```dart
  /// "Les sections affichées, et dans quel ordre"
  /// ```
  String get navigationBody => """Les sections affichées, et dans quel ordre""";

  /// ```dart
  /// "Faites glisser pour réordonner. La première section s'ouvre au démarrage de l'application."
  /// ```
  String get navigationHint =>
      """Faites glisser pour réordonner. La première section s'ouvre au démarrage de l'application.""";

  /// ```dart
  /// "Au moins une section reste affichée"
  /// ```
  String get navigationLastSection => """Au moins une section reste affichée""";

  /// ```dart
  /// "Notifications"
  /// ```
  String get notificationsSection => """Notifications""";

  /// ```dart
  /// "Alertes et fréquence de vérification de l'activité"
  /// ```
  String get notificationsSectionBody =>
      """Alertes et fréquence de vérification de l'activité""";

  /// ```dart
  /// "Activer les notifications"
  /// ```
  String get enableNotifications => """Activer les notifications""";

  /// ```dart
  /// "Afficher des alertes pour l'activité de votre compte Nextcloud."
  /// ```
  String get enableNotificationsBody =>
      """Afficher des alertes pour l'activité de votre compte Nextcloud.""";

  /// ```dart
  /// "Vérifier les nouvelles activités"
  /// ```
  String get pollInterval => """Vérifier les nouvelles activités""";

  /// ```dart
  /// "Toutes les 15 minutes"
  /// ```
  String get pollInterval15m => """Toutes les 15 minutes""";

  /// ```dart
  /// "Toutes les 30 minutes"
  /// ```
  String get pollInterval30m => """Toutes les 30 minutes""";

  /// ```dart
  /// "Toutes les heures"
  /// ```
  String get pollInterval1h => """Toutes les heures""";

  /// ```dart
  /// "Toutes les 2 heures"
  /// ```
  String get pollInterval2h => """Toutes les 2 heures""";

  /// ```dart
  /// "Toutes les 6 heures"
  /// ```
  String get pollInterval6h => """Toutes les 6 heures""";

  /// ```dart
  /// "La permission de notification a été refusée. Activez-la dans les réglages système."
  /// ```
  String get permissionDenied =>
      """La permission de notification a été refusée. Activez-la dans les réglages système.""";

  /// ```dart
  /// "Distribution"
  /// ```
  String get delivery => """Distribution""";

  /// ```dart
  /// "Vérifications périodiques"
  /// ```
  String get deliveryPolling => """Vérifications périodiques""";

  /// ```dart
  /// "UnifiedPush"
  /// ```
  String get deliveryUnifiedPush => """UnifiedPush""";

  /// ```dart
  /// "Jukebox vérifie régulièrement la nouvelle activité sur votre serveur."
  /// ```
  String get deliveryPollingBody =>
      """Jukebox vérifie régulièrement la nouvelle activité sur votre serveur.""";

  /// ```dart
  /// "Connexion via ${distributor}…"
  /// ```
  String deliveryConnecting(String distributor) =>
      """Connexion via ${distributor}…""";

  /// ```dart
  /// "Les notifications arrivent instantanément via ${distributor}."
  /// ```
  String deliveryActive(String distributor) =>
      """Les notifications arrivent instantanément via ${distributor}.""";

  /// ```dart
  /// "Aucun distributeur UnifiedPush n'est disponible. Jukebox vérifie régulièrement en attendant qu'un distributeur soit configuré."
  /// ```
  String get deliveryNoDistributor =>
      """Aucun distributeur UnifiedPush n'est disponible. Jukebox vérifie régulièrement en attendant qu'un distributeur soit configuré.""";

  /// ```dart
  /// "Votre serveur n'accepte pas le web push. Jukebox vérifie régulièrement à la place."
  /// ```
  String get deliveryServerUnsupported =>
      """Votre serveur n'accepte pas le web push. Jukebox vérifie régulièrement à la place.""";

  /// ```dart
  /// "Impossible de s'abonner aux notifications push. Jukebox vérifie régulièrement à la place."
  /// ```
  String get deliveryFailed =>
      """Impossible de s'abonner aux notifications push. Jukebox vérifie régulièrement à la place.""";

  /// ```dart
  /// "Installez un distributeur"
  /// ```
  String get noDistributorTitle => """Installez un distributeur""";

  /// ```dart
  /// "UnifiedPush distribue les notifications via une application distributrice distincte, comme ntfy, NextPush ou Sunup. Installez-en une, puis choisissez à nouveau UnifiedPush."
  /// ```
  String get noDistributorBody =>
      """UnifiedPush distribue les notifications via une application distributrice distincte, comme ntfy, NextPush ou Sunup. Installez-en une, puis choisissez à nouveau UnifiedPush.""";

  /// ```dart
  /// "Choisissez un distributeur"
  /// ```
  String get chooseDistributor => """Choisissez un distributeur""";

  /// ```dart
  /// "En savoir plus"
  /// ```
  String get learnMore => """En savoir plus""";

  /// ```dart
  /// "Votre serveur n'accepte pas le web push. Il faut Nextcloud 34 ou plus récent, avec le web push autorisé dans Paramètres d'administration → Notifications."
  /// ```
  String get serverNoWebPush =>
      """Votre serveur n'accepte pas le web push. Il faut Nextcloud 34 ou plus récent, avec le web push autorisé dans Paramètres d'administration → Notifications.""";

  /// ```dart
  /// "Cela prend plus de temps que d'habitude. Vérifiez que ${distributor} est lancé et connecté à son serveur."
  /// ```
  String connectingSlow(String distributor) =>
      """Cela prend plus de temps que d'habitude. Vérifiez que ${distributor} est lancé et connecté à son serveur.""";

  /// ```dart
  /// "Les notifications instantanées sont activées."
  /// ```
  String get deliveryEnabled =>
      """Les notifications instantanées sont activées.""";

  /// ```dart
  /// "Configurer UnifiedPush"
  /// ```
  String get pushSetup => """Configurer UnifiedPush""";

  /// ```dart
  /// "Ce dont les notifications instantanées ont besoin"
  /// ```
  String get pushSetupSubtitle =>
      """Ce dont les notifications instantanées ont besoin""";

  /// ```dart
  /// "Installez une application distributrice UnifiedPush, comme ntfy, NextPush ou Sunup."
  /// ```
  String get pushSetupStep1 =>
      """Installez une application distributrice UnifiedPush, comme ntfy, NextPush ou Sunup.""";

  /// ```dart
  /// "Votre serveur doit utiliser Nextcloud 34 ou plus récent, avec le web push autorisé par un administrateur dans Paramètres d'administration → Notifications."
  /// ```
  String get pushSetupStep2 =>
      """Votre serveur doit utiliser Nextcloud 34 ou plus récent, avec le web push autorisé par un administrateur dans Paramètres d'administration → Notifications.""";

  /// ```dart
  /// "Choisissez UnifiedPush sous Distribution, puis votre distributeur."
  /// ```
  String get pushSetupStep3 =>
      """Choisissez UnifiedPush sous Distribution, puis votre distributeur.""";

  /// ```dart
  /// "Jukebox continue de vérifier selon le planning jusqu'à ce que votre serveur confirme l'abonnement."
  /// ```
  String get pushSetupNote =>
      """Jukebox continue de vérifier selon le planning jusqu'à ce que votre serveur confirme l'abonnement.""";

  /// ```dart
  /// "Associer une montre Wear OS et la connecter"
  /// ```
  String get watchSubtitle => """Associer une montre Wear OS et la connecter""";
  DiagnosticsSettingsMessagesFr get diagnostics =>
      DiagnosticsSettingsMessagesFr(this);
}

class ThemeNamesSettingsMessagesFr extends ThemeNamesSettingsMessages {
  final SettingsMessagesFr _parent;
  const ThemeNamesSettingsMessagesFr(this._parent) : super(_parent);

  /// ```dart
  /// "Par défaut du système"
  /// ```
  String get system => """Par défaut du système""";

  /// ```dart
  /// "Clair"
  /// ```
  String get light => """Clair""";

  /// ```dart
  /// "Sombre"
  /// ```
  String get dark => """Sombre""";
}

class DiagnosticsSettingsMessagesFr extends DiagnosticsSettingsMessages {
  final SettingsMessagesFr _parent;
  const DiagnosticsSettingsMessagesFr(this._parent) : super(_parent);

  /// ```dart
  /// "Journaux de diagnostic"
  /// ```
  String get title => """Journaux de diagnostic""";

  /// ```dart
  /// "Consulter et partager un journal anonymisé pour signaler un bug"
  /// ```
  String get subtitle =>
      """Consulter et partager un journal anonymisé pour signaler un bug""";

  /// ```dart
  /// "Jukebox conserve sur cet appareil un court journal de ses requêtes, synchronisations et erreurs. Les adresses de serveur, noms d'utilisateur, mots de passe et jetons sont masqués, et le contenu de votre bibliothèque n'est jamais enregistré. Partagez-le lorsque vous signalez un problème."
  /// ```
  String get body =>
      """Jukebox conserve sur cet appareil un court journal de ses requêtes, synchronisations et erreurs. Les adresses de serveur, noms d'utilisateur, mots de passe et jetons sont masqués, et le contenu de votre bibliothèque n'est jamais enregistré. Partagez-le lorsque vous signalez un problème.""";

  /// ```dart
  /// "Cet appareil"
  /// ```
  String get thisDevice => """Cet appareil""";

  /// ```dart
  /// "Montre"
  /// ```
  String get watch => """Montre""";

  /// ```dart
  /// "Problèmes uniquement"
  /// ```
  String get problemsOnly => """Problèmes uniquement""";

  /// ```dart
  /// "Rien n'a encore été enregistré"
  /// ```
  String get empty => """Rien n'a encore été enregistré""";

  /// ```dart
  /// "Journal copié"
  /// ```
  String get copied => """Journal copié""";

  /// ```dart
  /// "Partager"
  /// ```
  String get share => """Partager""";

  /// ```dart
  /// "Impossible de partager le journal"
  /// ```
  String get shareFailed => """Impossible de partager le journal""";

  /// ```dart
  /// "Effacer le journal ?"
  /// ```
  String get clearTitle => """Effacer le journal ?""";

  /// ```dart
  /// "Cela supprime tout ce qui a été enregistré sur cet appareil jusqu'à présent."
  /// ```
  String get clearBody =>
      """Cela supprime tout ce qui a été enregistré sur cet appareil jusqu'à présent.""";

  /// ```dart
  /// "Interrogation de votre montre…"
  /// ```
  String get watchLoading => """Interrogation de votre montre…""";

  /// ```dart
  /// "Impossible de joindre votre montre. Ouvrez Jukebox sur la montre et réessayez."
  /// ```
  String get watchUnavailable =>
      """Impossible de joindre votre montre. Ouvrez Jukebox sur la montre et réessayez.""";
}

class NotificationsMessagesFr extends NotificationsMessages {
  final MessagesFr _parent;
  const NotificationsMessagesFr(this._parent) : super(_parent);

  /// ```dart
  /// "Notifications"
  /// ```
  String get title => """Notifications""";

  /// ```dart
  /// "Aucune nouvelle notification."
  /// ```
  String get empty => """Aucune nouvelle notification.""";

  /// ```dart
  /// "Impossible de charger les notifications."
  /// ```
  String get failedToLoad => """Impossible de charger les notifications.""";

  /// ```dart
  /// "Tout ignorer"
  /// ```
  String get dismissAll => """Tout ignorer""";

  /// ```dart
  /// "à l'instant"
  /// ```
  String get justNow => """à l'instant""";

  /// ```dart
  /// "Notification ignorée"
  /// ```
  String get dismissed => """Notification ignorée""";

  /// ```dart
  /// "il y a ${count} min"
  /// ```
  String minutesAgo(int count) => """il y a ${count} min""";

  /// ```dart
  /// "il y a ${count} h"
  /// ```
  String hoursAgo(int count) => """il y a ${count} h""";

  /// ```dart
  /// "il y a ${count} j"
  /// ```
  String daysAgo(int count) => """il y a ${count} j""";
}

class ShareMessagesFr extends ShareMessages {
  final MessagesFr _parent;
  const ShareMessagesFr(this._parent) : super(_parent);

  /// ```dart
  /// "Partager vers Jukebox"
  /// ```
  String get title => """Partager vers Jukebox""";

  /// ```dart
  /// "S'abonner"
  /// ```
  String get subscribe => """S'abonner""";

  /// ```dart
  /// "Enregistrer dans Jukebox"
  /// ```
  String get save => """Enregistrer dans Jukebox""";

  /// ```dart
  /// "Suivre la chaîne"
  /// ```
  String get follow => """Suivre la chaîne""";

  /// ```dart
  /// "Ajouter à la playlist"
  /// ```
  String get addToPlaylist => """Ajouter à la playlist""";

  /// ```dart
  /// "Podcast"
  /// ```
  String get kindPodcast => """Podcast""";

  /// ```dart
  /// "Vidéo YouTube"
  /// ```
  String get kindYouTubeVideo => """Vidéo YouTube""";

  /// ```dart
  /// "Chaîne YouTube"
  /// ```
  String get kindYouTubeChannel => """Chaîne YouTube""";

  /// ```dart
  /// "Playlist YouTube"
  /// ```
  String get kindYouTubePlaylist => """Playlist YouTube""";

  /// ```dart
  /// "Flux radio"
  /// ```
  String get kindRadio => """Flux radio""";

  /// ```dart
  /// "Jukebox ne peut pas utiliser ce lien"
  /// ```
  String get unsupported => """Jukebox ne peut pas utiliser ce lien""";

  /// ```dart
  /// "Partagez vers Jukebox le flux d'un podcast, une vidéo ou une chaîne YouTube, ou un flux radio."
  /// ```
  String get unsupportedHint =>
      """Partagez vers Jukebox le flux d'un podcast, une vidéo ou une chaîne YouTube, ou un flux radio.""";

  /// ```dart
  /// "Jukebox enregistre les vidéos et les chaînes YouTube, pas les playlists. Partagez une vidéo de cette playlist, ou sa chaîne."
  /// ```
  String get youtubePlaylistHint =>
      """Jukebox enregistre les vidéos et les chaînes YouTube, pas les playlists. Partagez une vidéo de cette playlist, ou sa chaîne.""";

  /// ```dart
  /// "Ajoutez cette station depuis la recherche Radio"
  /// ```
  String get radioTitle =>
      """Ajoutez cette station depuis la recherche Radio""";

  /// ```dart
  /// "Jukebox ajoute les stations qu'il trouve dans son annuaire. Cherchez cette station dans Radio, dans Jukebox sur le web."
  /// ```
  String get radioHint =>
      """Jukebox ajoute les stations qu'il trouve dans son annuaire. Cherchez cette station dans Radio, dans Jukebox sur le web.""";

  /// ```dart
  /// "Abonné"
  /// ```
  String get subscribed => """Abonné""";

  /// ```dart
  /// "Vous êtes déjà abonné"
  /// ```
  String get alreadySubscribed => """Vous êtes déjà abonné""";

  /// ```dart
  /// "Enregistré dans Jukebox"
  /// ```
  String get saved => """Enregistré dans Jukebox""";

  /// ```dart
  /// "Vous suivez cette chaîne"
  /// ```
  String get following => """Vous suivez cette chaîne""";

  /// ```dart
  /// "Ajouté à « ${name} »"
  /// ```
  String addedTo(String name) => """Ajouté à « ${name} »""";

  /// ```dart
  /// "Vous n'avez aucune playlist où ajouter."
  /// ```
  String get noPlaylists => """Vous n'avez aucune playlist où ajouter.""";

  /// ```dart
  /// "Cela nécessite votre serveur. Vérifiez votre connexion et réessayez."
  /// ```
  String get needsServer =>
      """Cela nécessite votre serveur. Vérifiez votre connexion et réessayez.""";

  /// ```dart
  /// "Une erreur s'est produite. Réessayez."
  /// ```
  String get failed => """Une erreur s'est produite. Réessayez.""";

  /// ```dart
  /// "Regarder"
  /// ```
  String get watch => """Regarder""";
}

class SearchMessagesFr extends SearchMessages {
  final MessagesFr _parent;
  const SearchMessagesFr(this._parent) : super(_parent);

  /// ```dart
  /// "Rechercher"
  /// ```
  String get title => """Rechercher""";

  /// ```dart
  /// "Rechercher dans votre bibliothèque"
  /// ```
  String get hint => """Rechercher dans votre bibliothèque""";

  /// ```dart
  /// "Musique"
  /// ```
  String get kindMusic => """Musique""";

  /// ```dart
  /// "Vidéos"
  /// ```
  String get kindVideos => """Vidéos""";

  /// ```dart
  /// "Podcasts"
  /// ```
  String get kindPodcasts => """Podcasts""";

  /// ```dart
  /// "Livres audio"
  /// ```
  String get kindAudiobooks => """Livres audio""";

  /// ```dart
  /// "Radio"
  /// ```
  String get kindRadio => """Radio""";

  /// ```dart
  /// "Titres"
  /// ```
  String get groupTracks => """Titres""";

  /// ```dart
  /// "Albums"
  /// ```
  String get groupAlbums => """Albums""";

  /// ```dart
  /// "Artistes"
  /// ```
  String get groupArtists => """Artistes""";

  /// ```dart
  /// "Podcasts"
  /// ```
  String get groupPodcasts => """Podcasts""";

  /// ```dart
  /// "Épisodes de podcast"
  /// ```
  String get groupEpisodes => """Épisodes de podcast""";

  /// ```dart
  /// "Livres audio"
  /// ```
  String get groupAudiobooks => """Livres audio""";

  /// ```dart
  /// "Vidéos"
  /// ```
  String get groupVideos => """Vidéos""";

  /// ```dart
  /// "Stations de radio"
  /// ```
  String get groupStations => """Stations de radio""";

  /// ```dart
  /// "Saisissez au moins deux caractères pour rechercher."
  /// ```
  String get typeMore =>
      """Saisissez au moins deux caractères pour rechercher.""";

  /// ```dart
  /// "Rien dans votre bibliothèque ne correspond à « ${query} »."
  /// ```
  String nothingFound(String query) =>
      """Rien dans votre bibliothèque ne correspond à « ${query} ».""";

  /// ```dart
  /// "Impossible de rechercher dans votre bibliothèque"
  /// ```
  String get failed => """Impossible de rechercher dans votre bibliothèque""";

  /// ```dart
  /// "Recherches récentes"
  /// ```
  String get recent => """Recherches récentes""";

  /// ```dart
  /// "Effacer les recherches récentes"
  /// ```
  String get clearRecent => """Effacer les recherches récentes""";

  /// ```dart
  /// "Retirer des recherches récentes"
  /// ```
  String get forgetRecent => """Retirer des recherches récentes""";

  /// ```dart
  /// "Ouvrir sur le web"
  /// ```
  String get openOnWeb => """Ouvrir sur le web""";

  /// ```dart
  /// "Aller à l'album"
  /// ```
  String get goToAlbum => """Aller à l'album""";

  /// ```dart
  /// "Impossible de trouver ce titre"
  /// ```
  String get trackFailed => """Impossible de trouver ce titre""";
}

class SyncMessagesFr extends SyncMessages {
  final MessagesFr _parent;
  const SyncMessagesFr(this._parent) : super(_parent);

  /// ```dart
  /// "Hors ligne"
  /// ```
  String get offline => """Hors ligne""";

  /// ```dart
  /// "Synchronisation des modifications…"
  /// ```
  String get syncing => """Synchronisation des modifications…""";

  /// ```dart
  /// "Toutes les modifications sont enregistrées"
  /// ```
  String get synced => """Toutes les modifications sont enregistrées""";

  /// ```dart
  /// "${_plural(count, one: '1 modification en attente de synchronisation', many: '${count} modifications en attente de synchronisation')}"
  /// ```
  String pendingChanges(int count) =>
      """${_plural(count, one: '1 modification en attente de synchronisation', many: '${count} modifications en attente de synchronisation')}""";

  /// ```dart
  /// "Impossible de synchroniser les modifications"
  /// ```
  String get syncError => """Impossible de synchroniser les modifications""";

  /// ```dart
  /// "Impossible d'enregistrer « ${name} » : le serveur a refusé la modification (${status})."
  /// ```
  String refusedNamed(String name, int status) =>
      """Impossible d'enregistrer « ${name} » : le serveur a refusé la modification (${status}).""";

  /// ```dart
  /// "Impossible d'enregistrer une modification : le serveur l'a refusée (${status})."
  /// ```
  String refusedOne(int status) =>
      """Impossible d'enregistrer une modification : le serveur l'a refusée (${status}).""";

  /// ```dart
  /// "Impossible d'enregistrer ${count} modifications : le serveur les a refusées (${status})."
  /// ```
  String refusedMany(int count, int status) =>
      """Impossible d'enregistrer ${count} modifications : le serveur les a refusées (${status}).""";

  /// ```dart
  /// "Impossible d'enregistrer « ${name} ». Le serveur a répondu : ${reason}"
  /// ```
  String refusedNamedSaying(String name, String reason) =>
      """Impossible d'enregistrer « ${name} ». Le serveur a répondu : ${reason}""";

  /// ```dart
  /// "Impossible d'enregistrer une modification. Le serveur a répondu : ${reason}"
  /// ```
  String refusedOneSaying(String reason) =>
      """Impossible d'enregistrer une modification. Le serveur a répondu : ${reason}""";

  /// ```dart
  /// "Impossible d'enregistrer ${count} modifications. Le serveur a répondu : ${reason}"
  /// ```
  String refusedManySaying(int count, String reason) =>
      """Impossible d'enregistrer ${count} modifications. Le serveur a répondu : ${reason}""";

  /// ```dart
  /// "Impossible d'enregistrer « ${name} » : le serveur a échoué à plusieurs reprises."
  /// ```
  String failedNamed(String name) =>
      """Impossible d'enregistrer « ${name} » : le serveur a échoué à plusieurs reprises.""";

  /// ```dart
  /// "Impossible d'enregistrer une modification : le serveur a échoué à plusieurs reprises."
  /// ```
  String get failedOne =>
      """Impossible d'enregistrer une modification : le serveur a échoué à plusieurs reprises.""";

  /// ```dart
  /// "Impossible d'enregistrer ${count} modifications : le serveur a échoué à plusieurs reprises."
  /// ```
  String failedMany(int count) =>
      """Impossible d'enregistrer ${count} modifications : le serveur a échoué à plusieurs reprises.""";

  /// ```dart
  /// "Réessayer"
  /// ```
  String get retry => """Réessayer""";
}

class WearMessagesFr extends WearMessages {
  final MessagesFr _parent;
  const WearMessagesFr(this._parent) : super(_parent);

  /// ```dart
  /// "Connecté en tant que ${name}"
  /// ```
  String signedInAs(String name) => """Connecté en tant que ${name}""";

  /// ```dart
  /// "Connectez-vous sur votre téléphone"
  /// ```
  String get notSignedIn => """Connectez-vous sur votre téléphone""";

  /// ```dart
  /// "Compte"
  /// ```
  String get account => """Compte""";

  /// ```dart
  /// "Ouvrir sur le téléphone"
  /// ```
  String get openOnPhone => """Ouvrir sur le téléphone""";

  /// ```dart
  /// "Regardez votre téléphone"
  /// ```
  String get openedOnPhone => """Regardez votre téléphone""";

  /// ```dart
  /// "Téléphone injoignable"
  /// ```
  String get openOnPhoneFailed => """Téléphone injoignable""";

  /// ```dart
  /// "$count en attente"
  /// ```
  String queued(int count) => """$count en attente""";

  /// ```dart
  /// "Configurer Jukebox"
  /// ```
  String get setupTitle => """Configurer Jukebox""";

  /// ```dart
  /// "Connectez-vous depuis votre téléphone — rien à saisir ici."
  /// ```
  String get setupBody =>
      """Connectez-vous depuis votre téléphone — rien à saisir ici.""";

  /// ```dart
  /// "Aucune liaison au téléphone"
  /// ```
  String get setupNoLink => """Aucune liaison au téléphone""";

  /// ```dart
  /// "Cette montre n'atteint aucun téléphone. Jukebox en a besoin d'un pour se connecter."
  /// ```
  String get setupNoLinkBody =>
      """Cette montre n'atteint aucun téléphone. Jukebox en a besoin d'un pour se connecter.""";

  /// ```dart
  /// "Connectez votre téléphone"
  /// ```
  String get setupNoPhone => """Connectez votre téléphone""";

  /// ```dart
  /// "Rapprochez votre téléphone et laissez cet écran ouvert."
  /// ```
  String get setupNoPhoneBody =>
      """Rapprochez votre téléphone et laissez cet écran ouvert.""";

  /// ```dart
  /// "Connectez-vous d'abord sur votre téléphone"
  /// ```
  String get setupPhoneSignedOut =>
      """Connectez-vous d'abord sur votre téléphone""";

  /// ```dart
  /// "Votre téléphone n'est pas encore connecté à Jukebox."
  /// ```
  String get setupPhoneSignedOutBody =>
      """Votre téléphone n'est pas encore connecté à Jukebox.""";

  /// ```dart
  /// "Récupération de votre bibliothèque"
  /// ```
  String get setupSyncing => """Récupération de votre bibliothèque""";

  /// ```dart
  /// "Presque terminé."
  /// ```
  String get setupSyncingBody => """Presque terminé.""";

  /// ```dart
  /// "$count non envoyé(s)"
  /// ```
  String signOutPending(int count) => """$count non envoyé(s)""";

  /// ```dart
  /// "Envoyer d'abord"
  /// ```
  String get signOutWait => """Envoyer d'abord""";

  /// ```dart
  /// "Envoi…"
  /// ```
  String get signOutSending => """Envoi…""";

  /// ```dart
  /// "Se déconnecter quand même"
  /// ```
  String get signOutAnyway => """Se déconnecter quand même""";

  /// ```dart
  /// "Se déconnecter ?"
  /// ```
  String get signOutTitle => """Se déconnecter ?""";

  /// ```dart
  /// "Cette montre se déconnecte. Votre téléphone reste connecté."
  /// ```
  String get signOutBody =>
      """Cette montre se déconnecte. Votre téléphone reste connecté.""";

  /// ```dart
  /// "Réglages"
  /// ```
  String get settings => """Réglages""";

  /// ```dart
  /// "Actualiser"
  /// ```
  String get refreshInterval => """Actualiser""";

  /// ```dart
  /// "Désactivé"
  /// ```
  String get refreshOff => """Désactivé""";

  /// ```dart
  /// "$count secondes"
  /// ```
  String refreshSeconds(int count) => """$count secondes""";

  /// ```dart
  /// "$count minutes"
  /// ```
  String refreshMinutes(int count) => """$count minutes""";

  /// ```dart
  /// "Tout est enregistré"
  /// ```
  String get allSaved => """Tout est enregistré""";

  /// ```dart
  /// "synchronisé ${when}"
  /// ```
  String syncedAgo(String when) => """synchronisé ${when}""";

  /// ```dart
  /// "à l'instant"
  /// ```
  String get agoJustNow => """à l'instant""";

  /// ```dart
  /// "il y a $count min"
  /// ```
  String agoMinutes(int count) => """il y a $count min""";

  /// ```dart
  /// "il y a $count h"
  /// ```
  String agoHours(int count) => """il y a $count h""";

  /// ```dart
  /// "il y a $count j"
  /// ```
  String agoDays(int count) => """il y a $count j""";

  /// ```dart
  /// "Reconfigurer"
  /// ```
  String get setUpAgain => """Reconfigurer""";

  /// ```dart
  /// "Votre téléphone doit reconnecter cette montre."
  /// ```
  String get sessionExpiredShort =>
      """Votre téléphone doit reconnecter cette montre.""";

  /// ```dart
  /// "Connexion nécessaire"
  /// ```
  String get needsConnection => """Connexion nécessaire""";

  /// ```dart
  /// "Wi-Fi requis pour le serveur"
  /// ```
  String get needsWifi => """Wi-Fi requis pour le serveur""";

  /// ```dart
  /// "Couronne"
  /// ```
  String get crown => """Couronne""";

  /// ```dart
  /// "Faire défiler la liste"
  /// ```
  String get crownScrollsList => """Faire défiler la liste""";

  /// ```dart
  /// "Changer de page"
  /// ```
  String get crownTurnsPages => """Changer de page""";

  /// ```dart
  /// "Se connecter avec un QR"
  /// ```
  String get qrSignIn => """Se connecter avec un QR""";

  /// ```dart
  /// "Votre serveur"
  /// ```
  String get qrServer => """Votre serveur""";

  /// ```dart
  /// "Afficher le code"
  /// ```
  String get qrShowCode => """Afficher le code""";

  /// ```dart
  /// "Serveur injoignable"
  /// ```
  String get qrUnreachable => """Serveur injoignable""";

  /// ```dart
  /// "Le code a expiré"
  /// ```
  String get qrExpired => """Le code a expiré""";

  /// ```dart
  /// "Impossible d'enregistrer la connexion sur cette montre"
  /// ```
  String get qrNotSaved =>
      """Impossible d'enregistrer la connexion sur cette montre""";

  /// ```dart
  /// "Recommencer"
  /// ```
  String get qrStartOver => """Recommencer""";

  /// ```dart
  /// "${host} envoie un certificat que cette montre ne peut pas vérifier. Ne l'acceptez que si l'empreinte est celle attendue."
  /// ```
  String certUntrustedBody(String host) =>
      """${host} envoie un certificat que cette montre ne peut pas vérifier. Ne l'acceptez que si l'empreinte est celle attendue.""";

  /// ```dart
  /// "Serveur non vérifié"
  /// ```
  String get certUntrustedShort => """Serveur non vérifié""";

  /// ```dart
  /// "Adresse du serveur modifiée"
  /// ```
  String get serverMovedShort => """Adresse du serveur modifiée""";

  /// ```dart
  /// "Approuver le certificat"
  /// ```
  String get trustCertificate => """Approuver le certificat""";

  /// ```dart
  /// "Faire confiance"
  /// ```
  String get certTrust => """Faire confiance""";

  /// ```dart
  /// "Impossible de lire le certificat du serveur"
  /// ```
  String get certUnreadable =>
      """Impossible de lire le certificat du serveur""";

  /// ```dart
  /// "Notifications"
  /// ```
  String get notifications => """Notifications""";

  /// ```dart
  /// "Autorisées"
  /// ```
  String get notificationsAllowed => """Autorisées""";

  /// ```dart
  /// "Bloquées"
  /// ```
  String get notificationsBlocked => """Bloquées""";

  /// ```dart
  /// "Suivre le téléphone"
  /// ```
  String get followPhone => """Suivre le téléphone""";

  /// ```dart
  /// "Couleur d'accent"
  /// ```
  String get accent => """Couleur d'accent""";

  /// ```dart
  /// "Votre couleur Nextcloud"
  /// ```
  String get accentServer => """Votre couleur Nextcloud""";

  /// ```dart
  /// "Couleur de Jukebox"
  /// ```
  String get accentApp => """Couleur de Jukebox""";

  /// ```dart
  /// "Accueil"
  /// ```
  String get home => """Accueil""";

  /// ```dart
  /// "Rien à afficher"
  /// ```
  String get homeEmpty => """Rien à afficher""";
}

class WatchMessagesFr extends WatchMessages {
  final MessagesFr _parent;
  const WatchMessagesFr(this._parent) : super(_parent);

  /// ```dart
  /// "Montre"
  /// ```
  String get title => """Montre""";

  /// ```dart
  /// "${name} veut se connecter"
  /// ```
  String requestTitle(String name) => """${name} veut se connecter""";

  /// ```dart
  /// "Elle utilisera votre compte ${account} sur ${server}."
  /// ```
  String requestBody(String account, String server) =>
      """Elle utilisera votre compte ${account} sur ${server}.""";

  /// ```dart
  /// "N'autorisez ceci que si la montre vous appartient. Elle obtient le même accès à votre compte que ce téléphone."
  /// ```
  String get requestWarning =>
      """N'autorisez ceci que si la montre vous appartient. Elle obtient le même accès à votre compte que ce téléphone.""";

  /// ```dart
  /// "Autoriser"
  /// ```
  String get allow => """Autoriser""";

  /// ```dart
  /// "Refuser"
  /// ```
  String get deny => """Refuser""";

  /// ```dart
  /// "Connexion de votre montre"
  /// ```
  String get transferring => """Connexion de votre montre""";

  /// ```dart
  /// "Laissez cet écran ouvert jusqu'à la fin."
  /// ```
  String get transferringBody => """Laissez cet écran ouvert jusqu'à la fin.""";

  /// ```dart
  /// "Votre montre est connectée"
  /// ```
  String get pairedSnack => """Votre montre est connectée""";

  /// ```dart
  /// "Montre injoignable"
  /// ```
  String get pairFailedSnack => """Montre injoignable""";

  /// ```dart
  /// "Ouvrez Jukebox sur votre montre et touchez « Ouvrir sur le téléphone ». La demande apparaîtra ici."
  /// ```
  String get waitingBody =>
      """Ouvrez Jukebox sur votre montre et touchez « Ouvrir sur le téléphone ». La demande apparaîtra ici.""";

  /// ```dart
  /// "Votre montre est connectée et reste au diapason de ce téléphone."
  /// ```
  String get pairedBody =>
      """Votre montre est connectée et reste au diapason de ce téléphone.""";

  /// ```dart
  /// "Connectée"
  /// ```
  String get pairedStatus => """Connectée""";

  /// ```dart
  /// "Votre montre"
  /// ```
  String get unnamedWatch => """Votre montre""";

  /// ```dart
  /// "Dissocier la montre"
  /// ```
  String get unpair => """Dissocier la montre""";

  /// ```dart
  /// "Déconnecter cette montre et cesser de synchroniser avec elle"
  /// ```
  String get unpairSubtitle =>
      """Déconnecter cette montre et cesser de synchroniser avec elle""";

  /// ```dart
  /// "Dissocier cette montre ?"
  /// ```
  String get unpairTitle => """Dissocier cette montre ?""";

  /// ```dart
  /// "La montre se déconnecte et oublie votre compte. Vous pouvez la reconfigurer à tout moment."
  /// ```
  String get unpairBody =>
      """La montre se déconnecte et oublie votre compte. Vous pouvez la reconfigurer à tout moment.""";
}

Map<String, String> get messagesFrMap => {
  """common.appTitle""": """Jukebox""",
  """common.add""": """Ajouter""",
  """common.cancel""": """Annuler""",
  """common.retry""": """Réessayer""",
  """common.refresh""": """Actualiser""",
  """common.logout""": """Déconnexion""",
  """common.copy""": """Copier""",
  """common.copied""": """Copié""",
  """common.closeDialog""": """Terminé""",
  """common.dismiss""": """Masquer""",
  """common.selectAll""": """Tout sélectionner""",
  """common.clearSelection""": """Effacer la sélection""",
  """common.search""": """Rechercher""",
  """common.clear""": """Effacer""",
  """common.more""": """Plus""",
  """common.sort""": """Trier""",
  """common.sortName""": """Nom""",
  """common.sortTitle""": """Titre""",
  """common.sortArtist""": """Artiste""",
  """common.sortAuthor""": """Auteur""",
  """common.sortChannel""": """Chaîne""",
  """common.sortCountry""": """Pays""",
  """common.sortNewest""": """Plus récents d'abord""",
  """common.sortMostSongs""": """Plus de titres""",
  """common.sortMostItems""": """Plus d'éléments""",
  """common.sortRecentlyAdded""": """Ajoutés récemment""",
  """common.sortRecentlyChanged""": """Modifiés récemment""",
  """common.sortYear""": """Année""",
  """common.permissionDenied""":
      """Vous n'avez pas la permission de faire cela""",
  """common.sessionExpiredTitle""": """Connexion expirée""",
  """common.sessionExpiredBody""":
      """Le serveur n'accepte plus votre connexion. Vos données sont toujours là, et toute modification attendra que vous vous reconnectiez.""",
  """common.signInAgain""": """Se reconnecter""",
  """common.serverMovedTitle""": """L'adresse du serveur a changé""",
  """common.serverMovedUnknownBody""":
      """Votre serveur redirige les modifications vers une autre adresse, elles ne peuvent donc pas être enregistrées. Elles attendent ici jusqu'à ce que vous vous reconnectiez avec l'adresse actuelle du serveur.""",
  """common.useNewAddress""": """Utiliser la nouvelle adresse""",
  """common.undo""": """Annuler""",
  """common.searchHint""": """Filtrer...""",
  """common.clearSearch""": """Effacer la recherche""",
  """login.connectToNextcloud""":
      """Connectez-vous à votre instance Nextcloud""",
  """login.serverUrl""": """URL du serveur""",
  """login.serverUrlHint""": """cloud.example.com""",
  """login.connect""": """Connexion""",
  """login.waitingForAuth""": """En attente d'authentification...
Veuillez terminer la connexion dans votre navigateur.""",
  """login.couldNotConnect""":
      """Impossible de se connecter au serveur. Veuillez vérifier l'URL.""",
  """login.loginFailed""": """Échec de la connexion. Veuillez réessayer.""",
  """login.seeDetails""": """Voir les détails""",
  """login.errorDetailsTitle""": """Détails de l'erreur""",
  """login.untrustedCertTitle""": """Certificat non approuvé""",
  """login.untrustedCertWarning""":
      """N'approuvez ce certificat que si vous reconnaissez l'empreinte. Approuver un certificat inattendu peut permettre à un attaquant de lire votre trafic.""",
  """login.trustCertificate""": """Approuver le certificat""",
  """login.certFingerprint""": """Empreinte SHA-256""",
  """login.certSubject""": """Sujet""",
  """login.certIssuer""": """Émetteur""",
  """login.certValidity""": """Validité""",
  """login.useAppPassword""":
      """Se connecter avec un mot de passe d'application""",
  """login.useBrowserLogin""": """Se connecter avec le navigateur""",
  """login.username""": """Nom d'utilisateur""",
  """login.appPassword""": """Mot de passe d'application""",
  """login.appPasswordHelp""":
      """Créez un mot de passe d'application dans Nextcloud sous Paramètres → Sécurité → Appareils et sessions. Utilisez-le si la connexion par navigateur ne s'ouvre pas ou si votre serveur utilise un certificat auto-signé.""",
  """login.appPasswordMissing""":
      """Veuillez saisir votre nom d'utilisateur et votre mot de passe d'application.""",
  """login.signIn""": """Se connecter""",
  """login.couldNotReachServer""":
      """Impossible de joindre le serveur. Vérifiez l'adresse ainsi que votre connexion réseau ou VPN.""",
  """login.connectionTimeout""":
      """Le serveur a mis trop de temps à répondre. Vérifiez votre connexion réseau ou VPN et réessayez.""",
  """login.couldNotSaveSignIn""":
      """Connexion réussie, mais cet appareil n'a pas pu l'enregistrer. Effacez le stockage de Jukebox dans les réglages de l'appareil, puis reconnectez-vous.""",
  """login.certProbeFailed""":
      """Impossible de lire le certificat du serveur pour le vérifier. La connexion est peut-être instable ou le serveur injoignable.""",
  """home.serverAppMissingTitle""": """Jukebox n'est pas installé""",
  """home.serverAppMissingBody""":
      """Cette application est un client pour l'application Jukebox sur Nextcloud. Il semble que Jukebox ne soit pas encore installé sur votre serveur. Demandez à votre administrateur de l'installer depuis le magasin d'applications Nextcloud, ou installez-le vous-même si vous avez un accès administrateur.""",
  """home.openAppStore""": """Ouvrir les apps Nextcloud""",
  """home.learnMore""": """En savoir plus""",
  """home.serverAppOutdatedTitle""": """Jukebox doit être mis à jour""",
  """nav.podcasts""": """Podcasts""",
  """nav.audiobooks""": """Livres audio""",
  """nav.music""": """Musique""",
  """nav.videos""": """Vidéos""",
  """nav.radio""": """Radio""",
  """nav.playlists""": """Playlists""",
  """podcasts.continueListening""": """Reprendre l'écoute""",
  """podcasts.subscriptions""": """Abonnements""",
  """podcasts.emptyTitle""": """Aucun podcast pour le moment""",
  """podcasts.emptyBody""":
      """Les podcasts auxquels vous vous abonnez dans Jukebox sur Nextcloud apparaissent ici.""",
  """podcasts.loadFailed""": """Impossible de charger vos podcasts""",
  """podcasts.episodesLoadFailed""": """Impossible de charger les épisodes""",
  """podcasts.showAsGrid""": """Afficher en grille""",
  """podcasts.showAsList""": """Afficher en liste""",
  """podcasts.favorite""": """Favori""",
  """podcasts.played""": """Écouté""",
  """podcasts.downloaded""": """Enregistré sur le serveur""",
  """podcasts.durationUnderMinute""": """Moins d'une minute""",
  """podcasts.newestFirst""": """Les plus récents d'abord""",
  """podcasts.oldestFirst""": """Les plus anciens d'abord""",
  """podcasts.hidePlayed""": """Masquer les épisodes écoutés""",
  """podcasts.noEpisodes""": """Aucun épisode pour le moment""",
  """podcasts.allEpisodesPlayed""": """Vous avez écouté tous les épisodes""",
  """podcasts.showMore""": """Afficher plus""",
  """podcasts.showLess""": """Afficher moins""",
  """podcasts.showNotes""": """Notes de l'épisode""",
  """podcasts.noShowNotes""": """Cet épisode n'a pas de notes.""",
  """podcasts.notesLoadFailed""": """Impossible de charger les notes""",
  """podcasts.settingFailed""": """Impossible d'enregistrer le réglage""",
  """podcasts.untitledEpisode""": """Épisode sans titre""",
  """podcasts.markPlayed""": """Marquer comme écouté""",
  """podcasts.markPlayedUpToHere""": """Marquer comme écouté jusqu'ici""",
  """podcasts.markUnplayed""": """Marquer comme non écouté""",
  """audiobooks.continueListening""": """Reprendre l'écoute""",
  """audiobooks.library""": """Bibliothèque""",
  """audiobooks.emptyTitle""": """Aucun livre audio pour le moment""",
  """audiobooks.emptyBody""":
      """Les livres audio des dossiers analysés par Jukebox sur Nextcloud apparaissent ici.""",
  """audiobooks.loadFailed""": """Impossible de charger vos livres audio""",
  """audiobooks.bookLoadFailed""": """Impossible de charger ce livre audio""",
  """audiobooks.sortRecentlyListened""": """Écoutés récemment""",
  """audiobooks.sortTitle""": """Titre""",
  """audiobooks.sortAuthor""": """Auteur""",
  """audiobooks.sortRecentlyAdded""": """Ajoutés récemment""",
  """audiobooks.bySeries""": """Séries""",
  """audiobooks.author""": """Auteur""",
  """audiobooks.allAuthors""": """Tous les auteurs""",
  """audiobooks.noSeries""": """Hors série""",
  """audiobooks.play""": """Lire""",
  """audiobooks.continueBook""": """Reprendre""",
  """audiobooks.listenAgain""": """Réécouter""",
  """audiobooks.finished""": """Terminé""",
  """audiobooks.listened""": """Écouté""",
  """audiobooks.currentChapter""": """Vous en êtes ici""",
  """audiobooks.bookmarks""": """Signets""",
  """audiobooks.noBookmarks""": """Aucun signet dans ce livre.""",
  """audiobooks.chapters""": """Chapitres""",
  """audiobooks.showBookTime""": """Afficher le temps du livre entier""",
  """audiobooks.showChapterTime""": """Afficher le temps de ce chapitre""",
  """audiobooks.addBookmark""": """Marquer ce passage""",
  """audiobooks.bookmarkNote""": """Note""",
  """audiobooks.bookmarkNoteHint""": """Facultatif""",
  """audiobooks.saveBookmark""": """Ajouter le signet""",
  """audiobooks.bookmarkAdded""": """Signet ajouté""",
  """audiobooks.editNote""": """Modifier la note""",
  """audiobooks.saveNote""": """Enregistrer""",
  """audiobooks.deleteBookmark""": """Supprimer le signet""",
  """audiobooks.bookmarkDeleted""": """Signet supprimé""",
  """audiobooks.markListened""": """Marquer comme écouté""",
  """audiobooks.markNotListened""": """Marquer comme non écouté""",
  """audiobooks.markListenedUpToHere""": """Marquer comme écouté jusqu'ici""",
  """music.albums""": """Albums""",
  """music.artists""": """Artistes""",
  """music.tracks""": """Titres""",
  """music.genres""": """Genres""",
  """music.emptyTitle""": """Aucune musique pour le moment""",
  """music.emptyBody""":
      """La musique des dossiers analysés par Jukebox sur Nextcloud apparaît ici.""",
  """music.loadFailed""": """Impossible de charger votre musique""",
  """music.albumLoadFailed""": """Impossible de charger cet album""",
  """music.artistLoadFailed""": """Impossible de charger cet artiste""",
  """music.genreLoadFailed""": """Impossible de charger ce genre""",
  """music.sortTitle""": """Titre""",
  """music.sortArtist""": """Artiste""",
  """music.sortAlbum""": """Album""",
  """music.sortYear""": """Année""",
  """music.sortRecentlyAdded""": """Ajoutés récemment""",
  """music.showAsGrid""": """Afficher en grille""",
  """music.showAsList""": """Afficher en liste""",
  """music.unknownAlbum""": """Album inconnu""",
  """music.unknownArtist""": """Artiste inconnu""",
  """music.untitledTrack""": """Sans titre""",
  """radio.favorites""": """Favoris""",
  """radio.stations""": """Vos stations""",
  """radio.emptyTitle""": """Aucune station pour le moment""",
  """radio.emptyBody""":
      """Trouvez des stations de radio du monde entier et gardez ici celles qui vous plaisent.""",
  """radio.loadFailed""": """Impossible de charger vos stations de radio""",
  """radio.search""": """Rechercher des stations""",
  """radio.searchFailed""": """Impossible de rechercher des stations""",
  """radio.noResults""": """Aucune station ne correspond""",
  """radio.saved""": """Enregistrée""",
  """radio.save""": """Enregistrer""",
  """radio.saveStation""": """Enregistrer la station""",
  """radio.nowPlaying""": """En cours de lecture""",
  """radio.genres""": """Genres""",
  """radio.popularNearby""": """Populaires près de chez vous""",
  """radio.popularWorldwide""": """Stations populaires""",
  """radio.popularFailed""":
      """Impossible de charger les stations populaires""",
  """radio.results""": """Stations""",
  """radio.genrePop""": """Pop""",
  """radio.genreRock""": """Rock""",
  """radio.genreJazz""": """Jazz""",
  """radio.genreClassical""": """Classique""",
  """radio.genreNews""": """Actualités""",
  """radio.genreTalk""": """Débats""",
  """radio.genreElectronic""": """Électronique""",
  """radio.genreHipHop""": """Hip-hop""",
  """radio.genreCountry""": """Country""",
  """radio.genreOldies""": """Oldies""",
  """radio.genreAmbient""": """Ambient""",
  """radio.genreChillout""": """Chill-out""",
  """radio.remove""": """Retirer la station""",
  """radio.favorite""": """Ajouter aux favoris""",
  """radio.unfavorite""": """Retirer des favoris""",
  """radio.favoriteFailed""": """Impossible de modifier vos favoris""",
  """radio.untitled""": """Station sans nom""",
  """radio.showAsGrid""": """Afficher en grille""",
  """radio.showAsList""": """Afficher en liste""",
  """videos.continueWatching""": """Reprendre""",
  """videos.shows""": """Séries""",
  """videos.otherVideos""": """Autres vidéos""",
  """videos.emptyTitle""": """Aucune vidéo pour l’instant""",
  """videos.emptyBody""":
      """Les vidéos de vos fichiers Nextcloud apparaissent ici dès que Jukebox les trouve.""",
  """videos.loadFailed""": """Impossible de charger vos vidéos""",
  """videos.seriesLoadFailed""": """Impossible de charger cette série""",
  """videos.playFailed""": """Impossible de lire cette vidéo""",
  """videos.specials""": """Épisodes spéciaux""",
  """videos.playSeason""": """Lire la saison""",
  """videos.playAll""": """Tout lire""",
  """videos.watched""": """Vu""",
  """videos.fullscreen""": """Plein écran""",
  """videos.exitFullscreen""": """Quitter le plein écran""",
  """videos.subtitles""": """Sous-titres""",
  """videos.subtitlesOff""": """Désactivés""",
  """videos.tabVideos""": """Vidéos""",
  """videos.tabYouTube""": """YouTube""",
  """youtube.allVideos""": """Toutes les vidéos""",
  """youtube.emptyTitle""": """Pas encore de vidéos YouTube""",
  """youtube.emptyBody""":
      """Collez le lien d’une vidéo YouTube pour l’ajouter, ou d’une chaîne pour la suivre et recevoir ses nouvelles vidéos. Elles se lisent ici, dans le lecteur de YouTube.""",
  """youtube.loadFailed""": """Impossible de charger vos vidéos YouTube""",
  """youtube.newBadge""": """Nouveau""",
  """youtube.channels""": """Chaînes""",
  """youtube.noChannelsTitle""": """Pas encore de chaînes""",
  """youtube.noChannelsBody""":
      """Ajoutez le lien d’une chaîne pour la suivre et recevoir ses nouvelles vidéos.""",
  """youtube.add""": """Ajouter une vidéo ou une chaîne""",
  """youtube.linkLabel""": """Lien d’une vidéo ou d’une chaîne YouTube""",
  """youtube.linkHint""": """https://www.youtube.com/…""",
  """youtube.addVideo""": """Ajouter la vidéo""",
  """youtube.followChannel""": """Suivre la chaîne""",
  """youtube.addFailed""": """Impossible d’ajouter la vidéo""",
  """youtube.followFailed""": """Impossible de suivre la chaîne""",
  """youtube.notYouTube""":
      """Ce n’est pas un lien vers une vidéo ou une chaîne YouTube""",
  """youtube.checkChannels""":
      """Chercher de nouvelles vidéos sur les chaînes""",
  """youtube.noNewVideos""": """Aucune nouvelle vidéo""",
  """youtube.checkFailed""": """Impossible de vérifier les chaînes""",
  """youtube.notify""": """Prévenir des nouvelles vidéos""",
  """youtube.notifyFailed""":
      """Impossible de modifier les notifications de cette chaîne""",
  """youtube.unfollow""": """Ne plus suivre""",
  """youtube.unfollowBody""":
      """Ses vidéos partent aussi, sauf celles qui sont dans une playlist.""",
  """youtube.unfollowFailed""": """Impossible de ne plus suivre la chaîne""",
  """youtube.openOnYouTube""": """Ouvrir sur YouTube""",
  """youtube.remove""": """Retirer""",
  """youtube.removeFailed""": """Impossible de retirer la vidéo""",
  """youtube.notDownloadable""":
      """Les vidéos YouTube ne peuvent pas être téléchargées""",
  """youtube.opensInBrowser""":
      """Sur cet ordinateur, les vidéos YouTube s’ouvrent dans votre navigateur""",
  """youtube.about""": """YouTube dans Jukebox""",
  """youtube.aboutPlayer""":
      """Les vidéos se lisent dans le lecteur de YouTube, avec ses commandes. Elles se mettent en pause quand vous quittez l’app, et ne peuvent être ni téléchargées ni diffusées.""",
  """youtube.aboutPip""":
      """Quand vous quittez l’app, la vidéo continue en image dans l’image.""",
  """youtube.aboutNoPip""":
      """Sur iPhone et iPad, les vidéos YouTube n’ont pas d’image dans l’image.""",
  """youtube.aboutBrowser""":
      """Sur cet ordinateur, les vidéos YouTube s’ouvrent dans votre navigateur.""",
  """youtube.errorInvalid""": """Ce n’est pas une vidéo YouTube valide""",
  """youtube.errorPlayer""":
      """Le lecteur de YouTube ne peut pas lire cette vidéo ici""",
  """youtube.errorGone""":
      """Cette vidéo est privée ou n’est plus sur YouTube""",
  """youtube.errorEmbedding""":
      """Cette vidéo ne peut pas être lue en dehors de YouTube""",
  """youtube.errorOther""": """YouTube n’a pas pu lire cette vidéo""",
  """youtube.closePlayer""": """Fermer la vidéo""",
  """playlists.yours""": """Vos playlists""",
  """playlists.sharedWithYou""": """Partagées avec vous""",
  """playlists.emptyTitle""": """Aucune playlist""",
  """playlists.emptyBody""":
      """Créez-en une ici, ou utilisez « Ajouter à une playlist… » sur un titre, un album, un épisode ou un chapitre de livre audio.""",
  """playlists.loadFailed""": """Impossible de charger vos playlists""",
  """playlists.playlistLoadFailed""":
      """Impossible de charger cette playlist""",
  """playlists.newPlaylist""": """Nouvelle playlist""",
  """playlists.name""": """Nom""",
  """playlists.create""": """Créer""",
  """playlists.rename""": """Renommer""",
  """playlists.renameTitle""": """Renommer la playlist""",
  """playlists.editDescription""": """Modifier la description""",
  """playlists.description""": """Description""",
  """playlists.save""": """Enregistrer""",
  """playlists.delete""": """Supprimer la playlist""",
  """playlists.deleteBody""": """Son contenu reste dans votre bibliothèque.""",
  """playlists.deleteConfirm""": """Supprimer""",
  """playlists.smart""": """Playlist intelligente""",
  """playlists.smartNote""":
      """Ses règles choisissent son contenu. Modifiez les règles sur le web.""",
  """playlists.readOnly""":
      """Seule la personne à qui elle appartient peut la modifier.""",
  """playlists.continuePlaying""": """Reprendre""",
  """playlists.fromStart""": """Depuis le début""",
  """playlists.nothingHere""": """Rien ici""",
  """playlists.nothingHereBody""":
      """Utilisez « Ajouter à une playlist… » sur un titre, un album, un épisode ou un chapitre de livre audio.""",
  """playlists.nothingPlayable""":
      """Rien dans cette playlist ne se lit dans l'app""",
  """playlists.playsOnWeb""": """Se lit sur le web""",
  """playlists.unavailable""": """N'est plus disponible""",
  """playlists.kindTrack""": """Titre""",
  """playlists.kindEpisode""": """Épisode de podcast""",
  """playlists.kindVideo""": """Vidéo""",
  """playlists.kindYouTube""": """YouTube""",
  """playlists.kindRadio""": """Station de radio""",
  """playlists.kindChapter""": """Chapitre de livre audio""",
  """playlists.addToPlaylist""": """Ajouter à une playlist…""",
  """playlists.noPlaylists""":
      """Vous n'avez aucune playlist à laquelle ajouter.""",
  """playlists.nothingAdded""": """Rien n'a pu être ajouté""",
  """playlists.addFailed""": """Impossible d'ajouter à la playlist""",
  """playlists.createFailed""": """Impossible de créer la playlist""",
  """playlists.saveFailed""": """Impossible d'enregistrer la playlist""",
  """playlists.deleteFailed""": """Impossible de supprimer la playlist""",
  """playlists.remove""": """Retirer de la playlist""",
  """playlists.removed""": """Retiré de la playlist""",
  """playlists.removeFailed""": """Impossible de le retirer""",
  """playlists.moveFailed""": """Impossible de le déplacer""",
  """playlists.dragToReorder""": """Faites glisser pour réordonner""",
  """player.notificationChannel""": """Lecture""",
  """player.nowPlaying""": """En cours de lecture""",
  """player.miniPlayer""": """Lecteur""",
  """player.playing""": """En lecture""",
  """player.paused""": """En pause""",
  """player.play""": """Lire""",
  """player.pause""": """Pause""",
  """player.resume""": """Reprendre""",
  """player.playNext""": """Lire ensuite""",
  """player.addToQueue""": """Ajouter à la file d'attente""",
  """player.playingNext""": """Sera lu ensuite""",
  """player.addedToQueue""": """Ajouté à la file d'attente""",
  """player.alreadyQueued""": """Déjà dans la file d'attente""",
  """player.details""": """Détails""",
  """player.moreActions""": """Plus d'actions""",
  """player.previous""": """Précédent""",
  """player.next""": """Suivant""",
  """player.volume""": """Volume""",
  """player.mute""": """Couper le son""",
  """player.unmute""": """Rétablir le son""",
  """player.speed""": """Vitesse de lecture""",
  """player.sleepTimer""": """Minuteur de veille""",
  """player.sleepEndOfEpisode""": """Fin de l'épisode""",
  """player.sleepEndOfChapter""": """Fin du chapitre""",
  """player.sleepEndOfEpisodeShort""": """Fin""",
  """player.sleepOff""": """Désactiver""",
  """player.queue""": """File d'attente""",
  """player.info""": """Infos""",
  """player.queueEmpty""": """La file d'attente est vide.""",
  """player.reorder""": """Réorganiser""",
  """player.removeFromQueue""": """Retirer de la file d'attente""",
  """player.close""": """Fermer""",
  """player.resizePanel""": """Redimensionner le panneau""",
  """player.playFailed""": """Impossible de lire cet épisode""",
  """player.shuffle""": """Lecture aléatoire""",
  """player.shuffleOn""": """Lecture aléatoire activée""",
  """player.repeat""": """Répéter""",
  """player.repeatOn""": """Répétition activée""",
  """player.lyrics""": """Paroles""",
  """player.lyricsNone""": """Pas de paroles pour cette chanson""",
  """player.lyricsOffline""": """Les paroles ont besoin de votre serveur""",
  """player.lyricsFollow""": """Suivre les paroles""",
  """player.live""": """En direct""",
  """player.liveFailed""": """La connexion à la station a été perdue""",
  """cast.cast""": """Caster""",
  """cast.pickerTitle""": """Caster vers un appareil""",
  """cast.searching""": """Recherche d'appareils sur votre réseau…""",
  """cast.requirementsNoHost""":
      """La TV ou l'enceinte récupère l'audio directement depuis votre serveur. Elle doit être sur le même réseau que cet appareil, et votre serveur doit être joignable depuis ce réseau.""",
  """cast.stopCasting""": """Arrêter le cast""",
  """cast.cantStart""": """Impossible de lancer le cast""",
  """cast.notForYouTube""":
      """Les vidéos YouTube ne peuvent pas être castées""",
  """cast.errorServerTooOld""":
      """Votre serveur Jukebox est trop ancien pour le cast. Mettez Jukebox à jour sur votre serveur.""",
  """cast.errorLinkFailed""":
      """Impossible d'obtenir un lien pour la TV depuis votre serveur. Vérifiez votre connexion et réessayez.""",
  """cast.errorReceiverFailedNoHost""":
      """La TV n'a pas pu lire l'épisode. Elle ne peut probablement pas joindre votre serveur depuis son réseau.""",
  """cast.errorConnectFailedNoDevice""":
      """Impossible de se connecter à l'appareil.""",
  """cast.errorSessionDropped""":
      """La connexion à la TV a été perdue. L'épisode est en pause sur cet appareil.""",
  """downloads.title""": """Téléchargements""",
  """downloads.download""": """Télécharger""",
  """downloads.removeDownload""": """Supprimer le téléchargement""",
  """downloads.cancelDownload""": """Annuler le téléchargement""",
  """downloads.retryDownload""": """Réessayer le téléchargement""",
  """downloads.onDevice""": """Téléchargé""",
  """downloads.queued""": """En attente de téléchargement""",
  """downloads.waitingForWifi""": """En attente du Wi-Fi""",
  """downloads.failed""": """Échec du téléchargement""",
  """downloads.started""": """Téléchargement en cours""",
  """downloads.removed""": """Téléchargement supprimé""",
  """downloads.emptyTitle""": """Aucun téléchargement""",
  """downloads.emptyBody""":
      """Téléchargez des épisodes et des livres audio pour les écouter sans connexion.""",
  """downloads.inProgress""": """Téléchargement en cours""",
  """downloads.onThisDevice""": """Sur cet appareil""",
  """downloads.deletePlayed""": """Supprimer les écoutés et terminés""",
  """downloads.deleteAll""": """Tout supprimer""",
  """downloads.delete""": """Supprimer""",
  """downloads.deleteOneTitle""": """Supprimer ce téléchargement ?""",
  """downloads.deleteOneBody""":
      """L'épisode reste sur votre serveur et vous pouvez le télécharger à nouveau.""",
  """downloads.deleteBookBody""":
      """Le livre audio reste sur votre serveur et vous pouvez le télécharger à nouveau.""",
  """downloads.deletePlayedTitle""": """Supprimer ce que vous avez terminé ?""",
  """downloads.deleteAllTitle""": """Supprimer tous les téléchargements ?""",
  """downloads.deleteAllBody""":
      """Tous les épisodes et livres audio téléchargés sont supprimés de cet appareil. Ils restent sur votre serveur.""",
  """downloads.nothingPlayed""": """Rien d'écouté ni de terminé à supprimer""",
  """downloads.offlineDownloads""": """Vos téléchargements""",
  """downloads.overMobileData""": """Télécharger avec les données mobiles""",
  """downloads.overMobileDataBody""":
      """Désactivé, les téléchargements attendent le Wi-Fi.""",
  """downloads.notificationRunning""":
      """Téléchargement pour une écoute hors ligne""",
  """onboarding.next""": """Suivant""",
  """onboarding.back""": """Retour""",
  """onboarding.skip""": """Ignorer""",
  """onboarding.welcomeUpdateTitle""": """Nouveautés""",
  """onboarding.dev.forceAllFeatures""":
      """Forcer toutes les fonctionnalités""",
  """notificationsIntro.title""": """Restez informé""",
  """notificationsIntro.body""":
      """Jukebox peut vous avertir de l'activité de votre compte Nextcloud. Les notifications sont récupérées depuis votre propre serveur Nextcloud — rien ne passe par Google ni par des tiers.""",
  """notificationsIntro.bullet1""": """Alertes d'activité""",
  """notificationsIntro.bullet2""":
      """Récupérées directement depuis votre serveur""",
  """notificationsIntro.bullet3""":
      """Fonctionne même lorsque l'app est fermée""",
  """notificationsIntro.enableButton""": """Activer les notifications""",
  """notificationsIntro.skipButton""": """Pas maintenant""",
  """notificationsIntro.permissionDeniedTitle""": """Permission refusée""",
  """notificationsIntro.permissionDeniedBody""":
      """Vous pourrez activer les notifications plus tard dans les réglages de l'app. Si votre appareil les bloque, vous devrez d'abord les autoriser dans les réglages système.""",
  """notificationsIntro.ok""": """OK""",
  """about.title""": """À propos""",
  """about.developer""": """Développeur""",
  """about.whatsNew""": """Nouveautés""",
  """about.repository""": """Code source""",
  """about.nextcloudApp""": """App Nextcloud""",
  """about.privacyPolicy""": """Politique de confidentialité""",
  """about.feedback""": """Commentaires & problèmes""",
  """about.serverVersion""": """Serveur Nextcloud""",
  """about.jukeboxServerVersion""": """Jukebox sur le serveur""",
  """about.versionUnknown""": """Inconnu""",
  """about.buyMeACoffee""": """Offrez-moi un café""",
  """settings.title""": """Réglages de l'app""",
  """settings.searchHint""": """Rechercher dans les réglages""",
  """settings.searchEmpty""":
      """Aucun réglage ne correspond à votre recherche.""",
  """settings.generalSection""": """Général""",
  """settings.generalSectionBody""": """Langue, thème et couleurs""",
  """settings.language""": """Langue""",
  """settings.systemLanguage""": """Par défaut du système""",
  """settings.theme""": """Thème""",
  """settings.themeNames.system""": """Par défaut du système""",
  """settings.themeNames.light""": """Clair""",
  """settings.themeNames.dark""": """Sombre""",
  """settings.useServerThemeColor""":
      """Utiliser la couleur du thème Nextcloud""",
  """settings.useServerThemeColorBody""":
      """Teinte l'application avec la couleur du thème de votre utilisateur Nextcloud. Désactivez pour utiliser les couleurs propres à l'application.""",
  """settings.navigation""": """Navigation""",
  """settings.navigationBody""":
      """Les sections affichées, et dans quel ordre""",
  """settings.navigationHint""":
      """Faites glisser pour réordonner. La première section s'ouvre au démarrage de l'application.""",
  """settings.navigationLastSection""":
      """Au moins une section reste affichée""",
  """settings.notificationsSection""": """Notifications""",
  """settings.notificationsSectionBody""":
      """Alertes et fréquence de vérification de l'activité""",
  """settings.enableNotifications""": """Activer les notifications""",
  """settings.enableNotificationsBody""":
      """Afficher des alertes pour l'activité de votre compte Nextcloud.""",
  """settings.pollInterval""": """Vérifier les nouvelles activités""",
  """settings.pollInterval15m""": """Toutes les 15 minutes""",
  """settings.pollInterval30m""": """Toutes les 30 minutes""",
  """settings.pollInterval1h""": """Toutes les heures""",
  """settings.pollInterval2h""": """Toutes les 2 heures""",
  """settings.pollInterval6h""": """Toutes les 6 heures""",
  """settings.permissionDenied""":
      """La permission de notification a été refusée. Activez-la dans les réglages système.""",
  """settings.delivery""": """Distribution""",
  """settings.deliveryPolling""": """Vérifications périodiques""",
  """settings.deliveryUnifiedPush""": """UnifiedPush""",
  """settings.deliveryPollingBody""":
      """Jukebox vérifie régulièrement la nouvelle activité sur votre serveur.""",
  """settings.deliveryNoDistributor""":
      """Aucun distributeur UnifiedPush n'est disponible. Jukebox vérifie régulièrement en attendant qu'un distributeur soit configuré.""",
  """settings.deliveryServerUnsupported""":
      """Votre serveur n'accepte pas le web push. Jukebox vérifie régulièrement à la place.""",
  """settings.deliveryFailed""":
      """Impossible de s'abonner aux notifications push. Jukebox vérifie régulièrement à la place.""",
  """settings.noDistributorTitle""": """Installez un distributeur""",
  """settings.noDistributorBody""":
      """UnifiedPush distribue les notifications via une application distributrice distincte, comme ntfy, NextPush ou Sunup. Installez-en une, puis choisissez à nouveau UnifiedPush.""",
  """settings.chooseDistributor""": """Choisissez un distributeur""",
  """settings.learnMore""": """En savoir plus""",
  """settings.serverNoWebPush""":
      """Votre serveur n'accepte pas le web push. Il faut Nextcloud 34 ou plus récent, avec le web push autorisé dans Paramètres d'administration → Notifications.""",
  """settings.deliveryEnabled""":
      """Les notifications instantanées sont activées.""",
  """settings.pushSetup""": """Configurer UnifiedPush""",
  """settings.pushSetupSubtitle""":
      """Ce dont les notifications instantanées ont besoin""",
  """settings.pushSetupStep1""":
      """Installez une application distributrice UnifiedPush, comme ntfy, NextPush ou Sunup.""",
  """settings.pushSetupStep2""":
      """Votre serveur doit utiliser Nextcloud 34 ou plus récent, avec le web push autorisé par un administrateur dans Paramètres d'administration → Notifications.""",
  """settings.pushSetupStep3""":
      """Choisissez UnifiedPush sous Distribution, puis votre distributeur.""",
  """settings.pushSetupNote""":
      """Jukebox continue de vérifier selon le planning jusqu'à ce que votre serveur confirme l'abonnement.""",
  """settings.watchSubtitle""":
      """Associer une montre Wear OS et la connecter""",
  """settings.diagnostics.title""": """Journaux de diagnostic""",
  """settings.diagnostics.subtitle""":
      """Consulter et partager un journal anonymisé pour signaler un bug""",
  """settings.diagnostics.body""":
      """Jukebox conserve sur cet appareil un court journal de ses requêtes, synchronisations et erreurs. Les adresses de serveur, noms d'utilisateur, mots de passe et jetons sont masqués, et le contenu de votre bibliothèque n'est jamais enregistré. Partagez-le lorsque vous signalez un problème.""",
  """settings.diagnostics.thisDevice""": """Cet appareil""",
  """settings.diagnostics.watch""": """Montre""",
  """settings.diagnostics.problemsOnly""": """Problèmes uniquement""",
  """settings.diagnostics.empty""": """Rien n'a encore été enregistré""",
  """settings.diagnostics.copied""": """Journal copié""",
  """settings.diagnostics.share""": """Partager""",
  """settings.diagnostics.shareFailed""":
      """Impossible de partager le journal""",
  """settings.diagnostics.clearTitle""": """Effacer le journal ?""",
  """settings.diagnostics.clearBody""":
      """Cela supprime tout ce qui a été enregistré sur cet appareil jusqu'à présent.""",
  """settings.diagnostics.watchLoading""": """Interrogation de votre montre…""",
  """settings.diagnostics.watchUnavailable""":
      """Impossible de joindre votre montre. Ouvrez Jukebox sur la montre et réessayez.""",
  """notifications.title""": """Notifications""",
  """notifications.empty""": """Aucune nouvelle notification.""",
  """notifications.failedToLoad""":
      """Impossible de charger les notifications.""",
  """notifications.dismissAll""": """Tout ignorer""",
  """notifications.justNow""": """à l'instant""",
  """notifications.dismissed""": """Notification ignorée""",
  """share.title""": """Partager vers Jukebox""",
  """share.subscribe""": """S'abonner""",
  """share.save""": """Enregistrer dans Jukebox""",
  """share.follow""": """Suivre la chaîne""",
  """share.addToPlaylist""": """Ajouter à la playlist""",
  """share.kindPodcast""": """Podcast""",
  """share.kindYouTubeVideo""": """Vidéo YouTube""",
  """share.kindYouTubeChannel""": """Chaîne YouTube""",
  """share.kindYouTubePlaylist""": """Playlist YouTube""",
  """share.kindRadio""": """Flux radio""",
  """share.unsupported""": """Jukebox ne peut pas utiliser ce lien""",
  """share.unsupportedHint""":
      """Partagez vers Jukebox le flux d'un podcast, une vidéo ou une chaîne YouTube, ou un flux radio.""",
  """share.youtubePlaylistHint""":
      """Jukebox enregistre les vidéos et les chaînes YouTube, pas les playlists. Partagez une vidéo de cette playlist, ou sa chaîne.""",
  """share.radioTitle""": """Ajoutez cette station depuis la recherche Radio""",
  """share.radioHint""":
      """Jukebox ajoute les stations qu'il trouve dans son annuaire. Cherchez cette station dans Radio, dans Jukebox sur le web.""",
  """share.subscribed""": """Abonné""",
  """share.alreadySubscribed""": """Vous êtes déjà abonné""",
  """share.saved""": """Enregistré dans Jukebox""",
  """share.following""": """Vous suivez cette chaîne""",
  """share.noPlaylists""": """Vous n'avez aucune playlist où ajouter.""",
  """share.needsServer""":
      """Cela nécessite votre serveur. Vérifiez votre connexion et réessayez.""",
  """share.failed""": """Une erreur s'est produite. Réessayez.""",
  """share.watch""": """Regarder""",
  """search.title""": """Rechercher""",
  """search.hint""": """Rechercher dans votre bibliothèque""",
  """search.kindMusic""": """Musique""",
  """search.kindVideos""": """Vidéos""",
  """search.kindPodcasts""": """Podcasts""",
  """search.kindAudiobooks""": """Livres audio""",
  """search.kindRadio""": """Radio""",
  """search.groupTracks""": """Titres""",
  """search.groupAlbums""": """Albums""",
  """search.groupArtists""": """Artistes""",
  """search.groupPodcasts""": """Podcasts""",
  """search.groupEpisodes""": """Épisodes de podcast""",
  """search.groupAudiobooks""": """Livres audio""",
  """search.groupVideos""": """Vidéos""",
  """search.groupStations""": """Stations de radio""",
  """search.typeMore""":
      """Saisissez au moins deux caractères pour rechercher.""",
  """search.failed""": """Impossible de rechercher dans votre bibliothèque""",
  """search.recent""": """Recherches récentes""",
  """search.clearRecent""": """Effacer les recherches récentes""",
  """search.forgetRecent""": """Retirer des recherches récentes""",
  """search.openOnWeb""": """Ouvrir sur le web""",
  """search.goToAlbum""": """Aller à l'album""",
  """search.trackFailed""": """Impossible de trouver ce titre""",
  """sync.offline""": """Hors ligne""",
  """sync.syncing""": """Synchronisation des modifications…""",
  """sync.synced""": """Toutes les modifications sont enregistrées""",
  """sync.syncError""": """Impossible de synchroniser les modifications""",
  """sync.failedOne""":
      """Impossible d'enregistrer une modification : le serveur a échoué à plusieurs reprises.""",
  """sync.retry""": """Réessayer""",
  """wear.notSignedIn""": """Connectez-vous sur votre téléphone""",
  """wear.account""": """Compte""",
  """wear.openOnPhone""": """Ouvrir sur le téléphone""",
  """wear.openedOnPhone""": """Regardez votre téléphone""",
  """wear.openOnPhoneFailed""": """Téléphone injoignable""",
  """wear.setupTitle""": """Configurer Jukebox""",
  """wear.setupBody""":
      """Connectez-vous depuis votre téléphone — rien à saisir ici.""",
  """wear.setupNoLink""": """Aucune liaison au téléphone""",
  """wear.setupNoLinkBody""":
      """Cette montre n'atteint aucun téléphone. Jukebox en a besoin d'un pour se connecter.""",
  """wear.setupNoPhone""": """Connectez votre téléphone""",
  """wear.setupNoPhoneBody""":
      """Rapprochez votre téléphone et laissez cet écran ouvert.""",
  """wear.setupPhoneSignedOut""":
      """Connectez-vous d'abord sur votre téléphone""",
  """wear.setupPhoneSignedOutBody""":
      """Votre téléphone n'est pas encore connecté à Jukebox.""",
  """wear.setupSyncing""": """Récupération de votre bibliothèque""",
  """wear.setupSyncingBody""": """Presque terminé.""",
  """wear.signOutWait""": """Envoyer d'abord""",
  """wear.signOutSending""": """Envoi…""",
  """wear.signOutAnyway""": """Se déconnecter quand même""",
  """wear.signOutTitle""": """Se déconnecter ?""",
  """wear.signOutBody""":
      """Cette montre se déconnecte. Votre téléphone reste connecté.""",
  """wear.settings""": """Réglages""",
  """wear.refreshInterval""": """Actualiser""",
  """wear.refreshOff""": """Désactivé""",
  """wear.allSaved""": """Tout est enregistré""",
  """wear.agoJustNow""": """à l'instant""",
  """wear.setUpAgain""": """Reconfigurer""",
  """wear.sessionExpiredShort""":
      """Votre téléphone doit reconnecter cette montre.""",
  """wear.needsConnection""": """Connexion nécessaire""",
  """wear.needsWifi""": """Wi-Fi requis pour le serveur""",
  """wear.crown""": """Couronne""",
  """wear.crownScrollsList""": """Faire défiler la liste""",
  """wear.crownTurnsPages""": """Changer de page""",
  """wear.qrSignIn""": """Se connecter avec un QR""",
  """wear.qrServer""": """Votre serveur""",
  """wear.qrShowCode""": """Afficher le code""",
  """wear.qrUnreachable""": """Serveur injoignable""",
  """wear.qrExpired""": """Le code a expiré""",
  """wear.qrNotSaved""":
      """Impossible d'enregistrer la connexion sur cette montre""",
  """wear.qrStartOver""": """Recommencer""",
  """wear.certUntrustedShort""": """Serveur non vérifié""",
  """wear.serverMovedShort""": """Adresse du serveur modifiée""",
  """wear.trustCertificate""": """Approuver le certificat""",
  """wear.certTrust""": """Faire confiance""",
  """wear.certUnreadable""": """Impossible de lire le certificat du serveur""",
  """wear.notifications""": """Notifications""",
  """wear.notificationsAllowed""": """Autorisées""",
  """wear.notificationsBlocked""": """Bloquées""",
  """wear.followPhone""": """Suivre le téléphone""",
  """wear.accent""": """Couleur d'accent""",
  """wear.accentServer""": """Votre couleur Nextcloud""",
  """wear.accentApp""": """Couleur de Jukebox""",
  """wear.home""": """Accueil""",
  """wear.homeEmpty""": """Rien à afficher""",
  """watch.title""": """Montre""",
  """watch.requestWarning""":
      """N'autorisez ceci que si la montre vous appartient. Elle obtient le même accès à votre compte que ce téléphone.""",
  """watch.allow""": """Autoriser""",
  """watch.deny""": """Refuser""",
  """watch.transferring""": """Connexion de votre montre""",
  """watch.transferringBody""": """Laissez cet écran ouvert jusqu'à la fin.""",
  """watch.pairedSnack""": """Votre montre est connectée""",
  """watch.pairFailedSnack""": """Montre injoignable""",
  """watch.waitingBody""":
      """Ouvrez Jukebox sur votre montre et touchez « Ouvrir sur le téléphone ». La demande apparaîtra ici.""",
  """watch.pairedBody""":
      """Votre montre est connectée et reste au diapason de ce téléphone.""",
  """watch.pairedStatus""": """Connectée""",
  """watch.unnamedWatch""": """Votre montre""",
  """watch.unpair""": """Dissocier la montre""",
  """watch.unpairSubtitle""":
      """Déconnecter cette montre et cesser de synchroniser avec elle""",
  """watch.unpairTitle""": """Dissocier cette montre ?""",
  """watch.unpairBody""":
      """La montre se déconnecte et oublie votre compte. Vous pouvez la reconfigurer à tout moment.""",
};
