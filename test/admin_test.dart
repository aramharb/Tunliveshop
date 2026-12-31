import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/env/app_env.dart';
import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/admin/data/fake_admin_repository.dart';
import 'package:souk_live/features/admin/domain/admin.dart';
import 'package:souk_live/features/auctions/data/fake_auction_repository.dart';
import 'package:souk_live/features/auctions/domain/auction.dart';
import 'package:souk_live/features/auth/domain/app_user.dart';
import 'package:souk_live/features/discovery/data/fake_browsing_repository.dart';
import 'package:souk_live/features/discovery/data/fake_live_repository.dart';
import 'package:souk_live/features/discovery/data/fake_product_feed_repository.dart';
import 'package:souk_live/features/discovery/data/fake_ranking.dart';
import 'package:souk_live/features/discovery/domain/live_filter.dart';
import 'package:souk_live/features/discovery/domain/product_feed.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/offers/data/fake_offer_repository.dart';
import 'package:souk_live/features/offers/domain/price_offer.dart';
import 'package:souk_live/features/orders/data/fake_order_repository.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/features/score/data/fake_score_repository.dart';
import 'package:souk_live/features/score/domain/score.dart';
import 'package:souk_live/features/seller_items/data/fake_item_repository.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/shop/data/fake_shop_repository.dart';
import 'package:souk_live/features/shop/data/shop_repository.dart';

import 'profile_test.dart' show failsWith;

