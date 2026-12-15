import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:souk_live/features/orders/domain/order.dart';

part 'order_request.freezed.dart';

/// What the buyer asks about an order (P2-06, scope 3.11).
enum RequestKind {
  /// Cancel the whole order before it ships.
  cancelOrder,

  /// Take one product out before the seller prepares the order.
  cancelLine,

  /// Report a problem after delivery, maybe sending the package back.
  report,
}

enum RequestReason {
  changedMind,
  mistake,
  tooSlow,
  damaged,
  missing,
  incorrect,
  notAsDescribed,
  other,
}

/// Where a request stands. A refused buyer can escalate to [disputed], which
/// the owner handles by hand (scope 18.2).
enum RequestStatus { pending, accepted, refused, disputed, resolved, withdrawn }

/// The reasons the buyer can pick for [kind]; same rule as the server's
/// `request_reason_fits`.
List<RequestReason> reasonsFor(RequestKind kind) => switch (kind) {
  RequestKind.report => const [
    RequestReason.damaged,
    RequestReason.missing,
    RequestReason.incorrect,
    RequestReason.notAsDescribed,
    RequestReason.other,
  ],
  RequestKind.cancelOrder || RequestKind.cancelLine => const [
    RequestReason.changedMind,
    RequestReason.mistake,
    RequestReason.tooSlow,
    RequestReason.other,
  ],
};

/// At most this many photos per request.
const int maxRequestPhotos = 5;

@freezed
abstract class OrderRequest with _$OrderRequest {
  const factory OrderRequest({
    required String id,
    required String orderId,
    required String buyerId,
    required String sellerId,
    required RequestKind kind,
    required RequestReason reason,
    required String details,
    required DateTime createdAt,
    required DateTime updatedAt,
    String? purchaseId,
    @Default(<String>[]) List<String> photoUrls,
    @Default(false) bool wantsReturn,
    @Default(RequestStatus.pending) RequestStatus status,
    String? sellerNote,
    int? refundMillimes,
    String? updatedBy,
  }) = _OrderRequest;

  const OrderRequest._();

  /// Still being handled: no other request on the order meanwhile.
  bool get isOpen =>
      status == RequestStatus.pending ||
      status == RequestStatus.accepted ||
      status == RequestStatus.disputed;
}

@freezed
abstract class RequestMessage with _$RequestMessage {
  const factory RequestMessage({
    required String id,
    required String requestId,
    required String authorId,
    required String body,
    required DateTime createdAt,
  }) = _RequestMessage;
}

/// The buyer can ask to cancel the whole order until it ships.
bool canRequestCancel(OrderStatus status) => switch (status) {
  OrderStatus.open ||
  OrderStatus.awaitingSeller ||
  OrderStatus.confirmed ||
  OrderStatus.preparing ||
  OrderStatus.ready => true,
  _ => false,
};

/// The buyer can report a problem on a delivered order until [reportUntil].
bool canReport(Order order, DateTime? reportUntil, DateTime now) =>
    (order.status == OrderStatus.delivered ||
        order.status == OrderStatus.completed) &&
    reportUntil != null &&
    !now.isAfter(reportUntil);

/// Default days a shop accepts problem reports and returns after delivery.
/// To confirm with the owner against Tunisian consumer law.
const int defaultReturnWindowDays = 7;
const int maxReturnWindowDays = 30;

/// The last moment to report a problem on [order], or null when the shop
/// takes no returns or the order was never delivered.
DateTime? reportDeadline(Order order, int returnWindowDays) {
  final delivered = order.deliveredAt;
  if (delivered == null || returnWindowDays <= 0) return null;
  return delivered.add(Duration(days: returnWindowDays));
}
