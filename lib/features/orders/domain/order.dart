import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:souk_live/features/coupons/domain/coupon.dart';

import 'package:souk_live/features/profile/domain/delivery_address.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

import 'package:souk_live/features/orders/domain/order_request.dart';

part 'order.freezed.dart';

/// Where an order stands (scope section 11). The seller moves it on with
/// [orderNextSteps]; the buyer confirms receipt of a delivered one.
enum OrderStatus {
  /// The live is on and the buyer can still add products (scope 3.8).
  open,

  /// Checkout sent; the seller has to confirm (P1-11).
  awaitingSeller,
  confirmed,
  expired,
  cancelled,
  preparing,

  /// Ready for the courier to pick up.
  ready,
  shipped,
  outForDelivery,

  /// The cash was collected on delivery.
  delivered,

  /// The buyer confirmed receipt, or 7 days passed after delivery.
  completed,

  /// A delivery attempt failed; the seller tries again or takes it back.
  deliveryFailed,

  /// The buyer refused the package.
  refused,

  /// On its way back to the seller.
  returning,
  returned,
}

/// Stands for "outside a live" where orders are grouped or filtered by live
/// id. Live ids are UUIDs, so it is never one.
const String outsideLives = 'outside-lives';

/// Where the cash on delivery stands, apart from the order status (scope 11).
enum CashStatus {
  /// Nothing to collect yet: the order is not confirmed.
  none,
  expected,
  collected,

  /// Cancelled, refused or returned.
  notCollected,
}

/// Whether the seller has the collected cash (scope 2.16): a delivered
/// package does not mean the delivery company already handed it over.
enum SettlementStatus { none, awaiting, settled }

/// Who took the cash from the buyer.
enum CashCollector { seller, courier }

/// One buyer's purchases from one live, grouped into one order and one
/// package (scope 3.8, section 10), or one purchase made outside a live
/// (ADR 0021). Lines are the buyer's reserved
/// purchases: a backup in the line of 3 is not theirs yet.
@freezed
abstract class Order with _$Order {
  const factory Order({
    required String id,

    /// Shown as FRP-10248.
    required int number,

    /// Null for an order made outside a live.
    required String? liveId,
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
    @Default(CashStatus.none) CashStatus cashStatus,
    int? cashCollectedMillimes,
    CashCollector? cashCollectedBy,
    @Default(SettlementStatus.none) SettlementStatus settlementStatus,
    DateTime? settledAt,

    /// The seller's note on the latest step: why a delivery failed or was
    /// refused.
    String? statusNote,
    DateTime? deliveredAt,
    DateTime? completedAt,

    /// How it travels (P2-03): the delivery company, its tracking number and
    /// how many packages it is split into.
    String? carrier,
    String? trackingNumber,
    @Default(1) int packageCount,

    /// The settlement that paid its cash to the seller (P2-03).
    String? settlementId,

    /// The order whose package this one travels in (P4-05): set at checkout
    /// when the buyer has an order of the same seller to the same address
    /// that has not left yet. A joined order pays no delivery fee.
    String? packageLeadId,

    /// The discount code used at checkout and its settings at that time
    /// (P3-07), so the discount follows the subtotal.
    String? couponId,
    String? couponCode,
    DiscountKind? couponKind,
    int? couponValue,
  }) = _Order;

  const Order._();

  /// The live this order counts for, or [outsideLives].
  String get liveKey => liveId ?? outsideLives;

  /// Not finished: shown under the buyer's active orders.
  bool get isActive => switch (status) {
    OrderStatus.expired ||
    OrderStatus.cancelled ||
    OrderStatus.completed ||
    OrderStatus.returned => false,
    _ => true,
  };

  /// New purchases of the buyer in the same live join this order (scope
  /// 3.8). Once the seller starts preparing it, a later one starts a new
  /// order.
  bool get acceptsLines => switch (status) {
    OrderStatus.open ||
    OrderStatus.awaitingSeller ||
    OrderStatus.confirmed => true,
    _ => false,
  };

  /// The seller can still cancel: the package has not left.
  bool get canCancel => switch (status) {
    OrderStatus.open ||
    OrderStatus.awaitingSeller ||
    OrderStatus.confirmed ||
    OrderStatus.preparing ||
    OrderStatus.ready => true,
    _ => false,
  };
}

