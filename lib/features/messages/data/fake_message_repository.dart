import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/messages/data/message_repository.dart';
import 'package:souk_live/features/messages/domain/direct_message.dart';
import 'package:souk_live/features/notifications/domain/app_notification.dart';
import 'package:souk_live/features/offers/domain/price_offer.dart';
import 'package:souk_live/features/trust/data/fake_trust_repository.dart';

/// Mock-mode messages, with the rules of `send_message`.
class FakeMessageRepository implements MessageRepository {
  FakeMessageRepository(this._db);

  final FakeBackend _db;

  Iterable<Conversation> _allBetween(String a, String b) =>
      _db.conversations.values.where(
        (c) =>
            (c.buyerId == a && c.sellerId == b) ||
            (c.buyerId == b && c.sellerId == a),
      );

  /// The one where [buyerId] buys from [sellerId]; there can be another the
  /// other way round.
  Conversation? _between(String buyerId, String sellerId) => _db
      .conversations
      .values
      .where((c) => c.buyerId == buyerId && c.sellerId == sellerId)
      .firstOrNull;

  @override
  Stream<List<Conversation>> watchConversations(String userId) => _db.watch(
    () =>
        _db.conversations.values
            .where((c) => c.buyerId == userId || c.sellerId == userId)
            .toList()
          ..sort((a, b) => b.lastMessageAt.compareTo(a.lastMessageAt)),
  );

  @override
  Stream<List<DirectMessage>> watchThread(String userId, String otherId) =>
      _db.watch(() {
        // Two sellers can have a thread each way; both are shown as one.
        final ids = {for (final c in _allBetween(userId, otherId)) c.id};
        return _db.directMessages
            .where((m) => ids.contains(m.conversationId))
            .toList();
      });

  /// Who of the two sells in a message, as in `send_message`. Between two
  /// shops, the one written to. Otherwise a buyer may be the one who sells
  /// (ADR 0022): the seller of the order, the owner of the item, the seller
  /// of their latest conversation, then whoever has a shop.
  String? _sellerOf(String from, String to, {String? itemId, String? orderId}) {
    final toShop = _db.shops.containsKey(to);
    final fromShop = _db.shops.containsKey(from);
    if (toShop && fromShop) return to;
    final latest = _allBetween(from, to).fold<Conversation?>(
      null,
      (a, b) => a == null || b.lastMessageAt.isAfter(a.lastMessageAt) ? b : a,
    );
    for (final id in [
      _db.orders[orderId]?.sellerId,
      _db.items[itemId]?.sellerId,
      latest?.sellerId,
    ]) {
      if (id == from || id == to) return id;
    }
    return toShop
        ? to
        : fromShop
        ? from
        : null;
  }

  bool _blockedBetween(String a, String b) =>
      _db.blocks.contains((a, b)) || _db.blocks.contains((b, a));

  @override
  Future<Result<DirectMessage>> send({
    required String id,
    required String senderId,
    required String to,
    required String body,
    String? itemId,
    String? orderId,
  }) async {
    await _db.delay();
    final existing = _db.directMessages.where((m) => m.id == id).firstOrNull;
    if (existing != null) {
      return existing.senderId == senderId
          ? Ok(existing)
          : const Err(RuleFailure(RuleCode.notOwner));
    }
    if (fakeFrozenRefusal(_db, [senderId]) case final code?) {
      return Err(RuleFailure(code));
    }
    if (senderId == to || _db.users[to] == null) {
      return const Err(RuleFailure(RuleCode.notFound));
    }
    final bad = checkMessageBody(body);
    if (bad != null) return Err(RuleFailure(bad));
    if (_blockedBetween(senderId, to)) {
      return const Err(RuleFailure(RuleCode.blocked));
    }
    final now = _db.clock();
    final lastMinute = _db.directMessages.where(
      (m) =>
          m.senderId == senderId &&
          m.createdAt.isAfter(now.subtract(const Duration(minutes: 1))),
    );
    if (lastMinute.length >= messagesPerMinute) {
      return const Err(RuleFailure(RuleCode.limitReached));
    }

    final sellerId = _sellerOf(senderId, to, itemId: itemId, orderId: orderId);
    if (sellerId == null) return const Err(RuleFailure(RuleCode.notFound));
    final buyerId = sellerId == to ? senderId : to;
    if (sellerId == senderId) {
      final current = _between(buyerId, sellerId);
      final buyerWrote =
          current != null &&
          _db.directMessages.any(
            (m) => m.conversationId == current.id && m.senderId == buyerId,
          );
      final shareOrder = _db.orders.values.any(
        (o) => o.buyerId == buyerId && o.sellerId == sellerId,
      );
      // The buyer pressed Buy on one of the seller's products.
      final pressedBuy = _db.purchases.values.any(
        (p) => p.buyerId == buyerId && p.sellerId == sellerId,
      );
      if (!buyerWrote && !shareOrder && !pressedBuy) {
        return const Err(RuleFailure(RuleCode.notOwner));
      }
    }
    if (itemId != null && _db.items[itemId]?.sellerId != sellerId) {
      return const Err(RuleFailure(RuleCode.notFound));
    }
    if (orderId != null) {
      final o = _db.orders[orderId];
      if (o == null || o.buyerId != buyerId || o.sellerId != sellerId) {
        return const Err(RuleFailure(RuleCode.notFound));
      }
    }

    final text = body.trim();
    var conversation =
        _between(buyerId, sellerId) ??
        Conversation(
          id: 'c-${_db.conversations.length + 1}',
          buyerId: buyerId,
          sellerId: sellerId,
          lastMessageAt: now,
        );
    conversation = conversation.copyWith(
      lastMessageAt: now,
      lastPreview: text.length > 80 ? text.substring(0, 80) : text,
      buyerReadAt: senderId == buyerId ? now : null,
      sellerReadAt: senderId == sellerId ? now : null,
    );
    final message = DirectMessage(
      id: id,
      conversationId: conversation.id,
      senderId: senderId,
      body: text,
      createdAt: now,
      itemId: itemId,
      orderId: orderId,
    );
    _db
      ..conversations[conversation.id] = conversation
      ..directMessages.add(message)
      ..notifyUser(to, NotificationKind.messageReceived, {
        'conversation_id': conversation.id,
        'from_id': senderId,
        'from_name': _db.users[senderId]?.displayName ?? '',
        'preview': conversation.lastPreview,
      })
      ..notify();
    return Ok(message);
  }

