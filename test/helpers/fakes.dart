import 'package:jukebox_core/models/notification.dart';
import 'package:jukebox/views/home/home_controller.dart';
import 'package:jukebox/views/notifications/notifications_controller.dart';

/// A fake [HomeController] that does not touch any services.
class FakeHomeController extends HomeController {
  FakeHomeController({bool isLoading = false, bool serverAppMissing = false})
    : _isLoading = isLoading,
      _serverAppMissing = serverAppMissing;

  final bool _isLoading;
  @override
  bool get isLoading => _isLoading;

  final bool _serverAppMissing;
  @override
  bool get serverAppMissing => _serverAppMissing;

  int loadCalls = 0;

  @override
  Future<void> load() async {
    loadCalls++;
  }
}

/// A fake [NotificationsController] that does not touch any services.
class FakeNotificationsController extends NotificationsController {
  FakeNotificationsController({
    List<NcNotification>? notifications,
    bool isLoading = false,
    String? error,
  }) : _notifications = notifications ?? [],
       _isLoading = isLoading,
       _error = error;

  final List<NcNotification> _notifications;
  @override
  List<NcNotification> get notifications => _notifications;

  @override
  int get unreadCount => _notifications.length;

  final bool _isLoading;
  @override
  bool get isLoading => _isLoading;

  final String? _error;
  @override
  String? get error => _error;

  int loadCalls = 0;
  int refreshCalls = 0;
  int dismissCalls = 0;
  int dismissAllCalls = 0;
  NcNotification? lastDismissed;

  @override
  Future<void> load() async {
    loadCalls++;
  }

  @override
  Future<void> refresh() async {
    refreshCalls++;
  }

  @override
  int hide(NcNotification notification) {
    final index = _notifications.indexWhere(
      (n) => n.notificationId == notification.notificationId,
    );
    if (index != -1) _notifications.removeAt(index);
    notifyListeners();
    return index;
  }

  @override
  void restore(NcNotification notification, int index) {
    _notifications.insert(index, notification);
    notifyListeners();
  }

  @override
  Future<void> commitDismiss(NcNotification notification) async {
    dismissCalls++;
    lastDismissed = notification;
  }

  @override
  Future<void> dismissAll() async {
    dismissAllCalls++;
    _notifications.clear();
    notifyListeners();
  }
}