/// The steps a seller can take from [status] (scope 11). Same table as the
/// server's `order_next_steps`.
List<OrderStatus> orderNextSteps(OrderStatus status) => switch (status) {
  OrderStatus.confirmed => const [OrderStatus.preparing],
  OrderStatus.preparing => const [OrderStatus.ready],
  OrderStatus.ready => const [OrderStatus.shipped],
  OrderStatus.shipped => const [
    OrderStatus.outForDelivery,
    OrderStatus.delivered,
    OrderStatus.deliveryFailed,
    OrderStatus.refused,
  ],
  OrderStatus.outForDelivery => const [
    OrderStatus.delivered,
    OrderStatus.deliveryFailed,
    OrderStatus.refused,
  ],
  OrderStatus.deliveryFailed => const [
    OrderStatus.outForDelivery,
    OrderStatus.returning,
  ],
  OrderStatus.refused => const [OrderStatus.returning],
  OrderStatus.returning => const [OrderStatus.returned],
  _ => const [],
};

/// Steps that need the seller's reason.
bool stepNeedsNote(OrderStatus to) =>
    to == OrderStatus.deliveryFailed || to == OrderStatus.refused;

/// The cash follows the status, as the server's `order_cash_rules` trigger
/// does: expected once confirmed, not collected when the order ends without
/// a delivery.
Order withCashRules(Order order) => switch (order.status) {
  OrderStatus.confirmed when order.cashStatus == CashStatus.none =>
    order.copyWith(cashStatus: CashStatus.expected),
  OrderStatus.open || OrderStatus.awaitingSeller
      when order.cashStatus == CashStatus.expected =>
    order.copyWith(cashStatus: CashStatus.none),
  OrderStatus.cancelled ||
  OrderStatus.expired ||
  OrderStatus.refused ||
  OrderStatus.returning ||
  OrderStatus.returned when order.cashStatus == CashStatus.expected =>
    order.copyWith(cashStatus: CashStatus.notCollected),
  _ => order,
};

/// Whether [events] hold a change made by someone other than [userId] after
/// [seenAt] (never opened: any such change). A product joining an open order
/// is not news.
bool hasUnseenUpdate(
  Iterable<OrderEvent> events,
  String userId,
  DateTime? seenAt,
) => events.any(
  (e) =>
      e.actorId != userId &&
      !(e.status == OrderStatus.open && e.actorId == null) &&
      (seenAt == null || e.at.isAfter(seenAt)),
);

/// Where a step of the delivery path stands (P2-05).
enum TrackState { done, current, problem, todo }

/// The delivery path an order follows, step by step.
const List<OrderStatus> orderTrackSteps = [
  OrderStatus.awaitingSeller,
  OrderStatus.confirmed,
  OrderStatus.preparing,
  OrderStatus.ready,
  OrderStatus.shipped,
  OrderStatus.outForDelivery,
  OrderStatus.delivered,
  OrderStatus.completed,
];

/// Each step of [orderTrackSteps] for an order in [status]; null when the
/// order left the path (cancelled, expired, refused or returned) and only its
/// status means anything. A failed delivery attempt shows as a problem on
/// the "out for delivery" step.
List<(OrderStatus, TrackState)>? orderTrack(OrderStatus status) {
  final at = switch (status) {
    OrderStatus.open => -1,
    OrderStatus.deliveryFailed => orderTrackSteps.indexOf(
      OrderStatus.outForDelivery,
    ),
    _ when orderTrackSteps.contains(status) => orderTrackSteps.indexOf(status),
    _ => null,
  };
  if (at == null) return null;
  return [
    for (final (i, step) in orderTrackSteps.indexed)
      (
        step,
        i < at || (i == at && status == OrderStatus.completed)
            ? TrackState.done
            : i == at
            ? (status == OrderStatus.deliveryFailed
                  ? TrackState.problem
                  : TrackState.current)
            : TrackState.todo,
      ),
  ];
}

/// The shipment details can be set from confirmation until delivery.
bool canSetShipment(OrderStatus status) => switch (status) {
  OrderStatus.confirmed ||
  OrderStatus.preparing ||
  OrderStatus.ready ||
  OrderStatus.shipped ||
  OrderStatus.outForDelivery ||
  OrderStatus.deliveryFailed => true,
  _ => false,
};

/// Packages per order, at most.
const int maxPackages = 10;

/// The reference written on package [index] (from 1) of [order], unique for
/// every package: `FRP-10001-1`.
String shipmentRef(Order order, int index) =>
    '${formatOrderNumber(order.number)}-$index';

/// Cash the delivery company handed over for some orders (scope 2.16).
@freezed
abstract class Settlement with _$Settlement {
  const factory Settlement({
    required String id,
    required String sellerId,
    required int amountMillimes,
    required int orderCount,
    required DateTime createdAt,
    String? reference,
  }) = _Settlement;
}

/// The seller's cash at a glance (scope 2.16 reconciliation).
@freezed
abstract class CashSummary with _$CashSummary {
  const factory CashSummary({
    /// Still to collect on confirmed orders not delivered yet.
    required int expectedMillimes,

    /// Collected by the delivery company, not handed over yet.
    required int awaitingMillimes,
    required int awaitingCount,

    /// In the seller's hands.
    required int settledMillimes,
  }) = _CashSummary;
}

