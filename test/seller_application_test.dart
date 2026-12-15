import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/seller_application/data/fake_seller_application_repository.dart';
import 'package:souk_live/features/seller_application/domain/seller_application.dart';

import 'profile_test.dart' show failsWith;

/// P2-08: applying to sell; the owner's review is done by hand.
void main() {
  const draft = ApplicationDraft(
    shopName: '  Fripe Amel ',
    phone: '98 123 456',
    governorate: Governorate.tunis,
    idFrontPath: 'front.jpg',
    idBackPath: 'back.jpg',
    businessName: 'ignored',
    registrationNumber: 'ignored',
  );

  group('checkApplication', () {
    test('cleans a person', () {
      final d = checkApplication(draft)!;
      expect(d.shopName, 'Fripe Amel');
      expect(d.phone, '+21698123456');
      expect((d.businessName, d.registrationNumber), (null, null));
    });

    test('a company needs its name and registration', () {
      final company = draft.copyWith(businessKind: BusinessKind.company);
      expect(checkApplication(company.copyWith(businessName: ' ')), isNull);
      expect(
        checkApplication(company.copyWith(registrationNumber: 'B')),
        isNull,
      );
      final ok = checkApplication(
        company.copyWith(businessName: 'Amel SARL', registrationNumber: 'B012'),
      )!;
      expect((ok.businessName, ok.registrationNumber), ('Amel SARL', 'B012'));
    });

    test('refuses a short name, a bad phone or a missing photo', () {
      expect(checkApplication(draft.copyWith(shopName: 'A')), isNull);
      expect(checkApplication(draft.copyWith(shopName: 'A' * 61)), isNull);
      expect(checkApplication(draft.copyWith(phone: '12')), isNull);
      expect(checkApplication(draft.copyWith(idBackPath: '')), isNull);
    });
  });

  group('FakeSellerApplicationRepository', () {
    late FakeBackend db;
    late FakeSellerApplicationRepository repo;
    var now = DateTime(2026, 12, 16, 10);
    setUp(() {
      now = DateTime(2026, 12, 16, 10);
      db = FakeBackend(latency: Duration.zero, clock: () => now);
      repo = FakeSellerApplicationRepository(db);
    });

    test('one pending at a time, idempotent, sellers cannot apply', () async {
      expect(await repo.watchLatest('b1').first, isNull);
      final first = await repo.submit(
        applicationId: 'a1',
        userId: 'b1',
        draft: draft,
      );
      expect(
        (first as Ok<SellerApplication>).value.status,
        ApplicationStatus.pending,
      );
      expect(
        await repo.submit(applicationId: 'a1', userId: 'b1', draft: draft),
        isA<Ok<SellerApplication>>(),
      );
      expect(
        await repo.submit(applicationId: 'a2', userId: 'b1', draft: draft),
        failsWith(RuleCode.applicationOpen),
      );
      expect(
        await repo.submit(applicationId: 'a3', userId: 's1', draft: draft),
        failsWith(RuleCode.alreadySeller),
      );
      expect(
        await repo.submit(
          applicationId: 'a4',
          userId: 'b2',
          draft: draft.copyWith(phone: 'x'),
        ),
        failsWith(RuleCode.invalidRequest),
      );
    });

    test('a refusal needs a reason; an approval opens the shop', () async {
      await repo.submit(applicationId: 'a1', userId: 'b1', draft: draft);
      expect(
        repo.review('a1', approve: false),
        failsWith(RuleCode.invalidRequest),
      );
      repo.review('a1', approve: false, note: 'Taswira mech wadh7a');
      final refused = (await repo.watchLatest('b1').first)!;
      expect(refused.status, ApplicationStatus.refused);
      expect(refused.ownerNote, 'Taswira mech wadh7a');
      expect(db.users['b1']!.isSeller, isFalse);

      now = now.add(const Duration(minutes: 1));
      await repo.submit(applicationId: 'a2', userId: 'b1', draft: draft);
      expect((await repo.watchLatest('b1').first)!.id, 'a2');
      repo.review('a2', approve: true);
      expect(db.users['b1']!.isSeller, isTrue);
      expect(db.shops['b1']!.name, 'Fripe Amel');
      expect(
        repo.review('a2', approve: true),
        failsWith(RuleCode.invalidRequest),
      );
    });
  });
}
