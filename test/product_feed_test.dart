import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/catalog/categories.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/discovery/data/fake_product_feed_repository.dart';
import 'package:souk_live/features/discovery/domain/product_feed.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/seller_items/data/fake_item_repository.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

/// P4-14: the rules of the product feed, the same as `product_feed` in SQL.
void main() {
  final now = DateTime(2026, 12, 28, 12);
  late FakeBackend db;
  late FakeProductFeedRepository feed;

  setUp(() {
    db = FakeBackend(clock: () => now, latency: Duration.zero);
    feed = FakeProductFeedRepository(db);
  });
  tearDown(() => db.dispose());

  Future<ProductFeedPage> load(
    ProductFeedFilter filter, [
    ProductFeedCursor? after,
  ]) async =>
      (await feed.load(filter, after: after) as Ok<ProductFeedPage>).value;

  Future<List<String>> ids(ProductFeedFilter filter) async => [
    for (final p in (await load(filter)).products) p.id,
  ];

  test('only products on sale: active, in stock, not live-only', () async {
    const filter = ProductFeedFilter(category: Categories.home);
    expect(await ids(filter), ['s5-1', 's5-3', 's5-4']);
    final item = db.items['s5-1']!;
    for (final hidden in [
      item.copyWith(status: ItemStatus.draft),
      item.copyWith(status: ItemStatus.inactive),
      item.copyWith(stock: 0),
      item.copyWith(liveOnly: true),
    ]) {
      db.items['s5-1'] = hidden;
      expect(await ids(filter), isNot(contains('s5-1')), reason: '$hidden');
    }
    // A buyer's item comes under the sellers' in its category (ADR 0022).
    db.items['s5-1'] = item.copyWith(sellerId: 'b1');
    expect(await ids(filter), ['s5-3', 's5-4', 's5-1']);
    db.items['s5-1'] = item.copyWith(sellingMethod: SellingMethod.auction);
    expect(await ids(filter), contains('s5-1'));
  });

  test('a product just added comes first; category and governorate '
      'combine', () async {
    final added = await FakeItemRepository(db).saveItem(
      const SellerItem(
        id: 'new',
        sellerId: 's2',
        code: 0,
        title: 'Jdid',
        category: Categories.clothes,
        priceMillimes: 1000,
        stock: 1,
      ),
    );
    expect(added, isA<Ok<SellerItem>>());
    expect((await ids(const ProductFeedFilter())).first, 'new');
    expect(
      await ids(
        const ProductFeedFilter(
          category: Categories.clothes,
          governorate: Governorate.sfax,
        ),
      ),
      ['new'],
    );
    expect(
      await ids(const ProductFeedFilter(governorate: Governorate.tozeur)),
      isEmpty,
    );
  });

  test('one seller: only their products on sale, page by page', () async {
    final base = db.items['s2-1']!;
    for (var i = 10; i < 36; i++) {
      db.items['x$i'] = base.copyWith(id: 'x$i');
      db.itemCreatedAt['x$i'] = now;
    }
    db.items['x10'] = base.copyWith(id: 'x10', liveOnly: true);
    db.items['x11'] = base.copyWith(id: 'x11', status: ItemStatus.draft);
    const filter = ProductFeedFilter(sellerId: 's2');
    final first = await load(filter);
    final second = await load(filter, first.next);
    final all = [...first.products, ...second.products];
    expect(first.products, hasLength(20));
    expect(second.next, isNull);
    expect(all.map((p) => p.id).toSet(), hasLength(28));
    expect({for (final p in all) p.sellerId}, {'s2'});
    expect(await ids(const ProductFeedFilter(sellerId: 'b1')), isEmpty);
  });

  test('pages never repeat a product, even when one is added meanwhile or '
      'many have the same date', () async {
    final base = db.items['s2-1']!;
    for (var i = 0; i < 45; i++) {
      final id = 'x${'$i'.padLeft(2, '0')}';
      db.items[id] = base.copyWith(id: id, category: 'pages');
      db.itemCreatedAt[id] = now;
    }
    const filter = ProductFeedFilter(category: 'pages');
    final first = await load(filter);
    expect(first.products, hasLength(20));
    expect(first.products.first.id, 'x44');
    db.items['z'] = base.copyWith(id: 'z', category: 'pages');
    db.itemCreatedAt['z'] = now.add(const Duration(minutes: 1));
    final second = await load(filter, first.next);
    final third = await load(filter, second.next);
    expect(third.next, isNull);
    final all = [
      for (final page in [first, second, third])
        for (final p in page.products) p.id,
    ];
    expect(all, hasLength(45));
    expect(all.toSet(), hasLength(45));
  });

  test(
    'a category group finds its subcategories, a leaf only itself',
    () async {
      expect(
        await ids(const ProductFeedFilter(category: Categories.home)),
        contains('s5-1'),
      );
      expect(await ids(const ProductFeedFilter(category: 'dar.tapis')), [
        's5-1',
      ]);
    },
  );

  test('at most 5 photos, in the order of the seller; none is an empty '
      'list', () async {
    db.items['s5-1'] = db.items['s5-1']!.copyWith(
      photoUrls: ['a', 'b', 'c', 'd', 'e', 'f', 'g'],
    );
    final page = await load(const ProductFeedFilter(category: Categories.home));
    List<String> photos(String id) =>
        page.products.singleWhere((p) => p.id == id).photoUrls;
    expect(photos('s5-1'), ['a', 'b', 'c', 'd', 'e']);
    expect(photos('s5-3'), isEmpty);
  });

  test('the feed says which prices are only a start', () async {
    db.items['s5-1'] = db.items['s5-1']!.copyWith(
      sellingMethod: SellingMethod.auction,
    );
    final page = await load(const ProductFeedFilter(category: Categories.home));
    expect(
      [for (final p in page.products.take(2)) p.sellingMethod],
      [SellingMethod.auction, SellingMethod.fixedPrice],
    );
  });

  test('one label: new for 7 days, else nearby, new wins', () {
    FeedBadge? badge(Duration age, Governorate? shop, Governorate? buyer) =>
        feedBadge(
          FeedProduct(
            id: 'p',
            sellerId: 's',
            title: 't',
            priceMillimes: 1,
            createdAt: now.subtract(age),
            governorate: shop,
          ),
          now: now,
          buyerGovernorate: buyer,
        );
    const sfax = Governorate.sfax;
    expect(badge(const Duration(days: 6), sfax, sfax), FeedBadge.fresh);
    expect(badge(const Duration(days: 7), sfax, sfax), FeedBadge.nearby);
    expect(badge(const Duration(days: 7), sfax, Governorate.tunis), isNull);
    // Neither side said where they are: not "nearby".
    expect(badge(const Duration(days: 7), null, null), isNull);
  });
}
