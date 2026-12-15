import 'dart:convert';

import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:souk_live/features/auctions/domain/auction.dart';
import 'package:souk_live/features/chat/domain/chat_message.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';

part 'live_sync.freezed.dart';

/// Price and quantity of one product in the live, as everyone sees them.
@freezed
abstract class ItemTick with _$ItemTick {
  const factory ItemTick({required int priceMillimes, required int stock}) =
      _ItemTick;
}

/// What a phone shows of a live: the product on show, prices and quantities,
/// the auction, the purchases, the viewer count and the chat (scope 4.2).
///
/// It starts from a server snapshot and moves with events from the live's
/// data channel. [seenAt] keeps the server time of the last change applied
/// to each part, so an old or repeated event never undoes a newer one.
@freezed
abstract class LiveState with _$LiveState {
  const factory LiveState({
    required String liveId,

    /// Server time of the snapshot.
    required DateTime asOf,
    String? pinnedItemId,
    @Default(<String, ItemTick>{}) Map<String, ItemTick> items,
    Auction? auction,
    @Default(<String, Purchase>{}) Map<String, Purchase> purchases,
    @Default(0) int viewerCount,
    @Default(<ChatMessage>[]) List<ChatMessage> chat,
    @Default(<String, DateTime>{}) Map<String, DateTime> seenAt,

    /// True while the connection is down or a new snapshot is on its way:
    /// what is shown may be behind.
    @Default(false) bool stale,
  }) = _LiveState;
}

/// One change sent over the live's data channel. [at] is the server time of
/// the change. Every event carries the whole new value (not a difference),
/// so applying it twice is harmless.
@freezed
sealed class LiveEvent with _$LiveEvent {
  const factory LiveEvent.pinned({required DateTime at, String? itemId}) =
      PinnedEvent;
  const factory LiveEvent.item({
    required DateTime at,
    required String itemId,
    required int priceMillimes,
    required int stock,
  }) = ItemEvent;
  const factory LiveEvent.auction({
    required DateTime at,
    required Auction auction,
  }) = AuctionEvent;
  const factory LiveEvent.purchase({
    required DateTime at,
    required Purchase purchase,
  }) = PurchaseEvent;
  const factory LiveEvent.viewers({required DateTime at, required int count}) =
      ViewersEvent;
  const factory LiveEvent.chat({
    required DateTime at,
    required ChatMessage message,
  }) = ChatEvent;

  /// Not stored in the state: it only drives the floating animation.
  const factory LiveEvent.reaction({
    required DateTime at,
    required Reaction reaction,
  }) = ReactionSent;
}

/// The part of [LiveState] an event changes, for [LiveState.seenAt].
String? _partOf(LiveEvent e) => switch (e) {
  PinnedEvent() => 'pinned',
  ItemEvent(:final itemId) => 'item:$itemId',
  AuctionEvent() => 'auction',
  PurchaseEvent(:final purchase) => 'purchase:${purchase.id}',
  ViewersEvent() => 'viewers',
  ChatEvent() || ReactionSent() => null,
};

/// Applies [e] unless the state already holds a newer value of that part.
LiveState applyLiveEvent(LiveState s, LiveEvent e) {
  final part = _partOf(e);
  if (part != null) {
    final seen = s.seenAt[part] ?? s.asOf;
    if (e.at.isBefore(seen)) return s;
  }
  final seenAt = part == null ? s.seenAt : {...s.seenAt, part: e.at};
  return switch (e) {
    PinnedEvent(:final itemId) => s.copyWith(
      pinnedItemId: itemId,
      seenAt: seenAt,
    ),
    ItemEvent(:final itemId, :final priceMillimes, :final stock) => s.copyWith(
      items: {
        ...s.items,
        itemId: ItemTick(priceMillimes: priceMillimes, stock: stock),
      },
      seenAt: seenAt,
    ),
    AuctionEvent(:final auction) =>
      _olderAuction(s.auction, auction)
          ? s
          : s.copyWith(auction: auction, seenAt: seenAt),
    PurchaseEvent(:final purchase) => s.copyWith(
      purchases: {...s.purchases, purchase.id: purchase},
      seenAt: seenAt,
    ),
    ViewersEvent(:final count) => s.copyWith(
      viewerCount: count,
      seenAt: seenAt,
    ),
    ChatEvent(:final message) => s.copyWith(
      chat: chatLines(
        {for (final m in s.chat) m.id: m, message.id: message}.values,
      ),
    ),
    ReactionSent() => s,
  };
}

