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
  thumbnailUrl: json['thumbnailUrl'] as String?,
  scheduledAt: json['scheduledAt'] == null
      ? null
      : DateTime.parse(json['scheduledAt'] as String),
);

Map<String, dynamic> _$LiveSessionToJson(_LiveSession instance) =>
    <String, dynamic>{
      'id': instance.id,
      'sellerId': instance.sellerId,
      'title': instance.title,
      'category': instance.category,
      'status': _$LiveStatusEnumMap[instance.status]!,
      'viewerCount': instance.viewerCount,
      'thumbnailUrl': instance.thumbnailUrl,
      'scheduledAt': instance.scheduledAt?.toIso8601String(),
    };

const _$LiveStatusEnumMap = {
  LiveStatus.scheduled: 'scheduled',
  LiveStatus.live: 'live',
  LiveStatus.ended: 'ended',
};
