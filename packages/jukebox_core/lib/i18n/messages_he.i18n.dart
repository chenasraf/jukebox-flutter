// GENERATED FILE, do not edit!
// ignore_for_file: annotate_overrides, non_constant_identifier_names, prefer_single_quotes, unused_element, unused_field, unnecessary_string_interpolations, unnecessary_brace_in_string_interps
import 'package:i18n/i18n.dart' as i18n;
import 'messages.i18n.dart';

String get _languageCode => 'he';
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

class MessagesHe extends Messages {
  const MessagesHe();
  String get locale => "he";
  String get languageCode => "he";
  CommonMessagesHe get common => CommonMessagesHe(this);
  LoginMessagesHe get login => LoginMessagesHe(this);
  HomeMessagesHe get home => HomeMessagesHe(this);
  NavMessagesHe get nav => NavMessagesHe(this);
  PodcastsMessagesHe get podcasts => PodcastsMessagesHe(this);
  AudiobooksMessagesHe get audiobooks => AudiobooksMessagesHe(this);
  MusicMessagesHe get music => MusicMessagesHe(this);
  RadioMessagesHe get radio => RadioMessagesHe(this);
  VideosMessagesHe get videos => VideosMessagesHe(this);
  YoutubeMessagesHe get youtube => YoutubeMessagesHe(this);
  PlaylistsMessagesHe get playlists => PlaylistsMessagesHe(this);
  PlayerMessagesHe get player => PlayerMessagesHe(this);
  CastMessagesHe get cast => CastMessagesHe(this);
  DownloadsMessagesHe get downloads => DownloadsMessagesHe(this);
  OnboardingMessagesHe get onboarding => OnboardingMessagesHe(this);
  NotificationsIntroMessagesHe get notificationsIntro =>
      NotificationsIntroMessagesHe(this);
  AboutMessagesHe get about => AboutMessagesHe(this);
  SettingsMessagesHe get settings => SettingsMessagesHe(this);
  NotificationsMessagesHe get notifications => NotificationsMessagesHe(this);
  ShareMessagesHe get share => ShareMessagesHe(this);
  SearchMessagesHe get search => SearchMessagesHe(this);
  SyncMessagesHe get sync => SyncMessagesHe(this);
  WearMessagesHe get wear => WearMessagesHe(this);
  WatchMessagesHe get watch => WatchMessagesHe(this);
}

class CommonMessagesHe extends CommonMessages {
  final MessagesHe _parent;
  const CommonMessagesHe(this._parent) : super(_parent);

  /// ```dart
  /// "Jukebox"
  /// ```
  String get appTitle => """Jukebox""";

  /// ```dart
  /// "הוספה"
  /// ```
  String get add => """הוספה""";

  /// ```dart
  /// "ביטול"
  /// ```
  String get cancel => """ביטול""";

  /// ```dart
  /// "נסה שוב"
  /// ```
  String get retry => """נסה שוב""";

  /// ```dart
  /// "רענון"
  /// ```
  String get refresh => """רענון""";

  /// ```dart
  /// "התנתקות"
  /// ```
  String get logout => """התנתקות""";

  /// ```dart
  /// "העתק"
  /// ```
  String get copy => """העתק""";

  /// ```dart
  /// "הועתק"
  /// ```
  String get copied => """הועתק""";

  /// ```dart
  /// "סיום"
  /// ```
  String get closeDialog => """סיום""";

  /// ```dart
  /// "סגור"
  /// ```
  String get dismiss => """סגור""";

  /// ```dart
  /// "בחר הכל"
  /// ```
  String get selectAll => """בחר הכל""";

  /// ```dart
  /// "נקה בחירה"
  /// ```
  String get clearSelection => """נקה בחירה""";

  /// ```dart
  /// "חיפוש"
  /// ```
  String get search => """חיפוש""";

  /// ```dart
  /// "נקה"
  /// ```
  String get clear => """נקה""";

  /// ```dart
  /// "עוד"
  /// ```
  String get more => """עוד""";

  /// ```dart
  /// "מיון"
  /// ```
  String get sort => """מיון""";

  /// ```dart
  /// "שם"
  /// ```
  String get sortName => """שם""";

  /// ```dart
  /// "כותרת"
  /// ```
  String get sortTitle => """כותרת""";

  /// ```dart
  /// "אמן"
  /// ```
  String get sortArtist => """אמן""";

  /// ```dart
  /// "מחבר"
  /// ```
  String get sortAuthor => """מחבר""";

  /// ```dart
  /// "ערוץ"
  /// ```
  String get sortChannel => """ערוץ""";

  /// ```dart
  /// "מדינה"
  /// ```
  String get sortCountry => """מדינה""";

  /// ```dart
  /// "החדשים ביותר קודם"
  /// ```
  String get sortNewest => """החדשים ביותר קודם""";

  /// ```dart
  /// "הכי הרבה שירים"
  /// ```
  String get sortMostSongs => """הכי הרבה שירים""";

  /// ```dart
  /// "הכי הרבה פריטים"
  /// ```
  String get sortMostItems => """הכי הרבה פריטים""";

  /// ```dart
  /// "נוספו לאחרונה"
  /// ```
  String get sortRecentlyAdded => """נוספו לאחרונה""";

  /// ```dart
  /// "שונו לאחרונה"
  /// ```
  String get sortRecentlyChanged => """שונו לאחרונה""";

  /// ```dart
  /// "שנה"
  /// ```
  String get sortYear => """שנה""";

  /// ```dart
  /// "אין לך הרשאה לבצע פעולה זו"
  /// ```
  String get permissionDenied => """אין לך הרשאה לבצע פעולה זו""";

  /// ```dart
  /// "ההתחברות פגה"
  /// ```
  String get sessionExpiredTitle => """ההתחברות פגה""";

  /// ```dart
  /// "השרת כבר לא מקבל את ההתחברות שלך. הנתונים שלך עדיין כאן, וכל שינוי ימתין עד שתתחבר מחדש."
  /// ```
  String get sessionExpiredBody =>
      """השרת כבר לא מקבל את ההתחברות שלך. הנתונים שלך עדיין כאן, וכל שינוי ימתין עד שתתחבר מחדש.""";

  /// ```dart
  /// "התחברות מחדש"
  /// ```
  String get signInAgain => """התחברות מחדש""";

  /// ```dart
  /// "כתובת השרת השתנתה"
  /// ```
  String get serverMovedTitle => """כתובת השרת השתנתה""";

  /// ```dart
  /// "השרת שלך עונה עכשיו בכתובת ${address}. השינויים שלך ממתינים כאן עד שהאפליקציה תשתמש בכתובת החדשה."
  /// ```
  String serverMovedBody(String address) =>
      """השרת שלך עונה עכשיו בכתובת ${address}. השינויים שלך ממתינים כאן עד שהאפליקציה תשתמש בכתובת החדשה.""";

  /// ```dart
  /// "השרת שלך מפנה שינויים לכתובת אחרת, ולכן אי אפשר לשמור אותם. הם ממתינים כאן עד להתחברות מחדש עם הכתובת הנוכחית של השרת."
  /// ```
  String get serverMovedUnknownBody =>
      """השרת שלך מפנה שינויים לכתובת אחרת, ולכן אי אפשר לשמור אותם. הם ממתינים כאן עד להתחברות מחדש עם הכתובת הנוכחית של השרת.""";

  /// ```dart
  /// "שימוש בכתובת החדשה"
  /// ```
  String get useNewAddress => """שימוש בכתובת החדשה""";

  /// ```dart
  /// "בטל"
  /// ```
  String get undo => """בטל""";

  /// ```dart
  /// "הקלד לסינון..."
  /// ```
  String get searchHint => """הקלד לסינון...""";

  /// ```dart
  /// "נקה חיפוש"
  /// ```
  String get clearSearch => """נקה חיפוש""";
}

class LoginMessagesHe extends LoginMessages {
  final MessagesHe _parent;
  const LoginMessagesHe(this._parent) : super(_parent);

  /// ```dart
  /// "התחבר לשרת ה-Nextcloud שלך"
  /// ```
  String get connectToNextcloud => """התחבר לשרת ה-Nextcloud שלך""";

  /// ```dart
  /// "כתובת השרת"
  /// ```
  String get serverUrl => """כתובת השרת""";

  /// ```dart
  /// "cloud.example.com"
  /// ```
  String get serverUrlHint => """cloud.example.com""";

  /// ```dart
  /// "התחבר"
  /// ```
  String get connect => """התחבר""";

  /// ```dart
  /// """
  /// ממתין לאימות...
  /// אנא השלם את ההתחברות בדפדפן.
  /// """
  /// ```
  String get waitingForAuth => """ממתין לאימות...
אנא השלם את ההתחברות בדפדפן.""";

  /// ```dart
  /// "לא ניתן להתחבר לשרת. אנא בדוק את הכתובת."
  /// ```
  String get couldNotConnect => """לא ניתן להתחבר לשרת. אנא בדוק את הכתובת.""";

  /// ```dart
  /// "ההתחברות נכשלה. אנא נסה שוב."
  /// ```
  String get loginFailed => """ההתחברות נכשלה. אנא נסה שוב.""";

  /// ```dart
  /// "הצג פרטים"
  /// ```
  String get seeDetails => """הצג פרטים""";

  /// ```dart
  /// "פרטי השגיאה"
  /// ```
  String get errorDetailsTitle => """פרטי השגיאה""";

  /// ```dart
  /// "תעודה לא מהימנה"
  /// ```
  String get untrustedCertTitle => """תעודה לא מהימנה""";

  /// ```dart
  /// "${host} משתמש בתעודה שהמכשיר שלך לא סומך עליה — בדרך כלל מפני שהיא חתומה עצמית. ודא שהטביעה הדיגיטלית תואמת לזו שמנהל השרת שלך נתן לך לפני שתאשר אותה."
  /// ```
  String untrustedCertBody(String host) =>
      """${host} משתמש בתעודה שהמכשיר שלך לא סומך עליה — בדרך כלל מפני שהיא חתומה עצמית. ודא שהטביעה הדיגיטלית תואמת לזו שמנהל השרת שלך נתן לך לפני שתאשר אותה.""";

  /// ```dart
  /// "סמוך על התעודה הזו רק אם אתה מזהה את הטביעה הדיגיטלית. סמיכה על תעודה לא צפויה עלולה לאפשר לתוקף לקרוא את התעבורה שלך."
  /// ```
  String get untrustedCertWarning =>
      """סמוך על התעודה הזו רק אם אתה מזהה את הטביעה הדיגיטלית. סמיכה על תעודה לא צפויה עלולה לאפשר לתוקף לקרוא את התעבורה שלך.""";

  /// ```dart
  /// "סמוך על התעודה"
  /// ```
  String get trustCertificate => """סמוך על התעודה""";

  /// ```dart
  /// "טביעה דיגיטלית SHA-256"
  /// ```
  String get certFingerprint => """טביעה דיגיטלית SHA-256""";

  /// ```dart
  /// "נושא"
  /// ```
  String get certSubject => """נושא""";

  /// ```dart
  /// "מנפיק"
  /// ```
  String get certIssuer => """מנפיק""";

  /// ```dart
  /// "בתוקף"
  /// ```
  String get certValidity => """בתוקף""";

  /// ```dart
  /// "התחברות באמצעות סיסמת יישום"
  /// ```
  String get useAppPassword => """התחברות באמצעות סיסמת יישום""";

  /// ```dart
  /// "התחברות באמצעות הדפדפן"
  /// ```
  String get useBrowserLogin => """התחברות באמצעות הדפדפן""";

  /// ```dart
  /// "שם משתמש"
  /// ```
  String get username => """שם משתמש""";

  /// ```dart
  /// "סיסמת יישום"
  /// ```
  String get appPassword => """סיסמת יישום""";

  /// ```dart
  /// "צרו סיסמת יישום ב‑Nextcloud תחת הגדרות → אבטחה → מכשירים והפעלות. השתמשו בזה אם התחברות הדפדפן לא נפתחת או שהשרת שלכם משתמש באישור בחתימה עצמית."
  /// ```
  String get appPasswordHelp =>
      """צרו סיסמת יישום ב‑Nextcloud תחת הגדרות → אבטחה → מכשירים והפעלות. השתמשו בזה אם התחברות הדפדפן לא נפתחת או שהשרת שלכם משתמש באישור בחתימה עצמית.""";

  /// ```dart
  /// "אנא הזינו שם משתמש וסיסמת יישום."
  /// ```
  String get appPasswordMissing => """אנא הזינו שם משתמש וסיסמת יישום.""";

  /// ```dart
  /// "התחברות"
  /// ```
  String get signIn => """התחברות""";

  /// ```dart
  /// "לא ניתן להגיע לשרת. בדקו את הכתובת ואת חיבור הרשת או ה‑VPN שלכם."
  /// ```
  String get couldNotReachServer =>
      """לא ניתן להגיע לשרת. בדקו את הכתובת ואת חיבור הרשת או ה‑VPN שלכם.""";

  /// ```dart
  /// "השרת לא הגיב בזמן. בדקו את חיבור הרשת או ה‑VPN שלכם ונסו שוב."
  /// ```
  String get connectionTimeout =>
      """השרת לא הגיב בזמן. בדקו את חיבור הרשת או ה‑VPN שלכם ונסו שוב.""";

  /// ```dart
  /// "ההתחברות הצליחה, אבל המכשיר לא הצליח לשמור אותה. נקו את האחסון של Jukebox בהגדרות המכשיר והתחברו שוב."
  /// ```
  String get couldNotSaveSignIn =>
      """ההתחברות הצליחה, אבל המכשיר לא הצליח לשמור אותה. נקו את האחסון של Jukebox בהגדרות המכשיר והתחברו שוב.""";

  /// ```dart
  /// "לא ניתן היה לקרוא את אישור השרת כדי לאמת אותו. ייתכן שהחיבור אינו יציב או שהשרת אינו זמין."
  /// ```
  String get certProbeFailed =>
      """לא ניתן היה לקרוא את אישור השרת כדי לאמת אותו. ייתכן שהחיבור אינו יציב או שהשרת אינו זמין.""";
}

class HomeMessagesHe extends HomeMessages {
  final MessagesHe _parent;
  const HomeMessagesHe(this._parent) : super(_parent);

  /// ```dart
  /// "Jukebox לא מותקן"
  /// ```
  String get serverAppMissingTitle => """Jukebox לא מותקן""";

  /// ```dart
  /// "אפליקציה זו היא לקוח עבור אפליקציית Jukebox ב-Nextcloud. נראה ש-Jukebox עדיין לא מותקן בשרת שלך. בקש ממנהל המערכת להתקין אותו מחנות האפליקציות של Nextcloud, או התקן בעצמך אם יש לך הרשאות מנהל."
  /// ```
  String get serverAppMissingBody =>
      """אפליקציה זו היא לקוח עבור אפליקציית Jukebox ב-Nextcloud. נראה ש-Jukebox עדיין לא מותקן בשרת שלך. בקש ממנהל המערכת להתקין אותו מחנות האפליקציות של Nextcloud, או התקן בעצמך אם יש לך הרשאות מנהל.""";

  /// ```dart
  /// "פתח אפליקציות Nextcloud"
  /// ```
  String get openAppStore => """פתח אפליקציות Nextcloud""";

  /// ```dart
  /// "למד עוד"
  /// ```
  String get learnMore => """למד עוד""";

  /// ```dart
  /// "יש לעדכן את Jukebox"
  /// ```
  String get serverAppOutdatedTitle => """יש לעדכן את Jukebox""";

  /// ```dart
  /// "האפליקציה דורשת Jukebox ${version} ומעלה ב-Nextcloud שלך. בקשו ממנהל המערכת לעדכן אותו מחנות האפליקציות של Nextcloud, או עדכנו בעצמכם אם יש לכם הרשאות מנהל."
  /// ```
  String serverAppOutdatedBody(String version) =>
      """האפליקציה דורשת Jukebox ${version} ומעלה ב-Nextcloud שלך. בקשו ממנהל המערכת לעדכן אותו מחנות האפליקציות של Nextcloud, או עדכנו בעצמכם אם יש לכם הרשאות מנהל.""";
}

class NavMessagesHe extends NavMessages {
  final MessagesHe _parent;
  const NavMessagesHe(this._parent) : super(_parent);

  /// ```dart
  /// "פודקאסטים"
  /// ```
  String get podcasts => """פודקאסטים""";

  /// ```dart
  /// "ספרי שמע"
  /// ```
  String get audiobooks => """ספרי שמע""";

  /// ```dart
  /// "מוזיקה"
  /// ```
  String get music => """מוזיקה""";

  /// ```dart
  /// "סרטונים"
  /// ```
  String get videos => """סרטונים""";

  /// ```dart
  /// "רדיו"
  /// ```
  String get radio => """רדיו""";

  /// ```dart
  /// "פלייליסטים"
  /// ```
  String get playlists => """פלייליסטים""";
}

class PodcastsMessagesHe extends PodcastsMessages {
  final MessagesHe _parent;
  const PodcastsMessagesHe(this._parent) : super(_parent);

  /// ```dart
  /// "המשך האזנה"
  /// ```
  String get continueListening => """המשך האזנה""";

  /// ```dart
  /// "מינויים"
  /// ```
  String get subscriptions => """מינויים""";

  /// ```dart
  /// "עדיין אין פודקאסטים"
  /// ```
  String get emptyTitle => """עדיין אין פודקאסטים""";

  /// ```dart
  /// "פודקאסטים שנרשמתם אליהם ב-Jukebox ב-Nextcloud יופיעו כאן."
  /// ```
  String get emptyBody =>
      """פודקאסטים שנרשמתם אליהם ב-Jukebox ב-Nextcloud יופיעו כאן.""";

  /// ```dart
  /// "לא ניתן לטעון את הפודקאסטים שלך"
  /// ```
  String get loadFailed => """לא ניתן לטעון את הפודקאסטים שלך""";

  /// ```dart
  /// "לא ניתן לטעון את הפרקים"
  /// ```
  String get episodesLoadFailed => """לא ניתן לטעון את הפרקים""";

  /// ```dart
  /// "הצגה כרשת"
  /// ```
  String get showAsGrid => """הצגה כרשת""";

  /// ```dart
  /// "הצגה כרשימה"
  /// ```
  String get showAsList => """הצגה כרשימה""";

  /// ```dart
  /// "מועדף"
  /// ```
  String get favorite => """מועדף""";

  /// ```dart
  /// "הושמע"
  /// ```
  String get played => """הושמע""";

  /// ```dart
  /// "שמור בשרת"
  /// ```
  String get downloaded => """שמור בשרת""";

  /// ```dart
  /// "נותרו ${time}"
  /// ```
  String timeLeft(String time) => """נותרו ${time}""";

  /// ```dart
  /// "${hours} שע' ${minutes} דק'"
  /// ```
  String durationHoursMinutes(int hours, int minutes) =>
      """${hours} שע' ${minutes} דק'""";

  /// ```dart
  /// "${hours} שע'"
  /// ```
  String durationHours(int hours) => """${hours} שע'""";

  /// ```dart
  /// "${minutes} דק'"
  /// ```
  String durationMinutes(int minutes) => """${minutes} דק'""";

  /// ```dart
  /// "פחות מדקה"
  /// ```
  String get durationUnderMinute => """פחות מדקה""";

  /// ```dart
  /// "החדשים קודם"
  /// ```
  String get newestFirst => """החדשים קודם""";

  /// ```dart
  /// "הישנים קודם"
  /// ```
  String get oldestFirst => """הישנים קודם""";

  /// ```dart
  /// "הסתרת פרקים שהושמעו"
  /// ```
  String get hidePlayed => """הסתרת פרקים שהושמעו""";

  /// ```dart
  /// "${_plural(count, one: 'פרק אחד', two: '2 פרקים', many: '${count} פרקים')}"
  /// ```
  String episodeCount(int count) =>
      """${_plural(count, one: 'פרק אחד', two: '2 פרקים', many: '${count} פרקים')}""";

  /// ```dart
  /// "עדיין אין פרקים"
  /// ```
  String get noEpisodes => """עדיין אין פרקים""";

  /// ```dart
  /// "האזנתם לכל הפרקים"
  /// ```
  String get allEpisodesPlayed => """האזנתם לכל הפרקים""";

