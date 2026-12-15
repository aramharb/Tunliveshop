import 'package:souk_live/core/result.dart';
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
}
