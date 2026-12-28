import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/orders/domain/order_request.dart';

/// Orders (scope 3.8, 2.15). An order is created by the server the first
/// time a buyer gets a reserved product in a live; every later reservation
/// of that buyer in that live joins it, auction wins included. Outside a
/// live each purchase is its own order (ADR 0021).
abstract interface class OrderRepository {
  /// The buyer's active order in one live, with its running total; null
  /// before the first reservation and once it expired or was cancelled.
  Stream<OrderSummary?> watchMyOrderInLive({
    required String buyerId,
    required String liveId,
  });

  /// Every order of the seller, newest first.
  Stream<List<OrderSummary>> watchSellerOrders(String sellerId);

  /// Every order of the buyer, newest first.
  Stream<List<OrderSummary>> watchBuyerOrders(String buyerId);

  /// One order, for its buyer or its seller; null when it is not theirs.
  Stream<OrderSummary?> watchOrder({
    required String orderId,
    required String userId,
  });

  /// Cash-on-delivery checkout (scope 3.9): the server copies the buyer's
  /// saved address [addressId] into the order, sets the shop's delivery fee
  /// for its governorate and sends the order to the seller
  /// ([OrderStatus.awaitingSeller]). Refused with [RuleCode.orderNotOpen]
  /// unless the order is open, and [RuleCode.emptyOrder] without lines.
  /// A [couponCode] is checked and applied (P3-07); without one, any code
  /// from an earlier checkout of the order is taken off.
  Future<Result<OrderSummary>> checkout({
    required String orderId,
    required String buyerId,
    required String addressId,
    String? couponCode,
  });

  /// "Echri taw" outside a live (ADR 0021): holds one piece and sends the
  /// order in one step; a refusal holds nothing. [purchaseId] is made when
  /// the confirm page opens and kept until an answer comes, so a double tap
  /// or a lost answer gives the same order. The buyer sends the price and
  /// the total they saw: [RuleCode.priceChanged] when the price differs or
  /// the total went up. Also refused with [RuleCode.notForSale] (own product,
  /// auction, live only, not on sale), [RuleCode.blocked],
  /// [RuleCode.flashSaleRunning], [RuleCode.alreadyOrdered] and
  /// [RuleCode.soldOut].
  Future<Result<OrderSummary>> buyDirect({
    required String purchaseId,
    required String buyerId,
    required String itemId,
    required String addressId,
    required int expectedPriceMillimes,
    required int expectedTotalMillimes,
    String? couponCode,
  });

  /// The seller confirms an order the buyer sent (scope 11, step 3).
  /// Refused with [RuleCode.wrongOrderStatus] unless it awaits the seller.
  Future<Result<void>> confirmOrder({
    required String orderId,
    required String sellerId,
  });

  /// The seller cancels an order that is not closed yet, with a reason of 3
  /// to 300 characters ([RuleCode.invalidReason]). Each product goes to the
  /// next buyer in line, or back to stock.
  Future<Result<void>> cancelOrder({
    required String orderId,
    required String sellerId,
    required String reason,
  });

  /// The seller moves the order one step on ([orderNextSteps]). A delivery
  /// needs the cash collected and who took it ([RuleCode.invalidCash]); a
  /// failed or refused delivery needs a [note] ([RuleCode.invalidReason]);
  /// [restock] on return puts the products back in stock.
  Future<Result<void>> advanceOrder({
    required String orderId,
    required String sellerId,
    required OrderStatus to,
    String? note,
    int? cashMillimes,
    CashCollector? collectedBy,
    bool restock = false,
  });

  /// The buyer confirms a delivered package arrived (scope 3.10).
  Future<Result<void>> confirmReceipt({
    required String orderId,
    required String buyerId,
  });

  /// The seller got the cash the delivery company held (scope 2.16).
  Future<Result<void>> settleOrder({
    required String orderId,
    required String sellerId,
  });

  /// The seller takes one product out of an order that is not being
  /// prepared yet, with a reason (P2-02). It goes to the next buyer in line
  /// or back to stock. The last product cannot be taken out
  /// ([RuleCode.lastLine]): cancel the order instead.
  Future<Result<void>> cancelOrderLine({
    required String orderId,
    required String purchaseId,
    required String sellerId,
    required String reason,
  });

  /// The seller's private note on an order (P2-02); empty removes it.
  Future<Result<void>> saveSellerNote({
    required String orderId,
    required String sellerId,
    required String note,
  });

  /// How the order travels (P2-03): carrier and tracking number (each up to
  /// 60 characters, empty clears) and 1 to [maxPackages] packages
  /// ([RuleCode.invalidShipment]). From confirmation until delivery.
  Future<Result<void>> setShipment({
    required String orderId,
    required String sellerId,
    required String carrier,
    required String trackingNumber,
    required int packages,
  });

  /// The delivery company handed over the cash of [orderIds] (P2-03); each
  /// must await settlement. Returns the settlement with the total.
  Future<Result<Settlement>> recordSettlement({
    required String sellerId,
    required List<String> orderIds,
    String? reference,
  });

  /// The seller's settlements, newest first.
  Stream<List<Settlement>> watchSettlements(String sellerId);

  /// [userId] (buyer or seller) opened the order: status changes up to now
  /// are no longer new (P2-05). Best effort; never fails.
  Future<void> markOrderSeen({required String orderId, required String userId});

  /// The buyer asks to cancel the order or one product, or reports a problem
  /// after delivery (P2-06). [requestId] comes from the app, so a retry
  /// returns the same request. Photos are local paths until storage exists.
  Future<Result<OrderRequest>> openRequest({
    required String requestId,
    required String orderId,
    required String buyerId,
    required RequestKind kind,
    required RequestReason reason,
    required String details,
    String? purchaseId,
    List<String> photoUrls = const [],
    bool wantsReturn = false,
  });

  /// The buyer takes back a request the seller has not answered.
  Future<Result<void>> withdrawRequest({
    required String requestId,
    required String buyerId,
  });

  /// The buyer escalates a refused request to the owner.
  Future<Result<void>> escalateRequest({
    required String requestId,
    required String buyerId,
  });

  /// The seller accepts or refuses (a refusal needs a reason). An accepted
  /// cancellation is carried out at once.
  Future<Result<void>> answerRequest({
    required String requestId,
    required String sellerId,
    required bool accept,
    String? note,
  });

  /// The seller records the refund agreed and paid outside the app.
  Future<Result<void>> resolveRequest({
    required String requestId,
    required String sellerId,
    required int refundMillimes,
    String? note,
  });

  /// Messages between buyer and seller about a request, oldest first.
  Stream<List<RequestMessage>> watchRequestMessages({
    required String requestId,
    required String userId,
  });

  Future<Result<void>> sendRequestMessage({
    required String requestId,
    required String userId,
    required String body,
  });
}
