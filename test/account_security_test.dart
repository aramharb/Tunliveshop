import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/auctions/data/fake_auction_repository.dart';
import 'package:souk_live/features/auctions/domain/auction.dart';
import 'package:souk_live/features/auth/data/fake_auth_repository.dart';
import 'package:souk_live/features/discovery/data/fake_live_repository.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/messages/data/fake_message_repository.dart';
import 'package:souk_live/features/orders/data/fake_order_repository.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';
import 'package:souk_live/features/seller_items/data/fake_item_repository.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/shop/data/fake_shop_repository.dart';
import 'package:souk_live/features/trust/data/fake_trust_repository.dart';
import 'package:souk_live/features/trust/domain/account_freeze.dart';

import 'profile_test.dart' show failsWith;

void main() {
  late DateTime now;
  late FakeBackend db;
  late FakeTrustRepository trust;

  setUp(() {
    now = DateTime(2026, 12, 18, 14);
    db = FakeBackend(latency: Duration.zero, clock: () => now);
    trust = FakeTrustRepository(db);
  });
  tearDown(() => db.dispose());

  test(
    'a report freezes the account, ends its lives and keeps the note',
    () async {
      expect(db.lives['l1']!.status, LiveStatus.live);
      final r = await trust.reportHacked(
        userId: 's2',
        note: '  telephone tsarq ',
      );
      expect(r, isA<Ok<AccountFreeze>>());
      final freeze = db.accountFreezes['s2']!;
      expect(freeze.isFrozen, isTrue);
      expect(freeze.note, 'telephone tsarq');
      expect(freeze.reportedAt, now);
      expect(db.lives['l1']!.status, LiveStatus.ended);
      expect(db.pinned['l1'], isNull);
      // Another seller's live goes on.
      expect(db.lives['l2']!.status, LiveStatus.live);

      // A second report changes nothing.
      now = now.add(const Duration(hours: 1));
      await trust.reportHacked(userId: 's2', note: 'again');
      expect(db.accountFreezes['s2']!.note, 'telephone tsarq');
      expect(db.accountFreezes['s2']!.reportedAt, isNot(now));
    },
  );

  test('a note over 500 characters is refused', () async {
    expect(
      await trust.reportHacked(userId: 'b1', note: 'x' * 501),
      failsWith(RuleCode.invalidRequest),
    );
    expect(db.accountFreezes, isEmpty);
  });

  test('a frozen seller cannot sell, edit, go live or write', () async {
    await trust.reportHacked(userId: 's2');
    final shop = db.shops['s2']!;
    expect(
      await FakeShopRepository(db).saveShop(
        callerId: 's2',
        shop: shop.copyWith(name: 'Hack'),
      ),
      failsWith(RuleCode.accountFrozen),
    );
    final item = db.items['s2-2']!;
    expect(
      await FakeItemRepository(db).saveItem(item.copyWith(priceMillimes: 1000)),
      failsWith(RuleCode.accountFrozen),
    );
    final lives = FakeLiveRepository(db);
    expect(
      await lives.createLive(
        sellerId: 's2',
        title: 'Live jdid',
        category: 'shoes',
      ),
      failsWith(RuleCode.accountFrozen),
    );
    db.items['s2-4'] = db.items['s2-4']!.copyWith(
      sellingMethod: SellingMethod.auction,
    );
    expect(
      await FakeAuctionRepository(db).startAuction(
        callerId: 's2',
        liveId: 'l1',
        itemId: 's2-4',
        startPriceMillimes: 20000,
        minIncrementMillimes: 1000,
        duration: const Duration(seconds: 30),
        mode: AuctionMode.standard,
      ),
      failsWith(RuleCode.accountFrozen),
    );
    expect(
      await FakeMessageRepository(db).send(
        id: 'm-hack',
        senderId: 's2',
        to: 'b1',
        body: 'Ab3ath el flous 9bal',
      ),
      failsWith(RuleCode.accountFrozen),
    );
    // A frozen account cannot buy either.
    expect(
      await FakePurchaseRepository(db).buyNow(
        purchaseId: 'p-hack',
        liveId: 'l2',
        itemId: 's3-1',
        buyerId: 's2',
      ),
      failsWith(RuleCode.accountFrozen),
    );

    // The owner's check lifts it.
    trust.release('s2');
    expect(db.accountFreezes['s2']!.status, FreezeStatus.released);
    expect(db.accountFreezes['s2']!.reviewedAt, now);
    expect(
      await FakeShopRepository(db).saveShop(
        callerId: 's2',
        shop: shop.copyWith(name: 'Sabbat Sami 2'),
      ),
      isA<Ok<Object?>>(),
    );
  });

  test('open orders of a frozen buyer wait, for both sides', () async {
    await FakePurchaseRepository(db)
        .buyNow(purchaseId: 'p1', liveId: 'l1', itemId: 's2-1', buyerId: 'b1');
    final orders = FakeOrderRepository(db);
    final summary = await orders
        .watchMyOrderInLive(buyerId: 'b1', liveId: 'l1')
        .first;
    final orderId = summary!.order.id;
    await trust.reportHacked(userId: 'b1');
    expect(
      await orders.checkout(
        orderId: orderId,
        buyerId: 'b1',
        addressId: 'a-b1-1',
      ),
      failsWith(RuleCode.accountFrozen),
    );
    expect(
      await orders.cancelOrder(
        orderId: orderId,
        sellerId: 's2',
        reason: 'test',
      ),
      failsWith(RuleCode.accountFrozen),
    );
  });

  test('sign out on the other phones keeps this one', () async {
    final auth = FakeAuthRepository(db);
    expect(await auth.signOutOtherDevices(), failsWith(RuleCode.notFound));
    await auth.signInDev(asSeller: false);
    expect(await auth.signOutOtherDevices(), isA<Ok<void>>());
    expect(db.otherDevicesSignedOutAt['b1'], now);
    expect(auth.currentUser?.id, 'b1');
  });
}
