import 'package:jukebox_core/models/notification.dart';

NcNotification makeNotification({
  int notificationId = 1,
  String app = 'jukebox',
  String user = 'alice',
  String subject = 'alice shared a playlist',
  String message = '',
  String? datetime,
  String objectType = 'playlist',
  String objectId = '1',
  String? icon,
  String? link,
}) => NcNotification(
  notificationId: notificationId,
  app: app,
  user: user,
  subject: subject,
  message: message,
  datetime: datetime ?? '2026-04-11T12:00:00+00:00',
  objectType: objectType,
  objectId: objectId,
  icon: icon,
  link: link,
);
