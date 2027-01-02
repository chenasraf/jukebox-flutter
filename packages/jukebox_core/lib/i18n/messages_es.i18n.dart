// GENERATED FILE, do not edit!
// ignore_for_file: annotate_overrides, non_constant_identifier_names, prefer_single_quotes, unused_element, unused_field, unnecessary_string_interpolations, unnecessary_brace_in_string_interps
import 'package:i18n/i18n.dart' as i18n;
import 'messages.i18n.dart';

String get _languageCode => 'es';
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

class MessagesEs extends Messages {
  const MessagesEs();
  String get locale => "es";
  String get languageCode => "es";
  CommonMessagesEs get common => CommonMessagesEs(this);
  LoginMessagesEs get login => LoginMessagesEs(this);
  HomeMessagesEs get home => HomeMessagesEs(this);
  NavMessagesEs get nav => NavMessagesEs(this);
  PodcastsMessagesEs get podcasts => PodcastsMessagesEs(this);
  AudiobooksMessagesEs get audiobooks => AudiobooksMessagesEs(this);
  MusicMessagesEs get music => MusicMessagesEs(this);
  RadioMessagesEs get radio => RadioMessagesEs(this);
  VideosMessagesEs get videos => VideosMessagesEs(this);
  YoutubeMessagesEs get youtube => YoutubeMessagesEs(this);
  PlaylistsMessagesEs get playlists => PlaylistsMessagesEs(this);
  PlayerMessagesEs get player => PlayerMessagesEs(this);
  CastMessagesEs get cast => CastMessagesEs(this);
  DownloadsMessagesEs get downloads => DownloadsMessagesEs(this);
  OnboardingMessagesEs get onboarding => OnboardingMessagesEs(this);
  NotificationsIntroMessagesEs get notificationsIntro =>
      NotificationsIntroMessagesEs(this);
  AboutMessagesEs get about => AboutMessagesEs(this);
  SettingsMessagesEs get settings => SettingsMessagesEs(this);
  NotificationsMessagesEs get notifications => NotificationsMessagesEs(this);
  ShareMessagesEs get share => ShareMessagesEs(this);
  SearchMessagesEs get search => SearchMessagesEs(this);
  SyncMessagesEs get sync => SyncMessagesEs(this);
  WearMessagesEs get wear => WearMessagesEs(this);
  WatchMessagesEs get watch => WatchMessagesEs(this);
}

class CommonMessagesEs extends CommonMessages {
  final MessagesEs _parent;
  const CommonMessagesEs(this._parent) : super(_parent);

  /// ```dart
  /// "Jukebox"
  /// ```
  String get appTitle => """Jukebox""";

  /// ```dart
  /// "Añadir"
  /// ```
  String get add => """Añadir""";

  /// ```dart
  /// "Cancelar"
  /// ```
  String get cancel => """Cancelar""";

  /// ```dart
  /// "Reintentar"
  /// ```
  String get retry => """Reintentar""";

  /// ```dart
  /// "Actualizar"
  /// ```
  String get refresh => """Actualizar""";

  /// ```dart
  /// "Cerrar sesión"
  /// ```
  String get logout => """Cerrar sesión""";

  /// ```dart
  /// "Copiar"
  /// ```
  String get copy => """Copiar""";

  /// ```dart
  /// "Copiado"
  /// ```
  String get copied => """Copiado""";

  /// ```dart
  /// "Listo"
  /// ```
  String get closeDialog => """Listo""";

  /// ```dart
  /// "Descartar"
  /// ```
  String get dismiss => """Descartar""";

  /// ```dart
  /// "Seleccionar todo"
  /// ```
  String get selectAll => """Seleccionar todo""";

  /// ```dart
  /// "Borrar selección"
  /// ```
  String get clearSelection => """Borrar selección""";

  /// ```dart
  /// "Buscar"
  /// ```
  String get search => """Buscar""";

  /// ```dart
  /// "Borrar"
  /// ```
  String get clear => """Borrar""";

  /// ```dart
  /// "Más"
  /// ```
  String get more => """Más""";

  /// ```dart
  /// "Ordenar"
  /// ```
  String get sort => """Ordenar""";

  /// ```dart
  /// "Nombre"
  /// ```
  String get sortName => """Nombre""";

  /// ```dart
  /// "Título"
  /// ```
  String get sortTitle => """Título""";

  /// ```dart
  /// "Artista"
  /// ```
  String get sortArtist => """Artista""";

  /// ```dart
  /// "Autor"
  /// ```
  String get sortAuthor => """Autor""";

  /// ```dart
  /// "Canal"
  /// ```
  String get sortChannel => """Canal""";

  /// ```dart
  /// "País"
  /// ```
  String get sortCountry => """País""";

  /// ```dart
  /// "Más recientes primero"
  /// ```
  String get sortNewest => """Más recientes primero""";

  /// ```dart
  /// "Más canciones"
  /// ```
  String get sortMostSongs => """Más canciones""";

  /// ```dart
  /// "Más elementos"
  /// ```
  String get sortMostItems => """Más elementos""";

  /// ```dart
  /// "Añadidos recientemente"
  /// ```
  String get sortRecentlyAdded => """Añadidos recientemente""";

  /// ```dart
  /// "Modificados recientemente"
  /// ```
  String get sortRecentlyChanged => """Modificados recientemente""";

  /// ```dart
  /// "Año"
  /// ```
  String get sortYear => """Año""";

  /// ```dart
  /// "No tienes permiso para hacer eso"
  /// ```
  String get permissionDenied => """No tienes permiso para hacer eso""";

  /// ```dart
  /// "Sesión caducada"
  /// ```
  String get sessionExpiredTitle => """Sesión caducada""";

  /// ```dart
  /// "El servidor ya no acepta tu inicio de sesión. Tus datos siguen aquí, y cualquier cambio esperará hasta que vuelvas a iniciar sesión."
  /// ```
  String get sessionExpiredBody =>
      """El servidor ya no acepta tu inicio de sesión. Tus datos siguen aquí, y cualquier cambio esperará hasta que vuelvas a iniciar sesión.""";

  /// ```dart
  /// "Iniciar sesión de nuevo"
  /// ```
  String get signInAgain => """Iniciar sesión de nuevo""";

  /// ```dart
  /// "La dirección del servidor ha cambiado"
  /// ```
  String get serverMovedTitle => """La dirección del servidor ha cambiado""";

  /// ```dart
  /// "Tu servidor ahora responde en ${address}. Tus cambios esperan aquí hasta que la app use la nueva dirección."
  /// ```
  String serverMovedBody(String address) =>
      """Tu servidor ahora responde en ${address}. Tus cambios esperan aquí hasta que la app use la nueva dirección.""";

  /// ```dart
  /// "Tu servidor envía los cambios a otra dirección, así que no se pueden guardar. Esperan aquí hasta que vuelvas a iniciar sesión con la dirección actual del servidor."
  /// ```
  String get serverMovedUnknownBody =>
      """Tu servidor envía los cambios a otra dirección, así que no se pueden guardar. Esperan aquí hasta que vuelvas a iniciar sesión con la dirección actual del servidor.""";

  /// ```dart
  /// "Usar la nueva dirección"
  /// ```
  String get useNewAddress => """Usar la nueva dirección""";

  /// ```dart
  /// "Deshacer"
  /// ```
  String get undo => """Deshacer""";

  /// ```dart
  /// "Escribe para filtrar..."
  /// ```
  String get searchHint => """Escribe para filtrar...""";

  /// ```dart
  /// "Borrar búsqueda"
  /// ```
  String get clearSearch => """Borrar búsqueda""";
}

class LoginMessagesEs extends LoginMessages {
  final MessagesEs _parent;
  const LoginMessagesEs(this._parent) : super(_parent);

  /// ```dart
  /// "Conéctate a tu instancia de Nextcloud"
  /// ```
  String get connectToNextcloud => """Conéctate a tu instancia de Nextcloud""";

  /// ```dart
  /// "URL del servidor"
  /// ```
  String get serverUrl => """URL del servidor""";

  /// ```dart
  /// "cloud.example.com"
  /// ```
  String get serverUrlHint => """cloud.example.com""";

  /// ```dart
  /// "Conectar"
  /// ```
  String get connect => """Conectar""";

  /// ```dart
  /// """
  /// Esperando autenticación...
  /// Por favor, completa el inicio de sesión en tu navegador.
  /// """
  /// ```
  String get waitingForAuth => """Esperando autenticación...
Por favor, completa el inicio de sesión en tu navegador.""";

  /// ```dart
  /// "No se pudo conectar al servidor. Por favor, verifica la URL."
  /// ```
  String get couldNotConnect =>
      """No se pudo conectar al servidor. Por favor, verifica la URL.""";

  /// ```dart
  /// "Inicio de sesión fallido. Por favor, inténtalo de nuevo."
  /// ```
  String get loginFailed =>
      """Inicio de sesión fallido. Por favor, inténtalo de nuevo.""";

  /// ```dart
  /// "Ver detalles"
  /// ```
  String get seeDetails => """Ver detalles""";

  /// ```dart
  /// "Detalles del error"
  /// ```
  String get errorDetailsTitle => """Detalles del error""";

  /// ```dart
  /// "Certificado no confiable"
  /// ```
  String get untrustedCertTitle => """Certificado no confiable""";

  /// ```dart
  /// "${host} está usando un certificado que tu dispositivo no reconoce — normalmente porque es autofirmado. Comprueba que la huella digital coincida con la que te dio el administrador del servidor antes de confiar en él."
  /// ```
  String untrustedCertBody(String host) =>
      """${host} está usando un certificado que tu dispositivo no reconoce — normalmente porque es autofirmado. Comprueba que la huella digital coincida con la que te dio el administrador del servidor antes de confiar en él.""";

  /// ```dart
  /// "Confía en este certificado solo si reconoces la huella digital. Confiar en un certificado inesperado puede permitir que un atacante lea tu tráfico."
  /// ```
  String get untrustedCertWarning =>
      """Confía en este certificado solo si reconoces la huella digital. Confiar en un certificado inesperado puede permitir que un atacante lea tu tráfico.""";

  /// ```dart
  /// "Confiar en el certificado"
  /// ```
  String get trustCertificate => """Confiar en el certificado""";

  /// ```dart
  /// "Huella SHA-256"
  /// ```
  String get certFingerprint => """Huella SHA-256""";

  /// ```dart
  /// "Sujeto"
  /// ```
  String get certSubject => """Sujeto""";

  /// ```dart
  /// "Emisor"
  /// ```
  String get certIssuer => """Emisor""";

  /// ```dart
  /// "Válido"
  /// ```
  String get certValidity => """Válido""";

  /// ```dart
  /// "Iniciar sesión con una contraseña de aplicación"
  /// ```
  String get useAppPassword =>
      """Iniciar sesión con una contraseña de aplicación""";

  /// ```dart
  /// "Iniciar sesión con el navegador"
  /// ```
  String get useBrowserLogin => """Iniciar sesión con el navegador""";

  /// ```dart
  /// "Nombre de usuario"
  /// ```
  String get username => """Nombre de usuario""";

  /// ```dart
  /// "Contraseña de aplicación"
  /// ```
  String get appPassword => """Contraseña de aplicación""";

  /// ```dart
  /// "Crea una contraseña de aplicación en Nextcloud en Ajustes → Seguridad → Dispositivos y sesiones. Úsala si el inicio de sesión del navegador no se abre o tu servidor usa un certificado autofirmado."
  /// ```
  String get appPasswordHelp =>
      """Crea una contraseña de aplicación en Nextcloud en Ajustes → Seguridad → Dispositivos y sesiones. Úsala si el inicio de sesión del navegador no se abre o tu servidor usa un certificado autofirmado.""";

  /// ```dart
  /// "Introduce tu nombre de usuario y tu contraseña de aplicación."
  /// ```
  String get appPasswordMissing =>
      """Introduce tu nombre de usuario y tu contraseña de aplicación.""";

  /// ```dart
  /// "Iniciar sesión"
  /// ```
  String get signIn => """Iniciar sesión""";

  /// ```dart
  /// "No se pudo conectar con el servidor. Comprueba la dirección y tu conexión de red o VPN."
  /// ```
  String get couldNotReachServer =>
      """No se pudo conectar con el servidor. Comprueba la dirección y tu conexión de red o VPN.""";

  /// ```dart
  /// "El servidor tardó demasiado en responder. Comprueba tu conexión de red o VPN e inténtalo de nuevo."
  /// ```
  String get connectionTimeout =>
      """El servidor tardó demasiado en responder. Comprueba tu conexión de red o VPN e inténtalo de nuevo.""";

  /// ```dart
  /// "Has iniciado sesión, pero este dispositivo no pudo guardarla. Borra el almacenamiento de Jukebox en los ajustes del dispositivo y vuelve a iniciar sesión."
  /// ```
  String get couldNotSaveSignIn =>
      """Has iniciado sesión, pero este dispositivo no pudo guardarla. Borra el almacenamiento de Jukebox en los ajustes del dispositivo y vuelve a iniciar sesión.""";

  /// ```dart
  /// "No se pudo leer el certificado del servidor para verificarlo. La conexión puede ser inestable o el servidor no estar disponible."
  /// ```
  String get certProbeFailed =>
      """No se pudo leer el certificado del servidor para verificarlo. La conexión puede ser inestable o el servidor no estar disponible.""";
}

class HomeMessagesEs extends HomeMessages {
  final MessagesEs _parent;
  const HomeMessagesEs(this._parent) : super(_parent);

  /// ```dart
  /// "Jukebox no está instalado"
  /// ```
  String get serverAppMissingTitle => """Jukebox no está instalado""";

  /// ```dart
  /// "Esta app es un cliente para la app Jukebox en Nextcloud. Parece que Jukebox aún no está instalado en tu servidor. Pide a tu administrador que lo instale desde la tienda de apps de Nextcloud, o instálalo tú mismo si tienes acceso de administrador."
  /// ```
  String get serverAppMissingBody =>
      """Esta app es un cliente para la app Jukebox en Nextcloud. Parece que Jukebox aún no está instalado en tu servidor. Pide a tu administrador que lo instale desde la tienda de apps de Nextcloud, o instálalo tú mismo si tienes acceso de administrador.""";

  /// ```dart
  /// "Abrir apps de Nextcloud"
  /// ```
  String get openAppStore => """Abrir apps de Nextcloud""";

  /// ```dart
  /// "Más información"
  /// ```
  String get learnMore => """Más información""";

  /// ```dart
  /// "Jukebox necesita una actualización"
  /// ```
  String get serverAppOutdatedTitle => """Jukebox necesita una actualización""";

  /// ```dart
  /// "Esta app necesita Jukebox ${version} o posterior en tu Nextcloud. Pide a tu administrador que lo actualice desde la tienda de apps de Nextcloud, o actualízalo tú mismo si tienes acceso de administrador."
  /// ```
  String serverAppOutdatedBody(String version) =>
      """Esta app necesita Jukebox ${version} o posterior en tu Nextcloud. Pide a tu administrador que lo actualice desde la tienda de apps de Nextcloud, o actualízalo tú mismo si tienes acceso de administrador.""";
}

class NavMessagesEs extends NavMessages {
  final MessagesEs _parent;
  const NavMessagesEs(this._parent) : super(_parent);

  /// ```dart
  /// "Pódcasts"
  /// ```
  String get podcasts => """Pódcasts""";

  /// ```dart
  /// "Audiolibros"
  /// ```
  String get audiobooks => """Audiolibros""";

  /// ```dart
  /// "Música"
  /// ```
  String get music => """Música""";

  /// ```dart
  /// "Vídeos"
  /// ```
  String get videos => """Vídeos""";

  /// ```dart
  /// "Radio"
  /// ```
  String get radio => """Radio""";

  /// ```dart
  /// "Listas"
  /// ```
  String get playlists => """Listas""";
}

class PodcastsMessagesEs extends PodcastsMessages {
  final MessagesEs _parent;
  const PodcastsMessagesEs(this._parent) : super(_parent);

  /// ```dart
  /// "Seguir escuchando"
  /// ```
  String get continueListening => """Seguir escuchando""";

  /// ```dart
  /// "Suscripciones"
  /// ```
  String get subscriptions => """Suscripciones""";

  /// ```dart
  /// "Aún no hay pódcasts"
  /// ```
  String get emptyTitle => """Aún no hay pódcasts""";

  /// ```dart
  /// "Los pódcasts a los que te suscribas en Jukebox en Nextcloud aparecen aquí."
  /// ```
  String get emptyBody =>
      """Los pódcasts a los que te suscribas en Jukebox en Nextcloud aparecen aquí.""";

  /// ```dart
  /// "No se pudieron cargar tus pódcasts"
  /// ```
  String get loadFailed => """No se pudieron cargar tus pódcasts""";

  /// ```dart
  /// "No se pudieron cargar los episodios"
  /// ```
  String get episodesLoadFailed => """No se pudieron cargar los episodios""";

  /// ```dart
  /// "Ver como cuadrícula"
  /// ```
  String get showAsGrid => """Ver como cuadrícula""";

  /// ```dart
  /// "Ver como lista"
  /// ```
  String get showAsList => """Ver como lista""";

  /// ```dart
  /// "Favorito"
  /// ```
  String get favorite => """Favorito""";

  /// ```dart
  /// "Escuchado"
  /// ```
  String get played => """Escuchado""";

  /// ```dart
  /// "Guardado en el servidor"
  /// ```
  String get downloaded => """Guardado en el servidor""";

  /// ```dart
  /// "Quedan ${time}"
  /// ```
  String timeLeft(String time) => """Quedan ${time}""";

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
  /// "Menos de un minuto"
  /// ```
  String get durationUnderMinute => """Menos de un minuto""";

  /// ```dart
  /// "Más recientes primero"
  /// ```
  String get newestFirst => """Más recientes primero""";

  /// ```dart
  /// "Más antiguos primero"
  /// ```
  String get oldestFirst => """Más antiguos primero""";

  /// ```dart
  /// "Ocultar episodios escuchados"
  /// ```
  String get hidePlayed => """Ocultar episodios escuchados""";

  /// ```dart
  /// "${_plural(count, one: '1 episodio', many: '${count} episodios')}"
  /// ```
  String episodeCount(int count) =>
      """${_plural(count, one: '1 episodio', many: '${count} episodios')}""";

  /// ```dart
  /// "Aún no hay episodios"
  /// ```
  String get noEpisodes => """Aún no hay episodios""";

  /// ```dart
  /// "Has escuchado todos los episodios"
  /// ```
  String get allEpisodesPlayed => """Has escuchado todos los episodios""";

  /// ```dart
  /// "Ver más"
  /// ```
  String get showMore => """Ver más""";

