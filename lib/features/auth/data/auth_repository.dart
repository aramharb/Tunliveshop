import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/auth/domain/app_user.dart';

/// Accounts and sessions. Real implementation: Supabase Auth with Google
/// sign-in (ADR 0006), added in Milestone 4.
abstract interface class AuthRepository {
  Stream<AppUser?> watchUser();

  AppUser? get currentUser;

  /// Dev builds only: sign in as a fake buyer or seller without any keys.
  Future<Result<AppUser>> signInDev({required bool asSeller});

  /// Mock and dev builds only: sign in as the admin (scope 18.7).
  Future<Result<AppUser>> signInDevAdmin();

  Future<void> signOut();

  /// Ends FripiLive on every other phone or browser signed in to this
  /// account, and keeps this one (Supabase `signOut(scope: others)`).
  Future<Result<void>> signOutOtherDevices();
}
