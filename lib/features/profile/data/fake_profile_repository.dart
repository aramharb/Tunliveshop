import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/auth/domain/app_user.dart';
import 'package:souk_live/features/profile/data/profile_repository.dart';
import 'package:souk_live/features/profile/domain/delivery_address.dart';
import 'package:souk_live/features/profile/domain/profile_rules.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';

/// Mock-mode profiles and addresses over the shared [FakeBackend].
class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository(this._db);

  final FakeBackend _db;

  @override
  Future<Result<AppUser>> updateProfile({
    required String userId,
    required String displayName,
    required String username,
    String? phone,
    String? avatarUrl,
  }) async {
    await _db.delay();
    final user = _db.users[userId];
    if (user == null) return const Err(RuleFailure(RuleCode.notFound));
    final name = displayName.trim();
    if (name.isEmpty || name.length > 60) {
      return const Err(RuleFailure(RuleCode.invalidName));
    }
    final handle = username.trim().toLowerCase();
    if (!isValidUsername(handle)) {
      return const Err(RuleFailure(RuleCode.invalidUsername));
    }
    final taken = _db.users.values.any(
      (u) => u.id != userId && u.username == handle,
    );
    if (taken) return const Err(RuleFailure(RuleCode.usernameTaken));
    String? normalized;
    if (phone != null && phone.trim().isNotEmpty) {
      normalized = normalizeTunisianPhone(phone);
      if (normalized == null) {
        return const Err(RuleFailure(RuleCode.invalidPhone));
      }
    }
    final updated = user.copyWith(
      displayName: name,
      username: handle,
      phone: normalized,
      avatarUrl: avatarUrl ?? user.avatarUrl,
    );
    _db
      ..users[userId] = updated
      ..notify();
    return Ok(updated);
  }

  List<DeliveryAddress> _of(String userId) =>
      _db.addresses.values.where((a) => a.userId == userId).toList();

  @override
  Stream<List<DeliveryAddress>> watchAddresses(String userId) => _db.watch(() {
    final list = _of(userId);
    // Default first, then oldest first (map keeps insertion order).
    return [
      ...list.where((a) => a.isDefault),
      ...list.where((a) => !a.isDefault),
    ];
  });

  @override
  Future<Result<DeliveryAddress>> saveAddress(DeliveryAddress address) async {
    await _db.delay();
    final existing = _db.addresses[address.id];
    if (existing != null && existing.userId != address.userId) {
      return const Err(RuleFailure(RuleCode.notOwner));
    }
    final checked = validateAddress(address);
    if (checked is! Ok<DeliveryAddress>) return checked;
    final others = _of(address.userId).where((a) => a.id != address.id);
    final makeDefault =
        checked.value.isDefault || !others.any((a) => a.isDefault);
    final saved = checked.value.copyWith(isDefault: makeDefault);
    if (makeDefault) _clearDefault(address.userId);
    _db
      ..addresses[saved.id] = saved
      ..notify();
    return Ok(saved);
  }

  void _clearDefault(String userId) {
    for (final a in _of(userId).where((a) => a.isDefault)) {
      _db.addresses[a.id] = a.copyWith(isDefault: false);
    }
  }

  @override
  Future<Result<void>> deleteAddress({
    required String userId,
    required String addressId,
  }) async {
    await _db.delay();
    final a = _db.addresses[addressId];
    if (a == null) return const Err(RuleFailure(RuleCode.notFound));
    if (a.userId != userId) return const Err(RuleFailure(RuleCode.notOwner));
    _db.addresses.remove(addressId);
    if (a.isDefault) {
      final rest = _of(userId);
      if (rest.isNotEmpty) {
        _db.addresses[rest.first.id] = rest.first.copyWith(isDefault: true);
      }
    }
    _db.notify();
    return const Ok(null);
  }

  @override
  Future<Result<void>> setDefaultAddress({
    required String userId,
    required String addressId,
  }) async {
    await _db.delay();
    final a = _db.addresses[addressId];
    if (a == null) return const Err(RuleFailure(RuleCode.notFound));
    if (a.userId != userId) return const Err(RuleFailure(RuleCode.notOwner));
    _clearDefault(userId);
    _db
      ..addresses[addressId] = a.copyWith(isDefault: true)
      ..notify();
    return const Ok(null);
  }
}