  /// ```dart
  /// "Ver menos"
  /// ```
  String get showLess => """Ver menos""";

  /// ```dart
  /// "Notas del episodio"
  /// ```
  String get showNotes => """Notas del episodio""";

  /// ```dart
  /// "Este episodio no tiene notas."
  /// ```
  String get noShowNotes => """Este episodio no tiene notas.""";

  /// ```dart
  /// "No se pudieron cargar las notas"
  /// ```
  String get notesLoadFailed => """No se pudieron cargar las notas""";

  /// ```dart
  /// "No se pudo guardar el ajuste"
  /// ```
  String get settingFailed => """No se pudo guardar el ajuste""";

  /// ```dart
  /// "Episodio sin título"
  /// ```
  String get untitledEpisode => """Episodio sin título""";

  /// ```dart
  /// "Marcar como escuchado"
  /// ```
  String get markPlayed => """Marcar como escuchado""";

  /// ```dart
  /// "Marcar como escuchado hasta aquí"
  /// ```
  String get markPlayedUpToHere => """Marcar como escuchado hasta aquí""";

  /// ```dart
  /// "Marcar como no escuchado"
  /// ```
  String get markUnplayed => """Marcar como no escuchado""";
}

class AudiobooksMessagesEs extends AudiobooksMessages {
  final MessagesEs _parent;
  const AudiobooksMessagesEs(this._parent) : super(_parent);

  /// ```dart
  /// "Seguir escuchando"
  /// ```
  String get continueListening => """Seguir escuchando""";

  /// ```dart
  /// "Biblioteca"
  /// ```
  String get library => """Biblioteca""";

  /// ```dart
  /// "Aún no hay audiolibros"
  /// ```
  String get emptyTitle => """Aún no hay audiolibros""";

  /// ```dart
  /// "Los audiolibros de las carpetas que Jukebox analiza en Nextcloud aparecen aquí."
  /// ```
  String get emptyBody =>
      """Los audiolibros de las carpetas que Jukebox analiza en Nextcloud aparecen aquí.""";

  /// ```dart
  /// "No se pudieron cargar tus audiolibros"
  /// ```
  String get loadFailed => """No se pudieron cargar tus audiolibros""";

  /// ```dart
  /// "No se pudo cargar este audiolibro"
  /// ```
  String get bookLoadFailed => """No se pudo cargar este audiolibro""";

  /// ```dart
  /// "Escuchados recientemente"
  /// ```
  String get sortRecentlyListened => """Escuchados recientemente""";

  /// ```dart
  /// "Título"
  /// ```
  String get sortTitle => """Título""";

  /// ```dart
  /// "Autor"
  /// ```
  String get sortAuthor => """Autor""";

  /// ```dart
  /// "Añadidos recientemente"
  /// ```
  String get sortRecentlyAdded => """Añadidos recientemente""";

  /// ```dart
  /// "Series"
  /// ```
  String get bySeries => """Series""";

  /// ```dart
  /// "Autor"
  /// ```
  String get author => """Autor""";

  /// ```dart
  /// "Todos los autores"
  /// ```
  String get allAuthors => """Todos los autores""";

  /// ```dart
  /// "Sin serie"
  /// ```
  String get noSeries => """Sin serie""";

  /// ```dart
  /// "${series} n.º ${index}"
  /// ```
  String seriesNumber(String series, String index) =>
      """${series} n.º ${index}""";

  /// ```dart
  /// "Narrado por ${narrator}"
  /// ```
  String narratedBy(String narrator) => """Narrado por ${narrator}""";

  /// ```dart
  /// "Reproducir"
  /// ```
  String get play => """Reproducir""";

  /// ```dart
  /// "Continuar"
  /// ```
  String get continueBook => """Continuar""";

  /// ```dart
  /// "Volver a escuchar"
  /// ```
  String get listenAgain => """Volver a escuchar""";

  /// ```dart
  /// "Terminado"
  /// ```
  String get finished => """Terminado""";

  /// ```dart
  /// "${chapter}, en ${time}"
  /// ```
  String atChapter(String chapter, String time) => """${chapter}, en ${time}""";

  /// ```dart
  /// "${_plural(count, one: '1 capítulo', many: '${count} capítulos')}"
  /// ```
  String chapterCount(int count) =>
      """${_plural(count, one: '1 capítulo', many: '${count} capítulos')}""";

  /// ```dart
  /// "Capítulo ${number}"
  /// ```
  String chapterNumber(int number) => """Capítulo ${number}""";

  /// ```dart
  /// "Escuchado"
  /// ```
  String get listened => """Escuchado""";

  /// ```dart
  /// "Vas por aquí"
  /// ```
  String get currentChapter => """Vas por aquí""";

  /// ```dart
  /// "Marcadores"
  /// ```
  String get bookmarks => """Marcadores""";

  /// ```dart
  /// "No hay marcadores en este libro."
  /// ```
  String get noBookmarks => """No hay marcadores en este libro.""";

  /// ```dart
  /// "Capítulos"
  /// ```
  String get chapters => """Capítulos""";

  /// ```dart
  /// "Quedan ${time} del libro"
  /// ```
  String leftInBook(String time) => """Quedan ${time} del libro""";

  /// ```dart
  /// "Mostrar el tiempo de todo el libro"
  /// ```
  String get showBookTime => """Mostrar el tiempo de todo el libro""";

  /// ```dart
  /// "Mostrar el tiempo de este capítulo"
  /// ```
  String get showChapterTime => """Mostrar el tiempo de este capítulo""";

  /// ```dart
  /// "Marcar este punto"
  /// ```
  String get addBookmark => """Marcar este punto""";

  /// ```dart
  /// "Nota"
  /// ```
  String get bookmarkNote => """Nota""";

  /// ```dart
  /// "Opcional"
  /// ```
  String get bookmarkNoteHint => """Opcional""";

  /// ```dart
  /// "Añadir marcador"
  /// ```
  String get saveBookmark => """Añadir marcador""";

  /// ```dart
  /// "Marcador añadido"
  /// ```
  String get bookmarkAdded => """Marcador añadido""";

  /// ```dart
  /// "Editar nota"
  /// ```
  String get editNote => """Editar nota""";

  /// ```dart
  /// "Guardar"
  /// ```
  String get saveNote => """Guardar""";

  /// ```dart
  /// "Eliminar marcador"
  /// ```
  String get deleteBookmark => """Eliminar marcador""";

  /// ```dart
  /// "Marcador eliminado"
  /// ```
  String get bookmarkDeleted => """Marcador eliminado""";

  /// ```dart
  /// "Marcar como escuchado"
  /// ```
  String get markListened => """Marcar como escuchado""";

  /// ```dart
  /// "Marcar como no escuchado"
  /// ```
  String get markNotListened => """Marcar como no escuchado""";

  /// ```dart
  /// "Marcar como escuchado hasta aquí"
  /// ```
  String get markListenedUpToHere => """Marcar como escuchado hasta aquí""";
}

class MusicMessagesEs extends MusicMessages {
  final MessagesEs _parent;
  const MusicMessagesEs(this._parent) : super(_parent);

  /// ```dart
  /// "Álbumes"
  /// ```
  String get albums => """Álbumes""";

  /// ```dart
  /// "Artistas"
  /// ```
  String get artists => """Artistas""";

  /// ```dart
  /// "Canciones"
  /// ```
  String get tracks => """Canciones""";

  /// ```dart
  /// "Géneros"
  /// ```
  String get genres => """Géneros""";

  /// ```dart
  /// "Aún no hay música"
  /// ```
  String get emptyTitle => """Aún no hay música""";

  /// ```dart
  /// "La música de las carpetas que Jukebox analiza en Nextcloud aparece aquí."
  /// ```
  String get emptyBody =>
      """La música de las carpetas que Jukebox analiza en Nextcloud aparece aquí.""";

  /// ```dart
  /// "No se pudo cargar tu música"
  /// ```
  String get loadFailed => """No se pudo cargar tu música""";

  /// ```dart
  /// "No se pudo cargar este álbum"
  /// ```
  String get albumLoadFailed => """No se pudo cargar este álbum""";

  /// ```dart
  /// "No se pudo cargar este artista"
  /// ```
  String get artistLoadFailed => """No se pudo cargar este artista""";

  /// ```dart
  /// "No se pudo cargar este género"
  /// ```
  String get genreLoadFailed => """No se pudo cargar este género""";

  /// ```dart
  /// "Título"
  /// ```
  String get sortTitle => """Título""";

  /// ```dart
  /// "Artista"
  /// ```
  String get sortArtist => """Artista""";

  /// ```dart
  /// "Álbum"
  /// ```
  String get sortAlbum => """Álbum""";

  /// ```dart
  /// "Año"
  /// ```
  String get sortYear => """Año""";

  /// ```dart
  /// "Añadidos recientemente"
  /// ```
  String get sortRecentlyAdded => """Añadidos recientemente""";

  /// ```dart
  /// "Ver como cuadrícula"
  /// ```
  String get showAsGrid => """Ver como cuadrícula""";

  /// ```dart
  /// "Ver como lista"
  /// ```
  String get showAsList => """Ver como lista""";

  /// ```dart
  /// "Álbum desconocido"
  /// ```
  String get unknownAlbum => """Álbum desconocido""";

  /// ```dart
  /// "Artista desconocido"
  /// ```
  String get unknownArtist => """Artista desconocido""";

  /// ```dart
  /// "Sin título"
  /// ```
  String get untitledTrack => """Sin título""";

  /// ```dart
  /// "Disco ${number}"
  /// ```
  String disc(int number) => """Disco ${number}""";

  /// ```dart
  /// "${_plural(count, one: '1 canción', many: '${count} canciones')}"
  /// ```
  String trackCount(int count) =>
      """${_plural(count, one: '1 canción', many: '${count} canciones')}""";
}

class RadioMessagesEs extends RadioMessages {
  final MessagesEs _parent;
  const RadioMessagesEs(this._parent) : super(_parent);

  /// ```dart
  /// "Favoritas"
  /// ```
  String get favorites => """Favoritas""";

  /// ```dart
  /// "Tus emisoras"
  /// ```
  String get stations => """Tus emisoras""";

  /// ```dart
  /// "Aún no hay emisoras"
  /// ```
  String get emptyTitle => """Aún no hay emisoras""";

  /// ```dart
  /// "Encuentra emisoras de radio de todo el mundo y guarda aquí las que te gusten."
  /// ```
  String get emptyBody =>
      """Encuentra emisoras de radio de todo el mundo y guarda aquí las que te gusten.""";

  /// ```dart
  /// "No se pudieron cargar tus emisoras de radio"
  /// ```
  String get loadFailed => """No se pudieron cargar tus emisoras de radio""";

  /// ```dart
  /// "Buscar emisoras"
  /// ```
  String get search => """Buscar emisoras""";

  /// ```dart
  /// "No se pudieron buscar emisoras"
  /// ```
  String get searchFailed => """No se pudieron buscar emisoras""";

  /// ```dart
  /// "Ninguna emisora coincide"
  /// ```
  String get noResults => """Ninguna emisora coincide""";

  /// ```dart
  /// "Guardada"
  /// ```
  String get saved => """Guardada""";

  /// ```dart
  /// "Guardar"
  /// ```
  String get save => """Guardar""";

  /// ```dart
  /// "Guardar emisora"
  /// ```
  String get saveStation => """Guardar emisora""";

  /// ```dart
  /// "Sonando ahora"
  /// ```
  String get nowPlaying => """Sonando ahora""";

  /// ```dart
  /// "Géneros"
  /// ```
  String get genres => """Géneros""";

  /// ```dart
  /// "Populares cerca de ti"
  /// ```
  String get popularNearby => """Populares cerca de ti""";

  /// ```dart
  /// "Emisoras populares"
  /// ```
  String get popularWorldwide => """Emisoras populares""";

  /// ```dart
  /// "No se pudieron cargar las emisoras populares"
  /// ```
  String get popularFailed =>
      """No se pudieron cargar las emisoras populares""";

  /// ```dart
  /// "Emisoras"
  /// ```
  String get results => """Emisoras""";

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
  /// "Clásica"
  /// ```
  String get genreClassical => """Clásica""";

  /// ```dart
  /// "Noticias"
  /// ```
  String get genreNews => """Noticias""";

  /// ```dart
  /// "Tertulia"
  /// ```
  String get genreTalk => """Tertulia""";

  /// ```dart
  /// "Electrónica"
  /// ```
  String get genreElectronic => """Electrónica""";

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
  /// "${name} añadida"
  /// ```
  String added(String name) => """${name} añadida""";

  /// ```dart
  /// "No se pudo añadir ${name}"
  /// ```
  String addFailed(String name) => """No se pudo añadir ${name}""";

  /// ```dart
  /// "Quitar emisora"
  /// ```
  String get remove => """Quitar emisora""";

  /// ```dart
  /// "${name} quitada"
  /// ```
  String removed(String name) => """${name} quitada""";

  /// ```dart
  /// "No se pudo quitar ${name}"
  /// ```
  String removeFailed(String name) => """No se pudo quitar ${name}""";

  /// ```dart
  /// "Añadir a favoritas"
  /// ```
  String get favorite => """Añadir a favoritas""";

  /// ```dart
  /// "Quitar de favoritas"
  /// ```
  String get unfavorite => """Quitar de favoritas""";

  /// ```dart
  /// "No se pudieron actualizar tus favoritas"
  /// ```
  String get favoriteFailed => """No se pudieron actualizar tus favoritas""";

  /// ```dart
  /// "Emisora sin nombre"
  /// ```
  String get untitled => """Emisora sin nombre""";

  /// ```dart
  /// "Ver como cuadrícula"
  /// ```
  String get showAsGrid => """Ver como cuadrícula""";

  /// ```dart
  /// "Ver como lista"
  /// ```
  String get showAsList => """Ver como lista""";
}

class VideosMessagesEs extends VideosMessages {
  final MessagesEs _parent;
  const VideosMessagesEs(this._parent) : super(_parent);

  /// ```dart
  /// "Seguir viendo"
  /// ```
  String get continueWatching => """Seguir viendo""";

  /// ```dart
  /// "Series"
  /// ```
  String get shows => """Series""";

  /// ```dart
  /// "Otros vídeos"
  /// ```
  String get otherVideos => """Otros vídeos""";

  /// ```dart
  /// "Aún no hay vídeos"
  /// ```
  String get emptyTitle => """Aún no hay vídeos""";

  /// ```dart
  /// "Los vídeos de tus archivos de Nextcloud aparecen aquí en cuanto Jukebox los encuentra."
  /// ```
  String get emptyBody =>
      """Los vídeos de tus archivos de Nextcloud aparecen aquí en cuanto Jukebox los encuentra.""";

  /// ```dart
  /// "No se pudieron cargar tus vídeos"
  /// ```
  String get loadFailed => """No se pudieron cargar tus vídeos""";

  /// ```dart
  /// "No se pudo cargar esta serie"
  /// ```
  String get seriesLoadFailed => """No se pudo cargar esta serie""";

  /// ```dart
  /// "No se pudo reproducir este vídeo"
  /// ```
  String get playFailed => """No se pudo reproducir este vídeo""";

  /// ```dart
  /// "${_plural(count, one: '1 temporada', many: '${count} temporadas')}"
  /// ```
  String seasonCount(int count) =>
      """${_plural(count, one: '1 temporada', many: '${count} temporadas')}""";

  /// ```dart
  /// "${_plural(count, one: '1 episodio', many: '${count} episodios')}"
  /// ```
  String episodeCount(int count) =>
      """${_plural(count, one: '1 episodio', many: '${count} episodios')}""";

  /// ```dart
  /// "Temporada ${number}"
  /// ```
  String season(int number) => """Temporada ${number}""";

  /// ```dart
  /// "Especiales"
  /// ```
  String get specials => """Especiales""";

  /// ```dart
  /// "Reproducir temporada"
  /// ```
  String get playSeason => """Reproducir temporada""";

  /// ```dart
  /// "Reproducir todo"
  /// ```
  String get playAll => """Reproducir todo""";

  /// ```dart
  /// "Episodio ${number} · ${title}"
  /// ```
  String episodeTitle(int number, String title) =>
      """Episodio ${number} · ${title}""";

  /// ```dart
  /// "Episodio ${number}"
  /// ```
  String episodeNumber(int number) => """Episodio ${number}""";

  /// ```dart
  /// "T${season} E${episode}"
  /// ```
  String seasonEpisode(int season, int episode) => """T${season} E${episode}""";

  /// ```dart
  /// "E${episode}"
  /// ```
  String episodeShort(int episode) => """E${episode}""";

  /// ```dart
  /// "T${season}"
  /// ```
  String seasonShort(int season) => """T${season}""";

  /// ```dart
  /// "Visto"
  /// ```
  String get watched => """Visto""";

  /// ```dart
  /// "Pantalla completa"
  /// ```
  String get fullscreen => """Pantalla completa""";

  /// ```dart
  /// "Salir de pantalla completa"
  /// ```
  String get exitFullscreen => """Salir de pantalla completa""";

  /// ```dart
  /// "Subtítulos"
  /// ```
  String get subtitles => """Subtítulos""";

  /// ```dart
  /// "Desactivados"
  /// ```
  String get subtitlesOff => """Desactivados""";

  /// ```dart
  /// "Vídeos"
  /// ```
  String get tabVideos => """Vídeos""";

  /// ```dart
  /// "YouTube"
  /// ```
  String get tabYouTube => """YouTube""";
}

class YoutubeMessagesEs extends YoutubeMessages {
  final MessagesEs _parent;
  const YoutubeMessagesEs(this._parent) : super(_parent);

  /// ```dart
  /// "Todos los vídeos"
  /// ```
  String get allVideos => """Todos los vídeos""";

  /// ```dart
  /// "Aún no hay vídeos de YouTube"
  /// ```
  String get emptyTitle => """Aún no hay vídeos de YouTube""";

  /// ```dart
  /// "Pega un enlace a un vídeo de YouTube para añadirlo, o a un canal para seguirlo y recibir sus vídeos nuevos. Se reproducen aquí, en el propio reproductor de YouTube."
  /// ```
  String get emptyBody =>
      """Pega un enlace a un vídeo de YouTube para añadirlo, o a un canal para seguirlo y recibir sus vídeos nuevos. Se reproducen aquí, en el propio reproductor de YouTube.""";

  /// ```dart
  /// "No se pudieron cargar tus vídeos de YouTube"
  /// ```
  String get loadFailed => """No se pudieron cargar tus vídeos de YouTube""";

  /// ```dart
  /// "Nuevo"
  /// ```
  String get newBadge => """Nuevo""";

  /// ```dart
  /// "Canales"
  /// ```
  String get channels => """Canales""";

