import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/messages/data/fake_message_repository.dart';
import 'package:souk_live/features/messages/domain/direct_message.dart';
import 'package:souk_live/features/notifications/domain/app_notification.dart';
import 'package:souk_live/features/orders/domain/order.dart';

import 'profile_test.dart' show failsWith;

/// P3-04: private messages between a buyer and a seller, blocks, reports.
void main() {
  late FakeBackend db;
  late FakeMessageRepository repo;
  var now = DateTime(2026, 12, 17, 20);

  setUp(() {
    now = DateTime(2026, 12, 17, 20);
    db = FakeBackend(latency: Duration.zero, clock: () => now);
    repo = FakeMessageRepository(db);
  });
  tearDown(() => db.dispose());

  Future<Result<DirectMessage>> send(
    String id,
    String from,
    String to, [
    String body = 'Salem',
  ]) => repo.send(id: id, senderId: from, to: to, body: body);

  test('message text checks', () {
    expect(checkMessageBody('  '), RuleCode.invalidMessage);
    expect(
      checkMessageBody('x' * (maxMessageLength + 1)),
      RuleCode.invalidMessage,
    );
    expect(checkMessageBody(' ahla '), isNull);
  });

  test('a buyer writes to a shop; the shop is told and can answer', () async {
    final sent = await send('m1', 'b1', 's2', '  Famma size 42?  ');
    expect(sent, isA<Ok<DirectMessage>>());
    final c = db.conversations.values.single;
    expect((c.buyerId, c.sellerId), ('b1', 's2'));
    expect(db.directMessages.single.body, 'Famma size 42?');
    expect(c.unreadFor('s2'), isTrue);
    expect(c.unreadFor('b1'), isFalse);

    final n = db.notifications.last;
    expect(n.userId, 's2');
    expect(n.kind, NotificationKind.messageReceived);
    expect(n.data['from_id'], 'b1');
    expect(n.data['preview'], 'Famma size 42?');

    now = now.add(const Duration(minutes: 1));
    expect(await send('m2', 's2', 'b1', 'Ey famma'), isA<Ok<DirectMessage>>());
    expect(db.conversations.length, 1);
    expect(db.conversations.values.single.unreadFor('b1'), isTrue);

    await repo.markRead(userId: 'b1', otherId: 's2');
    expect(db.conversations.values.single.unreadFor('b1'), isFalse);
    final thread = await repo.watchThread('b1', 's2').first;
    expect(thread.map((m) => m.id), ['m1', 'm2']);
    final list = await repo.watchConversations('s2').first;
    expect(list.single.lastPreview, 'Ey famma');
  });

  test('a shop cannot write first unless it shares an order', () async {
    expect(await send('m1', 's2', 'b2'), failsWith(RuleCode.notOwner));
    db.orders['o1'] = Order(
      id: 'o1',
      number: 1,
      liveId: 'l1',
      sellerId: 's2',
      buyerId: 'b2',
      createdAt: now,
    );
    expect(
      await repo.send(
        id: 'm2',
        senderId: 's2',
        to: 'b2',
        body: 'Commande mte3ek',
        orderId: 'o1',
      ),
      isA<Ok<DirectMessage>>(),
    );
    // An order of someone else is not found.
    expect(
      await repo.send(
        id: 'm3',
        senderId: 'b1',
        to: 's2',
        body: 'x',
        orderId: 'o1',
      ),
      failsWith(RuleCode.notFound),
    );
  });

  test('items must be the shop own', () async {
    expect(
      await repo.send(
        id: 'm1',
        senderId: 'b1',
        to: 's2',
        body: 'Hedha?',
        itemId: 's3-1',
      ),
      failsWith(RuleCode.notFound),
    );
    expect(
      await repo.send(
        id: 'm2',
        senderId: 'b1',
        to: 's2',
        body: 'Hedha?',
        itemId: 's2-1',
      ),
      isA<Ok<DirectMessage>>(),
    );
  });

  test('two buyers cannot write to each other, nor to themselves', () async {
    expect(await send('m1', 'b1', 'b2'), failsWith(RuleCode.notFound));
    expect(await send('m2', 'b1', 'b1'), failsWith(RuleCode.notFound));
    expect(
      await send('m3', 'b1', 's2', ' '),
      failsWith(RuleCode.invalidMessage),
    );
  });

  test('a block stops messages both ways', () async {
    await send('m1', 'b1', 's2');
    await repo.setBlocked(userId: 's2', otherId: 'b1', blocked: true);
    expect(await repo.watchBlocked('s2', 'b1').first, isTrue);
    expect(await repo.watchBlocked('b1', 's2').first, isFalse);
    expect(await send('m2', 'b1', 's2'), failsWith(RuleCode.blocked));
    expect(await send('m3', 's2', 'b1'), failsWith(RuleCode.blocked));
    await repo.setBlocked(userId: 's2', otherId: 'b1', blocked: false);
    expect(await send('m4', 'b1', 's2'), isA<Ok<DirectMessage>>());
  });

  test('twenty messages a minute at most', () async {
    for (var i = 0; i < messagesPerMinute; i++) {
      expect(await send('m$i', 'b1', 's2'), isA<Ok<DirectMessage>>());
    }
    expect(await send('extra', 'b1', 's2'), failsWith(RuleCode.limitReached));
    now = now.add(const Duration(minutes: 2));
    expect(await send('later', 'b1', 's2'), isA<Ok<DirectMessage>>());
  });

  test('retrying with the same id sends nothing new', () async {
    await send('m1', 'b1', 's2');
    final count = db.notifications.length;
    expect(await send('m1', 'b1', 's2'), isA<Ok<DirectMessage>>());
    expect(db.directMessages.length, 1);
    expect(db.notifications.length, count);
    expect(await send('m1', 'b2', 's2'), failsWith(RuleCode.notOwner));
  });

  test('no notification when the person turned messages off', () async {
    db.notificationPrefs['s2'] = const NotificationPrefs(messages: false);
    final count = db.notifications.length;
    await send('m1', 'b1', 's2');
    expect(db.notifications.length, count);
  });

  test('reports go to the owner list', () async {
    await send('m1', 'b1', 's2');
    await repo.report(reporterId: 's2', reason: 'Spam', messageId: 'm1');
    await repo.report(reporterId: 's2', reason: 'Yseb', userId: 'b1');
    expect(db.reports.map((r) => (r.targetType, r.targetId)), [
      ('message', 'm1'),
      ('user', 'b1'),
    ]);
    expect(
      await repo.report(reporterId: 's2', reason: ' ', userId: 'b1'),
      failsWith(RuleCode.notFound),
    );
  });
}
