import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/catalog/categories.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/discovery/data/fake_live_repository.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/live/domain/live_shop.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

import 'profile_test.dart' show failsWith;

SellerItem _item(
  String id,
  int code, {
  String title = 'Robe',
  int stock = 1,
  int price = 10000,
  SellingMethod method = SellingMethod.fixedPrice,
  ItemStatus status = ItemStatus.active,
}) => SellerItem(
  id: id,
  sellerId: 's1',
  code: code,
  title: title,
  category: Categories.clothes,
  priceMillimes: price,
  stock: stock,
  sellingMethod: method,
  status: status,
);

void main() {
  final items = [
    _item('a', 1, title: 'Robe a7mar'),
    _item('b', 2, title: 'Jacket', method: SellingMethod.auction),
    _item('c', 3, title: 'Kabbout', stock: 0),
    _item('d', 4, title: 'Draft', status: ItemStatus.draft),
    _item('e', 5, title: 'Off', status: ItemStatus.inactive),
    _item('f', 6, title: 'No price', price: 0),
  ];
  const live = LiveSession(
    id: 'x',
    sellerId: 's1',
    title: 'L',
    category: Categories.clothes,
    status: LiveStatus.live,
    productIds: ['c', 'a', 'd', 'b'],
  );

  test('live shop keeps presentation order and hides drafts', () {
    expect(liveShopProducts(live, items).map((i) => i.id), ['c', 'a', 'b']);
    expect(
      liveShopProducts(live.copyWith(productIds: []), items).map((i) => i.id),
      ['a', 'b', 'c', 'f'],
    );
  });

  test('tabs split buy now, auction and sold; search by name or code', () {
    final products = liveShopProducts(live, items);
    List<String> ids(LiveShopTab tab, [String q = '']) =>
        liveShopTab(products, tab, search: q).map((i) => i.id).toList();
    expect(ids(LiveShopTab.buyNow), ['a']);
    expect(ids(LiveShopTab.auction), ['b']);
    expect(ids(LiveShopTab.sold), ['c']);
    expect(ids(LiveShopTab.buyNow, 'ahmar'), ['a']);
    expect(ids(LiveShopTab.auction, '#2'), ['b']);
    expect(ids(LiveShopTab.buyNow, '#2'), isEmpty);
  });

  test('next product wraps round and skips what cannot be pinned', () {
    final products = [items[0], items[2], items[5], items[1]];
    expect(nextToPin(products, 'a')?.id, 'b');
    expect(nextToPin(products, 'b')?.id, 'a');
    expect(nextToPin(products, null)?.id, 'a');
    expect(nextToPin([items[0]], 'a'), isNull);
    expect(nextToPin([], null), isNull);
  });

  group('during the live', () {
    late FakeBackend db;
    late FakeLiveRepository repo;
    setUp(() {
      db = FakeBackend(latency: Duration.zero);
      repo = FakeLiveRepository(db);
    });
    tearDown(() => db.dispose());

    test('the seller imports products at the end of the order', () async {
      db.addLive(db.lives['l1']!.copyWith(productIds: ['s2-2', 's2-1']));
      final r = await repo.addProductsToLive(
        callerId: 's2',
        liveId: 'l1',
        itemIds: ['s2-4', 's2-1'],
      );
      expect((r as Ok<LiveSession>).value.productIds, ['s2-2', 's2-1', 's2-4']);
      expect(
        await repo.addProductsToLive(
          callerId: 's1',
          liveId: 'l1',
          itemIds: ['s1-1'],
        ),
        failsWith(RuleCode.notOwner),
      );
      db.items['s2-3'] = db.items['s2-3']!.copyWith(status: ItemStatus.draft);
      expect(
        await repo.addProductsToLive(
          callerId: 's2',
          liveId: 'l1',
          itemIds: ['s2-3'],
        ),
        failsWith(RuleCode.invalidLive),
      );
      await repo.endLive('l1');
      expect(
        await repo.addProductsToLive(
          callerId: 's2',
          liveId: 'l1',
          itemIds: ['s2-4'],
        ),
        failsWith(RuleCode.liveNotEditable),
      );
    });

    test('a live showing every product keeps them when one is added', () async {
      final r = await repo.addProductsToLive(
        callerId: 's2',
        liveId: 'l1',
        itemIds: ['s2-4'],
      );
      final ids = (r as Ok<LiveSession>).value.productIds;
      expect(ids.toSet(), {'s2-1', 's2-2', 's2-3', 's2-4'});
    });

    test('unpin clears the product on show', () async {
      expect(db.pinned['l1'], 's2-1');
      await repo.unpinItem(liveId: 'l1');
      expect(db.pinned['l1'], isNull);
    });
  });
}