  @override
  Future<Result<void>> markRead({
    required String userId,
    required String otherId,
  }) async {
    final unread = [
      for (final c in _allBetween(userId, otherId))
        if (c.unreadFor(userId)) c,
    ];
    if (unread.isEmpty) return const Ok(null);
    final now = _db.clock();
    for (final c in unread) {
      _db.conversations[c.id] = userId == c.buyerId
          ? c.copyWith(buyerReadAt: now)
          : c.copyWith(sellerReadAt: now);
    }
    _db.notify();
    return const Ok(null);
  }

  @override
  Stream<String> watchName(String userId) => _db.watch(
    () => _db.shops[userId]?.name ?? _db.users[userId]?.displayName ?? '',
  );

  @override
  Stream<bool> watchBlocked(String userId, String otherId) =>
      _db.watch(() => _db.blocks.contains((userId, otherId)));

  @override
  Future<Result<void>> setBlocked({
    required String userId,
    required String otherId,
    required bool blocked,
  }) async {
    await _db.delay();
    if (userId == otherId) return const Err(RuleFailure(RuleCode.notFound));
    if (blocked) {
      _db.blocks.add((userId, otherId));
    } else {
      _db.blocks.remove((userId, otherId));
    }
    _db.notify();
    return const Ok(null);
  }

  @override
  Future<Result<void>> report({
    required String reporterId,
    required String reason,
    String? userId,
    String? messageId,
  }) async {
    await _db.delay();
    final target = messageId ?? userId;
    if (target == null || reason.trim().isEmpty || reason.length > 500) {
      return const Err(RuleFailure(RuleCode.notFound));
    }
    _db.reports.add((
      reporterId: reporterId,
      targetType: messageId != null ? 'message' : 'user',
      targetId: target,
      reason: reason.trim(),
    ));
    return const Ok(null);
  }
}

/// `post_offer_message()`: one step of an offer made outside a live, in the
/// thread of its buyer and seller. No notification: the offer sends its own.
/// Returns the conversation's id.
String postFakeOfferMessage(
  FakeBackend db,
  PriceOffer offer, {
  required String senderId,
  required OfferEvent event,
  required String messageId,
}) {
  final now = db.clock();
  final body = formatMillimes(offer.agreedMillimes);
  final conversation =
      (db.conversations.values
                  .where(
                    (c) =>
                        c.buyerId == offer.buyerId &&
                        c.sellerId == offer.sellerId,
                  )
                  .firstOrNull ??
              Conversation(
                id: 'c-${db.conversations.length + 1}',
                buyerId: offer.buyerId,
                sellerId: offer.sellerId,
                lastMessageAt: now,
              ))
          .copyWith(
            lastMessageAt: now,
            lastPreview: body,
            buyerReadAt: senderId == offer.buyerId ? now : null,
            sellerReadAt: senderId == offer.sellerId ? now : null,
          );
  db
    ..conversations[conversation.id] = conversation
    ..directMessages.add(
      DirectMessage(
        id: messageId,
        conversationId: conversation.id,
        senderId: senderId,
        body: body,
        createdAt: now,
        offerId: offer.id,
        offerEvent: event,
      ),
    );
  return conversation.id;
}