  /// ```dart
  /// "הצג עוד"
  /// ```
  String get showMore => """הצג עוד""";

  /// ```dart
  /// "הצג פחות"
  /// ```
  String get showLess => """הצג פחות""";

  /// ```dart
  /// "תיאור הפרק"
  /// ```
  String get showNotes => """תיאור הפרק""";

  /// ```dart
  /// "לפרק זה אין תיאור."
  /// ```
  String get noShowNotes => """לפרק זה אין תיאור.""";

  /// ```dart
  /// "לא ניתן לטעון את תיאור הפרק"
  /// ```
  String get notesLoadFailed => """לא ניתן לטעון את תיאור הפרק""";

  /// ```dart
  /// "לא ניתן לשמור את ההגדרה"
  /// ```
  String get settingFailed => """לא ניתן לשמור את ההגדרה""";

  /// ```dart
  /// "פרק ללא שם"
  /// ```
  String get untitledEpisode => """פרק ללא שם""";

  /// ```dart
  /// "סימון כהושמע"
  /// ```
  String get markPlayed => """סימון כהושמע""";

  /// ```dart
  /// "סימון כהושמע עד כאן"
  /// ```
  String get markPlayedUpToHere => """סימון כהושמע עד כאן""";

  /// ```dart
  /// "סימון כלא הושמע"
  /// ```
  String get markUnplayed => """סימון כלא הושמע""";
}

class AudiobooksMessagesHe extends AudiobooksMessages {
  final MessagesHe _parent;
  const AudiobooksMessagesHe(this._parent) : super(_parent);

  /// ```dart
  /// "המשך האזנה"
  /// ```
  String get continueListening => """המשך האזנה""";

  /// ```dart
  /// "ספרייה"
  /// ```
  String get library => """ספרייה""";

  /// ```dart
  /// "אין עדיין ספרי שמע"
  /// ```
  String get emptyTitle => """אין עדיין ספרי שמע""";

  /// ```dart
  /// "ספרי שמע מהתיקיות ש-Jukebox סורק ב-Nextcloud יופיעו כאן."
  /// ```
  String get emptyBody =>
      """ספרי שמע מהתיקיות ש-Jukebox סורק ב-Nextcloud יופיעו כאן.""";

  /// ```dart
  /// "לא ניתן לטעון את ספרי השמע שלך"
  /// ```
  String get loadFailed => """לא ניתן לטעון את ספרי השמע שלך""";

  /// ```dart
  /// "לא ניתן לטעון את ספר השמע הזה"
  /// ```
  String get bookLoadFailed => """לא ניתן לטעון את ספר השמע הזה""";

  /// ```dart
  /// "הואזנו לאחרונה"
  /// ```
  String get sortRecentlyListened => """הואזנו לאחרונה""";

  /// ```dart
  /// "כותרת"
  /// ```
  String get sortTitle => """כותרת""";

  /// ```dart
  /// "סופר"
  /// ```
  String get sortAuthor => """סופר""";

  /// ```dart
  /// "נוספו לאחרונה"
  /// ```
  String get sortRecentlyAdded => """נוספו לאחרונה""";

  /// ```dart
  /// "סדרות"
  /// ```
  String get bySeries => """סדרות""";

  /// ```dart
  /// "סופר"
  /// ```
  String get author => """סופר""";

  /// ```dart
  /// "כל הסופרים"
  /// ```
  String get allAuthors => """כל הסופרים""";

  /// ```dart
  /// "לא בסדרה"
  /// ```
  String get noSeries => """לא בסדרה""";

  /// ```dart
  /// "${series} #${index}"
  /// ```
  String seriesNumber(String series, String index) => """${series} #${index}""";

  /// ```dart
  /// "בקריינות ${narrator}"
  /// ```
  String narratedBy(String narrator) => """בקריינות ${narrator}""";

  /// ```dart
  /// "ניגון"
  /// ```
  String get play => """ניגון""";

  /// ```dart
  /// "המשך"
  /// ```
  String get continueBook => """המשך""";

  /// ```dart
  /// "האזנה מחדש"
  /// ```
  String get listenAgain => """האזנה מחדש""";

  /// ```dart
  /// "הסתיים"
  /// ```
  String get finished => """הסתיים""";

  /// ```dart
  /// "${chapter}, ב-${time}"
  /// ```
  String atChapter(String chapter, String time) => """${chapter}, ב-${time}""";

  /// ```dart
  /// "${_plural(count, one: 'פרק אחד', two: '2 פרקים', many: '${count} פרקים')}"
  /// ```
  String chapterCount(int count) =>
      """${_plural(count, one: 'פרק אחד', two: '2 פרקים', many: '${count} פרקים')}""";

  /// ```dart
  /// "פרק ${number}"
  /// ```
  String chapterNumber(int number) => """פרק ${number}""";

  /// ```dart
  /// "הואזן"
  /// ```
  String get listened => """הואזן""";

  /// ```dart
  /// "כאן הגעת"
  /// ```
  String get currentChapter => """כאן הגעת""";

  /// ```dart
  /// "סימניות"
  /// ```
  String get bookmarks => """סימניות""";

  /// ```dart
  /// "אין סימניות בספר הזה."
  /// ```
  String get noBookmarks => """אין סימניות בספר הזה.""";

  /// ```dart
  /// "פרקים"
  /// ```
  String get chapters => """פרקים""";

  /// ```dart
  /// "נותרו ${time} בספר"
  /// ```
  String leftInBook(String time) => """נותרו ${time} בספר""";

  /// ```dart
  /// "הצגת הזמן בכל הספר"
  /// ```
  String get showBookTime => """הצגת הזמן בכל הספר""";

  /// ```dart
  /// "הצגת הזמן בפרק הזה"
  /// ```
  String get showChapterTime => """הצגת הזמן בפרק הזה""";

  /// ```dart
  /// "סימנייה במקום הזה"
  /// ```
  String get addBookmark => """סימנייה במקום הזה""";

  /// ```dart
  /// "הערה"
  /// ```
  String get bookmarkNote => """הערה""";

  /// ```dart
  /// "לא חובה"
  /// ```
  String get bookmarkNoteHint => """לא חובה""";

  /// ```dart
  /// "הוספת סימנייה"
  /// ```
  String get saveBookmark => """הוספת סימנייה""";

  /// ```dart
  /// "הסימנייה נוספה"
  /// ```
  String get bookmarkAdded => """הסימנייה נוספה""";

  /// ```dart
  /// "עריכת הערה"
  /// ```
  String get editNote => """עריכת הערה""";

  /// ```dart
  /// "שמירה"
  /// ```
  String get saveNote => """שמירה""";

  /// ```dart
  /// "מחיקת סימנייה"
  /// ```
  String get deleteBookmark => """מחיקת סימנייה""";

  /// ```dart
  /// "הסימנייה נמחקה"
  /// ```
  String get bookmarkDeleted => """הסימנייה נמחקה""";

  /// ```dart
  /// "סימון כהואזן"
  /// ```
  String get markListened => """סימון כהואזן""";

  /// ```dart
  /// "סימון כלא הואזן"
  /// ```
  String get markNotListened => """סימון כלא הואזן""";

  /// ```dart
  /// "סימון כהואזן עד כאן"
  /// ```
  String get markListenedUpToHere => """סימון כהואזן עד כאן""";
}

class MusicMessagesHe extends MusicMessages {
  final MessagesHe _parent;
  const MusicMessagesHe(this._parent) : super(_parent);

  /// ```dart
  /// "אלבומים"
  /// ```
  String get albums => """אלבומים""";

  /// ```dart
  /// "אמנים"
  /// ```
  String get artists => """אמנים""";

  /// ```dart
  /// "שירים"
  /// ```
  String get tracks => """שירים""";

  /// ```dart
  /// "ז׳אנרים"
  /// ```
  String get genres => """ז׳אנרים""";

  /// ```dart
  /// "אין עדיין מוזיקה"
  /// ```
  String get emptyTitle => """אין עדיין מוזיקה""";

  /// ```dart
  /// "מוזיקה מהתיקיות ש-Jukebox סורק ב-Nextcloud תופיע כאן."
  /// ```
  String get emptyBody =>
      """מוזיקה מהתיקיות ש-Jukebox סורק ב-Nextcloud תופיע כאן.""";

  /// ```dart
  /// "לא ניתן לטעון את המוזיקה שלך"
  /// ```
  String get loadFailed => """לא ניתן לטעון את המוזיקה שלך""";

  /// ```dart
  /// "לא ניתן לטעון את האלבום הזה"
  /// ```
  String get albumLoadFailed => """לא ניתן לטעון את האלבום הזה""";

  /// ```dart
  /// "לא ניתן לטעון את האמן הזה"
  /// ```
  String get artistLoadFailed => """לא ניתן לטעון את האמן הזה""";

  /// ```dart
  /// "לא ניתן לטעון את הז׳אנר הזה"
  /// ```
  String get genreLoadFailed => """לא ניתן לטעון את הז׳אנר הזה""";

  /// ```dart
  /// "כותרת"
  /// ```
  String get sortTitle => """כותרת""";

  /// ```dart
  /// "אמן"
  /// ```
  String get sortArtist => """אמן""";

  /// ```dart
  /// "אלבום"
  /// ```
  String get sortAlbum => """אלבום""";

  /// ```dart
  /// "שנה"
  /// ```
  String get sortYear => """שנה""";

  /// ```dart
  /// "נוספו לאחרונה"
  /// ```
  String get sortRecentlyAdded => """נוספו לאחרונה""";

  /// ```dart
  /// "הצגה כרשת"
  /// ```
  String get showAsGrid => """הצגה כרשת""";

  /// ```dart
  /// "הצגה כרשימה"
  /// ```
  String get showAsList => """הצגה כרשימה""";

  /// ```dart
  /// "אלבום לא ידוע"
  /// ```
  String get unknownAlbum => """אלבום לא ידוע""";

  /// ```dart
  /// "אמן לא ידוע"
  /// ```
  String get unknownArtist => """אמן לא ידוע""";

  /// ```dart
  /// "ללא כותרת"
  /// ```
  String get untitledTrack => """ללא כותרת""";

  /// ```dart
  /// "דיסק ${number}"
  /// ```
  String disc(int number) => """דיסק ${number}""";

  /// ```dart
  /// "${_plural(count, one: 'שיר אחד', two: '2 שירים', many: '${count} שירים')}"
  /// ```
  String trackCount(int count) =>
      """${_plural(count, one: 'שיר אחד', two: '2 שירים', many: '${count} שירים')}""";
}

class RadioMessagesHe extends RadioMessages {
  final MessagesHe _parent;
  const RadioMessagesHe(this._parent) : super(_parent);

  /// ```dart
  /// "מועדפים"
  /// ```
  String get favorites => """מועדפים""";

  /// ```dart
  /// "התחנות שלך"
  /// ```
  String get stations => """התחנות שלך""";

  /// ```dart
  /// "אין עדיין תחנות"
  /// ```
  String get emptyTitle => """אין עדיין תחנות""";

  /// ```dart
  /// "מצאו תחנות רדיו מכל העולם ושמרו כאן את אלה שאהבתם."
  /// ```
  String get emptyBody =>
      """מצאו תחנות רדיו מכל העולם ושמרו כאן את אלה שאהבתם.""";

  /// ```dart
  /// "לא ניתן לטעון את תחנות הרדיו שלך"
  /// ```
  String get loadFailed => """לא ניתן לטעון את תחנות הרדיו שלך""";

  /// ```dart
  /// "חיפוש תחנות"
  /// ```
  String get search => """חיפוש תחנות""";

  /// ```dart
  /// "לא ניתן לחפש תחנות"
  /// ```
  String get searchFailed => """לא ניתן לחפש תחנות""";

  /// ```dart
  /// "אין תחנות מתאימות"
  /// ```
  String get noResults => """אין תחנות מתאימות""";

  /// ```dart
  /// "נשמרה"
  /// ```
  String get saved => """נשמרה""";

  /// ```dart
  /// "שמירה"
  /// ```
  String get save => """שמירה""";

  /// ```dart
  /// "שמירת התחנה"
  /// ```
  String get saveStation => """שמירת התחנה""";

  /// ```dart
  /// "מתנגן עכשיו"
  /// ```
  String get nowPlaying => """מתנגן עכשיו""";

  /// ```dart
  /// "ז'אנרים"
  /// ```
  String get genres => """ז'אנרים""";

  /// ```dart
  /// "פופולריות באזורך"
  /// ```
  String get popularNearby => """פופולריות באזורך""";

  /// ```dart
  /// "תחנות פופולריות"
  /// ```
  String get popularWorldwide => """תחנות פופולריות""";

  /// ```dart
  /// "לא ניתן היה לטעון תחנות פופולריות"
  /// ```
  String get popularFailed => """לא ניתן היה לטעון תחנות פופולריות""";

  /// ```dart
  /// "תחנות"
  /// ```
  String get results => """תחנות""";

  /// ```dart
  /// "פופ"
  /// ```
  String get genrePop => """פופ""";

  /// ```dart
  /// "רוק"
  /// ```
  String get genreRock => """רוק""";

  /// ```dart
  /// "ג'אז"
  /// ```
  String get genreJazz => """ג'אז""";

  /// ```dart
  /// "קלאסית"
  /// ```
  String get genreClassical => """קלאסית""";

  /// ```dart
  /// "חדשות"
  /// ```
  String get genreNews => """חדשות""";

  /// ```dart
  /// "שיחות"
  /// ```
  String get genreTalk => """שיחות""";

  /// ```dart
  /// "אלקטרונית"
  /// ```
  String get genreElectronic => """אלקטרונית""";

  /// ```dart
  /// "היפ הופ"
  /// ```
  String get genreHipHop => """היפ הופ""";

  /// ```dart
  /// "קאנטרי"
  /// ```
  String get genreCountry => """קאנטרי""";

  /// ```dart
  /// "נוסטלגיה"
  /// ```
  String get genreOldies => """נוסטלגיה""";

  /// ```dart
  /// "אמביינט"
  /// ```
  String get genreAmbient => """אמביינט""";

  /// ```dart
  /// "צ'ילאאוט"
  /// ```
  String get genreChillout => """צ'ילאאוט""";

  /// ```dart
  /// "${name} נוספה"
  /// ```
  String added(String name) => """${name} נוספה""";

  /// ```dart
  /// "לא ניתן להוסיף את ${name}"
  /// ```
  String addFailed(String name) => """לא ניתן להוסיף את ${name}""";

  /// ```dart
  /// "הסרת התחנה"
  /// ```
  String get remove => """הסרת התחנה""";

  /// ```dart
  /// "${name} הוסרה"
  /// ```
  String removed(String name) => """${name} הוסרה""";

  /// ```dart
  /// "לא ניתן להסיר את ${name}"
  /// ```
  String removeFailed(String name) => """לא ניתן להסיר את ${name}""";

  /// ```dart
  /// "הוספה למועדפים"
  /// ```
  String get favorite => """הוספה למועדפים""";

  /// ```dart
  /// "הסרה מהמועדפים"
  /// ```
  String get unfavorite => """הסרה מהמועדפים""";

  /// ```dart
  /// "לא ניתן לעדכן את המועדפים שלך"
  /// ```
  String get favoriteFailed => """לא ניתן לעדכן את המועדפים שלך""";

  /// ```dart
  /// "תחנה ללא שם"
  /// ```
  String get untitled => """תחנה ללא שם""";

  /// ```dart
  /// "הצגה כרשת"
  /// ```
  String get showAsGrid => """הצגה כרשת""";

  /// ```dart
  /// "הצגה כרשימה"
  /// ```
  String get showAsList => """הצגה כרשימה""";
}

class VideosMessagesHe extends VideosMessages {
  final MessagesHe _parent;
  const VideosMessagesHe(this._parent) : super(_parent);

  /// ```dart
  /// "להמשיך לצפות"
  /// ```
  String get continueWatching => """להמשיך לצפות""";

  /// ```dart
  /// "סדרות"
  /// ```
  String get shows => """סדרות""";

  /// ```dart
  /// "סרטונים נוספים"
  /// ```
  String get otherVideos => """סרטונים נוספים""";

  /// ```dart
  /// "אין עדיין סרטונים"
  /// ```
  String get emptyTitle => """אין עדיין סרטונים""";

  /// ```dart
  /// "סרטונים מהקבצים שלך ב־Nextcloud יופיעו כאן ברגע ש־Jukebox ימצא אותם."
  /// ```
  String get emptyBody =>
      """סרטונים מהקבצים שלך ב־Nextcloud יופיעו כאן ברגע ש־Jukebox ימצא אותם.""";

  /// ```dart
  /// "לא ניתן לטעון את הסרטונים שלך"
  /// ```
  String get loadFailed => """לא ניתן לטעון את הסרטונים שלך""";

  /// ```dart
  /// "לא ניתן לטעון את הסדרה"
  /// ```
  String get seriesLoadFailed => """לא ניתן לטעון את הסדרה""";

  /// ```dart
  /// "לא ניתן להפעיל את הסרטון"
  /// ```
  String get playFailed => """לא ניתן להפעיל את הסרטון""";

  /// ```dart
  /// "${_plural(count, one: 'עונה אחת', two: '2 עונות', many: '${count} עונות')}"
  /// ```
  String seasonCount(int count) =>
      """${_plural(count, one: 'עונה אחת', two: '2 עונות', many: '${count} עונות')}""";

  /// ```dart
  /// "${_plural(count, one: 'פרק אחד', two: '2 פרקים', many: '${count} פרקים')}"
  /// ```
  String episodeCount(int count) =>
      """${_plural(count, one: 'פרק אחד', two: '2 פרקים', many: '${count} פרקים')}""";

  /// ```dart
  /// "עונה ${number}"
  /// ```
  String season(int number) => """עונה ${number}""";

  /// ```dart
  /// "פרקים מיוחדים"
  /// ```
  String get specials => """פרקים מיוחדים""";

  /// ```dart
  /// "הפעלת העונה"
  /// ```
  String get playSeason => """הפעלת העונה""";

  /// ```dart
  /// "הפעלת הכול"
  /// ```
  String get playAll => """הפעלת הכול""";

  /// ```dart
  /// "פרק ${number} · ${title}"
  /// ```
  String episodeTitle(int number, String title) =>
      """פרק ${number} · ${title}""";

  /// ```dart
  /// "פרק ${number}"
  /// ```
  String episodeNumber(int number) => """פרק ${number}""";

  /// ```dart
  /// "ע${season} פ${episode}"
  /// ```
  String seasonEpisode(int season, int episode) => """ע${season} פ${episode}""";

  /// ```dart
  /// "פ${episode}"
  /// ```
  String episodeShort(int episode) => """פ${episode}""";

  /// ```dart
  /// "ע${season}"
  /// ```
  String seasonShort(int season) => """ע${season}""";

  /// ```dart
  /// "נצפה"
  /// ```
  String get watched => """נצפה""";

  /// ```dart
  /// "מסך מלא"
  /// ```
  String get fullscreen => """מסך מלא""";

  /// ```dart
  /// "יציאה ממסך מלא"
  /// ```
  String get exitFullscreen => """יציאה ממסך מלא""";

  /// ```dart
  /// "כתוביות"
  /// ```
  String get subtitles => """כתוביות""";

  /// ```dart
  /// "כבויות"
  /// ```
  String get subtitlesOff => """כבויות""";

  /// ```dart
  /// "סרטונים"
  /// ```
  String get tabVideos => """סרטונים""";

  /// ```dart
  /// "YouTube"
  /// ```
  String get tabYouTube => """YouTube""";
}

class YoutubeMessagesHe extends YoutubeMessages {
  final MessagesHe _parent;
  const YoutubeMessagesHe(this._parent) : super(_parent);

  /// ```dart
  /// "כל הסרטונים"
  /// ```
  String get allVideos => """כל הסרטונים""";

  /// ```dart
  /// "עדיין אין סרטוני YouTube"
  /// ```
  String get emptyTitle => """עדיין אין סרטוני YouTube""";

  /// ```dart
  /// "אפשר להדביק קישור לסרטון ב־YouTube כדי להוסיף אותו, או לערוץ כדי לעקוב אחריו ולקבל את הסרטונים החדשים שלו. הם מתנגנים כאן, בנגן של YouTube עצמו."
  /// ```
  String get emptyBody =>
      """אפשר להדביק קישור לסרטון ב־YouTube כדי להוסיף אותו, או לערוץ כדי לעקוב אחריו ולקבל את הסרטונים החדשים שלו. הם מתנגנים כאן, בנגן של YouTube עצמו.""";

