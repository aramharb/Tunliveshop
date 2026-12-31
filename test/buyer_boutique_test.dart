import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/env/app_env.dart';
import 'package:souk_live/core/env/env_providers.dart';
import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/page.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/discovery/data/fake_browsing_repository.dart';
import 'package:souk_live/features/discovery/data/fake_live_repository.dart';
import 'package:souk_live/features/discovery/data/fake_product_feed_repository.dart';
import 'package:souk_live/features/discovery/domain/browsing.dart';
import 'package:souk_live/features/discovery/domain/live_filter.dart';
import 'package:souk_live/features/discovery/domain/product_feed.dart';
import 'package:souk_live/features/discovery/presentation/discovery_view_model.dart';
import 'package:souk_live/features/discovery/presentation/market_view_model.dart';
import 'package:souk_live/features/loyalty/domain/loyalty.dart';
import 'package:souk_live/features/messages/data/fake_message_repository.dart';
import 'package:souk_live/features/messages/domain/direct_message.dart';
import 'package:souk_live/features/notifications/domain/app_notification.dart';
import 'package:souk_live/features/notifications/presentation/notifications_screen.dart';
import 'package:souk_live/features/offers/data/fake_offer_repository.dart';
import 'package:souk_live/features/offers/domain/price_offer.dart';
import 'package:souk_live/features/orders/data/fake_order_repository.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/score/domain/score.dart';
import 'package:souk_live/features/seller_application/data/fake_seller_application_repository.dart';
import 'package:souk_live/features/seller_application/domain/seller_application.dart';
import 'package:souk_live/features/seller_items/data/fake_item_repository.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/trust/domain/account_freeze.dart';

import 'profile_test.dart' show failsWith;

