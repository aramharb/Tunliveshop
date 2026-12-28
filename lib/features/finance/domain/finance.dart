import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/orders/domain/order_request.dart';

part 'finance.freezed.dart';

enum ExpenseCategory { delivery, packaging, other }

/// A cost the seller writes down (P2-07): what the delivery company charged,
/// packaging and the rest. Bookkeeping only; no money moves in the app.
@freezed
abstract class Expense with _$Expense {
  const factory Expense({
    required String id,
    required String sellerId,
    required ExpenseCategory category,
    required int amountMillimes,

    /// The day it was paid (no time of day).
    required DateTime spentOn,
    String? note,
  }) = _Expense;
}

/// Largest single expense (100 000 DT).
const int maxExpenseMillimes = 100000000;

/// The seller's money over a range of orders (scope 2.17). Amounts in
/// millimes. Discounts stay 0 until discounts exist (P3-07).
@freezed
abstract class FinanceReport with _$FinanceReport {
  const factory FinanceReport({
    required int orderCount,

    /// Every order received, whatever became of it.
    required int totalOrderValue,

    /// Orders the seller confirmed.
    required int confirmedValue,

    /// Confirmed orders not delivered yet: revenue still to come.
    required int activeEstimate,

    /// Cash collected on delivery.
    required int deliveredRevenue,

    /// Of that, what the delivery companies collected.
    required int courierCollected,

    /// Collected by a delivery company, not handed over yet.
    required int awaitingSettlement,

    /// Handed over to the seller.
    required int settledCash,
    required int deliveryExpenses,
    required int otherExpenses,
    required int discounts,

    /// Refunds recorded on buyer requests (P2-06).
    required int refunds,
    required int cancelledValue,
    required int refusedValue,
    required int returnedValue,
  }) = _FinanceReport;

  const FinanceReport._();

  /// Delivered revenue less refunds, discounts and expenses.
  int get netRevenue =>
      deliveredRevenue - refunds - discounts - deliveryExpenses - otherExpenses;
}

const _confirmed = {
  OrderStatus.confirmed,
  OrderStatus.preparing,
  OrderStatus.ready,
  OrderStatus.shipped,
  OrderStatus.outForDelivery,
  OrderStatus.deliveryFailed,
  OrderStatus.delivered,
  OrderStatus.completed,
  OrderStatus.refused,
  OrderStatus.returning,
  OrderStatus.returned,
};

const _onTheWay = {
  OrderStatus.confirmed,
  OrderStatus.preparing,
  OrderStatus.ready,
  OrderStatus.shipped,
  OrderStatus.outForDelivery,
  OrderStatus.deliveryFailed,
};

/// True when [o] was made in [from, to) and, with [liveId], in that live
/// ([outsideLives]: in no live).
bool _inRange(OrderSummary o, DateTime? from, DateTime? to, String? liveId) =>
    (from == null || !o.order.createdAt.isBefore(from)) &&
    (to == null || o.order.createdAt.isBefore(to)) &&
    (liveId == null || o.order.liveKey == liveId);

/// Adds up [orders] made in [from, to) (one live with [liveId], those made
/// outside a live with [outsideLives], all of them when null) and the
/// [expenses] paid in the same range. Expenses belong to no live, so a live
/// filter leaves them out.
FinanceReport financeReport({
  required Iterable<OrderSummary> orders,
  Iterable<Expense> expenses = const [],
  DateTime? from,
  DateTime? to,
  String? liveId,
}) {
  var count = 0, total = 0, confirmed = 0, active = 0, delivered = 0;
  var courier = 0, awaiting = 0, settled = 0, refunds = 0;
  var cancelled = 0, refused = 0, returned = 0;
  for (final o in orders) {
    if (!_inRange(o, from, to, liveId)) continue;
    final order = o.order;
    final value = o.totalMillimes;
    final cash = order.cashCollectedMillimes ?? 0;
    count++;
    total += value;
    if (_confirmed.contains(order.status)) confirmed += value;
    if (_onTheWay.contains(order.status)) active += value;
    if (order.cashStatus == CashStatus.collected) {
      delivered += cash;
      if (order.cashCollectedBy == CashCollector.courier) courier += cash;
    }
    if (order.settlementStatus == SettlementStatus.awaiting) awaiting += cash;
    if (order.settlementStatus == SettlementStatus.settled) settled += cash;
    for (final r in o.requests) {
      if (r.status == RequestStatus.resolved) refunds += r.refundMillimes ?? 0;
    }
    switch (order.status) {
      case OrderStatus.cancelled:
        cancelled += value;
      case OrderStatus.refused:
        refused += value;
      case OrderStatus.returning || OrderStatus.returned:
        returned += value;
      default:
    }
  }
  var deliveryCost = 0, otherCost = 0;
  if (liveId == null) {
    for (final e in expenses) {
      if ((from != null && e.spentOn.isBefore(_day(from))) ||
          (to != null && !e.spentOn.isBefore(to))) {
        continue;
      }
      if (e.category == ExpenseCategory.delivery) {
        deliveryCost += e.amountMillimes;
      } else {
        otherCost += e.amountMillimes;
      }
    }
  }
  return FinanceReport(
    orderCount: count,
    totalOrderValue: total,
    confirmedValue: confirmed,
    activeEstimate: active,
    deliveredRevenue: delivered,
    courierCollected: courier,
    awaitingSettlement: awaiting,
    settledCash: settled,
    deliveryExpenses: deliveryCost,
    otherExpenses: otherCost,
    discounts: 0,
    refunds: refunds,
    cancelledValue: cancelled,
    refusedValue: refused,
    returnedValue: returned,
  );
}

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

