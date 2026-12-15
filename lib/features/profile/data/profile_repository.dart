import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/auth/domain/app_user.dart';
import 'package:souk_live/features/profile/domain/delivery_address.dart';

/// A person's profile and delivery addresses (scope 3.1). Real
/// implementation: `profiles` and `addresses` tables in Supabase (P1-15).
abstract interface class ProfileRepository {
  /// Saves name, username, phone and picture. [phone] may be typed in any
  /// usual form; it is stored as `+216XXXXXXXX`. Refuses a taken username.
  Future<Result<AppUser>> updateProfile({
    required String userId,
    required String displayName,
    required String username,
    String? phone,
    String? avatarUrl,
  });

  /// Addresses of [userId], the default first.
  Stream<List<DeliveryAddress>> watchAddresses(String userId);

  /// Creates or updates an address. Phones are normalized; the first
  /// address, or one saved with `isDefault`, becomes the only default.
  Future<Result<DeliveryAddress>> saveAddress(DeliveryAddress address);

  /// Deletes an address; if it was the default, the oldest remaining one
  /// becomes the default.
  Future<Result<void>> deleteAddress({
    required String userId,
    required String addressId,
  });

  Future<Result<void>> setDefaultAddress({
    required String userId,
    required String addressId,
  });
}