  /// ```dart
  /// "לא ניתן לטעון את סרטוני ה־YouTube שלך"
  /// ```
  String get loadFailed => """לא ניתן לטעון את סרטוני ה־YouTube שלך""";

  /// ```dart
  /// "חדש"
  /// ```
  String get newBadge => """חדש""";

  /// ```dart
  /// "ערוצים"
  /// ```
  String get channels => """ערוצים""";

  /// ```dart
  /// "עדיין אין ערוצים"
  /// ```
  String get noChannelsTitle => """עדיין אין ערוצים""";

  /// ```dart
  /// "אפשר להוסיף קישור לערוץ כדי לעקוב אחריו ולקבל את הסרטונים החדשים שלו."
  /// ```
  String get noChannelsBody =>
      """אפשר להוסיף קישור לערוץ כדי לעקוב אחריו ולקבל את הסרטונים החדשים שלו.""";

  /// ```dart
  /// "הוספת סרטון או ערוץ"
  /// ```
  String get add => """הוספת סרטון או ערוץ""";

  /// ```dart
  /// "קישור לסרטון או לערוץ ב־YouTube"
  /// ```
  String get linkLabel => """קישור לסרטון או לערוץ ב־YouTube""";

  /// ```dart
  /// "https://www.youtube.com/…"
  /// ```
  String get linkHint => """https://www.youtube.com/…""";

  /// ```dart
  /// "הוספת סרטון"
  /// ```
  String get addVideo => """הוספת סרטון""";

  /// ```dart
  /// "מעקב אחרי הערוץ"
  /// ```
  String get followChannel => """מעקב אחרי הערוץ""";

  /// ```dart
  /// "נוסף „${title}”"
  /// ```
  String added(String title) => """נוסף „${title}”""";

  /// ```dart
  /// "במעקב אחרי ${channel}"
  /// ```
  String followingChannel(String channel) => """במעקב אחרי ${channel}""";

  /// ```dart
  /// "לא ניתן להוסיף את הסרטון"
  /// ```
  String get addFailed => """לא ניתן להוסיף את הסרטון""";

  /// ```dart
  /// "לא ניתן לעקוב אחרי הערוץ"
  /// ```
  String get followFailed => """לא ניתן לעקוב אחרי הערוץ""";

  /// ```dart
  /// "זה לא קישור לסרטון או לערוץ ב־YouTube"
  /// ```
  String get notYouTube => """זה לא קישור לסרטון או לערוץ ב־YouTube""";

  /// ```dart
  /// "חיפוש סרטונים חדשים בערוצים"
  /// ```
  String get checkChannels => """חיפוש סרטונים חדשים בערוצים""";

  /// ```dart
  /// "${_plural(count, one: 'סרטון חדש אחד', two: '2 סרטונים חדשים', many: '${count} סרטונים חדשים')}"
  /// ```
  String newVideos(int count) =>
      """${_plural(count, one: 'סרטון חדש אחד', two: '2 סרטונים חדשים', many: '${count} סרטונים חדשים')}""";

  /// ```dart
  /// "אין סרטונים חדשים"
  /// ```
  String get noNewVideos => """אין סרטונים חדשים""";

  /// ```dart
  /// "לא ניתן לבדוק את הערוצים"
  /// ```
  String get checkFailed => """לא ניתן לבדוק את הערוצים""";

  /// ```dart
  /// "התראה על סרטונים חדשים"
  /// ```
  String get notify => """התראה על סרטונים חדשים""";

  /// ```dart
  /// "לא ניתן לשנות את ההתראות של הערוץ הזה"
  /// ```
  String get notifyFailed => """לא ניתן לשנות את ההתראות של הערוץ הזה""";

  /// ```dart
  /// "הפסקת מעקב"
  /// ```
  String get unfollow => """הפסקת מעקב""";

  /// ```dart
  /// "להפסיק לעקוב אחרי ${channel}?"
  /// ```
  String unfollowTitle(String channel) => """להפסיק לעקוב אחרי ${channel}?""";

  /// ```dart
  /// "גם הסרטונים שלו יוסרו, מלבד אלה שברשימת השמעה."
  /// ```
  String get unfollowBody =>
      """גם הסרטונים שלו יוסרו, מלבד אלה שברשימת השמעה.""";

  /// ```dart
  /// "לא ניתן להפסיק לעקוב אחרי הערוץ"
  /// ```
  String get unfollowFailed => """לא ניתן להפסיק לעקוב אחרי הערוץ""";

  /// ```dart
  /// "פתיחה ב־YouTube"
  /// ```
  String get openOnYouTube => """פתיחה ב־YouTube""";

  /// ```dart
  /// "הסרה"
  /// ```
  String get remove => """הסרה""";

  /// ```dart
  /// "לא ניתן להסיר את הסרטון"
  /// ```
  String get removeFailed => """לא ניתן להסיר את הסרטון""";

  /// ```dart
  /// "לא ניתן לקרוא את הערוץ הזה: ${error}"
  /// ```
  String channelProblem(String error) =>
      """לא ניתן לקרוא את הערוץ הזה: ${error}""";

  /// ```dart
  /// "אי אפשר להוריד סרטוני YouTube"
  /// ```
  String get notDownloadable => """אי אפשר להוריד סרטוני YouTube""";

  /// ```dart
  /// "במחשב הזה סרטוני YouTube נפתחים בדפדפן"
  /// ```
  String get opensInBrowser => """במחשב הזה סרטוני YouTube נפתחים בדפדפן""";

  /// ```dart
  /// "על YouTube ב־Jukebox"
  /// ```
  String get about => """על YouTube ב־Jukebox""";

  /// ```dart
  /// "הסרטונים מתנגנים בנגן של YouTube עצמו, עם הפקדים של YouTube. הם נעצרים כשיוצאים מהאפליקציה, ואי אפשר להוריד אותם או להעביר אותם למכשיר אחר."
  /// ```
  String get aboutPlayer =>
      """הסרטונים מתנגנים בנגן של YouTube עצמו, עם הפקדים של YouTube. הם נעצרים כשיוצאים מהאפליקציה, ואי אפשר להוריד אותם או להעביר אותם למכשיר אחר.""";

  /// ```dart
  /// "כשיוצאים מהאפליקציה, הסרטון ממשיך בתמונה בתוך תמונה."
  /// ```
  String get aboutPip =>
      """כשיוצאים מהאפליקציה, הסרטון ממשיך בתמונה בתוך תמונה.""";

  /// ```dart
  /// "ב־iPhone וב־iPad אין תמונה בתוך תמונה לסרטוני YouTube."
  /// ```
  String get aboutNoPip =>
      """ב־iPhone וב־iPad אין תמונה בתוך תמונה לסרטוני YouTube.""";

  /// ```dart
  /// "במחשב הזה סרטוני YouTube נפתחים בדפדפן."
  /// ```
  String get aboutBrowser => """במחשב הזה סרטוני YouTube נפתחים בדפדפן.""";

  /// ```dart
  /// "זה לא סרטון YouTube תקין"
  /// ```
  String get errorInvalid => """זה לא סרטון YouTube תקין""";

  /// ```dart
  /// "הנגן של YouTube לא יכול לנגן את הסרטון הזה כאן"
  /// ```
  String get errorPlayer =>
      """הנגן של YouTube לא יכול לנגן את הסרטון הזה כאן""";

  /// ```dart
  /// "הסרטון הזה פרטי או שכבר אינו ב־YouTube"
  /// ```
  String get errorGone => """הסרטון הזה פרטי או שכבר אינו ב־YouTube""";

  /// ```dart
  /// "אי אפשר לנגן את הסרטון הזה מחוץ ל־YouTube"
  /// ```
  String get errorEmbedding => """אי אפשר לנגן את הסרטון הזה מחוץ ל־YouTube""";

  /// ```dart
  /// "‏YouTube לא הצליח לנגן את הסרטון הזה"
  /// ```
  String get errorOther => """‏YouTube לא הצליח לנגן את הסרטון הזה""";

  /// ```dart
  /// "סגירת הסרטון"
  /// ```
  String get closePlayer => """סגירת הסרטון""";
}

class PlaylistsMessagesHe extends PlaylistsMessages {
  final MessagesHe _parent;
  const PlaylistsMessagesHe(this._parent) : super(_parent);

  /// ```dart
  /// "הפלייליסטים שלך"
  /// ```
  String get yours => """הפלייליסטים שלך""";

  /// ```dart
  /// "שותפו איתך"
  /// ```
  String get sharedWithYou => """שותפו איתך""";

  /// ```dart
  /// "אין עדיין פלייליסטים"
  /// ```
  String get emptyTitle => """אין עדיין פלייליסטים""";

  /// ```dart
  /// "אפשר ליצור אחד כאן, או להשתמש ב„הוספה לפלייליסט…” על שיר, אלבום, פרק או פרק בספר שמע."
  /// ```
  String get emptyBody =>
      """אפשר ליצור אחד כאן, או להשתמש ב„הוספה לפלייליסט…” על שיר, אלבום, פרק או פרק בספר שמע.""";

  /// ```dart
  /// "לא ניתן לטעון את הפלייליסטים שלך"
  /// ```
  String get loadFailed => """לא ניתן לטעון את הפלייליסטים שלך""";

  /// ```dart
  /// "לא ניתן לטעון את הפלייליסט הזה"
  /// ```
  String get playlistLoadFailed => """לא ניתן לטעון את הפלייליסט הזה""";

  /// ```dart
  /// "פלייליסט חדש"
  /// ```
  String get newPlaylist => """פלייליסט חדש""";

  /// ```dart
  /// "שם"
  /// ```
  String get name => """שם""";

  /// ```dart
  /// "יצירה"
  /// ```
  String get create => """יצירה""";

  /// ```dart
  /// "שינוי שם"
  /// ```
  String get rename => """שינוי שם""";

  /// ```dart
  /// "שינוי שם הפלייליסט"
  /// ```
  String get renameTitle => """שינוי שם הפלייליסט""";

  /// ```dart
  /// "עריכת התיאור"
  /// ```
  String get editDescription => """עריכת התיאור""";

  /// ```dart
  /// "תיאור"
  /// ```
  String get description => """תיאור""";

  /// ```dart
  /// "שמירה"
  /// ```
  String get save => """שמירה""";

  /// ```dart
  /// "מחיקת הפלייליסט"
  /// ```
  String get delete => """מחיקת הפלייליסט""";

  /// ```dart
  /// "למחוק את „${name}”?"
  /// ```
  String deleteTitle(String name) => """למחוק את „${name}”?""";

  /// ```dart
  /// "התוכן שלו נשאר בספרייה שלך."
  /// ```
  String get deleteBody => """התוכן שלו נשאר בספרייה שלך.""";

  /// ```dart
  /// "מחיקה"
  /// ```
  String get deleteConfirm => """מחיקה""";

  /// ```dart
  /// "„${name}” נמחק"
  /// ```
  String deleted(String name) => """„${name}” נמחק""";

  /// ```dart
  /// "„${name}” נוצר"
  /// ```
  String created(String name) => """„${name}” נוצר""";

  /// ```dart
  /// "פלייליסט חכם"
  /// ```
  String get smart => """פלייליסט חכם""";

  /// ```dart
  /// "הכללים שלו בוחרים את התוכן. את הכללים עורכים באתר."
  /// ```
  String get smartNote =>
      """הכללים שלו בוחרים את התוכן. את הכללים עורכים באתר.""";

  /// ```dart
  /// "שותף על ידי ${owner}"
  /// ```
  String sharedBy(String owner) => """שותף על ידי ${owner}""";

  /// ```dart
  /// "רק הבעלים יכולים לשנות אותו."
  /// ```
  String get readOnly => """רק הבעלים יכולים לשנות אותו.""";

  /// ```dart
  /// "${_plural(count, one: 'פריט אחד', two: '2 פריטים', many: '${count} פריטים')}"
  /// ```
  String itemCount(int count) =>
      """${_plural(count, one: 'פריט אחד', two: '2 פריטים', many: '${count} פריטים')}""";

  /// ```dart
  /// "המשך"
  /// ```
  String get continuePlaying => """המשך""";

  /// ```dart
  /// "מההתחלה"
  /// ```
  String get fromStart => """מההתחלה""";

  /// ```dart
  /// "אין כאן עדיין כלום"
  /// ```
  String get nothingHere => """אין כאן עדיין כלום""";

  /// ```dart
  /// "אפשר להשתמש ב„הוספה לפלייליסט…” על שיר, אלבום, פרק או פרק בספר שמע."
  /// ```
  String get nothingHereBody =>
      """אפשר להשתמש ב„הוספה לפלייליסט…” על שיר, אלבום, פרק או פרק בספר שמע.""";

  /// ```dart
  /// "שום דבר בפלייליסט הזה לא מתנגן באפליקציה"
  /// ```
  String get nothingPlayable => """שום דבר בפלייליסט הזה לא מתנגן באפליקציה""";

  /// ```dart
  /// "מתנגן באתר"
  /// ```
  String get playsOnWeb => """מתנגן באתר""";

  /// ```dart
  /// "כבר לא זמין"
  /// ```
  String get unavailable => """כבר לא זמין""";

  /// ```dart
  /// "שיר"
  /// ```
  String get kindTrack => """שיר""";

  /// ```dart
  /// "פרק פודקאסט"
  /// ```
  String get kindEpisode => """פרק פודקאסט""";

  /// ```dart
  /// "סרטון"
  /// ```
  String get kindVideo => """סרטון""";

  /// ```dart
  /// "YouTube"
  /// ```
  String get kindYouTube => """YouTube""";

  /// ```dart
  /// "תחנת רדיו"
  /// ```
  String get kindRadio => """תחנת רדיו""";

  /// ```dart
  /// "פרק בספר שמע"
  /// ```
  String get kindChapter => """פרק בספר שמע""";

  /// ```dart
  /// "הוספה לפלייליסט…"
  /// ```
  String get addToPlaylist => """הוספה לפלייליסט…""";

  /// ```dart
  /// "אין לך פלייליסטים להוסיף אליהם."
  /// ```
  String get noPlaylists => """אין לך פלייליסטים להוסיף אליהם.""";

  /// ```dart
  /// "${_plural(count, one: 'פריט אחד נוסף ל„${name}”', two: '2 פריטים נוספו ל„${name}”', many: '${count} פריטים נוספו ל„${name}”')}"
  /// ```
  String addedTo(int count, String name) =>
      """${_plural(count, one: 'פריט אחד נוסף ל„${name}”', two: '2 פריטים נוספו ל„${name}”', many: '${count} פריטים נוספו ל„${name}”')}""";

  /// ```dart
  /// "לא ניתן היה להוסיף כלום"
  /// ```
  String get nothingAdded => """לא ניתן היה להוסיף כלום""";

  /// ```dart
  /// "לא ניתן להוסיף לפלייליסט"
  /// ```
  String get addFailed => """לא ניתן להוסיף לפלייליסט""";

  /// ```dart
  /// "לא ניתן ליצור את הפלייליסט"
  /// ```
  String get createFailed => """לא ניתן ליצור את הפלייליסט""";

  /// ```dart
  /// "לא ניתן לשמור את הפלייליסט"
  /// ```
  String get saveFailed => """לא ניתן לשמור את הפלייליסט""";

  /// ```dart
  /// "לא ניתן למחוק את הפלייליסט"
  /// ```
  String get deleteFailed => """לא ניתן למחוק את הפלייליסט""";

  /// ```dart
  /// "הסרה מהפלייליסט"
  /// ```
  String get remove => """הסרה מהפלייליסט""";

  /// ```dart
  /// "הוסר מהפלייליסט"
  /// ```
  String get removed => """הוסר מהפלייליסט""";

  /// ```dart
  /// "לא ניתן להסיר"
  /// ```
  String get removeFailed => """לא ניתן להסיר""";

  /// ```dart
  /// "לא ניתן להזיז"
  /// ```
  String get moveFailed => """לא ניתן להזיז""";

  /// ```dart
  /// "גרירה לשינוי הסדר"
  /// ```
  String get dragToReorder => """גרירה לשינוי הסדר""";
}

class PlayerMessagesHe extends PlayerMessages {
  final MessagesHe _parent;
  const PlayerMessagesHe(this._parent) : super(_parent);

  /// ```dart
  /// "השמעה"
  /// ```
  String get notificationChannel => """השמעה""";

  /// ```dart
  /// "מושמע כעת"
  /// ```
  String get nowPlaying => """מושמע כעת""";

  /// ```dart
  /// "נגן"
  /// ```
  String get miniPlayer => """נגן""";

  /// ```dart
  /// "מושמע"
  /// ```
  String get playing => """מושמע""";

  /// ```dart
  /// "מושהה"
  /// ```
  String get paused => """מושהה""";

  /// ```dart
  /// "השמעה"
  /// ```
  String get play => """השמעה""";

  /// ```dart
  /// "השהיה"
  /// ```
  String get pause => """השהיה""";

  /// ```dart
  /// "המשך"
  /// ```
  String get resume => """המשך""";

  /// ```dart
  /// "השמעה בהמשך"
  /// ```
  String get playNext => """השמעה בהמשך""";

  /// ```dart
  /// "הוספה לתור"
  /// ```
  String get addToQueue => """הוספה לתור""";

  /// ```dart
  /// "יושמע בהמשך"
  /// ```
  String get playingNext => """יושמע בהמשך""";

  /// ```dart
  /// "נוסף לתור"
  /// ```
  String get addedToQueue => """נוסף לתור""";

  /// ```dart
  /// "כבר נמצא בתור"
  /// ```
  String get alreadyQueued => """כבר נמצא בתור""";

  /// ```dart
  /// "פרטים"
  /// ```
  String get details => """פרטים""";

  /// ```dart
  /// "פעולות נוספות"
  /// ```
  String get moreActions => """פעולות נוספות""";

  /// ```dart
  /// "הקודם"
  /// ```
  String get previous => """הקודם""";

  /// ```dart
  /// "הבא"
  /// ```
  String get next => """הבא""";

  /// ```dart
  /// "עוצמת שמע"
  /// ```
  String get volume => """עוצמת שמע""";

  /// ```dart
  /// "השתקה"
  /// ```
  String get mute => """השתקה""";

  /// ```dart
  /// "ביטול השתקה"
  /// ```
  String get unmute => """ביטול השתקה""";

  /// ```dart
  /// "${seconds} שניות אחורה"
  /// ```
  String skipBack(int seconds) => """${seconds} שניות אחורה""";

  /// ```dart
  /// "${seconds} שניות קדימה"
  /// ```
  String skipForward(int seconds) => """${seconds} שניות קדימה""";

  /// ```dart
  /// "מהירות השמעה"
  /// ```
  String get speed => """מהירות השמעה""";

  /// ```dart
  /// "טיימר שינה"
  /// ```
  String get sleepTimer => """טיימר שינה""";

  /// ```dart
  /// "${_plural(minutes, one: 'דקה אחת', two: '2 דקות', many: '${minutes} דקות')}"
  /// ```
  String sleepMinutes(int minutes) =>
      """${_plural(minutes, one: 'דקה אחת', two: '2 דקות', many: '${minutes} דקות')}""";

  /// ```dart
  /// "בסוף הפרק"
  /// ```
  String get sleepEndOfEpisode => """בסוף הפרק""";

  /// ```dart
  /// "בסוף הפרק הנוכחי"
  /// ```
  String get sleepEndOfChapter => """בסוף הפרק הנוכחי""";

  /// ```dart
  /// "סוף"
  /// ```
  String get sleepEndOfEpisodeShort => """סוף""";

  /// ```dart
  /// "כיבוי"
  /// ```
  String get sleepOff => """כיבוי""";

  /// ```dart
  /// "תור"
  /// ```
  String get queue => """תור""";

  /// ```dart
  /// "מידע"
  /// ```
  String get info => """מידע""";

  /// ```dart
  /// "התור ריק."
  /// ```
  String get queueEmpty => """התור ריק.""";

  /// ```dart
  /// "שינוי סדר"
  /// ```
  String get reorder => """שינוי סדר""";