/// The range of the dashboard's totals.
enum FinanceRange { today, week, month, year, all }

/// Where [range] starts, counted back from [now]; null for all time.
DateTime? financeRangeStart(FinanceRange range, DateTime now) =>
    switch (range) {
      FinanceRange.today => _day(now),
      FinanceRange.week => _day(now).subtract(const Duration(days: 6)),
      FinanceRange.month => DateTime(now.year, now.month),
      FinanceRange.year => DateTime(now.year),
      FinanceRange.all => null,
    };

/// The size of one bar of the statistics (scope 2.17 "daily, weekly,
/// monthly and yearly statistics").
enum FinanceStep { day, week, month, year }

/// One bar: orders made from [start] until the next bar.
@freezed
abstract class FinanceBucket with _$FinanceBucket {
  const factory FinanceBucket({
    required DateTime start,
    required int orderCount,
    required int orderValue,
    required int deliveredRevenue,
  }) = _FinanceBucket;
}

/// The last [count] steps up to [now], oldest first (weeks start on Monday).
List<FinanceBucket> financeSeries(
  Iterable<OrderSummary> orders,
  FinanceStep step,
  DateTime now, {
  int? count,
  String? liveId,
}) {
  final n =
      count ??
      switch (step) {
        FinanceStep.day => 7,
        FinanceStep.week => 8,
        FinanceStep.month => 12,
        FinanceStep.year => 3,
      };
  DateTime startOf(DateTime d) => switch (step) {
    FinanceStep.day => _day(d),
    FinanceStep.week => _day(d).subtract(Duration(days: d.weekday - 1)),
    FinanceStep.month => DateTime(d.year, d.month),
    FinanceStep.year => DateTime(d.year),
  };
  DateTime back(DateTime start, int i) => switch (step) {
    FinanceStep.day => DateTime(start.year, start.month, start.day - i),
    FinanceStep.week => DateTime(start.year, start.month, start.day - 7 * i),
    FinanceStep.month => DateTime(start.year, start.month - i),
    FinanceStep.year => DateTime(start.year - i),
  };
  final current = startOf(now);
  final starts = [for (var i = n - 1; i >= 0; i--) back(current, i)];
  return [
    for (final (i, start) in starts.indexed)
      () {
        final end = i + 1 < starts.length ? starts[i + 1] : back(current, -1);
        final r = financeReport(
          orders: orders,
          from: start,
          to: end,
          liveId: liveId,
        );
        return FinanceBucket(
          start: start,
          orderCount: r.orderCount,
          orderValue: r.totalOrderValue,
          deliveredRevenue: r.deliveredRevenue,
        );
      }(),
  ];
}

String _two(int n) => n.toString().padLeft(2, '0');
String _date(DateTime d) => '${d.year}-${_two(d.month)}-${_two(d.day)}';

/// The report, the bars and the expenses as CSV (RFC 4180, CRLF), amounts in
/// dinars with 3 decimals, for the accountant (scope 2.17 export).
String financeCsv({
  required FinanceReport report,
  required List<FinanceBucket> series,
  required List<Expense> expenses,
}) {
  String cell(Object? v) {
    final s = '${v ?? ''}';
    return RegExp(r'[",\r\n]').hasMatch(s) ? '"${s.replaceAll('"', '""')}"' : s;
  }

  String dt(int millimes) {
    final sign = millimes < 0 ? '-' : '';
    final m = millimes.abs();
    return '$sign${m ~/ 1000}.${(m % 1000).toString().padLeft(3, '0')}';
  }

  final totals = <String, int>{
    'orders_value': report.totalOrderValue,
    'confirmed_value': report.confirmedValue,
    'active_estimate': report.activeEstimate,
    'delivered_revenue': report.deliveredRevenue,
    'courier_collected': report.courierCollected,
    'awaiting_settlement': report.awaitingSettlement,
    'settled_cash': report.settledCash,
    'delivery_expenses': report.deliveryExpenses,
    'other_expenses': report.otherExpenses,
    'discounts': report.discounts,
    'refunds': report.refunds,
    'cancelled_value': report.cancelledValue,
    'refused_value': report.refusedValue,
    'returned_value': report.returnedValue,
    'net_revenue': report.netRevenue,
  };
  return [
    'metric,value_dt',
    'order_count,${report.orderCount}',
    for (final e in totals.entries) '${e.key},${dt(e.value)}',
    '',
    'period_start,order_count,orders_value_dt,delivered_revenue_dt',
    for (final b in series)
      '${_date(b.start)},${b.orderCount},${dt(b.orderValue)},'
          '${dt(b.deliveredRevenue)}',
    '',
    'expense_date,category,amount_dt,note',
    for (final e in expenses)
      '${_date(e.spentOn)},${e.category.name},${dt(e.amountMillimes)},'
          '${cell(e.note)}',
  ].join('\r\n');
}
