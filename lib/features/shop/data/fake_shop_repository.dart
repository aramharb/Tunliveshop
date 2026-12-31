import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/discovery/data/fake_ranking.dart';
import 'package:souk_live/features/discovery/domain/ranking.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/features/score/data/fake_score_repository.dart';
import 'package:souk_live/features/shop/data/shop_repository.dart';
import 'package:souk_live/features/shop/domain/shop.dart';
import 'package:souk_live/features/shop/domain/shop_rules.dart';
import 'package:souk_live/features/trust/data/fake_trust_repository.dart';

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
    if (fakeFrozenRefusal(_db, [callerId]) case final code?) {
      return Err(RuleFailure(code));
    }
    final checked = validateShop(
      shop.copyWith(createdAt: _db.shops[callerId]?.createdAt ?? _db.clock()),
    );
    if (checked is Ok<Shop>) {
      _db
        ..shops[callerId] = checked.value
        ..notify();
    }
    return checked;
  }

  @override
  Future<Result<SellerStats>> myStats({required String callerId}) async {
    await _db.delay();
    if (_db.users[callerId]?.isSeller != true) {
      return const Err(RuleFailure(RuleCode.notOwner));
    }
    return Ok(fakeSellerStats(_db, callerId));
  }

  @override
  Future<Result<List<String>>> homeSellers(
    HomeSellerKind kind, {
    int limit = 10,
  }) async {
    await _db.delay();
    final now = _db.clock();
    final scored = <(String, num)>[];
    for (final shop in _db.shops.values) {
      if (_db.users[shop.sellerId]?.isSeller != true) continue;
      if (fakeIsClosed(_db, shop.sellerId)) continue;
      final num score;
      switch (kind) {
        case HomeSellerKind.popular:
          score = _db.follows.values
              .where((s) => s.contains(shop.sellerId))
              .length;
        case HomeSellerKind.trending:
          final weekAgo = now.subtract(const Duration(days: 7));
          score = _db.purchases.values
              .where(
                (p) =>
                    p.sellerId == shop.sellerId &&
                    p.status != PurchaseStatus.released &&
                    p.createdAt.isAfter(weekAgo),
              )
              .length;
          if (score == 0) continue;
        case HomeSellerKind.newcomers:
          final created = shop.createdAt;
          if (created == null ||
              !created.isAfter(
                now.subtract(const Duration(days: newShopDays)),
              )) {
            continue;
          }
          score = created.millisecondsSinceEpoch;
      }
      scored.add((shop.sellerId, score));
    }
    scored.sort((a, b) {
      final byScore = b.$2.compareTo(a.$2);
      return byScore != 0 ? byScore : a.$1.compareTo(b.$1);
    });
    return Ok([for (final (id, _) in scored.take(limit.clamp(1, 30))) id]);
  }
}
