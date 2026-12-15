import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/finance/data/fake_finance_repository.dart';
import 'package:souk_live/features/finance/domain/finance.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/orders/domain/order_request.dart';

import 'profile_test.dart' show failsWith;

/// P2-07: the seller's money dashboard.
void main() {
  // Empty lines: the order's value is its delivery fee.
  OrderSummary s(
    String id,
    OrderStatus status,
    int value, {
    DateTime? at,
    String live = 'l1',
    CashCollector? by,
    SettlementStatus settle = SettlementStatus.none,
    int? refund,
  }) => OrderSummary(
    order: Order(
      id: id,
      number: 1,
      liveId: live,
      sellerId: 's',
      buyerId: 'b',
      createdAt: at ?? DateTime(2026, 12, 10, 12),
      status: status,
      deliveryFeeMillimes: value,
      cashStatus: by == null ? CashStatus.none : CashStatus.collected,
      cashCollectedMillimes: by == null ? null : value,
      cashCollectedBy: by,
      settlementStatus: settle,
    ),
    lines: const [],
    buyerName: 'b',
    liveTitle: live,
    requests: [
      if (refund != null)
        OrderRequest(
          id: 'r-$id',
          orderId: id,
          buyerId: 'b',
          sellerId: 's',
          kind: RequestKind.report,
          reason: RequestReason.damaged,
          details: 'x',
          createdAt: DateTime(2026, 12, 11),
          updatedAt: DateTime(2026, 12, 11),
          status: RequestStatus.resolved,
          refundMillimes: refund,
        ),
    ],
  );

  Expense ex(ExpenseCategory c, int amount, DateTime day) => Expense(
    id: '$c$amount',
    sellerId: 's',
    category: c,
    amountMillimes: amount,
    spentOn: day,
  );

  final orders = [
    s('open', OrderStatus.open, 10000),
    s('conf', OrderStatus.confirmed, 20000),
    s('ship', OrderStatus.shipped, 30000, live: 'l2'),
    s(
      'deliv',
      OrderStatus.delivered,
      40000,
      by: CashCollector.courier,
      settle: SettlementStatus.awaiting,
    ),
    s(
      'done',
      OrderStatus.completed,
      50000,
      by: CashCollector.seller,
      settle: SettlementStatus.settled,
      refund: 5000,
    ),
    s('canc', OrderStatus.cancelled, 6000),
    s('ref', OrderStatus.refused, 7000),
    s('ret', OrderStatus.returning, 8000),
    s(
      'old',
      OrderStatus.delivered,
      90000,
      at: DateTime(2025, 3, 1),
      by: CashCollector.seller,
    ),
  ];
  final expenses = [
    ex(ExpenseCategory.delivery, 3000, DateTime(2026, 12, 9)),
    ex(ExpenseCategory.packaging, 1000, DateTime(2026, 12, 9)),
    ex(ExpenseCategory.other, 500, DateTime(2025, 1, 1)),
  ];

  group('financeReport', () {
    test('adds every figure of the range', () {
      final r = financeReport(
        orders: orders,
        expenses: expenses,
        from: DateTime(2026, 12),
      );
      expect(r.orderCount, 8);
      expect(r.totalOrderValue, 171000);
      // confirmed, shipped, delivered, completed, refused, returning
      expect(r.confirmedValue, 20000 + 30000 + 40000 + 50000 + 7000 + 8000);
      expect(r.activeEstimate, 50000);
      expect(r.deliveredRevenue, 90000);
      expect(r.courierCollected, 40000);
      expect(r.awaitingSettlement, 40000);
      expect(r.settledCash, 50000);
      expect(r.refunds, 5000);
      expect(r.cancelledValue, 6000);
      expect(r.refusedValue, 7000);
      expect(r.returnedValue, 8000);
      expect(r.deliveryExpenses, 3000);
      expect(r.otherExpenses, 1000);
      expect(r.discounts, 0);
      expect(r.netRevenue, 90000 - 5000 - 3000 - 1000);
    });

    test('all time counts old orders and expenses', () {
      final r = financeReport(orders: orders, expenses: expenses);
      expect(r.orderCount, 9);
      expect(r.deliveredRevenue, 180000);
      expect(r.otherExpenses, 1500);
    });

    test('one live leaves expenses out', () {
      final r = financeReport(orders: orders, expenses: expenses, liveId: 'l2');
      expect(r.orderCount, 1);
      expect(r.totalOrderValue, 30000);
      expect(r.deliveryExpenses, 0);
      expect(r.otherExpenses, 0);
    });

    test('an expense on the first day of the range counts', () {
      final r = financeReport(
        orders: const [],
        expenses: expenses,
        from: DateTime(2026, 12, 9, 15),
      );
      expect(r.deliveryExpenses, 3000);
    });
  });

  group('financeRangeStart', () {
    final now = DateTime(2026, 12, 15, 18);
    test('counts back from now', () {
      expect(
        financeRangeStart(FinanceRange.today, now),
        DateTime(2026, 12, 15),
      );
      expect(financeRangeStart(FinanceRange.week, now), DateTime(2026, 12, 9));
      expect(financeRangeStart(FinanceRange.month, now), DateTime(2026, 12));
      expect(financeRangeStart(FinanceRange.year, now), DateTime(2026));
      expect(financeRangeStart(FinanceRange.all, now), isNull);
    });
  });

  group('financeSeries', () {
    final now = DateTime(2026, 12, 15, 18); // a Tuesday

    test('days: the last 7, oldest first', () {
      final days = financeSeries(orders, FinanceStep.day, now);
      expect(days, hasLength(7));
      expect(days.first.start, DateTime(2026, 12, 9));
      expect(days.last.start, DateTime(2026, 12, 15));
      final tenth = days.firstWhere((b) => b.start == DateTime(2026, 12, 10));
      expect(tenth.orderCount, 8);
      expect(tenth.deliveredRevenue, 90000);
    });

    test('weeks start on Monday', () {
      final weeks = financeSeries(orders, FinanceStep.week, now);
      expect(weeks, hasLength(8));
      expect(weeks.last.start, DateTime(2026, 12, 14));
      expect(weeks[weeks.length - 2].orderCount, 8);
    });

    test('months and years', () {
      final months = financeSeries(orders, FinanceStep.month, now);
      expect(months.first.start, DateTime(2026));
      expect(months.last.orderValue, 171000);
      final years = financeSeries(orders, FinanceStep.year, now);
      expect(years.map((b) => b.start.year), [2024, 2025, 2026]);
      expect(years[1].orderCount, 1);
    });

    test('a live filter', () {
      final weeks = financeSeries(orders, FinanceStep.month, now, liveId: 'l2');
      expect(weeks.last.orderValue, 30000);
    });
  });

  test('financeCsv: totals, bars and expenses in dinars', () {
    final csv = financeCsv(
      report: financeReport(orders: orders, expenses: expenses),
      series: financeSeries(orders, FinanceStep.year, DateTime(2026, 12, 15)),
      expenses: [
        ex(
          ExpenseCategory.other,
          1500,
          DateTime(2026, 12, 2),
        ).copyWith(note: 'scotch, "gros"'),
      ],
    );
    final rows = csv.split('\r\n');
    expect(rows.first, 'metric,value_dt');
    expect(rows, contains('order_count,9'));
    expect(rows, contains('delivered_revenue,180.000'));
    expect(rows, contains('2025-01-01,1,90.000,90.000'));
    expect(rows.last, '2026-12-02,other,1.500,"scotch, ""gros"""');
  });

  group('FakeFinanceRepository', () {
    late FakeBackend db;
    late FakeFinanceRepository repo;
    setUp(() {
      db = FakeBackend(latency: Duration.zero);
      repo = FakeFinanceRepository(db);
    });

    test('adds, lists newest first and deletes', () async {
      final a = await repo.addExpense(
        sellerId: 's1',
        category: ExpenseCategory.delivery,
        amountMillimes: 7000,
        spentOn: DateTime(2026, 12, 1, 15),
        note: '  Aramex ',
      );
      final b = await repo.addExpense(
        sellerId: 's1',
        category: ExpenseCategory.packaging,
        amountMillimes: 2000,
        spentOn: DateTime(2026, 12, 5),
      );
      final first = (a as Ok<Expense>).value;
      expect(first.spentOn, DateTime(2026, 12));
      expect(first.note, 'Aramex');
      final list = await repo.watchExpenses('s1').first;
      expect(list.map((e) => e.id), [(b as Ok<Expense>).value.id, first.id]);
      expect(await repo.watchExpenses('s2').first, isEmpty);

      expect(
        await repo.deleteExpense(expenseId: first.id, sellerId: 's2'),
        failsWith(RuleCode.notFound),
      );
      expect(
        await repo.deleteExpense(expenseId: first.id, sellerId: 's1'),
        isA<Ok<void>>(),
      );
      expect(await repo.watchExpenses('s1').first, hasLength(1));
    });

    test('checks the amount and the note', () async {
      for (final (amount, note) in [
        (0, null),
        (maxExpenseMillimes + 1, null),
        (1000, 'x' * 201),
      ]) {
        expect(
          await repo.addExpense(
            sellerId: 's1',
            category: ExpenseCategory.other,
            amountMillimes: amount,
            spentOn: DateTime(2026),
            note: note,
          ),
          failsWith(RuleCode.invalidRequest),
        );
      }
    });
  });
}
