import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/profile/data/fake_profile_repository.dart';
import 'package:souk_live/features/profile/domain/delivery_address.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';

Matcher failsWith(RuleCode code) => isA<Err<Object?>>().having(
  (e) => e.failure,
  'failure',
  isA<RuleFailure>().having((f) => f.code, 'code', code),
);

DeliveryAddress address(
  String id, {
  String userId = 'b2',
  String phone = '98 765 432',
  bool isDefault = false,
}) => DeliveryAddress(
  id: id,
  userId: userId,
  recipientName: 'Mariem',
  phone: phone,
  governorate: Governorate.monastir,
  delegation: 'Monastir',
  street: 'Rue 1',
  isDefault: isDefault,
);

void main() {
  group('Tunisian phone numbers', () {
    test('accepts the usual ways of typing a number', () {
      for (final input in [
        '22123456',
        '22 123 456',
        '+216 22 123 456',
        '0021622123456',
        '21622123456',
        '+216-22-123-456',
      ]) {
        expect(normalizeTunisianPhone(input), '+21622123456', reason: input);
      }
      expect(normalizeTunisianPhone('71 234 567'), '+21671234567');
    });

    test('refuses numbers that are not Tunisian', () {
      for (final input in [
        '1234567',
        '123456789',
        '12345678',
        '+33612345678',
      ]) {
        expect(normalizeTunisianPhone(input), isNull, reason: input);
      }
    });

    test('formats for display', () {
      expect(formatTunisianPhone('+21622123456'), '+216 22 123 456');
    });

    test('Tunisia has 24 governorates', () {
      expect(Governorate.values, hasLength(24));
    });
  });

  group('profile', () {
    late FakeBackend db;
    late FakeProfileRepository repo;
    setUp(() {
      db = FakeBackend(latency: Duration.zero);
      repo = FakeProfileRepository(db);
    });
    tearDown(() => db.dispose());

    test('saves name, username and a normalized phone', () async {
      final r = await repo.updateProfile(
        userId: 'b2',
        displayName: ' Mariem B ',
        username: 'Mariem_b',
        phone: '98 765 432',
      );
      expect(r, isA<Ok<Object?>>());
      final u = db.users['b2']!;
      expect(u.displayName, 'Mariem B');
      expect(u.username, 'mariem_b');
      expect(u.phone, '+21698765432');
    });

    test('refuses a taken username, a bad username and a bad phone', () async {
      expect(
        await repo.updateProfile(
          userId: 'b2',
          displayName: 'Mariem',
          username: 'yassine',
        ),
        failsWith(RuleCode.usernameTaken),
      );
      expect(
        await repo.updateProfile(
          userId: 'b2',
          displayName: 'Mariem',
          username: 'a b',
        ),
        failsWith(RuleCode.invalidUsername),
      );
      expect(
        await repo.updateProfile(
          userId: 'b2',
          displayName: 'Mariem',
          username: 'mariem',
          phone: '12345',
        ),
        failsWith(RuleCode.invalidPhone),
      );
    });
  });

  group('delivery addresses', () {
    late FakeBackend db;
    late FakeProfileRepository repo;
    setUp(() {
      db = FakeBackend(latency: Duration.zero);
      repo = FakeProfileRepository(db);
    });
    tearDown(() => db.dispose());

    List<DeliveryAddress> of(String userId) =>
        db.addresses.values.where((a) => a.userId == userId).toList();

    test('the first address becomes the default, phones normalized', () async {
      final r = await repo.saveAddress(address('x1'));
      expect(r, isA<Ok<DeliveryAddress>>());
      final saved = db.addresses['x1']!;
      expect(saved.isDefault, isTrue);
      expect(saved.phone, '+21698765432');
    });

    test('one default at a time; deleting it moves the default', () async {
      await repo.saveAddress(address('x1'));
      await repo.saveAddress(address('x2'));
      expect(db.addresses['x2']!.isDefault, isFalse);
      await repo.saveAddress(address('x3', isDefault: true));
      expect(of('b2').where((a) => a.isDefault).map((a) => a.id), ['x3']);
      await repo.setDefaultAddress(userId: 'b2', addressId: 'x2');
      expect(of('b2').where((a) => a.isDefault).map((a) => a.id), ['x2']);
      await repo.deleteAddress(userId: 'b2', addressId: 'x2');
      expect(of('b2').where((a) => a.isDefault).map((a) => a.id), ['x1']);
    });

    test('refuses a bad phone, missing fields and another user', () async {
      expect(
        await repo.saveAddress(address('x1', phone: '123')),
        failsWith(RuleCode.invalidPhone),
      );
      expect(
        await repo.saveAddress(address('x1').copyWith(delegation: ' ')),
        failsWith(RuleCode.missingAddressField),
      );
      expect(
        await repo.deleteAddress(userId: 'b2', addressId: 'a-b1-1'),
        failsWith(RuleCode.notOwner),
      );
    });
  });
}
