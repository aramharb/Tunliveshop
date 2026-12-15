import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/share/share_service.dart';
import 'package:souk_live/features/orders/data/fake_order_repository.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';

import '../support/pump_app.dart';
import '../support/recording_share.dart';

/// P2-07: the seller reads their money, writes down an expense and exports
/// the report.
void main() {
  testWidgets('money dashboard with an expense and a CSV', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    db.lives['l9'] = db.lives['l1']!.copyWith(id: 'l9', sellerId: 's1');
    await FakePurchaseRepository(db)
        .buyNow(purchaseId: 'p1', liveId: 'l9', itemId: 's1-1', buyerId: 'b1');
    final repo = FakeOrderRepository(db);
    final id = (await repo.watchBuyerOrders('b1').first).single.order.id;
    await repo.checkout(orderId: id, buyerId: 'b1', addressId: 'a-b1-1');
    await repo.confirmOrder(orderId: id, sellerId: 's1');
    for (final to in [
      OrderStatus.preparing,
      OrderStatus.ready,
      OrderStatus.shipped,
      OrderStatus.outForDelivery,
    ]) {
      await repo.advanceOrder(orderId: id, sellerId: 's1', to: to);
    }
    await repo.advanceOrder(
      orderId: id,
      sellerId: 's1',
      to: OrderStatus.delivered,
      cashMillimes: 120000,
      collectedBy: CashCollector.courier,
    );

    final share = RecordingShare();
    await pumpApp(
      tester,
      db,
      signInAsSeller: true,
      overrides: [shareServiceProvider.overrideWithValue(share)],
    );
    await tester.tap(find.byKey(const Key('finance')));
    await tester.pumpAndSettle();

    Finder value(String name) => find.descendant(
      of: find.byKey(Key('fin-$name')),
      matching: find.byType(Text),
    );
    expect(value('delivered').last, findsOneWidget);
    expect(tester.widget<Text>(value('delivered').last).data, '120.000 DT');
    expect(tester.widget<Text>(value('courier').last).data, '120.000 DT');
    expect(tester.widget<Text>(value('net').last).data, '120.000 DT');
    await scrollTo(tester, find.byKey(const Key('financeExpensesEmpty')));
    expect(find.byKey(const Key('financeExpensesEmpty')), findsOneWidget);

    await tester.tap(find.byKey(const Key('addExpense')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('expenseAmount')), 'abc');
    await tester.tap(find.byKey(const Key('expenseSave')));
    await tester.pumpAndSettle();
    expect(find.text('Ekteb mablagh s7i7'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('expenseAmount')), '7,5');
    await tester.enterText(find.byKey(const Key('expenseNote')), 'Aramex');
    await tester.tap(find.byKey(const Key('expenseSave')));
    await tester.pumpAndSettle();

    final expense = db.expenses.values.single;
    expect((expense.amountMillimes, expense.note), (7500, 'Aramex'));
    await tester.pump(const Duration(seconds: 5));
    await scrollTo(tester, find.byKey(const Key('fin-net')), step: -300);
    await scrollTo(tester, find.byKey(const Key('fin-deliveryCost')));
    expect(tester.widget<Text>(value('deliveryCost').last).data, '7.500 DT');
    await scrollTo(tester, find.byKey(const Key('fin-net')), step: -300);
    expect(tester.widget<Text>(value('net').last).data, '112.500 DT');

    // One live: expenses leave the totals.
    await tester.tap(find.byKey(const Key('financeLive')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('financeLive-l9')).last);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('financeLiveHint')), findsOneWidget);
    expect(tester.widget<Text>(value('net').last).data, '120.000 DT');

    await tester.tap(find.byKey(const Key('financeExport')));
    await tester.pumpAndSettle();
    final csv = share.files.values.single;
    expect(csv, contains('delivered_revenue,120.000'));
    expect(csv, contains(',delivery,7.500,Aramex'));

    await scrollTo(tester, find.byKey(Key('deleteExpense-${expense.id}')));
    await tester.tap(find.byKey(Key('deleteExpense-${expense.id}')));
    await tester.pumpAndSettle();
    expect(db.expenses, isEmpty);
    expect(find.byKey(const Key('financeExpensesEmpty')), findsOneWidget);
  });
}
