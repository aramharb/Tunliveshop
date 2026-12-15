import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/discovery/data/fake_live_repository.dart';
import 'package:souk_live/features/discovery/domain/live_filter.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/features/reviews/domain/review.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/shop/data/fake_shop_repository.dart';
import 'package:souk_live/features/shop/data/shop_repository.dart';
import 'package:souk_live/features/shop/domain/shop.dart';
import 'package:souk_live/features/social/domain/social.dart';

/// P3-02: discovery filters and the seller lists on the home page.
void main() {
  late FakeBackend db;
  final now = DateTime(2026, 12, 17, 20);

  setUp(() => db = FakeBackend(latency: Duration.zero, clock: () => now));
  tearDown(() => db.dispose());

  Future<List<String>> search(LiveFilter f) async {
    final r = await FakeLiveRepository(db).search(f);
    return [for (final l in (r as Ok).value.items as List<LiveSession>) l.id];
  }

  Future<List<String>> sellers(HomeSellerKind kind) async {
    final r = await FakeShopRepository(db).homeSellers(kind);
    return (r as Ok<List<String>>).value;
  }

  test('governorate comes from the seller shop', () async {
    // l1 is Sabbat Sami (Sfax), l2 Beauty by Amira (Sousse).
    expect(await search(const LiveFilter(governorate: Governorate.sfax)), [
      'l1',
    ]);
    expect(await search(const LiveFilter(governorate: Governorate.tunis)), []);
  });

  test('minimum rating uses shown reviews only', () async {
    Review review(String id, int stars, {bool hidden = false}) => Review(
      id: id,
      orderId: 'o-$id',
      sellerId: 's3',
      buyerId: 'b1',
      stars: stars,
      createdAt: now,
      hidden: hidden,
    );
    db.reviews
      ..['r1'] = review('r1', 5)
      ..['r2'] = review('r2', 4)
      ..['r3'] = review('r3', 1, hidden: true);
    expect(await search(const LiveFilter(minRating: 4)), ['l2']);
    expect(await search(const LiveFilter(minRating: 4.5)), ['l2']);
    expect(await search(const LiveFilter(minRating: 5)), []);
  });

  test('format looks at the products the live shows', () async {
    expect(
      await search(const LiveFilter(format: SellingMethod.auction)),
      isEmpty,
    );
    db.items['s3-1'] = db.items['s3-1']!.copyWith(
      sellingMethod: SellingMethod.auction,
    );
    expect(await search(const LiveFilter(format: SellingMethod.auction)), [
      'l2',
    ]);
    // A live with its own list shows only those products.
    db.addLive(db.lives['l2']!.copyWith(productIds: ['s3-2']));
    expect(
      await search(const LiveFilter(format: SellingMethod.auction)),
      isEmpty,
    );
  });

  test('sheet filter count and saved search name', () {
    const f = LiveFilter(
      governorate: Governorate.sfax,
      minRating: 4,
      maxPriceMillimes: 50000,
    );
    expect(activeSheetFilters(const LiveFilter()), 0);
    expect(activeSheetFilters(f), 3);
    expect(defaultSearchName(f, category: (c) => c), 'Sfax');
  });

  test('popular sellers by followers', () async {
    db.follows
      ..['b1'] = {'s3', 's2'}
      ..['b2'] = {'s3'};
    final popular = await sellers(HomeSellerKind.popular);
    expect(popular.take(2), ['s3', 's2']);
  });

  test(
    'trending: Buy presses in the last 7 days, released ones left out',
    () async {
      Purchase press(String id, String seller, int daysAgo, PurchaseStatus s) =>
          Purchase(
            id: id,
            liveId: 'l1',
            itemId: 's2-2',
            buyerId: 'b1',
            sellerId: seller,
            priceMillimes: 1000,
            position: 1,
            status: s,
            createdAt: now.subtract(Duration(days: daysAgo)),
          );
      db.purchases
        ..['p1'] = press('p1', 's2', 1, PurchaseStatus.reserved)
        ..['p2'] = press('p2', 's3', 1, PurchaseStatus.backup)
        ..['p3'] = press('p3', 's3', 2, PurchaseStatus.reserved)
        ..['p4'] = press('p4', 's4', 1, PurchaseStatus.released)
        ..['p5'] = press('p5', 's5', 9, PurchaseStatus.reserved);
      expect(await sellers(HomeSellerKind.trending), ['s3', 's2']);
    },
  );

  test('new sellers: shops opened in the last 30 days, newest first', () async {
    // The seed opens Dar Zina (s5) 3 days ago.
    expect(await sellers(HomeSellerKind.newcomers), ['s5']);
    final saved = await FakeShopRepository(db).saveShop(
      callerId: 's1',
      shop: const Shop(sellerId: 's1', name: 'Boutique Lina'),
    );
    expect((saved as Ok<Shop>).value.createdAt, now);
    expect(await sellers(HomeSellerKind.newcomers), ['s1', 's5']);
    db.shops['s5'] = db.shops['s5']!.copyWith(
      createdAt: now.subtract(const Duration(days: newShopDays + 1)),
    );
    expect(await sellers(HomeSellerKind.newcomers), ['s1']);
  });
}