/// An event about an auction that started before the one shown is late.
bool _olderAuction(Auction? shown, Auction incoming) =>
    shown != null &&
    shown.id != incoming.id &&
    incoming.startedAt.isBefore(shown.startedAt);

/// The events that turn [before] into [after], stamped [after.asOf]. Used by
/// mock mode to play the server, and handy to check a resync in tests.
List<LiveEvent> diffLiveState(LiveState before, LiveState after) {
  final at = after.asOf;
  return [
    if (before.pinnedItemId != after.pinnedItemId)
      LiveEvent.pinned(at: at, itemId: after.pinnedItemId),
    for (final MapEntry(:key, :value) in after.items.entries)
      if (before.items[key] != value)
        LiveEvent.item(
          at: at,
          itemId: key,
          priceMillimes: value.priceMillimes,
          stock: value.stock,
        ),
    if (after.auction case final a? when a != before.auction)
      LiveEvent.auction(at: at, auction: a),
    for (final p in after.purchases.values)
      if (before.purchases[p.id] != p) LiveEvent.purchase(at: at, purchase: p),
    if (before.viewerCount != after.viewerCount)
      LiveEvent.viewers(at: at, count: after.viewerCount),
    for (final m in after.chat)
      if (!before.chat.any((old) => old.id == m.id))
        LiveEvent.chat(at: at, message: m),
  ];
}

/// Data channel topics and JSON payloads, shared with the Edge Functions
/// (supabase/functions/_shared/live_events.ts).
abstract final class LiveEventCodec {
  static const pinned = 'item.pinned';
  static const item = 'item.updated';
  static const auction = 'auction.state';
  static const purchase = 'purchase.state';
  static const viewers = 'live.viewers';
  static const chat = 'chat.message';
  static const reaction = 'reaction';

  static String topicOf(LiveEvent e) => switch (e) {
    PinnedEvent() => pinned,
    ItemEvent() => item,
    AuctionEvent() => auction,
    PurchaseEvent() => purchase,
    ViewersEvent() => viewers,
    ChatEvent() => chat,
    ReactionSent() => reaction,
  };

  static List<int> encode(LiveEvent e) => utf8.encode(
    jsonEncode({
      'at': e.at.toUtc().toIso8601String(),
      ...switch (e) {
        PinnedEvent(:final itemId) => {'itemId': itemId},
        ItemEvent(:final itemId, :final priceMillimes, :final stock) => {
          'itemId': itemId,
          'priceMillimes': priceMillimes,
          'stock': stock,
        },
        AuctionEvent(:final auction) => _auctionToJson(auction),
        PurchaseEvent(:final purchase) => purchase.toJson(),
        ViewersEvent(:final count) => {'count': count},
        ChatEvent(:final message) => _chatToJson(message),
        ReactionSent(:final reaction) => {'type': reaction.name},
      },
    }),
  );

  /// Null for an unknown topic or a payload that does not parse: a bad
  /// packet is skipped, never shown.
  static LiveEvent? decode(String? topic, List<int> payload) {
    try {
      final j = jsonDecode(utf8.decode(payload)) as Map<String, dynamic>;
      final at = DateTime.parse(j['at'] as String);
      return switch (topic) {
        pinned => LiveEvent.pinned(at: at, itemId: j['itemId'] as String?),
        item => LiveEvent.item(
          at: at,
          itemId: j['itemId'] as String,
          priceMillimes: j['priceMillimes'] as int,
          stock: j['stock'] as int,
        ),
        auction => LiveEvent.auction(at: at, auction: _auctionFromJson(j)),
        purchase => LiveEvent.purchase(at: at, purchase: Purchase.fromJson(j)),
        viewers => LiveEvent.viewers(at: at, count: j['count'] as int),
        chat => LiveEvent.chat(at: at, message: _chatFromJson(j)),
        reaction => LiveEvent.reaction(
          at: at,
          reaction: Reaction.values.byName(j['type'] as String),
        ),
        _ => null,
      };
    } on Object {
      return null;
    }
  }

