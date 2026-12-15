import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:souk_live/features/profile/domain/tunisia.dart';

part 'seller_application.freezed.dart';

enum ApplicationStatus { pending, approved, refused }

enum BusinessKind { individual, company }

/// A buyer's request to sell on FripiLive (P2-08, scope 2.1 and 4.5). The
/// owner reviews it by hand (section 18.2); an approval makes the user a
/// seller and opens their shop with [shopName].
@freezed
abstract class SellerApplication with _$SellerApplication {
  const factory SellerApplication({
    required String id,
    required String userId,
    required String shopName,

    /// `+216XXXXXXXX`.
    required String phone,
    required Governorate governorate,
    required String idFrontPath,
    required String idBackPath,
    required DateTime createdAt,
    @Default(BusinessKind.individual) BusinessKind businessKind,
    String? businessName,
    String? registrationNumber,
    String? selfiePath,
    @Default(ApplicationStatus.pending) ApplicationStatus status,

    /// The owner's reason when refused.
    String? ownerNote,
    DateTime? reviewedAt,
  }) = _SellerApplication;
}

/// What the applicant typed, checked by [checkApplication] like the server's
/// `submit_seller_application`.
@freezed
abstract class ApplicationDraft with _$ApplicationDraft {
  const factory ApplicationDraft({
    required String shopName,
    required String phone,
    required Governorate governorate,
    required String idFrontPath,
    required String idBackPath,
    @Default(BusinessKind.individual) BusinessKind businessKind,
    String? businessName,
    String? registrationNumber,
    String? selfiePath,
  }) = _ApplicationDraft;
}

/// The draft cleaned (trimmed, phone as `+216…`, company fields dropped for a
/// person), or null when something is missing or too long.
ApplicationDraft? checkApplication(ApplicationDraft d) {
  final name = d.shopName.trim();
  final phone = normalizeTunisianPhone(d.phone);
  final company = d.businessKind == BusinessKind.company;
  final business = d.businessName?.trim() ?? '';
  final registration = d.registrationNumber?.trim() ?? '';
  if (name.runes.length < 2 ||
      name.runes.length > 60 ||
      phone == null ||
      d.idFrontPath.isEmpty ||
      d.idBackPath.isEmpty ||
      (company &&
          (business.runes.length < 2 ||
              business.runes.length > 100 ||
              registration.length < 3 ||
              registration.length > 30))) {
    return null;
  }
  return d.copyWith(
    shopName: name,
    phone: phone,
    businessName: company ? business : null,
    registrationNumber: company ? registration : null,
  );
}
