// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'live_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_LiveRequest _$LiveRequestFromJson(Map<String, dynamic> json) => _LiveRequest(
  id: json['id'] as String,
  liveId: json['liveId'] as String,
  buyerId: json['buyerId'] as String,
  itemId: json['itemId'] as String,
  status: $enumDecode(_$LiveRequestStatusEnumMap, json['status']),
  createdAt: DateTime.parse(json['createdAt'] as String),
  note: json['note'] as String?,
);

Map<String, dynamic> _$LiveRequestToJson(_LiveRequest instance) =>
    <String, dynamic>{
      'id': instance.id,
      'liveId': instance.liveId,
      'buyerId': instance.buyerId,
      'itemId': instance.itemId,
      'status': _$LiveRequestStatusEnumMap[instance.status]!,
      'createdAt': instance.createdAt.toIso8601String(),
      'note': instance.note,
    };

const _$LiveRequestStatusEnumMap = {
  LiveRequestStatus.pending: 'pending',
  LiveRequestStatus.held: 'held',
  LiveRequestStatus.accepted: 'accepted',
  LiveRequestStatus.rejected: 'rejected',
};