  /// Reads what the SQL function `live_snapshot()` returns.
  static LiveState snapshotFromJson(Map<String, dynamic> j) {
    final items = (j['items'] as Map<String, dynamic>? ?? const {}).map(
      (id, v) => MapEntry(
        id,
        ItemTick(
          priceMillimes: (v as Map<String, dynamic>)['priceMillimes'] as int,
          stock: v['stock'] as int,
        ),
      ),
    );
    final purchases = [
      for (final p in j['purchases'] as List<dynamic>? ?? const [])
        Purchase.fromJson(p as Map<String, dynamic>),
    ];
    return LiveState(
      liveId: j['liveId'] as String,
      asOf: DateTime.parse(j['asOf'] as String),
      pinnedItemId: j['pinnedItemId'] as String?,
      viewerCount: j['viewerCount'] as int? ?? 0,
      items: items,
      auction: switch (j['auction']) {
        final Map<String, dynamic> a => _auctionFromJson(a),
        _ => null,
      },
      purchases: {for (final p in purchases) p.id: p},
      chat: [
        for (final m in j['chat'] as List<dynamic>? ?? const [])
          _chatFromJson(m as Map<String, dynamic>),
      ],
    );
  }

  static Map<String, Object?> _auctionToJson(Auction a) => {
    'id': a.id,
    'liveId': a.liveId,
    'itemId': a.itemId,
    'sellerId': a.sellerId,
    'startPriceMillimes': a.startPriceMillimes,
    'minIncrementMillimes': a.minIncrementMillimes,
    'mode': a.mode.name,
    'startedAt': a.startedAt.toUtc().toIso8601String(),
    'endsAt': a.endsAt.toUtc().toIso8601String(),
    'status': a.status.name,
    'highestBidMillimes': a.highestBidMillimes,
    'highestBidderId': a.highestBidderId,
    'bidderCount': a.bidderCount,
    'winnerPurchaseId': a.winnerPurchaseId,
  };

  static Auction _auctionFromJson(Map<String, dynamic> j) => Auction(
    id: j['id'] as String,
    liveId: j['liveId'] as String,
    itemId: j['itemId'] as String,
    sellerId: j['sellerId'] as String,
    startPriceMillimes: j['startPriceMillimes'] as int,
    minIncrementMillimes: j['minIncrementMillimes'] as int,
    mode: AuctionMode.values.byName(j['mode'] as String),
    startedAt: DateTime.parse(j['startedAt'] as String),
    endsAt: DateTime.parse(j['endsAt'] as String),
    status: AuctionStatus.values.byName(j['status'] as String),
    highestBidMillimes: j['highestBidMillimes'] as int?,
    highestBidderId: j['highestBidderId'] as String?,
    bidderCount: j['bidderCount'] as int? ?? 0,
    winnerPurchaseId: j['winnerPurchaseId'] as String?,
  );

  static Map<String, Object?> _chatToJson(ChatMessage m) => {
    'id': m.id,
    'liveId': m.liveId,
    'authorId': m.authorId,
    'authorName': m.authorName,
    'kind': m.kind.name,
    'body': m.body,
    'itemId': m.itemId,
    'itemCode': m.itemCode,
    'amountMillimes': m.amountMillimes,
    'createdAt': m.createdAt.toUtc().toIso8601String(),
  };

  static ChatMessage _chatFromJson(Map<String, dynamic> j) => ChatMessage(
    id: j['id'] as String,
    liveId: j['liveId'] as String,
    authorId: j['authorId'] as String,
    authorName: j['authorName'] as String? ?? '',
    kind: ChatKind.values.byName(j['kind'] as String),
    body: j['body'] as String? ?? '',
    itemId: j['itemId'] as String?,
    itemCode: j['itemCode'] as int?,
    amountMillimes: j['amountMillimes'] as int?,
    createdAt: DateTime.parse(j['createdAt'] as String),
  );
}
