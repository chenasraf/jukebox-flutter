import 'package:intl/intl.dart';

/// Format a unix timestamp (seconds) as a localized date string.
String formatDate(int timestamp) {
  final date = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
  return DateFormat.yMMMd().format(date);
}

/// Month and day ("Oct 31"), with the year only when it is not this year.
String formatShortDate(int timestamp) {
  final date = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
  return date.year == DateTime.now().year
      ? DateFormat.MMMd().format(date)
      : DateFormat.yMMMd().format(date);
}

/// Format a unix timestamp (seconds) as a localized date and time.
String formatDateTime(int timestamp) {
  final date = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
  return DateFormat.yMMMd().add_jm().format(date);
}

/// Whether a unix timestamp (seconds) is in the past.
bool isOverdue(int timestamp) {
  final date = DateTime.fromMillisecondsSinceEpoch(timestamp * 1000);
  return date.isBefore(DateTime.now());
}
