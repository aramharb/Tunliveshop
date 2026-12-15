// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'order_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$OrderRequest {

 String get id; String get orderId; String get buyerId; String get sellerId; RequestKind get kind; RequestReason get reason; String get details; DateTime get createdAt; DateTime get updatedAt; String? get purchaseId; List<String> get photoUrls; bool get wantsReturn; RequestStatus get status; String? get sellerNote; int? get refundMillimes; String? get updatedBy;
/// Create a copy of OrderRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderRequestCopyWith<OrderRequest> get copyWith => _$OrderRequestCopyWithImpl<OrderRequest>(this as OrderRequest, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OrderRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderRequest&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.orderId, _this.orderId) || other.orderId == _this.orderId)&&(identical(other.buyerId, _this.buyerId) || other.buyerId == _this.buyerId)&&(identical(other.sellerId, _this.sellerId) || other.sellerId == _this.sellerId)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.details, _this.details) || other.details == _this.details)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.purchaseId, _this.purchaseId) || other.purchaseId == _this.purchaseId)&&const DeepCollectionEquality().equals(other.photoUrls, _this.photoUrls)&&(identical(other.wantsReturn, _this.wantsReturn) || other.wantsReturn == _this.wantsReturn)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.sellerNote, _this.sellerNote) || other.sellerNote == _this.sellerNote)&&(identical(other.refundMillimes, _this.refundMillimes) || other.refundMillimes == _this.refundMillimes)&&(identical(other.updatedBy, _this.updatedBy) || other.updatedBy == _this.updatedBy));
}


@override
int get hashCode {
  final _this = this as OrderRequest;
  return Object.hash(runtimeType,_this.id,_this.orderId,_this.buyerId,_this.sellerId,_this.kind,_this.reason,_this.details,_this.createdAt,_this.updatedAt,_this.purchaseId,const DeepCollectionEquality().hash(_this.photoUrls),_this.wantsReturn,_this.status,_this.sellerNote,_this.refundMillimes,_this.updatedBy);
}

@override
String toString() {
  final _this = this as OrderRequest;
  return 'OrderRequest(id: ${_this.id}, orderId: ${_this.orderId}, buyerId: ${_this.buyerId}, sellerId: ${_this.sellerId}, kind: ${_this.kind}, reason: ${_this.reason}, details: ${_this.details}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, purchaseId: ${_this.purchaseId}, photoUrls: ${_this.photoUrls}, wantsReturn: ${_this.wantsReturn}, status: ${_this.status}, sellerNote: ${_this.sellerNote}, refundMillimes: ${_this.refundMillimes}, updatedBy: ${_this.updatedBy})';
}


}

