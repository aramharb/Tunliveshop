import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_user.freezed.dart';
part 'app_user.g.dart';

/// A signed-in person. Selling is a capability on the same account.
@freezed
abstract class AppUser with _$AppUser {
  const factory AppUser({
    required String id,
    required String displayName,
    @Default(false) bool isSeller,
    String? city,
    String? avatarUrl,

    /// Unique handle, see `isValidUsername`.
    String? username,

    /// `+216XXXXXXXX`, see `normalizeTunisianPhone`.
    String? phone,
  }) = _AppUser;

  factory AppUser.fromJson(Map<String, dynamic> json) =>
      _$AppUserFromJson(json);
}