  /// ```dart
  /// "הסרה מהתור"
  /// ```
  String get removeFromQueue => """הסרה מהתור""";

  /// ```dart
  /// "סגירה"
  /// ```
  String get close => """סגירה""";

  /// ```dart
  /// "שינוי גודל החלונית"
  /// ```
  String get resizePanel => """שינוי גודל החלונית""";

  /// ```dart
  /// "לא ניתן להשמיע את הפרק"
  /// ```
  String get playFailed => """לא ניתן להשמיע את הפרק""";

  /// ```dart
  /// "ערבוב"
  /// ```
  String get shuffle => """ערבוב""";

  /// ```dart
  /// "ערבוב פעיל"
  /// ```
  String get shuffleOn => """ערבוב פעיל""";

  /// ```dart
  /// "חזרה"
  /// ```
  String get repeat => """חזרה""";

  /// ```dart
  /// "חזרה פעילה"
  /// ```
  String get repeatOn => """חזרה פעילה""";

  /// ```dart
  /// "מילים"
  /// ```
  String get lyrics => """מילים""";

  /// ```dart
  /// "אין מילים לשיר הזה"
  /// ```
  String get lyricsNone => """אין מילים לשיר הזה""";

  /// ```dart
  /// "המילים זמינות רק מהשרת שלך"
  /// ```
  String get lyricsOffline => """המילים זמינות רק מהשרת שלך""";

  /// ```dart
  /// "לעקוב אחרי השיר"
  /// ```
  String get lyricsFollow => """לעקוב אחרי השיר""";

  /// ```dart
  /// "שידור חי"
  /// ```
  String get live => """שידור חי""";

  /// ```dart
  /// "החיבור לתחנה אבד"
  /// ```
  String get liveFailed => """החיבור לתחנה אבד""";

  /// ```dart
  /// "התחנה ${name} כבר לא זמינה"
  /// ```
  String liveGone(String name) => """התחנה ${name} כבר לא זמינה""";
}

class CastMessagesHe extends CastMessages {
  final MessagesHe _parent;
  const CastMessagesHe(this._parent) : super(_parent);

  /// ```dart
  /// "העברה למסך"
  /// ```
  String get cast => """העברה למסך""";

  /// ```dart
  /// "העברה למכשיר"
  /// ```
  String get pickerTitle => """העברה למכשיר""";

  /// ```dart
  /// "מועבר אל ${device}"
  /// ```
  String castingTo(String device) => """מועבר אל ${device}""";

  /// ```dart
  /// "מתחבר אל ${device}"
  /// ```
  String connectingTo(String device) => """מתחבר אל ${device}""";

  /// ```dart
  /// "ב־${device}"
  /// ```
  String onDevice(String device) => """ב־${device}""";

  /// ```dart
  /// "מחפש מכשירים ברשת שלך…"
  /// ```
  String get searching => """מחפש מכשירים ברשת שלך…""";

  /// ```dart
  /// "הטלוויזיה או הרמקול מושכים את השמע ישירות מהשרת שלך. הם צריכים להיות באותה רשת כמו המכשיר הזה, ו־${host} צריך להיות נגיש מהרשת הזו."
  /// ```
  String requirements(String host) =>
      """הטלוויזיה או הרמקול מושכים את השמע ישירות מהשרת שלך. הם צריכים להיות באותה רשת כמו המכשיר הזה, ו־${host} צריך להיות נגיש מהרשת הזו.""";

  /// ```dart
  /// "הטלוויזיה או הרמקול מושכים את השמע ישירות מהשרת שלך. הם צריכים להיות באותה רשת כמו המכשיר הזה, והשרת שלך צריך להיות נגיש מהרשת הזו."
  /// ```
  String get requirementsNoHost =>
      """הטלוויזיה או הרמקול מושכים את השמע ישירות מהשרת שלך. הם צריכים להיות באותה רשת כמו המכשיר הזה, והשרת שלך צריך להיות נגיש מהרשת הזו.""";

  /// ```dart
  /// "הפסקת ההעברה"
  /// ```
  String get stopCasting => """הפסקת ההעברה""";

  /// ```dart
  /// "לא ניתן להתחיל את ההעברה"
  /// ```
  String get cantStart => """לא ניתן להתחיל את ההעברה""";

  /// ```dart
  /// "לא ניתן להעביר סרטוני YouTube"
  /// ```
  String get notForYouTube => """לא ניתן להעביר סרטוני YouTube""";

  /// ```dart
  /// "שרת ה־Jukebox שלך ישן מדי להעברה. יש לעדכן את Jukebox בשרת."
  /// ```
  String get errorServerTooOld =>
      """שרת ה־Jukebox שלך ישן מדי להעברה. יש לעדכן את Jukebox בשרת.""";

  /// ```dart
  /// "לא התקבל קישור לטלוויזיה מהשרת. יש לבדוק את החיבור ולנסות שוב."
  /// ```
  String get errorLinkFailed =>
      """לא התקבל קישור לטלוויזיה מהשרת. יש לבדוק את החיבור ולנסות שוב.""";

  /// ```dart
  /// "הטלוויזיה לא הצליחה להשמיע את הפרק. כנראה שאין לה גישה אל ${host} מהרשת שלה."
  /// ```
  String errorReceiverFailed(String host) =>
      """הטלוויזיה לא הצליחה להשמיע את הפרק. כנראה שאין לה גישה אל ${host} מהרשת שלה.""";

  /// ```dart
  /// "הטלוויזיה לא הצליחה להשמיע את הפרק. כנראה שאין לה גישה לשרת שלך מהרשת שלה."
  /// ```
  String get errorReceiverFailedNoHost =>
      """הטלוויזיה לא הצליחה להשמיע את הפרק. כנראה שאין לה גישה לשרת שלך מהרשת שלה.""";

  /// ```dart
  /// "לא ניתן להתחבר אל ${device}."
  /// ```
  String errorConnectFailed(String device) =>
      """לא ניתן להתחבר אל ${device}.""";

  /// ```dart
  /// "לא ניתן להתחבר למכשיר."
  /// ```
  String get errorConnectFailedNoDevice => """לא ניתן להתחבר למכשיר.""";

  /// ```dart
  /// "החיבור לטלוויזיה אבד. הפרק מושהה במכשיר הזה."
  /// ```
  String get errorSessionDropped =>
      """החיבור לטלוויזיה אבד. הפרק מושהה במכשיר הזה.""";
}

class DownloadsMessagesHe extends DownloadsMessages {
  final MessagesHe _parent;
  const DownloadsMessagesHe(this._parent) : super(_parent);

  /// ```dart
  /// "הורדות"
  /// ```
  String get title => """הורדות""";

  /// ```dart
  /// "הורדה"
  /// ```
  String get download => """הורדה""";

  /// ```dart
  /// "הסרת ההורדה"
  /// ```
  String get removeDownload => """הסרת ההורדה""";

  /// ```dart
  /// "ביטול ההורדה"
  /// ```
  String get cancelDownload => """ביטול ההורדה""";

  /// ```dart
  /// "ניסיון הורדה חוזר"
  /// ```
  String get retryDownload => """ניסיון הורדה חוזר""";

  /// ```dart
  /// "הורד"
  /// ```
  String get onDevice => """הורד""";

  /// ```dart
  /// "ממתין להורדה"
  /// ```
  String get queued => """ממתין להורדה""";

  /// ```dart
  /// "ממתין ל-Wi-Fi"
  /// ```
  String get waitingForWifi => """ממתין ל-Wi-Fi""";

  /// ```dart
  /// "ההורדה נכשלה"
  /// ```
  String get failed => """ההורדה נכשלה""";

  /// ```dart
  /// "${percent}%"
  /// ```
  String percent(int percent) => """${percent}%""";

  /// ```dart
  /// "בהורדה"
  /// ```
  String get started => """בהורדה""";

  /// ```dart
  /// "ההורדה הוסרה"
  /// ```
  String get removed => """ההורדה הוסרה""";

  /// ```dart
  /// "${size} בשימוש במכשיר זה"
  /// ```
  String storageUsed(String size) => """${size} בשימוש במכשיר זה""";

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
  /// "אין הורדות"
  /// ```
  String get emptyTitle => """אין הורדות""";

  /// ```dart
  /// "אפשר להוריד פרקים וספרי שמע כדי להאזין בלי חיבור."
  /// ```
  String get emptyBody =>
      """אפשר להוריד פרקים וספרי שמע כדי להאזין בלי חיבור.""";

  /// ```dart
  /// "בהורדה"
  /// ```
  String get inProgress => """בהורדה""";

  /// ```dart
  /// "במכשיר זה"
  /// ```
  String get onThisDevice => """במכשיר זה""";

  /// ```dart
  /// "מחיקת מה שהושמע והסתיים"
  /// ```
  String get deletePlayed => """מחיקת מה שהושמע והסתיים""";

  /// ```dart
  /// "מחיקת הכול"
  /// ```
  String get deleteAll => """מחיקת הכול""";

  /// ```dart
  /// "מחיקה"
  /// ```
  String get delete => """מחיקה""";

  /// ```dart
  /// "למחוק את ההורדה?"
  /// ```
  String get deleteOneTitle => """למחוק את ההורדה?""";

  /// ```dart
  /// "הפרק נשאר בשרת שלך ואפשר להוריד אותו שוב."
  /// ```
  String get deleteOneBody => """הפרק נשאר בשרת שלך ואפשר להוריד אותו שוב.""";

  /// ```dart
  /// "הספר נשאר בשרת שלך ואפשר להוריד אותו שוב."
  /// ```
  String get deleteBookBody => """הספר נשאר בשרת שלך ואפשר להוריד אותו שוב.""";

  /// ```dart
  /// "למחוק את מה שסיימת?"
  /// ```
  String get deletePlayedTitle => """למחוק את מה שסיימת?""";

  /// ```dart
  /// "${_plural(count, one: 'הורדה אחת שהושמעה או הסתיימה תימחק מהמכשיר.', two: '2 הורדות שהושמעו או הסתיימו יימחקו מהמכשיר.', many: '${count} הורדות שהושמעו או הסתיימו יימחקו מהמכשיר.')}"
  /// ```
  String deletePlayedBody(int count) =>
      """${_plural(count, one: 'הורדה אחת שהושמעה או הסתיימה תימחק מהמכשיר.', two: '2 הורדות שהושמעו או הסתיימו יימחקו מהמכשיר.', many: '${count} הורדות שהושמעו או הסתיימו יימחקו מהמכשיר.')}""";

  /// ```dart
  /// "למחוק את כל ההורדות?"
  /// ```
  String get deleteAllTitle => """למחוק את כל ההורדות?""";

  /// ```dart
  /// "כל הפרקים וספרי השמע שהורדו יימחקו מהמכשיר. הם נשארים בשרת שלך."
  /// ```
  String get deleteAllBody =>
      """כל הפרקים וספרי השמע שהורדו יימחקו מהמכשיר. הם נשארים בשרת שלך.""";

  /// ```dart
  /// "אין מה שהושמע או הסתיים למחיקה"
  /// ```
  String get nothingPlayed => """אין מה שהושמע או הסתיים למחיקה""";

  /// ```dart
  /// "ההורדות שלך"
  /// ```
  String get offlineDownloads => """ההורדות שלך""";

  /// ```dart
  /// "הורדה דרך חבילת הגלישה"
  /// ```
  String get overMobileData => """הורדה דרך חבילת הגלישה""";

  /// ```dart
  /// "כשהאפשרות כבויה, ההורדות ממתינות ל-Wi-Fi."
  /// ```
  String get overMobileDataBody =>
      """כשהאפשרות כבויה, ההורדות ממתינות ל-Wi-Fi.""";

  /// ```dart
  /// "מוריד להאזנה בלי חיבור"
  /// ```
  String get notificationRunning => """מוריד להאזנה בלי חיבור""";

  /// ```dart
  /// "${done} מתוך ${total} קבצים"
  /// ```
  String filesDone(int done, int total) => """${done} מתוך ${total} קבצים""";

  /// ```dart
  /// "${_plural(count, one: 'קובץ אחד לא הורד', two: '2 קבצים לא הורדו', many: '${count} קבצים לא הורדו')}"
  /// ```
  String filesFailed(int count) =>
      """${_plural(count, one: 'קובץ אחד לא הורד', two: '2 קבצים לא הורדו', many: '${count} קבצים לא הורדו')}""";

  /// ```dart
  /// "קובץ ${number}"
  /// ```
  String fileNumber(int number) => """קובץ ${number}""";
}

class OnboardingMessagesHe extends OnboardingMessages {
  final MessagesHe _parent;
  const OnboardingMessagesHe(this._parent) : super(_parent);

  /// ```dart
  /// "הבא"
  /// ```
  String get next => """הבא""";

  /// ```dart
  /// "חזור"
  /// ```
  String get back => """חזור""";

  /// ```dart
  /// "דלג"
  /// ```
  String get skip => """דלג""";

  /// ```dart
  /// "שלב ${current} מתוך ${total}"
  /// ```
  String stepLabel(int current, int total) =>
      """שלב ${current} מתוך ${total}""";

  /// ```dart
  /// "מה חדש"
  /// ```
  String get welcomeUpdateTitle => """מה חדש""";

  /// ```dart
  /// "* דורש את Jukebox ל-Nextcloud בגרסה ${version}+"
  /// ```
  String serverRequirementNote(String version) =>
      """* דורש את Jukebox ל-Nextcloud בגרסה ${version}+""";
  DevOnboardingMessagesHe get dev => DevOnboardingMessagesHe(this);
}

class DevOnboardingMessagesHe extends DevOnboardingMessages {
  final OnboardingMessagesHe _parent;
  const DevOnboardingMessagesHe(this._parent) : super(_parent);

  /// ```dart
  /// "הפעל את כל התכונות"
  /// ```
  String get forceAllFeatures => """הפעל את כל התכונות""";
}

class NotificationsIntroMessagesHe extends NotificationsIntroMessages {
  final MessagesHe _parent;
  const NotificationsIntroMessagesHe(this._parent) : super(_parent);

  /// ```dart
  /// "הישאר מעודכן"
  /// ```
  String get title => """הישאר מעודכן""";

  /// ```dart
  /// "Jukebox יכולה להודיע לך על פעילות בחשבון ה-Nextcloud שלך. ההתראות נשלפות משרת ה-Nextcloud שלך — שום דבר לא עובר דרך Google או צד שלישי."
  /// ```
  String get body =>
      """Jukebox יכולה להודיע לך על פעילות בחשבון ה-Nextcloud שלך. ההתראות נשלפות משרת ה-Nextcloud שלך — שום דבר לא עובר דרך Google או צד שלישי.""";

  /// ```dart
  /// "התראות על פעילות"
  /// ```
  String get bullet1 => """התראות על פעילות""";

  /// ```dart
  /// "נשלפות ישירות מהשרת שלך"
  /// ```
  String get bullet2 => """נשלפות ישירות מהשרת שלך""";

  /// ```dart
  /// "עובד גם כשהאפליקציה סגורה"
  /// ```
  String get bullet3 => """עובד גם כשהאפליקציה סגורה""";

  /// ```dart
  /// "הפעל התראות"
  /// ```
  String get enableButton => """הפעל התראות""";

  /// ```dart
  /// "לא עכשיו"
  /// ```
  String get skipButton => """לא עכשיו""";

  /// ```dart
  /// "ההרשאה נדחתה"
  /// ```
  String get permissionDeniedTitle => """ההרשאה נדחתה""";

  /// ```dart
  /// "תוכל להפעיל התראות מאוחר יותר בהגדרות האפליקציה. אם המכשיר חוסם אותן, תצטרך לאשר אותן קודם בהגדרות המערכת."
  /// ```
  String get permissionDeniedBody =>
      """תוכל להפעיל התראות מאוחר יותר בהגדרות האפליקציה. אם המכשיר חוסם אותן, תצטרך לאשר אותן קודם בהגדרות המערכת.""";

  /// ```dart
  /// "אישור"
  /// ```
  String get ok => """אישור""";
}

class AboutMessagesHe extends AboutMessages {
  final MessagesHe _parent;
  const AboutMessagesHe(this._parent) : super(_parent);

  /// ```dart
  /// "אודות"
  /// ```
  String get title => """אודות""";

  /// ```dart
  /// "מפתח"
  /// ```
  String get developer => """מפתח""";

  /// ```dart
  /// "מה חדש"
  /// ```
  String get whatsNew => """מה חדש""";

  /// ```dart
  /// "קוד מקור"
  /// ```
  String get repository => """קוד מקור""";

  /// ```dart
  /// "אפליקציית Nextcloud"
  /// ```
  String get nextcloudApp => """אפליקציית Nextcloud""";

  /// ```dart
  /// "מדיניות פרטיות"
  /// ```
  String get privacyPolicy => """מדיניות פרטיות""";

  /// ```dart
  /// "משוב ובעיות"
  /// ```
  String get feedback => """משוב ובעיות""";

  /// ```dart
  /// "שרת Nextcloud"
  /// ```
  String get serverVersion => """שרת Nextcloud""";

  /// ```dart
  /// "Jukebox בשרת"
  /// ```
  String get jukeboxServerVersion => """Jukebox בשרת""";

  /// ```dart
  /// "לא ידוע"
  /// ```
  String get versionUnknown => """לא ידוע""";

  /// ```dart
  /// "קנו לי קפה"
  /// ```
  String get buyMeACoffee => """קנו לי קפה""";
}

class SettingsMessagesHe extends SettingsMessages {
  final MessagesHe _parent;
  const SettingsMessagesHe(this._parent) : super(_parent);

  /// ```dart
  /// "הגדרות האפליקציה"
  /// ```
  String get title => """הגדרות האפליקציה""";

  /// ```dart
  /// "חיפוש בהגדרות"
  /// ```
  String get searchHint => """חיפוש בהגדרות""";

  /// ```dart
  /// "אין הגדרות שמתאימות לחיפוש."
  /// ```
  String get searchEmpty => """אין הגדרות שמתאימות לחיפוש.""";

  /// ```dart
  /// "כללי"
  /// ```
  String get generalSection => """כללי""";

  /// ```dart
  /// "שפה, ערכת נושא וצבעים"
  /// ```
  String get generalSectionBody => """שפה, ערכת נושא וצבעים""";

  /// ```dart
  /// "שפה"
  /// ```
  String get language => """שפה""";

  /// ```dart
  /// "ברירת מחדל (שפת המערכת)"
  /// ```
  String get systemLanguage => """ברירת מחדל (שפת המערכת)""";

  /// ```dart
  /// "ערכת נושא"
  /// ```
  String get theme => """ערכת נושא""";
  ThemeNamesSettingsMessagesHe get themeNames =>
      ThemeNamesSettingsMessagesHe(this);

  /// ```dart
  /// "שימוש בצבע ערכת הנושא של Nextcloud"
  /// ```
  String get useServerThemeColor => """שימוש בצבע ערכת הנושא של Nextcloud""";

  /// ```dart
  /// "צביעת האפליקציה בצבע ערכת הנושא של משתמש ה-Nextcloud שלך. כבה כדי להשתמש בצבעים של האפליקציה עצמה."
  /// ```
  String get useServerThemeColorBody =>
      """צביעת האפליקציה בצבע ערכת הנושא של משתמש ה-Nextcloud שלך. כבה כדי להשתמש בצבעים של האפליקציה עצמה.""";

  /// ```dart
  /// "ניווט"
  /// ```
  String get navigation => """ניווט""";

  /// ```dart
  /// "אילו אזורים מוצגים, ובאיזה סדר"
  /// ```
  String get navigationBody => """אילו אזורים מוצגים, ובאיזה סדר""";

  /// ```dart
  /// "גרור כדי לשנות את הסדר. האזור הראשון נפתח כשהאפליקציה עולה."
  /// ```
  String get navigationHint =>
      """גרור כדי לשנות את הסדר. האזור הראשון נפתח כשהאפליקציה עולה.""";

  /// ```dart
  /// "לפחות אזור אחד נשאר מוצג"
  /// ```
  String get navigationLastSection => """לפחות אזור אחד נשאר מוצג""";

  /// ```dart
  /// "התראות"
  /// ```
  String get notificationsSection => """התראות""";

  /// ```dart
  /// "התראות וכל כמה זמן לבדוק פעילות"
  /// ```
  String get notificationsSectionBody => """התראות וכל כמה זמן לבדוק פעילות""";

