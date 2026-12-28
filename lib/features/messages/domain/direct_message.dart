import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/offers/domain/price_offer.dart';

/// Longest message, in characters (P3-04).
const int maxMessageLength = 1000;

/// Messages one person may send in a minute.
const int messagesPerMinute = 20;

/// One conversation per (buyer, seller) pair (scope 2.20, 3.14).
class Conversation {
  const Conversation({
    required this.id,
    required this.buyerId,
    required this.sellerId,
    required this.lastMessageAt,
    this.buyerReadAt,
    this.sellerReadAt,
    this.lastPreview = '',
  });

  final String id;
  final String buyerId;
  final String sellerId;
  final DateTime lastMessageAt;
  final DateTime? buyerReadAt;
  final DateTime? sellerReadAt;

  /// Start of the newest message, for the inbox.
  final String lastPreview;

  /// The other person, seen from [userId].
  String otherOf(String userId) => userId == buyerId ? sellerId : buyerId;

  /// Whether [userId] has a message they have not opened.
  bool unreadFor(String userId) {
    final read = userId == buyerId ? buyerReadAt : sellerReadAt;
    return read == null || read.isBefore(lastMessageAt);
  }

  Conversation copyWith({
    DateTime? lastMessageAt,
    DateTime? buyerReadAt,
    DateTime? sellerReadAt,
    String? lastPreview,
  }) => Conversation(
    id: id,
    buyerId: buyerId,
    sellerId: sellerId,
    lastMessageAt: lastMessageAt ?? this.lastMessageAt,
    buyerReadAt: buyerReadAt ?? this.buyerReadAt,
    sellerReadAt: sellerReadAt ?? this.sellerReadAt,
    lastPreview: lastPreview ?? this.lastPreview,
  );
}

/// A private message; may point at one of the seller's products or at an
/// order between the two. With [offerEvent] it is a step of a price offer
/// made outside a live (ADR 0021): [body] is then only the amount, and the
/// app draws a card. [offerId] is null once the product was deleted.
class DirectMessage {
  const DirectMessage({
    required this.id,
    required this.conversationId,
    required this.senderId,
    required this.body,
    required this.createdAt,
    this.itemId,
    this.orderId,
    this.offerId,
    this.offerEvent,
  });

  final String id;
  final String conversationId;
  final String senderId;
  final String body;
  final DateTime createdAt;
  final String? itemId;
  final String? orderId;
  final String? offerId;
  final OfferEvent? offerEvent;
}

/// [RuleCode.invalidMessage] for an empty or too long text; same check as
/// `send_message`.
RuleCode? checkMessageBody(String body) {
  final length = body.trim().length;
  return length < 1 || length > maxMessageLength
      ? RuleCode.invalidMessage
      : null;
}
