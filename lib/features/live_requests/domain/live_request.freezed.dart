// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'live_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LiveRequest {

 String get id; String get liveId; String get buyerId; String get itemId; LiveRequestStatus get status; DateTime get createdAt; String? get note;
/// Create a copy of LiveRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LiveRequestCopyWith<LiveRequest> get copyWith => _$LiveRequestCopyWithImpl<LiveRequest>(this as LiveRequest, _$identity);

  /// Serializes this LiveRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LiveRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LiveRequest&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.liveId, _this.liveId) || other.liveId == _this.liveId)&&(identical(other.buyerId, _this.buyerId) || other.buyerId == _this.buyerId)&&(identical(other.itemId, _this.itemId) || other.itemId == _this.itemId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.note, _this.note) || other.note == _this.note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LiveRequest;
  return Object.hash(runtimeType,_this.id,_this.liveId,_this.buyerId,_this.itemId,_this.status,_this.createdAt,_this.note);
}

@override
String toString() {
  final _this = this as LiveRequest;
  return 'LiveRequest(id: ${_this.id}, liveId: ${_this.liveId}, buyerId: ${_this.buyerId}, itemId: ${_this.itemId}, status: ${_this.status}, createdAt: ${_this.createdAt}, note: ${_this.note})';
}


}

/// @nodoc
abstract mixin class $LiveRequestCopyWith<$Res>  {
  factory $LiveRequestCopyWith(LiveRequest value, $Res Function(LiveRequest) _then) = _$LiveRequestCopyWithImpl;
@useResult
$Res call({
 String id, String liveId, String buyerId, String itemId, LiveRequestStatus status, DateTime createdAt, String? note
});




}
/// @nodoc
class _$LiveRequestCopyWithImpl<$Res>
    implements $LiveRequestCopyWith<$Res> {
  _$LiveRequestCopyWithImpl(this._self, this._then);

  final LiveRequest _self;
  final $Res Function(LiveRequest) _then;

/// Create a copy of LiveRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? liveId = null,Object? buyerId = null,Object? itemId = null,Object? status = null,Object? createdAt = null,Object? note = freezed,}) {
  return _then(LiveRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,liveId: null == liveId ? _self.liveId : liveId // ignore: cast_nullable_to_non_nullable
as String,buyerId: null == buyerId ? _self.buyerId : buyerId // ignore: cast_nullable_to_non_nullable
as String,itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as LiveRequestStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [LiveRequest].
extension LiveRequestPatterns on LiveRequest {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LiveRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LiveRequest() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LiveRequest value)  $default,){
final _that = this;
switch (_that) {
case _LiveRequest():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LiveRequest value)?  $default,){
final _that = this;
switch (_that) {
case _LiveRequest() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String liveId,  String buyerId,  String itemId,  LiveRequestStatus status,  DateTime createdAt,  String? note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LiveRequest() when $default != null:
return $default(_that.id,_that.liveId,_that.buyerId,_that.itemId,_that.status,_that.createdAt,_that.note);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String liveId,  String buyerId,  String itemId,  LiveRequestStatus status,  DateTime createdAt,  String? note)  $default,) {final _that = this;
switch (_that) {
case _LiveRequest():
return $default(_that.id,_that.liveId,_that.buyerId,_that.itemId,_that.status,_that.createdAt,_that.note);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String liveId,  String buyerId,  String itemId,  LiveRequestStatus status,  DateTime createdAt,  String? note)?  $default,) {final _that = this;
switch (_that) {
case _LiveRequest() when $default != null:
return $default(_that.id,_that.liveId,_that.buyerId,_that.itemId,_that.status,_that.createdAt,_that.note);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LiveRequest implements LiveRequest {
  const _LiveRequest({required this.id, required this.liveId, required this.buyerId, required this.itemId, required this.status, required this.createdAt, this.note});
  factory _LiveRequest.fromJson(Map<String, dynamic> json) => _$LiveRequestFromJson(json);

@override final  String id;
@override final  String liveId;
@override final  String buyerId;
@override final  String itemId;
@override final  LiveRequestStatus status;
@override final  DateTime createdAt;
@override final  String? note;

/// Create a copy of LiveRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LiveRequestCopyWith<_LiveRequest> get copyWith => __$LiveRequestCopyWithImpl<_LiveRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LiveRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LiveRequest&&(identical(other.id, id) || other.id == id)&&(identical(other.liveId, liveId) || other.liveId == liveId)&&(identical(other.buyerId, buyerId) || other.buyerId == buyerId)&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,liveId,buyerId,itemId,status,createdAt,note);
}

@override
String toString() {
    return 'LiveRequest(id: $id, liveId: $liveId, buyerId: $buyerId, itemId: $itemId, status: $status, createdAt: $createdAt, note: $note)';
}


}

/// @nodoc
abstract mixin class _$LiveRequestCopyWith<$Res> implements $LiveRequestCopyWith<$Res> {
  factory _$LiveRequestCopyWith(_LiveRequest value, $Res Function(_LiveRequest) _then) = __$LiveRequestCopyWithImpl;
@override @useResult
$Res call({
 String id, String liveId, String buyerId, String itemId, LiveRequestStatus status, DateTime createdAt, String? note
});




}
/// @nodoc
class __$LiveRequestCopyWithImpl<$Res>
    implements _$LiveRequestCopyWith<$Res> {
  __$LiveRequestCopyWithImpl(this._self, this._then);

  final _LiveRequest _self;
  final $Res Function(_LiveRequest) _then;

/// Create a copy of LiveRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? liveId = null,Object? buyerId = null,Object? itemId = null,Object? status = null,Object? createdAt = null,Object? note = freezed,}) {
  return _then(_LiveRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,liveId: null == liveId ? _self.liveId : liveId // ignore: cast_nullable_to_non_nullable
as String,buyerId: null == buyerId ? _self.buyerId : buyerId // ignore: cast_nullable_to_non_nullable
as String,itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as LiveRequestStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
