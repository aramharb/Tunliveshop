import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/app_language.dart';
import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

import '../support/pump_app.dart';

Future<void> _openMyShop(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('myShop')));
  await tester.pumpAndSettle();
}

Future<void> _tapCondition(WidgetTester tester, ItemCondition c) async {
  final chip = find.byKey(Key('shopCondition-${c.name}'));
  await scrollTo(tester, chip);
  await tester.tap(chip);
  await tester.pump();
}

Future<void> _save(WidgetTester tester) async {
  await scrollTo(tester, find.byKey(const Key('saveShop')));
  await tester.tap(find.byKey(const Key('saveShop')));
  await tester.pumpAndSettle();
  // Let the "saved" message leave: it covers the next save button.
  await tester.pump(const Duration(seconds: 5));
  await tester.pumpAndSettle();
}

/// The conditions whose chip is selected in the open shop form.
Future<List<ItemCondition>> _selected(WidgetTester tester) async {
  await scrollTo(tester, find.byKey(const Key('shopCondition-brandNew')));
  return [
    for (final c in ItemCondition.values)
      if (tester
          .widget<FilterChip>(find.byKey(Key('shopCondition-${c.name}')))
          .selected)
        c,
  ];
}

Future<void> _openShopFromLive(WidgetTester tester) async {
  // Seed live l1 belongs to Sabbat Sami (s2), who has a shop.
  await openLives(tester);
  await tester.tap(find.byKey(const Key('live-l1')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('openShop')));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('seller saves a shop with a fee for one governorate', (
    tester,
  ) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: true);

    await tester.tap(find.text('Hub'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('myShop')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('shopName')), 'Lina Fripe');
    await tester.ensureVisible(find.byKey(const Key('shopCategory-hwayej')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('shopCategory-hwayej')));
    await tester.pump();
    await scrollTo(tester, find.byKey(const Key('shopDefaultFee')));
    await tester.enterText(find.byKey(const Key('shopDefaultFee')), '8');
    // The usual delivery time, shown in the shop and in its lives.
    await scrollTo(tester, find.byKey(const Key('shopDeliveryDays')));
    await tester.tap(find.byKey(const Key('shopDeliveryDays')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('3j').last);
    await tester.pumpAndSettle();
    await scrollTo(tester, find.byKey(const Key('shopFeesPerGovernorate')));
    await tester.tap(find.byKey(const Key('shopFeesPerGovernorate')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('shopFee-tunis')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(find.byKey(const Key('shopFee-tunis')), '5.5');
    await scrollTo(tester, find.byKey(const Key('saveShop')));
    await tester.tap(find.byKey(const Key('saveShop')));
    await tester.pumpAndSettle();

    final shop = db.shops['s1']!;
    expect(shop.name, 'Lina Fripe');
    expect(shop.deliveryDays, 3);
    expect(shop.defaultDeliveryFeeMillimes, 8000);
    expect(shop.deliveryFees, {Governorate.tunis: 5500});
    expect(shop.categories, ['hwayej']);
  });

  testWidgets('new or used: both, one or none are saved and reloaded', (
    tester,
  ) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: true);
    await tester.tap(find.text('Hub'));
    await tester.pumpAndSettle();

    await _openMyShop(tester);
    expect(await _selected(tester), isEmpty);
    expect(find.text('Jdid oula mesta3mal'), findsOneWidget);
    expect(find.text('Mesta3mal'), findsOneWidget);
    // Tapped in the other order: saved new first.
    await _tapCondition(tester, ItemCondition.secondHand);
    await _tapCondition(tester, ItemCondition.brandNew);
    await _save(tester);
    expect(db.shops['s1']!.conditions, ItemCondition.values);

    await _openMyShop(tester);
    expect(await _selected(tester), ItemCondition.values);
    await _tapCondition(tester, ItemCondition.brandNew);
    await _save(tester);
    expect(db.shops['s1']!.conditions, [ItemCondition.secondHand]);

    await _openMyShop(tester);
    expect(await _selected(tester), [ItemCondition.secondHand]);
    await _tapCondition(tester, ItemCondition.secondHand);
    await _save(tester);
    expect(db.shops['s1']!.conditions, isEmpty);
  });

  for (final (language, title, brandNew, used) in [
    (AppLanguage.tounsi, 'Jdid oula mesta3mal', 'Jdid', 'Mesta3mal'),
    (AppLanguage.arabic, 'جديد أو مستعمل', 'جديد', 'مستعمل'),
    (AppLanguage.french, 'Neuf ou occasion', 'Neuf', 'Occasion'),
    (AppLanguage.english, 'New or used', 'New', 'Used'),
  ]) {
    testWidgets('the new or used field shows in ${language.name}', (
      tester,
    ) async {
      final db = FakeBackend(latency: Duration.zero);
      addTearDown(db.dispose);
      await pumpApp(
        tester,
        db,
        signInAsSeller: true,
        overrides: [savedLanguageProvider.overrideWithValue(language)],
      );
      await _openMyShop(tester);
      final first = find.byKey(const Key('shopCondition-brandNew'));
      await scrollTo(tester, first);
      expect(find.text(title), findsOneWidget);
      expect(find.widgetWithText(FilterChip, brandNew), findsOneWidget);
      expect(find.widgetWithText(FilterChip, used), findsOneWidget);
      final second = find.byKey(const Key('shopCondition-secondHand'));
      expect(
        tester.getCenter(first).dx > tester.getCenter(second).dx,
        language == AppLanguage.arabic,
      );
    });
  }

  testWidgets('the shop page shows new or used only when chosen', (
    tester,
  ) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: false);
    await _openShopFromLive(tester);
    await tester.tap(find.byKey(const Key('shopTabAbout')));
    await tester.pumpAndSettle();

    Finder chip(ItemCondition c) =>
        find.byKey(Key('shopConditionChip-${c.name}'));
    expect(chip(ItemCondition.brandNew), findsNothing);
    expect(chip(ItemCondition.secondHand), findsNothing);

    void choose(List<ItemCondition> conditions) => db
      ..shops['s2'] = db.shops['s2']!.copyWith(conditions: conditions)
      ..notify();
    choose([ItemCondition.secondHand]);
    await tester.pumpAndSettle();
    expect(chip(ItemCondition.brandNew), findsNothing);
    expect(chip(ItemCondition.secondHand), findsOneWidget);

    choose(ItemCondition.values);
    await tester.pumpAndSettle();
    expect(chip(ItemCondition.brandNew), findsOneWidget);
    expect(chip(ItemCondition.secondHand), findsOneWidget);
  });

  testWidgets('buyer opens the shop page from a live', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await pumpApp(tester, db, signInAsSeller: false);

    await _openShopFromLive(tester);
    expect(find.byKey(const Key('shopPage')), findsOneWidget);
    expect(find.text('Sabbat Sami'), findsWidgets);
    expect(find.text('Livraison men 5.000 DT'), findsOneWidget);
    expect(find.text('Tousel 3adatan fi 2 iyem'), findsOneWidget);
    await scrollTo(tester, find.byKey(const Key('product-s2-2')));
    expect(find.byKey(const Key('product-s2-2')), findsOneWidget);
  });
}