/// @nodoc
abstract mixin class $OrderRequestCopyWith<$Res>  {
  factory $OrderRequestCopyWith(OrderRequest value, $Res Function(OrderRequest) _then) = _$OrderRequestCopyWithImpl;
@useResult
$Res call({
 String id, String orderId, String buyerId, String sellerId, RequestKind kind, RequestReason reason, String details, DateTime createdAt, DateTime updatedAt, String? purchaseId, List<String> photoUrls, bool wantsReturn, RequestStatus status, String? sellerNote, int? refundMillimes, String? updatedBy
});




}
/// @nodoc
class _$OrderRequestCopyWithImpl<$Res>
    implements $OrderRequestCopyWith<$Res> {
  _$OrderRequestCopyWithImpl(this._self, this._then);

  final OrderRequest _self;
  final $Res Function(OrderRequest) _then;

/// Create a copy of OrderRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? orderId = null,Object? buyerId = null,Object? sellerId = null,Object? kind = null,Object? reason = null,Object? details = null,Object? createdAt = null,Object? updatedAt = null,Object? purchaseId = freezed,Object? photoUrls = null,Object? wantsReturn = null,Object? status = null,Object? sellerNote = freezed,Object? refundMillimes = freezed,Object? updatedBy = freezed,}) {
  return _then(OrderRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String,buyerId: null == buyerId ? _self.buyerId : buyerId // ignore: cast_nullable_to_non_nullable
as String,sellerId: null == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as RequestKind,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as RequestReason,details: null == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,purchaseId: freezed == purchaseId ? _self.purchaseId : purchaseId // ignore: cast_nullable_to_non_nullable
as String?,photoUrls: null == photoUrls ? _self.photoUrls : photoUrls // ignore: cast_nullable_to_non_nullable
as List<String>,wantsReturn: null == wantsReturn ? _self.wantsReturn : wantsReturn // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestStatus,sellerNote: freezed == sellerNote ? _self.sellerNote : sellerNote // ignore: cast_nullable_to_non_nullable
as String?,refundMillimes: freezed == refundMillimes ? _self.refundMillimes : refundMillimes // ignore: cast_nullable_to_non_nullable
as int?,updatedBy: freezed == updatedBy ? _self.updatedBy : updatedBy // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderRequest].
extension OrderRequestPatterns on OrderRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderRequest value)  $default,){
final _that = this;
switch (_that) {
case _OrderRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderRequest value)?  $default,){
final _that = this;
switch (_that) {
case _OrderRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String orderId,  String buyerId,  String sellerId,  RequestKind kind,  RequestReason reason,  String details,  DateTime createdAt,  DateTime updatedAt,  String? purchaseId,  List<String> photoUrls,  bool wantsReturn,  RequestStatus status,  String? sellerNote,  int? refundMillimes,  String? updatedBy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderRequest() when $default != null:
return $default(_that.id,_that.orderId,_that.buyerId,_that.sellerId,_that.kind,_that.reason,_that.details,_that.createdAt,_that.updatedAt,_that.purchaseId,_that.photoUrls,_that.wantsReturn,_that.status,_that.sellerNote,_that.refundMillimes,_that.updatedBy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String orderId,  String buyerId,  String sellerId,  RequestKind kind,  RequestReason reason,  String details,  DateTime createdAt,  DateTime updatedAt,  String? purchaseId,  List<String> photoUrls,  bool wantsReturn,  RequestStatus status,  String? sellerNote,  int? refundMillimes,  String? updatedBy)  $default,) {final _that = this;
switch (_that) {
case _OrderRequest():
return $default(_that.id,_that.orderId,_that.buyerId,_that.sellerId,_that.kind,_that.reason,_that.details,_that.createdAt,_that.updatedAt,_that.purchaseId,_that.photoUrls,_that.wantsReturn,_that.status,_that.sellerNote,_that.refundMillimes,_that.updatedBy);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String orderId,  String buyerId,  String sellerId,  RequestKind kind,  RequestReason reason,  String details,  DateTime createdAt,  DateTime updatedAt,  String? purchaseId,  List<String> photoUrls,  bool wantsReturn,  RequestStatus status,  String? sellerNote,  int? refundMillimes,  String? updatedBy)?  $default,) {final _that = this;
switch (_that) {
case _OrderRequest() when $default != null:
return $default(_that.id,_that.orderId,_that.buyerId,_that.sellerId,_that.kind,_that.reason,_that.details,_that.createdAt,_that.updatedAt,_that.purchaseId,_that.photoUrls,_that.wantsReturn,_that.status,_that.sellerNote,_that.refundMillimes,_that.updatedBy);case _:
  return null;

}
}

}

/// @nodoc


class _OrderRequest extends OrderRequest {
  const _OrderRequest({required this.id, required this.orderId, required this.buyerId, required this.sellerId, required this.kind, required this.reason, required this.details, required this.createdAt, required this.updatedAt, this.purchaseId,  List<String> photoUrls = const <String>[], this.wantsReturn = false, this.status = RequestStatus.pending, this.sellerNote, this.refundMillimes, this.updatedBy}): _photoUrls = photoUrls,super._();
  

@override final  String id;
@override final  String orderId;
@override final  String buyerId;
@override final  String sellerId;
@override final  RequestKind kind;
@override final  RequestReason reason;
@override final  String details;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
@override final  String? purchaseId;
 final  List<String> _photoUrls;
@override@JsonKey() List<String> get photoUrls {
  if (_photoUrls is EqualUnmodifiableListView) return _photoUrls;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photoUrls);
}

@override@JsonKey() final  bool wantsReturn;
@override@JsonKey() final  RequestStatus status;
@override final  String? sellerNote;
@override final  int? refundMillimes;
@override final  String? updatedBy;