/// Scope 18.7: what an admin may do, and what a closed seller may not.
void main() {
  late FakeBackend db;
  late FakeAdminRepository admin;
  late DateTime now;

  setUp(() {
    now = DateTime(2026, 12, 31, 12);
    db = FakeBackend(latency: Duration.zero, clock: () => now);
    db.users['a'] = const AppUser(id: 'a', displayName: 'Admin', isAdmin: true);
    admin = FakeAdminRepository(db);
  });
  tearDown(() => db.dispose());

  Future<void> report(String id) => FakeScoreRepository(db).reportSeller(
    id: id,
    reporterId: 'b1',
    sellerId: 's2',
    reason: ReportReason.other,
  );

  Future<void> close([String seller = 's2']) async => expect(
    await admin.closeSeller(
      adminId: 'a',
      sellerId: seller,
      reason: 'Signalet barcha',
    ),
    isA<Ok<void>>(),
  );

  test('a non-admin is refused on every read and write', () async {
    await report('r1');
    for (final id in ['b1', 's1', 's2', 'nobody']) {
      expect(await admin.watchUsers(adminId: id).first, isEmpty);
      expect(await admin.watchUser(adminId: id, userId: 's2').first, isNull);
      expect(
        await admin.assignPoints(
          adminId: id,
          userId: 'b1',
          points: 10,
          reason: 'Bravo',
        ),
        failsWith(RuleCode.notAdmin),
      );
      expect(
        await admin.closeSeller(adminId: id, sellerId: 's2', reason: 'Test'),
        failsWith(RuleCode.notAdmin),
      );
      expect(
        await admin.reopenSeller(adminId: id, sellerId: 's2'),
        failsWith(RuleCode.notAdmin),
      );
      expect(
        await admin.closeReport(adminId: id, reportId: 'r1'),
        failsWith(RuleCode.notAdmin),
      );
    }
    expect(db.scoreAdjustments, isEmpty);
    expect(db.closedSellers, isEmpty);
    expect(db.sellerReports['r1']!.status, ReportStatus.open);
  });

  test('the route needs an admin and a build that has the screen', () {
    expect(const AppEnv(mode: AppMode.mock).adminEnabled, isTrue);
    expect(const AppEnv(mode: AppMode.dev).adminEnabled, isTrue);
    expect(const AppEnv(mode: AppMode.prod).adminEnabled, isFalse);
    for (final path in [AppRoutes.admin, AppRoutes.adminUserFor('s2')]) {
      String? go(String? user, {required bool admin}) =>
          authRedirect(db.users[user], path, admin: admin);
      expect(go('a', admin: true), isNull);
      expect(go('a', admin: false), AppRoutes.discovery);
      expect(go('b1', admin: true), AppRoutes.discovery);
      expect(go('s1', admin: true), AppRoutes.discovery);
      expect(go(null, admin: true), AppRoutes.login);
    }
  });

  test('list: buyers and sellers, filters and search', () async {
    await report('r1');
    await close('s3');
    final rows = await admin.watchUsers(adminId: 'a').first;
    expect(rows, hasLength(11));
    expect(rows.singleWhere((r) => r.user.id == 's2').openReports, 1);
    List<String> ids(AdminFilter filter, [String query = '']) => [
      for (final r in filterAdminUsers(rows, filter: filter, query: query))
        r.user.id,
    ];
    expect(ids(AdminFilter.buyers), ['b1', 'b2', 'b3', 'b4', 'b5']);
    expect(ids(AdminFilter.sellers), hasLength(6));
    expect(ids(AdminFilter.closed), ['s3']);
    expect(ids(AdminFilter.all, ' YASS '), ['b1']);
    expect(ids(AdminFilter.sellers, 'yass'), isEmpty);
  });

  test('points: buyer score, seller figure, bounds and reason', () async {
    Future<Result<ScoreEntry>> give(
      String user,
      int points, [
      String reason = 'Ya3tik sa7a',
    ]) => admin.assignPoints(
      adminId: 'a',
      userId: user,
      points: points,
      reason: reason,
    );
    expect(await give('b1', 0), failsWith(RuleCode.invalidReason));
    expect(await give('b1', 1001), failsWith(RuleCode.invalidReason));
    expect(await give('b1', 5, ' a '), failsWith(RuleCode.invalidReason));
    expect(await give('nobody', 5), failsWith(RuleCode.notFound));
    expect(await give('a', 5), failsWith(RuleCode.notFound));
    expect(await give('b1', -15), isA<Ok<ScoreEntry>>());
    expect(await give('s2', 7), isA<Ok<ScoreEntry>>());
    final buyer = await admin.watchUser(adminId: 'a', userId: 'b1').first;
    expect(buyer!.score.buyerScore, -15);
    expect(buyer.ledger.single.reason, 'Ya3tik sa7a');
    final seller = await admin.watchUser(adminId: 'a', userId: 's2').first;
    expect(seller!.score.sellerPoints, 7);
    expect(seller.score.buyerScore, 0);
  });

  test(
    'a looked-at report closes; only sellers close, with a reason',
    () async {
      await report('r1');
      expect(
        await admin.closeReport(adminId: 'a', reportId: 'r1'),
        isA<Ok<void>>(),
      );
      final d = await admin.watchUser(adminId: 'a', userId: 's2').first;
      expect((d!.openReports, d.totalReports), (0, 1));

      expect(
        await admin.closeSeller(adminId: 'a', sellerId: 'b1', reason: 'Test'),
        failsWith(RuleCode.notFound),
      );
      expect(
        await admin.closeSeller(adminId: 'a', sellerId: 's2', reason: ' '),
        failsWith(RuleCode.invalidReason),
      );
      expect(db.closedSellers, isEmpty);
    },
  );

  group('a closed seller', () {
    test('cannot go live, and what was on air stops', () async {
      final lives = FakeLiveRepository(db);
      await close();
      expect(db.lives['l1']!.status, LiveStatus.ended);
      expect(
        await lives.createLive(sellerId: 's2', title: 'Live', category: 'dar'),
        failsWith(RuleCode.sellerClosed),
      );
      // A live planned before.
      db.addLive(
        LiveSession(
          id: 'planned',
          sellerId: 's2',
          title: 'Ghodwa',
          category: 'sbabet',
          status: LiveStatus.scheduled,
          scheduledAt: now.add(const Duration(minutes: 30)),
        ),
      );
      expect(
        await lives.startLive('planned'),
        failsWith(RuleCode.sellerClosed),
      );
      final found = await lives.search(const LiveFilter());
      expect(
        (found as Ok).value.items.map((LiveSession l) => l.sellerId),
        isNot(contains('s2')),
      );
      expect(
        fakeRecommendations(db, 'b1').map((r) => r.liveId),
        isNot(contains('planned')),
      );
      db.follows['b1'] = {'s2'};
      sendFakeLiveReminders(db);
      expect(db.notifications, isEmpty);

      await admin.reopenSeller(adminId: 'a', sellerId: 's2');
      expect(await lives.startLive('planned'), isA<Ok<void>>());
    });

    test('publishes nothing; drafts and hiding still work', () async {
      final items = FakeItemRepository(db);
      await close();
      final item = db.items['s2-2']!;
      expect(
        await items.saveItem(item.copyWith(id: 'new')),
        failsWith(RuleCode.sellerClosed),
      );
      expect(
        await items.saveItem(
          item.copyWith(id: 'new', status: ItemStatus.draft),
        ),
        isA<Ok<SellerItem>>(),
      );
      Future<Result<SellerItem>> set(ItemStatus status) =>
          items.setStatus(sellerId: 's2', itemId: 's2-2', status: status);
      expect(await set(ItemStatus.inactive), isA<Ok<SellerItem>>());
      expect(await set(ItemStatus.active), failsWith(RuleCode.sellerClosed));
    });

    test('is in no list of products or sellers', () async {
      Future<List<String>> feed() async => [
        for (final p in ((await FakeProductFeedRepository(db).load(
          const ProductFeedFilter(),
        )) as Ok<ProductFeedPage>).value.products)
          p.sellerId,
      ];
      expect(await feed(), contains('s2'));
      await close();
      expect(await feed(), isNot(contains('s2')));
      final found = await FakeLiveRepository(db)
          .searchProducts(const LiveFilter(category: 'sbabet'));
      expect((found as Ok).value.items, isEmpty);
      expect(
        fakeForYou(db, 'b1', limit: 100).map((id) => db.items[id]!.sellerId),
        isNot(contains('s2')),
      );
      final popular = await FakeShopRepository(db)
          .homeSellers(HomeSellerKind.popular);
      expect((popular as Ok<List<String>>).value, isNot(contains('s2')));
      // Kept, only hidden.
      expect(db.items['s2-2'], isNotNull);
      expect(db.shops['s2'], isNotNull);
    });

    test('takes no order: live, direct, offers, bids', () async {
      final offers = FakeOfferRepository(db);
      Future<Result<PriceOffer>> propose(String id, String buyer) =>
          offers.makeDirect(
            offerId: id,
            buyerId: buyer,
            itemId: 's2-3',
            amountMillimes: 80000,
            expectedPriceMillimes: 95000,
          );
      expect(await propose('before', 'b2'), isA<Ok<PriceOffer>>());
      final auctions = FakeAuctionRepository(db);
      db.items['s2-1'] = db.items['s2-1']!.copyWith(
        sellingMethod: SellingMethod.auction,
      );
      db.lives['l1'] = db.lives['l1']!.copyWith(productIds: ['s2-1']);
      final started = await auctions.startAuction(
        callerId: 's2',
        liveId: 'l1',
        itemId: 's2-1',
        startPriceMillimes: 10000,
        minIncrementMillimes: 1000,
        duration: const Duration(minutes: 1),
        mode: AuctionMode.values.first,
      );
      final auctionId = (started as Ok<Auction>).value.id;
      Future<Result<Auction>> bid(String id) => auctions.placeBid(
        bidId: id,
        auctionId: auctionId,
        bidderId: 'b1',
        amountMillimes: 20000,
      );
      expect(await bid('b-1'), isA<Ok<Auction>>());

      await close();
      expect(
        await FakePurchaseRepository(
          db,
        ).buyNow(purchaseId: 'p', liveId: 'l1', itemId: 's2-2', buyerId: 'b1'),
        failsWith(RuleCode.sellerClosed),
      );
      expect(
        await FakeOrderRepository(db).buyDirect(
          purchaseId: 'p',
          buyerId: 'b1',
          itemId: 's2-2',
          addressId: 'a-b1-1',
          expectedPriceMillimes: 55000,
          expectedTotalMillimes: 100000,
        ),
        failsWith(RuleCode.sellerClosed),
      );
      expect(
        await offers.make(
          offerId: 'o',
          buyerId: 'b1',
          liveId: 'l1',
          itemId: 's2-2',
          amountMillimes: 50000,
        ),
        failsWith(RuleCode.sellerClosed),
      );
      expect(await propose('after', 'b1'), failsWith(RuleCode.sellerClosed));
      for (final answer in [OfferAnswer.accept, OfferAnswer.counter]) {
        expect(
          await offers.answer(
            offerId: 'before',
            callerId: 's2',
            answer: answer,
            counterMillimes: answer == OfferAnswer.counter ? 90000 : null,
          ),
          failsWith(RuleCode.sellerClosed),
          reason: answer.name,
        );
      }
      expect(await bid('b-2'), failsWith(RuleCode.sellerClosed));
      expect(
        await auctions.setAutoBid(
          auctionId: auctionId,
          bidderId: 'b2',
          maxMillimes: 50000,
        ),
        failsWith(RuleCode.sellerClosed),
      );
      expect(
        await auctions.placePreBid(
          liveId: 'l1',
          itemId: 's2-1',
          bidderId: 'b2',
          maxMillimes: 200000,
        ),
        failsWith(RuleCode.sellerClosed),
      );
      // The auction on air has no winner.
      now = now.add(const Duration(minutes: 5));
      final over = await auctions.closeAuction(auctionId);
      expect((over as Ok<Auction>).value.status, AuctionStatus.unsold);
      expect(db.purchases, isEmpty);
    });

    test('still delivers or cancels open orders, no new buyer', () async {
      final buy = FakePurchaseRepository(db);
      final orders = FakeOrderRepository(db);
      db.items['s2-2'] = db.items['s2-2']!.copyWith(stock: 2);
      for (final b in ['b1', 'b2', 'b3']) {
        await buy.buyNow(
          purchaseId: 'p-$b',
          liveId: 'l1',
          itemId: 's2-2',
          buyerId: b,
        );
      }
      Future<String> orderOf(String buyer) async =>
          (await orders.watchBuyerOrders(buyer).first).single.order.id;
      final toDeliver = await orderOf('b1');
      final toCancel = await orderOf('b2');
      await orders.checkout(
        orderId: toDeliver,
        buyerId: 'b1',
        addressId: 'a-b1-1',
      );

      await close();
      expect(
        await orders.confirmOrder(orderId: toDeliver, sellerId: 's2'),
        isA<Ok<void>>(),
      );
      for (final to in [
        OrderStatus.preparing,
        OrderStatus.ready,
        OrderStatus.shipped,
        OrderStatus.delivered,
      ]) {
        expect(
          await orders.advanceOrder(
            orderId: toDeliver,
            sellerId: 's2',
            to: to,
            cashMillimes: 55000,
            collectedBy: CashCollector.courier,
          ),
          isA<Ok<void>>(),
          reason: to.name,
        );
      }
      expect(
        await orders.cancelOrder(
          orderId: toCancel,
          sellerId: 's2',
          reason: 'Ma fama chay',
        ),
        isA<Ok<void>>(),
      );
      // The piece goes back to stock, not to the next buyer in line.
      expect(db.purchases['p-b3']!.status, PurchaseStatus.backup);
      expect(db.items['s2-2']!.stock, 1);
      expect(await orders.watchBuyerOrders('b3').first, isEmpty);
    });
  });
}
