import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/audience/data/fake_audience_repository.dart';
import 'package:souk_live/features/chat/data/fake_chat_repository.dart';

import '../support/pump_app.dart';

/// Scrolls the seller's audience tab until [finder] shows.
Future<void> inPanel(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    100,
    scrollable: find
        .descendant(
          of: find.byKey(const Key('audiencePanel')),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.pumpAndSettle();
}

/// P3-10: the seller's audience tab and what a viewer sees.
void main() {
  testWidgets('seller blocks a word, starts a poll and mutes a viewer', (
    tester,
  ) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: true);
    await tester.tap(find.text('Go Live'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('newLive')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('newLiveTitle')), 'Soldes');
    await scrollTo(tester, find.byKey(const Key('newLiveCreate')));
    await tester.tap(find.byKey(const Key('newLiveCreate')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('goLive')));
    await tester.pumpAndSettle();
    final liveId = db.lives.values.firstWhere((l) => l.sellerId == 's1').id;
    await FakeAudienceRepository(db).heartbeat(liveId: liveId, userId: 'b1');

    await tester.tap(find.byKey(const Key('tab-audience')));
    await tester.pumpAndSettle();
    await inPanel(tester, find.byKey(const Key('viewer-b1')));
    expect(find.byKey(const Key('viewer-b1')), findsOneWidget);
    await tester.drag(
      find.byKey(const Key('audiencePanel')),
      const Offset(0, 2000),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('verifiedOnly')));
    await tester.pumpAndSettle();
    expect(db.lives[liveId]!.verifiedBuyersOnly, isTrue);

    await tester.tap(find.byKey(const Key('openBlockedWords')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('blockedWordInput')), 'Khayeb');
    await tester.tap(find.byKey(const Key('blockedWordAdd')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('word-khayeb')), findsOneWidget);
    expect(db.blockedWords['s1'], {'khayeb'});
    await tester.tapAt(const Offset(180, 60));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('newPoll')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('pollQuestion')), 'Ama loun?');
    await tester.enterText(find.byKey(const Key('pollInput-0')), 'A7mer');
    await tester.tap(find.byKey(const Key('pollStart')));
    await tester.pump();
    expect(find.byKey(const Key('pollInvalid')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('pollInput-1')), 'Azrak');
    await tester.tap(find.byKey(const Key('pollStart')));
    await tester.pumpAndSettle();
    final poll = db.polls.values.single;
    expect(poll.options, ['A7mer', 'Azrak']);
    await inPanel(tester, find.byKey(Key('poll-${poll.id}')));
    expect(find.byKey(Key('poll-${poll.id}')), findsOneWidget);

    await inPanel(tester, find.byKey(const Key('viewer-b1')));
    await tester.tap(find.byKey(const Key('viewer-b1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('mute-15')));
    await tester.pumpAndSettle();
    expect(db.mutes[(liveId, 'b1')], isNotNull);

    await tester.drag(
      find.byKey(const Key('audiencePanel')),
      const Offset(0, 2000),
    );
    await tester.pumpAndSettle();
    await inPanel(tester, find.byKey(const Key('pollClose')));
    await tester.tap(find.byKey(const Key('pollClose')));
    await tester.pumpAndSettle();
    expect(db.polls[poll.id]!.closedAt, isNotNull);
  });

  testWidgets('seller filters questions and hides a comment', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: true);
    await tester.tap(find.text('Go Live'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('newLive')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('newLiveTitle')), 'Soldes');
    await scrollTo(tester, find.byKey(const Key('newLiveCreate')));
    await tester.tap(find.byKey(const Key('newLiveCreate')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('goLive')));
    await tester.pumpAndSettle();
    final liveId = db.lives.values.firstWhere((l) => l.sellerId == 's1').id;
    final chat = FakeChatRepository(db);
    await chat.sendComment(
      messageId: 'q1',
      liveId: liveId,
      authorId: 'b1',
      text: 'b9addech?',
    );
    await chat.sendComment(
      messageId: 'c1',
      liveId: liveId,
      authorId: 'b2',
      text: 'raqmi 22 333 444',
    );

    await tester.tap(find.byKey(const Key('tab-chat')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('chatFilter-questions')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('chatFilter-questions')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('chat-q1')), findsOneWidget);
    expect(find.byKey(const Key('chat-c1')), findsNothing);
    await tester.ensureVisible(find.byKey(const Key('chatFilter-all')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('chatFilter-all')));
    await tester.pumpAndSettle();

    await tester.longPress(find.byKey(const Key('chat-c1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('hideMessage')));
    await tester.pumpAndSettle();
    expect(db.chat['c1']!.hidden, isTrue);
    expect(find.byKey(const Key('hiddenLabel')), findsOneWidget);
  });

  testWidgets('viewer votes, sees the mute, never sees hidden comments', (
    tester,
  ) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    final audience = FakeAudienceRepository(db);
    await audience.startPoll(
      pollId: 'q1',
      sellerId: 's2',
      liveId: 'l1',
      question: 'Ama loun?',
      options: ['A7mer', 'Azrak'],
    );
    final chat = FakeChatRepository(db);
    await chat.sendComment(
      messageId: 'c1',
      liveId: 'l1',
      authorId: 'b2',
      text: 'raqmi 22 333 444',
    );
    await audience.hideMessage(sellerId: 's2', messageId: 'c1', hidden: true);

    await pumpApp(tester, db, signInAsSeller: false);
    await tester.tap(find.byKey(const Key('live-l1')));
    await tester.pumpAndSettle();
    expect(db.liveViewers['l1']?.keys, contains('b1'));
    expect(find.byKey(const Key('chat-c1')), findsNothing);

    await tester.tap(find.byKey(const Key('pollOption-1')));
    await tester.pumpAndSettle();
    expect(db.polls['q1']!.counts, [0, 1]);
    expect(find.text('100%'), findsOneWidget);

    await audience.mute(sellerId: 's2', liveId: 'l1', userId: 'b1', minutes: 5);
    await audience.setVerifiedOnly(sellerId: 's2', liveId: 'l1', on: true);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('mutedNotice')), findsOneWidget);
    expect(find.byKey(const Key('verifiedOnlyNotice')), findsOneWidget);
  });
}