/// Create a copy of OrderRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderRequestCopyWith<_OrderRequest> get copyWith => __$OrderRequestCopyWithImpl<_OrderRequest>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderRequest&&(identical(other.id, id) || other.id == id)&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.buyerId, buyerId) || other.buyerId == buyerId)&&(identical(other.sellerId, sellerId) || other.sellerId == sellerId)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.details, details) || other.details == details)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.purchaseId, purchaseId) || other.purchaseId == purchaseId)&&const DeepCollectionEquality().equals(other.photoUrls, _photoUrls)&&(identical(other.wantsReturn, wantsReturn) || other.wantsReturn == wantsReturn)&&(identical(other.status, status) || other.status == status)&&(identical(other.sellerNote, sellerNote) || other.sellerNote == sellerNote)&&(identical(other.refundMillimes, refundMillimes) || other.refundMillimes == refundMillimes)&&(identical(other.updatedBy, updatedBy) || other.updatedBy == updatedBy));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,orderId,buyerId,sellerId,kind,reason,details,createdAt,updatedAt,purchaseId,const DeepCollectionEquality().hash(_photoUrls),wantsReturn,status,sellerNote,refundMillimes,updatedBy);
}

@override
String toString() {
    return 'OrderRequest(id: $id, orderId: $orderId, buyerId: $buyerId, sellerId: $sellerId, kind: $kind, reason: $reason, details: $details, createdAt: $createdAt, updatedAt: $updatedAt, purchaseId: $purchaseId, photoUrls: $photoUrls, wantsReturn: $wantsReturn, status: $status, sellerNote: $sellerNote, refundMillimes: $refundMillimes, updatedBy: $updatedBy)';
}


}

/// @nodoc
abstract mixin class _$OrderRequestCopyWith<$Res> implements $OrderRequestCopyWith<$Res> {
  factory _$OrderRequestCopyWith(_OrderRequest value, $Res Function(_OrderRequest) _then) = __$OrderRequestCopyWithImpl;
@override @useResult
$Res call({
 String id, String orderId, String buyerId, String sellerId, RequestKind kind, RequestReason reason, String details, DateTime createdAt, DateTime updatedAt, String? purchaseId, List<String> photoUrls, bool wantsReturn, RequestStatus status, String? sellerNote, int? refundMillimes, String? updatedBy
});




}
/// @nodoc
class __$OrderRequestCopyWithImpl<$Res>
    implements _$OrderRequestCopyWith<$Res> {
  __$OrderRequestCopyWithImpl(this._self, this._then);

  final _OrderRequest _self;
  final $Res Function(_OrderRequest) _then;

/// Create a copy of OrderRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? orderId = null,Object? buyerId = null,Object? sellerId = null,Object? kind = null,Object? reason = null,Object? details = null,Object? createdAt = null,Object? updatedAt = null,Object? purchaseId = freezed,Object? photoUrls = null,Object? wantsReturn = null,Object? status = null,Object? sellerNote = freezed,Object? refundMillimes = freezed,Object? updatedBy = freezed,}) {
  return _then(_OrderRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String,buyerId: null == buyerId ? _self.buyerId : buyerId // ignore: cast_nullable_to_non_nullable
as String,sellerId: null == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as RequestKind,reason: null == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as RequestReason,details: null == details ? _self.details : details // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,purchaseId: freezed == purchaseId ? _self.purchaseId : purchaseId // ignore: cast_nullable_to_non_nullable
as String?,photoUrls: null == photoUrls ? _self._photoUrls : photoUrls // ignore: cast_nullable_to_non_nullable
as List<String>,wantsReturn: null == wantsReturn ? _self.wantsReturn : wantsReturn // ignore: cast_nullable_to_non_nullable
as bool,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RequestStatus,sellerNote: freezed == sellerNote ? _self.sellerNote : sellerNote // ignore: cast_nullable_to_non_nullable
as String?,refundMillimes: freezed == refundMillimes ? _self.refundMillimes : refundMillimes // ignore: cast_nullable_to_non_nullable
as int?,updatedBy: freezed == updatedBy ? _self.updatedBy : updatedBy // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$RequestMessage {

 String get id; String get requestId; String get authorId; String get body; DateTime get createdAt;
/// Create a copy of RequestMessage
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RequestMessageCopyWith<RequestMessage> get copyWith => _$RequestMessageCopyWithImpl<RequestMessage>(this as RequestMessage, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RequestMessage;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RequestMessage&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.requestId, _this.requestId) || other.requestId == _this.requestId)&&(identical(other.authorId, _this.authorId) || other.authorId == _this.authorId)&&(identical(other.body, _this.body) || other.body == _this.body)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}


