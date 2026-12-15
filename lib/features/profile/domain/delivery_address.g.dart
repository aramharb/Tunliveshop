// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'delivery_address.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DeliveryAddress _$DeliveryAddressFromJson(Map<String, dynamic> json) =>
    _DeliveryAddress(
      id: json['id'] as String,
      userId: json['userId'] as String,
      recipientName: json['recipientName'] as String,
      phone: json['phone'] as String,
      governorate: $enumDecode(_$GovernorateEnumMap, json['governorate']),
      delegation: json['delegation'] as String,
      street: json['street'] as String,
      label: json['label'] as String?,
      secondPhone: json['secondPhone'] as String?,
      instructions: json['instructions'] as String?,
      isDefault: json['isDefault'] as bool? ?? false,
    );

Map<String, dynamic> _$DeliveryAddressToJson(_DeliveryAddress instance) =>
    <String, dynamic>{
      'id': instance.id,
      'userId': instance.userId,
      'recipientName': instance.recipientName,
      'phone': instance.phone,
      'governorate': _$GovernorateEnumMap[instance.governorate]!,
      'delegation': instance.delegation,
      'street': instance.street,
      'label': instance.label,
      'secondPhone': instance.secondPhone,
      'instructions': instance.instructions,
      'isDefault': instance.isDefault,
    };

const _$GovernorateEnumMap = {
  Governorate.tunis: 'tunis',
  Governorate.ariana: 'ariana',
  Governorate.benArous: 'benArous',
  Governorate.manouba: 'manouba',
  Governorate.nabeul: 'nabeul',
  Governorate.zaghouan: 'zaghouan',
  Governorate.bizerte: 'bizerte',
  Governorate.beja: 'beja',
  Governorate.jendouba: 'jendouba',
  Governorate.kef: 'kef',
  Governorate.siliana: 'siliana',
  Governorate.sousse: 'sousse',
  Governorate.monastir: 'monastir',
  Governorate.mahdia: 'mahdia',
  Governorate.sfax: 'sfax',
  Governorate.kairouan: 'kairouan',
  Governorate.kasserine: 'kasserine',
  Governorate.sidiBouzid: 'sidiBouzid',
  Governorate.gabes: 'gabes',
  Governorate.medenine: 'medenine',
  Governorate.tataouine: 'tataouine',
  Governorate.gafsa: 'gafsa',
  Governorate.tozeur: 'tozeur',
  Governorate.kebili: 'kebili',
};
