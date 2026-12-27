// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'voice_command.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ProductVoiceCommand _$ProductVoiceCommandFromJson(Map<String, dynamic> json) =>
    ProductVoiceCommand(
      code: (json['code'] as num).toInt(),
      priceMillimes: (json['priceMillimes'] as num?)?.toInt(),
      quantity: (json['quantity'] as num?)?.toInt(),
      $type: json['type'] as String?,
    );

Map<String, dynamic> _$ProductVoiceCommandToJson(
  ProductVoiceCommand instance,
) => <String, dynamic>{
  'code': instance.code,
  'priceMillimes': instance.priceMillimes,
  'quantity': instance.quantity,
  'type': instance.$type,
};

NextVoiceCommand _$NextVoiceCommandFromJson(Map<String, dynamic> json) =>
    NextVoiceCommand($type: json['type'] as String?);

Map<String, dynamic> _$NextVoiceCommandToJson(NextVoiceCommand instance) =>
    <String, dynamic>{'type': instance.$type};

CancelVoiceCommand _$CancelVoiceCommandFromJson(Map<String, dynamic> json) =>
    CancelVoiceCommand($type: json['type'] as String?);

Map<String, dynamic> _$CancelVoiceCommandToJson(CancelVoiceCommand instance) =>
    <String, dynamic>{'type': instance.$type};