@override
int get hashCode {
  final _this = this as RequestMessage;
  return Object.hash(runtimeType,_this.id,_this.requestId,_this.authorId,_this.body,_this.createdAt);
}

@override
String toString() {
  final _this = this as RequestMessage;
  return 'RequestMessage(id: ${_this.id}, requestId: ${_this.requestId}, authorId: ${_this.authorId}, body: ${_this.body}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $RequestMessageCopyWith<$Res>  {
  factory $RequestMessageCopyWith(RequestMessage value, $Res Function(RequestMessage) _then) = _$RequestMessageCopyWithImpl;
@useResult
$Res call({
 String id, String requestId, String authorId, String body, DateTime createdAt
});




}
/// @nodoc
class _$RequestMessageCopyWithImpl<$Res>
    implements $RequestMessageCopyWith<$Res> {
  _$RequestMessageCopyWithImpl(this._self, this._then);

  final RequestMessage _self;
  final $Res Function(RequestMessage) _then;

/// Create a copy of RequestMessage
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? requestId = null,Object? authorId = null,Object? body = null,Object? createdAt = null,}) {
  return _then(RequestMessage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,requestId: null == requestId ? _self.requestId : requestId // ignore: cast_nullable_to_non_nullable
as String,authorId: null == authorId ? _self.authorId : authorId // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [RequestMessage].
extension RequestMessagePatterns on RequestMessage {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RequestMessage value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RequestMessage() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RequestMessage value)  $default,){
final _that = this;
switch (_that) {
case _RequestMessage():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RequestMessage value)?  $default,){
final _that = this;
switch (_that) {
case _RequestMessage() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String requestId,  String authorId,  String body,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RequestMessage() when $default != null:
return $default(_that.id,_that.requestId,_that.authorId,_that.body,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String requestId,  String authorId,  String body,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _RequestMessage():
return $default(_that.id,_that.requestId,_that.authorId,_that.body,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String requestId,  String authorId,  String body,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _RequestMessage() when $default != null:
return $default(_that.id,_that.requestId,_that.authorId,_that.body,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc


class _RequestMessage implements RequestMessage {
  const _RequestMessage({required this.id, required this.requestId, required this.authorId, required this.body, required this.createdAt});
  

@override final  String id;
@override final  String requestId;
@override final  String authorId;
@override final  String body;
@override final  DateTime createdAt;

/// Create a copy of RequestMessage
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RequestMessageCopyWith<_RequestMessage> get copyWith => __$RequestMessageCopyWithImpl<_RequestMessage>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RequestMessage&&(identical(other.id, id) || other.id == id)&&(identical(other.requestId, requestId) || other.requestId == requestId)&&(identical(other.authorId, authorId) || other.authorId == authorId)&&(identical(other.body, body) || other.body == body)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,requestId,authorId,body,createdAt);
}

@override
String toString() {
    return 'RequestMessage(id: $id, requestId: $requestId, authorId: $authorId, body: $body, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$RequestMessageCopyWith<$Res> implements $RequestMessageCopyWith<$Res> {
  factory _$RequestMessageCopyWith(_RequestMessage value, $Res Function(_RequestMessage) _then) = __$RequestMessageCopyWithImpl;
@override @useResult
$Res call({
 String id, String requestId, String authorId, String body, DateTime createdAt
});




}
/// @nodoc
class __$RequestMessageCopyWithImpl<$Res>
    implements _$RequestMessageCopyWith<$Res> {
  __$RequestMessageCopyWithImpl(this._self, this._then);

  final _RequestMessage _self;
  final $Res Function(_RequestMessage) _then;

/// Create a copy of RequestMessage
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? requestId = null,Object? authorId = null,Object? body = null,Object? createdAt = null,}) {
  return _then(_RequestMessage(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,requestId: null == requestId ? _self.requestId : requestId // ignore: cast_nullable_to_non_nullable
as String,authorId: null == authorId ? _self.authorId : authorId // ignore: cast_nullable_to_non_nullable
as String,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

// dart format on
