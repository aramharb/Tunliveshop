import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/seller_items/data/item_repository.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

class FakeItemRepository implements ItemRepository {
  FakeItemRepository(this._db);

  final FakeBackend _db;

  @override
  Stream<List<SellerItem>> watchSellerItems(String sellerId) => _db.watch(
    () => _db.items.values.where((i) => i.sellerId == sellerId).toList(),
  );

  @override
  Future<SellerItem?> getItem(String itemId) async => _db.items[itemId];

  @override
  Future<Result<SellerItem>> saveItem(SellerItem item) async {
    await _db.delay();
    final existing = _db.items[item.id];
    if (existing != null && existing.sellerId != item.sellerId) {
      return const Err(RuleFailure(RuleCode.notOwner));
    }
    _db
      ..items[item.id] = item
      ..notify();
    return Ok(item);
  }
}
