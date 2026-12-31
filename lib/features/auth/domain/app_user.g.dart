// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AppUser _$AppUserFromJson(Map<String, dynamic> json) => _AppUser(
  id: json['id'] as String,
  displayName: json['displayName'] as String,
  isSeller: json['isSeller'] as bool? ?? false,
  isAdmin: json['isAdmin'] as bool? ?? false,
  city: json['city'] as String?,
  avatarUrl: json['avatarUrl'] as String?,
  username: json['username'] as String?,
  phone: json['phone'] as String?,
);

Map<String, dynamic> _$AppUserToJson(_AppUser instance) => <String, dynamic>{
  'id': instance.id,
  'displayName': instance.displayName,
  'isSeller': instance.isSeller,
  'isAdmin': instance.isAdmin,
  'city': instance.city,
  'avatarUrl': instance.avatarUrl,
  'username': instance.username,
  'phone': instance.phone,
};