/// ADR 0022: the mini boutique of a buyer who is not a seller. Same rules as
/// supabase/tests/buyer_boutique_test.sql.
void main() {
  late FakeBackend db;
  late FakeItemRepository items;
  late FakeOrderRepository orders;
  late DateTime now;

  setUp(() {
    now = DateTime(2026, 12, 31, 12);
    db = FakeBackend(latency: Duration.zero, clock: () => now);
    items = FakeItemRepository(db);
    orders = FakeOrderRepository(db);
    // b1 looks and buys; b2 to b5 sell.
    db.currentUserId = 'b1';
  });
  tearDown(() => db.dispose());

  SellerItem item(
    String id, {
    String owner = 'b2',
    int stock = 1,
    String category = 'ktob.livres',
    Governorate? governorate = Governorate.monastir,
  }) => SellerItem(
    id: id,
    sellerId: owner,
    code: 0,
    title: 'Zzchay $id',
    category: category,
    priceMillimes: 20000,
    stock: stock,
    governorate: governorate,
  );

  Future<void> list(SellerItem i) async =>
      expect(await items.saveItem(i), isA<Ok<SellerItem>>());

  /// Puts an item in place with its date, without the rules.
  void put(String id, String owner, {int minutesAgo = 0}) {
    db.items[id] = item(id, owner: owner);
    db.itemCreatedAt[id] = now.subtract(Duration(minutes: minutesAgo));
  }

  /// Moves the buyer score of [user] (scope 18.7), as an admin does.
  void points(String user, int n) => db.scoreAdjustments.add(
    ScoreEntry(
      userId: user,
      kind: ScoreKind.adminAdjustment,
      points: n,
      createdAt: now,
    ),
  );

  void freeze(String user) => db.accountFreezes[user] = AccountFreeze(
    userId: user,
    status: FreezeStatus.frozen,
    reportedAt: now,
  );

  Future<List<String>> accueil([
    ProductFeedFilter filter = const ProductFeedFilter(),
  ]) async {
    final feed = FakeProductFeedRepository(db);
    final ids = <String>[];
    ProductFeedCursor? next;
    do {
      final page =
          (await feed.load(filter, after: next) as Ok<ProductFeedPage>).value;
      ids.addAll(page.products.map((p) => p.id));
      next = page.next;
    } while (next != null);
    return ids;
  }

  Future<List<String>> lawwej(LiveFilter filter) async {
    final ids = <String>[];
    int? next = 1;
    while (next != null) {
      final r = await FakeLiveRepository(db)
          .searchProducts(filter.copyWith(page: next));
      final page = (r as Ok<PageResult<SellerItem>>).value;
      ids.addAll(page.items.map((i) => i.id));
      next = page.nextPage;
    }
    return ids;
  }

  Future<List<String>> likInti() async => [
    for (final p in (await FakeBrowsingRepository(
      db,
    ).forYou(userId: 'b1') as Ok<List<FeedProduct>>).value)
      p.id,
  ];

  Future<void> search({String query = '', String? category}) =>
      FakeBrowsingRepository(db).record(
        userId: 'b1',
        kind: BrowseKind.search,
        query: query,
        category: category,
      );

  Future<Result<OrderSummary>> buy(String itemId, {String id = 'p1'}) =>
      orders.buyDirect(
        purchaseId: id,
        buyerId: 'b1',
        itemId: itemId,
        addressId: 'a-b1-1',
        expectedPriceMillimes: 20000,
        expectedTotalMillimes: 1000000,
      );

  group('at most 5 on sale', () {
    setUp(() async {
      for (var i = 1; i <= 5; i++) {
        await list(item('i$i'));
      }
    });

    test('added, reactivated and restocked', () async {
      expect(
        await items.saveItem(item('i6')),
        failsWith(RuleCode.buyerItemLimit),
      );
      // Off sale items are not counted, and cannot come back while full.
      await list(item('off').copyWith(status: ItemStatus.inactive));
      await list(item('gone', stock: 0));
      expect(
        await items.setStatus(
          sellerId: 'b2',
          itemId: 'off',
          status: ItemStatus.active,
        ),
        failsWith(RuleCode.buyerItemLimit),
      );
      expect(
        await items.saveItem(db.items['gone']!.copyWith(stock: 1)),
        failsWith(RuleCode.buyerItemLimit),
      );
      // Someone else has their own 5 places.
      await list(item('other', owner: 'b3'));
    });

    test('editing one works; a sold one frees its place', () async {
      await list(db.items['i1']!.copyWith(title: 'Jdid', stock: 4));
      expect(await buy('i2'), isA<Ok<OrderSummary>>());
      await list(item('i6'));
      expect(
        await items.saveItem(item('i7')),
        failsWith(RuleCode.buyerItemLimit),
      );
    });

    test('a cancelled order gives the piece back, off sale', () async {
      final order = (await buy('i2') as Ok<OrderSummary>).value.order;
      await list(item('i6'));
      expect(
        await orders.cancelOrder(
          orderId: order.id,
          sellerId: 'b2',
          reason: 'Ma3adech 3andi',
        ),
        isA<Ok<void>>(),
      );
      expect(db.orders[order.id]!.status, OrderStatus.cancelled);
      final back = db.items['i2']!;
      expect((back.stock, back.status), (1, ItemStatus.inactive));
    });

    test('with a free place it comes back on sale', () async {
      final order = (await buy('i2') as Ok<OrderSummary>).value.order;
      await orders.cancelOrder(
        orderId: order.id,
        sellerId: 'b2',
        reason: 'Ma3adech 3andi',
      );
      final back = db.items['i2']!;
      expect((back.stock, back.status), (1, ItemStatus.active));
    });
  });

  test('only a fixed price, with a category and a governorate', () async {
    for (final bad in [
      item('x', category: ''),
      item('x', category: 'Ktob!'),
      item('x', governorate: null),
      item('x').copyWith(sellingMethod: SellingMethod.auction),
      item('x').copyWith(liveOnly: true),
      item('x', category: '').copyWith(status: ItemStatus.draft),
    ]) {
      expect(
        await items.saveItem(bad),
        failsWith(RuleCode.invalidItem),
        reason: '$bad',
      );
    }
    await list(item('mine'));
    expect(
      await items.saveItem(item('mine', owner: 'b3')),
      failsWith(RuleCode.notOwner),
    );
    expect(
      await items.deleteItem(sellerId: 'b3', itemId: 'mine'),
      failsWith(RuleCode.notOwner),
    );
  });

  test('found by its governorate, bought, shipped and paid', () async {
    await list(item('livre'));
    const found = LiveFilter(query: 'zzchay');
    expect(await lawwej(found), ['livre']);
    expect(await lawwej(found.copyWith(governorate: Governorate.monastir)), [
      'livre',
    ]);
    expect(
      await lawwej(found.copyWith(governorate: Governorate.sfax)),
      isEmpty,
    );
    // No shop: no rating.
    expect(await lawwej(found.copyWith(minRating: 3)), isEmpty);

    final bought = (await buy('livre') as Ok<OrderSummary>).value;
    // No shop: the usual 7 DT.
    expect(bought.order.deliveryFeeMillimes, 7000);
    final told = db.notifications.lastWhere(
      (n) => n.userId == 'b2' && n.kind == NotificationKind.orderUpdate,
    );
    final id = bought.order.id;
    expect(notificationTarget(told, isSeller: false), AppRoutes.orderFor(id));
    expect(notificationTarget(told), AppRoutes.sellerOrders);

    await orders.confirmOrder(orderId: id, sellerId: 'b2');
    for (final to in [
      OrderStatus.preparing,
      OrderStatus.ready,
      OrderStatus.shipped,
      OrderStatus.outForDelivery,
    ]) {
      expect(
        await orders.advanceOrder(orderId: id, sellerId: 'b2', to: to),
        isA<Ok<void>>(),
      );
    }
    expect(
      await orders.advanceOrder(
        orderId: id,
        sellerId: 'b2',
        to: OrderStatus.delivered,
        cashMillimes: 27000,
        collectedBy: CashCollector.seller,
      ),
      isA<Ok<void>>(),
    );
    expect(db.orders[id]!.cashCollectedMillimes, 27000);
  });

  test('a price offer on it is answered by its owner', () async {
    await list(item('livre'));
    final offers = FakeOfferRepository(db);
    expect(
      await offers.makeDirect(
        offerId: 'of1',
        buyerId: 'b1',
        itemId: 'livre',
        amountMillimes: 15000,
        expectedPriceMillimes: 20000,
      ),
      isA<Ok<PriceOffer>>(),
    );
    expect(
      await offers.answer(
        offerId: 'of1',
        callerId: 'b2',
        answer: OfferAnswer.accept,
      ),
      isA<Ok<PriceOffer>>(),
    );
    expect(db.items['livre']!.stock, 0);
  });

  test('the low stock alert of a buyer opens their boutique', () async {
    await list(item('two', stock: 2));
    await buy('two');
    final low = db.notifications.singleWhere(
      (n) => n.kind == NotificationKind.lowStock,
    );
    expect(low.userId, 'b2');
    expect(notificationTarget(low, isSeller: false), AppRoutes.boutique);
    expect(notificationTarget(low), AppRoutes.inventory);
  });

  group('messages', () {
    late FakeMessageRepository messages;
    setUp(() async {
      messages = FakeMessageRepository(db);
      await list(item('livre'));
      await list(item('b1-1', owner: 'b1'));
    });

    Future<Result<DirectMessage>> send(
      String id,
      String from,
      String to, {
      String? itemId,
      String? orderId,
    }) => messages.send(
      id: id,
      senderId: from,
      to: to,
      body: 'Salem',
      itemId: itemId,
      orderId: orderId,
    );

    (String, String) pair(Result<DirectMessage> r) {
      final id = (r as Ok<DirectMessage>).value.conversationId;
      final c = db.conversations[id]!;
      return (c.buyerId, c.sellerId);
    }

    test('about the item, then the answer without it', () async {
      // Nothing between them yet, and no item: nobody sells.
      expect(await send('m0', 'b1', 'b2'), failsWith(RuleCode.notFound));
      expect(pair(await send('m1', 'b1', 'b2', itemId: 'livre')), ('b1', 'b2'));
      expect(pair(await send('m2', 'b2', 'b1')), ('b1', 'b2'));
      // The other way round, about the other's item.
      now = now.add(const Duration(minutes: 1));
      expect(pair(await send('m3', 'b2', 'b1', itemId: 'b1-1')), ('b2', 'b1'));
      expect(pair(await send('m4', 'b1', 'b2')), ('b2', 'b1'));
    });

    test('the one who sells cannot write first, except on an order', () async {
      expect(
        await send('m1', 'b2', 'b1', itemId: 'livre'),
        failsWith(RuleCode.notOwner),
      );
      final order = (await buy('livre') as Ok<OrderSummary>).value.order;
      expect(pair(await send('m2', 'b2', 'b1', orderId: order.id)), (
        'b1',
        'b2',
      ));
    });

    test('a seller with a shop buys from a buyer', () async {
      expect(pair(await send('m1', 's2', 'b2', itemId: 'livre')), ('s2', 'b2'));
      expect(pair(await send('m2', 'b2', 's2')), ('s2', 'b2'));
      // Without that, the shop sells, as before.
      expect(pair(await send('m3', 'b1', 's2')), ('b1', 's2'));
      expect(pair(await send('m4', 's3', 's2')), ('s3', 's2'));
    });
  });

  test('Accueil: only under its category, picked or searched', () async {
    await list(item('livre'));
    expect(await accueil(), isNot(contains('livre')));
    expect(await accueil(const ProductFeedFilter(category: 'ktob')), ['livre']);
    expect(await accueil(const ProductFeedFilter(sellerId: 'b2')), ['livre']);
    final browsing = FakeBrowsingRepository(db);

    await search(category: 'ktob.jeux');
    expect(await accueil(), isNot(contains('livre')));
    for (final searched in ['ktob.livres', 'ktob']) {
      await search(category: searched);
      expect((await accueil()).last, 'livre', reason: searched);
      // "Fassa5" takes it away again.
      await browsing.clear(userId: 'b1');
      expect(await accueil(), isNot(contains('livre')));
    }

    // Opening one is not a search, and an old search no longer counts.
    await browsing.record(
      userId: 'b1',
      kind: BrowseKind.product,
      itemId: 'livre',
    );
    expect(await accueil(), isNot(contains('livre')));
    await search(category: 'ktob');
    now = now.add(const Duration(days: 91));
    expect(await accueil(), isNot(contains('livre')));
  });

  test('Lik inti: only with history of its group, 3 per person, 5 in all, '
      'after the sellers', () async {
    for (final (owner, n) in [('b2', 4), ('b3', 4)]) {
      for (var i = 0; i < n; i++) {
        put('$owner-$i', owner, minutesAgo: i);
      }
    }
    put('own', 'b1');
    points('b3', 10);
    expect((await likInti()).where((i) => i.startsWith('b')), isEmpty);

    await search(category: 'ktob.jeux');
    final row = await likInti();
    final first = row.indexWhere((i) => i.startsWith('b'));
    expect(row.sublist(first), ['b3-0', 'b3-1', 'b3-2', 'b2-0', 'b2-1']);
    expect(row.take(first), everyElement(startsWith('s')));
    expect(row, isNot(contains('own')));

    // Opened just now, or bought: left out.
    await FakeBrowsingRepository(db)
        .record(userId: 'b1', kind: BrowseKind.product, itemId: 'b3-0');
    await buy('b3-1');
    final later = await likInti();
    expect(later, isNot(contains('b3-0')));
    expect(later, isNot(contains('b3-1')));
    expect(later, contains('b3-2'));
  });

  test('ordered by the buyer score: delivered, none, then failed', () async {
    put('new', 'b2');
    put('failed', 'b3', minutesAgo: -5);
    put('good', 'b4', minutesAgo: 60);
    void order(String buyer, OrderStatus status) {
      final o = newFakeOrder(db, liveId: null, sellerId: 's1', buyerId: buyer);
      db.orders[o.id] = o.copyWith(status: status);
    }

    order('b4', OrderStatus.completed);
    order('b3', OrderStatus.refused);
    // Loyalty points no longer count.
    db.loyaltyPoints.add(
      LoyaltyEntry(
        userId: 'b3',
        orderId: 'x',
        sellerId: 's1',
        kind: LoyaltyEntryKind.earned,
        points: 900,
        createdAt: now,
      ),
    );
    const expected = ['good', 'new', 'failed'];
    expect(await lawwej(const LiveFilter(query: 'zzchay')), expected);
    await search(category: 'ktob');
    final feed = await accueil(const ProductFeedFilter(category: 'ktob'));
    expect(feed, expected);
    expect((await likInti()).where(expected.contains), expected);
  });

  group('many sellers and buyers', () {
    setUp(() {
      for (var i = 0; i < 25; i++) {
        put('s-${'$i'.padLeft(2, '0')}', 's2', minutesAgo: 1000 + i);
        final owner = 'b${2 + i % 4}';
        put('b-$owner-${'$i'.padLeft(2, '0')}', owner, minutesAgo: i);
      }
      points('b4', 500);
      points('b2', 100);
      points('b3', 60);
      points('b3', 40);
      points('b3', 7);
      points('b3', -7);
    });

    void expectOrder(List<String> ids) {
      expect(ids.toSet(), hasLength(ids.length), reason: 'no repeat');
      expect(ids, hasLength(50));
      expect(ids.take(25), everyElement(startsWith('s-')));
      final owners = [for (final id in ids.skip(25)) id.substring(2, 4)];
      // A score of 500, then 100 each mixed by date, then none.
      expect(owners.take(6), everyElement('b4'));
      expect(owners.skip(6).take(13).toSet(), {'b2', 'b3'});
      expect(ids.skip(25 + 6).take(3), ['b-b2-00', 'b-b3-01', 'b-b2-04']);
      expect(owners.skip(19), everyElement('b5'));
    }

    test('sellers first on every page, then points, then newest', () async {
      expectOrder(await accueil(const ProductFeedFilter(category: 'ktob')));
      for (final filter in const [
        LiveFilter(category: 'ktob'),
        LiveFilter(query: 'zzchay'),
        LiveFilter(query: 'zzchay', sort: LiveSort.newest),
        LiveFilter(category: 'ktob', format: SellingMethod.fixedPrice),
      ]) {
        expectOrder(await lawwej(filter));
      }
    });

    test('nothing sent to the app holds the points', () async {
      final page = (await FakeProductFeedRepository(db).load(
        const ProductFeedFilter(sellerId: 'b4'),
      ) as Ok<ProductFeedPage>).value;
      expect('${page.products} ${page.next}', isNot(contains('500')));
    });

    ProviderContainer container() {
      final c = ProviderContainer(
        overrides: [
          appEnvProvider.overrideWithValue(const AppEnv(mode: AppMode.mock)),
          fakeBackendProvider.overrideWithValue(db),
          buyerGovernorateProvider.overrideWithValue(null),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    void expectClean(List<(String, bool)> shown) {
      expect({for (final (id, _) in shown) id}, hasLength(shown.length));
      final firstBuyer = shown.indexWhere((p) => p.$2);
      expect(shown.skip(firstBuyer).every((p) => p.$2), isTrue);
      expect(shown.length, greaterThan(40));
    }

    test('Accueil: points changed between pages repeat nothing', () async {
      final c = container()..listen(marketViewModelProvider, (_, _) {});
      final vm = c.read(marketViewModelProvider.notifier);
      await pumpEventQueue();
      vm.setCategory('ktob');
      await pumpEventQueue();
      await vm.loadMore();
      expect(c.read(marketViewModelProvider).products, hasLength(40));
      // The last one shown is b2's or b3's: they fall back to the start.
      points('b2', 1000);
      points('b3', 1000);
      while (c.read(marketViewModelProvider).next != null) {
        await vm.loadMore();
      }
      expectClean([
        for (final p in c.read(marketViewModelProvider).products)
          (p.id, p.fromBuyer),
      ]);

      // An old list is loaded again as far as it went.
      now = now.add(const Duration(minutes: 2));
      final before = c.read(marketViewModelProvider).products.length;
      await vm.refreshIfStale();
      final again = c.read(marketViewModelProvider).products;
      expect(again.length, greaterThanOrEqualTo(before));
      expect(again.firstWhere((p) => p.fromBuyer).sellerId, 'b2');
    });

    test('Lawwej: points changed between pages repeat nothing', () async {
      final c = container()..listen(discoveryViewModelProvider, (_, _) {});
      final vm = c.read(discoveryViewModelProvider.notifier);
      await pumpEventQueue();
      vm.setCategory('ktob');
      await pumpEventQueue();
      await vm.loadMoreProducts();
      expect(c.read(discoveryViewModelProvider).products, hasLength(40));
      points('b5', 5000);
      while (c.read(discoveryViewModelProvider).productsNextPage != null) {
        await vm.loadMoreProducts();
      }
      expectClean([
        for (final i in c.read(discoveryViewModelProvider).products)
          (i.id, i.id.startsWith('b-')),
      ]);
    });
  });

  test('a buyer has no live and no studio', () async {
    await list(item('livre'));
    expect(
      await FakeLiveRepository(db)
          .createLive(sellerId: 'b2', title: 'Live', category: 'ktob'),
      failsWith(RuleCode.notOwner),
    );
    final buyer = db.users['b2'];
    for (final path in [
      AppRoutes.studio,
      AppRoutes.inventory,
      AppRoutes.newItem,
      AppRoutes.goLive,
      AppRoutes.sellerOrders,
      AppRoutes.sellerLiveFor('l1'),
    ]) {
      expect(authRedirect(buyer, path), AppRoutes.discovery, reason: path);
    }
    for (final path in [
      AppRoutes.boutique,
      AppRoutes.boutiqueNewItem,
      AppRoutes.boutiqueOrders,
      AppRoutes.boutiqueItemFor('livre'),
    ]) {
      expect(authRedirect(buyer, path), isNull, reason: path);
    }
  });

  test('a frozen buyer: no new item, nothing listed, nothing sold', () async {
    await list(item('livre'));
    await search(category: 'ktob');
    expect(await likInti(), contains('livre'));
    freeze('b2');
    expect(await items.saveItem(item('x')), failsWith(RuleCode.accountFrozen));
    expect(await lawwej(const LiveFilter(query: 'zzchay')), isEmpty);
    expect(await accueil(), isNot(contains('livre')));
    expect(await accueil(const ProductFeedFilter(category: 'ktob')), isEmpty);
    expect(await accueil(const ProductFeedFilter(sellerId: 'b2')), isEmpty);
    expect(await likInti(), isNot(contains('livre')));
    expect(await buy('livre'), failsWith(RuleCode.notForSale));
    expect(
      await FakeOfferRepository(db).makeDirect(
        offerId: 'of1',
        buyerId: 'b1',
        itemId: 'livre',
        amountMillimes: 15000,
        expectedPriceMillimes: 20000,
      ),
      failsWith(RuleCode.notForSale),
    );
  });

  test('approved as a seller: same items, first tier, no limit', () async {
    for (var i = 1; i <= 5; i++) {
      await list(item('i$i'));
    }
    put('rich', 'b3');
    points('b3', 900);
    db.sellerApplications['a1'] = SellerApplication(
      id: 'a1',
      userId: 'b2',
      shopName: 'Ktob Mariem',
      phone: '+21698123456',
      governorate: Governorate.gabes,
      idFrontPath: 'f',
      idBackPath: 'b',
      createdAt: now,
    );
    expect(
      FakeSellerApplicationRepository(db).review('a1', approve: true),
      isA<Ok<SellerApplication>>(),
    );
    await list(item('i6'));
    final ids = await lawwej(const LiveFilter(query: 'zzchay'));
    expect(ids, hasLength(7));
    expect(ids.last, 'rich');
    // The shop now says where they are.
    expect(
      await lawwej(
        const LiveFilter(query: 'zzchay', governorate: Governorate.gabes),
      ),
      hasLength(6),
    );
    final seller = db.users['b2'];
    expect(authRedirect(seller, AppRoutes.boutique), AppRoutes.inventory);
    expect(
      authRedirect(seller, AppRoutes.boutiqueOrders),
      AppRoutes.sellerOrders,
    );
  });
}
