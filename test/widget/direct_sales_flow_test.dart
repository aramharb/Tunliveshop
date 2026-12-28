import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/offers/data/fake_offer_repository.dart';
import 'package:souk_live/features/offers/domain/price_offer.dart';
import 'package:souk_live/features/offers/presentation/offer_widgets.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/orders/presentation/direct_checkout_screen.dart';

import '../support/pump_app.dart';

Finder _key(String key) => find.byKey(Key(key));

/// ADR 0021 on screen: the direct checkout, "Proposi soum" and the offer
/// cards in the thread. From the product page: seller_shop_flow_test.
void main() {
  late FakeBackend db;
  late DateTime now;

  setUp(() {
    now = DateTime(2026, 12, 28, 20);
    db = FakeBackend(latency: Duration.zero, clock: () => now);
  });
  tearDown(() => db.dispose());

  Future<void> open(WidgetTester tester, String route) async {
    // Not awaited: push completes when the page is left.
    // ignore: discarded_futures
    GoRouter.of(tester.element(find.byType(Scaffold).first)).push<void>(route);
    await tester.pumpAndSettle();
  }

  Future<void> makeOffer({
    required String buyer,
    required String item,
    required int amount,
  }) async {
    final made = await FakeOfferRepository(db).makeDirect(
      offerId: 'o1',
      buyerId: buyer,
      itemId: item,
      amountMillimes: amount,
      expectedPriceMillimes: db.items[item]!.priceMillimes,
    );
    expect(made, isA<Ok<PriceOffer>>());
  }

  testWidgets('buying: total, double tap, then the order', (tester) async {
    await pumpApp(tester, db, signInAsSeller: false);
    await open(tester, AppRoutes.directCheckoutFor('s2-2'));
    expect(_key('directPrice'), findsOneWidget);
    expect(_key('address-a-b1-1'), findsOneWidget);

    await scrollTo(tester, _key('confirmDirect'));
    await tester.tap(_key('confirmDirect'));
    await tester.tap(_key('confirmDirect'), warnIfMissed: false);
    await tester.pumpAndSettle();

    expect(db.orders, hasLength(1));
    expect(db.orders.values.single.status, OrderStatus.awaitingSeller);
    expect(db.items['s2-2']!.stock, 3);
    expect(find.byType(DirectCheckoutScreen), findsNothing);
    expect(_key('orderSource'), findsOneWidget);
    expect(find.text('Barra mel live'), findsOneWidget);
  });

  testWidgets('a changed price shows the new total to confirm', (tester) async {
    await pumpApp(tester, db, signInAsSeller: false);
    await open(tester, AppRoutes.directCheckoutFor('s2-2'));
    db.items['s2-2'] = db.items['s2-2']!.copyWith(priceMillimes: 60000);

    await scrollTo(tester, _key('confirmDirect'));
    await tester.tap(_key('confirmDirect'));
    await tester.pumpAndSettle();
    expect(db.orders, isEmpty);
    await scrollTo(tester, _key('directPriceChanged'));
    expect(_key('directPriceChanged'), findsOneWidget);

    await scrollTo(tester, _key('confirmDirect'));
    await tester.tap(_key('confirmDirect'));
    await tester.pumpAndSettle();
    expect(db.purchases.values.single.priceMillimes, 60000);
  });

  testWidgets('a new address can be added from the page', (tester) async {
    await pumpApp(tester, db, signInAsSeller: false);
    await open(tester, AppRoutes.directCheckoutFor('s2-2'));
    await scrollTo(tester, _key('checkoutAddAddress'));
    await tester.tap(_key('checkoutAddAddress'));
    await tester.pumpAndSettle();
    expect(_key('directCheckout'), findsNothing);
    await tester.tap(find.byType(BackButton).last);
    await tester.pumpAndSettle();
    expect(_key('directCheckout'), findsOneWidget);
  });

  testWidgets('Proposi soum opens the thread; the buyer withdraws', (
    tester,
  ) async {
    await pumpApp(tester, db, signInAsSeller: false);
    // Any page of the app will do until the product page has the button.
    await open(tester, AppRoutes.directCheckoutFor('s2-2'));
    final page = tester.element(find.byType(DirectCheckoutScreen));
    // ignore: discarded_futures
    proposePriceFlow(page, page as WidgetRef, item: db.items['s2-2']!);
    await tester.pumpAndSettle();
    await tester.enterText(_key('offerAmount'), '10');
    await tester.tap(_key('offerSend'));
    await tester.pumpAndSettle();
    expect(db.offers, isEmpty, reason: 'under half the price');
    await tester.enterText(_key('offerAmount'), '40');
    await tester.tap(_key('offerSend'));
    await tester.pumpAndSettle();

    final id = db.offers.keys.single;
    expect(find.textContaining('Proposition 3la'), findsOneWidget);
    expect(_key('offerAccept-$id'), findsNothing, reason: 'not their turn');
    await tester.tap(_key('offerWithdraw-$id'));
    await tester.pumpAndSettle();
    expect(db.offers[id]!.status, OfferStatus.withdrawn);
    expect(_key('offerWithdraw-$id'), findsNothing);
    expect(find.text('El proposition tna77at'), findsOneWidget);
  });

  testWidgets('the seller counters, then only the last card counts', (
    tester,
  ) async {
    await makeOffer(buyer: 'b1', item: 's1-1', amount: 30000);
    await pumpApp(tester, db, signInAsSeller: true);
    await open(tester, AppRoutes.threadWith('b1'));
    await tester.tap(_key('offerCounter-o1'));
    await tester.pumpAndSettle();
    await tester.enterText(_key('counterAmount'), '40');
    await tester.tap(_key('counterSend'));
    await tester.pumpAndSettle();
    expect(db.offers['o1']!.counterMillimes, 40000);
    expect(find.textContaining('Proposition 3la'), findsNWidgets(2));
    expect(find.textContaining('30.000'), findsOneWidget);
    expect(find.text('Testanna fel jweb'), findsOneWidget);
    expect(_key('offerAccept-o1'), findsNothing);
  });

  testWidgets('the seller accepts', (tester) async {
    await makeOffer(buyer: 'b1', item: 's1-1', amount: 30000);
    final before = db.items['s1-1']!.stock;
    await pumpApp(tester, db, signInAsSeller: true);
    await open(tester, AppRoutes.threadWith('b1'));
    await tester.tap(_key('offerAccept-o1'));
    await tester.pumpAndSettle();
    expect(db.offers['o1']!.status, OfferStatus.accepted);
    expect(db.items['s1-1']!.stock, before - 1);
    expect(_key('offerAccept-o1'), findsNothing);
    expect(_key('offerFinish-o1'), findsNothing, reason: 'the buyer does');
    expect(_key('offerOrder-o1'), findsOneWidget);
  });

  testWidgets('the seller refuses', (tester) async {
    await makeOffer(buyer: 'b1', item: 's1-1', amount: 30000);
    await pumpApp(tester, db, signInAsSeller: true);
    await open(tester, AppRoutes.threadWith('b1'));
    await tester.tap(_key('offerReject-o1'));
    await tester.pumpAndSettle();
    expect(find.text('El proposition marfoudha'), findsOneWidget);
    expect(db.purchases, isEmpty);
  });

  testWidgets('the buyer accepts a counter and finishes the order', (
    tester,
  ) async {
    await makeOffer(buyer: 'b1', item: 's2-2', amount: 40000);
    await FakeOfferRepository(db).answer(
      offerId: 'o1',
      callerId: 's2',
      answer: OfferAnswer.counter,
      counterMillimes: 50000,
    );
    await pumpApp(tester, db, signInAsSeller: false);
    await open(tester, AppRoutes.threadWith('s2'));
    expect(_key('offerCounter-o1'), findsNothing);
    await tester.tap(_key('offerAccept-o1'));
    await tester.pumpAndSettle();
    await tester.tap(_key('offerFinish-o1'));
    await tester.pumpAndSettle();
    await scrollTo(tester, _key('confirmOrder'));
    await tester.tap(_key('confirmOrder'));
    await tester.pumpAndSettle();
    final order = db.orders.values.single;
    expect(order.status, OrderStatus.awaitingSeller);
    expect(order.confirmedSubtotalMillimes, 50000);
  });

  testWidgets('an expired offer says so, without buttons', (tester) async {
    await makeOffer(buyer: 'b1', item: 's1-1', amount: 30000);
    now = now.add(offerLifetime);
    await pumpApp(tester, db, signInAsSeller: true);
    await open(tester, AppRoutes.threadWith('b1'));
    expect(_key('offerExpired-o1'), findsOneWidget);
    expect(_key('offerAccept-o1'), findsNothing);
  });
}
