// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'live_session.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LiveSession _$LiveSessionFromJson(Map<String, dynamic> json) => _LiveSession(
  id: json['id'] as String,
  sellerId: json['sellerId'] as String,
  title: json['title'] as String,
  category: json['category'] as String,
  status: $enumDecode(_$LiveStatusEnumMap, json['status']),
  viewerCount: (json['viewerCount'] as num?)?.toInt() ?? 0,
  peakViewerCount: (json['peakViewerCount'] as num?)?.toInt() ?? 0,
  thumbnailUrl: json['thumbnailUrl'] as String?,
  scheduledAt: json['scheduledAt'] == null
      ? null
      : DateTime.parse(json['scheduledAt'] as String),
  startedAt: json['startedAt'] == null
      ? null
      : DateTime.parse(json['startedAt'] as String),
  endedAt: json['endedAt'] == null
      ? null
      : DateTime.parse(json['endedAt'] as String),
  description: json['description'] as String?,
  tags:
      (json['tags'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const <String>[],
  productIds:
      (json['productIds'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  verifiedBuyersOnly: json['verifiedBuyersOnly'] as bool? ?? false,
  repeatWeekly: json['repeatWeekly'] as bool? ?? false,
  repeatOf: json['repeatOf'] as String?,
);

Map<String, dynamic> _$LiveSessionToJson(_LiveSession instance) =>
    <String, dynamic>{
      'id': instance.id,
      'sellerId': instance.sellerId,
      'title': instance.title,
      'category': instance.category,
      'status': _$LiveStatusEnumMap[instance.status]!,
      'viewerCount': instance.viewerCount,
      'peakViewerCount': instance.peakViewerCount,
      'thumbnailUrl': instance.thumbnailUrl,
      'scheduledAt': instance.scheduledAt?.toIso8601String(),
      'startedAt': instance.startedAt?.toIso8601String(),
      'endedAt': instance.endedAt?.toIso8601String(),
      'description': instance.description,
      'tags': instance.tags,
      'productIds': instance.productIds,
      'verifiedBuyersOnly': instance.verifiedBuyersOnly,
      'repeatWeekly': instance.repeatWeekly,
      'repeatOf': instance.repeatOf,
    };

const _$LiveStatusEnumMap = {
  LiveStatus.scheduled: 'scheduled',
  LiveStatus.live: 'live',
  LiveStatus.ended: 'ended',
  LiveStatus.cancelled: 'cancelled',
};
