// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'seller_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SellerItem _$SellerItemFromJson(Map<String, dynamic> json) => _SellerItem(
  id: json['id'] as String,
  sellerId: json['sellerId'] as String,
  code: (json['code'] as num).toInt(),
  title: json['title'] as String,
  category: json['category'] as String,
  priceMillimes: (json['priceMillimes'] as num).toInt(),
  stock: (json['stock'] as num).toInt(),
  sellingMethod:
      $enumDecodeNullable(_$SellingMethodEnumMap, json['sellingMethod']) ??
      SellingMethod.fixedPrice,
  status:
      $enumDecodeNullable(_$ItemStatusEnumMap, json['status']) ??
      ItemStatus.active,
  description: json['description'] as String?,
  size: json['size'] as String?,
  color: json['color'] as String?,
  condition: $enumDecodeNullable(_$ItemConditionEnumMap, json['condition']),
  photoUrls:
      (json['photoUrls'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  tags:
      (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  liveOnly: json['liveOnly'] as bool? ?? false,
  soldCount: (json['soldCount'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$SellerItemToJson(_SellerItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'sellerId': instance.sellerId,
      'code': instance.code,
      'title': instance.title,
      'category': instance.category,
      'priceMillimes': instance.priceMillimes,
      'stock': instance.stock,
      'sellingMethod': _$SellingMethodEnumMap[instance.sellingMethod]!,
      'status': _$ItemStatusEnumMap[instance.status]!,
      'description': instance.description,
      'size': instance.size,
      'color': instance.color,
      'condition': _$ItemConditionEnumMap[instance.condition],
      'photoUrls': instance.photoUrls,
      'tags': instance.tags,
      'liveOnly': instance.liveOnly,
      'soldCount': instance.soldCount,
    };

const _$SellingMethodEnumMap = {
  SellingMethod.fixedPrice: 'fixedPrice',
  SellingMethod.auction: 'auction',
};

const _$ItemStatusEnumMap = {
  ItemStatus.draft: 'draft',
  ItemStatus.active: 'active',
  ItemStatus.inactive: 'inactive',
};

const _$ItemConditionEnumMap = {
  ItemCondition.brandNew: 'brandNew',
  ItemCondition.secondHand: 'secondHand',
};
