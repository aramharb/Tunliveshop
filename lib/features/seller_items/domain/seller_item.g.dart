// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'seller_item.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SellerItem _$SellerItemFromJson(Map<String, dynamic> json) => _SellerItem(
  id: json['id'] as String,
  sellerId: json['sellerId'] as String,
  title: json['title'] as String,
  priceMillimes: (json['priceMillimes'] as num).toInt(),
  stock: (json['stock'] as num).toInt(),
  size: json['size'] as String?,
  color: json['color'] as String?,
  photoUrl: json['photoUrl'] as String?,
);

Map<String, dynamic> _$SellerItemToJson(_SellerItem instance) =>
    <String, dynamic>{
      'id': instance.id,
      'sellerId': instance.sellerId,
      'title': instance.title,
      'priceMillimes': instance.priceMillimes,
      'stock': instance.stock,
      'size': instance.size,
      'color': instance.color,
      'photoUrl': instance.photoUrl,
    };
