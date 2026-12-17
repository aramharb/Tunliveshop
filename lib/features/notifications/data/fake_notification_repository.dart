import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/discovery/data/fake_live_repository.dart';
import 'package:souk_live/features/notifications/data/notification_repository.dart';
import 'package:souk_live/features/notifications/domain/app_notification.dart';

class FakeNotificationRepository implements NotificationRepository {
  FakeNotificationRepository(this._db);

  final FakeBackend _db;

  @override
  Stream<List<AppNotification>> watchNotifications(String userId) =>
      _db.watch(() {
        // The server's reminder job, run on read in mock mode.
        sendFakeLiveReminders(_db);
        return _db.notifications.where((n) => n.userId == userId).toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
      });

  @override
  Future<void> markAllRead(String userId) async {
    await _db.delay();
    final now = _db.clock();
    for (final (i, n) in _db.notifications.indexed) {
      if (n.userId == userId && n.readAt == null) {
        _db.notifications[i] = n.copyWith(readAt: now);
      }
    }
    _db.notify();
  }

  @override
  Stream<NotificationPrefs> watchPrefs(String userId) => _db.watch(
    () => _db.notificationPrefs[userId] ?? const NotificationPrefs(),
  );

  @override
  Future<void> savePrefs(String userId, NotificationPrefs prefs) async {
    await _db.delay();
    _db.notificationPrefs[userId] = prefs;
    _db.notify();
  }
}
