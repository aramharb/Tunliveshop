import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/app_language.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/product_ticket.dart';
import 'package:souk_live/features/discovery/presentation/market_screen.dart';
import 'package:souk_live/features/discovery/presentation/market_view_model.dart';
import 'package:souk_live/features/messages/data/fake_message_repository.dart';
import 'package:souk_live/features/messages/domain/direct_message.dart';
import 'package:souk_live/features/orders/data/fake_order_repository.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

import '../support/pump_app.dart';

Finder _k(String key) => find.byKey(Key(key));

Future<void> _open(WidgetTester tester, String path) async {
  GoRouter.of(tester.element(find.byType(Scaffold).last)).go(path);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String key) async {
  await scrollTo(tester, _k(key));
  await tester.tap(_k(key));
  await tester.pumpAndSettle();
}

/// ADR 0022 on screen: the mini boutique of the dev buyer (b1, in Ariana),
/// and what other buyers see of someone else's (b2).
void main() {
  late FakeBackend db;

  setUp(() => db = FakeBackend(latency: Duration.zero));
  tearDown(() => db.dispose());

  void put(String id, String owner, {ItemStatus status = ItemStatus.active}) {
    db.items[id] = SellerItem(
      id: id,
      sellerId: owner,
      code: db.items.values.where((i) => i.sellerId == owner).length + 1,
      title: 'Zzktab $id',
      category: 'ktob.livres',
      priceMillimes: 20000,
      stock: 1,
      status: status,
      governorate: Governorate.monastir,
    );
    db.itemCreatedAt[id] = db.clock();
  }

  testWidgets('from Profil: list, edit, switch off, delete', (tester) async {
    await pumpApp(tester, db, signInAsSeller: false);
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Habat haja lel bi3'), findsOneWidget);
    await _tap(tester, 'boutique');
    expect(find.text('Mini boutique'), findsOneWidget);
    expect(find.text('Mazelt ma habatt 7atta haja lel bi3'), findsOneWidget);
    expect(find.text('0/5 lel bi3'), findsOneWidget);

    await tester.tap(_k('boutiqueNewItem'));
    await tester.pumpAndSettle();
    // Fixed price only, no live and no draft.
    expect(_k('itemMethod'), findsNothing);
    expect(_k('itemLiveOnly'), findsNothing);
    expect(_k('saveItemDraft'), findsNothing);
    await tester.enterText(_k('itemTitle'), 'Ktab 9dim');
    await tester.enterText(_k('itemPrice'), '12');
    await _tap(tester, 'saveItem');
    expect(find.text('Lazem tekhtar categorie'), findsOneWidget);
    expect(db.items.values.where((i) => i.sellerId == 'b1'), isEmpty);

    await _tap(tester, 'itemCategory');
    await tester.enterText(_k('categoryPickerSearch'), 'livres');
    await tester.pumpAndSettle();
    await tester.tap(_k('pickCategory-ktob.livres'));
    await tester.pumpAndSettle();
    expect(find.text('Lazem tekhtar categorie'), findsNothing);
    await _tap(tester, 'saveItem');

    final saved = db.items.values.singleWhere((i) => i.sellerId == 'b1');
    expect(saved.category, 'ktob.livres');
    // From the default address.
    expect(saved.governorate, Governorate.ariana);
    expect(saved.priceMillimes, 12000);
    expect(find.text('1/5 lel bi3'), findsOneWidget);
    expect(tester.widget(_k('inventory-${saved.id}')), isA<ProductTicket>());

    // The "saved" message covers the button of the form.
    ScaffoldMessenger.of(tester.element(_k('boutiqueNewItem')))
        .removeCurrentSnackBar();
    await tester.pumpAndSettle();
    await _tap(tester, 'itemEdit-${saved.id}');
    expect(find.text('Ariana'), findsOneWidget);
    await tester.enterText(_k('itemPrice'), '15');
    await _tap(tester, 'itemGovernorate');
    await tester.tap(find.text('Tunis').last);
    await tester.pumpAndSettle();
    await _tap(tester, 'saveItem');
    expect(db.items[saved.id]!.priceMillimes, 15000);
    expect(db.items[saved.id]!.governorate, Governorate.tunis);

    await _tap(tester, 'itemMenu-${saved.id}');
    expect(find.text('A3mel nos5a'), findsNothing);
    await tester.tap(find.text('Saker el produit'));
    await tester.pumpAndSettle();
    expect(db.items[saved.id]!.status, ItemStatus.inactive);
    expect(find.text('0/5 lel bi3'), findsOneWidget);

    await _tap(tester, 'itemDelete-${saved.id}');
    await tester.tap(_k('deleteItemConfirm'));
    await tester.pumpAndSettle();
    expect(db.items[saved.id], isNull);
    expect(_k('boutiqueEmpty'), findsOneWidget);
    expect(db.users['b1']!.isSeller, isFalse);
  });

  testWidgets('without an address the governorate is asked', (tester) async {
    db.addresses.clear();
    await pumpApp(tester, db, signInAsSeller: false);
    await _open(tester, AppRoutes.boutiqueNewItem);
    await _tap(tester, 'saveItem');
    // Title, price and governorate.
    expect(find.text('Lazem t3abbi hedhi'), findsNWidgets(3));
  });

  testWidgets('a sixth is refused, new or put back', (tester) async {
    for (var i = 1; i <= 5; i++) {
      put('mine$i', 'b1');
    }
    put('off', 'b1', status: ItemStatus.inactive);
    await pumpApp(tester, db, signInAsSeller: false);
    await _open(tester, AppRoutes.boutique);
    expect(find.text('5/5 lel bi3'), findsOneWidget);
    await tester.tap(_k('boutiqueNewItem'));
    await tester.pumpAndSettle();
    expect(find.text('Tnajem thabet 7atta 5 7ajet bark'), findsOneWidget);
    expect(_k('itemTitle'), findsNothing);
    ScaffoldMessenger.of(tester.element(_k('boutiqueNewItem')))
        .removeCurrentSnackBar();
    await tester.pumpAndSettle();

    // The newest is on top.
    await tester.tap(_k('itemMenu-off'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('7ell el produit'));
    await tester.pumpAndSettle();
    expect(find.text('Tnajem thabet 7atta 5 7ajet bark'), findsOneWidget);
    expect(db.items['off']!.status, ItemStatus.inactive);
  });

  testWidgets('orders received: badge, simple list, confirm', (tester) async {
    put('mine', 'b1');
    db.addresses['a-b2-1'] = db.addresses['a-b1-1']!.copyWith(
      id: 'a-b2-1',
      userId: 'b2',
    );
    final bought = await FakeOrderRepository(db).buyDirect(
      purchaseId: 'p1',
      buyerId: 'b2',
      itemId: 'mine',
      addressId: 'a-b2-1',
      expectedPriceMillimes: 20000,
      expectedTotalMillimes: 100000,
    );
    final id = (bought as Ok<OrderSummary>).value.order.id;
    await pumpApp(tester, db, signInAsSeller: false);
    await _open(tester, AppRoutes.profile);
    expect(tester.widget<Text>(_k('boutiqueBadge')).data, '1');
    await _tap(tester, 'boutique');
    await tester.tap(_k('boutiqueOrders'));
    await tester.pumpAndSettle();
    for (final gone in [
      'cashReconcile',
      'packingList',
      'exportCsv',
      'ordersByLive',
    ]) {
      expect(_k(gone), findsNothing, reason: gone);
    }
    await tester.tap(_k('order-$id'));
    await tester.pumpAndSettle();
    await _tap(tester, 'sellerConfirm');
    expect(db.orders[id]!.status, OrderStatus.confirmed);
  });

  testWidgets('another buyer: ticket in Lawwej, product page, message, '
      'boutique', (tester) async {
    put('livre', 'b2');
    await pumpApp(tester, db, signInAsSeller: false, nearBuyer: false);
    // Not on the open Accueil.
    expect(_k('product-livre'), findsNothing);
    await _open(tester, AppRoutes.discover);
    await tester.enterText(_k('discoverySearch'), 'zzktab');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(tester.widget(_k('product-livre')), isA<ProductTicket>());
    expect(_k('ticketBuy-livre'), findsOneWidget);

    await tester.tap(find.text('Zzktab livre'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: _k('productPlace'), matching: find.text('Monastir')),
      findsOneWidget,
    );
    await scrollTo(tester, _k('messageSeller'));
    await tester.tap(_k('messageSeller'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Zzktab livre'), findsWidgets);
    await tester.enterText(_k('messageInput'), 'Mazel mawjoud?');
    await tester.tap(_k('messageSend'));
    await tester.pumpAndSettle();
    final c = db.conversations.values.single;
    expect((c.buyerId, c.sellerId), ('b1', 'b2'));
    // The message still says which product it is about.
    expect(find.textContaining('Zzktab livre'), findsWidgets);

    await _open(tester, AppRoutes.shopFor('b2'));
    expect(_k('product-livre'), findsOneWidget);
    expect(_k('sellerVerified'), findsNothing);
    expect(_k('editMyShop'), findsNothing);
  });

  testWidgets('on their own boutique page: a way to it, not a shop form', (
    tester,
  ) async {
    put('mine', 'b1');
    await pumpApp(tester, db, signInAsSeller: false);
    await _open(tester, AppRoutes.shopFor('b1'));
    expect(_k('editMyShop'), findsNothing);
    expect(_k('ticketBuy-mine'), findsNothing);
    await tester.tap(_k('openMyBoutique'));
    await tester.pumpAndSettle();
    expect(_k('boutiqueOnSale'), findsOneWidget);
  });

  testWidgets('the one who sells attaches their own item in the thread', (
    tester,
  ) async {
    put('mine', 'b1');
    put('theirs', 'b2');
    expect(
      await FakeMessageRepository(
        db,
      ).send(id: 'm1', senderId: 'b2', to: 'b1', body: 'Slm', itemId: 'mine'),
      isA<Ok<DirectMessage>>(),
    );
    await pumpApp(tester, db, signInAsSeller: false);
    await _open(tester, AppRoutes.threadWith('b2'));
    await tester.tap(_k('messageAttachItem'));
    await tester.pumpAndSettle();
    expect(_k('pickItem-mine'), findsOneWidget);
    expect(_k('pickItem-theirs'), findsNothing);
  });

  testWidgets('Accueil after "Fassa5" no longer shows the category', (
    tester,
  ) async {
    // Everything on one page.
    db.items.removeWhere((id, _) => id.startsWith('s1-'));
    put('livre', 'b2');
    await pumpApp(tester, db, signInAsSeller: false, nearBuyer: false);
    await _open(tester, AppRoutes.discover);
    await tester.tap(_k('openCategoryPicker'));
    await tester.pumpAndSettle();
    await tester.enterText(_k('categoryPickerSearch'), 'livres');
    await tester.pumpAndSettle();
    await tester.tap(_k('pickCategory-ktob.livres'));
    await tester.pumpAndSettle();
    await _open(tester, AppRoutes.discovery);
    List<String> shown() => [
      for (final p in ProviderScope.containerOf(
        tester.element(find.byType(MarketScreen)),
      ).read(marketViewModelProvider).products)
        p.id,
    ];
    // Pull to refresh.
    await tester.fling(
      find.byType(CustomScrollView).first,
      const Offset(0, 400),
      1000,
    );
    await tester.pumpAndSettle();
    expect(shown().last, 'livre');

    await _open(tester, AppRoutes.profile);
    await _tap(tester, 'clearHistory');
    await tester.tap(_k('clearHistoryConfirm').last);
    await tester.pumpAndSettle();
    await _open(tester, AppRoutes.discovery);
    expect(shown(), isNot(contains('livre')));
    expect(shown(), isNotEmpty);
  });

  // 360 dp wide on a short phone, large text; an overflow fails by itself.
  for (final language in AppLanguage.values) {
    testWidgets('boutique, form and tickets fit in ${language.name}', (
      tester,
    ) async {
      put('mine', 'b1');
      put('livre', 'b2');
      await pumpApp(
        tester,
        db,
        signInAsSeller: false,
        nearBuyer: false,
        overrides: [savedLanguageProvider.overrideWithValue(language)],
      );
      tester.view.physicalSize = const Size(1080, 1920);
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      for (final path in [
        AppRoutes.profile,
        AppRoutes.boutique,
        AppRoutes.boutiqueOrders,
        AppRoutes.boutiqueItemFor('mine'),
        AppRoutes.shopFor('b1'),
        AppRoutes.discover,
      ]) {
        await _open(tester, path);
        expect(tester.takeException(), isNull, reason: path);
      }
      await tester.enterText(_k('discoverySearch'), 'zzktab');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();
      expect(_k('product-livre'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
