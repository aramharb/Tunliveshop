import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:souk_live/features/profile/domain/tunisia.dart';

part 'delivery_address.freezed.dart';
part 'delivery_address.g.dart';

/// A buyer's delivery address (scope 3.1, 3.9). Phones are stored normalized
/// as `+216XXXXXXXX`.
@freezed
abstract class DeliveryAddress with _$DeliveryAddress {
  const factory DeliveryAddress({
    required String id,
    required String userId,
    required String recipientName,
    required String phone,
    required Governorate governorate,
    required String delegation,
    required String street,
    String? label,
    String? secondPhone,
    String? instructions,
    @Default(false) bool isDefault,
  }) = _DeliveryAddress;

  factory DeliveryAddress.fromJson(Map<String, dynamic> json) =>
      _$DeliveryAddressFromJson(json);
}
