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
  size: json['size'] as String?,
  color: json['color'] as String?,
  condition: json['condition'] as String?,
  photoUrl: json['photoUrl'] as String?,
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
      'size': instance.size,
      'color': instance.color,
      'condition': instance.condition,
      'photoUrl': instance.photoUrl,
    };

const _$SellingMethodEnumMap = {
  SellingMethod.fixedPrice: 'fixedPrice',
  SellingMethod.auction: 'auction',
};
