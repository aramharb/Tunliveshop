import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/fake/fake_seed.dart';
import 'package:souk_live/features/auth/domain/app_user.dart';
import 'package:souk_live/features/orders/data/fake_order_repository.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/features/reviews/domain/review.dart';
import 'package:souk_live/features/score/domain/score.dart';
import 'package:souk_live/features/shop/domain/shop.dart';

/// The admin account of the mock app and people to manage (scope 18.7):
/// finished orders with ratings, a report and a closed seller.
void seedAdminDemo(FakeBackend db) {
  final now = db.clock();
  DateTime ago(int days) => now.subtract(Duration(days: days));

  db.users[FakeIds.devAdmin] = const AppUser(
    id: FakeIds.devAdmin,
    displayName: 'Admin FripiLive',
    isAdmin: true,
  );
  db.users['s7'] = const AppUser(
    id: 's7',
    displayName: 'Boutique Msakkra',
    isSeller: true,
    city: 'Gafsa',
  );
  db.shops['s7'] = const Shop(
    sellerId: 's7',
    name: 'Boutique Msakkra',
    governorate: Governorate.gafsa,
    city: 'Gafsa',
  );
  db.closedSellers['s7'] = 'Barcha signalet: el commandet ma yousloch';

  void order(
    String buyerId,
    String itemId,
    OrderStatus status, {
    required int daysAgo,
    int? stars,
  }) {
    final item = db.items[itemId]!;
    final at = ago(daysAgo);
    final done = status == OrderStatus.completed;
    final order =
        newFakeOrder(
          db,
          liveId: null,
          sellerId: item.sellerId,
          buyerId: buyerId,
        ).copyWith(
          status: status,
          createdAt: at,
          checkedOutAt: status == OrderStatus.expired ? null : at,
          confirmedSubtotalMillimes: item.priceMillimes,
          deliveryFeeMillimes: 7000,
          deliveredAt: done ? at : null,
          completedAt: done ? at : null,
          closedAt: at,
          cashStatus: done ? CashStatus.collected : CashStatus.notCollected,
          cashCollectedMillimes: done ? item.priceMillimes + 7000 : null,
          settlementStatus: done
              ? SettlementStatus.settled
              : SettlementStatus.none,
        );
    db.orders[order.id] = order;
    db.purchases['demo-${order.id}'] = Purchase(
      id: 'demo-${order.id}',
      liveId: null,
      itemId: itemId,
      buyerId: buyerId,
      sellerId: item.sellerId,
      priceMillimes: item.priceMillimes,
      position: 1,
      status: status == OrderStatus.expired
          ? PurchaseStatus.released
          : PurchaseStatus.reserved,
      createdAt: at,
      orderId: order.id,
    );
    if (stars == null) return;
    db.reviews['demo-${order.id}'] = Review(
      id: 'demo-${order.id}',
      orderId: order.id,
      sellerId: item.sellerId,
      buyerId: buyerId,
      stars: stars,
      createdAt: at,
    );
  }

  order('b2', 's2-2', OrderStatus.completed, daysAgo: 20, stars: 5);
  order('b2', 's3-2', OrderStatus.completed, daysAgo: 12, stars: 4);
  order('b3', 's2-3', OrderStatus.completed, daysAgo: 15, stars: 4);
  order('b3', 's4-1', OrderStatus.expired, daysAgo: 9);
  order('b4', 's2-2', OrderStatus.refused, daysAgo: 8);

  db.scoreAdjustments.add(
    ScoreEntry(
      userId: 'b4',
      kind: ScoreKind.adminAdjustment,
      points: -5,
      createdAt: ago(5),
      reason: 'Ma yjewebch 3al telifoun',
    ),
  );
  db.sellerReports['demo-report'] = SellerReport(
    id: 'demo-report',
    sellerId: 's4',
    reporterId: 'b3',
    reason: ReportReason.wrongProduct,
    note: 'Wselni casque e5er',
    createdAt: ago(2),
  );
}
