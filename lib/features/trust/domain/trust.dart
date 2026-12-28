import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';

part 'trust.freezed.dart';

/// A buyer's standing (scope 4.5 and 12), worked out from their own orders
/// and the owner's override. Internal: only the person sees their own level,
/// and only as the limits it sets.
enum TrustLevel {
  /// No delivered order yet.
  newBuyer,
  good,

  /// One refused delivery or two unconfirmed orders: no limit yet.
  watch,

  /// Two refused deliveries, three unconfirmed orders, or the owner's
  /// decision: a lower reservation limit.
  restricted,

  /// The owner's decision: no buying, bidding or offers.
  blocked,
}

/// The owner's override, set by hand in the database.
enum RestrictionKind {
  /// Lifts an automatic restriction (after an appeal).
  none,
  limited,
  blocked,
}

@freezed
abstract class AccountRestriction with _$AccountRestriction {
  const factory AccountRestriction({
    required RestrictionKind kind,
    String? reason,
    DateTime? until,
  }) = _AccountRestriction;
}

/// The owner's numbers, the same defaults as `trust_settings`.
@freezed
abstract class TrustSettings with _$TrustSettings {
  const factory TrustSettings({
    @Default(10) int maxOpenReservations,
    @Default(2) int restrictedMaxOpenReservations,
    @Default(180) int historyDays,
  }) = _TrustSettings;
}

typedef BuyerHistory = ({int completed, int refused, int unconfirmed});

/// Counts over [TrustSettings.historyDays]: delivered or completed orders,
/// orders that were refused at the door (even if they moved on), and orders
/// the buyer never confirmed (expired).
BuyerHistory buyerHistory({
  required Iterable<Order> orders,
  required Iterable<OrderEvent> events,
  required DateTime now,
  TrustSettings settings = const TrustSettings(),
}) {
  final since = now.subtract(Duration(days: settings.historyDays));
  final recent = orders.where((o) => o.createdAt.isAfter(since)).toList();
  final refusedIds = {
    for (final e in events)
      if (e.status == OrderStatus.refused) e.orderId,
  };
  return (
    completed: recent
        .where(
          (o) =>
              o.status == OrderStatus.delivered ||
              o.status == OrderStatus.completed,
        )
        .length,
    refused: recent
        .where(
          (o) => refusedIds.contains(o.id) || o.status == OrderStatus.refused,
        )
        .length,
    unconfirmed: recent.where((o) => o.status == OrderStatus.expired).length,
  );
}

/// `buyer_level()` in SQL.
TrustLevel trustLevel(
  BuyerHistory history, {
  AccountRestriction? restriction,
  required DateTime now,
}) {
  final active =
      restriction == null ||
          restriction.until == null ||
          restriction.until!.isAfter(now)
      ? restriction?.kind
      : null;
  if (active == RestrictionKind.blocked) return TrustLevel.blocked;
  if (active == RestrictionKind.limited) return TrustLevel.restricted;
  if (history.refused >= 2 || history.unconfirmed >= 3) {
    return active == RestrictionKind.none
        ? TrustLevel.watch
        : TrustLevel.restricted;
  }
  if (history.refused >= 1 || history.unconfirmed >= 2) {
    return TrustLevel.watch;
  }
  if (history.completed == 0) return TrustLevel.newBuyer;
  return TrustLevel.good;
}

int reservationLimit(TrustLevel level, TrustSettings settings) =>
    switch (level) {
      TrustLevel.blocked => 0,
      TrustLevel.restricted => settings.restrictedMaxOpenReservations,
      _ => settings.maxOpenReservations,
    };

/// Purchases still waiting on the buyer or the seller: reserved or in line,
/// with no order yet or one that is open or awaiting the seller.
int openReservations(
  String buyerId, {
  required Iterable<Purchase> purchases,
  required Iterable<Order> orders,
}) {
  final settled = {
    for (final o in orders)
      if (o.buyerId == buyerId &&
          o.status != OrderStatus.open &&
          o.status != OrderStatus.awaitingSeller)
        o.liveId,
  };
  // Outside a live each purchase has its own order (ADR 0021).
  final settledOrders = {
    for (final o in orders)
      if (o.liveId == null &&
          o.status != OrderStatus.open &&
          o.status != OrderStatus.awaitingSeller)
        o.id,
  };
  return purchases
      .where(
        (p) =>
            p.buyerId == buyerId &&
            p.status != PurchaseStatus.released &&
            (p.liveId == null
                ? !settledOrders.contains(p.orderId)
                : !settled.contains(p.liveId)),
      )
      .length;
}

/// `check_reservation()`: null when one more reservation is fine.
RuleCode? checkReservation(TrustLevel level, int open, TrustSettings settings) {
  if (level == TrustLevel.blocked) return RuleCode.accountRestricted;
  if (open >= reservationLimit(level, settings)) {
    return RuleCode.reservationLimit;
  }
  return null;
}

enum AppealStatus { open, answered }

/// "My restriction is wrong" (scope 4.5): read by the owner.
@freezed
abstract class RestrictionAppeal with _$RestrictionAppeal {
  const factory RestrictionAppeal({
    required String id,
    required String userId,
    required String message,
    required AppealStatus status,
    required DateTime createdAt,
    String? answer,
  }) = _RestrictionAppeal;
}

/// 10 to 500 characters once trimmed.
bool isValidAppeal(String message) {
  final m = message.trim().length;
  return m >= 10 && m <= 500;
}

/// What the person sees about their own account (`my_trust()`).
@freezed
abstract class MyTrust with _$MyTrust {
  const factory MyTrust({
    required TrustLevel level,
    required int openReservations,
    required int reservationLimit,
    DateTime? restrictedUntil,
    AppealStatus? appealStatus,
  }) = _MyTrust;

  const MyTrust._();

  bool get isLimited =>
      level == TrustLevel.restricted || level == TrustLevel.blocked;
}
