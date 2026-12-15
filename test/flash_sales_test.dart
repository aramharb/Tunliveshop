import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/flash_sales/data/fake_flash_sale_repository.dart';
import 'package:souk_live/features/flash_sales/domain/flash_sale.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';

import 'profile_test.dart' show failsWith;

/// P3-06: flash sales. The sale price applies while the sale runs, then the
/// regular price comes back by itself.
void main() {
  late FakeBackend db;
  late FakeFlashSaleRepository sales;
  late FakePurchaseRepository purchases;
  var now = DateTime(2026, 12, 17, 20);

  setUp(() {
    now = DateTime(2026, 12, 17, 20);
    db = FakeBackend(latency: Duration.zero, clock: () => now);
    sales = FakeFlashSaleRepository(db);
    purchases = FakePurchaseRepository(db);
  });
  tearDown(() => db.dispose());

  // Live l1 is Sabbat Sami's (s2); s2-2 costs 55 DT with 4 in stock.
  Future<Result<FlashSale>> start(
    String id, {
    String caller = 's2',
    String item = 's2-2',
    FlashDiscountKind kind = FlashDiscountKind.percent,
    int value = 20,
    int quantity = 2,
    int minutes = 5,
  }) => sales.start(
    saleId: id,
    callerId: caller,
    liveId: 'l1',
    itemId: item,
    kind: kind,
    value: value,
    quantity: quantity,
    duration: Duration(minutes: minutes),
  );

  Future<Purchase> buy(String id, String buyer) async {
    final r = await purchases.buyNow(
      purchaseId: id,
      liveId: 'l1',
      itemId: 's2-2',
      buyerId: buyer,
    );
    return (r as Ok<Purchase>).value;
  }

  test('sale price, same rule as SQL', () {
    expect(flashSalePrice(40000, FlashDiscountKind.percent, 25), 30000);
    expect(flashSalePrice(33333, FlashDiscountKind.percent, 10), 30000);
    expect(flashSalePrice(40000, FlashDiscountKind.amount, 5000), 35000);
    expect(flashSalePrice(40000, FlashDiscountKind.amount, 40000), isNull);
    expect(flashSalePrice(40000, FlashDiscountKind.percent, 95), isNull);
    expect(flashSalePrice(40000, FlashDiscountKind.percent, 0), isNull);
  });

  test('who and what may go on sale', () async {
    expect(await start('x', caller: 's3'), failsWith(RuleCode.notOwner));
    expect(await start('x', quantity: 5), failsWith(RuleCode.invalidFlashSale));
    expect(await start('x', minutes: 61), failsWith(RuleCode.invalidFlashSale));
    expect(
      await start('x', kind: FlashDiscountKind.amount, value: 60000),
      failsWith(RuleCode.invalidFlashSale),
    );
    expect(db.flashSales, isEmpty);
  });

  test('buyers pay the sale price until the sale pieces are gone', () async {
    final started = await start('f1');
    final sale = (started as Ok<FlashSale>).value;
    expect(sale.salePriceMillimes, 44000);
    expect(sale.percentOff, 20);
    expect(db.pinned['l1'], 's2-2');
    // One sale at a time.
    expect(
      await start('f2', item: 's2-3'),
      failsWith(RuleCode.flashSaleRunning),
    );
    // Same id again: the same sale.
    expect(await start('f1'), isA<Ok<FlashSale>>());

    final p1 = await buy('p1', 'b1');
    final p2 = await buy('p2', 'b2');
    expect([p1.priceMillimes, p2.priceMillimes], [44000, 44000]);
    expect(p1.flashSaleId, 'f1');
    final after = db.flashSales['f1']!;
    expect(after.claimed, 2);
    expect(after.isRunning(now), isFalse);
    final p3 = await buy('p3', 'b3');
    expect(p3.priceMillimes, 55000);
    expect(p3.flashSaleId, isNull);
    expect(db.items['s2-2']!.priceMillimes, 55000);
  });

  test('the regular price comes back when the timer ends', () async {
    await start('f1', minutes: 1, quantity: 3);
    now = now.add(const Duration(seconds: 61));
    final p = await buy('p1', 'b1');
    expect(p.priceMillimes, 55000);
    expect(db.flashSales['f1']!.claimed, 0);
    // The timer is over, so a new sale can start.
    expect(await start('f2', item: 's2-3'), isA<Ok<FlashSale>>());
  });

  test('the seller stops the sale early', () async {
    await start('f1');
    expect(
      await sales.end(callerId: 's3', saleId: 'f1'),
      failsWith(RuleCode.notOwner),
    );
    final ended = await sales.end(callerId: 's2', saleId: 'f1');
    expect((ended as Ok<FlashSale>).value.endedAt, now);
    expect(await sales.end(callerId: 's2', saleId: 'f1'), isA<Ok<FlashSale>>());
    expect((await buy('p1', 'b1')).priceMillimes, 55000);
    expect(await sales.watchLatest('l1').first, isNotNull);
  });
}
