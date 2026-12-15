import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/features/notifications/domain/app_notification.dart';

part 'notification_providers.g.dart';

/// The signed-in person's notifications, newest first (P2-10).
@riverpod
Stream<List<AppNotification>> myNotifications(Ref ref) {
  final userId = ref.watch(currentUserProvider.select((u) => u.value?.id));
  if (userId == null) return Stream.value(const []);
  return ref.watch(notificationRepositoryProvider).watchNotifications(userId);
}

/// How many are still unread, for the profile badge.
@riverpod
int unreadNotificationCount(Ref ref) =>
    ref.watch(myNotificationsProvider).value?.where((n) => !n.isRead).length ??
    0;

/// What the signed-in person wants to hear about.
@riverpod
Stream<NotificationPrefs> myNotificationPrefs(Ref ref) {
  final userId = ref.watch(currentUserProvider.select((u) => u.value?.id));
  if (userId == null) return Stream.value(const NotificationPrefs());
  return ref.watch(notificationRepositoryProvider).watchPrefs(userId);
}
