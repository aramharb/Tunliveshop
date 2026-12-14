/// A cash-on-delivery order, created when the seller accepts a request.
/// The buyer pays the delivery person; no money moves in the app (ADR 0010).
class CodOrder {
  const CodOrder({
    required this.id,
    required this.requestId,
    required this.liveId,
    required this.buyerId,
    required this.sellerId,
    required this.itemId,
    required this.priceMillimes,
    required this.createdAt,
  });

  final String id;
  final String requestId;
  final String liveId;
  final String buyerId;
  final String sellerId;
  final String itemId;
  final int priceMillimes;
  final DateTime createdAt;
}
