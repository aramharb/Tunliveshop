import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/page.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/label_index.dart';
import 'package:souk_live/features/discovery/data/fake_live_repository.dart';
import 'package:souk_live/features/discovery/data/fake_ranking.dart';
import 'package:souk_live/features/discovery/domain/live_filter.dart';
import 'package:souk_live/features/discovery/domain/ranking.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/features/seller_items/data/fake_item_repository.dart';
import 'package:souk_live/features/seller_items/domain/inventory.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/social/domain/social.dart';

/// Scope 18.6: products and lives found by name, description, category and
/// tag, with the same rules as categories_tags_search_test.sql.
void main() {
  late FakeBackend db;
  late FakeLiveRepository repo;
  final now = DateTime(2026, 12, 28, 20);
  final labels = LabelIndex();

  setUp(() {
    db = FakeBackend(latency: Duration.zero, clock: () => now);
    repo = FakeLiveRepository(db);
  });
  tearDown(() => db.dispose());

  void add(
    String id, {
    String seller = 's2',
    String title = 'Article',
    String? description,
    String category = 'hwayej',
    List<String> tags = const [],
    int stock = 1,
    ItemStatus status = ItemStatus.active,
    bool liveOnly = false,
  }) => db.items[id] = SellerItem(
    id: id,
    sellerId: seller,
    code: db.items.length + 1,
    title: title,
    description: description,
    category: category,
    tags: tags,
    priceMillimes: 1000,
    stock: stock,
    status: status,
    liveOnly: liveOnly,
  );

  Future<PageResult<SellerItem>> page(LiveFilter f) async {
    final r = await repo.searchProducts(f, labels: labels.resolve(f.query));
    return (r as Ok<PageResult<SellerItem>>).value;
  }

  Future<List<String>> products(LiveFilter f) async => [
    for (final i in (await page(f)).items) i.id,
  ];

  Future<List<String>> lives(LiveFilter f) async {
    final r = await repo.search(f, labels: labels.resolve(f.query));
    return [
      for (final l in (r as Ok<PageResult<LiveSession>>).value.items) l.id,
    ];
  }

  test('a word only in the description or only in a tag finds it', () async {
    add('d', description: 'zzfamma jib');
    add('t', tags: ['zztag']);
    expect(await products(const LiveFilter(query: 'zzfamma')), ['d']);
    expect(await products(const LiveFilter(query: 'ZZtag')), ['t']);
    // Their seller's live is found too.
    expect(await lives(const LiveFilter(query: 'zzfamma')), ['l1']);
    expect(await lives(const LiveFilter(query: 'zztag')), ['l1']);
  });

  test('trousers, pantalon and mrawel find the mrawel category', () async {
    add('m', category: 'hwayej.mrawel');
    for (final q in ['trousers', 'pantalon', 'mrawel', 'سراويل']) {
      expect(await products(LiveFilter(query: q)), ['m'], reason: q);
      expect(await lives(LiveFilter(query: q)), ['l1'], reason: q);
    }
  });

  test('every word must match the same product', () async {
    add('a', title: 'Zzrobe a7mar');
    add('b', title: 'Zzrobe asfar', category: 'hwayej.mrawel');
    expect(await products(const LiveFilter(query: 'ahmar zzrobe')), ['a']);
    expect(await products(const LiveFilter(query: 'trousers zzrobe')), ['b']);
    expect(await lives(const LiveFilter(query: 'zzrobe a7mar')), ['l1']);
    expect(await lives(const LiveFilter(query: 'trousers a7mar')), isEmpty);
  });

  test('category filter: group, leaf, and products saved before', () async {
    add('old', category: 'artisanat');
    add('leaf', category: 'artisanat.bois');
    add('other', category: 'artisanat.fokhar');
    expect(await products(const LiveFilter(category: 'artisanat')), [
      'other', 'leaf', 'old', //
    ]);
    expect(await products(const LiveFilter(category: 'artisanat.bois')), [
      'leaf',
    ]);
    // The live of s2 shows them, until it has its own list.
    expect(await lives(const LiveFilter(category: 'artisanat.bois')), ['l1']);
    db.addLive(db.lives['l1']!.copyWith(productIds: ['other']));
    expect(await lives(const LiveFilter(category: 'artisanat.bois')), isEmpty);
    expect(await lives(const LiveFilter(category: 'artisanat')), ['l1']);
  });

  test('tag filter on products and lives', () async {
    add('c', tags: ['lin', 'khrif']);
    add('s', tags: ['velours']);
    expect(await products(const LiveFilter(tags: ['lin', 'velours'])), [
      's', 'c', //
    ]);
    expect(await products(const LiveFilter(tags: ['lin', 'khrif'])), ['c']);
    expect(await lives(const LiveFilter(tags: ['lin', 'khrif'])), ['l1']);
    // Not one tag on one product and the other on another.
    expect(await lives(const LiveFilter(tags: ['velours', 'khrif'])), isEmpty);
    db.addLive(db.lives['l2']!.copyWith(tags: ['velours', 'khrif']));
    expect(await lives(const LiveFilter(tags: ['velours', 'khrif'])), ['l2']);
  });

  test('a live is found by its own typed tag', () async {
    db.addLive(db.lives['l2']!.copyWith(tags: ['3ers sfax']));
    expect(await lives(const LiveFilter(query: '3ers sfax')), ['l2']);
  });

  test('drafts, hidden, sold-out and live-only never show', () async {
    add('draft', title: 'Zzx', status: ItemStatus.draft);
    add('off', title: 'Zzx', status: ItemStatus.inactive);
    add('gone', title: 'Zzx', stock: 0);
    add('live', title: 'Zzx', liveOnly: true);
    expect(await products(const LiveFilter(query: 'zzx')), isEmpty);
    // A live-only product still leads to the live; a draft does not.
    expect(await lives(const LiveFilter(query: 'zzx')), ['l1']);
    db.items
      ..remove('live')
      ..remove('gone');
    expect(await lives(const LiveFilter(query: 'zzx')), isEmpty);
  });

  test('price, governorate and pages of 20', () async {
    for (var i = 0; i < 25; i++) {
      add('p$i', title: 'Zzpage');
    }
    final first = await page(const LiveFilter(query: 'zzpage'));
    expect(first.items, hasLength(20));
    expect(first.items.first.id, 'p24');
    expect(first.nextPage, 2);
    final second = await page(const LiveFilter(query: 'zzpage', page: 2));
    expect(second.items, hasLength(5));
    expect(second.nextPage, isNull);
    expect(
      await products(
        const LiveFilter(query: 'zzpage', governorate: Governorate.tunis),
      ),
      isEmpty,
    );
    expect(
      await products(const LiveFilter(query: 'zzpage', minPriceMillimes: 1001)),
      isEmpty,
    );
  });

  test('saved searches: tags kept, older ones still open', () {
    const f = LiveFilter(tags: ['coton', 'sif']);
    expect(LiveFilter.fromJson(f.toJson()).tags, ['coton', 'sif']);
    final old = const LiveFilter(category: 'hwayej').toJson()..remove('tags');
    expect(LiveFilter.fromJson(old), const LiveFilter(category: 'hwayej'));
    expect(activeSheetFilters(f), 2);
    expect(hasSearch(f), isTrue);
    expect(hasSearch(const LiveFilter()), isFalse);
    expect(
      defaultSearchName(f, category: (c) => c, tag: (t) => t.toUpperCase()),
      'COTON · SIF',
    );
    expect(
      defaultSearchName(LiveFilter(query: 'x' * 80), category: (c) => c),
      hasLength(60),
    );
  });

  test('saving and duplicating a product keep its tags', () async {
    final items = FakeItemRepository(db);
    final saved = await items.saveItem(
      db.items['s1-1']!.copyWith(tags: ['#Sif', 'sif', 'coton']),
    );
    expect((saved as Ok<SellerItem>).value.tags, ['sif', 'coton']);
    final copy = await items.duplicateItem(sellerId: 's1', itemId: 's1-1');
    expect((copy as Ok<SellerItem>).value.tags, ['sif', 'coton']);
  });

  test('the inventory filter on a group finds its leaves', () {
    add('m', category: 'hwayej.mrawel');
    add('old');
    expect(
      filterInventory([
        db.items['m']!,
        db.items['old']!,
        db.items['s2-1']!,
      ], const InventoryQuery(category: 'hwayej')).map((i) => i.id),
      ['m', 'old'],
    );
  });

  test('buying a dress recommends another clothes live', () {
    db.addLive(db.lives['l2']!.copyWith(category: 'hwayej'));
    db.purchases['p'] = Purchase(
      id: 'p',
      liveId: 'l1',
      itemId: 's1-1', // hwayej.robe
      buyerId: 'b1',
      sellerId: 's1',
      priceMillimes: 1000,
      position: 1,
      status: PurchaseStatus.reserved,
      createdAt: now,
    );
    expect(
      fakeRecommendations(db, 'b1').singleWhere((r) => r.liveId == 'l2').reason,
      RecommendReason.interest,
    );
  });
}
