import 'package:souk_live/features/notifications/domain/app_notification.dart';

/// The person's notifications and preferences (P2-10).
abstract interface class NotificationRepository {
  /// Newest first.
  Stream<List<AppNotification>> watchNotifications(String userId);

  Future<void> markAllRead(String userId);

  Stream<NotificationPrefs> watchPrefs(String userId);

  Future<void> savePrefs(String userId, NotificationPrefs prefs);
}
