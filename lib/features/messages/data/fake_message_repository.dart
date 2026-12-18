import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/messages/data/message_repository.dart';
import 'package:souk_live/features/messages/domain/direct_message.dart';
import 'package:souk_live/features/notifications/domain/app_notification.dart';
import 'package:souk_live/features/trust/data/fake_trust_repository.dart';

/// Mock-mode messages, with the rules of `send_message`.
class FakeMessageRepository implements MessageRepository {
  FakeMessageRepository(this._db);

  final FakeBackend _db;

  Conversation? _between(String a, String b) => _db.conversations.values
      .where(
        (c) =>
            (c.buyerId == a && c.sellerId == b) ||
            (c.buyerId == b && c.sellerId == a),
      )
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
        final c = _between(userId, otherId);
        if (c == null) return const <DirectMessage>[];
        return _db.directMessages
            .where((m) => m.conversationId == c.id)
            .toList();
      });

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

    final String buyerId;
    final String sellerId;
    if (_db.shops.containsKey(to)) {
      (buyerId, sellerId) = (senderId, to);
    } else if (_db.shops.containsKey(senderId)) {
      (buyerId, sellerId) = (to, senderId);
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
    } else {
      return const Err(RuleFailure(RuleCode.notFound));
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
    final c = _between(userId, otherId);
    if (c == null) return const Ok(null);
    if (!c.unreadFor(userId)) return const Ok(null);
    final now = _db.clock();
    _db
      ..conversations[c.id] = userId == c.buyerId
          ? c.copyWith(buyerReadAt: now)
          : c.copyWith(sellerReadAt: now)
      ..notify();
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
