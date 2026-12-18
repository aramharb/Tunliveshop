import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/auctions/data/fake_auction_repository.dart';
import 'package:souk_live/features/auctions/domain/auction.dart';
import 'package:souk_live/features/notifications/data/fake_notification_repository.dart';
import 'package:souk_live/features/notifications/domain/app_notification.dart';
import 'package:souk_live/features/notifications/presentation/notifications_screen.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

/// P2-10: what the fake writes matches the server's notification triggers.
void main() {
  late FakeBackend db;
  var now = DateTime(2026, 12, 16, 20);

  setUp(() => db = FakeBackend(latency: Duration.zero, clock: () => now));
  tearDown(() => db.dispose());

  List<AppNotification> of(String user) =>
      db.notifications.where((n) => n.userId == user).toList();

  test('each kind belongs to one switch', () {
    expect(groupOf(NotificationKind.followedLive), NotificationGroup.lives);
    expect(groupOf(NotificationKind.outbid), NotificationGroup.auctions);
    expect(groupOf(NotificationKind.orderUpdate), NotificationGroup.orders);
    expect(groupOf(NotificationKind.lowStock), NotificationGroup.selling);
    const prefs = NotificationPrefs();
    expect(NotificationKind.values.every(prefs.allows), isTrue);
    final noOrders = prefs.set(NotificationGroup.orders, on: false);
    expect(noOrders.allows(NotificationKind.requestUpdate), isFalse);
    expect(noOrders.allows(NotificationKind.auctionWon), isTrue);
  });

  test('a switched-off group writes nothing', () {
    db.notificationPrefs['b1'] = const NotificationPrefs(orders: false);
    db
      ..notifyUser('b1', NotificationKind.orderUpdate)
      ..notifyUser('b1', NotificationKind.outbid)
      ..notifyUser(null, NotificationKind.outbid);
    expect(of('b1').map((n) => n.kind), [NotificationKind.outbid]);
  });

  test('buying tells the buyer, and the last pieces warn the seller', () async {
    final repo = FakePurchaseRepository(db);
    final item = db.items['s1-1']!;
    db.items['s1-1'] = item.copyWith(stock: 2);
    // A live of s1, where s1-1 is on sale.
    db.lives['l9'] = db.lives['l1']!.copyWith(id: 'l9', sellerId: 's1');
    final r = await repo.buyNow(
      purchaseId: 'p1',
      liveId: 'l9',
      itemId: 's1-1',
      buyerId: 'b1',
    );
    expect(r, isA<Ok<Object?>>());
    expect(of('b1').single.kind, NotificationKind.purchaseConfirmed);
    expect(of('b1').single.data['amount_millimes'], item.priceMillimes);
    // The seller hears who pressed Buy, and that the stock runs low.
    expect(of('s1').map((n) => n.kind), {
      NotificationKind.lowStock,
      NotificationKind.buyRequest,
    });
    final low = of('s1')
        .singleWhere((n) => n.kind == NotificationKind.lowStock);
    expect(low.data['stock'], lowStockThreshold);
  });

  test('outbid goes to the old leader, the win to the winner', () async {
    final repo = FakeAuctionRepository(db);
    db.items['s2-4'] = db.items['s2-4']!.copyWith(
      sellingMethod: SellingMethod.auction,
      priceMillimes: 20000,
    );
    final a = (await repo.startAuction(
      callerId: 's2',
      liveId: 'l1',
      itemId: 's2-4',
      startPriceMillimes: 20000,
      minIncrementMillimes: 1000,
      duration: const Duration(seconds: 30),
      mode: AuctionMode.standard,
    )) as Ok<Auction>;
    Future<void> bid(String who, int amount) => repo.placeBid(
      bidId: '$who-$amount',
      auctionId: a.value.id,
      bidderId: who,
      amountMillimes: amount,
    );
    await bid('b1', 20000);
    expect(db.notifications, isEmpty);
    await bid('b2', 21000);
    expect(of('b1').single.kind, NotificationKind.outbid);
    await bid('b1', 23000);
    expect(of('b2').single.data['amount_millimes'], 23000);
    now = now.add(const Duration(minutes: 1));
    await repo.closeAuction(a.value.id);
    expect(of('b1').map((n) => n.kind), [
      NotificationKind.outbid,
      NotificationKind.auctionWon,
    ]);
    expect(of('b2'), hasLength(1), reason: 'losers hear nothing more');
  });

  test('an order step goes to the other party, never on open', () {
    final order = Order(
      id: 'o1',
      number: 7,
      liveId: 'l1',
      sellerId: 's1',
      buyerId: 'b1',
      createdAt: now,
    );
    db
      ..orders['o1'] = order
      ..addOrderEvent(
        OrderEvent(orderId: 'o1', status: OrderStatus.open, at: now),
      )
      ..addOrderEvent(
        OrderEvent(
          orderId: 'o1',
          status: OrderStatus.confirmed,
          at: now,
          actorId: 's1',
        ),
      )
      ..addOrderEvent(
        OrderEvent(
          orderId: 'o1',
          status: OrderStatus.completed,
          at: now,
          actorId: 'b1',
        ),
      );
    expect(db.orderEvents, hasLength(3));
    final buyer = of('b1').single;
    expect((buyer.data['number'], buyer.data['to_seller']), (7, false));
    expect(notificationTarget(buyer), AppRoutes.orderFor('o1'));
    final seller = of('s1').single;
    expect(seller.data['status'], 'completed');
    expect(notificationTarget(seller), AppRoutes.sellerOrders);
  });

  test('the repository lists newest first and marks all read', () async {
    final repo = FakeNotificationRepository(db);
    db.notifyUser('b1', NotificationKind.outbid, {'live_id': 'l1'});
    now = now.add(const Duration(minutes: 1));
    db.notifyUser('b1', NotificationKind.auctionWon, {'live_id': 'l1'});
    final list = await repo.watchNotifications('b1').first;
    expect(list.map((n) => n.kind), [
      NotificationKind.auctionWon,
      NotificationKind.outbid,
    ]);
    expect(notificationTarget(list.first), AppRoutes.liveRoomFor('l1'));
    await repo.markAllRead('b1');
    expect(db.notifications.every((n) => n.isRead), isTrue);
    await repo.savePrefs('b1', const NotificationPrefs(lives: false));
    expect((await repo.watchPrefs('b1').first).lives, isFalse);
  });
}
