// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'live_filter.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LiveFilter _$LiveFilterFromJson(Map<String, dynamic> json) => _LiveFilter(
  query: json['query'] as String? ?? '',
  category: json['category'] as String?,
  tags:
      (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  minPriceMillimes: (json['minPriceMillimes'] as num?)?.toInt(),
  maxPriceMillimes: (json['maxPriceMillimes'] as num?)?.toInt(),
  status: $enumDecodeNullable(_$LiveStatusEnumMap, json['status']),
  sellerId: json['sellerId'] as String?,
  governorate: $enumDecodeNullable(_$GovernorateEnumMap, json['governorate']),
  minRating: (json['minRating'] as num?)?.toDouble(),
  format: $enumDecodeNullable(_$SellingMethodEnumMap, json['format']),
  sort:
      $enumDecodeNullable(_$LiveSortEnumMap, json['sort']) ?? LiveSort.viewers,
  page: (json['page'] as num?)?.toInt() ?? 1,
);

Map<String, dynamic> _$LiveFilterToJson(_LiveFilter instance) =>
    <String, dynamic>{
      'query': instance.query,
      'category': instance.category,
      'tags': instance.tags,
      'minPriceMillimes': instance.minPriceMillimes,
      'maxPriceMillimes': instance.maxPriceMillimes,
      'status': _$LiveStatusEnumMap[instance.status],
      'sellerId': instance.sellerId,
      'governorate': _$GovernorateEnumMap[instance.governorate],
      'minRating': instance.minRating,
      'format': _$SellingMethodEnumMap[instance.format],
      'sort': _$LiveSortEnumMap[instance.sort]!,
      'page': instance.page,
    };

const _$LiveStatusEnumMap = {
  LiveStatus.scheduled: 'scheduled',
  LiveStatus.live: 'live',
  LiveStatus.ended: 'ended',
  LiveStatus.cancelled: 'cancelled',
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

const _$SellingMethodEnumMap = {
  SellingMethod.fixedPrice: 'fixedPrice',
  SellingMethod.auction: 'auction',
};

const _$LiveSortEnumMap = {
  LiveSort.viewers: 'viewers',
  LiveSort.newest: 'newest',
};
