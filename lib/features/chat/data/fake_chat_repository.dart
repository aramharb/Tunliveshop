import 'package:souk_live/features/audience/data/fake_audience_repository.dart';
import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/auctions/domain/auction.dart';
import 'package:souk_live/features/chat/data/chat_repository.dart';
import 'package:souk_live/features/chat/domain/chat_message.dart';
import 'package:souk_live/features/live/domain/live_session.dart';

/// Mock-mode chat with the same rules as the SQL. Sale events are read from
/// the purchases, bids and auctions, as the server's triggers write them.
class FakeChatRepository implements ChatRepository {
  FakeChatRepository(this._db);

  final FakeBackend _db;

  @override
  Future<Result<ChatMessage>> sendComment({
    required String messageId,
    required String liveId,
    required String authorId,
    required String text,
  }) async {
    await _db.delay();
    if (_db.chat[messageId] case final existing?) return Ok(existing);
    final live = _db.lives[liveId];
    if (live == null) return const Err(RuleFailure(RuleCode.notFound));
    if (live.status != LiveStatus.live) {
      return const Err(RuleFailure(RuleCode.liveNotOn));
    }
    final checked = validateComment(text);
    if (checked case Err(:final failure)) return Err(failure);
    final body = (checked as Ok<String>).value;
    if (fakeCommentRefusal(_db, live, authorId, body) case final code?) {
      return Err(RuleFailure(code));
    }
    final message = ChatMessage(
      id: messageId,
      liveId: liveId,
      authorId: authorId,
      authorName: _name(authorId),
      kind: authorId == live.sellerId ? ChatKind.seller : ChatKind.comment,
      body: body,
      createdAt: _db.clock(),
    );
    _db
      ..chat[messageId] = message
      ..notify();
    return Ok(message);
  }

  @override
  Future<Result<void>> pinMessage({
    required String callerId,
    required String liveId,
    required String? messageId,
  }) async {
    await _db.delay();
    final live = _db.lives[liveId];
    if (live == null) return const Err(RuleFailure(RuleCode.notFound));
    if (live.sellerId != callerId) {
      return const Err(RuleFailure(RuleCode.notOwner));
    }
    if (messageId == null) {
      _db
        ..pinnedMessages.remove(liveId)
        ..notify();
      return const Ok(null);
    }
    final message = _db.chat[messageId];
    if (message == null || message.liveId != liveId) {
      return const Err(RuleFailure(RuleCode.notFound));
    }
    if (!message.isTyped) {
      return const Err(RuleFailure(RuleCode.notPinnableMessage));
    }
    _db
      ..pinnedMessages[liveId] = messageId
      ..notify();
    return const Ok(null);
  }

  @override
  Future<Result<void>> react({
    required String liveId,
    required String userId,
    required Reaction reaction,
    int count = 1,
  }) async {
    final live = _db.lives[liveId];
    if (live == null) return const Err(RuleFailure(RuleCode.notFound));
    if (live.status != LiveStatus.live) {
      return const Err(RuleFailure(RuleCode.liveNotOn));
    }
    final added = count.clamp(1, 20);
    final total = (_db.reactions[liveId] ?? 0) + added;
    final recent = [
      ...?_db.recentReactions[liveId],
      for (var i = added - 1; i >= 0; i--)
        ReactionEvent(seq: total - i, reaction: reaction),
    ];
    _db
      ..reactions[liveId] = total
      ..recentReactions[liveId] = recent.length <= recentReactionWindow
          ? recent
          : recent.sublist(recent.length - recentReactionWindow)
      ..notify();
    return const Ok(null);
  }

  @override
  Stream<LiveChat> watchChat(String liveId) => _db.watch(() => read(liveId));

  /// The chat as it stands, without waiting.
  LiveChat read(String liveId) {
    final typed = _db.chat.values.where((m) => m.liveId == liveId);
    final purchases = _db.purchases.values
        .where((p) => p.liveId == liveId)
        .map(
          (p) => ChatMessage(
            id: 'p-${p.id}',
            liveId: liveId,
            authorId: p.buyerId,
            authorName: _name(p.buyerId),
            kind: p.auctionId == null ? ChatKind.purchase : ChatKind.auctionWon,
            itemId: p.itemId,
            itemCode: _db.items[p.itemId]?.code,
            amountMillimes: p.auctionId == null ? null : p.priceMillimes,
            createdAt: p.createdAt,
          ),
        );
    final auctionIds = {
      for (final a in _db.auctions.values)
        if (a.liveId == liveId) a.id,
    };
    final bids = _db.bids.values
        .where((b) => auctionIds.contains(b.auctionId))
        .map((Bid b) {
          final itemId = _db.auctions[b.auctionId]?.itemId;
          return ChatMessage(
            id: 'b-${b.id}',
            liveId: liveId,
            authorId: b.bidderId,
            authorName: _name(b.bidderId),
            kind: ChatKind.bid,
            itemId: itemId,
            itemCode: _db.items[itemId]?.code,
            amountMillimes: b.amountMillimes,
            createdAt: b.createdAt,
          );
        });
    final pinnedId = _db.pinnedMessages[liveId];
    return LiveChat(
      messages: chatLines([...typed, ...purchases, ...bids]),
      pinned: pinnedId == null ? null : _db.chat[pinnedId],
      reactionCount: _db.reactions[liveId] ?? 0,
      recentReactions: _db.recentReactions[liveId] ?? const [],
    );
  }

  String _name(String userId) => _db.users[userId]?.displayName ?? '';
}
