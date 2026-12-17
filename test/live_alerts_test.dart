import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/discovery/data/fake_live_repository.dart';
import 'package:souk_live/features/live/domain/live_plan.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/notifications/domain/app_notification.dart';
import 'package:souk_live/features/social/domain/social.dart';

/// Owner, 17 Dec 2026: a planned live gets three alerts: when it is
/// posted, one hour before, and when it starts.
void main() {
  test('reminder is due only within the hour before a planned live', () {
    final now = DateTime(2026, 12, 17, 18);
    LiveSession at(Duration d, [LiveStatus s = LiveStatus.scheduled]) =>
        LiveSession(
          id: 'x',
          sellerId: 's1',
          title: 't',
          category: 'c',
          status: s,
          scheduledAt: now.add(d),
        );
    expect(liveReminderDue(at(const Duration(minutes: 61)), now), isFalse);
    expect(liveReminderDue(at(const Duration(minutes: 60)), now), isTrue);
    expect(liveReminderDue(at(const Duration(minutes: 5)), now), isTrue);
    expect(liveReminderDue(at(Duration.zero), now), isFalse);
    expect(
      liveReminderDue(at(const Duration(minutes: 30), LiveStatus.live), now),
      isFalse,
    );
  });

  test('posted, one hour before, and on air', () async {
    var now = DateTime(2026, 12, 17, 10);
    final db = FakeBackend(latency: Duration.zero, clock: () => now);
    addTearDown(db.dispose);
    db.follows['b1'] = {'s1'};
    final repo = FakeLiveRepository(db);
    int count(String user, NotificationKind kind) => db.notifications
        .where((n) => n.userId == user && n.kind == kind)
        .length;

    // 1. Posted for 20:00: the follower hears, with the time.
    final created = await repo.createLive(
      sellerId: 's1',
      title: 'Fripe el 3chiya',
      category: 'hwayej',
      scheduledAt: DateTime(2026, 12, 17, 20),
    );
    final live = (created as Ok<LiveSession>).value;
    expect(count('b1', NotificationKind.liveScheduled), 1);
    expect(count('s1', NotificationKind.liveScheduled), 0);
    final posted = db.notifications.firstWhere(
      (n) => n.kind == NotificationKind.liveScheduled,
    );
    expect(posted.data['live_id'], live.id);
    expect(posted.data['scheduled_at'], isA<String>());

    // b2 saves it.
    db.bookmarks.add(Bookmark(userId: 'b2', liveId: live.id, createdAt: now));

    // 2. Nothing at 18:30; at 19:05 one reminder each, once.
    now = DateTime(2026, 12, 17, 18, 30);
    sendFakeLiveReminders(db);
    expect(count('b1', NotificationKind.liveReminder), 0);
    now = DateTime(2026, 12, 17, 19, 5);
    sendFakeLiveReminders(db);
    sendFakeLiveReminders(db);
    expect(count('b1', NotificationKind.liveReminder), 1);
    expect(count('b2', NotificationKind.liveReminder), 1);

    // 3. On air: follower and saver both hear.
    now = DateTime(2026, 12, 17, 20);
    await repo.startLive(live.id);
    expect(count('b1', NotificationKind.followedLive), 1);
    expect(count('b2', NotificationKind.followedLive), 1);
    expect(count('s1', NotificationKind.followedLive), 0);
  });

  test('a live posted within the hour gets no separate reminder', () async {
    final now = DateTime(2026, 12, 17, 10);
    final db = FakeBackend(latency: Duration.zero, clock: () => now);
    addTearDown(db.dispose);
    db.follows['b1'] = {'s1'};
    await FakeLiveRepository(db).createLive(
      sellerId: 's1',
      title: 'Flash',
      category: 'hwayej',
      scheduledAt: now.add(const Duration(minutes: 30)),
    );
    sendFakeLiveReminders(db);
    expect(db.notifications.map((n) => n.kind), [
      NotificationKind.liveScheduled,
    ]);
  });
}