  /// ```dart
  /// "Aún no hay canales"
  /// ```
  String get noChannelsTitle => """Aún no hay canales""";

  /// ```dart
  /// "Añade el enlace de un canal para seguirlo y recibir sus vídeos nuevos."
  /// ```
  String get noChannelsBody =>
      """Añade el enlace de un canal para seguirlo y recibir sus vídeos nuevos.""";

  /// ```dart
  /// "Añadir un vídeo o canal"
  /// ```
  String get add => """Añadir un vídeo o canal""";

  /// ```dart
  /// "Enlace a un vídeo o canal de YouTube"
  /// ```
  String get linkLabel => """Enlace a un vídeo o canal de YouTube""";

  /// ```dart
  /// "https://www.youtube.com/…"
  /// ```
  String get linkHint => """https://www.youtube.com/…""";

  /// ```dart
  /// "Añadir vídeo"
  /// ```
  String get addVideo => """Añadir vídeo""";

  /// ```dart
  /// "Seguir canal"
  /// ```
  String get followChannel => """Seguir canal""";

  /// ```dart
  /// "Se añadió «${title}»"
  /// ```
  String added(String title) => """Se añadió «${title}»""";

  /// ```dart
  /// "Siguiendo a ${channel}"
  /// ```
  String followingChannel(String channel) => """Siguiendo a ${channel}""";

  /// ```dart
  /// "No se pudo añadir el vídeo"
  /// ```
  String get addFailed => """No se pudo añadir el vídeo""";

  /// ```dart
  /// "No se pudo seguir el canal"
  /// ```
  String get followFailed => """No se pudo seguir el canal""";

  /// ```dart
  /// "Eso no es un enlace a un vídeo o canal de YouTube"
  /// ```
  String get notYouTube =>
      """Eso no es un enlace a un vídeo o canal de YouTube""";

  /// ```dart
  /// "Buscar vídeos nuevos en los canales"
  /// ```
  String get checkChannels => """Buscar vídeos nuevos en los canales""";

  /// ```dart
  /// "${_plural(count, one: '1 vídeo nuevo', many: '${count} vídeos nuevos')}"
  /// ```
  String newVideos(int count) =>
      """${_plural(count, one: '1 vídeo nuevo', many: '${count} vídeos nuevos')}""";

  /// ```dart
  /// "No hay vídeos nuevos"
  /// ```
  String get noNewVideos => """No hay vídeos nuevos""";

  /// ```dart
  /// "No se pudieron revisar los canales"
  /// ```
  String get checkFailed => """No se pudieron revisar los canales""";

  /// ```dart
  /// "Avisar de vídeos nuevos"
  /// ```
  String get notify => """Avisar de vídeos nuevos""";

  /// ```dart
  /// "No se pudieron cambiar los avisos de este canal"
  /// ```
  String get notifyFailed =>
      """No se pudieron cambiar los avisos de este canal""";

  /// ```dart
  /// "Dejar de seguir"
  /// ```
  String get unfollow => """Dejar de seguir""";

  /// ```dart
  /// "¿Dejar de seguir a ${channel}?"
  /// ```
  String unfollowTitle(String channel) => """¿Dejar de seguir a ${channel}?""";

  /// ```dart
  /// "Sus vídeos también se van, salvo los que están en una lista."
  /// ```
  String get unfollowBody =>
      """Sus vídeos también se van, salvo los que están en una lista.""";

  /// ```dart
  /// "No se pudo dejar de seguir el canal"
  /// ```
  String get unfollowFailed => """No se pudo dejar de seguir el canal""";

  /// ```dart
  /// "Abrir en YouTube"
  /// ```
  String get openOnYouTube => """Abrir en YouTube""";

  /// ```dart
  /// "Quitar"
  /// ```
  String get remove => """Quitar""";

  /// ```dart
  /// "No se pudo quitar el vídeo"
  /// ```
  String get removeFailed => """No se pudo quitar el vídeo""";

  /// ```dart
  /// "No se pudo leer este canal: ${error}"
  /// ```
  String channelProblem(String error) =>
      """No se pudo leer este canal: ${error}""";

  /// ```dart
  /// "Los vídeos de YouTube no se pueden descargar"
  /// ```
  String get notDownloadable =>
      """Los vídeos de YouTube no se pueden descargar""";

  /// ```dart
  /// "En este ordenador, los vídeos de YouTube se abren en tu navegador"
  /// ```
  String get opensInBrowser =>
      """En este ordenador, los vídeos de YouTube se abren en tu navegador""";

  /// ```dart
  /// "YouTube en Jukebox"
  /// ```
  String get about => """YouTube en Jukebox""";

  /// ```dart
  /// "Los vídeos se reproducen en el propio reproductor de YouTube, con sus controles. Se pausan al salir de la app y no se pueden descargar ni enviar a otro dispositivo."
  /// ```
  String get aboutPlayer =>
      """Los vídeos se reproducen en el propio reproductor de YouTube, con sus controles. Se pausan al salir de la app y no se pueden descargar ni enviar a otro dispositivo.""";

  /// ```dart
  /// "Al salir de la app, el vídeo sigue en imagen en imagen."
  /// ```
  String get aboutPip =>
      """Al salir de la app, el vídeo sigue en imagen en imagen.""";

  /// ```dart
  /// "En iPhone y iPad, los vídeos de YouTube no tienen imagen en imagen."
  /// ```
  String get aboutNoPip =>
      """En iPhone y iPad, los vídeos de YouTube no tienen imagen en imagen.""";

  /// ```dart
  /// "En este ordenador, los vídeos de YouTube se abren en tu navegador."
  /// ```
  String get aboutBrowser =>
      """En este ordenador, los vídeos de YouTube se abren en tu navegador.""";

  /// ```dart
  /// "Este no es un vídeo de YouTube válido"
  /// ```
  String get errorInvalid => """Este no es un vídeo de YouTube válido""";

  /// ```dart
  /// "El reproductor de YouTube no puede reproducir este vídeo aquí"
  /// ```
  String get errorPlayer =>
      """El reproductor de YouTube no puede reproducir este vídeo aquí""";

  /// ```dart
  /// "Este vídeo es privado o ya no está en YouTube"
  /// ```
  String get errorGone => """Este vídeo es privado o ya no está en YouTube""";

  /// ```dart
  /// "Este vídeo no se puede reproducir fuera de YouTube"
  /// ```
  String get errorEmbedding =>
      """Este vídeo no se puede reproducir fuera de YouTube""";

  /// ```dart
  /// "YouTube no pudo reproducir este vídeo"
  /// ```
  String get errorOther => """YouTube no pudo reproducir este vídeo""";

  /// ```dart
  /// "Cerrar el vídeo"
  /// ```
  String get closePlayer => """Cerrar el vídeo""";
}

class PlaylistsMessagesEs extends PlaylistsMessages {
  final MessagesEs _parent;
  const PlaylistsMessagesEs(this._parent) : super(_parent);

  /// ```dart
  /// "Tus listas"
  /// ```
  String get yours => """Tus listas""";

  /// ```dart
  /// "Compartidas contigo"
  /// ```
  String get sharedWithYou => """Compartidas contigo""";

  /// ```dart
  /// "Aún no hay listas"
  /// ```
  String get emptyTitle => """Aún no hay listas""";

  /// ```dart
  /// "Crea una aquí o usa «Añadir a una lista…» en una canción, un álbum, un episodio o un capítulo de audiolibro."
  /// ```
  String get emptyBody =>
      """Crea una aquí o usa «Añadir a una lista…» en una canción, un álbum, un episodio o un capítulo de audiolibro.""";

  /// ```dart
  /// "No se pudieron cargar tus listas"
  /// ```
  String get loadFailed => """No se pudieron cargar tus listas""";

  /// ```dart
  /// "No se pudo cargar esta lista"
  /// ```
  String get playlistLoadFailed => """No se pudo cargar esta lista""";

  /// ```dart
  /// "Nueva lista"
  /// ```
  String get newPlaylist => """Nueva lista""";

  /// ```dart
  /// "Nombre"
  /// ```
  String get name => """Nombre""";

  /// ```dart
  /// "Crear"
  /// ```
  String get create => """Crear""";

  /// ```dart
  /// "Cambiar nombre"
  /// ```
  String get rename => """Cambiar nombre""";

  /// ```dart
  /// "Cambiar nombre de la lista"
  /// ```
  String get renameTitle => """Cambiar nombre de la lista""";

  /// ```dart
  /// "Editar descripción"
  /// ```
  String get editDescription => """Editar descripción""";

  /// ```dart
  /// "Descripción"
  /// ```
  String get description => """Descripción""";

  /// ```dart
  /// "Guardar"
  /// ```
  String get save => """Guardar""";

  /// ```dart
  /// "Eliminar lista"
  /// ```
  String get delete => """Eliminar lista""";

  /// ```dart
  /// "¿Eliminar «${name}»?"
  /// ```
  String deleteTitle(String name) => """¿Eliminar «${name}»?""";

  /// ```dart
  /// "Lo que contiene se queda en tu biblioteca."
  /// ```
  String get deleteBody => """Lo que contiene se queda en tu biblioteca.""";

  /// ```dart
  /// "Eliminar"
  /// ```
  String get deleteConfirm => """Eliminar""";

  /// ```dart
  /// "«${name}» eliminada"
  /// ```
  String deleted(String name) => """«${name}» eliminada""";

  /// ```dart
  /// "«${name}» creada"
  /// ```
  String created(String name) => """«${name}» creada""";

  /// ```dart
  /// "Lista inteligente"
  /// ```
  String get smart => """Lista inteligente""";

  /// ```dart
  /// "Sus reglas eligen lo que contiene. Edita las reglas en la web."
  /// ```
  String get smartNote =>
      """Sus reglas eligen lo que contiene. Edita las reglas en la web.""";

  /// ```dart
  /// "Compartida por ${owner}"
  /// ```
  String sharedBy(String owner) => """Compartida por ${owner}""";

  /// ```dart
  /// "Solo quien la creó puede cambiarla."
  /// ```
  String get readOnly => """Solo quien la creó puede cambiarla.""";

  /// ```dart
  /// "${_plural(count, one: '1 elemento', many: '${count} elementos')}"
  /// ```
  String itemCount(int count) =>
      """${_plural(count, one: '1 elemento', many: '${count} elementos')}""";

  /// ```dart
  /// "Continuar"
  /// ```
  String get continuePlaying => """Continuar""";

  /// ```dart
  /// "Desde el principio"
  /// ```
  String get fromStart => """Desde el principio""";

  /// ```dart
  /// "Aún no hay nada aquí"
  /// ```
  String get nothingHere => """Aún no hay nada aquí""";

  /// ```dart
  /// "Usa «Añadir a una lista…» en una canción, un álbum, un episodio o un capítulo de audiolibro."
  /// ```
  String get nothingHereBody =>
      """Usa «Añadir a una lista…» en una canción, un álbum, un episodio o un capítulo de audiolibro.""";

  /// ```dart
  /// "Nada de esta lista se reproduce en la app"
  /// ```
  String get nothingPlayable => """Nada de esta lista se reproduce en la app""";

  /// ```dart
  /// "Se reproduce en la web"
  /// ```
  String get playsOnWeb => """Se reproduce en la web""";

  /// ```dart
  /// "Ya no está disponible"
  /// ```
  String get unavailable => """Ya no está disponible""";

  /// ```dart
  /// "Canción"
  /// ```
  String get kindTrack => """Canción""";

  /// ```dart
  /// "Episodio de pódcast"
  /// ```
  String get kindEpisode => """Episodio de pódcast""";

  /// ```dart
  /// "Vídeo"
  /// ```
  String get kindVideo => """Vídeo""";

  /// ```dart
  /// "YouTube"
  /// ```
  String get kindYouTube => """YouTube""";

  /// ```dart
  /// "Emisora de radio"
  /// ```
  String get kindRadio => """Emisora de radio""";

  /// ```dart
  /// "Capítulo de audiolibro"
  /// ```
  String get kindChapter => """Capítulo de audiolibro""";

  /// ```dart
  /// "Añadir a una lista…"
  /// ```
  String get addToPlaylist => """Añadir a una lista…""";

  /// ```dart
  /// "No tienes listas a las que añadir."
  /// ```
  String get noPlaylists => """No tienes listas a las que añadir.""";

  /// ```dart
  /// "${_plural(count, one: 'Se añadió 1 elemento a «${name}»', many: 'Se añadieron ${count} elementos a «${name}»')}"
  /// ```
  String addedTo(int count, String name) =>
      """${_plural(count, one: 'Se añadió 1 elemento a «${name}»', many: 'Se añadieron ${count} elementos a «${name}»')}""";

  /// ```dart
  /// "No se pudo añadir nada"
  /// ```
  String get nothingAdded => """No se pudo añadir nada""";

  /// ```dart
  /// "No se pudo añadir a la lista"
  /// ```
  String get addFailed => """No se pudo añadir a la lista""";

  /// ```dart
  /// "No se pudo crear la lista"
  /// ```
  String get createFailed => """No se pudo crear la lista""";

  /// ```dart
  /// "No se pudo guardar la lista"
  /// ```
  String get saveFailed => """No se pudo guardar la lista""";

  /// ```dart
  /// "No se pudo eliminar la lista"
  /// ```
  String get deleteFailed => """No se pudo eliminar la lista""";

  /// ```dart
  /// "Quitar de la lista"
  /// ```
  String get remove => """Quitar de la lista""";

  /// ```dart
  /// "Quitado de la lista"
  /// ```
  String get removed => """Quitado de la lista""";

  /// ```dart
  /// "No se pudo quitar"
  /// ```
  String get removeFailed => """No se pudo quitar""";

  /// ```dart
  /// "No se pudo mover"
  /// ```
  String get moveFailed => """No se pudo mover""";

  /// ```dart
  /// "Arrastra para reordenar"
  /// ```
  String get dragToReorder => """Arrastra para reordenar""";
}

class PlayerMessagesEs extends PlayerMessages {
  final MessagesEs _parent;
  const PlayerMessagesEs(this._parent) : super(_parent);

  /// ```dart
  /// "Reproducción"
  /// ```
  String get notificationChannel => """Reproducción""";

  /// ```dart
  /// "Reproduciendo ahora"
  /// ```
  String get nowPlaying => """Reproduciendo ahora""";

  /// ```dart
  /// "Reproductor"
  /// ```
  String get miniPlayer => """Reproductor""";

  /// ```dart
  /// "Reproduciendo"
  /// ```
  String get playing => """Reproduciendo""";

  /// ```dart
  /// "En pausa"
  /// ```
  String get paused => """En pausa""";

  /// ```dart
  /// "Reproducir"
  /// ```
  String get play => """Reproducir""";

  /// ```dart
  /// "Pausar"
  /// ```
  String get pause => """Pausar""";

  /// ```dart
  /// "Continuar"
  /// ```
  String get resume => """Continuar""";

  /// ```dart
  /// "Reproducir a continuación"
  /// ```
  String get playNext => """Reproducir a continuación""";

  /// ```dart
  /// "Añadir a la cola"
  /// ```
  String get addToQueue => """Añadir a la cola""";

  /// ```dart
  /// "Se reproducirá a continuación"
  /// ```
  String get playingNext => """Se reproducirá a continuación""";

  /// ```dart
  /// "Añadido a la cola"
  /// ```
  String get addedToQueue => """Añadido a la cola""";

  /// ```dart
  /// "Ya está en la cola"
  /// ```
  String get alreadyQueued => """Ya está en la cola""";

  /// ```dart
  /// "Detalles"
  /// ```
  String get details => """Detalles""";

  /// ```dart
  /// "Más acciones"
  /// ```
  String get moreActions => """Más acciones""";

  /// ```dart
  /// "Anterior"
  /// ```
  String get previous => """Anterior""";

  /// ```dart
  /// "Siguiente"
  /// ```
  String get next => """Siguiente""";

  /// ```dart
  /// "Volumen"
  /// ```
  String get volume => """Volumen""";

  /// ```dart
  /// "Silenciar"
  /// ```
  String get mute => """Silenciar""";

  /// ```dart
  /// "Activar sonido"
  /// ```
  String get unmute => """Activar sonido""";

  /// ```dart
  /// "Retroceder ${seconds} segundos"
  /// ```
  String skipBack(int seconds) => """Retroceder ${seconds} segundos""";

  /// ```dart
  /// "Avanzar ${seconds} segundos"
  /// ```
  String skipForward(int seconds) => """Avanzar ${seconds} segundos""";

  /// ```dart
  /// "Velocidad de reproducción"
  /// ```
  String get speed => """Velocidad de reproducción""";

  /// ```dart
  /// "Temporizador de apagado"
  /// ```
  String get sleepTimer => """Temporizador de apagado""";

  /// ```dart
  /// "${_plural(minutes, one: '1 minuto', many: '${minutes} minutos')}"
  /// ```
  String sleepMinutes(int minutes) =>
      """${_plural(minutes, one: '1 minuto', many: '${minutes} minutos')}""";

  /// ```dart
  /// "Al final del episodio"
  /// ```
  String get sleepEndOfEpisode => """Al final del episodio""";

  /// ```dart
  /// "Al final del capítulo"
  /// ```
  String get sleepEndOfChapter => """Al final del capítulo""";

  /// ```dart
  /// "Final"
  /// ```
  String get sleepEndOfEpisodeShort => """Final""";

  /// ```dart
  /// "Desactivar"
  /// ```
  String get sleepOff => """Desactivar""";

  /// ```dart
  /// "Cola"
  /// ```
  String get queue => """Cola""";

  /// ```dart
  /// "Información"
  /// ```
  String get info => """Información""";

  /// ```dart
  /// "No hay nada en la cola."
  /// ```
  String get queueEmpty => """No hay nada en la cola.""";

  /// ```dart
  /// "Reordenar"
  /// ```
  String get reorder => """Reordenar""";

  /// ```dart
  /// "Quitar de la cola"
  /// ```
  String get removeFromQueue => """Quitar de la cola""";

  /// ```dart
  /// "Cerrar"
  /// ```
  String get close => """Cerrar""";

  /// ```dart
  /// "Cambiar el tamaño del panel"
  /// ```
  String get resizePanel => """Cambiar el tamaño del panel""";

  /// ```dart
  /// "No se pudo reproducir este episodio"
  /// ```
  String get playFailed => """No se pudo reproducir este episodio""";

  /// ```dart
  /// "Aleatorio"
  /// ```
  String get shuffle => """Aleatorio""";

  /// ```dart
  /// "Aleatorio activado"
  /// ```
  String get shuffleOn => """Aleatorio activado""";

  /// ```dart
  /// "Repetir"
  /// ```
  String get repeat => """Repetir""";

  /// ```dart
  /// "Repetir activado"
  /// ```
  String get repeatOn => """Repetir activado""";

