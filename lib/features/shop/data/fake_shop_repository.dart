import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/shop/data/shop_repository.dart';
import 'package:souk_live/features/shop/domain/shop.dart';
import 'package:souk_live/features/shop/domain/shop_rules.dart';

class FakeShopRepository implements ShopRepository {
  FakeShopRepository(this._db);

  final FakeBackend _db;

  @override
  Stream<Shop?> watchShop(String sellerId) =>
      _db.watch(() => _db.shops[sellerId]);

  @override
  Future<Result<Shop>> saveShop({
    required String callerId,
    required Shop shop,
  }) async {
    await _db.delay();
    final caller = _db.users[callerId];
    if (caller == null || !caller.isSeller || shop.sellerId != callerId) {
      return const Err(RuleFailure(RuleCode.notOwner));
    }
    final checked = validateShop(shop);
    if (checked is Ok<Shop>) {
      _db
        ..shops[callerId] = checked.value
        ..notify();
    }
    return checked;
  }
}