  /// ```dart
  /// "הפעל התראות"
  /// ```
  String get enableNotifications => """הפעל התראות""";

  /// ```dart
  /// "הצגת התראות על פעילות בחשבון ה-Nextcloud שלך."
  /// ```
  String get enableNotificationsBody =>
      """הצגת התראות על פעילות בחשבון ה-Nextcloud שלך.""";

  /// ```dart
  /// "בדוק פעילות חדשה"
  /// ```
  String get pollInterval => """בדוק פעילות חדשה""";

  /// ```dart
  /// "כל 15 דקות"
  /// ```
  String get pollInterval15m => """כל 15 דקות""";

  /// ```dart
  /// "כל 30 דקות"
  /// ```
  String get pollInterval30m => """כל 30 דקות""";

  /// ```dart
  /// "כל שעה"
  /// ```
  String get pollInterval1h => """כל שעה""";

  /// ```dart
  /// "כל שעתיים"
  /// ```
  String get pollInterval2h => """כל שעתיים""";

  /// ```dart
  /// "כל 6 שעות"
  /// ```
  String get pollInterval6h => """כל 6 שעות""";

  /// ```dart
  /// "הרשאת ההתראות נדחתה. הפעל אותה בהגדרות המערכת."
  /// ```
  String get permissionDenied =>
      """הרשאת ההתראות נדחתה. הפעל אותה בהגדרות המערכת.""";

  /// ```dart
  /// "אופן קבלה"
  /// ```
  String get delivery => """אופן קבלה""";

  /// ```dart
  /// "בדיקות תקופתיות"
  /// ```
  String get deliveryPolling => """בדיקות תקופתיות""";

  /// ```dart
  /// "UnifiedPush"
  /// ```
  String get deliveryUnifiedPush => """UnifiedPush""";

  /// ```dart
  /// "Jukebox בודקת בשרת שלך פעילות חדשה לפי לוח זמנים."
  /// ```
  String get deliveryPollingBody =>
      """Jukebox בודקת בשרת שלך פעילות חדשה לפי לוח זמנים.""";

  /// ```dart
  /// "מתחבר דרך ${distributor}…"
  /// ```
  String deliveryConnecting(String distributor) =>
      """מתחבר דרך ${distributor}…""";

  /// ```dart
  /// "התראות מגיעות מיד דרך ${distributor}."
  /// ```
  String deliveryActive(String distributor) =>
      """התראות מגיעות מיד דרך ${distributor}.""";

  /// ```dart
  /// "אין מפיץ UnifiedPush זמין. Jukebox תבדוק לפי לוח זמנים עד שיוגדר מפיץ."
  /// ```
  String get deliveryNoDistributor =>
      """אין מפיץ UnifiedPush זמין. Jukebox תבדוק לפי לוח זמנים עד שיוגדר מפיץ.""";

  /// ```dart
  /// "השרת שלך לא תומך ב־web push. Jukebox תבדוק לפי לוח זמנים במקום."
  /// ```
  String get deliveryServerUnsupported =>
      """השרת שלך לא תומך ב־web push. Jukebox תבדוק לפי לוח זמנים במקום.""";

  /// ```dart
  /// "ההרשמה להתראות push נכשלה. Jukebox תבדוק לפי לוח זמנים במקום."
  /// ```
  String get deliveryFailed =>
      """ההרשמה להתראות push נכשלה. Jukebox תבדוק לפי לוח זמנים במקום.""";

  /// ```dart
  /// "התקנת מפיץ"
  /// ```
  String get noDistributorTitle => """התקנת מפיץ""";

  /// ```dart
  /// "UnifiedPush מעביר התראות דרך אפליקציית מפיץ נפרדת, כמו ntfy‏, NextPush או Sunup. יש להתקין אחת ולבחור שוב ב־UnifiedPush."
  /// ```
  String get noDistributorBody =>
      """UnifiedPush מעביר התראות דרך אפליקציית מפיץ נפרדת, כמו ntfy‏, NextPush או Sunup. יש להתקין אחת ולבחור שוב ב־UnifiedPush.""";

  /// ```dart
  /// "בחירת מפיץ"
  /// ```
  String get chooseDistributor => """בחירת מפיץ""";

  /// ```dart
  /// "מידע נוסף"
  /// ```
  String get learnMore => """מידע נוסף""";

  /// ```dart
  /// "השרת שלך לא תומך ב־web push. נדרש Nextcloud 34 ומעלה, עם web push מופעל בהגדרות ניהול ← התראות."
  /// ```
  String get serverNoWebPush =>
      """השרת שלך לא תומך ב־web push. נדרש Nextcloud 34 ומעלה, עם web push מופעל בהגדרות ניהול ← התראות.""";

  /// ```dart
  /// "זה לוקח יותר זמן מהרגיל. יש לוודא ש־${distributor} פועלת ומחוברת לשרת שלה."
  /// ```
  String connectingSlow(String distributor) =>
      """זה לוקח יותר זמן מהרגיל. יש לוודא ש־${distributor} פועלת ומחוברת לשרת שלה.""";

  /// ```dart
  /// "התראות מיידיות פעילות."
  /// ```
  String get deliveryEnabled => """התראות מיידיות פעילות.""";

  /// ```dart
  /// "הגדרת UnifiedPush"
  /// ```
  String get pushSetup => """הגדרת UnifiedPush""";

  /// ```dart
  /// "מה נדרש להתראות מיידיות"
  /// ```
  String get pushSetupSubtitle => """מה נדרש להתראות מיידיות""";

  /// ```dart
  /// "יש להתקין אפליקציית מפיץ של UnifiedPush, כמו ntfy‏, NextPush או Sunup."
  /// ```
  String get pushSetupStep1 =>
      """יש להתקין אפליקציית מפיץ של UnifiedPush, כמו ntfy‏, NextPush או Sunup.""";

  /// ```dart
  /// "השרת צריך Nextcloud 34 ומעלה, עם web push שמנהל המערכת אישר בהגדרות ניהול ← התראות."
  /// ```
  String get pushSetupStep2 =>
      """השרת צריך Nextcloud 34 ומעלה, עם web push שמנהל המערכת אישר בהגדרות ניהול ← התראות.""";

  /// ```dart
  /// "יש לבחור UnifiedPush תחת אופן קבלה, ואז את המפיץ."
  /// ```
  String get pushSetupStep3 =>
      """יש לבחור UnifiedPush תחת אופן קבלה, ואז את המפיץ.""";

  /// ```dart
  /// "Jukebox ממשיכה לבדוק לפי לוח זמנים עד שהשרת מאשר את המינוי."
  /// ```
  String get pushSetupNote =>
      """Jukebox ממשיכה לבדוק לפי לוח זמנים עד שהשרת מאשר את המינוי.""";

  /// ```dart
  /// "חיבור שעון Wear OS והתחברות בו"
  /// ```
  String get watchSubtitle => """חיבור שעון Wear OS והתחברות בו""";
  DiagnosticsSettingsMessagesHe get diagnostics =>
      DiagnosticsSettingsMessagesHe(this);
}

class ThemeNamesSettingsMessagesHe extends ThemeNamesSettingsMessages {
  final SettingsMessagesHe _parent;
  const ThemeNamesSettingsMessagesHe(this._parent) : super(_parent);

  /// ```dart
  /// "ברירת מחדל (המערכת)"
  /// ```
  String get system => """ברירת מחדל (המערכת)""";

  /// ```dart
  /// "בהיר"
  /// ```
  String get light => """בהיר""";

  /// ```dart
  /// "כהה"
  /// ```
  String get dark => """כהה""";
}

class DiagnosticsSettingsMessagesHe extends DiagnosticsSettingsMessages {
  final SettingsMessagesHe _parent;
  const DiagnosticsSettingsMessagesHe(this._parent) : super(_parent);

  /// ```dart
  /// "יומני אבחון"
  /// ```
  String get title => """יומני אבחון""";

  /// ```dart
  /// "צפייה ושיתוף של יומן אנונימי לדיווח על תקלות"
  /// ```
  String get subtitle => """צפייה ושיתוף של יומן אנונימי לדיווח על תקלות""";

  /// ```dart
  /// "Jukebox שומרת במכשיר הזה יומן קצר של הבקשות, הסנכרונים והשגיאות שלה. כתובות שרת, שמות משתמש, סיסמאות ואסימונים מוסתרים, ותוכן הספרייה שלך לעולם לא נרשם. אפשר לשתף אותו כשמדווחים על בעיה."
  /// ```
  String get body =>
      """Jukebox שומרת במכשיר הזה יומן קצר של הבקשות, הסנכרונים והשגיאות שלה. כתובות שרת, שמות משתמש, סיסמאות ואסימונים מוסתרים, ותוכן הספרייה שלך לעולם לא נרשם. אפשר לשתף אותו כשמדווחים על בעיה.""";

  /// ```dart
  /// "המכשיר הזה"
  /// ```
  String get thisDevice => """המכשיר הזה""";

  /// ```dart
  /// "שעון"
  /// ```
  String get watch => """שעון""";

  /// ```dart
  /// "בעיות בלבד"
  /// ```
  String get problemsOnly => """בעיות בלבד""";

  /// ```dart
  /// "עדיין לא נרשם דבר"
  /// ```
  String get empty => """עדיין לא נרשם דבר""";

  /// ```dart
  /// "היומן הועתק"
  /// ```
  String get copied => """היומן הועתק""";

  /// ```dart
  /// "שיתוף"
  /// ```
  String get share => """שיתוף""";

  /// ```dart
  /// "לא ניתן היה לשתף את היומן"
  /// ```
  String get shareFailed => """לא ניתן היה לשתף את היומן""";

  /// ```dart
  /// "לנקות את היומן?"
  /// ```
  String get clearTitle => """לנקות את היומן?""";

  /// ```dart
  /// "פעולה זו מוחקת את כל מה שנרשם במכשיר הזה עד עכשיו."
  /// ```
  String get clearBody =>
      """פעולה זו מוחקת את כל מה שנרשם במכשיר הזה עד עכשיו.""";

  /// ```dart
  /// "פונה לשעון…"
  /// ```
  String get watchLoading => """פונה לשעון…""";

  /// ```dart
  /// "לא ניתן היה להתחבר לשעון. יש לפתוח את Jukebox בשעון ולנסות שוב."
  /// ```
  String get watchUnavailable =>
      """לא ניתן היה להתחבר לשעון. יש לפתוח את Jukebox בשעון ולנסות שוב.""";
}

class NotificationsMessagesHe extends NotificationsMessages {
  final MessagesHe _parent;
  const NotificationsMessagesHe(this._parent) : super(_parent);

  /// ```dart
  /// "התראות"
  /// ```
  String get title => """התראות""";

  /// ```dart
  /// "אין התראות חדשות."
  /// ```
  String get empty => """אין התראות חדשות.""";

  /// ```dart
  /// "טעינת ההתראות נכשלה."
  /// ```
  String get failedToLoad => """טעינת ההתראות נכשלה.""";

  /// ```dart
  /// "סגור הכל"
  /// ```
  String get dismissAll => """סגור הכל""";

  /// ```dart
  /// "הרגע"
  /// ```
  String get justNow => """הרגע""";

  /// ```dart
  /// "ההתראה נדחתה"
  /// ```
  String get dismissed => """ההתראה נדחתה""";

  /// ```dart
  /// "לפני ${count} ד׳"
  /// ```
  String minutesAgo(int count) => """לפני ${count} ד׳""";

  /// ```dart
  /// "לפני ${count} שע׳"
  /// ```
  String hoursAgo(int count) => """לפני ${count} שע׳""";

  /// ```dart
  /// "לפני ${count} י׳"
  /// ```
  String daysAgo(int count) => """לפני ${count} י׳""";
}

class ShareMessagesHe extends ShareMessages {
  final MessagesHe _parent;
  const ShareMessagesHe(this._parent) : super(_parent);

  /// ```dart
  /// "שיתוף ל-Jukebox"
  /// ```
  String get title => """שיתוף ל-Jukebox""";

  /// ```dart
  /// "הרשמה"
  /// ```
  String get subscribe => """הרשמה""";

  /// ```dart
  /// "שמירה ב-Jukebox"
  /// ```
  String get save => """שמירה ב-Jukebox""";

  /// ```dart
  /// "מעקב אחרי הערוץ"
  /// ```
  String get follow => """מעקב אחרי הערוץ""";

  /// ```dart
  /// "הוספה לרשימת השמעה"
  /// ```
  String get addToPlaylist => """הוספה לרשימת השמעה""";

  /// ```dart
  /// "פודקאסט"
  /// ```
  String get kindPodcast => """פודקאסט""";

  /// ```dart
  /// "סרטון YouTube"
  /// ```
  String get kindYouTubeVideo => """סרטון YouTube""";

  /// ```dart
  /// "ערוץ YouTube"
  /// ```
  String get kindYouTubeChannel => """ערוץ YouTube""";

  /// ```dart
  /// "פלייליסט YouTube"
  /// ```
  String get kindYouTubePlaylist => """פלייליסט YouTube""";

  /// ```dart
  /// "שידור רדיו"
  /// ```
  String get kindRadio => """שידור רדיו""";

  /// ```dart
  /// "Jukebox לא יכול להשתמש בקישור הזה"
  /// ```
  String get unsupported => """Jukebox לא יכול להשתמש בקישור הזה""";

  /// ```dart
  /// "אפשר לשתף ל-Jukebox פיד של פודקאסט, סרטון או ערוץ YouTube, או שידור רדיו."
  /// ```
  String get unsupportedHint =>
      """אפשר לשתף ל-Jukebox פיד של פודקאסט, סרטון או ערוץ YouTube, או שידור רדיו.""";

  /// ```dart
  /// "Jukebox שומר סרטונים וערוצים של YouTube, לא פלייליסטים. אפשר לשתף סרטון מהפלייליסט הזה, או את הערוץ שלו."
  /// ```
  String get youtubePlaylistHint =>
      """Jukebox שומר סרטונים וערוצים של YouTube, לא פלייליסטים. אפשר לשתף סרטון מהפלייליסט הזה, או את הערוץ שלו.""";

  /// ```dart
  /// "הוספת התחנה מחיפוש הרדיו"
  /// ```
  String get radioTitle => """הוספת התחנה מחיפוש הרדיו""";

  /// ```dart
  /// "Jukebox מוסיף תחנות רדיו שהוא מוצא במדריך התחנות שלו. אפשר לחפש את התחנה הזו ברדיו ב-Jukebox באתר."
  /// ```
  String get radioHint =>
      """Jukebox מוסיף תחנות רדיו שהוא מוצא במדריך התחנות שלו. אפשר לחפש את התחנה הזו ברדיו ב-Jukebox באתר.""";

  /// ```dart
  /// "נרשמת"
  /// ```
  String get subscribed => """נרשמת""";

  /// ```dart
  /// "כבר נרשמת לפודקאסט הזה"
  /// ```
  String get alreadySubscribed => """כבר נרשמת לפודקאסט הזה""";

  /// ```dart
  /// "נשמר ב-Jukebox"
  /// ```
  String get saved => """נשמר ב-Jukebox""";

  /// ```dart
  /// "הערוץ הזה ברשימת המעקב שלך"
  /// ```
  String get following => """הערוץ הזה ברשימת המעקב שלך""";

  /// ```dart
  /// "נוסף ל-„${name}”"
  /// ```
  String addedTo(String name) => """נוסף ל-„${name}”""";

  /// ```dart
  /// "אין לך רשימות השמעה להוסיף אליהן."
  /// ```
  String get noPlaylists => """אין לך רשימות השמעה להוסיף אליהן.""";

  /// ```dart
  /// "לשם כך צריך את השרת שלך. כדאי לבדוק את החיבור ולנסות שוב."
  /// ```
  String get needsServer =>
      """לשם כך צריך את השרת שלך. כדאי לבדוק את החיבור ולנסות שוב.""";

  /// ```dart
  /// "משהו השתבש. כדאי לנסות שוב."
  /// ```
  String get failed => """משהו השתבש. כדאי לנסות שוב.""";

  /// ```dart
  /// "לצפות"
  /// ```
  String get watch => """לצפות""";
}

class SearchMessagesHe extends SearchMessages {
  final MessagesHe _parent;
  const SearchMessagesHe(this._parent) : super(_parent);

  /// ```dart
  /// "חיפוש"
  /// ```
  String get title => """חיפוש""";

  /// ```dart
  /// "חיפוש בספרייה שלך"
  /// ```
  String get hint => """חיפוש בספרייה שלך""";

  /// ```dart
  /// "מוזיקה"
  /// ```
  String get kindMusic => """מוזיקה""";

  /// ```dart
  /// "סרטונים"
  /// ```
  String get kindVideos => """סרטונים""";

  /// ```dart
  /// "פודקאסטים"
  /// ```
  String get kindPodcasts => """פודקאסטים""";

  /// ```dart
  /// "ספרי שמע"
  /// ```
  String get kindAudiobooks => """ספרי שמע""";

  /// ```dart
  /// "רדיו"
  /// ```
  String get kindRadio => """רדיו""";

  /// ```dart
  /// "שירים"
  /// ```
  String get groupTracks => """שירים""";

  /// ```dart
  /// "אלבומים"
  /// ```
  String get groupAlbums => """אלבומים""";

  /// ```dart
  /// "אמנים"
  /// ```
  String get groupArtists => """אמנים""";

  /// ```dart
  /// "פודקאסטים"
  /// ```
  String get groupPodcasts => """פודקאסטים""";

  /// ```dart
  /// "פרקי פודקאסטים"
  /// ```
  String get groupEpisodes => """פרקי פודקאסטים""";

  /// ```dart
  /// "ספרי שמע"
  /// ```
  String get groupAudiobooks => """ספרי שמע""";

  /// ```dart
  /// "סרטונים"
  /// ```
  String get groupVideos => """סרטונים""";

  /// ```dart
  /// "תחנות רדיו"
  /// ```
  String get groupStations => """תחנות רדיו""";

  /// ```dart
  /// "יש להקליד לפחות שני תווים כדי לחפש."
  /// ```
  String get typeMore => """יש להקליד לפחות שני תווים כדי לחפש.""";

  /// ```dart
  /// "שום דבר בספרייה שלך לא תואם ל-„${query}”."
  /// ```
  String nothingFound(String query) =>
      """שום דבר בספרייה שלך לא תואם ל-„${query}”.""";

  /// ```dart
  /// "לא ניתן היה לחפש בספרייה שלך"
  /// ```
  String get failed => """לא ניתן היה לחפש בספרייה שלך""";

  /// ```dart
  /// "חיפושים אחרונים"
  /// ```
  String get recent => """חיפושים אחרונים""";

  /// ```dart
  /// "ניקוי החיפושים האחרונים"
  /// ```
  String get clearRecent => """ניקוי החיפושים האחרונים""";

  /// ```dart
  /// "הסרה מהחיפושים האחרונים"
  /// ```
  String get forgetRecent => """הסרה מהחיפושים האחרונים""";

  /// ```dart
  /// "פתיחה באתר"
  /// ```
  String get openOnWeb => """פתיחה באתר""";

  /// ```dart
  /// "מעבר לאלבום"
  /// ```
  String get goToAlbum => """מעבר לאלבום""";

  /// ```dart
  /// "השיר הזה לא נמצא"
  /// ```
  String get trackFailed => """השיר הזה לא נמצא""";
}

class SyncMessagesHe extends SyncMessages {
  final MessagesHe _parent;
  const SyncMessagesHe(this._parent) : super(_parent);

  /// ```dart
  /// "לא מקוון"
  /// ```
  String get offline => """לא מקוון""";

  /// ```dart
  /// "מסנכרן שינויים…"
  /// ```
  String get syncing => """מסנכרן שינויים…""";

  /// ```dart
  /// "כל השינויים נשמרו"
  /// ```
  String get synced => """כל השינויים נשמרו""";

  /// ```dart
  /// "${_plural(count, one: 'שינוי אחד ממתין לסנכרון', two: '2 שינויים ממתינים לסנכרון', many: '${count} שינויים ממתינים לסנכרון')}"
  /// ```
  String pendingChanges(int count) =>
      """${_plural(count, one: 'שינוי אחד ממתין לסנכרון', two: '2 שינויים ממתינים לסנכרון', many: '${count} שינויים ממתינים לסנכרון')}""";