  /// ```dart
  /// "Letra"
  /// ```
  String get lyrics => """Letra""";

  /// ```dart
  /// "Esta canción no tiene letra"
  /// ```
  String get lyricsNone => """Esta canción no tiene letra""";

  /// ```dart
  /// "La letra necesita tu servidor"
  /// ```
  String get lyricsOffline => """La letra necesita tu servidor""";

  /// ```dart
  /// "Seguir la letra"
  /// ```
  String get lyricsFollow => """Seguir la letra""";

  /// ```dart
  /// "En directo"
  /// ```
  String get live => """En directo""";

  /// ```dart
  /// "Se perdió la conexión con la emisora"
  /// ```
  String get liveFailed => """Se perdió la conexión con la emisora""";

  /// ```dart
  /// "${name} ya no está disponible"
  /// ```
  String liveGone(String name) => """${name} ya no está disponible""";
}

class CastMessagesEs extends CastMessages {
  final MessagesEs _parent;
  const CastMessagesEs(this._parent) : super(_parent);

  /// ```dart
  /// "Enviar"
  /// ```
  String get cast => """Enviar""";

  /// ```dart
  /// "Enviar a un dispositivo"
  /// ```
  String get pickerTitle => """Enviar a un dispositivo""";

  /// ```dart
  /// "Enviando a ${device}"
  /// ```
  String castingTo(String device) => """Enviando a ${device}""";

  /// ```dart
  /// "Conectando con ${device}"
  /// ```
  String connectingTo(String device) => """Conectando con ${device}""";

  /// ```dart
  /// "En ${device}"
  /// ```
  String onDevice(String device) => """En ${device}""";

  /// ```dart
  /// "Buscando dispositivos en tu red…"
  /// ```
  String get searching => """Buscando dispositivos en tu red…""";

  /// ```dart
  /// "El televisor o altavoz obtiene el audio directamente de tu servidor. Debe estar en la misma red que este dispositivo, y ${host} debe ser accesible desde esa red."
  /// ```
  String requirements(String host) =>
      """El televisor o altavoz obtiene el audio directamente de tu servidor. Debe estar en la misma red que este dispositivo, y ${host} debe ser accesible desde esa red.""";

  /// ```dart
  /// "El televisor o altavoz obtiene el audio directamente de tu servidor. Debe estar en la misma red que este dispositivo, y tu servidor debe ser accesible desde esa red."
  /// ```
  String get requirementsNoHost =>
      """El televisor o altavoz obtiene el audio directamente de tu servidor. Debe estar en la misma red que este dispositivo, y tu servidor debe ser accesible desde esa red.""";

  /// ```dart
  /// "Dejar de enviar"
  /// ```
  String get stopCasting => """Dejar de enviar""";

  /// ```dart
  /// "No se puede empezar a enviar"
  /// ```
  String get cantStart => """No se puede empezar a enviar""";

  /// ```dart
  /// "Los vídeos de YouTube no se pueden enviar"
  /// ```
  String get notForYouTube => """Los vídeos de YouTube no se pueden enviar""";

  /// ```dart
  /// "Tu servidor Jukebox es demasiado antiguo para enviar. Actualiza Jukebox en tu servidor."
  /// ```
  String get errorServerTooOld =>
      """Tu servidor Jukebox es demasiado antiguo para enviar. Actualiza Jukebox en tu servidor.""";

  /// ```dart
  /// "Tu servidor no dio un enlace para el televisor. Comprueba tu conexión e inténtalo de nuevo."
  /// ```
  String get errorLinkFailed =>
      """Tu servidor no dio un enlace para el televisor. Comprueba tu conexión e inténtalo de nuevo.""";

  /// ```dart
  /// "El televisor no pudo reproducir el episodio. Probablemente no puede acceder a ${host} desde su red."
  /// ```
  String errorReceiverFailed(String host) =>
      """El televisor no pudo reproducir el episodio. Probablemente no puede acceder a ${host} desde su red.""";

  /// ```dart
  /// "El televisor no pudo reproducir el episodio. Probablemente no puede acceder a tu servidor desde su red."
  /// ```
  String get errorReceiverFailedNoHost =>
      """El televisor no pudo reproducir el episodio. Probablemente no puede acceder a tu servidor desde su red.""";

  /// ```dart
  /// "No se pudo conectar con ${device}."
  /// ```
  String errorConnectFailed(String device) =>
      """No se pudo conectar con ${device}.""";

  /// ```dart
  /// "No se pudo conectar con el dispositivo."
  /// ```
  String get errorConnectFailedNoDevice =>
      """No se pudo conectar con el dispositivo.""";

  /// ```dart
  /// "Se perdió la conexión con el televisor. El episodio está en pausa en este dispositivo."
  /// ```
  String get errorSessionDropped =>
      """Se perdió la conexión con el televisor. El episodio está en pausa en este dispositivo.""";
}

class DownloadsMessagesEs extends DownloadsMessages {
  final MessagesEs _parent;
  const DownloadsMessagesEs(this._parent) : super(_parent);

  /// ```dart
  /// "Descargas"
  /// ```
  String get title => """Descargas""";

  /// ```dart
  /// "Descargar"
  /// ```
  String get download => """Descargar""";

  /// ```dart
  /// "Quitar la descarga"
  /// ```
  String get removeDownload => """Quitar la descarga""";

  /// ```dart
  /// "Cancelar la descarga"
  /// ```
  String get cancelDownload => """Cancelar la descarga""";

  /// ```dart
  /// "Volver a descargar"
  /// ```
  String get retryDownload => """Volver a descargar""";

  /// ```dart
  /// "Descargado"
  /// ```
  String get onDevice => """Descargado""";

  /// ```dart
  /// "Esperando para descargar"
  /// ```
  String get queued => """Esperando para descargar""";

  /// ```dart
  /// "Esperando wifi"
  /// ```
  String get waitingForWifi => """Esperando wifi""";

  /// ```dart
  /// "No se pudo descargar"
  /// ```
  String get failed => """No se pudo descargar""";

  /// ```dart
  /// "${percent} %"
  /// ```
  String percent(int percent) => """${percent} %""";

  /// ```dart
  /// "Descargando"
  /// ```
  String get started => """Descargando""";

  /// ```dart
  /// "Descarga quitada"
  /// ```
  String get removed => """Descarga quitada""";

  /// ```dart
  /// "${size} usados en este dispositivo"
  /// ```
  String storageUsed(String size) => """${size} usados en este dispositivo""";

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
  /// "No hay descargas"
  /// ```
  String get emptyTitle => """No hay descargas""";

  /// ```dart
  /// "Descarga episodios y audiolibros para escucharlos sin conexión."
  /// ```
  String get emptyBody =>
      """Descarga episodios y audiolibros para escucharlos sin conexión.""";

  /// ```dart
  /// "Descargando"
  /// ```
  String get inProgress => """Descargando""";

  /// ```dart
  /// "En este dispositivo"
  /// ```
  String get onThisDevice => """En este dispositivo""";

  /// ```dart
  /// "Borrar lo escuchado y terminado"
  /// ```
  String get deletePlayed => """Borrar lo escuchado y terminado""";

  /// ```dart
  /// "Borrar todo"
  /// ```
  String get deleteAll => """Borrar todo""";

  /// ```dart
  /// "Borrar"
  /// ```
  String get delete => """Borrar""";

  /// ```dart
  /// "¿Borrar esta descarga?"
  /// ```
  String get deleteOneTitle => """¿Borrar esta descarga?""";

  /// ```dart
  /// "El episodio sigue en tu servidor y puedes volver a descargarlo."
  /// ```
  String get deleteOneBody =>
      """El episodio sigue en tu servidor y puedes volver a descargarlo.""";

  /// ```dart
  /// "El audiolibro sigue en tu servidor y puedes volver a descargarlo."
  /// ```
  String get deleteBookBody =>
      """El audiolibro sigue en tu servidor y puedes volver a descargarlo.""";

  /// ```dart
  /// "¿Borrar lo que ya terminaste?"
  /// ```
  String get deletePlayedTitle => """¿Borrar lo que ya terminaste?""";

  /// ```dart
  /// "${_plural(count, one: 'Se borra 1 episodio escuchado o audiolibro terminado de este dispositivo.', many: 'Se borran ${count} episodios escuchados y audiolibros terminados de este dispositivo.')}"
  /// ```
  String deletePlayedBody(int count) =>
      """${_plural(count, one: 'Se borra 1 episodio escuchado o audiolibro terminado de este dispositivo.', many: 'Se borran ${count} episodios escuchados y audiolibros terminados de este dispositivo.')}""";

  /// ```dart
  /// "¿Borrar todas las descargas?"
  /// ```
  String get deleteAllTitle => """¿Borrar todas las descargas?""";

  /// ```dart
  /// "Se borran de este dispositivo todos los episodios y audiolibros descargados. Siguen en tu servidor."
  /// ```
  String get deleteAllBody =>
      """Se borran de este dispositivo todos los episodios y audiolibros descargados. Siguen en tu servidor.""";

  /// ```dart
  /// "No hay nada escuchado ni terminado que borrar"
  /// ```
  String get nothingPlayed =>
      """No hay nada escuchado ni terminado que borrar""";

  /// ```dart
  /// "Tus descargas"
  /// ```
  String get offlineDownloads => """Tus descargas""";

  /// ```dart
  /// "Descargar con datos móviles"
  /// ```
  String get overMobileData => """Descargar con datos móviles""";

  /// ```dart
  /// "Si está desactivado, las descargas esperan al wifi."
  /// ```
  String get overMobileDataBody =>
      """Si está desactivado, las descargas esperan al wifi.""";

  /// ```dart
  /// "Descargando para escuchar sin conexión"
  /// ```
  String get notificationRunning =>
      """Descargando para escuchar sin conexión""";

  /// ```dart
  /// "${done} de ${total} archivos"
  /// ```
  String filesDone(int done, int total) => """${done} de ${total} archivos""";

  /// ```dart
  /// "${_plural(count, one: '1 archivo no se descargó', many: '${count} archivos no se descargaron')}"
  /// ```
  String filesFailed(int count) =>
      """${_plural(count, one: '1 archivo no se descargó', many: '${count} archivos no se descargaron')}""";

  /// ```dart
  /// "Archivo ${number}"
  /// ```
  String fileNumber(int number) => """Archivo ${number}""";
}

class OnboardingMessagesEs extends OnboardingMessages {
  final MessagesEs _parent;
  const OnboardingMessagesEs(this._parent) : super(_parent);

  /// ```dart
  /// "Siguiente"
  /// ```
  String get next => """Siguiente""";

  /// ```dart
  /// "Atrás"
  /// ```
  String get back => """Atrás""";

  /// ```dart
  /// "Omitir"
  /// ```
  String get skip => """Omitir""";

  /// ```dart
  /// "Paso ${current} de ${total}"
  /// ```
  String stepLabel(int current, int total) => """Paso ${current} de ${total}""";

  /// ```dart
  /// "Novedades"
  /// ```
  String get welcomeUpdateTitle => """Novedades""";

  /// ```dart
  /// "* Requiere Jukebox para Nextcloud v${version}+"
  /// ```
  String serverRequirementNote(String version) =>
      """* Requiere Jukebox para Nextcloud v${version}+""";
  DevOnboardingMessagesEs get dev => DevOnboardingMessagesEs(this);
}

class DevOnboardingMessagesEs extends DevOnboardingMessages {
  final OnboardingMessagesEs _parent;
  const DevOnboardingMessagesEs(this._parent) : super(_parent);

  /// ```dart
  /// "Forzar todas las funciones"
  /// ```
  String get forceAllFeatures => """Forzar todas las funciones""";
}

class NotificationsIntroMessagesEs extends NotificationsIntroMessages {
  final MessagesEs _parent;
  const NotificationsIntroMessagesEs(this._parent) : super(_parent);

  /// ```dart
  /// "Mantente al día"
  /// ```
  String get title => """Mantente al día""";

  /// ```dart
  /// "Jukebox puede avisarte de la actividad de tu cuenta de Nextcloud. Las notificaciones se obtienen de tu propio servidor Nextcloud: nada pasa por Google ni por terceros."
  /// ```
  String get body =>
      """Jukebox puede avisarte de la actividad de tu cuenta de Nextcloud. Las notificaciones se obtienen de tu propio servidor Nextcloud: nada pasa por Google ni por terceros.""";

  /// ```dart
  /// "Avisos de actividad"
  /// ```
  String get bullet1 => """Avisos de actividad""";

  /// ```dart
  /// "Obtenidas directamente de tu servidor"
  /// ```
  String get bullet2 => """Obtenidas directamente de tu servidor""";

  /// ```dart
  /// "Funciona incluso con la app cerrada"
  /// ```
  String get bullet3 => """Funciona incluso con la app cerrada""";

  /// ```dart
  /// "Activar notificaciones"
  /// ```
  String get enableButton => """Activar notificaciones""";

  /// ```dart
  /// "Ahora no"
  /// ```
  String get skipButton => """Ahora no""";

  /// ```dart
  /// "Permiso denegado"
  /// ```
  String get permissionDeniedTitle => """Permiso denegado""";

  /// ```dart
  /// "Puedes activar las notificaciones más tarde en los ajustes de la app. Si tu dispositivo las bloquea, primero deberás permitirlas en los ajustes del sistema."
  /// ```
  String get permissionDeniedBody =>
      """Puedes activar las notificaciones más tarde en los ajustes de la app. Si tu dispositivo las bloquea, primero deberás permitirlas en los ajustes del sistema.""";

  /// ```dart
  /// "OK"
  /// ```
  String get ok => """OK""";
}

class AboutMessagesEs extends AboutMessages {
  final MessagesEs _parent;
  const AboutMessagesEs(this._parent) : super(_parent);

  /// ```dart
  /// "Acerca de"
  /// ```
  String get title => """Acerca de""";

  /// ```dart
  /// "Desarrollador"
  /// ```
  String get developer => """Desarrollador""";

  /// ```dart
  /// "Novedades"
  /// ```
  String get whatsNew => """Novedades""";

  /// ```dart
  /// "Código fuente"
  /// ```
  String get repository => """Código fuente""";

  /// ```dart
  /// "App de Nextcloud"
  /// ```
  String get nextcloudApp => """App de Nextcloud""";

  /// ```dart
  /// "Política de privacidad"
  /// ```
  String get privacyPolicy => """Política de privacidad""";

  /// ```dart
  /// "Comentarios y problemas"
  /// ```
  String get feedback => """Comentarios y problemas""";

  /// ```dart
  /// "Servidor Nextcloud"
  /// ```
  String get serverVersion => """Servidor Nextcloud""";

  /// ```dart
  /// "Jukebox en el servidor"
  /// ```
  String get jukeboxServerVersion => """Jukebox en el servidor""";

  /// ```dart
  /// "Desconocido"
  /// ```
  String get versionUnknown => """Desconocido""";

  /// ```dart
  /// "Invítame a un café"
  /// ```
  String get buyMeACoffee => """Invítame a un café""";
}

class SettingsMessagesEs extends SettingsMessages {
  final MessagesEs _parent;
  const SettingsMessagesEs(this._parent) : super(_parent);

  /// ```dart
  /// "Ajustes de la app"
  /// ```
  String get title => """Ajustes de la app""";

  /// ```dart
  /// "Buscar en los ajustes"
  /// ```
  String get searchHint => """Buscar en los ajustes""";

  /// ```dart
  /// "Ningún ajuste coincide con tu búsqueda."
  /// ```
  String get searchEmpty => """Ningún ajuste coincide con tu búsqueda.""";

  /// ```dart
  /// "General"
  /// ```
  String get generalSection => """General""";

  /// ```dart
  /// "Idioma, tema y colores"
  /// ```
  String get generalSectionBody => """Idioma, tema y colores""";

  /// ```dart
  /// "Idioma"
  /// ```
  String get language => """Idioma""";

  /// ```dart
  /// "Predeterminado del sistema"
  /// ```
  String get systemLanguage => """Predeterminado del sistema""";

  /// ```dart
  /// "Tema"
  /// ```
  String get theme => """Tema""";
  ThemeNamesSettingsMessagesEs get themeNames =>
      ThemeNamesSettingsMessagesEs(this);

  /// ```dart
  /// "Usar el color del tema de Nextcloud"
  /// ```
  String get useServerThemeColor => """Usar el color del tema de Nextcloud""";

  /// ```dart
  /// "Colorea la aplicación con el color del tema de tu usuario de Nextcloud. Desactívalo para usar los colores propios de la aplicación."
  /// ```
  String get useServerThemeColorBody =>
      """Colorea la aplicación con el color del tema de tu usuario de Nextcloud. Desactívalo para usar los colores propios de la aplicación.""";

  /// ```dart
  /// "Navegación"
  /// ```
  String get navigation => """Navegación""";

  /// ```dart
  /// "Qué secciones se muestran y en qué orden"
  /// ```
  String get navigationBody => """Qué secciones se muestran y en qué orden""";

  /// ```dart
  /// "Arrastra para reordenar. La primera sección se abre al iniciar la aplicación."
  /// ```
  String get navigationHint =>
      """Arrastra para reordenar. La primera sección se abre al iniciar la aplicación.""";

  /// ```dart
  /// "Al menos una sección sigue visible"
  /// ```
  String get navigationLastSection => """Al menos una sección sigue visible""";

  /// ```dart
  /// "Notificaciones"
  /// ```
  String get notificationsSection => """Notificaciones""";

  /// ```dart
  /// "Avisos y con qué frecuencia se busca actividad"
  /// ```
  String get notificationsSectionBody =>
      """Avisos y con qué frecuencia se busca actividad""";

  /// ```dart
  /// "Activar notificaciones"
  /// ```
  String get enableNotifications => """Activar notificaciones""";

  /// ```dart
  /// "Muestra avisos de la actividad de tu cuenta de Nextcloud."
  /// ```
  String get enableNotificationsBody =>
      """Muestra avisos de la actividad de tu cuenta de Nextcloud.""";

  /// ```dart
  /// "Buscar nueva actividad"
  /// ```
  String get pollInterval => """Buscar nueva actividad""";

  /// ```dart
  /// "Cada 15 minutos"
  /// ```
  String get pollInterval15m => """Cada 15 minutos""";

  /// ```dart
  /// "Cada 30 minutos"
  /// ```
  String get pollInterval30m => """Cada 30 minutos""";

  /// ```dart
  /// "Cada hora"
  /// ```
  String get pollInterval1h => """Cada hora""";

  /// ```dart
  /// "Cada 2 horas"
  /// ```
  String get pollInterval2h => """Cada 2 horas""";

  /// ```dart
  /// "Cada 6 horas"
  /// ```
  String get pollInterval6h => """Cada 6 horas""";

