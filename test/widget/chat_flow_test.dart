import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/chat/data/fake_chat_repository.dart';
import 'package:souk_live/features/chat/domain/chat_message.dart';

import '../support/pump_app.dart';

void main() {
  testWidgets('buyer comments, sees the seller and sales in the chat, and '
      'reacts', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: false);
    await tester.tap(find.byKey(const Key('live-l1')));
    await tester.pumpAndSettle();
    expect(find.text('Mafamma 7atta commentaire, ebda enti'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('chatInput')), ' fama M? ');
    await tester.tap(find.byKey(const Key('chatSend')));
    await tester.pumpAndSettle();
    final mine = db.chat.values.single;
    expect(mine.body, 'fama M?');
    expect(mine.kind, ChatKind.comment);
    expect(find.textContaining('fama M?'), findsOneWidget);

    // The seller answers from their phone: the line carries the badge.
    await FakeChatRepository(db).sendComment(
      messageId: 'sel1',
      liveId: 'l1',
      authorId: 's2',
      text: 'ey, M w L',
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sellerBadge')), findsOneWidget);

    // A reaction floats up, counts, and goes.
    await tester.tap(find.byKey(const Key('react-heart')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(db.reactions['l1'], 1);
    expect(find.byKey(const Key('floatingReaction')), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('floatingReaction')), findsNothing);

    await tester.tap(find.byKey(const Key('moreReactions')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('react-fire')));
    await tester.pumpAndSettle();
    expect(db.recentReactions['l1']!.last.reaction, Reaction.fire);
    // Buying the product on show adds a sale line.
    await tester.tap(find.byKey(const Key('buyNow')));
    await tester.pumpAndSettle();
    await closeBuyChat(tester);
    expect(find.textContaining('Echri taw #001'), findsOneWidget);
  });

  testWidgets('seller writes as the seller, pins a comment and unpins it', (
    tester,
  ) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: true);
    await tester.tap(find.text('Go Live'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('newLive')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('newLiveTitle')), 'Chat');
    await scrollTo(tester, find.byKey(const Key('newLiveCreate')));
    await tester.tap(find.byKey(const Key('newLiveCreate')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('goLive')));
    await tester.pumpAndSettle();
    final liveId = db.lives.values.singleWhere((l) => l.sellerId == 's1').id;

    await tester.tap(find.byKey(const Key('tab-chat')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('chatInput')), 'Mar7ba bikom');
    await tester.tap(find.byKey(const Key('chatSend')));
    await tester.pumpAndSettle();
    expect(db.chat.values.single.kind, ChatKind.seller);
    expect(find.byKey(const Key('sellerBadge')), findsOneWidget);

    final repo = FakeChatRepository(db);
    await repo.sendComment(
      messageId: 'q1',
      liveId: liveId,
      authorId: 'b2',
      text: 'livraison l Sfax?',
    );
    await repo.react(
      liveId: liveId,
      userId: 'b2',
      reaction: Reaction.heart,
      count: 3,
    );
    await tester.pumpAndSettle();
    expect(find.text('3 réaction'), findsOneWidget);

    await tester.longPress(find.byKey(const Key('chat-q1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('pinMessage')));
    await tester.pumpAndSettle();
    expect(db.pinnedMessages[liveId], 'q1');
    expect(find.byKey(const Key('pinnedMessage')), findsOneWidget);

    await tester.tap(find.byKey(const Key('unpinMessage')));
    await tester.pumpAndSettle();
    expect(db.pinnedMessages[liveId], isNull);
    expect(find.byKey(const Key('pinnedMessage')), findsNothing);
  });
}
