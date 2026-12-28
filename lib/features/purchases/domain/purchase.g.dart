// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'purchase.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Purchase _$PurchaseFromJson(Map<String, dynamic> json) => _Purchase(
  id: json['id'] as String,
  liveId: json['liveId'] as String?,
  itemId: json['itemId'] as String,
  buyerId: json['buyerId'] as String,
  sellerId: json['sellerId'] as String,
  priceMillimes: (json['priceMillimes'] as num).toInt(),
  position: (json['position'] as num).toInt(),
  status: $enumDecode(_$PurchaseStatusEnumMap, json['status']),
  createdAt: DateTime.parse(json['createdAt'] as String),
  auctionId: json['auctionId'] as String?,
  flashSaleId: json['flashSaleId'] as String?,
  offerId: json['offerId'] as String?,
  orderId: json['orderId'] as String?,
);

Map<String, dynamic> _$PurchaseToJson(_Purchase instance) => <String, dynamic>{
  'id': instance.id,
  'liveId': instance.liveId,
  'itemId': instance.itemId,
  'buyerId': instance.buyerId,
  'sellerId': instance.sellerId,
  'priceMillimes': instance.priceMillimes,
  'position': instance.position,
  'status': _$PurchaseStatusEnumMap[instance.status]!,
  'createdAt': instance.createdAt.toIso8601String(),
  'auctionId': instance.auctionId,
  'flashSaleId': instance.flashSaleId,
  'offerId': instance.offerId,
  'orderId': instance.orderId,
};

const _$PurchaseStatusEnumMap = {
  PurchaseStatus.reserved: 'reserved',
  PurchaseStatus.backup: 'backup',
  PurchaseStatus.released: 'released',
};