  /// ```dart
  /// "El permiso de notificaciones fue denegado. Actívalo en los ajustes del sistema."
  /// ```
  String get permissionDenied =>
      """El permiso de notificaciones fue denegado. Actívalo en los ajustes del sistema.""";

  /// ```dart
  /// "Entrega"
  /// ```
  String get delivery => """Entrega""";

  /// ```dart
  /// "Comprobaciones periódicas"
  /// ```
  String get deliveryPolling => """Comprobaciones periódicas""";

  /// ```dart
  /// "UnifiedPush"
  /// ```
  String get deliveryUnifiedPush => """UnifiedPush""";

  /// ```dart
  /// "Jukebox comprueba periódicamente si hay actividad nueva en tu servidor."
  /// ```
  String get deliveryPollingBody =>
      """Jukebox comprueba periódicamente si hay actividad nueva en tu servidor.""";

  /// ```dart
  /// "Conectando a través de ${distributor}…"
  /// ```
  String deliveryConnecting(String distributor) =>
      """Conectando a través de ${distributor}…""";

  /// ```dart
  /// "Las notificaciones llegan al instante a través de ${distributor}."
  /// ```
  String deliveryActive(String distributor) =>
      """Las notificaciones llegan al instante a través de ${distributor}.""";

  /// ```dart
  /// "No hay ningún distribuidor de UnifiedPush disponible. Jukebox comprobará periódicamente hasta que configures uno."
  /// ```
  String get deliveryNoDistributor =>
      """No hay ningún distribuidor de UnifiedPush disponible. Jukebox comprobará periódicamente hasta que configures uno.""";

  /// ```dart
  /// "Tu servidor no admite web push. Jukebox comprobará periódicamente en su lugar."
  /// ```
  String get deliveryServerUnsupported =>
      """Tu servidor no admite web push. Jukebox comprobará periódicamente en su lugar.""";

  /// ```dart
  /// "No se pudo suscribir a las notificaciones push. Jukebox comprobará periódicamente en su lugar."
  /// ```
  String get deliveryFailed =>
      """No se pudo suscribir a las notificaciones push. Jukebox comprobará periódicamente en su lugar.""";

  /// ```dart
  /// "Instala un distribuidor"
  /// ```
  String get noDistributorTitle => """Instala un distribuidor""";

  /// ```dart
  /// "UnifiedPush entrega las notificaciones mediante una app distribuidora aparte, como ntfy, NextPush o Sunup. Instala una y vuelve a elegir UnifiedPush."
  /// ```
  String get noDistributorBody =>
      """UnifiedPush entrega las notificaciones mediante una app distribuidora aparte, como ntfy, NextPush o Sunup. Instala una y vuelve a elegir UnifiedPush.""";

  /// ```dart
  /// "Elige un distribuidor"
  /// ```
  String get chooseDistributor => """Elige un distribuidor""";

  /// ```dart
  /// "Más información"
  /// ```
  String get learnMore => """Más información""";

  /// ```dart
  /// "Tu servidor no admite web push. Necesita Nextcloud 34 o posterior, con web push permitido en Configuración de administración → Notificaciones."
  /// ```
  String get serverNoWebPush =>
      """Tu servidor no admite web push. Necesita Nextcloud 34 o posterior, con web push permitido en Configuración de administración → Notificaciones.""";

  /// ```dart
  /// "Esto está tardando más de lo normal. Comprueba que ${distributor} esté abierto y conectado a su servidor."
  /// ```
  String connectingSlow(String distributor) =>
      """Esto está tardando más de lo normal. Comprueba que ${distributor} esté abierto y conectado a su servidor.""";

  /// ```dart
  /// "Las notificaciones instantáneas están activadas."
  /// ```
  String get deliveryEnabled =>
      """Las notificaciones instantáneas están activadas.""";

  /// ```dart
  /// "Configurar UnifiedPush"
  /// ```
  String get pushSetup => """Configurar UnifiedPush""";

  /// ```dart
  /// "Qué necesitan las notificaciones instantáneas"
  /// ```
  String get pushSetupSubtitle =>
      """Qué necesitan las notificaciones instantáneas""";

  /// ```dart
  /// "Instala una app distribuidora de UnifiedPush, como ntfy, NextPush o Sunup."
  /// ```
  String get pushSetupStep1 =>
      """Instala una app distribuidora de UnifiedPush, como ntfy, NextPush o Sunup.""";

  /// ```dart
  /// "Tu servidor necesita Nextcloud 34 o posterior, con web push permitido por un administrador en Configuración de administración → Notificaciones."
  /// ```
  String get pushSetupStep2 =>
      """Tu servidor necesita Nextcloud 34 o posterior, con web push permitido por un administrador en Configuración de administración → Notificaciones.""";

  /// ```dart
  /// "Elige UnifiedPush en Entrega y luego tu distribuidor."
  /// ```
  String get pushSetupStep3 =>
      """Elige UnifiedPush en Entrega y luego tu distribuidor.""";

  /// ```dart
  /// "Jukebox sigue comprobando según la programación hasta que tu servidor confirme la suscripción."
  /// ```
  String get pushSetupNote =>
      """Jukebox sigue comprobando según la programación hasta que tu servidor confirme la suscripción.""";

  /// ```dart
  /// "Vincula un reloj Wear OS e inicia sesión en él"
  /// ```
  String get watchSubtitle =>
      """Vincula un reloj Wear OS e inicia sesión en él""";
  DiagnosticsSettingsMessagesEs get diagnostics =>
      DiagnosticsSettingsMessagesEs(this);
}

class ThemeNamesSettingsMessagesEs extends ThemeNamesSettingsMessages {
  final SettingsMessagesEs _parent;
  const ThemeNamesSettingsMessagesEs(this._parent) : super(_parent);

  /// ```dart
  /// "Predeterminado del sistema"
  /// ```
  String get system => """Predeterminado del sistema""";

  /// ```dart
  /// "Claro"
  /// ```
  String get light => """Claro""";

  /// ```dart
  /// "Oscuro"
  /// ```
  String get dark => """Oscuro""";
}

class DiagnosticsSettingsMessagesEs extends DiagnosticsSettingsMessages {
  final SettingsMessagesEs _parent;
  const DiagnosticsSettingsMessagesEs(this._parent) : super(_parent);

  /// ```dart
  /// "Registros de diagnóstico"
  /// ```
  String get title => """Registros de diagnóstico""";

  /// ```dart
  /// "Ver y compartir un registro anónimo para informar de errores"
  /// ```
  String get subtitle =>
      """Ver y compartir un registro anónimo para informar de errores""";

  /// ```dart
  /// "Jukebox guarda en este dispositivo un registro breve de sus solicitudes, sincronizaciones y errores. Las direcciones de servidor, nombres de usuario, contraseñas y tokens se enmascaran, y el contenido de tu biblioteca nunca se registra. Compártelo cuando informes de un problema."
  /// ```
  String get body =>
      """Jukebox guarda en este dispositivo un registro breve de sus solicitudes, sincronizaciones y errores. Las direcciones de servidor, nombres de usuario, contraseñas y tokens se enmascaran, y el contenido de tu biblioteca nunca se registra. Compártelo cuando informes de un problema.""";

  /// ```dart
  /// "Este dispositivo"
  /// ```
  String get thisDevice => """Este dispositivo""";

  /// ```dart
  /// "Reloj"
  /// ```
  String get watch => """Reloj""";

  /// ```dart
  /// "Solo problemas"
  /// ```
  String get problemsOnly => """Solo problemas""";

  /// ```dart
  /// "Aún no hay nada registrado"
  /// ```
  String get empty => """Aún no hay nada registrado""";

  /// ```dart
  /// "Registro copiado"
  /// ```
  String get copied => """Registro copiado""";

  /// ```dart
  /// "Compartir"
  /// ```
  String get share => """Compartir""";

  /// ```dart
  /// "No se pudo compartir el registro"
  /// ```
  String get shareFailed => """No se pudo compartir el registro""";

  /// ```dart
  /// "¿Borrar el registro?"
  /// ```
  String get clearTitle => """¿Borrar el registro?""";

  /// ```dart
  /// "Esto elimina todo lo registrado hasta ahora en este dispositivo."
  /// ```
  String get clearBody =>
      """Esto elimina todo lo registrado hasta ahora en este dispositivo.""";

  /// ```dart
  /// "Consultando tu reloj…"
  /// ```
  String get watchLoading => """Consultando tu reloj…""";

  /// ```dart
  /// "No se pudo contactar con tu reloj. Abre Jukebox en el reloj e inténtalo de nuevo."
  /// ```
  String get watchUnavailable =>
      """No se pudo contactar con tu reloj. Abre Jukebox en el reloj e inténtalo de nuevo.""";
}

class NotificationsMessagesEs extends NotificationsMessages {
  final MessagesEs _parent;
  const NotificationsMessagesEs(this._parent) : super(_parent);

  /// ```dart
  /// "Notificaciones"
  /// ```
  String get title => """Notificaciones""";

  /// ```dart
  /// "No hay notificaciones nuevas."
  /// ```
  String get empty => """No hay notificaciones nuevas.""";

  /// ```dart
  /// "No se pudieron cargar las notificaciones."
  /// ```
  String get failedToLoad => """No se pudieron cargar las notificaciones.""";

  /// ```dart
  /// "Descartar todas"
  /// ```
  String get dismissAll => """Descartar todas""";

  /// ```dart
  /// "ahora mismo"
  /// ```
  String get justNow => """ahora mismo""";

  /// ```dart
  /// "Notificación descartada"
  /// ```
  String get dismissed => """Notificación descartada""";

  /// ```dart
  /// "hace ${count} min"
  /// ```
  String minutesAgo(int count) => """hace ${count} min""";

  /// ```dart
  /// "hace ${count} h"
  /// ```
  String hoursAgo(int count) => """hace ${count} h""";

  /// ```dart
  /// "hace ${count} d"
  /// ```
  String daysAgo(int count) => """hace ${count} d""";
}

class ShareMessagesEs extends ShareMessages {
  final MessagesEs _parent;
  const ShareMessagesEs(this._parent) : super(_parent);

  /// ```dart
  /// "Compartir con Jukebox"
  /// ```
  String get title => """Compartir con Jukebox""";

  /// ```dart
  /// "Suscribirse"
  /// ```
  String get subscribe => """Suscribirse""";

  /// ```dart
  /// "Guardar en Jukebox"
  /// ```
  String get save => """Guardar en Jukebox""";

  /// ```dart
  /// "Seguir canal"
  /// ```
  String get follow => """Seguir canal""";

  /// ```dart
  /// "Añadir a la lista de reproducción"
  /// ```
  String get addToPlaylist => """Añadir a la lista de reproducción""";

  /// ```dart
  /// "Pódcast"
  /// ```
  String get kindPodcast => """Pódcast""";

  /// ```dart
  /// "Vídeo de YouTube"
  /// ```
  String get kindYouTubeVideo => """Vídeo de YouTube""";

  /// ```dart
  /// "Canal de YouTube"
  /// ```
  String get kindYouTubeChannel => """Canal de YouTube""";

  /// ```dart
  /// "Lista de YouTube"
  /// ```
  String get kindYouTubePlaylist => """Lista de YouTube""";

  /// ```dart
  /// "Emisión de radio"
  /// ```
  String get kindRadio => """Emisión de radio""";

  /// ```dart
  /// "Jukebox no puede usar este enlace"
  /// ```
  String get unsupported => """Jukebox no puede usar este enlace""";

  /// ```dart
  /// "Comparte con Jukebox el feed de un pódcast, un vídeo o canal de YouTube, o una emisión de radio."
  /// ```
  String get unsupportedHint =>
      """Comparte con Jukebox el feed de un pódcast, un vídeo o canal de YouTube, o una emisión de radio.""";

  /// ```dart
  /// "Jukebox guarda vídeos y canales de YouTube, no listas. Comparte un vídeo de esta lista o su canal."
  /// ```
  String get youtubePlaylistHint =>
      """Jukebox guarda vídeos y canales de YouTube, no listas. Comparte un vídeo de esta lista o su canal.""";

  /// ```dart
  /// "Añade esta emisora desde la búsqueda de Radio"
  /// ```
  String get radioTitle => """Añade esta emisora desde la búsqueda de Radio""";

  /// ```dart
  /// "Jukebox añade las emisoras que encuentra en su directorio. Busca esta emisora en Radio en Jukebox en la web."
  /// ```
  String get radioHint =>
      """Jukebox añade las emisoras que encuentra en su directorio. Busca esta emisora en Radio en Jukebox en la web.""";

  /// ```dart
  /// "Suscrito"
  /// ```
  String get subscribed => """Suscrito""";

  /// ```dart
  /// "Ya estás suscrito"
  /// ```
  String get alreadySubscribed => """Ya estás suscrito""";

  /// ```dart
  /// "Guardado en Jukebox"
  /// ```
  String get saved => """Guardado en Jukebox""";

  /// ```dart
  /// "Sigues este canal"
  /// ```
  String get following => """Sigues este canal""";

  /// ```dart
  /// "Añadido a «${name}»"
  /// ```
  String addedTo(String name) => """Añadido a «${name}»""";

  /// ```dart
  /// "No tienes listas a las que añadir."
  /// ```
  String get noPlaylists => """No tienes listas a las que añadir.""";

  /// ```dart
  /// "Esto necesita tu servidor. Comprueba tu conexión e inténtalo de nuevo."
  /// ```
  String get needsServer =>
      """Esto necesita tu servidor. Comprueba tu conexión e inténtalo de nuevo.""";

  /// ```dart
  /// "Algo ha fallado. Inténtalo de nuevo."
  /// ```
  String get failed => """Algo ha fallado. Inténtalo de nuevo.""";

  /// ```dart
  /// "Ver"
  /// ```
  String get watch => """Ver""";
}

class SearchMessagesEs extends SearchMessages {
  final MessagesEs _parent;
  const SearchMessagesEs(this._parent) : super(_parent);

  /// ```dart
  /// "Buscar"
  /// ```
  String get title => """Buscar""";

  /// ```dart
  /// "Busca en tu biblioteca"
  /// ```
  String get hint => """Busca en tu biblioteca""";

  /// ```dart
  /// "Música"
  /// ```
  String get kindMusic => """Música""";

  /// ```dart
  /// "Vídeos"
  /// ```
  String get kindVideos => """Vídeos""";

  /// ```dart
  /// "Pódcasts"
  /// ```
  String get kindPodcasts => """Pódcasts""";

  /// ```dart
  /// "Audiolibros"
  /// ```
  String get kindAudiobooks => """Audiolibros""";

  /// ```dart
  /// "Radio"
  /// ```
  String get kindRadio => """Radio""";

  /// ```dart
  /// "Canciones"
  /// ```
  String get groupTracks => """Canciones""";

  /// ```dart
  /// "Álbumes"
  /// ```
  String get groupAlbums => """Álbumes""";

  /// ```dart
  /// "Artistas"
  /// ```
  String get groupArtists => """Artistas""";

  /// ```dart
  /// "Pódcasts"
  /// ```
  String get groupPodcasts => """Pódcasts""";

  /// ```dart
  /// "Episodios de pódcast"
  /// ```
  String get groupEpisodes => """Episodios de pódcast""";

  /// ```dart
  /// "Audiolibros"
  /// ```
  String get groupAudiobooks => """Audiolibros""";

  /// ```dart
  /// "Vídeos"
  /// ```
  String get groupVideos => """Vídeos""";

  /// ```dart
  /// "Emisoras de radio"
  /// ```
  String get groupStations => """Emisoras de radio""";

  /// ```dart
  /// "Escribe al menos dos caracteres para buscar."
  /// ```
  String get typeMore => """Escribe al menos dos caracteres para buscar.""";

  /// ```dart
  /// "Nada en tu biblioteca coincide con «${query}»."
  /// ```
  String nothingFound(String query) =>
      """Nada en tu biblioteca coincide con «${query}».""";

  /// ```dart
  /// "No se pudo buscar en tu biblioteca"
  /// ```
  String get failed => """No se pudo buscar en tu biblioteca""";

  /// ```dart
  /// "Búsquedas recientes"
  /// ```
  String get recent => """Búsquedas recientes""";

  /// ```dart
  /// "Borrar búsquedas recientes"
  /// ```
  String get clearRecent => """Borrar búsquedas recientes""";

  /// ```dart
  /// "Quitar de las búsquedas recientes"
  /// ```
  String get forgetRecent => """Quitar de las búsquedas recientes""";

  /// ```dart
  /// "Abrir en la web"
  /// ```
  String get openOnWeb => """Abrir en la web""";

  /// ```dart
  /// "Ir al álbum"
  /// ```
  String get goToAlbum => """Ir al álbum""";

  /// ```dart
  /// "No se encontró esta canción"
  /// ```
  String get trackFailed => """No se encontró esta canción""";
}

class SyncMessagesEs extends SyncMessages {
  final MessagesEs _parent;
  const SyncMessagesEs(this._parent) : super(_parent);

  /// ```dart
  /// "Sin conexión"
  /// ```
  String get offline => """Sin conexión""";

  /// ```dart
  /// "Sincronizando cambios…"
  /// ```
  String get syncing => """Sincronizando cambios…""";

  /// ```dart
  /// "Todos los cambios guardados"
  /// ```
  String get synced => """Todos los cambios guardados""";

  /// ```dart
  /// "${_plural(count, one: '1 cambio esperando a sincronizar', many: '${count} cambios esperando a sincronizar')}"
  /// ```
  String pendingChanges(int count) =>
      """${_plural(count, one: '1 cambio esperando a sincronizar', many: '${count} cambios esperando a sincronizar')}""";

  /// ```dart
  /// "No se pudieron sincronizar los cambios"
  /// ```
  String get syncError => """No se pudieron sincronizar los cambios""";

  /// ```dart
  /// "No se pudo guardar «${name}»: el servidor rechazó el cambio (${status})."
  /// ```
  String refusedNamed(String name, int status) =>
      """No se pudo guardar «${name}»: el servidor rechazó el cambio (${status}).""";

  /// ```dart
  /// "No se pudo guardar un cambio: el servidor lo rechazó (${status})."
  /// ```
  String refusedOne(int status) =>
      """No se pudo guardar un cambio: el servidor lo rechazó (${status}).""";

  /// ```dart
  /// "No se pudieron guardar ${count} cambios: el servidor los rechazó (${status})."
  /// ```
  String refusedMany(int count, int status) =>
      """No se pudieron guardar ${count} cambios: el servidor los rechazó (${status}).""";

  /// ```dart
  /// "No se pudo guardar «${name}». El servidor respondió: ${reason}"
  /// ```
  String refusedNamedSaying(String name, String reason) =>
      """No se pudo guardar «${name}». El servidor respondió: ${reason}""";