  /// ```dart
  /// "לא ניתן היה לסנכרן את השינויים"
  /// ```
  String get syncError => """לא ניתן היה לסנכרן את השינויים""";

  /// ```dart
  /// "לא ניתן היה לשמור את „${name}”: השרת דחה את השינוי (${status})."
  /// ```
  String refusedNamed(String name, int status) =>
      """לא ניתן היה לשמור את „${name}”: השרת דחה את השינוי (${status}).""";

  /// ```dart
  /// "לא ניתן היה לשמור שינוי: השרת דחה אותו (${status})."
  /// ```
  String refusedOne(int status) =>
      """לא ניתן היה לשמור שינוי: השרת דחה אותו (${status}).""";

  /// ```dart
  /// "לא ניתן היה לשמור ${count} שינויים: השרת דחה אותם (${status})."
  /// ```
  String refusedMany(int count, int status) =>
      """לא ניתן היה לשמור ${count} שינויים: השרת דחה אותם (${status}).""";

  /// ```dart
  /// "לא ניתן היה לשמור את „${name}”. השרת השיב: ${reason}"
  /// ```
  String refusedNamedSaying(String name, String reason) =>
      """לא ניתן היה לשמור את „${name}”. השרת השיב: ${reason}""";

  /// ```dart
  /// "לא ניתן היה לשמור שינוי. השרת השיב: ${reason}"
  /// ```
  String refusedOneSaying(String reason) =>
      """לא ניתן היה לשמור שינוי. השרת השיב: ${reason}""";

  /// ```dart
  /// "לא ניתן היה לשמור ${count} שינויים. השרת השיב: ${reason}"
  /// ```
  String refusedManySaying(int count, String reason) =>
      """לא ניתן היה לשמור ${count} שינויים. השרת השיב: ${reason}""";

  /// ```dart
  /// "לא ניתן היה לשמור את „${name}”: השרת נכשל שוב ושוב."
  /// ```
  String failedNamed(String name) =>
      """לא ניתן היה לשמור את „${name}”: השרת נכשל שוב ושוב.""";

  /// ```dart
  /// "לא ניתן היה לשמור שינוי: השרת נכשל שוב ושוב."
  /// ```
  String get failedOne => """לא ניתן היה לשמור שינוי: השרת נכשל שוב ושוב.""";

  /// ```dart
  /// "לא ניתן היה לשמור ${count} שינויים: השרת נכשל שוב ושוב."
  /// ```
  String failedMany(int count) =>
      """לא ניתן היה לשמור ${count} שינויים: השרת נכשל שוב ושוב.""";

  /// ```dart
  /// "נסה שוב"
  /// ```
  String get retry => """נסה שוב""";
}

class WearMessagesHe extends WearMessages {
  final MessagesHe _parent;
  const WearMessagesHe(this._parent) : super(_parent);

  /// ```dart
  /// "מחובר בתור ${name}"
  /// ```
  String signedInAs(String name) => """מחובר בתור ${name}""";

  /// ```dart
  /// "היכנס מהטלפון שלך"
  /// ```
  String get notSignedIn => """היכנס מהטלפון שלך""";

  /// ```dart
  /// "חשבון"
  /// ```
  String get account => """חשבון""";

  /// ```dart
  /// "פתיחה בטלפון"
  /// ```
  String get openOnPhone => """פתיחה בטלפון""";

  /// ```dart
  /// "בדוק את הטלפון שלך"
  /// ```
  String get openedOnPhone => """בדוק את הטלפון שלך""";

  /// ```dart
  /// "לא הצלחנו להגיע לטלפון שלך"
  /// ```
  String get openOnPhoneFailed => """לא הצלחנו להגיע לטלפון שלך""";

  /// ```dart
  /// "$count ממתינים"
  /// ```
  String queued(int count) => """$count ממתינים""";

  /// ```dart
  /// "הגדרת Jukebox"
  /// ```
  String get setupTitle => """הגדרת Jukebox""";

  /// ```dart
  /// "ההתחברות נעשית מהטלפון — אין מה להקליד כאן."
  /// ```
  String get setupBody => """ההתחברות נעשית מהטלפון — אין מה להקליד כאן.""";

  /// ```dart
  /// "אין חיבור לטלפון"
  /// ```
  String get setupNoLink => """אין חיבור לטלפון""";

  /// ```dart
  /// "השעון הזה לא מצליח להגיע לטלפון. Jukebox זקוק לאחד כדי להתחבר."
  /// ```
  String get setupNoLinkBody =>
      """השעון הזה לא מצליח להגיע לטלפון. Jukebox זקוק לאחד כדי להתחבר.""";

  /// ```dart
  /// "חבר את הטלפון שלך"
  /// ```
  String get setupNoPhone => """חבר את הטלפון שלך""";

  /// ```dart
  /// "קרב את הטלפון והשאר את המסך הזה פתוח."
  /// ```
  String get setupNoPhoneBody => """קרב את הטלפון והשאר את המסך הזה פתוח.""";

  /// ```dart
  /// "היכנס קודם מהטלפון שלך"
  /// ```
  String get setupPhoneSignedOut => """היכנס קודם מהטלפון שלך""";

  /// ```dart
  /// "הטלפון שלך עדיין לא מחובר ל-Jukebox."
  /// ```
  String get setupPhoneSignedOutBody =>
      """הטלפון שלך עדיין לא מחובר ל-Jukebox.""";

  /// ```dart
  /// "מביאים את הספרייה שלך"
  /// ```
  String get setupSyncing => """מביאים את הספרייה שלך""";

  /// ```dart
  /// "כמעט מוכן."
  /// ```
  String get setupSyncingBody => """כמעט מוכן.""";

  /// ```dart
  /// "$count עדיין לא נשלחו"
  /// ```
  String signOutPending(int count) => """$count עדיין לא נשלחו""";

  /// ```dart
  /// "לשלוח קודם"
  /// ```
  String get signOutWait => """לשלוח קודם""";

  /// ```dart
  /// "שולח…"
  /// ```
  String get signOutSending => """שולח…""";

  /// ```dart
  /// "להתנתק בכל זאת"
  /// ```
  String get signOutAnyway => """להתנתק בכל זאת""";

  /// ```dart
  /// "להתנתק?"
  /// ```
  String get signOutTitle => """להתנתק?""";

  /// ```dart
  /// "השעון יתנתק. הטלפון שלך יישאר מחובר."
  /// ```
  String get signOutBody => """השעון יתנתק. הטלפון שלך יישאר מחובר.""";

  /// ```dart
  /// "הגדרות"
  /// ```
  String get settings => """הגדרות""";

  /// ```dart
  /// "רענון"
  /// ```
  String get refreshInterval => """רענון""";

  /// ```dart
  /// "כבוי"
  /// ```
  String get refreshOff => """כבוי""";

  /// ```dart
  /// "$count שניות"
  /// ```
  String refreshSeconds(int count) => """$count שניות""";

  /// ```dart
  /// "$count דקות"
  /// ```
  String refreshMinutes(int count) => """$count דקות""";

  /// ```dart
  /// "הכול נשמר"
  /// ```
  String get allSaved => """הכול נשמר""";

  /// ```dart
  /// "סונכרן ${when}"
  /// ```
  String syncedAgo(String when) => """סונכרן ${when}""";

  /// ```dart
  /// "ממש עכשיו"
  /// ```
  String get agoJustNow => """ממש עכשיו""";

  /// ```dart
  /// "לפני $count דק׳"
  /// ```
  String agoMinutes(int count) => """לפני $count דק׳""";

  /// ```dart
  /// "לפני $count ש׳"
  /// ```
  String agoHours(int count) => """לפני $count ש׳""";

  /// ```dart
  /// "לפני $count י׳"
  /// ```
  String agoDays(int count) => """לפני $count י׳""";

  /// ```dart
  /// "הגדרה מחדש"
  /// ```
  String get setUpAgain => """הגדרה מחדש""";

  /// ```dart
  /// "הטלפון שלך צריך לחבר את השעון מחדש."
  /// ```
  String get sessionExpiredShort => """הטלפון שלך צריך לחבר את השעון מחדש.""";

  /// ```dart
  /// "צריך חיבור"
  /// ```
  String get needsConnection => """צריך חיבור""";

  /// ```dart
  /// "השרת צריך Wi-Fi"
  /// ```
  String get needsWifi => """השרת צריך Wi-Fi""";

  /// ```dart
  /// "כתר"
  /// ```
  String get crown => """כתר""";

  /// ```dart
  /// "גלילה ברשימה"
  /// ```
  String get crownScrollsList => """גלילה ברשימה""";

  /// ```dart
  /// "מעבר בין דפים"
  /// ```
  String get crownTurnsPages => """מעבר בין דפים""";

  /// ```dart
  /// "כניסה עם QR"
  /// ```
  String get qrSignIn => """כניסה עם QR""";

  /// ```dart
  /// "השרת שלך"
  /// ```
  String get qrServer => """השרת שלך""";

  /// ```dart
  /// "הצגת הקוד"
  /// ```
  String get qrShowCode => """הצגת הקוד""";

  /// ```dart
  /// "לא הצלחנו להגיע לשרת הזה"
  /// ```
  String get qrUnreachable => """לא הצלחנו להגיע לשרת הזה""";

  /// ```dart
  /// "הקוד פג"
  /// ```
  String get qrExpired => """הקוד פג""";

  /// ```dart
  /// "לא ניתן לשמור את ההתחברות בשעון הזה"
  /// ```
  String get qrNotSaved => """לא ניתן לשמור את ההתחברות בשעון הזה""";

  /// ```dart
  /// "להתחיל מחדש"
  /// ```
  String get qrStartOver => """להתחיל מחדש""";

  /// ```dart
  /// "‏${host} שלח אישור שהשעון הזה לא יכול לאמת. תנו בו אמון רק אם טביעת האצבע היא זו שציפיתם לה."
  /// ```
  String certUntrustedBody(String host) =>
      """‏${host} שלח אישור שהשעון הזה לא יכול לאמת. תנו בו אמון רק אם טביעת האצבע היא זו שציפיתם לה.""";

  /// ```dart
  /// "השרת לא מאומת"
  /// ```
  String get certUntrustedShort => """השרת לא מאומת""";

  /// ```dart
  /// "כתובת השרת השתנתה"
  /// ```
  String get serverMovedShort => """כתובת השרת השתנתה""";

  /// ```dart
  /// "לתת אמון באישור"
  /// ```
  String get trustCertificate => """לתת אמון באישור""";

  /// ```dart
  /// "לתת אמון"
  /// ```
  String get certTrust => """לתת אמון""";

  /// ```dart
  /// "לא הצלחנו לקרוא את האישור של השרת"
  /// ```
  String get certUnreadable => """לא הצלחנו לקרוא את האישור של השרת""";

  /// ```dart
  /// "התראות"
  /// ```
  String get notifications => """התראות""";

  /// ```dart
  /// "מותרות"
  /// ```
  String get notificationsAllowed => """מותרות""";

  /// ```dart
  /// "חסומות"
  /// ```
  String get notificationsBlocked => """חסומות""";

  /// ```dart
  /// "לפי הטלפון"
  /// ```
  String get followPhone => """לפי הטלפון""";

  /// ```dart
  /// "צבע הדגשה"
  /// ```
  String get accent => """צבע הדגשה""";

  /// ```dart
  /// "צבע ה־Nextcloud שלך"
  /// ```
  String get accentServer => """צבע ה־Nextcloud שלך""";

  /// ```dart
  /// "צבע Jukebox"
  /// ```
  String get accentApp => """צבע Jukebox""";

  /// ```dart
  /// "בית"
  /// ```
  String get home => """בית""";

  /// ```dart
  /// "אין מה להציג"
  /// ```
  String get homeEmpty => """אין מה להציג""";
}

class WatchMessagesHe extends WatchMessages {
  final MessagesHe _parent;
  const WatchMessagesHe(this._parent) : super(_parent);

  /// ```dart
  /// "שעון"
  /// ```
  String get title => """שעון""";

  /// ```dart
  /// "${name} מבקש להתחבר"
  /// ```
  String requestTitle(String name) => """${name} מבקש להתחבר""";

  /// ```dart
  /// "הוא ישתמש בחשבון ${account} בשרת ${server}."
  /// ```
  String requestBody(String account, String server) =>
      """הוא ישתמש בחשבון ${account} בשרת ${server}.""";

  /// ```dart
  /// "יש לאשר רק אם השעון שלך. הוא יקבל לחשבון שלך את אותה גישה שיש לטלפון הזה."
  /// ```
  String get requestWarning =>
      """יש לאשר רק אם השעון שלך. הוא יקבל לחשבון שלך את אותה גישה שיש לטלפון הזה.""";

  /// ```dart
  /// "אישור"
  /// ```
  String get allow => """אישור""";

  /// ```dart
  /// "דחייה"
  /// ```
  String get deny => """דחייה""";

  /// ```dart
  /// "מחברים את השעון שלך"
  /// ```
  String get transferring => """מחברים את השעון שלך""";

  /// ```dart
  /// "השאר את המסך הזה פתוח עד שיסתיים."
  /// ```
  String get transferringBody => """השאר את המסך הזה פתוח עד שיסתיים.""";

  /// ```dart
  /// "השעון שלך מחובר"
  /// ```
  String get pairedSnack => """השעון שלך מחובר""";

  /// ```dart
  /// "לא הצלחנו להגיע לשעון שלך"
  /// ```
  String get pairFailedSnack => """לא הצלחנו להגיע לשעון שלך""";

  /// ```dart
  /// "פתח את Jukebox בשעון והקש על ״פתיחה בטלפון״. הבקשה תופיע כאן."
  /// ```
  String get waitingBody =>
      """פתח את Jukebox בשעון והקש על ״פתיחה בטלפון״. הבקשה תופיע כאן.""";

  /// ```dart
  /// "השעון שלך מחובר ונשאר מסונכרן עם הטלפון הזה."
  /// ```
  String get pairedBody => """השעון שלך מחובר ונשאר מסונכרן עם הטלפון הזה.""";

  /// ```dart
  /// "מחובר"
  /// ```
  String get pairedStatus => """מחובר""";

  /// ```dart
  /// "השעון שלך"
  /// ```
  String get unnamedWatch => """השעון שלך""";

  /// ```dart
  /// "ניתוק השעון"
  /// ```
  String get unpair => """ניתוק השעון""";

  /// ```dart
  /// "ניתוק השעון הזה והפסקת הסנכרון אליו"
  /// ```
  String get unpairSubtitle => """ניתוק השעון הזה והפסקת הסנכרון אליו""";

  /// ```dart
  /// "לנתק את השעון הזה?"
  /// ```
  String get unpairTitle => """לנתק את השעון הזה?""";

  /// ```dart
  /// "השעון יתנתק וישכח את החשבון שלך. אפשר להגדיר אותו מחדש בכל עת."
  /// ```
  String get unpairBody =>
      """השעון יתנתק וישכח את החשבון שלך. אפשר להגדיר אותו מחדש בכל עת.""";
}

