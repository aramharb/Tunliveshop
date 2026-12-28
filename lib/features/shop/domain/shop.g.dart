// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shop.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Shop _$ShopFromJson(Map<String, dynamic> json) => _Shop(
  sellerId: json['sellerId'] as String,
  name: json['name'] as String,
  description: json['description'] as String?,
  logoUrl: json['logoUrl'] as String?,
  coverUrl: json['coverUrl'] as String?,
  categories:
      (json['categories'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  conditions:
      (json['conditions'] as List<dynamic>?)
          ?.map((e) => $enumDecode(_$ItemConditionEnumMap, e))
          .toList() ??
      const <ItemCondition>[],
  contactPhone: json['contactPhone'] as String?,
  governorate: $enumDecodeNullable(_$GovernorateEnumMap, json['governorate']),
  city: json['city'] as String?,
  defaultDeliveryFeeMillimes:
      (json['defaultDeliveryFeeMillimes'] as num?)?.toInt() ?? 7000,
  deliveryFees:
      (json['deliveryFees'] as Map<String, dynamic>?)?.map(
        (k, e) =>
            MapEntry($enumDecode(_$GovernorateEnumMap, k), (e as num).toInt()),
      ) ??
      const <Governorate, int>{},
  deliveryPolicy: json['deliveryPolicy'] as String?,
  returnPolicy: json['returnPolicy'] as String?,
  exchangePolicy: json['exchangePolicy'] as String?,
  freeDeliveryFromMillimes: (json['freeDeliveryFromMillimes'] as num?)?.toInt(),
  returnWindowDays: (json['returnWindowDays'] as num?)?.toInt() ?? 7,
  deliveryDays: (json['deliveryDays'] as num?)?.toInt(),
  createdAt: json['createdAt'] == null
      ? null
      : DateTime.parse(json['createdAt'] as String),
);

Map<String, dynamic> _$ShopToJson(_Shop instance) => <String, dynamic>{
  'sellerId': instance.sellerId,
  'name': instance.name,
  'description': instance.description,
  'logoUrl': instance.logoUrl,
  'coverUrl': instance.coverUrl,
  'categories': instance.categories,
  'conditions': instance.conditions
      .map((e) => _$ItemConditionEnumMap[e]!)
      .toList(),
  'contactPhone': instance.contactPhone,
  'governorate': _$GovernorateEnumMap[instance.governorate],
  'city': instance.city,
  'defaultDeliveryFeeMillimes': instance.defaultDeliveryFeeMillimes,
  'deliveryFees': instance.deliveryFees.map(
    (k, e) => MapEntry(_$GovernorateEnumMap[k]!, e),
  ),
  'deliveryPolicy': instance.deliveryPolicy,
  'returnPolicy': instance.returnPolicy,
  'exchangePolicy': instance.exchangePolicy,
  'freeDeliveryFromMillimes': instance.freeDeliveryFromMillimes,
  'returnWindowDays': instance.returnWindowDays,
  'deliveryDays': instance.deliveryDays,
  'createdAt': instance.createdAt?.toIso8601String(),
};

const _$ItemConditionEnumMap = {
  ItemCondition.brandNew: 'brandNew',
  ItemCondition.secondHand: 'secondHand',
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
