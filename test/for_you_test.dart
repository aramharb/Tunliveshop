import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/discovery/data/fake_browsing_repository.dart';
import 'package:souk_live/features/discovery/data/fake_ranking.dart';
import 'package:souk_live/features/discovery/domain/browsing.dart';
import 'package:souk_live/features/discovery/domain/product_feed.dart';
import 'package:souk_live/features/discovery/domain/ranking.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/features/social/domain/social.dart';

/// P4-21: each buyer's own searches and views, and "Lik inti" picked from
/// them. Same rules as `record_browse` and `for_you_products` in SQL.
void main() {
  var now = DateTime(2026, 12, 29, 20);
  late FakeBackend db;
  late FakeBrowsingRepository repo;

  setUp(() {
    now = DateTime(2026, 12, 29, 20);
    db = FakeBackend(clock: () => now, latency: Duration.zero);
    repo = FakeBrowsingRepository(db);
  });
  tearDown(() => db.dispose());

  List<BrowseEvent> history(String userId) => [
    for (final e in db.browsing)
      if (e.userId == userId) e,
  ];

  Future<List<String>> forYou(String userId) async => [
    for (final p
        in (await repo.forYou(userId: userId) as Ok<List<FeedProduct>>).value)
      p.id,
  ];

  test('a new buyer gets the newest products, at most 3 per seller', () async {
    final ids = await forYou('b1');
    expect(ids.take(3), ['s5-1', 's5-2', 's5-3']);
    expect(ids, isNot(contains('s5-4')));
    final perSeller = <String, int>{};
    for (final id in ids) {
      final seller = db.items[id]!.sellerId;
      perSeller[seller] = (perSeller[seller] ?? 0) + 1;
    }
    expect(perSeller.values.every((n) => n <= forYouPerSeller), isTrue);
  });

  test('a product step keeps the product details', () async {
    await repo.record(userId: 'b1', kind: BrowseKind.product, itemId: 's2-1');
    final e = history('b1').single;
    expect(e.sellerId, 's2');
    expect(e.category, 'sbabet.sbadri');
    expect(e.tags, ['sportif', 'marque', 'fripe']);
    expect(e.size, '42');
    expect(e.priceMillimes, 120000);
  });

  test('own, unknown and empty steps are not kept', () async {
    await repo.record(userId: 's1', kind: BrowseKind.product, itemId: 's1-1');
    await repo.record(userId: 's2', kind: BrowseKind.live, liveId: 'l1');
    await repo.record(userId: 's3', kind: BrowseKind.shop, sellerId: 's3');
    await repo.record(userId: 'b1', kind: BrowseKind.product, itemId: 'nope');
    await repo.record(userId: 'b1', kind: BrowseKind.shop, sellerId: 'b1');
    await repo.record(userId: 'b1', kind: BrowseKind.search, query: '   ');
    expect(db.browsing, isEmpty);
  });

  test('a search is cleaned and a made-up category is dropped', () async {
    await repo.record(
      userId: 'b1',
      kind: BrowseKind.search,
      query: '  SBADRI   Nike ',
      category: 'DROP TABLE',
    );
    final e = history('b1').single;
    expect(e.query, 'sbadri nike');
    expect(e.category, isNull);
    await repo.record(
      userId: 'b1',
      kind: BrowseKind.search,
      category: 'sbabet.sbadri',
      tags: [for (var i = 0; i < 15; i++) 't$i'],
    );
    expect(history('b1').last.category, 'sbabet.sbadri');
    expect(history('b1').last.tags, hasLength(10));
  });

  test('the same step within 30 seconds is kept once', () async {
    Future<void> open() =>
        repo.record(userId: 'b1', kind: BrowseKind.product, itemId: 's1-1');
    await open();
    now = now.add(const Duration(seconds: 20));
    await open();
    expect(history('b1'), hasLength(1));
    now = now.add(const Duration(seconds: 31));
    await open();
    expect(history('b1'), hasLength(2));
  });

  test('at most 300 steps, none older than 90 days', () async {
    final start = now.subtract(const Duration(days: 100));
    db.browsing.add(
      BrowseEvent(
        userId: 'b1',
        kind: BrowseKind.shop,
        at: start,
        sellerId: 's1',
      ),
    );
    for (var i = 0; i < 305; i++) {
      now = DateTime(2026, 12, 29, 20).add(Duration(minutes: i));
      await repo.record(
        userId: 'b1',
        kind: BrowseKind.search,
        query: 'word $i',
      );
    }
    final kept = history('b1');
    expect(kept, hasLength(browseKeep));
    expect(kept.any((e) => e.at == start), isFalse);
    // The five oldest searches went first.
    final first = DateTime(2026, 12, 29, 20);
    expect(kept.first.at, first.add(const Duration(minutes: 5)));
    expect(kept.last.at, first.add(const Duration(minutes: 304)));
  });

  test('what the buyer opens and searches comes first', () async {
    await repo.record(userId: 'b1', kind: BrowseKind.product, itemId: 's2-1');
    await repo.record(userId: 'b1', kind: BrowseKind.search, query: 'sbabet');
    final ids = await forYou('b1');
    // Same shoe seller and group first; the shoe opened today is not shown.
    expect(ids.first, startsWith('s2-'));
    expect(ids, isNot(contains('s2-1')));
    expect(ids.where((id) => id.startsWith('s2-')), hasLength(3));
    // The next day it can show again.
    now = now.add(const Duration(days: 2));
    expect(await forYou('b1'), contains('s2-1'));
  });

  test('a bought product never shows; a followed seller moves up', () async {
    db.purchases['p1'] = Purchase(
      id: 'p1',
      liveId: 'l1',
      itemId: 's4-1',
      sellerId: 's4',
      buyerId: 'b1',
      priceMillimes: 75000,
      position: 1,
      status: PurchaseStatus.reserved,
      createdAt: now.subtract(const Duration(days: 3)),
    );
    final ids = await forYou('b1');
    expect(ids, isNot(contains('s4-1')));
    expect(ids.first, startsWith('s4-'));

    db.purchases.clear();
    final before = (await forYou('b1')).indexOf('s1-1');
    db.follows['b1'] = {'s1'};
    expect((await forYou('b1')).indexOf('s1-1'), lessThan(before));
  });

  test('a bookmarked live counts as an interest', () {
    db.bookmarks.add(Bookmark(userId: 'b1', createdAt: now, liveId: 'l3'));
    final profile = fakeInterestProfile(db, 'b1');
    expect(profile.topCategories(), contains('electronique'));
  });

  test('older steps weigh less', () {
    final profile = interestProfile(
      now: now,
      signals: [
        (
          kind: SignalKind.product,
          at: now.subtract(const Duration(days: 28)),
          category: 'dar.tapis',
          tags: const <String>[],
          size: null,
          sellerId: 's5',
          priceMillimes: 150000,
          query: null,
        ),
        (
          kind: SignalKind.product,
          at: now,
          category: 'hwayej.robe',
          tags: const <String>[],
          size: 'M',
          sellerId: 's1',
          priceMillimes: 45000,
          query: null,
        ),
      ],
    );
    expect(profile.topCategories().first, 'hwayej.robe');
    expect(
      profile.categories['dar.tapis']! / profile.categories['hwayej.robe']!,
      closeTo(0.25, 0.01),
    );
  });

  test('the Live order uses the history too', () async {
    // l2 (make-up) is first for a new buyer only by viewers or newness;
    // opening the shoe live makes shoes an interest.
    await repo.record(userId: 'b1', kind: BrowseKind.product, itemId: 's2-3');
    final picks = fakeRecommendations(db, 'b1');
    final l1 = picks.firstWhere((r) => r.liveId == 'l1');
    expect(l1.reason, RecommendReason.interest);
  });

  test('clearing removes only that buyer\'s history', () async {
    await repo.record(userId: 'b1', kind: BrowseKind.product, itemId: 's2-1');
    await repo.record(userId: 'b2', kind: BrowseKind.product, itemId: 's2-1');
    await repo.clear(userId: 'b1');
    expect(history('b1'), isEmpty);
    expect(history('b2'), hasLength(1));
  });
}
