import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/text/arabizi.dart';
import 'package:souk_live/features/orders/domain/order.dart';

/// The seller's status filter (scope 2.15), one chip per stage of work.
enum OrderStage {
  all,

  /// The buyer or the seller still has to confirm.
  toConfirm,

  /// Confirmed, to pack.
  toPrepare,
  onTheWay,
  delivered,

  /// Expired, cancelled, refused or returned.
  closed,

  /// With a buyer request being handled (P2-06), whatever the status.
  requests,
}

/// The stage an order in [status] is at.
OrderStage stageOf(OrderStatus status) => switch (status) {
  OrderStatus.open || OrderStatus.awaitingSeller => OrderStage.toConfirm,
  OrderStatus.confirmed ||
  OrderStatus.preparing ||
  OrderStatus.ready => OrderStage.toPrepare,
  OrderStatus.shipped ||
  OrderStatus.outForDelivery ||
  OrderStatus.deliveryFailed => OrderStage.onTheWay,
  OrderStatus.delivered || OrderStatus.completed => OrderStage.delivered,
  OrderStatus.expired ||
  OrderStatus.cancelled ||
  OrderStatus.refused ||
  OrderStatus.returning ||
  OrderStatus.returned => OrderStage.closed,
};

/// The seller's date filter, on when the order was made.
enum OrderPeriod { all, today, week, month }

/// The earliest order date [period] keeps, counted back from [now]; null
/// keeps everything.
DateTime? periodStart(OrderPeriod period, DateTime now) => switch (period) {
  OrderPeriod.all => null,
  OrderPeriod.today => DateTime(now.year, now.month, now.day),
  OrderPeriod.week => now.subtract(const Duration(days: 7)),
  OrderPeriod.month => now.subtract(const Duration(days: 30)),
};

/// True when [text] finds [o]: buyer name (Arabizi spellings agree), phone
/// (digits only, 3 or more), order number (`FRP-10001` or `10001`) or
/// product code (`#3`, or a plain number). Empty text finds everything.
bool matchesOrderSearch(OrderSummary o, String text) {
  final q = text.trim().toLowerCase();
  if (q.isEmpty) return true;
  if (q.startsWith('#')) {
    final code = int.tryParse(q.substring(1));
    return code != null && o.lines.any((l) => l.code == code);
  }
  final digits = q.replaceAll(RegExp(r'\D'), '');
  final number = q.replaceFirst(RegExp(r'^frp-?'), '');
  if (number.isNotEmpty && '${o.order.number}'.contains(number)) return true;
  if (digits.isNotEmpty && digits == q.replaceAll(RegExp(r'[\s+\-.]'), '')) {
    final code = int.tryParse(digits);
    if (o.lines.any((l) => l.code == code)) return true;
    final phones = [o.order.delivery?.phone, o.order.delivery?.secondPhone];
    if (digits.length >= 3 &&
        phones.any(
          (p) => p != null && p.replaceAll(RegExp(r'\D'), '').contains(digits),
        )) {
      return true;
    }
  }
  return normalizeArabizi(o.buyerName).contains(normalizeArabizi(q));
}

/// The orders [stage], [period] and [search] keep, in the same order.
List<OrderSummary> filterOrders(
  List<OrderSummary> orders, {
  required DateTime now,
  OrderStage stage = OrderStage.all,
  OrderPeriod period = OrderPeriod.all,
  String search = '',
}) {
  final from = periodStart(period, now);
  return [
    for (final o in orders)
      if ((stage == OrderStage.all ||
              (stage == OrderStage.requests
                  ? o.openRequest != null
                  : stageOf(o.order.status) == stage)) &&
          (from == null || !o.order.createdAt.isBefore(from)) &&
          matchesOrderSearch(o, search))
        o,
  ];
}

/// The orders as CSV (RFC 4180, comma separated, CRLF), one row per order,
/// for a spreadsheet (scope 2.15 "export orders to CSV or Excel"). Amounts in
/// dinars with 3 decimals; statuses by their stable names.
String ordersCsv(List<OrderSummary> orders) {
  String cell(Object? v) {
    final s = '${v ?? ''}';
    return RegExp(r'[",\r\n]').hasMatch(s) ? '"${s.replaceAll('"', '""')}"' : s;
  }

  String dt(int millimes) => formatMillimes(millimes).replaceAll(' DT', '');
  String date(DateTime d) =>
      '${d.year}-${_two(d.month)}-${_two(d.day)} ${_two(d.hour)}:${_two(d.minute)}';

  const header = [
    'order',
    'date',
    'status',
    'live',
    'buyer',
    'phone',
    'second_phone',
    'governorate',
    'delegation',
    'street',
    'items',
    'item_count',
    'subtotal_dt',
    'delivery_dt',
    'total_dt',
    'cash_status',
    'settlement',
  ];
  final rows = [
    header.join(','),
    for (final o in orders)
      [
        formatOrderNumber(o.order.number),
        date(o.order.createdAt),
        o.order.status.name,
        o.liveTitle,
        o.buyerName,
        o.order.delivery?.phone,
        o.order.delivery?.secondPhone,
        o.order.delivery?.governorate.name,
        o.order.delivery?.delegation,
        o.order.delivery?.street,
        o.lines.map((l) => '#${l.code} ${l.title}').join('; '),
        o.itemCount,
        dt(o.subtotalMillimes),
        o.order.deliveryFeeMillimes == null
            ? ''
            : dt(o.order.deliveryFeeMillimes!),
        dt(o.totalMillimes),
        o.order.cashStatus.name,
        o.order.settlementStatus.name,
      ].map(cell).join(','),
  ];
  return '${rows.join('\r\n')}\r\n';
}

String _two(int n) => n.toString().padLeft(2, '0');
