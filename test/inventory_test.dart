import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/catalog/categories.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';
import 'package:souk_live/features/seller_items/data/fake_item_repository.dart';
import 'package:souk_live/features/seller_items/domain/inventory.dart';
import 'package:souk_live/features/seller_items/domain/pin_rule.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

import 'profile_test.dart' show failsWith;

SellerItem draft(String id, {String sellerId = 's1', int price = 10000}) =>
    SellerItem(
      id: id,
      sellerId: sellerId,
      code: 999,
      title: 'Jacket jeans',
      category: Categories.clothes,
      priceMillimes: price,
      stock: 2,
    );

void main() {
  late FakeBackend db;
  late FakeItemRepository repo;
  setUp(() {
    db = FakeBackend(latency: Duration.zero);
    repo = FakeItemRepository(db);
  });
  tearDown(() => db.dispose());

  int codeOf(Result<SellerItem> r) => (r as Ok<SellerItem>).value.code;

  test('codes are assigned per seller, unique, and never change', () async {
    final s1Max = db.items.values
        .where((i) => i.sellerId == 's1')
        .map((i) => i.code)
        .reduce((a, b) => a > b ? a : b);
    final a = codeOf(await repo.saveItem(draft('n1')));
    final b = codeOf(await repo.saveItem(draft('n2')));
    final c = codeOf(await repo.duplicateItem(sellerId: 's1', itemId: 'n1'));
    expect([a, b, c], [s1Max + 1, s1Max + 2, s1Max + 3]);
    // Another seller counts on their own.
    final s2Max = db.items.values
        .where((i) => i.sellerId == 's2')
        .map((i) => i.code)
        .reduce((a, b) => a > b ? a : b);
    expect(codeOf(await repo.saveItem(draft('m1', sellerId: 's2'))), s2Max + 1);
    // Editing keeps the code whatever the caller sends.
    final edited = await repo.saveItem(
      db.items['n1']!.copyWith(code: 1, title: 'Jacket'),
    );
    expect(codeOf(edited), a);
    final codes = db.items.values
        .where((i) => i.sellerId == 's1')
        .map((i) => i.code)
        .toList();
    expect(codes.toSet(), hasLength(codes.length));
  });

  test('a duplicate is a draft that cannot be pinned', () async {
    final r = await repo.duplicateItem(sellerId: 's1', itemId: 's1-1');
    final copy = (r as Ok<SellerItem>).value;
    expect(copy.status, ItemStatus.draft);
    expect(copy.title, db.items['s1-1']!.title);
    expect(pinBlockers(copy), contains(PinBlocker.notActive));
  });

  test(
    'delete is refused once a buyer pressed Buy, allowed otherwise',
    () async {
      // s2-1 is pinned in live l1; a buyer reserves it.
      await FakePurchaseRepository(
        db,
      ).buyNow(purchaseId: 'p1', liveId: 'l1', itemId: 's2-1', buyerId: 'b2');
      expect(
        await repo.deleteItem(sellerId: 's2', itemId: 's2-1'),
        failsWith(RuleCode.itemHasSales),
      );
      expect(
        await repo.deleteItem(sellerId: 's2', itemId: 's2-2'),
        isA<Ok<void>>(),
      );
      expect(db.items.containsKey('s2-2'), isFalse);
      expect(
        await repo.deleteItem(sellerId: 's1', itemId: 's2-3'),
        failsWith(RuleCode.notOwner),
      );
    },
  );

  test('drafts need only a title; active products need a price', () async {
    expect(
      await repo.saveItem(
        draft('d1', price: 0).copyWith(status: ItemStatus.draft),
      ),
      isA<Ok<SellerItem>>(),
    );
    expect(
      await repo.saveItem(draft('d2', price: 0)),
      failsWith(RuleCode.invalidItem),
    );
    expect(
      await repo.saveItem(draft('d3').copyWith(title: ' ')),
      failsWith(RuleCode.invalidItem),
    );
    expect(
      await repo.saveItem(draft('b', sellerId: 'nobody')),
      failsWith(RuleCode.notOwner),
    );
    // A buyer may list (ADR 0022), but must say where the item is.
    expect(
      await repo.saveItem(draft('b', sellerId: 'b1')),
      failsWith(RuleCode.invalidItem),
    );
  });

  group('search and filters', () {
    final items = [
      draft('a').copyWith(code: 1, title: 'Robe a7mar', stock: 0),
      draft('b')
          .copyWith(code: 12, title: 'Sbadri', category: Categories.shoes),
      draft('c').copyWith(
        code: 3,
        title: 'Montre',
        stock: 1,
        sellingMethod: SellingMethod.auction,
      ),
      draft('d').copyWith(code: 4, title: 'Sac', status: ItemStatus.inactive),
    ];
    List<String> ids(InventoryQuery q) =>
        filterInventory(items, q).map((i) => i.id).toList();

    test('by code and by name, Arabizi spelling included', () {
      expect(ids(const InventoryQuery(text: '#012')), ['b']);
      expect(ids(const InventoryQuery(text: '12')), ['b']);
      expect(ids(const InventoryQuery(text: 'ahmar')), ['a']);
    });

    test('by stock, method, category and status, sorted by code', () {
      expect(ids(const InventoryQuery(stock: StockFilter.soldOut)), ['a']);
      expect(ids(const InventoryQuery(stock: StockFilter.lowStock)), ['c']);
      expect(ids(const InventoryQuery(stock: StockFilter.inStock)), [
        'c',
        'd',
        'b',
      ]);
      expect(ids(const InventoryQuery(method: SellingMethod.auction)), ['c']);
      expect(ids(const InventoryQuery(category: Categories.shoes)), ['b']);
      expect(ids(const InventoryQuery(status: ItemStatus.inactive)), ['d']);
    });
  });
}
