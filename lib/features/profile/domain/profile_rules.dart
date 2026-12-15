import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/profile/domain/delivery_address.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';

/// Checks an address the way the server does, and returns it with its phones
/// normalized, or the first rule it breaks.
Result<DeliveryAddress> validateAddress(DeliveryAddress a) {
  if (a.recipientName.trim().isEmpty ||
      a.delegation.trim().isEmpty ||
      a.street.trim().isEmpty) {
    return const Err(RuleFailure(RuleCode.missingAddressField));
  }
  final phone = normalizeTunisianPhone(a.phone);
  if (phone == null) return const Err(RuleFailure(RuleCode.invalidPhone));
  String? second;
  final rawSecond = a.secondPhone?.trim() ?? '';
  if (rawSecond.isNotEmpty) {
    second = normalizeTunisianPhone(rawSecond);
    if (second == null) return const Err(RuleFailure(RuleCode.invalidPhone));
  }
  String? clean(String? v) => (v == null || v.trim().isEmpty) ? null : v.trim();
  return Ok(
    a.copyWith(
      recipientName: a.recipientName.trim(),
      delegation: a.delegation.trim(),
      street: a.street.trim(),
      phone: phone,
      secondPhone: second,
      label: clean(a.label),
      instructions: clean(a.instructions),
    ),
  );
}
