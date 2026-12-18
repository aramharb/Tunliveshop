import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_notification.freezed.dart';

/// What happened (P2-10, scope 3.15). The server writes one row per event;
/// the app writes the text from the kind and [AppNotification.data].
enum NotificationKind {
  followedLive,

  /// A followed seller planned a live (owner, 17 Dec 2026).
  liveScheduled,

  /// A live you follow or saved starts in an hour.
  liveReminder,
  purchaseConfirmed,
  outbid,
  auctionWon,
  orderUpdate,
  requestUpdate,
  lowStock,
  applicationReviewed,
  reviewReceived,
  messageReceived,
  offerReceived,
  offerAnswered,
  loyaltyReward,

  /// Seller: a buyer pressed Buy Now on one of their products, with the
  /// buyer's name and phone so the seller can call or write to them.
  buyRequest,
}

/// The switches on the preferences screen.
enum NotificationGroup { lives, auctions, orders, selling, messages }

NotificationGroup groupOf(NotificationKind kind) => switch (kind) {
  NotificationKind.followedLive ||
  NotificationKind.liveScheduled ||
  NotificationKind.liveReminder => NotificationGroup.lives,
  NotificationKind.messageReceived => NotificationGroup.messages,
  NotificationKind.outbid ||
  NotificationKind.auctionWon => NotificationGroup.auctions,
  NotificationKind.lowStock ||
  NotificationKind.applicationReviewed ||
  NotificationKind.reviewReceived ||
  NotificationKind.offerReceived ||
  NotificationKind.buyRequest => NotificationGroup.selling,
  NotificationKind.purchaseConfirmed ||
  NotificationKind.orderUpdate ||
  NotificationKind.requestUpdate ||
  NotificationKind.offerAnswered ||
  NotificationKind.loyaltyReward => NotificationGroup.orders,
};

@freezed
abstract class AppNotification with _$AppNotification {
  const factory AppNotification({
    required String id,
    required String userId,
    required NotificationKind kind,
    required DateTime createdAt,

    /// Ids and values for the text and the tap: `live_id`, `order_id`,
    /// `number`, `status`, `amount_millimes`, `title`…
    @Default(<String, Object?>{}) Map<String, Object?> data,
    DateTime? readAt,
  }) = _AppNotification;

  const AppNotification._();

  bool get isRead => readAt != null;
}

/// What a person wants to hear about. Everything is on by default.
@freezed
abstract class NotificationPrefs with _$NotificationPrefs {
  const factory NotificationPrefs({
    @Default(true) bool lives,
    @Default(true) bool auctions,
    @Default(true) bool orders,
    @Default(true) bool selling,
    @Default(true) bool messages,
  }) = _NotificationPrefs;

  const NotificationPrefs._();

  bool allows(NotificationKind kind) => isOn(groupOf(kind));

  bool isOn(NotificationGroup group) => switch (group) {
    NotificationGroup.lives => lives,
    NotificationGroup.auctions => auctions,
    NotificationGroup.orders => orders,
    NotificationGroup.selling => selling,
    NotificationGroup.messages => messages,
  };

  NotificationPrefs set(NotificationGroup group, {required bool on}) =>
      switch (group) {
        NotificationGroup.lives => copyWith(lives: on),
        NotificationGroup.auctions => copyWith(auctions: on),
        NotificationGroup.orders => copyWith(orders: on),
        NotificationGroup.selling => copyWith(selling: on),
        NotificationGroup.messages => copyWith(messages: on),
      };
}
