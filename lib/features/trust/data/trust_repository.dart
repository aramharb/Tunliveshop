import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/trust/domain/account_freeze.dart';
import 'package:souk_live/features/trust/domain/trust.dart';

/// The person's own standing and appeals (P3-12). Real implementation: the
/// `my_trust()` RPC and the `restriction_appeals` table (own insert and
/// read). Limits, rate limits, fraud flags and the audit log live in the
/// database; the owner reads them in the SQL editor.
abstract interface class TrustRepository {
  Stream<MyTrust> watchMyTrust(String userId);

  /// Refused with `invalidAppeal` (length, or nothing to appeal) and
  /// `appealOpen`.
  Future<Result<RestrictionAppeal>> appeal({
    required String userId,
    required String message,
  });

  /// The person's latest hacked-account report, or null. Real
  /// implementation: own row of `account_freezes`.
  Stream<AccountFreeze?> watchMyFreeze(String userId);

  /// "My account was hacked": freezes the shop, lives, open orders and
  /// messages until the owner's check, and ends lives on air
  /// (`report_hacked_account()`). A second report while frozen changes
  /// nothing. Refused with `invalidRequest` for a note over 500 characters.
  Future<Result<AccountFreeze>> reportHacked({
    required String userId,
    String note = '',
  });
}
