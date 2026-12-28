import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/notifications/domain/app_notification.dart';

import 'package:souk_live/features/messages/data/fake_message_repository.dart';

import '../support/pump_app.dart';

/// P3-04: a buyer writes to a shop about a product, sees the answer in the
/// inbox, then blocks and reports the shop.
void main() {
  testWidgets('message a seller, inbox, block and report', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: false);

    // Live l1 belongs to Sabbat Sami (s2).
    await openLives(tester);
    await tester.tap(find.byKey(const Key('live-l1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('openShop')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('messageSeller')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('messageAttachItem')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pickItem-s2-1')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pendingItem')), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('messageInput')),
      'Famma size 42?',
    );
    await tester.tap(find.byKey(const Key('messageSend')));
    await tester.pumpAndSettle();
    final sent = db.directMessages.single;
    expect(sent.body, 'Famma size 42?');
    expect(sent.itemId, 's2-1');
    expect(find.byKey(Key('message-${sent.id}')), findsOneWidget);
    expect(find.byKey(const Key('pendingItem')), findsNothing);
    expect(
      db.notifications.where(
        (n) => n.userId == 's2' && n.kind == NotificationKind.messageReceived,
      ),
      hasLength(1),
    );

    // The shop answers; the buyer finds it in the inbox, unread.
    for (var i = 0; i < 3; i++) {
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }
    // Answer while the thread is closed, through the same rules.
    await tester.runAsync(
      () =>
          FakeMessageRepository(db)
              .send(id: 'reply-1', senderId: 's2', to: 'b1', body: 'Ey famma'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('messages')));
    await tester.tap(find.byKey(const Key('messages')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('conversation-s2')), findsOneWidget);
    expect(find.byKey(const Key('unread-s2')), findsOneWidget);
    await tester.tap(find.byKey(const Key('conversation-s2')));
    await tester.pumpAndSettle();
    expect(find.text('Ey famma'), findsOneWidget);
    expect(db.conversations.values.single.unreadFor('b1'), isFalse);

    // Block, then report.
    await tester.tap(find.byKey(const Key('threadMenu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('messageBlock')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('blockedBanner')), findsOneWidget);
    expect(db.blocks, {('b1', 's2')});

    await tester.tap(find.byKey(const Key('threadMenu')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('messageReport')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('reportReason')), 'Spam');
    await tester.tap(find.byKey(const Key('reportSend')));
    await tester.pumpAndSettle();
    expect(db.reports.last.targetId, 's2');
    expect(db.reports.last.reason, 'Spam');
  });
}
