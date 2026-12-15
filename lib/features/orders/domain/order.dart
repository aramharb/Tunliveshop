import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:souk_live/features/profile/domain/delivery_address.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

part 'order.freezed.dart';

/// Where an order stands. Phase 1 covers the first steps of scope section 11;
/// the rest (preparing, shipped, delivered…) comes with P2-01.
enum OrderStatus {
  /// The live is on and the buyer can still add products (scope 3.8).
  open,

  /// Checkout sent; the seller has to confirm (P1-11).
  awaitingSeller,
  confirmed,
  expired,
  cancelled,
}

/// One buyer's purchases from one live, grouped into one order and one
/// package (scope 3.8, section 10). Lines are the buyer's reserved
/// purchases: a backup in the line of 3 is not theirs yet.
@freezed
abstract class Order with _$Order {
  const factory Order({
    required String id,

    /// Shown as FRP-10248.
    required int number,
    required String liveId,
    required String sellerId,
    required String buyerId,
    required DateTime createdAt,
    @Default(OrderStatus.open) OrderStatus status,

    /// Where the package goes, copied from the buyer's address at checkout
    /// (P1-11), so a later change of address book does not move it.
    OrderDelivery? delivery,

    /// The shop's fee for [delivery]'s governorate, set at checkout.
    int? deliveryFeeMillimes,
    DateTime? checkedOutAt,

    /// The subtotal the buyer confirmed. When products are added or passed
    /// on afterwards, the order goes back to [OrderStatus.open] and the buyer
    /// confirms the new amount.
    int? confirmedSubtotalMillimes,

    /// When the seller confirmed it (P1-12).
    DateTime? sellerConfirmedAt,

    /// When it expired or was cancelled.
    DateTime? closedAt,

    /// The seller's reason for cancelling (scope 2.15).
    String? cancelReason,
  }) = _Order;

  const Order._();

  /// Still going: the products are held for the buyer.
  bool get isActive => switch (status) {
    OrderStatus.open ||
    OrderStatus.awaitingSeller ||
    OrderStatus.confirmed => true,
    OrderStatus.expired || OrderStatus.cancelled => false,
  };
}

/// How long a buyer has, after the live ends, to confirm an order before
/// its products go to the next buyer in line or back to stock (scope 12,
/// "reservation expiration"). The server keeps it per shop, 24 h by default.
const Duration orderConfirmWindow = Duration(hours: 24);

/// When an open order expires: [orderConfirmWindow] after its live ended,
/// or after the order was made if that is later (a backup who got the
/// product after the live gets a full window). Null while the live is on or
/// when the order is not open.
DateTime? orderConfirmBy(Order order, DateTime? liveEndedAt) {
  if (order.status != OrderStatus.open || liveEndedAt == null) return null;
  final from = order.createdAt.isAfter(liveEndedAt)
      ? order.createdAt
      : liveEndedAt;
  return from.add(orderConfirmWindow);
}

/// Seller's cancel reason: 3 to 300 characters once trimmed.
String? validCancelReason(String reason) {
  final r = reason.trim();
  return r.runes.length >= 3 && r.runes.length <= 300 ? r : null;
}

/// The delivery details of an order (scope 3.9).
@freezed
abstract class OrderDelivery with _$OrderDelivery {
  const factory OrderDelivery({
    required String recipientName,
    required String phone,
    required Governorate governorate,
    required String delegation,
    required String street,
    String? secondPhone,
    String? instructions,
  }) = _OrderDelivery;

  factory OrderDelivery.fromAddress(DeliveryAddress a) => OrderDelivery(
    recipientName: a.recipientName,
    phone: a.phone,
    governorate: a.governorate,
    delegation: a.delegation,
    street: a.street,
    secondPhone: a.secondPhone,
    instructions: a.instructions,
  );
}

/// A product in an order, as bought.
@freezed
abstract class OrderLine with _$OrderLine {
  const factory OrderLine({
    required String purchaseId,
    required String itemId,
    required int code,
    required String title,
    required SellingMethod method,
    required int priceMillimes,
  }) = _OrderLine;
}

/// An order with its lines and amounts, ready to show.
@freezed
abstract class OrderSummary with _$OrderSummary {
  const factory OrderSummary({
    required Order order,
    required List<OrderLine> lines,
    required String buyerName,
    required String liveTitle,
    @Default('') String sellerName,

    /// Open orders only: when it expires unless the buyer confirms.
    DateTime? confirmBy,
  }) = _OrderSummary;

  const OrderSummary._();

  int get subtotalMillimes => lines.fold(0, (sum, l) => sum + l.priceMillimes);
  int get itemCount => lines.length;

  /// Cash to pay the courier: subtotal plus delivery (section 10). Before
  /// checkout the delivery fee is not known yet and counts as 0.
  int get totalMillimes => subtotalMillimes + (order.deliveryFeeMillimes ?? 0);
}

/// Cash total for a checkout preview: [subtotalMillimes] plus [feeMillimes].
int codTotal(int subtotalMillimes, int feeMillimes) =>
    subtotalMillimes + feeMillimes;

/// An order sent at checkout whose products changed since goes back to
/// [OrderStatus.open], so the buyer confirms the new amount (P1-11).
Order reopenIfChanged(Order order, int subtotalMillimes) =>
    order.status == OrderStatus.awaitingSeller &&
        order.confirmedSubtotalMillimes != subtotalMillimes
    ? order.copyWith(status: OrderStatus.open)
    : order;

/// `FRP-10248`.
String formatOrderNumber(int number) => 'FRP-$number';

/// The purchases that are the lines of an order, oldest first.
List<Purchase> orderPurchases(Iterable<Purchase> purchases, String orderId) =>
    purchases.where((p) => p.orderId == orderId).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));

/// Builds the lines; [itemOf] finds the product of each purchase.
List<OrderLine> orderLines(
  List<Purchase> purchases,
  SellerItem? Function(String itemId) itemOf,
) => [
  for (final p in purchases)
    if (itemOf(p.itemId) case final item?)
      OrderLine(
        purchaseId: p.id,
        itemId: p.itemId,
        code: item.code,
        title: item.title,
        method: p.auctionId == null
            ? SellingMethod.fixedPrice
            : SellingMethod.auction,
        priceMillimes: p.priceMillimes,
      ),
];

/// Seller view: orders grouped by live, newest live first.
Map<String, List<OrderSummary>> ordersByLive(List<OrderSummary> orders) {
  final byLive = <String, List<OrderSummary>>{};
  for (final o in [
    ...orders,
  ]..sort((a, b) => b.order.createdAt.compareTo(a.order.createdAt))) {
    (byLive[o.order.liveId] ??= []).add(o);
  }
  return byLive;
}

/// Seller view: orders grouped by buyer, buyers by name.
Map<String, List<OrderSummary>> ordersByBuyer(List<OrderSummary> orders) {
  final sorted = [...orders]
    ..sort((a, b) {
      final byName = a.buyerName.toLowerCase().compareTo(
        b.buyerName.toLowerCase(),
      );
      return byName != 0
          ? byName
          : b.order.createdAt.compareTo(a.order.createdAt);
    });
  final byBuyer = <String, List<OrderSummary>>{};
  for (final o in sorted) {
    (byBuyer[o.order.buyerId] ??= []).add(o);
  }
  return byBuyer;
}
