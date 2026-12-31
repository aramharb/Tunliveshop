import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/app_language.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/auctions/presentation/auction_widgets.dart';
import 'package:souk_live/features/audience/presentation/audience_widgets.dart';
import 'package:souk_live/features/orders/data/fake_order_repository.dart';
import 'package:souk_live/features/orders/presentation/order_details_screen.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';

import '../support/delivered_order.dart';
import '../support/pump_app.dart';

Future<FakeBackend> _start(
  WidgetTester tester, {
  required bool asSeller,
  AppLanguage language = AppLanguage.tounsi,
}) async {
  final db = FakeBackend(latency: Duration.zero);
  addTearDown(db.dispose);
  await pumpApp(
    tester,
    db,
    signInAsSeller: asSeller,
    overrides: [savedLanguageProvider.overrideWithValue(language)],
  );
  return db;
}

Future<void> _open(WidgetTester tester, String path) async {
  GoRouter.of(tester.element(find.byType(Scaffold).last)).go(path);
  await tester.pumpAndSettle();
}

/// A 360 px wide screen long enough to show a whole form at once.
void _tall(WidgetTester tester) =>
    tester.view.physicalSize = const Size(1080, 15000);

/// Each field on screen leaves the shared gap to the next one, and shows its
/// label inside its own box.
void _expectSpaced(WidgetTester tester, {required int fields}) {
  final boxes = find.byType(InputDecorator);
  final rects = [for (final e in boxes.evaluate()) _rect(e)]
    ..sort((a, b) => a.top.compareTo(b.top));
  expect(rects, hasLength(greaterThanOrEqualTo(fields)));
  for (var i = 1; i < rects.length; i++) {
    expect(
      rects[i].top - rects[i - 1].bottom,
      greaterThanOrEqualTo(AppSpacing.field),
      reason: 'field ${i + 1} is too close to the one above',
    );
  }
  for (final e in boxes.evaluate()) {
    final label = (e.widget as InputDecorator).decoration.labelText;
    if (label == null) continue;
    final text = find.descendant(
      of: find.byElementPredicate((x) => x == e),
      matching: find.text(label),
    );
    final box = _rect(e);
    final at = tester.getRect(text.first);
    expect(at.top, greaterThan(box.top), reason: '"$label" leaves its box');
    expect(at.bottom, lessThan(box.bottom), reason: '"$label" leaves its box');
  }
}

Rect _rect(Element e) {
  final box = e.renderObject! as RenderBox;
  return box.localToGlobal(Offset.zero) & box.size;
}

Future<void> _fill(WidgetTester tester, String text) async {
  final fields = find.byType(EditableText);
  for (var i = 0; i < fields.evaluate().length; i++) {
    await tester.enterText(fields.at(i), text);
  }
  await tester.pumpAndSettle();
}

