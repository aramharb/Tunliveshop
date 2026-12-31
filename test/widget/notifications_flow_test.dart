import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/notifications/domain/app_notification.dart';

import '../support/pump_app.dart';

/// P2-10: the profile counts unread notifications; opening the list marks
/// them read, the switches stop a group, and a tap opens what it is about.
void main() {
  testWidgets('unread badge, list, switches, tap', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: false);
    db
      ..notifyUser('b1', NotificationKind.outbid, {
        'live_id': 'l1',
        'amount_millimes': 21000,
      })
      ..notifyUser('b1', NotificationKind.applicationReviewed, {
        'status': 'refused',
      })
      ..notify();
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('2 jdod'), findsOneWidget);

    await tester.tap(find.byKey(const Key('notifications')));
    await tester.pumpAndSettle();
    expect(find.text('7ad fetek : 21.000 DT'), findsOneWidget);
    expect(db.notifications.every((n) => n.isRead), isTrue);
    // A buyer can sell too, from their mini boutique (ADR 0022).
    expect(find.byKey(const Key('pref-selling')), findsOneWidget);

    await tester.tap(find.byKey(const Key('pref-auctions')));
    await tester.pumpAndSettle();
    expect(db.notificationPrefs['b1']!.auctions, isFalse);
    db
      ..notifyUser('b1', NotificationKind.outbid)
      ..notify();
    await tester.pumpAndSettle();
    expect(db.notifications, hasLength(2));

    await tester.tap(find.byKey(const Key('notification-n-2')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('applyShopName')), findsOneWidget);
  });
}
