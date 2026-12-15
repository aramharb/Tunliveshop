// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'live_filter.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LiveFilter _$LiveFilterFromJson(Map<String, dynamic> json) => _LiveFilter(
  query: json['query'] as String? ?? '',
  category: json['category'] as String?,
  minPriceMillimes: (json['minPriceMillimes'] as num?)?.toInt(),
  maxPriceMillimes: (json['maxPriceMillimes'] as num?)?.toInt(),
  status: $enumDecodeNullable(_$LiveStatusEnumMap, json['status']),
  sellerId: json['sellerId'] as String?,
  sort:
      $enumDecodeNullable(_$LiveSortEnumMap, json['sort']) ?? LiveSort.viewers,
  page: (json['page'] as num?)?.toInt() ?? 1,
);

Map<String, dynamic> _$LiveFilterToJson(_LiveFilter instance) =>
    <String, dynamic>{
      'query': instance.query,
      'category': instance.category,
      'minPriceMillimes': instance.minPriceMillimes,
      'maxPriceMillimes': instance.maxPriceMillimes,
      'status': _$LiveStatusEnumMap[instance.status],
      'sellerId': instance.sellerId,
      'sort': _$LiveSortEnumMap[instance.sort]!,
      'page': instance.page,
    };

const _$LiveStatusEnumMap = {
  LiveStatus.scheduled: 'scheduled',
  LiveStatus.live: 'live',
  LiveStatus.ended: 'ended',
  LiveStatus.cancelled: 'cancelled',
};

const _$LiveSortEnumMap = {
  LiveSort.viewers: 'viewers',
  LiveSort.newest: 'newest',
};
