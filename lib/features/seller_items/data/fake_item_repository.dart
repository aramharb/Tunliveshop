import 'package:uuid/uuid.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/auctions/domain/auction.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/features/score/data/fake_score_repository.dart';
import 'package:souk_live/features/seller_items/data/item_repository.dart';
import 'package:souk_live/features/seller_items/domain/inventory.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/trust/data/fake_trust_repository.dart';

class FakeItemRepository implements ItemRepository {
  FakeItemRepository(this._db, {this._uuid = const Uuid()});

  final FakeBackend _db;
  final Uuid _uuid;

  @override
  Stream<List<SellerItem>> watchSellerItems(String sellerId) => _db.watch(
    () => _db.items.values.where((i) => i.sellerId == sellerId).toList(),
  );

  @override
  Future<SellerItem?> getItem(String itemId) async => _db.items[itemId];

  int _nextCode(String sellerId) =>
      _db.items.values
          .where((i) => i.sellerId == sellerId)
          .fold(0, (max, i) => i.code > max ? i.code : max) +
      1;

  @override
  Future<Result<SellerItem>> saveItem(
    SellerItem item, {
    int? loadedStock,
  }) async {
    await _db.delay();
    final seller = _db.users[item.sellerId];
    if (seller == null) {
      return const Err(RuleFailure(RuleCode.notOwner));
    }
    if (fakeFrozenRefusal(_db, [item.sellerId]) case final code?) {
      return Err(RuleFailure(code));
    }
    // A closed seller keeps drafts but puts nothing on sale (scope 18.7).
    if (item.status == ItemStatus.active) {
      if (fakeClosedRefusal(_db, item.sellerId) case final code?) {
        return Err(RuleFailure(code));
      }
    }
    final existing = _db.items[item.id];
    if (existing != null && existing.sellerId != item.sellerId) {
      return const Err(RuleFailure(RuleCode.notOwner));
    }
    // No price or quantity change while the product is being auctioned.
    if (existing != null &&
        _db.auctions.values.any(
          (a) => a.itemId == item.id && a.status == AuctionStatus.running,
        )) {
      return const Err(RuleFailure(RuleCode.auctionRunning));
    }
    final checked = validateItem(item);
    if (checked is! Ok<SellerItem>) return checked;
    var stock = item.stock;
    if (existing != null && loadedStock != null) {
      if (item.stock == loadedStock) {
        stock = existing.stock;
      } else if (existing.stock != loadedStock) {
        return Err(StockChangedFailure(existing.stock));
      }
    }
    if (!seller.isSeller) {
      final refusal = buyerItemRefusal(
        checked.value.copyWith(stock: stock),
        before: existing,
        all: _db.items.values,
      );
      if (refusal != null) return Err(RuleFailure(refusal));
    }
    final saved = checked.value.copyWith(
      stock: stock,
      code: existing?.code ?? _nextCode(item.sellerId),
      soldCount: existing?.soldCount ?? 0,
    );
    _db
      ..items[saved.id] = saved
      ..itemCreatedAt.putIfAbsent(saved.id, _db.clock)
      ..notify();
    return Ok(saved);
  }

  Result<SellerItem> _own(String sellerId, String itemId) {
    final item = _db.items[itemId];
    if (item == null) return const Err(RuleFailure(RuleCode.notFound));
    if (item.sellerId != sellerId) {
      return const Err(RuleFailure(RuleCode.notOwner));
    }
    return Ok(item);
  }

  @override
  Future<Result<SellerItem>> duplicateItem({
    required String sellerId,
    required String itemId,
  }) async {
    await _db.delay();
    final found = _own(sellerId, itemId);
    if (found is! Ok<SellerItem>) return found;
    final copy = found.value.copyWith(
      id: _uuid.v4(),
      code: _nextCode(sellerId),
      status: ItemStatus.draft,
      stock: found.value.stock + found.value.soldCount,
      soldCount: 0,
    );
    _db
      ..items[copy.id] = copy
      ..itemCreatedAt[copy.id] = _db.clock()
      ..notify();
    return Ok(copy);
  }

  @override
  Future<Result<void>> deleteItem({
    required String sellerId,
    required String itemId,
  }) async {
    await _db.delay();
    final SellerItem item;
    switch (_own(sellerId, itemId)) {
      case Ok(:final value):
        item = value;
      case Err(:final failure):
        return Err(failure);
    }
    final inPurchase = _db.purchases.values.any(
      (p) => p.itemId == itemId && p.status != PurchaseStatus.released,
    );
    if (item.soldCount > 0 || inPurchase) {
      return const Err(RuleFailure(RuleCode.itemHasSales));
    }
    _db.items.remove(itemId);
    _db.pinned.removeWhere((_, pinnedItem) => pinnedItem == itemId);
    _db.notify();
    return const Ok(null);
  }

  @override
  Future<Result<SellerItem>> setStatus({
    required String sellerId,
    required String itemId,
    required ItemStatus status,
  }) async {
    final found = _own(sellerId, itemId);
    if (found is! Ok<SellerItem>) return found;
    return saveItem(
      found.value.copyWith(status: status),
      loadedStock: found.value.stock,
    );
  }

  @override
  Stream<Map<String, int>> watchReservedCounts(String sellerId) =>
      _db.watch(() {
        final counts = <String, int>{};
        for (final p in _db.purchases.values) {
          if (p.sellerId == sellerId && p.status == PurchaseStatus.reserved) {
            counts[p.itemId] = (counts[p.itemId] ?? 0) + 1;
          }
        }
        return counts;
      });
}