  /// ```dart
  /// "No se pudo guardar un cambio. El servidor respondió: ${reason}"
  /// ```
  String refusedOneSaying(String reason) =>
      """No se pudo guardar un cambio. El servidor respondió: ${reason}""";

  /// ```dart
  /// "No se pudieron guardar ${count} cambios. El servidor respondió: ${reason}"
  /// ```
  String refusedManySaying(int count, String reason) =>
      """No se pudieron guardar ${count} cambios. El servidor respondió: ${reason}""";

  /// ```dart
  /// "No se pudo guardar «${name}»: el servidor siguió fallando."
  /// ```
  String failedNamed(String name) =>
      """No se pudo guardar «${name}»: el servidor siguió fallando.""";

  /// ```dart
  /// "No se pudo guardar un cambio: el servidor siguió fallando."
  /// ```
  String get failedOne =>
      """No se pudo guardar un cambio: el servidor siguió fallando.""";

  /// ```dart
  /// "No se pudieron guardar ${count} cambios: el servidor siguió fallando."
  /// ```
  String failedMany(int count) =>
      """No se pudieron guardar ${count} cambios: el servidor siguió fallando.""";

  /// ```dart
  /// "Reintentar"
  /// ```
  String get retry => """Reintentar""";
}

class WearMessagesEs extends WearMessages {
  final MessagesEs _parent;
  const WearMessagesEs(this._parent) : super(_parent);

  /// ```dart
  /// "Sesión iniciada como ${name}"
  /// ```
  String signedInAs(String name) => """Sesión iniciada como ${name}""";

  /// ```dart
  /// "Inicia sesión en tu teléfono"
  /// ```
  String get notSignedIn => """Inicia sesión en tu teléfono""";

  /// ```dart
  /// "Cuenta"
  /// ```
  String get account => """Cuenta""";

  /// ```dart
  /// "Abrir en el teléfono"
  /// ```
  String get openOnPhone => """Abrir en el teléfono""";

  /// ```dart
  /// "Mira tu teléfono"
  /// ```
  String get openedOnPhone => """Mira tu teléfono""";

  /// ```dart
  /// "No se pudo contactar con tu teléfono"
  /// ```
  String get openOnPhoneFailed => """No se pudo contactar con tu teléfono""";

  /// ```dart
  /// "$count en espera"
  /// ```
  String queued(int count) => """$count en espera""";

  /// ```dart
  /// "Configurar Jukebox"
  /// ```
  String get setupTitle => """Configurar Jukebox""";

  /// ```dart
  /// "Inicia sesión desde tu teléfono: aquí no hay que escribir nada."
  /// ```
  String get setupBody =>
      """Inicia sesión desde tu teléfono: aquí no hay que escribir nada.""";

  /// ```dart
  /// "Sin conexión al teléfono"
  /// ```
  String get setupNoLink => """Sin conexión al teléfono""";

  /// ```dart
  /// "Este reloj no alcanza ningún teléfono. Jukebox necesita uno para iniciar sesión."
  /// ```
  String get setupNoLinkBody =>
      """Este reloj no alcanza ningún teléfono. Jukebox necesita uno para iniciar sesión.""";

  /// ```dart
  /// "Conecta tu teléfono"
  /// ```
  String get setupNoPhone => """Conecta tu teléfono""";

  /// ```dart
  /// "Acerca tu teléfono y deja esta pantalla abierta."
  /// ```
  String get setupNoPhoneBody =>
      """Acerca tu teléfono y deja esta pantalla abierta.""";

  /// ```dart
  /// "Inicia sesión primero en tu teléfono"
  /// ```
  String get setupPhoneSignedOut => """Inicia sesión primero en tu teléfono""";

  /// ```dart
  /// "Tu teléfono aún no ha iniciado sesión en Jukebox."
  /// ```
  String get setupPhoneSignedOutBody =>
      """Tu teléfono aún no ha iniciado sesión en Jukebox.""";

  /// ```dart
  /// "Cargando tu biblioteca"
  /// ```
  String get setupSyncing => """Cargando tu biblioteca""";

  /// ```dart
  /// "Casi está."
  /// ```
  String get setupSyncingBody => """Casi está.""";

  /// ```dart
  /// "$count sin enviar"
  /// ```
  String signOutPending(int count) => """$count sin enviar""";

  /// ```dart
  /// "Enviar primero"
  /// ```
  String get signOutWait => """Enviar primero""";

  /// ```dart
  /// "Enviando…"
  /// ```
  String get signOutSending => """Enviando…""";

  /// ```dart
  /// "Cerrar sesión igualmente"
  /// ```
  String get signOutAnyway => """Cerrar sesión igualmente""";

  /// ```dart
  /// "¿Cerrar sesión?"
  /// ```
  String get signOutTitle => """¿Cerrar sesión?""";

  /// ```dart
  /// "Este reloj cerrará sesión. Tu teléfono seguirá con la sesión iniciada."
  /// ```
  String get signOutBody =>
      """Este reloj cerrará sesión. Tu teléfono seguirá con la sesión iniciada.""";

  /// ```dart
  /// "Ajustes"
  /// ```
  String get settings => """Ajustes""";

  /// ```dart
  /// "Actualizar"
  /// ```
  String get refreshInterval => """Actualizar""";

  /// ```dart
  /// "Desactivado"
  /// ```
  String get refreshOff => """Desactivado""";

  /// ```dart
  /// "$count segundos"
  /// ```
  String refreshSeconds(int count) => """$count segundos""";

  /// ```dart
  /// "$count minutos"
  /// ```
  String refreshMinutes(int count) => """$count minutos""";

  /// ```dart
  /// "Todo guardado"
  /// ```
  String get allSaved => """Todo guardado""";

  /// ```dart
  /// "sincronizado ${when}"
  /// ```
  String syncedAgo(String when) => """sincronizado ${when}""";

  /// ```dart
  /// "ahora mismo"
  /// ```
  String get agoJustNow => """ahora mismo""";

  /// ```dart
  /// "hace $count min"
  /// ```
  String agoMinutes(int count) => """hace $count min""";

  /// ```dart
  /// "hace $count h"
  /// ```
  String agoHours(int count) => """hace $count h""";

  /// ```dart
  /// "hace $count d"
  /// ```
  String agoDays(int count) => """hace $count d""";

  /// ```dart
  /// "Configurar de nuevo"
  /// ```
  String get setUpAgain => """Configurar de nuevo""";

  /// ```dart
  /// "Tu teléfono debe volver a iniciar sesión en este reloj."
  /// ```
  String get sessionExpiredShort =>
      """Tu teléfono debe volver a iniciar sesión en este reloj.""";

  /// ```dart
  /// "Necesita conexión"
  /// ```
  String get needsConnection => """Necesita conexión""";

  /// ```dart
  /// "El servidor necesita Wi-Fi"
  /// ```
  String get needsWifi => """El servidor necesita Wi-Fi""";

  /// ```dart
  /// "Corona"
  /// ```
  String get crown => """Corona""";

  /// ```dart
  /// "Desplazar la lista"
  /// ```
  String get crownScrollsList => """Desplazar la lista""";

  /// ```dart
  /// "Cambiar de página"
  /// ```
  String get crownTurnsPages => """Cambiar de página""";

  /// ```dart
  /// "Iniciar sesión con QR"
  /// ```
  String get qrSignIn => """Iniciar sesión con QR""";

  /// ```dart
  /// "Tu servidor"
  /// ```
  String get qrServer => """Tu servidor""";

  /// ```dart
  /// "Mostrar código"
  /// ```
  String get qrShowCode => """Mostrar código""";

  /// ```dart
  /// "No se pudo contactar con ese servidor"
  /// ```
  String get qrUnreachable => """No se pudo contactar con ese servidor""";

  /// ```dart
  /// "El código ha caducado"
  /// ```
  String get qrExpired => """El código ha caducado""";

  /// ```dart
  /// "No se pudo guardar el inicio de sesión en este reloj"
  /// ```
  String get qrNotSaved =>
      """No se pudo guardar el inicio de sesión en este reloj""";

  /// ```dart
  /// "Empezar de nuevo"
  /// ```
  String get qrStartOver => """Empezar de nuevo""";

  /// ```dart
  /// "${host} envía un certificado que este reloj no puede verificar. Confía en él solo si la huella es la que esperas."
  /// ```
  String certUntrustedBody(String host) =>
      """${host} envía un certificado que este reloj no puede verificar. Confía en él solo si la huella es la que esperas.""";

  /// ```dart
  /// "Servidor sin verificar"
  /// ```
  String get certUntrustedShort => """Servidor sin verificar""";

  /// ```dart
  /// "Dirección del servidor cambiada"
  /// ```
  String get serverMovedShort => """Dirección del servidor cambiada""";

  /// ```dart
  /// "Confiar en el certificado"
  /// ```
  String get trustCertificate => """Confiar en el certificado""";

  /// ```dart
  /// "Confiar"
  /// ```
  String get certTrust => """Confiar""";

  /// ```dart
  /// "No se pudo leer el certificado del servidor"
  /// ```
  String get certUnreadable =>
      """No se pudo leer el certificado del servidor""";

  /// ```dart
  /// "Notificaciones"
  /// ```
  String get notifications => """Notificaciones""";

  /// ```dart
  /// "Permitidas"
  /// ```
  String get notificationsAllowed => """Permitidas""";

  /// ```dart
  /// "Bloqueadas"
  /// ```
  String get notificationsBlocked => """Bloqueadas""";

  /// ```dart
  /// "Seguir al teléfono"
  /// ```
  String get followPhone => """Seguir al teléfono""";

  /// ```dart
  /// "Color de acento"
  /// ```
  String get accent => """Color de acento""";

  /// ```dart
  /// "Tu color de Nextcloud"
  /// ```
  String get accentServer => """Tu color de Nextcloud""";

  /// ```dart
  /// "Color de Jukebox"
  /// ```
  String get accentApp => """Color de Jukebox""";

  /// ```dart
  /// "Inicio"
  /// ```
  String get home => """Inicio""";

  /// ```dart
  /// "Nada que mostrar"
  /// ```
  String get homeEmpty => """Nada que mostrar""";
}

class WatchMessagesEs extends WatchMessages {
  final MessagesEs _parent;
  const WatchMessagesEs(this._parent) : super(_parent);

  /// ```dart
  /// "Reloj"
  /// ```
  String get title => """Reloj""";

  /// ```dart
  /// "${name} quiere iniciar sesión"
  /// ```
  String requestTitle(String name) => """${name} quiere iniciar sesión""";

  /// ```dart
  /// "Usará tu cuenta ${account} en ${server}."
  /// ```
  String requestBody(String account, String server) =>
      """Usará tu cuenta ${account} en ${server}.""";

  /// ```dart
  /// "Permítelo solo si el reloj es tuyo. Tendrá el mismo acceso a tu cuenta que este teléfono."
  /// ```
  String get requestWarning =>
      """Permítelo solo si el reloj es tuyo. Tendrá el mismo acceso a tu cuenta que este teléfono.""";

  /// ```dart
  /// "Permitir"
  /// ```
  String get allow => """Permitir""";

  /// ```dart
  /// "Denegar"
  /// ```
  String get deny => """Denegar""";

  /// ```dart
  /// "Iniciando sesión en tu reloj"
  /// ```
  String get transferring => """Iniciando sesión en tu reloj""";

  /// ```dart
  /// "Deja esta pantalla abierta hasta que termine."
  /// ```
  String get transferringBody =>
      """Deja esta pantalla abierta hasta que termine.""";

  /// ```dart
  /// "Tu reloj ha iniciado sesión"
  /// ```
  String get pairedSnack => """Tu reloj ha iniciado sesión""";

  /// ```dart
  /// "No se pudo contactar con tu reloj"
  /// ```
  String get pairFailedSnack => """No se pudo contactar con tu reloj""";

  /// ```dart
  /// "Abre Jukebox en tu reloj y toca Abrir en el teléfono. La solicitud aparecerá aquí."
  /// ```
  String get waitingBody =>
      """Abre Jukebox en tu reloj y toca Abrir en el teléfono. La solicitud aparecerá aquí.""";

  /// ```dart
  /// "Tu reloj tiene sesión iniciada y se mantiene al día con este teléfono."
  /// ```
  String get pairedBody =>
      """Tu reloj tiene sesión iniciada y se mantiene al día con este teléfono.""";

  /// ```dart
  /// "Sesión iniciada"
  /// ```
  String get pairedStatus => """Sesión iniciada""";

  /// ```dart
  /// "Tu reloj"
  /// ```
  String get unnamedWatch => """Tu reloj""";

  /// ```dart
  /// "Desvincular reloj"
  /// ```
  String get unpair => """Desvincular reloj""";

  /// ```dart
  /// "Cerrar la sesión de este reloj y dejar de sincronizar con él"
  /// ```
  String get unpairSubtitle =>
      """Cerrar la sesión de este reloj y dejar de sincronizar con él""";

  /// ```dart
  /// "¿Desvincular este reloj?"
  /// ```
  String get unpairTitle => """¿Desvincular este reloj?""";

  /// ```dart
  /// "El reloj cerrará sesión y olvidará tu cuenta. Puedes volver a configurarlo cuando quieras."
  /// ```
  String get unpairBody =>
      """El reloj cerrará sesión y olvidará tu cuenta. Puedes volver a configurarlo cuando quieras.""";
}

