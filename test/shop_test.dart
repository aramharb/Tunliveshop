import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/shop/data/fake_shop_repository.dart';
import 'package:souk_live/features/shop/domain/shop.dart';

import 'profile_test.dart' show failsWith;

void main() {
  group('dinars typed by users', () {
    test('reads the usual forms as millimes', () {
      expect(parseDinars('7'), 7000);
      expect(parseDinars('7.5'), 7500);
      expect(parseDinars('7,500'), 7500);
      expect(parseDinars('12.345 DT'), 12345);
      expect(parseDinars('0'), 0);
      expect(parseDinars('7.5555'), isNull);
      expect(parseDinars('-3'), isNull);
      expect(parseDinars('abc'), isNull);
    });

    test('writes millimes back for a field', () {
      expect(millimesToInput(7000), '7');
      expect(millimesToInput(7500), '7.5');
      expect(millimesToInput(12345), '12.345');
    });
  });

  group('shop', () {
    late FakeBackend db;
    late FakeShopRepository repo;
    setUp(() {
      db = FakeBackend(latency: Duration.zero);
      repo = FakeShopRepository(db);
    });
    tearDown(() => db.dispose());

    test('seller saves a shop; fee per governorate falls back', () async {
      final r = await repo.saveShop(
        callerId: 's1',
        shop: const Shop(
          sellerId: 's1',
          name: ' Boutique Lina ',
          contactPhone: '22 333 444',
          defaultDeliveryFeeMillimes: 8000,
          deliveryFees: {Governorate.tunis: 5000},
        ),
      );
      expect(r, isA<Ok<Shop>>());
      final shop = db.shops['s1']!;
      expect(shop.name, 'Boutique Lina');
      expect(shop.contactPhone, '+21622333444');
      expect(deliveryFeeFor(shop, Governorate.tunis), 5000);
      expect(deliveryFeeFor(shop, Governorate.sfax), 8000);
    });

    test('refuses buyers, other sellers, empty names and bad fees', () async {
      expect(
        await repo.saveShop(
          callerId: 'b1',
          shop: const Shop(sellerId: 'b1', name: 'X'),
        ),
        failsWith(RuleCode.notOwner),
      );
      expect(
        await repo.saveShop(
          callerId: 's1',
          shop: const Shop(sellerId: 's2', name: 'X'),
        ),
        failsWith(RuleCode.notOwner),
      );
      expect(
        await repo.saveShop(
          callerId: 's1',
          shop: const Shop(sellerId: 's1', name: '  '),
        ),
        failsWith(RuleCode.invalidName),
      );
      expect(
        await repo.saveShop(
          callerId: 's1',
          shop: const Shop(
            sellerId: 's1',
            name: 'X',
            deliveryFees: {Governorate.sfax: 150000},
          ),
        ),
        failsWith(RuleCode.invalidFee),
      );
    });
  });
}