Map<String, String> get messagesHeMap => {
  """common.appTitle""": """Jukebox""",
  """common.add""": """הוספה""",
  """common.cancel""": """ביטול""",
  """common.retry""": """נסה שוב""",
  """common.refresh""": """רענון""",
  """common.logout""": """התנתקות""",
  """common.copy""": """העתק""",
  """common.copied""": """הועתק""",
  """common.closeDialog""": """סיום""",
  """common.dismiss""": """סגור""",
  """common.selectAll""": """בחר הכל""",
  """common.clearSelection""": """נקה בחירה""",
  """common.search""": """חיפוש""",
  """common.clear""": """נקה""",
  """common.more""": """עוד""",
  """common.sort""": """מיון""",
  """common.sortName""": """שם""",
  """common.sortTitle""": """כותרת""",
  """common.sortArtist""": """אמן""",
  """common.sortAuthor""": """מחבר""",
  """common.sortChannel""": """ערוץ""",
  """common.sortCountry""": """מדינה""",
  """common.sortNewest""": """החדשים ביותר קודם""",
  """common.sortMostSongs""": """הכי הרבה שירים""",
  """common.sortMostItems""": """הכי הרבה פריטים""",
  """common.sortRecentlyAdded""": """נוספו לאחרונה""",
  """common.sortRecentlyChanged""": """שונו לאחרונה""",
  """common.sortYear""": """שנה""",
  """common.permissionDenied""": """אין לך הרשאה לבצע פעולה זו""",
  """common.sessionExpiredTitle""": """ההתחברות פגה""",
  """common.sessionExpiredBody""":
      """השרת כבר לא מקבל את ההתחברות שלך. הנתונים שלך עדיין כאן, וכל שינוי ימתין עד שתתחבר מחדש.""",
  """common.signInAgain""": """התחברות מחדש""",
  """common.serverMovedTitle""": """כתובת השרת השתנתה""",
  """common.serverMovedUnknownBody""":
      """השרת שלך מפנה שינויים לכתובת אחרת, ולכן אי אפשר לשמור אותם. הם ממתינים כאן עד להתחברות מחדש עם הכתובת הנוכחית של השרת.""",
  """common.useNewAddress""": """שימוש בכתובת החדשה""",
  """common.undo""": """בטל""",
  """common.searchHint""": """הקלד לסינון...""",
  """common.clearSearch""": """נקה חיפוש""",
  """login.connectToNextcloud""": """התחבר לשרת ה-Nextcloud שלך""",
  """login.serverUrl""": """כתובת השרת""",
  """login.serverUrlHint""": """cloud.example.com""",
  """login.connect""": """התחבר""",
  """login.waitingForAuth""": """ממתין לאימות...
אנא השלם את ההתחברות בדפדפן.""",
  """login.couldNotConnect""": """לא ניתן להתחבר לשרת. אנא בדוק את הכתובת.""",
  """login.loginFailed""": """ההתחברות נכשלה. אנא נסה שוב.""",
  """login.seeDetails""": """הצג פרטים""",
  """login.errorDetailsTitle""": """פרטי השגיאה""",
  """login.untrustedCertTitle""": """תעודה לא מהימנה""",
  """login.untrustedCertWarning""":
      """סמוך על התעודה הזו רק אם אתה מזהה את הטביעה הדיגיטלית. סמיכה על תעודה לא צפויה עלולה לאפשר לתוקף לקרוא את התעבורה שלך.""",
  """login.trustCertificate""": """סמוך על התעודה""",
  """login.certFingerprint""": """טביעה דיגיטלית SHA-256""",
  """login.certSubject""": """נושא""",
  """login.certIssuer""": """מנפיק""",
  """login.certValidity""": """בתוקף""",
  """login.useAppPassword""": """התחברות באמצעות סיסמת יישום""",
  """login.useBrowserLogin""": """התחברות באמצעות הדפדפן""",
  """login.username""": """שם משתמש""",
  """login.appPassword""": """סיסמת יישום""",
  """login.appPasswordHelp""":
      """צרו סיסמת יישום ב‑Nextcloud תחת הגדרות → אבטחה → מכשירים והפעלות. השתמשו בזה אם התחברות הדפדפן לא נפתחת או שהשרת שלכם משתמש באישור בחתימה עצמית.""",
  """login.appPasswordMissing""": """אנא הזינו שם משתמש וסיסמת יישום.""",
  """login.signIn""": """התחברות""",
  """login.couldNotReachServer""":
      """לא ניתן להגיע לשרת. בדקו את הכתובת ואת חיבור הרשת או ה‑VPN שלכם.""",
  """login.connectionTimeout""":
      """השרת לא הגיב בזמן. בדקו את חיבור הרשת או ה‑VPN שלכם ונסו שוב.""",
  """login.couldNotSaveSignIn""":
      """ההתחברות הצליחה, אבל המכשיר לא הצליח לשמור אותה. נקו את האחסון של Jukebox בהגדרות המכשיר והתחברו שוב.""",
  """login.certProbeFailed""":
      """לא ניתן היה לקרוא את אישור השרת כדי לאמת אותו. ייתכן שהחיבור אינו יציב או שהשרת אינו זמין.""",
  """home.serverAppMissingTitle""": """Jukebox לא מותקן""",
  """home.serverAppMissingBody""":
      """אפליקציה זו היא לקוח עבור אפליקציית Jukebox ב-Nextcloud. נראה ש-Jukebox עדיין לא מותקן בשרת שלך. בקש ממנהל המערכת להתקין אותו מחנות האפליקציות של Nextcloud, או התקן בעצמך אם יש לך הרשאות מנהל.""",
  """home.openAppStore""": """פתח אפליקציות Nextcloud""",
  """home.learnMore""": """למד עוד""",
  """home.serverAppOutdatedTitle""": """יש לעדכן את Jukebox""",
  """nav.podcasts""": """פודקאסטים""",
  """nav.audiobooks""": """ספרי שמע""",
  """nav.music""": """מוזיקה""",
  """nav.videos""": """סרטונים""",
  """nav.radio""": """רדיו""",
  """nav.playlists""": """פלייליסטים""",
  """podcasts.continueListening""": """המשך האזנה""",
  """podcasts.subscriptions""": """מינויים""",
  """podcasts.emptyTitle""": """עדיין אין פודקאסטים""",
  """podcasts.emptyBody""":
      """פודקאסטים שנרשמתם אליהם ב-Jukebox ב-Nextcloud יופיעו כאן.""",
  """podcasts.loadFailed""": """לא ניתן לטעון את הפודקאסטים שלך""",
  """podcasts.episodesLoadFailed""": """לא ניתן לטעון את הפרקים""",
  """podcasts.showAsGrid""": """הצגה כרשת""",
  """podcasts.showAsList""": """הצגה כרשימה""",
  """podcasts.favorite""": """מועדף""",
  """podcasts.played""": """הושמע""",
  """podcasts.downloaded""": """שמור בשרת""",
  """podcasts.durationUnderMinute""": """פחות מדקה""",
  """podcasts.newestFirst""": """החדשים קודם""",
  """podcasts.oldestFirst""": """הישנים קודם""",
  """podcasts.hidePlayed""": """הסתרת פרקים שהושמעו""",
  """podcasts.noEpisodes""": """עדיין אין פרקים""",
  """podcasts.allEpisodesPlayed""": """האזנתם לכל הפרקים""",
  """podcasts.showMore""": """הצג עוד""",
  """podcasts.showLess""": """הצג פחות""",
  """podcasts.showNotes""": """תיאור הפרק""",
  """podcasts.noShowNotes""": """לפרק זה אין תיאור.""",
  """podcasts.notesLoadFailed""": """לא ניתן לטעון את תיאור הפרק""",
  """podcasts.settingFailed""": """לא ניתן לשמור את ההגדרה""",
  """podcasts.untitledEpisode""": """פרק ללא שם""",
  """podcasts.markPlayed""": """סימון כהושמע""",
  """podcasts.markPlayedUpToHere""": """סימון כהושמע עד כאן""",
  """podcasts.markUnplayed""": """סימון כלא הושמע""",
  """audiobooks.continueListening""": """המשך האזנה""",
  """audiobooks.library""": """ספרייה""",
  """audiobooks.emptyTitle""": """אין עדיין ספרי שמע""",
  """audiobooks.emptyBody""":
      """ספרי שמע מהתיקיות ש-Jukebox סורק ב-Nextcloud יופיעו כאן.""",
  """audiobooks.loadFailed""": """לא ניתן לטעון את ספרי השמע שלך""",
  """audiobooks.bookLoadFailed""": """לא ניתן לטעון את ספר השמע הזה""",
  """audiobooks.sortRecentlyListened""": """הואזנו לאחרונה""",
  """audiobooks.sortTitle""": """כותרת""",
  """audiobooks.sortAuthor""": """סופר""",
  """audiobooks.sortRecentlyAdded""": """נוספו לאחרונה""",
  """audiobooks.bySeries""": """סדרות""",
  """audiobooks.author""": """סופר""",
  """audiobooks.allAuthors""": """כל הסופרים""",
  """audiobooks.noSeries""": """לא בסדרה""",
  """audiobooks.play""": """ניגון""",
  """audiobooks.continueBook""": """המשך""",
  """audiobooks.listenAgain""": """האזנה מחדש""",
  """audiobooks.finished""": """הסתיים""",
  """audiobooks.listened""": """הואזן""",
  """audiobooks.currentChapter""": """כאן הגעת""",
  """audiobooks.bookmarks""": """סימניות""",
  """audiobooks.noBookmarks""": """אין סימניות בספר הזה.""",
  """audiobooks.chapters""": """פרקים""",
  """audiobooks.showBookTime""": """הצגת הזמן בכל הספר""",
  """audiobooks.showChapterTime""": """הצגת הזמן בפרק הזה""",
  """audiobooks.addBookmark""": """סימנייה במקום הזה""",
  """audiobooks.bookmarkNote""": """הערה""",
  """audiobooks.bookmarkNoteHint""": """לא חובה""",
  """audiobooks.saveBookmark""": """הוספת סימנייה""",
  """audiobooks.bookmarkAdded""": """הסימנייה נוספה""",
  """audiobooks.editNote""": """עריכת הערה""",
  """audiobooks.saveNote""": """שמירה""",
  """audiobooks.deleteBookmark""": """מחיקת סימנייה""",
  """audiobooks.bookmarkDeleted""": """הסימנייה נמחקה""",
  """audiobooks.markListened""": """סימון כהואזן""",
  """audiobooks.markNotListened""": """סימון כלא הואזן""",
  """audiobooks.markListenedUpToHere""": """סימון כהואזן עד כאן""",
  """music.albums""": """אלבומים""",
  """music.artists""": """אמנים""",
  """music.tracks""": """שירים""",
  """music.genres""": """ז׳אנרים""",
  """music.emptyTitle""": """אין עדיין מוזיקה""",
  """music.emptyBody""":
      """מוזיקה מהתיקיות ש-Jukebox סורק ב-Nextcloud תופיע כאן.""",
  """music.loadFailed""": """לא ניתן לטעון את המוזיקה שלך""",
  """music.albumLoadFailed""": """לא ניתן לטעון את האלבום הזה""",
  """music.artistLoadFailed""": """לא ניתן לטעון את האמן הזה""",
  """music.genreLoadFailed""": """לא ניתן לטעון את הז׳אנר הזה""",
  """music.sortTitle""": """כותרת""",
  """music.sortArtist""": """אמן""",
  """music.sortAlbum""": """אלבום""",
  """music.sortYear""": """שנה""",
  """music.sortRecentlyAdded""": """נוספו לאחרונה""",
  """music.showAsGrid""": """הצגה כרשת""",
  """music.showAsList""": """הצגה כרשימה""",
  """music.unknownAlbum""": """אלבום לא ידוע""",
  """music.unknownArtist""": """אמן לא ידוע""",
  """music.untitledTrack""": """ללא כותרת""",
  """radio.favorites""": """מועדפים""",
  """radio.stations""": """התחנות שלך""",
  """radio.emptyTitle""": """אין עדיין תחנות""",
  """radio.emptyBody""":
      """מצאו תחנות רדיו מכל העולם ושמרו כאן את אלה שאהבתם.""",
  """radio.loadFailed""": """לא ניתן לטעון את תחנות הרדיו שלך""",
  """radio.search""": """חיפוש תחנות""",
  """radio.searchFailed""": """לא ניתן לחפש תחנות""",
  """radio.noResults""": """אין תחנות מתאימות""",
  """radio.saved""": """נשמרה""",
  """radio.save""": """שמירה""",
  """radio.saveStation""": """שמירת התחנה""",
  """radio.nowPlaying""": """מתנגן עכשיו""",
  """radio.genres""": """ז'אנרים""",
  """radio.popularNearby""": """פופולריות באזורך""",
  """radio.popularWorldwide""": """תחנות פופולריות""",
  """radio.popularFailed""": """לא ניתן היה לטעון תחנות פופולריות""",
  """radio.results""": """תחנות""",
  """radio.genrePop""": """פופ""",
  """radio.genreRock""": """רוק""",
  """radio.genreJazz""": """ג'אז""",
  """radio.genreClassical""": """קלאסית""",
  """radio.genreNews""": """חדשות""",
  """radio.genreTalk""": """שיחות""",
  """radio.genreElectronic""": """אלקטרונית""",
  """radio.genreHipHop""": """היפ הופ""",
  """radio.genreCountry""": """קאנטרי""",
  """radio.genreOldies""": """נוסטלגיה""",
  """radio.genreAmbient""": """אמביינט""",
  """radio.genreChillout""": """צ'ילאאוט""",
  """radio.remove""": """הסרת התחנה""",
  """radio.favorite""": """הוספה למועדפים""",
  """radio.unfavorite""": """הסרה מהמועדפים""",
  """radio.favoriteFailed""": """לא ניתן לעדכן את המועדפים שלך""",
  """radio.untitled""": """תחנה ללא שם""",
  """radio.showAsGrid""": """הצגה כרשת""",
  """radio.showAsList""": """הצגה כרשימה""",
  """videos.continueWatching""": """להמשיך לצפות""",
  """videos.shows""": """סדרות""",
  """videos.otherVideos""": """סרטונים נוספים""",
  """videos.emptyTitle""": """אין עדיין סרטונים""",
  """videos.emptyBody""":
      """סרטונים מהקבצים שלך ב־Nextcloud יופיעו כאן ברגע ש־Jukebox ימצא אותם.""",
  """videos.loadFailed""": """לא ניתן לטעון את הסרטונים שלך""",
  """videos.seriesLoadFailed""": """לא ניתן לטעון את הסדרה""",
  """videos.playFailed""": """לא ניתן להפעיל את הסרטון""",
  """videos.specials""": """פרקים מיוחדים""",
  """videos.playSeason""": """הפעלת העונה""",
  """videos.playAll""": """הפעלת הכול""",
  """videos.watched""": """נצפה""",
  """videos.fullscreen""": """מסך מלא""",
  """videos.exitFullscreen""": """יציאה ממסך מלא""",
  """videos.subtitles""": """כתוביות""",
  """videos.subtitlesOff""": """כבויות""",
  """videos.tabVideos""": """סרטונים""",
  """videos.tabYouTube""": """YouTube""",
  """youtube.allVideos""": """כל הסרטונים""",
  """youtube.emptyTitle""": """עדיין אין סרטוני YouTube""",
  """youtube.emptyBody""":
      """אפשר להדביק קישור לסרטון ב־YouTube כדי להוסיף אותו, או לערוץ כדי לעקוב אחריו ולקבל את הסרטונים החדשים שלו. הם מתנגנים כאן, בנגן של YouTube עצמו.""",
  """youtube.loadFailed""": """לא ניתן לטעון את סרטוני ה־YouTube שלך""",
  """youtube.newBadge""": """חדש""",
  """youtube.channels""": """ערוצים""",
  """youtube.noChannelsTitle""": """עדיין אין ערוצים""",
  """youtube.noChannelsBody""":
      """אפשר להוסיף קישור לערוץ כדי לעקוב אחריו ולקבל את הסרטונים החדשים שלו.""",
  """youtube.add""": """הוספת סרטון או ערוץ""",
  """youtube.linkLabel""": """קישור לסרטון או לערוץ ב־YouTube""",
  """youtube.linkHint""": """https://www.youtube.com/…""",
  """youtube.addVideo""": """הוספת סרטון""",
  """youtube.followChannel""": """מעקב אחרי הערוץ""",
  """youtube.addFailed""": """לא ניתן להוסיף את הסרטון""",
  """youtube.followFailed""": """לא ניתן לעקוב אחרי הערוץ""",
  """youtube.notYouTube""": """זה לא קישור לסרטון או לערוץ ב־YouTube""",
  """youtube.checkChannels""": """חיפוש סרטונים חדשים בערוצים""",
  """youtube.noNewVideos""": """אין סרטונים חדשים""",
  """youtube.checkFailed""": """לא ניתן לבדוק את הערוצים""",
  """youtube.notify""": """התראה על סרטונים חדשים""",
  """youtube.notifyFailed""": """לא ניתן לשנות את ההתראות של הערוץ הזה""",
  """youtube.unfollow""": """הפסקת מעקב""",
  """youtube.unfollowBody""":
      """גם הסרטונים שלו יוסרו, מלבד אלה שברשימת השמעה.""",
  """youtube.unfollowFailed""": """לא ניתן להפסיק לעקוב אחרי הערוץ""",
  """youtube.openOnYouTube""": """פתיחה ב־YouTube""",
  """youtube.remove""": """הסרה""",
  """youtube.removeFailed""": """לא ניתן להסיר את הסרטון""",
  """youtube.notDownloadable""": """אי אפשר להוריד סרטוני YouTube""",
  """youtube.opensInBrowser""": """במחשב הזה סרטוני YouTube נפתחים בדפדפן""",
  """youtube.about""": """על YouTube ב־Jukebox""",
  """youtube.aboutPlayer""":
      """הסרטונים מתנגנים בנגן של YouTube עצמו, עם הפקדים של YouTube. הם נעצרים כשיוצאים מהאפליקציה, ואי אפשר להוריד אותם או להעביר אותם למכשיר אחר.""",
  """youtube.aboutPip""":
      """כשיוצאים מהאפליקציה, הסרטון ממשיך בתמונה בתוך תמונה.""",
  """youtube.aboutNoPip""":
      """ב־iPhone וב־iPad אין תמונה בתוך תמונה לסרטוני YouTube.""",
  """youtube.aboutBrowser""": """במחשב הזה סרטוני YouTube נפתחים בדפדפן.""",
  """youtube.errorInvalid""": """זה לא סרטון YouTube תקין""",
  """youtube.errorPlayer""":
      """הנגן של YouTube לא יכול לנגן את הסרטון הזה כאן""",
  """youtube.errorGone""": """הסרטון הזה פרטי או שכבר אינו ב־YouTube""",
  """youtube.errorEmbedding""": """אי אפשר לנגן את הסרטון הזה מחוץ ל־YouTube""",
  """youtube.errorOther""": """‏YouTube לא הצליח לנגן את הסרטון הזה""",
  """youtube.closePlayer""": """סגירת הסרטון""",
  """playlists.yours""": """הפלייליסטים שלך""",
  """playlists.sharedWithYou""": """שותפו איתך""",
  """playlists.emptyTitle""": """אין עדיין פלייליסטים""",
  """playlists.emptyBody""":
      """אפשר ליצור אחד כאן, או להשתמש ב„הוספה לפלייליסט…” על שיר, אלבום, פרק או פרק בספר שמע.""",
  """playlists.loadFailed""": """לא ניתן לטעון את הפלייליסטים שלך""",
  """playlists.playlistLoadFailed""": """לא ניתן לטעון את הפלייליסט הזה""",
  """playlists.newPlaylist""": """פלייליסט חדש""",
  """playlists.name""": """שם""",
  """playlists.create""": """יצירה""",
  """playlists.rename""": """שינוי שם""",
  """playlists.renameTitle""": """שינוי שם הפלייליסט""",
  """playlists.editDescription""": """עריכת התיאור""",
  """playlists.description""": """תיאור""",
  """playlists.save""": """שמירה""",
  """playlists.delete""": """מחיקת הפלייליסט""",
  """playlists.deleteBody""": """התוכן שלו נשאר בספרייה שלך.""",
  """playlists.deleteConfirm""": """מחיקה""",
  """playlists.smart""": """פלייליסט חכם""",
  """playlists.smartNote""":
      """הכללים שלו בוחרים את התוכן. את הכללים עורכים באתר.""",
  """playlists.readOnly""": """רק הבעלים יכולים לשנות אותו.""",
  """playlists.continuePlaying""": """המשך""",
  """playlists.fromStart""": """מההתחלה""",
  """playlists.nothingHere""": """אין כאן עדיין כלום""",
  """playlists.nothingHereBody""":
      """אפשר להשתמש ב„הוספה לפלייליסט…” על שיר, אלבום, פרק או פרק בספר שמע.""",
  """playlists.nothingPlayable""":
      """שום דבר בפלייליסט הזה לא מתנגן באפליקציה""",
  """playlists.playsOnWeb""": """מתנגן באתר""",
  """playlists.unavailable""": """כבר לא זמין""",
  """playlists.kindTrack""": """שיר""",
  """playlists.kindEpisode""": """פרק פודקאסט""",
  """playlists.kindVideo""": """סרטון""",
  """playlists.kindYouTube""": """YouTube""",
  """playlists.kindRadio""": """תחנת רדיו""",
  """playlists.kindChapter""": """פרק בספר שמע""",
  """playlists.addToPlaylist""": """הוספה לפלייליסט…""",
  """playlists.noPlaylists""": """אין לך פלייליסטים להוסיף אליהם.""",
  """playlists.nothingAdded""": """לא ניתן היה להוסיף כלום""",
  """playlists.addFailed""": """לא ניתן להוסיף לפלייליסט""",
  """playlists.createFailed""": """לא ניתן ליצור את הפלייליסט""",
  """playlists.saveFailed""": """לא ניתן לשמור את הפלייליסט""",
  """playlists.deleteFailed""": """לא ניתן למחוק את הפלייליסט""",
  """playlists.remove""": """הסרה מהפלייליסט""",
  """playlists.removed""": """הוסר מהפלייליסט""",
  """playlists.removeFailed""": """לא ניתן להסיר""",
  """playlists.moveFailed""": """לא ניתן להזיז""",
  """playlists.dragToReorder""": """גרירה לשינוי הסדר""",
  """player.notificationChannel""": """השמעה""",
  """player.nowPlaying""": """מושמע כעת""",
  """player.miniPlayer""": """נגן""",
  """player.playing""": """מושמע""",
  """player.paused""": """מושהה""",
  """player.play""": """השמעה""",
  """player.pause""": """השהיה""",
  """player.resume""": """המשך""",
  """player.playNext""": """השמעה בהמשך""",
  """player.addToQueue""": """הוספה לתור""",
  """player.playingNext""": """יושמע בהמשך""",
  """player.addedToQueue""": """נוסף לתור""",
  """player.alreadyQueued""": """כבר נמצא בתור""",
  """player.details""": """פרטים""",
  """player.moreActions""": """פעולות נוספות""",
  """player.previous""": """הקודם""",
  """player.next""": """הבא""",
  """player.volume""": """עוצמת שמע""",
  """player.mute""": """השתקה""",
  """player.unmute""": """ביטול השתקה""",
  """player.speed""": """מהירות השמעה""",
  """player.sleepTimer""": """טיימר שינה""",
  """player.sleepEndOfEpisode""": """בסוף הפרק""",
  """player.sleepEndOfChapter""": """בסוף הפרק הנוכחי""",
  """player.sleepEndOfEpisodeShort""": """סוף""",
  """player.sleepOff""": """כיבוי""",
  """player.queue""": """תור""",
  """player.info""": """מידע""",
  """player.queueEmpty""": """התור ריק.""",
  """player.reorder""": """שינוי סדר""",
  """player.removeFromQueue""": """הסרה מהתור""",
  """player.close""": """סגירה""",
  """player.resizePanel""": """שינוי גודל החלונית""",
  """player.playFailed""": """לא ניתן להשמיע את הפרק""",
  """player.shuffle""": """ערבוב""",
  """player.shuffleOn""": """ערבוב פעיל""",
  """player.repeat""": """חזרה""",
  """player.repeatOn""": """חזרה פעילה""",
  """player.lyrics""": """מילים""",
  """player.lyricsNone""": """אין מילים לשיר הזה""",
  """player.lyricsOffline""": """המילים זמינות רק מהשרת שלך""",
  """player.lyricsFollow""": """לעקוב אחרי השיר""",
  """player.live""": """שידור חי""",
  """player.liveFailed""": """החיבור לתחנה אבד""",
  """cast.cast""": """העברה למסך""",
  """cast.pickerTitle""": """העברה למכשיר""",
  """cast.searching""": """מחפש מכשירים ברשת שלך…""",
  """cast.requirementsNoHost""":
      """הטלוויזיה או הרמקול מושכים את השמע ישירות מהשרת שלך. הם צריכים להיות באותה רשת כמו המכשיר הזה, והשרת שלך צריך להיות נגיש מהרשת הזו.""",
  """cast.stopCasting""": """הפסקת ההעברה""",
  """cast.cantStart""": """לא ניתן להתחיל את ההעברה""",
  """cast.notForYouTube""": """לא ניתן להעביר סרטוני YouTube""",
  """cast.errorServerTooOld""":
      """שרת ה־Jukebox שלך ישן מדי להעברה. יש לעדכן את Jukebox בשרת.""",
  """cast.errorLinkFailed""":
      """לא התקבל קישור לטלוויזיה מהשרת. יש לבדוק את החיבור ולנסות שוב.""",
  """cast.errorReceiverFailedNoHost""":
      """הטלוויזיה לא הצליחה להשמיע את הפרק. כנראה שאין לה גישה לשרת שלך מהרשת שלה.""",
  """cast.errorConnectFailedNoDevice""": """לא ניתן להתחבר למכשיר.""",
  """cast.errorSessionDropped""":
      """החיבור לטלוויזיה אבד. הפרק מושהה במכשיר הזה.""",
  """downloads.title""": """הורדות""",
  """downloads.download""": """הורדה""",
  """downloads.removeDownload""": """הסרת ההורדה""",
  """downloads.cancelDownload""": """ביטול ההורדה""",
  """downloads.retryDownload""": """ניסיון הורדה חוזר""",
  """downloads.onDevice""": """הורד""",
  """downloads.queued""": """ממתין להורדה""",
  """downloads.waitingForWifi""": """ממתין ל-Wi-Fi""",
  """downloads.failed""": """ההורדה נכשלה""",
  """downloads.started""": """בהורדה""",
  """downloads.removed""": """ההורדה הוסרה""",
  """downloads.emptyTitle""": """אין הורדות""",
  """downloads.emptyBody""":
      """אפשר להוריד פרקים וספרי שמע כדי להאזין בלי חיבור.""",
  """downloads.inProgress""": """בהורדה""",
  """downloads.onThisDevice""": """במכשיר זה""",
  """downloads.deletePlayed""": """מחיקת מה שהושמע והסתיים""",
  """downloads.deleteAll""": """מחיקת הכול""",
  """downloads.delete""": """מחיקה""",
  """downloads.deleteOneTitle""": """למחוק את ההורדה?""",
  """downloads.deleteOneBody""":
      """הפרק נשאר בשרת שלך ואפשר להוריד אותו שוב.""",
  """downloads.deleteBookBody""":
      """הספר נשאר בשרת שלך ואפשר להוריד אותו שוב.""",
  """downloads.deletePlayedTitle""": """למחוק את מה שסיימת?""",
  """downloads.deleteAllTitle""": """למחוק את כל ההורדות?""",
  """downloads.deleteAllBody""":
      """כל הפרקים וספרי השמע שהורדו יימחקו מהמכשיר. הם נשארים בשרת שלך.""",
  """downloads.nothingPlayed""": """אין מה שהושמע או הסתיים למחיקה""",
  """downloads.offlineDownloads""": """ההורדות שלך""",
  """downloads.overMobileData""": """הורדה דרך חבילת הגלישה""",
  """downloads.overMobileDataBody""":
      """כשהאפשרות כבויה, ההורדות ממתינות ל-Wi-Fi.""",
  """downloads.notificationRunning""": """מוריד להאזנה בלי חיבור""",
  """onboarding.next""": """הבא""",
  """onboarding.back""": """חזור""",
  """onboarding.skip""": """דלג""",
  """onboarding.welcomeUpdateTitle""": """מה חדש""",
  """onboarding.dev.forceAllFeatures""": """הפעל את כל התכונות""",
  """notificationsIntro.title""": """הישאר מעודכן""",
  """notificationsIntro.body""":
      """Jukebox יכולה להודיע לך על פעילות בחשבון ה-Nextcloud שלך. ההתראות נשלפות משרת ה-Nextcloud שלך — שום דבר לא עובר דרך Google או צד שלישי.""",
  """notificationsIntro.bullet1""": """התראות על פעילות""",
  """notificationsIntro.bullet2""": """נשלפות ישירות מהשרת שלך""",
  """notificationsIntro.bullet3""": """עובד גם כשהאפליקציה סגורה""",
  """notificationsIntro.enableButton""": """הפעל התראות""",
  """notificationsIntro.skipButton""": """לא עכשיו""",
  """notificationsIntro.permissionDeniedTitle""": """ההרשאה נדחתה""",
  """notificationsIntro.permissionDeniedBody""":
      """תוכל להפעיל התראות מאוחר יותר בהגדרות האפליקציה. אם המכשיר חוסם אותן, תצטרך לאשר אותן קודם בהגדרות המערכת.""",
  """notificationsIntro.ok""": """אישור""",
  """about.title""": """אודות""",
  """about.developer""": """מפתח""",
  """about.whatsNew""": """מה חדש""",
  """about.repository""": """קוד מקור""",
  """about.nextcloudApp""": """אפליקציית Nextcloud""",
  """about.privacyPolicy""": """מדיניות פרטיות""",
  """about.feedback""": """משוב ובעיות""",
  """about.serverVersion""": """שרת Nextcloud""",
  """about.jukeboxServerVersion""": """Jukebox בשרת""",
  """about.versionUnknown""": """לא ידוע""",
  """about.buyMeACoffee""": """קנו לי קפה""",
  """settings.title""": """הגדרות האפליקציה""",
  """settings.searchHint""": """חיפוש בהגדרות""",
  """settings.searchEmpty""": """אין הגדרות שמתאימות לחיפוש.""",
  """settings.generalSection""": """כללי""",
  """settings.generalSectionBody""": """שפה, ערכת נושא וצבעים""",
  """settings.language""": """שפה""",
  """settings.systemLanguage""": """ברירת מחדל (שפת המערכת)""",
  """settings.theme""": """ערכת נושא""",
  """settings.themeNames.system""": """ברירת מחדל (המערכת)""",
  """settings.themeNames.light""": """בהיר""",
  """settings.themeNames.dark""": """כהה""",
  """settings.useServerThemeColor""": """שימוש בצבע ערכת הנושא של Nextcloud""",
  """settings.useServerThemeColorBody""":
      """צביעת האפליקציה בצבע ערכת הנושא של משתמש ה-Nextcloud שלך. כבה כדי להשתמש בצבעים של האפליקציה עצמה.""",
  """settings.navigation""": """ניווט""",
  """settings.navigationBody""": """אילו אזורים מוצגים, ובאיזה סדר""",
  """settings.navigationHint""":
      """גרור כדי לשנות את הסדר. האזור הראשון נפתח כשהאפליקציה עולה.""",
  """settings.navigationLastSection""": """לפחות אזור אחד נשאר מוצג""",
  """settings.notificationsSection""": """התראות""",
  """settings.notificationsSectionBody""":
      """התראות וכל כמה זמן לבדוק פעילות""",
  """settings.enableNotifications""": """הפעל התראות""",
  """settings.enableNotificationsBody""":
      """הצגת התראות על פעילות בחשבון ה-Nextcloud שלך.""",
  """settings.pollInterval""": """בדוק פעילות חדשה""",
  """settings.pollInterval15m""": """כל 15 דקות""",
  """settings.pollInterval30m""": """כל 30 דקות""",
  """settings.pollInterval1h""": """כל שעה""",
  """settings.pollInterval2h""": """כל שעתיים""",
  """settings.pollInterval6h""": """כל 6 שעות""",
  """settings.permissionDenied""":
      """הרשאת ההתראות נדחתה. הפעל אותה בהגדרות המערכת.""",
  """settings.delivery""": """אופן קבלה""",
  """settings.deliveryPolling""": """בדיקות תקופתיות""",
  """settings.deliveryUnifiedPush""": """UnifiedPush""",
  """settings.deliveryPollingBody""":
      """Jukebox בודקת בשרת שלך פעילות חדשה לפי לוח זמנים.""",
  """settings.deliveryNoDistributor""":
      """אין מפיץ UnifiedPush זמין. Jukebox תבדוק לפי לוח זמנים עד שיוגדר מפיץ.""",
  """settings.deliveryServerUnsupported""":
      """השרת שלך לא תומך ב־web push. Jukebox תבדוק לפי לוח זמנים במקום.""",
  """settings.deliveryFailed""":
      """ההרשמה להתראות push נכשלה. Jukebox תבדוק לפי לוח זמנים במקום.""",
  """settings.noDistributorTitle""": """התקנת מפיץ""",
  """settings.noDistributorBody""":
      """UnifiedPush מעביר התראות דרך אפליקציית מפיץ נפרדת, כמו ntfy‏, NextPush או Sunup. יש להתקין אחת ולבחור שוב ב־UnifiedPush.""",
  """settings.chooseDistributor""": """בחירת מפיץ""",
  """settings.learnMore""": """מידע נוסף""",
  """settings.serverNoWebPush""":
      """השרת שלך לא תומך ב־web push. נדרש Nextcloud 34 ומעלה, עם web push מופעל בהגדרות ניהול ← התראות.""",
  """settings.deliveryEnabled""": """התראות מיידיות פעילות.""",
  """settings.pushSetup""": """הגדרת UnifiedPush""",
  """settings.pushSetupSubtitle""": """מה נדרש להתראות מיידיות""",
  """settings.pushSetupStep1""":
      """יש להתקין אפליקציית מפיץ של UnifiedPush, כמו ntfy‏, NextPush או Sunup.""",
  """settings.pushSetupStep2""":
      """השרת צריך Nextcloud 34 ומעלה, עם web push שמנהל המערכת אישר בהגדרות ניהול ← התראות.""",
  """settings.pushSetupStep3""":
      """יש לבחור UnifiedPush תחת אופן קבלה, ואז את המפיץ.""",
  """settings.pushSetupNote""":
      """Jukebox ממשיכה לבדוק לפי לוח זמנים עד שהשרת מאשר את המינוי.""",
  """settings.watchSubtitle""": """חיבור שעון Wear OS והתחברות בו""",
  """settings.diagnostics.title""": """יומני אבחון""",
  """settings.diagnostics.subtitle""":
      """צפייה ושיתוף של יומן אנונימי לדיווח על תקלות""",
  """settings.diagnostics.body""":
      """Jukebox שומרת במכשיר הזה יומן קצר של הבקשות, הסנכרונים והשגיאות שלה. כתובות שרת, שמות משתמש, סיסמאות ואסימונים מוסתרים, ותוכן הספרייה שלך לעולם לא נרשם. אפשר לשתף אותו כשמדווחים על בעיה.""",
  """settings.diagnostics.thisDevice""": """המכשיר הזה""",
  """settings.diagnostics.watch""": """שעון""",
  """settings.diagnostics.problemsOnly""": """בעיות בלבד""",
  """settings.diagnostics.empty""": """עדיין לא נרשם דבר""",
  """settings.diagnostics.copied""": """היומן הועתק""",
  """settings.diagnostics.share""": """שיתוף""",
  """settings.diagnostics.shareFailed""": """לא ניתן היה לשתף את היומן""",
  """settings.diagnostics.clearTitle""": """לנקות את היומן?""",
  """settings.diagnostics.clearBody""":
      """פעולה זו מוחקת את כל מה שנרשם במכשיר הזה עד עכשיו.""",
  """settings.diagnostics.watchLoading""": """פונה לשעון…""",
  """settings.diagnostics.watchUnavailable""":
      """לא ניתן היה להתחבר לשעון. יש לפתוח את Jukebox בשעון ולנסות שוב.""",
  """notifications.title""": """התראות""",
  """notifications.empty""": """אין התראות חדשות.""",
  """notifications.failedToLoad""": """טעינת ההתראות נכשלה.""",
  """notifications.dismissAll""": """סגור הכל""",
  """notifications.justNow""": """הרגע""",
  """notifications.dismissed""": """ההתראה נדחתה""",
  """share.title""": """שיתוף ל-Jukebox""",
  """share.subscribe""": """הרשמה""",
  """share.save""": """שמירה ב-Jukebox""",
  """share.follow""": """מעקב אחרי הערוץ""",
  """share.addToPlaylist""": """הוספה לרשימת השמעה""",
  """share.kindPodcast""": """פודקאסט""",
  """share.kindYouTubeVideo""": """סרטון YouTube""",
  """share.kindYouTubeChannel""": """ערוץ YouTube""",
  """share.kindYouTubePlaylist""": """פלייליסט YouTube""",
  """share.kindRadio""": """שידור רדיו""",
  """share.unsupported""": """Jukebox לא יכול להשתמש בקישור הזה""",
  """share.unsupportedHint""":
      """אפשר לשתף ל-Jukebox פיד של פודקאסט, סרטון או ערוץ YouTube, או שידור רדיו.""",
  """share.youtubePlaylistHint""":
      """Jukebox שומר סרטונים וערוצים של YouTube, לא פלייליסטים. אפשר לשתף סרטון מהפלייליסט הזה, או את הערוץ שלו.""",
  """share.radioTitle""": """הוספת התחנה מחיפוש הרדיו""",
  """share.radioHint""":
      """Jukebox מוסיף תחנות רדיו שהוא מוצא במדריך התחנות שלו. אפשר לחפש את התחנה הזו ברדיו ב-Jukebox באתר.""",
  """share.subscribed""": """נרשמת""",
  """share.alreadySubscribed""": """כבר נרשמת לפודקאסט הזה""",
  """share.saved""": """נשמר ב-Jukebox""",
  """share.following""": """הערוץ הזה ברשימת המעקב שלך""",
  """share.noPlaylists""": """אין לך רשימות השמעה להוסיף אליהן.""",
  """share.needsServer""":
      """לשם כך צריך את השרת שלך. כדאי לבדוק את החיבור ולנסות שוב.""",
  """share.failed""": """משהו השתבש. כדאי לנסות שוב.""",
  """share.watch""": """לצפות""",
  """search.title""": """חיפוש""",
  """search.hint""": """חיפוש בספרייה שלך""",
  """search.kindMusic""": """מוזיקה""",
  """search.kindVideos""": """סרטונים""",
  """search.kindPodcasts""": """פודקאסטים""",
  """search.kindAudiobooks""": """ספרי שמע""",
  """search.kindRadio""": """רדיו""",
  """search.groupTracks""": """שירים""",
  """search.groupAlbums""": """אלבומים""",
  """search.groupArtists""": """אמנים""",
  """search.groupPodcasts""": """פודקאסטים""",
  """search.groupEpisodes""": """פרקי פודקאסטים""",
  """search.groupAudiobooks""": """ספרי שמע""",
  """search.groupVideos""": """סרטונים""",
  """search.groupStations""": """תחנות רדיו""",
  """search.typeMore""": """יש להקליד לפחות שני תווים כדי לחפש.""",
  """search.failed""": """לא ניתן היה לחפש בספרייה שלך""",
  """search.recent""": """חיפושים אחרונים""",
  """search.clearRecent""": """ניקוי החיפושים האחרונים""",
  """search.forgetRecent""": """הסרה מהחיפושים האחרונים""",
  """search.openOnWeb""": """פתיחה באתר""",
  """search.goToAlbum""": """מעבר לאלבום""",
  """search.trackFailed""": """השיר הזה לא נמצא""",
  """sync.offline""": """לא מקוון""",
  """sync.syncing""": """מסנכרן שינויים…""",
  """sync.synced""": """כל השינויים נשמרו""",
  """sync.syncError""": """לא ניתן היה לסנכרן את השינויים""",
  """sync.failedOne""": """לא ניתן היה לשמור שינוי: השרת נכשל שוב ושוב.""",
  """sync.retry""": """נסה שוב""",
  """wear.notSignedIn""": """היכנס מהטלפון שלך""",
  """wear.account""": """חשבון""",
  """wear.openOnPhone""": """פתיחה בטלפון""",
  """wear.openedOnPhone""": """בדוק את הטלפון שלך""",
  """wear.openOnPhoneFailed""": """לא הצלחנו להגיע לטלפון שלך""",
  """wear.setupTitle""": """הגדרת Jukebox""",
  """wear.setupBody""": """ההתחברות נעשית מהטלפון — אין מה להקליד כאן.""",
  """wear.setupNoLink""": """אין חיבור לטלפון""",
  """wear.setupNoLinkBody""":
      """השעון הזה לא מצליח להגיע לטלפון. Jukebox זקוק לאחד כדי להתחבר.""",
  """wear.setupNoPhone""": """חבר את הטלפון שלך""",
  """wear.setupNoPhoneBody""": """קרב את הטלפון והשאר את המסך הזה פתוח.""",
  """wear.setupPhoneSignedOut""": """היכנס קודם מהטלפון שלך""",
  """wear.setupPhoneSignedOutBody""":
      """הטלפון שלך עדיין לא מחובר ל-Jukebox.""",
  """wear.setupSyncing""": """מביאים את הספרייה שלך""",
  """wear.setupSyncingBody""": """כמעט מוכן.""",
  """wear.signOutWait""": """לשלוח קודם""",
  """wear.signOutSending""": """שולח…""",
  """wear.signOutAnyway""": """להתנתק בכל זאת""",
  """wear.signOutTitle""": """להתנתק?""",
  """wear.signOutBody""": """השעון יתנתק. הטלפון שלך יישאר מחובר.""",
  """wear.settings""": """הגדרות""",
  """wear.refreshInterval""": """רענון""",
  """wear.refreshOff""": """כבוי""",
  """wear.allSaved""": """הכול נשמר""",
  """wear.agoJustNow""": """ממש עכשיו""",
  """wear.setUpAgain""": """הגדרה מחדש""",
  """wear.sessionExpiredShort""": """הטלפון שלך צריך לחבר את השעון מחדש.""",
  """wear.needsConnection""": """צריך חיבור""",
  """wear.needsWifi""": """השרת צריך Wi-Fi""",
  """wear.crown""": """כתר""",
  """wear.crownScrollsList""": """גלילה ברשימה""",
  """wear.crownTurnsPages""": """מעבר בין דפים""",
  """wear.qrSignIn""": """כניסה עם QR""",
  """wear.qrServer""": """השרת שלך""",
  """wear.qrShowCode""": """הצגת הקוד""",
  """wear.qrUnreachable""": """לא הצלחנו להגיע לשרת הזה""",
  """wear.qrExpired""": """הקוד פג""",
  """wear.qrNotSaved""": """לא ניתן לשמור את ההתחברות בשעון הזה""",
  """wear.qrStartOver""": """להתחיל מחדש""",
  """wear.certUntrustedShort""": """השרת לא מאומת""",
  """wear.serverMovedShort""": """כתובת השרת השתנתה""",
  """wear.trustCertificate""": """לתת אמון באישור""",
  """wear.certTrust""": """לתת אמון""",
  """wear.certUnreadable""": """לא הצלחנו לקרוא את האישור של השרת""",
  """wear.notifications""": """התראות""",
  """wear.notificationsAllowed""": """מותרות""",
  """wear.notificationsBlocked""": """חסומות""",
  """wear.followPhone""": """לפי הטלפון""",
  """wear.accent""": """צבע הדגשה""",
  """wear.accentServer""": """צבע ה־Nextcloud שלך""",
  """wear.accentApp""": """צבע Jukebox""",
  """wear.home""": """בית""",
  """wear.homeEmpty""": """אין מה להציג""",
  """watch.title""": """שעון""",
  """watch.requestWarning""":
      """יש לאשר רק אם השעון שלך. הוא יקבל לחשבון שלך את אותה גישה שיש לטלפון הזה.""",
  """watch.allow""": """אישור""",
  """watch.deny""": """דחייה""",
  """watch.transferring""": """מחברים את השעון שלך""",
  """watch.transferringBody""": """השאר את המסך הזה פתוח עד שיסתיים.""",
  """watch.pairedSnack""": """השעון שלך מחובר""",
  """watch.pairFailedSnack""": """לא הצלחנו להגיע לשעון שלך""",
  """watch.waitingBody""":
      """פתח את Jukebox בשעון והקש על ״פתיחה בטלפון״. הבקשה תופיע כאן.""",
  """watch.pairedBody""": """השעון שלך מחובר ונשאר מסונכרן עם הטלפון הזה.""",
  """watch.pairedStatus""": """מחובר""",
  """watch.unnamedWatch""": """השעון שלך""",
  """watch.unpair""": """ניתוק השעון""",
  """watch.unpairSubtitle""": """ניתוק השעון הזה והפסקת הסנכרון אליו""",
  """watch.unpairTitle""": """לנתק את השעון הזה?""",
  """watch.unpairBody""":
      """השעון יתנתק וישכח את החשבון שלך. אפשר להגדיר אותו מחדש בכל עת.""",
};