Map<String, String> get messagesEsMap => {
  """common.appTitle""": """Jukebox""",
  """common.add""": """Añadir""",
  """common.cancel""": """Cancelar""",
  """common.retry""": """Reintentar""",
  """common.refresh""": """Actualizar""",
  """common.logout""": """Cerrar sesión""",
  """common.copy""": """Copiar""",
  """common.copied""": """Copiado""",
  """common.closeDialog""": """Listo""",
  """common.dismiss""": """Descartar""",
  """common.selectAll""": """Seleccionar todo""",
  """common.clearSelection""": """Borrar selección""",
  """common.search""": """Buscar""",
  """common.clear""": """Borrar""",
  """common.more""": """Más""",
  """common.sort""": """Ordenar""",
  """common.sortName""": """Nombre""",
  """common.sortTitle""": """Título""",
  """common.sortArtist""": """Artista""",
  """common.sortAuthor""": """Autor""",
  """common.sortChannel""": """Canal""",
  """common.sortCountry""": """País""",
  """common.sortNewest""": """Más recientes primero""",
  """common.sortMostSongs""": """Más canciones""",
  """common.sortMostItems""": """Más elementos""",
  """common.sortRecentlyAdded""": """Añadidos recientemente""",
  """common.sortRecentlyChanged""": """Modificados recientemente""",
  """common.sortYear""": """Año""",
  """common.permissionDenied""": """No tienes permiso para hacer eso""",
  """common.sessionExpiredTitle""": """Sesión caducada""",
  """common.sessionExpiredBody""":
      """El servidor ya no acepta tu inicio de sesión. Tus datos siguen aquí, y cualquier cambio esperará hasta que vuelvas a iniciar sesión.""",
  """common.signInAgain""": """Iniciar sesión de nuevo""",
  """common.serverMovedTitle""": """La dirección del servidor ha cambiado""",
  """common.serverMovedUnknownBody""":
      """Tu servidor envía los cambios a otra dirección, así que no se pueden guardar. Esperan aquí hasta que vuelvas a iniciar sesión con la dirección actual del servidor.""",
  """common.useNewAddress""": """Usar la nueva dirección""",
  """common.undo""": """Deshacer""",
  """common.searchHint""": """Escribe para filtrar...""",
  """common.clearSearch""": """Borrar búsqueda""",
  """login.connectToNextcloud""": """Conéctate a tu instancia de Nextcloud""",
  """login.serverUrl""": """URL del servidor""",
  """login.serverUrlHint""": """cloud.example.com""",
  """login.connect""": """Conectar""",
  """login.waitingForAuth""": """Esperando autenticación...
Por favor, completa el inicio de sesión en tu navegador.""",
  """login.couldNotConnect""":
      """No se pudo conectar al servidor. Por favor, verifica la URL.""",
  """login.loginFailed""":
      """Inicio de sesión fallido. Por favor, inténtalo de nuevo.""",
  """login.seeDetails""": """Ver detalles""",
  """login.errorDetailsTitle""": """Detalles del error""",
  """login.untrustedCertTitle""": """Certificado no confiable""",
  """login.untrustedCertWarning""":
      """Confía en este certificado solo si reconoces la huella digital. Confiar en un certificado inesperado puede permitir que un atacante lea tu tráfico.""",
  """login.trustCertificate""": """Confiar en el certificado""",
  """login.certFingerprint""": """Huella SHA-256""",
  """login.certSubject""": """Sujeto""",
  """login.certIssuer""": """Emisor""",
  """login.certValidity""": """Válido""",
  """login.useAppPassword""":
      """Iniciar sesión con una contraseña de aplicación""",
  """login.useBrowserLogin""": """Iniciar sesión con el navegador""",
  """login.username""": """Nombre de usuario""",
  """login.appPassword""": """Contraseña de aplicación""",
  """login.appPasswordHelp""":
      """Crea una contraseña de aplicación en Nextcloud en Ajustes → Seguridad → Dispositivos y sesiones. Úsala si el inicio de sesión del navegador no se abre o tu servidor usa un certificado autofirmado.""",
  """login.appPasswordMissing""":
      """Introduce tu nombre de usuario y tu contraseña de aplicación.""",
  """login.signIn""": """Iniciar sesión""",
  """login.couldNotReachServer""":
      """No se pudo conectar con el servidor. Comprueba la dirección y tu conexión de red o VPN.""",
  """login.connectionTimeout""":
      """El servidor tardó demasiado en responder. Comprueba tu conexión de red o VPN e inténtalo de nuevo.""",
  """login.couldNotSaveSignIn""":
      """Has iniciado sesión, pero este dispositivo no pudo guardarla. Borra el almacenamiento de Jukebox en los ajustes del dispositivo y vuelve a iniciar sesión.""",
  """login.certProbeFailed""":
      """No se pudo leer el certificado del servidor para verificarlo. La conexión puede ser inestable o el servidor no estar disponible.""",
  """home.serverAppMissingTitle""": """Jukebox no está instalado""",
  """home.serverAppMissingBody""":
      """Esta app es un cliente para la app Jukebox en Nextcloud. Parece que Jukebox aún no está instalado en tu servidor. Pide a tu administrador que lo instale desde la tienda de apps de Nextcloud, o instálalo tú mismo si tienes acceso de administrador.""",
  """home.openAppStore""": """Abrir apps de Nextcloud""",
  """home.learnMore""": """Más información""",
  """home.serverAppOutdatedTitle""": """Jukebox necesita una actualización""",
  """nav.podcasts""": """Pódcasts""",
  """nav.audiobooks""": """Audiolibros""",
  """nav.music""": """Música""",
  """nav.videos""": """Vídeos""",
  """nav.radio""": """Radio""",
  """nav.playlists""": """Listas""",
  """podcasts.continueListening""": """Seguir escuchando""",
  """podcasts.subscriptions""": """Suscripciones""",
  """podcasts.emptyTitle""": """Aún no hay pódcasts""",
  """podcasts.emptyBody""":
      """Los pódcasts a los que te suscribas en Jukebox en Nextcloud aparecen aquí.""",
  """podcasts.loadFailed""": """No se pudieron cargar tus pódcasts""",
  """podcasts.episodesLoadFailed""": """No se pudieron cargar los episodios""",
  """podcasts.showAsGrid""": """Ver como cuadrícula""",
  """podcasts.showAsList""": """Ver como lista""",
  """podcasts.favorite""": """Favorito""",
  """podcasts.played""": """Escuchado""",
  """podcasts.downloaded""": """Guardado en el servidor""",
  """podcasts.durationUnderMinute""": """Menos de un minuto""",
  """podcasts.newestFirst""": """Más recientes primero""",
  """podcasts.oldestFirst""": """Más antiguos primero""",
  """podcasts.hidePlayed""": """Ocultar episodios escuchados""",
  """podcasts.noEpisodes""": """Aún no hay episodios""",
  """podcasts.allEpisodesPlayed""": """Has escuchado todos los episodios""",
  """podcasts.showMore""": """Ver más""",
  """podcasts.showLess""": """Ver menos""",
  """podcasts.showNotes""": """Notas del episodio""",
  """podcasts.noShowNotes""": """Este episodio no tiene notas.""",
  """podcasts.notesLoadFailed""": """No se pudieron cargar las notas""",
  """podcasts.settingFailed""": """No se pudo guardar el ajuste""",
  """podcasts.untitledEpisode""": """Episodio sin título""",
  """podcasts.markPlayed""": """Marcar como escuchado""",
  """podcasts.markPlayedUpToHere""": """Marcar como escuchado hasta aquí""",
  """podcasts.markUnplayed""": """Marcar como no escuchado""",
  """audiobooks.continueListening""": """Seguir escuchando""",
  """audiobooks.library""": """Biblioteca""",
  """audiobooks.emptyTitle""": """Aún no hay audiolibros""",
  """audiobooks.emptyBody""":
      """Los audiolibros de las carpetas que Jukebox analiza en Nextcloud aparecen aquí.""",
  """audiobooks.loadFailed""": """No se pudieron cargar tus audiolibros""",
  """audiobooks.bookLoadFailed""": """No se pudo cargar este audiolibro""",
  """audiobooks.sortRecentlyListened""": """Escuchados recientemente""",
  """audiobooks.sortTitle""": """Título""",
  """audiobooks.sortAuthor""": """Autor""",
  """audiobooks.sortRecentlyAdded""": """Añadidos recientemente""",
  """audiobooks.bySeries""": """Series""",
  """audiobooks.author""": """Autor""",
  """audiobooks.allAuthors""": """Todos los autores""",
  """audiobooks.noSeries""": """Sin serie""",
  """audiobooks.play""": """Reproducir""",
  """audiobooks.continueBook""": """Continuar""",
  """audiobooks.listenAgain""": """Volver a escuchar""",
  """audiobooks.finished""": """Terminado""",
  """audiobooks.listened""": """Escuchado""",
  """audiobooks.currentChapter""": """Vas por aquí""",
  """audiobooks.bookmarks""": """Marcadores""",
  """audiobooks.noBookmarks""": """No hay marcadores en este libro.""",
  """audiobooks.chapters""": """Capítulos""",
  """audiobooks.showBookTime""": """Mostrar el tiempo de todo el libro""",
  """audiobooks.showChapterTime""": """Mostrar el tiempo de este capítulo""",
  """audiobooks.addBookmark""": """Marcar este punto""",
  """audiobooks.bookmarkNote""": """Nota""",
  """audiobooks.bookmarkNoteHint""": """Opcional""",
  """audiobooks.saveBookmark""": """Añadir marcador""",
  """audiobooks.bookmarkAdded""": """Marcador añadido""",
  """audiobooks.editNote""": """Editar nota""",
  """audiobooks.saveNote""": """Guardar""",
  """audiobooks.deleteBookmark""": """Eliminar marcador""",
  """audiobooks.bookmarkDeleted""": """Marcador eliminado""",
  """audiobooks.markListened""": """Marcar como escuchado""",
  """audiobooks.markNotListened""": """Marcar como no escuchado""",
  """audiobooks.markListenedUpToHere""": """Marcar como escuchado hasta aquí""",
  """music.albums""": """Álbumes""",
  """music.artists""": """Artistas""",
  """music.tracks""": """Canciones""",
  """music.genres""": """Géneros""",
  """music.emptyTitle""": """Aún no hay música""",
  """music.emptyBody""":
      """La música de las carpetas que Jukebox analiza en Nextcloud aparece aquí.""",
  """music.loadFailed""": """No se pudo cargar tu música""",
  """music.albumLoadFailed""": """No se pudo cargar este álbum""",
  """music.artistLoadFailed""": """No se pudo cargar este artista""",
  """music.genreLoadFailed""": """No se pudo cargar este género""",
  """music.sortTitle""": """Título""",
  """music.sortArtist""": """Artista""",
  """music.sortAlbum""": """Álbum""",
  """music.sortYear""": """Año""",
  """music.sortRecentlyAdded""": """Añadidos recientemente""",
  """music.showAsGrid""": """Ver como cuadrícula""",
  """music.showAsList""": """Ver como lista""",
  """music.unknownAlbum""": """Álbum desconocido""",
  """music.unknownArtist""": """Artista desconocido""",
  """music.untitledTrack""": """Sin título""",
  """radio.favorites""": """Favoritas""",
  """radio.stations""": """Tus emisoras""",
  """radio.emptyTitle""": """Aún no hay emisoras""",
  """radio.emptyBody""":
      """Encuentra emisoras de radio de todo el mundo y guarda aquí las que te gusten.""",
  """radio.loadFailed""": """No se pudieron cargar tus emisoras de radio""",
  """radio.search""": """Buscar emisoras""",
  """radio.searchFailed""": """No se pudieron buscar emisoras""",
  """radio.noResults""": """Ninguna emisora coincide""",
  """radio.saved""": """Guardada""",
  """radio.save""": """Guardar""",
  """radio.saveStation""": """Guardar emisora""",
  """radio.nowPlaying""": """Sonando ahora""",
  """radio.genres""": """Géneros""",
  """radio.popularNearby""": """Populares cerca de ti""",
  """radio.popularWorldwide""": """Emisoras populares""",
  """radio.popularFailed""": """No se pudieron cargar las emisoras populares""",
  """radio.results""": """Emisoras""",
  """radio.genrePop""": """Pop""",
  """radio.genreRock""": """Rock""",
  """radio.genreJazz""": """Jazz""",
  """radio.genreClassical""": """Clásica""",
  """radio.genreNews""": """Noticias""",
  """radio.genreTalk""": """Tertulia""",
  """radio.genreElectronic""": """Electrónica""",
  """radio.genreHipHop""": """Hip hop""",
  """radio.genreCountry""": """Country""",
  """radio.genreOldies""": """Oldies""",
  """radio.genreAmbient""": """Ambient""",
  """radio.genreChillout""": """Chillout""",
  """radio.remove""": """Quitar emisora""",
  """radio.favorite""": """Añadir a favoritas""",
  """radio.unfavorite""": """Quitar de favoritas""",
  """radio.favoriteFailed""": """No se pudieron actualizar tus favoritas""",
  """radio.untitled""": """Emisora sin nombre""",
  """radio.showAsGrid""": """Ver como cuadrícula""",
  """radio.showAsList""": """Ver como lista""",
  """videos.continueWatching""": """Seguir viendo""",
  """videos.shows""": """Series""",
  """videos.otherVideos""": """Otros vídeos""",
  """videos.emptyTitle""": """Aún no hay vídeos""",
  """videos.emptyBody""":
      """Los vídeos de tus archivos de Nextcloud aparecen aquí en cuanto Jukebox los encuentra.""",
  """videos.loadFailed""": """No se pudieron cargar tus vídeos""",
  """videos.seriesLoadFailed""": """No se pudo cargar esta serie""",
  """videos.playFailed""": """No se pudo reproducir este vídeo""",
  """videos.specials""": """Especiales""",
  """videos.playSeason""": """Reproducir temporada""",
  """videos.playAll""": """Reproducir todo""",
  """videos.watched""": """Visto""",
  """videos.fullscreen""": """Pantalla completa""",
  """videos.exitFullscreen""": """Salir de pantalla completa""",
  """videos.subtitles""": """Subtítulos""",
  """videos.subtitlesOff""": """Desactivados""",
  """videos.tabVideos""": """Vídeos""",
  """videos.tabYouTube""": """YouTube""",
  """youtube.allVideos""": """Todos los vídeos""",
  """youtube.emptyTitle""": """Aún no hay vídeos de YouTube""",
  """youtube.emptyBody""":
      """Pega un enlace a un vídeo de YouTube para añadirlo, o a un canal para seguirlo y recibir sus vídeos nuevos. Se reproducen aquí, en el propio reproductor de YouTube.""",
  """youtube.loadFailed""": """No se pudieron cargar tus vídeos de YouTube""",
  """youtube.newBadge""": """Nuevo""",
  """youtube.channels""": """Canales""",
  """youtube.noChannelsTitle""": """Aún no hay canales""",
  """youtube.noChannelsBody""":
      """Añade el enlace de un canal para seguirlo y recibir sus vídeos nuevos.""",
  """youtube.add""": """Añadir un vídeo o canal""",
  """youtube.linkLabel""": """Enlace a un vídeo o canal de YouTube""",
  """youtube.linkHint""": """https://www.youtube.com/…""",
  """youtube.addVideo""": """Añadir vídeo""",
  """youtube.followChannel""": """Seguir canal""",
  """youtube.addFailed""": """No se pudo añadir el vídeo""",
  """youtube.followFailed""": """No se pudo seguir el canal""",
  """youtube.notYouTube""":
      """Eso no es un enlace a un vídeo o canal de YouTube""",
  """youtube.checkChannels""": """Buscar vídeos nuevos en los canales""",
  """youtube.noNewVideos""": """No hay vídeos nuevos""",
  """youtube.checkFailed""": """No se pudieron revisar los canales""",
  """youtube.notify""": """Avisar de vídeos nuevos""",
  """youtube.notifyFailed""":
      """No se pudieron cambiar los avisos de este canal""",
  """youtube.unfollow""": """Dejar de seguir""",
  """youtube.unfollowBody""":
      """Sus vídeos también se van, salvo los que están en una lista.""",
  """youtube.unfollowFailed""": """No se pudo dejar de seguir el canal""",
  """youtube.openOnYouTube""": """Abrir en YouTube""",
  """youtube.remove""": """Quitar""",
  """youtube.removeFailed""": """No se pudo quitar el vídeo""",
  """youtube.notDownloadable""":
      """Los vídeos de YouTube no se pueden descargar""",
  """youtube.opensInBrowser""":
      """En este ordenador, los vídeos de YouTube se abren en tu navegador""",
  """youtube.about""": """YouTube en Jukebox""",
  """youtube.aboutPlayer""":
      """Los vídeos se reproducen en el propio reproductor de YouTube, con sus controles. Se pausan al salir de la app y no se pueden descargar ni enviar a otro dispositivo.""",
  """youtube.aboutPip""":
      """Al salir de la app, el vídeo sigue en imagen en imagen.""",
  """youtube.aboutNoPip""":
      """En iPhone y iPad, los vídeos de YouTube no tienen imagen en imagen.""",
  """youtube.aboutBrowser""":
      """En este ordenador, los vídeos de YouTube se abren en tu navegador.""",
  """youtube.errorInvalid""": """Este no es un vídeo de YouTube válido""",
  """youtube.errorPlayer""":
      """El reproductor de YouTube no puede reproducir este vídeo aquí""",
  """youtube.errorGone""": """Este vídeo es privado o ya no está en YouTube""",
  """youtube.errorEmbedding""":
      """Este vídeo no se puede reproducir fuera de YouTube""",
  """youtube.errorOther""": """YouTube no pudo reproducir este vídeo""",
  """youtube.closePlayer""": """Cerrar el vídeo""",
  """playlists.yours""": """Tus listas""",
  """playlists.sharedWithYou""": """Compartidas contigo""",
  """playlists.emptyTitle""": """Aún no hay listas""",
  """playlists.emptyBody""":
      """Crea una aquí o usa «Añadir a una lista…» en una canción, un álbum, un episodio o un capítulo de audiolibro.""",
  """playlists.loadFailed""": """No se pudieron cargar tus listas""",
  """playlists.playlistLoadFailed""": """No se pudo cargar esta lista""",
  """playlists.newPlaylist""": """Nueva lista""",
  """playlists.name""": """Nombre""",
  """playlists.create""": """Crear""",
  """playlists.rename""": """Cambiar nombre""",
  """playlists.renameTitle""": """Cambiar nombre de la lista""",
  """playlists.editDescription""": """Editar descripción""",
  """playlists.description""": """Descripción""",
  """playlists.save""": """Guardar""",
  """playlists.delete""": """Eliminar lista""",
  """playlists.deleteBody""": """Lo que contiene se queda en tu biblioteca.""",
  """playlists.deleteConfirm""": """Eliminar""",
  """playlists.smart""": """Lista inteligente""",
  """playlists.smartNote""":
      """Sus reglas eligen lo que contiene. Edita las reglas en la web.""",
  """playlists.readOnly""": """Solo quien la creó puede cambiarla.""",
  """playlists.continuePlaying""": """Continuar""",
  """playlists.fromStart""": """Desde el principio""",
  """playlists.nothingHere""": """Aún no hay nada aquí""",
  """playlists.nothingHereBody""":
      """Usa «Añadir a una lista…» en una canción, un álbum, un episodio o un capítulo de audiolibro.""",
  """playlists.nothingPlayable""":
      """Nada de esta lista se reproduce en la app""",
  """playlists.playsOnWeb""": """Se reproduce en la web""",
  """playlists.unavailable""": """Ya no está disponible""",
  """playlists.kindTrack""": """Canción""",
  """playlists.kindEpisode""": """Episodio de pódcast""",
  """playlists.kindVideo""": """Vídeo""",
  """playlists.kindYouTube""": """YouTube""",
  """playlists.kindRadio""": """Emisora de radio""",
  """playlists.kindChapter""": """Capítulo de audiolibro""",
  """playlists.addToPlaylist""": """Añadir a una lista…""",
  """playlists.noPlaylists""": """No tienes listas a las que añadir.""",
  """playlists.nothingAdded""": """No se pudo añadir nada""",
  """playlists.addFailed""": """No se pudo añadir a la lista""",
  """playlists.createFailed""": """No se pudo crear la lista""",
  """playlists.saveFailed""": """No se pudo guardar la lista""",
  """playlists.deleteFailed""": """No se pudo eliminar la lista""",
  """playlists.remove""": """Quitar de la lista""",
  """playlists.removed""": """Quitado de la lista""",
  """playlists.removeFailed""": """No se pudo quitar""",
  """playlists.moveFailed""": """No se pudo mover""",
  """playlists.dragToReorder""": """Arrastra para reordenar""",
  """player.notificationChannel""": """Reproducción""",
  """player.nowPlaying""": """Reproduciendo ahora""",
  """player.miniPlayer""": """Reproductor""",
  """player.playing""": """Reproduciendo""",
  """player.paused""": """En pausa""",
  """player.play""": """Reproducir""",
  """player.pause""": """Pausar""",
  """player.resume""": """Continuar""",
  """player.playNext""": """Reproducir a continuación""",
  """player.addToQueue""": """Añadir a la cola""",
  """player.playingNext""": """Se reproducirá a continuación""",
  """player.addedToQueue""": """Añadido a la cola""",
  """player.alreadyQueued""": """Ya está en la cola""",
  """player.details""": """Detalles""",
  """player.moreActions""": """Más acciones""",
  """player.previous""": """Anterior""",
  """player.next""": """Siguiente""",
  """player.volume""": """Volumen""",
  """player.mute""": """Silenciar""",
  """player.unmute""": """Activar sonido""",
  """player.speed""": """Velocidad de reproducción""",
  """player.sleepTimer""": """Temporizador de apagado""",
  """player.sleepEndOfEpisode""": """Al final del episodio""",
  """player.sleepEndOfChapter""": """Al final del capítulo""",
  """player.sleepEndOfEpisodeShort""": """Final""",
  """player.sleepOff""": """Desactivar""",
  """player.queue""": """Cola""",
  """player.info""": """Información""",
  """player.queueEmpty""": """No hay nada en la cola.""",
  """player.reorder""": """Reordenar""",
  """player.removeFromQueue""": """Quitar de la cola""",
  """player.close""": """Cerrar""",
  """player.resizePanel""": """Cambiar el tamaño del panel""",
  """player.playFailed""": """No se pudo reproducir este episodio""",
  """player.shuffle""": """Aleatorio""",
  """player.shuffleOn""": """Aleatorio activado""",
  """player.repeat""": """Repetir""",
  """player.repeatOn""": """Repetir activado""",
  """player.lyrics""": """Letra""",
  """player.lyricsNone""": """Esta canción no tiene letra""",
  """player.lyricsOffline""": """La letra necesita tu servidor""",
  """player.lyricsFollow""": """Seguir la letra""",
  """player.live""": """En directo""",
  """player.liveFailed""": """Se perdió la conexión con la emisora""",
  """cast.cast""": """Enviar""",
  """cast.pickerTitle""": """Enviar a un dispositivo""",
  """cast.searching""": """Buscando dispositivos en tu red…""",
  """cast.requirementsNoHost""":
      """El televisor o altavoz obtiene el audio directamente de tu servidor. Debe estar en la misma red que este dispositivo, y tu servidor debe ser accesible desde esa red.""",
  """cast.stopCasting""": """Dejar de enviar""",
  """cast.cantStart""": """No se puede empezar a enviar""",
  """cast.notForYouTube""": """Los vídeos de YouTube no se pueden enviar""",
  """cast.errorServerTooOld""":
      """Tu servidor Jukebox es demasiado antiguo para enviar. Actualiza Jukebox en tu servidor.""",
  """cast.errorLinkFailed""":
      """Tu servidor no dio un enlace para el televisor. Comprueba tu conexión e inténtalo de nuevo.""",
  """cast.errorReceiverFailedNoHost""":
      """El televisor no pudo reproducir el episodio. Probablemente no puede acceder a tu servidor desde su red.""",
  """cast.errorConnectFailedNoDevice""":
      """No se pudo conectar con el dispositivo.""",
  """cast.errorSessionDropped""":
      """Se perdió la conexión con el televisor. El episodio está en pausa en este dispositivo.""",
  """downloads.title""": """Descargas""",
  """downloads.download""": """Descargar""",
  """downloads.removeDownload""": """Quitar la descarga""",
  """downloads.cancelDownload""": """Cancelar la descarga""",
  """downloads.retryDownload""": """Volver a descargar""",
  """downloads.onDevice""": """Descargado""",
  """downloads.queued""": """Esperando para descargar""",
  """downloads.waitingForWifi""": """Esperando wifi""",
  """downloads.failed""": """No se pudo descargar""",
  """downloads.started""": """Descargando""",
  """downloads.removed""": """Descarga quitada""",
  """downloads.emptyTitle""": """No hay descargas""",
  """downloads.emptyBody""":
      """Descarga episodios y audiolibros para escucharlos sin conexión.""",
  """downloads.inProgress""": """Descargando""",
  """downloads.onThisDevice""": """En este dispositivo""",
  """downloads.deletePlayed""": """Borrar lo escuchado y terminado""",
  """downloads.deleteAll""": """Borrar todo""",
  """downloads.delete""": """Borrar""",
  """downloads.deleteOneTitle""": """¿Borrar esta descarga?""",
  """downloads.deleteOneBody""":
      """El episodio sigue en tu servidor y puedes volver a descargarlo.""",
  """downloads.deleteBookBody""":
      """El audiolibro sigue en tu servidor y puedes volver a descargarlo.""",
  """downloads.deletePlayedTitle""": """¿Borrar lo que ya terminaste?""",
  """downloads.deleteAllTitle""": """¿Borrar todas las descargas?""",
  """downloads.deleteAllBody""":
      """Se borran de este dispositivo todos los episodios y audiolibros descargados. Siguen en tu servidor.""",
  """downloads.nothingPlayed""":
      """No hay nada escuchado ni terminado que borrar""",
  """downloads.offlineDownloads""": """Tus descargas""",
  """downloads.overMobileData""": """Descargar con datos móviles""",
  """downloads.overMobileDataBody""":
      """Si está desactivado, las descargas esperan al wifi.""",
  """downloads.notificationRunning""":
      """Descargando para escuchar sin conexión""",
  """onboarding.next""": """Siguiente""",
  """onboarding.back""": """Atrás""",
  """onboarding.skip""": """Omitir""",
  """onboarding.welcomeUpdateTitle""": """Novedades""",
  """onboarding.dev.forceAllFeatures""": """Forzar todas las funciones""",
  """notificationsIntro.title""": """Mantente al día""",
  """notificationsIntro.body""":
      """Jukebox puede avisarte de la actividad de tu cuenta de Nextcloud. Las notificaciones se obtienen de tu propio servidor Nextcloud: nada pasa por Google ni por terceros.""",
  """notificationsIntro.bullet1""": """Avisos de actividad""",
  """notificationsIntro.bullet2""": """Obtenidas directamente de tu servidor""",
  """notificationsIntro.bullet3""": """Funciona incluso con la app cerrada""",
  """notificationsIntro.enableButton""": """Activar notificaciones""",
  """notificationsIntro.skipButton""": """Ahora no""",
  """notificationsIntro.permissionDeniedTitle""": """Permiso denegado""",
  """notificationsIntro.permissionDeniedBody""":
      """Puedes activar las notificaciones más tarde en los ajustes de la app. Si tu dispositivo las bloquea, primero deberás permitirlas en los ajustes del sistema.""",
  """notificationsIntro.ok""": """OK""",
  """about.title""": """Acerca de""",
  """about.developer""": """Desarrollador""",
  """about.whatsNew""": """Novedades""",
  """about.repository""": """Código fuente""",
  """about.nextcloudApp""": """App de Nextcloud""",
  """about.privacyPolicy""": """Política de privacidad""",
  """about.feedback""": """Comentarios y problemas""",
  """about.serverVersion""": """Servidor Nextcloud""",
  """about.jukeboxServerVersion""": """Jukebox en el servidor""",
  """about.versionUnknown""": """Desconocido""",
  """about.buyMeACoffee""": """Invítame a un café""",
  """settings.title""": """Ajustes de la app""",
  """settings.searchHint""": """Buscar en los ajustes""",
  """settings.searchEmpty""": """Ningún ajuste coincide con tu búsqueda.""",
  """settings.generalSection""": """General""",
  """settings.generalSectionBody""": """Idioma, tema y colores""",
  """settings.language""": """Idioma""",
  """settings.systemLanguage""": """Predeterminado del sistema""",
  """settings.theme""": """Tema""",
  """settings.themeNames.system""": """Predeterminado del sistema""",
  """settings.themeNames.light""": """Claro""",
  """settings.themeNames.dark""": """Oscuro""",
  """settings.useServerThemeColor""": """Usar el color del tema de Nextcloud""",
  """settings.useServerThemeColorBody""":
      """Colorea la aplicación con el color del tema de tu usuario de Nextcloud. Desactívalo para usar los colores propios de la aplicación.""",
  """settings.navigation""": """Navegación""",
  """settings.navigationBody""": """Qué secciones se muestran y en qué orden""",
  """settings.navigationHint""":
      """Arrastra para reordenar. La primera sección se abre al iniciar la aplicación.""",
  """settings.navigationLastSection""":
      """Al menos una sección sigue visible""",
  """settings.notificationsSection""": """Notificaciones""",
  """settings.notificationsSectionBody""":
      """Avisos y con qué frecuencia se busca actividad""",
  """settings.enableNotifications""": """Activar notificaciones""",
  """settings.enableNotificationsBody""":
      """Muestra avisos de la actividad de tu cuenta de Nextcloud.""",
  """settings.pollInterval""": """Buscar nueva actividad""",
  """settings.pollInterval15m""": """Cada 15 minutos""",
  """settings.pollInterval30m""": """Cada 30 minutos""",
  """settings.pollInterval1h""": """Cada hora""",
  """settings.pollInterval2h""": """Cada 2 horas""",
  """settings.pollInterval6h""": """Cada 6 horas""",
  """settings.permissionDenied""":
      """El permiso de notificaciones fue denegado. Actívalo en los ajustes del sistema.""",
  """settings.delivery""": """Entrega""",
  """settings.deliveryPolling""": """Comprobaciones periódicas""",
  """settings.deliveryUnifiedPush""": """UnifiedPush""",
  """settings.deliveryPollingBody""":
      """Jukebox comprueba periódicamente si hay actividad nueva en tu servidor.""",
  """settings.deliveryNoDistributor""":
      """No hay ningún distribuidor de UnifiedPush disponible. Jukebox comprobará periódicamente hasta que configures uno.""",
  """settings.deliveryServerUnsupported""":
      """Tu servidor no admite web push. Jukebox comprobará periódicamente en su lugar.""",
  """settings.deliveryFailed""":
      """No se pudo suscribir a las notificaciones push. Jukebox comprobará periódicamente en su lugar.""",
  """settings.noDistributorTitle""": """Instala un distribuidor""",
  """settings.noDistributorBody""":
      """UnifiedPush entrega las notificaciones mediante una app distribuidora aparte, como ntfy, NextPush o Sunup. Instala una y vuelve a elegir UnifiedPush.""",
  """settings.chooseDistributor""": """Elige un distribuidor""",
  """settings.learnMore""": """Más información""",
  """settings.serverNoWebPush""":
      """Tu servidor no admite web push. Necesita Nextcloud 34 o posterior, con web push permitido en Configuración de administración → Notificaciones.""",
  """settings.deliveryEnabled""":
      """Las notificaciones instantáneas están activadas.""",
  """settings.pushSetup""": """Configurar UnifiedPush""",
  """settings.pushSetupSubtitle""":
      """Qué necesitan las notificaciones instantáneas""",
  """settings.pushSetupStep1""":
      """Instala una app distribuidora de UnifiedPush, como ntfy, NextPush o Sunup.""",
  """settings.pushSetupStep2""":
      """Tu servidor necesita Nextcloud 34 o posterior, con web push permitido por un administrador en Configuración de administración → Notificaciones.""",
  """settings.pushSetupStep3""":
      """Elige UnifiedPush en Entrega y luego tu distribuidor.""",
  """settings.pushSetupNote""":
      """Jukebox sigue comprobando según la programación hasta que tu servidor confirme la suscripción.""",
  """settings.watchSubtitle""":
      """Vincula un reloj Wear OS e inicia sesión en él""",
  """settings.diagnostics.title""": """Registros de diagnóstico""",
  """settings.diagnostics.subtitle""":
      """Ver y compartir un registro anónimo para informar de errores""",
  """settings.diagnostics.body""":
      """Jukebox guarda en este dispositivo un registro breve de sus solicitudes, sincronizaciones y errores. Las direcciones de servidor, nombres de usuario, contraseñas y tokens se enmascaran, y el contenido de tu biblioteca nunca se registra. Compártelo cuando informes de un problema.""",
  """settings.diagnostics.thisDevice""": """Este dispositivo""",
  """settings.diagnostics.watch""": """Reloj""",
  """settings.diagnostics.problemsOnly""": """Solo problemas""",
  """settings.diagnostics.empty""": """Aún no hay nada registrado""",
  """settings.diagnostics.copied""": """Registro copiado""",
  """settings.diagnostics.share""": """Compartir""",
  """settings.diagnostics.shareFailed""":
      """No se pudo compartir el registro""",
  """settings.diagnostics.clearTitle""": """¿Borrar el registro?""",
  """settings.diagnostics.clearBody""":
      """Esto elimina todo lo registrado hasta ahora en este dispositivo.""",
  """settings.diagnostics.watchLoading""": """Consultando tu reloj…""",
  """settings.diagnostics.watchUnavailable""":
      """No se pudo contactar con tu reloj. Abre Jukebox en el reloj e inténtalo de nuevo.""",
  """notifications.title""": """Notificaciones""",
  """notifications.empty""": """No hay notificaciones nuevas.""",
  """notifications.failedToLoad""":
      """No se pudieron cargar las notificaciones.""",
  """notifications.dismissAll""": """Descartar todas""",
  """notifications.justNow""": """ahora mismo""",
  """notifications.dismissed""": """Notificación descartada""",
  """share.title""": """Compartir con Jukebox""",
  """share.subscribe""": """Suscribirse""",
  """share.save""": """Guardar en Jukebox""",
  """share.follow""": """Seguir canal""",
  """share.addToPlaylist""": """Añadir a la lista de reproducción""",
  """share.kindPodcast""": """Pódcast""",
  """share.kindYouTubeVideo""": """Vídeo de YouTube""",
  """share.kindYouTubeChannel""": """Canal de YouTube""",
  """share.kindYouTubePlaylist""": """Lista de YouTube""",
  """share.kindRadio""": """Emisión de radio""",
  """share.unsupported""": """Jukebox no puede usar este enlace""",
  """share.unsupportedHint""":
      """Comparte con Jukebox el feed de un pódcast, un vídeo o canal de YouTube, o una emisión de radio.""",
  """share.youtubePlaylistHint""":
      """Jukebox guarda vídeos y canales de YouTube, no listas. Comparte un vídeo de esta lista o su canal.""",
  """share.radioTitle""": """Añade esta emisora desde la búsqueda de Radio""",
  """share.radioHint""":
      """Jukebox añade las emisoras que encuentra en su directorio. Busca esta emisora en Radio en Jukebox en la web.""",
  """share.subscribed""": """Suscrito""",
  """share.alreadySubscribed""": """Ya estás suscrito""",
  """share.saved""": """Guardado en Jukebox""",
  """share.following""": """Sigues este canal""",
  """share.noPlaylists""": """No tienes listas a las que añadir.""",
  """share.needsServer""":
      """Esto necesita tu servidor. Comprueba tu conexión e inténtalo de nuevo.""",
  """share.failed""": """Algo ha fallado. Inténtalo de nuevo.""",
  """share.watch""": """Ver""",
  """search.title""": """Buscar""",
  """search.hint""": """Busca en tu biblioteca""",
  """search.kindMusic""": """Música""",
  """search.kindVideos""": """Vídeos""",
  """search.kindPodcasts""": """Pódcasts""",
  """search.kindAudiobooks""": """Audiolibros""",
  """search.kindRadio""": """Radio""",
  """search.groupTracks""": """Canciones""",
  """search.groupAlbums""": """Álbumes""",
  """search.groupArtists""": """Artistas""",
  """search.groupPodcasts""": """Pódcasts""",
  """search.groupEpisodes""": """Episodios de pódcast""",
  """search.groupAudiobooks""": """Audiolibros""",
  """search.groupVideos""": """Vídeos""",
  """search.groupStations""": """Emisoras de radio""",
  """search.typeMore""": """Escribe al menos dos caracteres para buscar.""",
  """search.failed""": """No se pudo buscar en tu biblioteca""",
  """search.recent""": """Búsquedas recientes""",
  """search.clearRecent""": """Borrar búsquedas recientes""",
  """search.forgetRecent""": """Quitar de las búsquedas recientes""",
  """search.openOnWeb""": """Abrir en la web""",
  """search.goToAlbum""": """Ir al álbum""",
  """search.trackFailed""": """No se encontró esta canción""",
  """sync.offline""": """Sin conexión""",
  """sync.syncing""": """Sincronizando cambios…""",
  """sync.synced""": """Todos los cambios guardados""",
  """sync.syncError""": """No se pudieron sincronizar los cambios""",
  """sync.failedOne""":
      """No se pudo guardar un cambio: el servidor siguió fallando.""",
  """sync.retry""": """Reintentar""",
  """wear.notSignedIn""": """Inicia sesión en tu teléfono""",
  """wear.account""": """Cuenta""",
  """wear.openOnPhone""": """Abrir en el teléfono""",
  """wear.openedOnPhone""": """Mira tu teléfono""",
  """wear.openOnPhoneFailed""": """No se pudo contactar con tu teléfono""",
  """wear.setupTitle""": """Configurar Jukebox""",
  """wear.setupBody""":
      """Inicia sesión desde tu teléfono: aquí no hay que escribir nada.""",
  """wear.setupNoLink""": """Sin conexión al teléfono""",
  """wear.setupNoLinkBody""":
      """Este reloj no alcanza ningún teléfono. Jukebox necesita uno para iniciar sesión.""",
  """wear.setupNoPhone""": """Conecta tu teléfono""",
  """wear.setupNoPhoneBody""":
      """Acerca tu teléfono y deja esta pantalla abierta.""",
  """wear.setupPhoneSignedOut""": """Inicia sesión primero en tu teléfono""",
  """wear.setupPhoneSignedOutBody""":
      """Tu teléfono aún no ha iniciado sesión en Jukebox.""",
  """wear.setupSyncing""": """Cargando tu biblioteca""",
  """wear.setupSyncingBody""": """Casi está.""",
  """wear.signOutWait""": """Enviar primero""",
  """wear.signOutSending""": """Enviando…""",
  """wear.signOutAnyway""": """Cerrar sesión igualmente""",
  """wear.signOutTitle""": """¿Cerrar sesión?""",
  """wear.signOutBody""":
      """Este reloj cerrará sesión. Tu teléfono seguirá con la sesión iniciada.""",
  """wear.settings""": """Ajustes""",
  """wear.refreshInterval""": """Actualizar""",
  """wear.refreshOff""": """Desactivado""",
  """wear.allSaved""": """Todo guardado""",
  """wear.agoJustNow""": """ahora mismo""",
  """wear.setUpAgain""": """Configurar de nuevo""",
  """wear.sessionExpiredShort""":
      """Tu teléfono debe volver a iniciar sesión en este reloj.""",
  """wear.needsConnection""": """Necesita conexión""",
  """wear.needsWifi""": """El servidor necesita Wi-Fi""",
  """wear.crown""": """Corona""",
  """wear.crownScrollsList""": """Desplazar la lista""",
  """wear.crownTurnsPages""": """Cambiar de página""",
  """wear.qrSignIn""": """Iniciar sesión con QR""",
  """wear.qrServer""": """Tu servidor""",
  """wear.qrShowCode""": """Mostrar código""",
  """wear.qrUnreachable""": """No se pudo contactar con ese servidor""",
  """wear.qrExpired""": """El código ha caducado""",
  """wear.qrNotSaved""":
      """No se pudo guardar el inicio de sesión en este reloj""",
  """wear.qrStartOver""": """Empezar de nuevo""",
  """wear.certUntrustedShort""": """Servidor sin verificar""",
  """wear.serverMovedShort""": """Dirección del servidor cambiada""",
  """wear.trustCertificate""": """Confiar en el certificado""",
  """wear.certTrust""": """Confiar""",
  """wear.certUnreadable""": """No se pudo leer el certificado del servidor""",
  """wear.notifications""": """Notificaciones""",
  """wear.notificationsAllowed""": """Permitidas""",
  """wear.notificationsBlocked""": """Bloqueadas""",
  """wear.followPhone""": """Seguir al teléfono""",
  """wear.accent""": """Color de acento""",
  """wear.accentServer""": """Tu color de Nextcloud""",
  """wear.accentApp""": """Color de Jukebox""",
  """wear.home""": """Inicio""",
  """wear.homeEmpty""": """Nada que mostrar""",
  """watch.title""": """Reloj""",
  """watch.requestWarning""":
      """Permítelo solo si el reloj es tuyo. Tendrá el mismo acceso a tu cuenta que este teléfono.""",
  """watch.allow""": """Permitir""",
  """watch.deny""": """Denegar""",
  """watch.transferring""": """Iniciando sesión en tu reloj""",
  """watch.transferringBody""":
      """Deja esta pantalla abierta hasta que termine.""",
  """watch.pairedSnack""": """Tu reloj ha iniciado sesión""",
  """watch.pairFailedSnack""": """No se pudo contactar con tu reloj""",
  """watch.waitingBody""":
      """Abre Jukebox en tu reloj y toca Abrir en el teléfono. La solicitud aparecerá aquí.""",
  """watch.pairedBody""":
      """Tu reloj tiene sesión iniciada y se mantiene al día con este teléfono.""",
  """watch.pairedStatus""": """Sesión iniciada""",
  """watch.unnamedWatch""": """Tu reloj""",
  """watch.unpair""": """Desvincular reloj""",
  """watch.unpairSubtitle""":
      """Cerrar la sesión de este reloj y dejar de sincronizar con él""",
  """watch.unpairTitle""": """¿Desvincular este reloj?""",
  """watch.unpairBody""":
      """El reloj cerrará sesión y olvidará tu cuenta. Puedes volver a configurarlo cuando quieras.""",
};