/// Adds up the cash of [orders].
CashSummary cashSummary(Iterable<OrderSummary> orders) {
  var expected = 0, awaiting = 0, awaitingCount = 0, settled = 0;
  for (final o in orders) {
    final order = o.order;
    if (order.cashStatus == CashStatus.expected) expected += o.totalMillimes;
    if (order.settlementStatus == SettlementStatus.awaiting) {
      awaiting += order.cashCollectedMillimes ?? 0;
      awaitingCount++;
    }
    if (order.settlementStatus == SettlementStatus.settled) {
      settled += order.cashCollectedMillimes ?? 0;
    }
  }
  return CashSummary(
    expectedMillimes: expected,
    awaitingMillimes: awaiting,
    awaitingCount: awaitingCount,
    settledMillimes: settled,
  );
}

/// A delivered order the buyer did not confirm completes after this.
const Duration receiptWindow = Duration(days: 7);

/// One change of status, for the history (scope 3.10 tracking).
@freezed
abstract class OrderEvent with _$OrderEvent {
  const factory OrderEvent({
    required String orderId,
    required OrderStatus status,
    required DateTime at,
    String? note,
    String? actorId,
  }) = _OrderEvent;
}

/// How long a buyer has, after the live ends, to confirm an order before
/// its products go to the next buyer in line or back to stock (scope 12,
/// "reservation expiration"). The server keeps it per shop, 24 h by default.
const Duration orderConfirmWindow = Duration(hours: 24);

/// When an open order expires: [orderConfirmWindow] after its live ended,
/// or after the order was made if that is later (a backup who got the
/// product after the live gets a full window) or if there is no live. Null
/// while the live is on or when the order is not open.
DateTime? orderConfirmBy(Order order, DateTime? liveEndedAt) {
  if (order.status != OrderStatus.open) return null;
  if (order.liveId == null) return order.createdAt.add(orderConfirmWindow);
  if (liveEndedAt == null) return null;
  final from = order.createdAt.isAfter(liveEndedAt)
      ? order.createdAt
      : liveEndedAt;
  return from.add(orderConfirmWindow);
}

/// The seller's preparation note: up to 500 characters once trimmed; empty
/// removes it.
const int sellerNoteMaxLength = 500;

/// Seller's cancel reason or step note: 3 to 300 characters once trimmed.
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

    /// Every status it went through, oldest first.
    @Default(<OrderEvent>[]) List<OrderEvent> events,

    /// The seller's private preparation note; only ever filled for the
    /// seller (P2-02).
    String? sellerNote,

    /// The order changed since the person reading it last opened it (P2-05).
    @Default(false) bool hasUpdate,

    /// The buyer's requests on the order, newest first (P2-06).
    @Default(<OrderRequest>[]) List<OrderRequest> requests,

    /// Until when the buyer can report a problem after delivery (P2-06).
    DateTime? reportUntil,

    /// The number of the order whose package this one travels in (P4-05).
    int? packageLeadNumber,
  }) = _OrderSummary;

  const OrderSummary._();

  int get subtotalMillimes => lines.fold(0, (sum, l) => sum + l.priceMillimes);

  /// The request being handled, if any.
  OrderRequest? get openRequest => requests.where((r) => r.isOpen).firstOrNull;
  int get itemCount => lines.length;

  /// What the discount code takes off the products (P3-07).
  int get discountMillimes =>
      couponDiscount(order.couponKind, order.couponValue, subtotalMillimes);

  /// Cash to pay the courier: subtotal less the discount, plus delivery
  /// (section 10). Before checkout the delivery fee is not known yet and
  /// counts as 0.
  int get totalMillimes =>
      subtotalMillimes - discountMillimes + (order.deliveryFeeMillimes ?? 0);
}

/// Cash total for a checkout preview: [subtotalMillimes] less
/// [discountMillimes], plus [feeMillimes].
int codTotal(
  int subtotalMillimes,
  int feeMillimes, {
  int discountMillimes = 0,
}) => subtotalMillimes - discountMillimes + feeMillimes;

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

/// Seller view: orders grouped by live, the group with the newest order
/// first. Orders made outside a live are one group, [outsideLives].
Map<String, List<OrderSummary>> ordersByLive(List<OrderSummary> orders) {
  final byLive = <String, List<OrderSummary>>{};
  for (final o in [
    ...orders,
  ]..sort((a, b) => b.order.createdAt.compareTo(a.order.createdAt))) {
    (byLive[o.order.liveKey] ??= []).add(o);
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