/// The shared spacing of pages and dialogs (owner, 28 Dec 2026): fields never
/// touch, and the small label of a filled field stays inside its own box.
void main() {
  for (final (name, path, asSeller, save, count) in [
    ('shop', AppRoutes.studioShop, true, 'saveShop', 11),
    ('address', AppRoutes.newAddress, false, 'saveAddress', 8),
    ('item', AppRoutes.newItem, true, 'saveItem', 7),
    ('boutique item', AppRoutes.boutiqueNewItem, false, 'saveItem', 8),
    ('profile', AppRoutes.editProfile, false, 'saveProfile', 3),
    ('live', AppRoutes.newLive, true, 'newLiveCreate', 3),
    ('seller application', AppRoutes.sellerApplication, false, null, 3),
    ('seller loyalty', AppRoutes.sellerLoyalty, true, null, 1),
  ]) {
    testWidgets('$name form: gaps and labels, empty, filled and in error', (
      tester,
    ) async {
      await _start(tester, asSeller: asSeller);
      _tall(tester);
      await _open(tester, path);
      if (name == 'shop') {
        await tester.tap(find.byKey(const Key('shopFeesPerGovernorate')));
        await tester.pumpAndSettle();
      }
      await _fill(tester, '');
      _expectSpaced(tester, fields: count);
      if (save != null) {
        await tester.tap(find.byKey(Key(save)));
        await tester.pumpAndSettle();
        _expectSpaced(tester, fields: count);
      }
      await _fill(tester, '7');
      _expectSpaced(tester, fields: count);
    });
  }

  for (final (path, open, count) in [
    (AppRoutes.finance, 'addExpense', 3),
    (AppRoutes.coupons, 'newCoupon', 4),
  ]) {
    testWidgets('$open dialog: gaps and labels', (tester) async {
      await _start(tester, asSeller: true);
      _tall(tester);
      await _open(tester, path);
      await tester.tap(find.byKey(Key(open)));
      await tester.pumpAndSettle();
      _expectSpaced(tester, fields: count);
      await _fill(tester, '7');
      _expectSpaced(tester, fields: count);
    });
  }

  testWidgets('shipment, poll and highest bid dialogs: gaps and labels, '
      'on a small phone with the keyboard too', (tester) async {
    final db = await _start(tester, asSeller: true);
    db.lives['l9'] = db.lives['l1']!.copyWith(id: 'l9', sellerId: 's1');
    db.liveOrder['l9'] = db.liveOrder['l1']!;
    await FakePurchaseRepository(db)
        .buyNow(purchaseId: 'p9', liveId: 'l9', itemId: 's1-1', buyerId: 'b1');
    final orders = FakeOrderRepository(db);
    final id = (await orders.watchBuyerOrders('b1').first).single.order.id;
    await orders.checkout(orderId: id, buyerId: 'b1', addressId: 'a-b1-1');
    await orders.confirmOrder(orderId: id, sellerId: 's1');
    await _open(tester, AppRoutes.orderFor(id));

    Future<void> check(int fields) async {
      await tester.pumpAndSettle();
      _expectSpaced(tester, fields: fields);
      tester.view
        ..physicalSize = const Size(1080, 1920)
        ..viewInsets = const FakeViewPadding(bottom: 900);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      tester.view
        ..physicalSize = const Size(1080, 2340)
        ..viewInsets = FakeViewPadding.zero;
      await tester.pumpAndSettle();
      Navigator.of(tester.element(find.byType(AlertDialog))).pop();
      await tester.pumpAndSettle();
    }

    await scrollTo(tester, find.byKey(const Key('orderShipment')));
    await tester.tap(find.byKey(const Key('orderShipment')));
    await check(3);

    final page = tester.element(find.byType(OrderDetailsScreen));
    unawaited(newPollFlow(page, page as WidgetRef, 'l9'));
    await check(3);

    for (final preBid in [false, true]) {
      unawaited(
        showDialog<int>(
          context: page,
          builder: (_) => MaxBidDialog(floor: 5000, preBid: preBid),
        ),
      );
      await tester.pumpAndSettle();
      final help = find.descendant(
        of: find.byType(MaxBidDialog),
        matching: find.byType(Text),
      );
      expect(
        tester.getTopLeft(find.byKey(const Key('autoBidMax'))).dy -
            tester.getBottomLeft(help.at(1)).dy,
        AppSpacing.field,
      );
      await check(1);
    }
  });

  testWidgets('a hint-only field keeps its height and centres its text', (
    tester,
  ) async {
    await _start(tester, asSeller: true);
    for (final (path, key, height) in [
      (AppRoutes.inventory, 'inventorySearch', 56.0),
      (AppRoutes.sellerOrders, 'ordersSearch', 48.0),
    ]) {
      await _open(tester, path);
      final field = tester.getRect(find.byKey(Key(key)));
      expect(field.height, height);
      expect(field.left, AppSpacing.page);
      final text = tester.getRect(
        find.descendant(
          of: find.byKey(Key(key)),
          matching: find.byType(EditableText),
        ),
      );
      expect(text.center.dy, moreOrLessEquals(field.center.dy, epsilon: 1));
    }
  });

  for (final language in [AppLanguage.tounsi, AppLanguage.arabic]) {
    for (final asSeller in [false, true]) {
      testWidgets('no overflow at 360 px, with and without the keyboard '
          '(${language.code}, ${asSeller ? 'seller' : 'buyer'})', (
        tester,
      ) async {
        final db = await _start(tester, asSeller: asSeller, language: language);
        expect(
          Directionality.of(tester.element(find.byType(Scaffold).last)),
          language == AppLanguage.arabic
              ? TextDirection.rtl
              : TextDirection.ltr,
        );
        final done = await deliveredOrder(db);
        db.lives['l8'] = db.lives['l1']!.copyWith(id: 'l8');
        db.liveOrder['l8'] = db.liveOrder['l1']!;
        await FakePurchaseRepository(
          db,
        ).buyNow(purchaseId: 'p8', liveId: 'l8', itemId: 's2-2', buyerId: 'b1');
        final open =
            (await FakeOrderRepository(db).watchBuyerOrders('b1').first)
                .firstWhere((o) => o.order.liveId == 'l8')
                .order
                .id;
        for (final path
            in asSeller
                ? [
                    AppRoutes.studio,
                    AppRoutes.studioShop,
                    AppRoutes.finance,
                    AppRoutes.analytics,
                    AppRoutes.coupons,
                    AppRoutes.sellerLoyalty,
                    AppRoutes.inventory,
                    AppRoutes.newItem,
                    AppRoutes.goLive,
                    AppRoutes.newLive,
                    AppRoutes.sellerOrders,
                    AppRoutes.cash,
                  ]
                : [
                    AppRoutes.discovery,
                    AppRoutes.lives,
                    AppRoutes.discover,
                    AppRoutes.saved,
                    AppRoutes.myOrders,
                    AppRoutes.profile,
                    AppRoutes.editProfile,
                    AppRoutes.addresses,
                    AppRoutes.newAddress,
                    AppRoutes.sellerApplication,
                    AppRoutes.notifications,
                    AppRoutes.loyalty,
                    AppRoutes.accountSecurity,
                    AppRoutes.messages,
                    AppRoutes.threadWith('s2'),
                    AppRoutes.shopFor('s2'),
                    AppRoutes.productFor('s2-2'),
                    AppRoutes.checkoutFor(open),
                    AppRoutes.checkoutAddressFor(open),
                    AppRoutes.orderFor(done),
                    AppRoutes.reviewFor(done),
                    AppRoutes.newRequestFor(done, report: true),
                  ]) {
          await _open(tester, path);
          expect(tester.takeException(), isNull, reason: path);
          tester.view.viewInsets = const FakeViewPadding(bottom: 900);
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$path, keyboard');
          tester.view.viewInsets = FakeViewPadding.zero;
          await tester.pumpAndSettle();
        }
      });
    }
  }
}
