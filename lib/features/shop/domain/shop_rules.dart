import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/shop/domain/shop.dart';

/// Checks a shop the way the server does, and returns it cleaned (trimmed
/// text, normalized phone), or the first rule it breaks.
Result<Shop> validateShop(Shop shop) {
  final name = shop.name.trim();
  if (name.isEmpty || name.length > 60) {
    return const Err(RuleFailure(RuleCode.invalidName));
  }
  String? phone;
  final rawPhone = shop.contactPhone?.trim() ?? '';
  if (rawPhone.isNotEmpty) {
    phone = normalizeTunisianPhone(rawPhone);
    if (phone == null) return const Err(RuleFailure(RuleCode.invalidPhone));
  }
  bool badFee(int fee) => fee < 0 || fee > maxDeliveryFeeMillimes;
  if (badFee(shop.defaultDeliveryFeeMillimes) ||
      shop.deliveryFees.values.any(badFee)) {
    return const Err(RuleFailure(RuleCode.invalidFee));
  }
  if (shop.freeDeliveryFromMillimes case final free?
      when free < 1 || free > maxFreeDeliveryFromMillimes) {
    return const Err(RuleFailure(RuleCode.invalidFee));
  }
  if (shop.returnWindowDays < 0 || shop.returnWindowDays > 30) {
    return const Err(RuleFailure(RuleCode.invalidRequest));
  }
  if (shop.deliveryDays case final d? when d < 1 || d > maxDeliveryDays) {
    return const Err(RuleFailure(RuleCode.invalidRequest));
  }
  String? clean(String? v) => (v == null || v.trim().isEmpty) ? null : v.trim();
  return Ok(
    shop.copyWith(
      name: name,
      contactPhone: phone,
      description: clean(shop.description),
      city: clean(shop.city),
      deliveryPolicy: clean(shop.deliveryPolicy),
      returnPolicy: clean(shop.returnPolicy),
      exchangePolicy: clean(shop.exchangePolicy),
    ),
  );
}
