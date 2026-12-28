// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'purchase.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Purchase {

 String get id;/// Null when bought outside a live; [position] is then always 1.
 String? get liveId; String get itemId; String get buyerId; String get sellerId; int get priceMillimes; int get position; PurchaseStatus get status; DateTime get createdAt;/// Set when the purchase is an auction win (P1-07).
 String? get auctionId;/// Set when the buyer got the flash sale price (P3-06).
 String? get flashSaleId;/// The price offer it came from (P3-07), if any.
 String? get offerId;/// The order it is a line of (P1-10): set while reserved, kept after the
/// order itself expired or was cancelled, so the order keeps its history.
 String? get orderId;
/// Create a copy of Purchase
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PurchaseCopyWith<Purchase> get copyWith => _$PurchaseCopyWithImpl<Purchase>(this as Purchase, _$identity);

  /// Serializes this Purchase to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Purchase;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Purchase&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.liveId, _this.liveId) || other.liveId == _this.liveId)&&(identical(other.itemId, _this.itemId) || other.itemId == _this.itemId)&&(identical(other.buyerId, _this.buyerId) || other.buyerId == _this.buyerId)&&(identical(other.sellerId, _this.sellerId) || other.sellerId == _this.sellerId)&&(identical(other.priceMillimes, _this.priceMillimes) || other.priceMillimes == _this.priceMillimes)&&(identical(other.position, _this.position) || other.position == _this.position)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.auctionId, _this.auctionId) || other.auctionId == _this.auctionId)&&(identical(other.flashSaleId, _this.flashSaleId) || other.flashSaleId == _this.flashSaleId)&&(identical(other.offerId, _this.offerId) || other.offerId == _this.offerId)&&(identical(other.orderId, _this.orderId) || other.orderId == _this.orderId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Purchase;
  return Object.hash(runtimeType,_this.id,_this.liveId,_this.itemId,_this.buyerId,_this.sellerId,_this.priceMillimes,_this.position,_this.status,_this.createdAt,_this.auctionId,_this.flashSaleId,_this.offerId,_this.orderId);
}

@override
String toString() {
  final _this = this as Purchase;
  return 'Purchase(id: ${_this.id}, liveId: ${_this.liveId}, itemId: ${_this.itemId}, buyerId: ${_this.buyerId}, sellerId: ${_this.sellerId}, priceMillimes: ${_this.priceMillimes}, position: ${_this.position}, status: ${_this.status}, createdAt: ${_this.createdAt}, auctionId: ${_this.auctionId}, flashSaleId: ${_this.flashSaleId}, offerId: ${_this.offerId}, orderId: ${_this.orderId})';
}


}

/// @nodoc
abstract mixin class $PurchaseCopyWith<$Res>  {
  factory $PurchaseCopyWith(Purchase value, $Res Function(Purchase) _then) = _$PurchaseCopyWithImpl;
@useResult
$Res call({
 String id, String? liveId, String itemId, String buyerId, String sellerId, int priceMillimes, int position, PurchaseStatus status, DateTime createdAt, String? auctionId, String? flashSaleId, String? offerId, String? orderId
});




}
/// @nodoc
class _$PurchaseCopyWithImpl<$Res>
    implements $PurchaseCopyWith<$Res> {
  _$PurchaseCopyWithImpl(this._self, this._then);

  final Purchase _self;
  final $Res Function(Purchase) _then;

/// Create a copy of Purchase
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? liveId = freezed,Object? itemId = null,Object? buyerId = null,Object? sellerId = null,Object? priceMillimes = null,Object? position = null,Object? status = null,Object? createdAt = null,Object? auctionId = freezed,Object? flashSaleId = freezed,Object? offerId = freezed,Object? orderId = freezed,}) {
  return _then(Purchase(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,liveId: freezed == liveId ? _self.liveId : liveId // ignore: cast_nullable_to_non_nullable
as String?,itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,buyerId: null == buyerId ? _self.buyerId : buyerId // ignore: cast_nullable_to_non_nullable
as String,sellerId: null == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String,priceMillimes: null == priceMillimes ? _self.priceMillimes : priceMillimes // ignore: cast_nullable_to_non_nullable
as int,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PurchaseStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,auctionId: freezed == auctionId ? _self.auctionId : auctionId // ignore: cast_nullable_to_non_nullable
as String?,flashSaleId: freezed == flashSaleId ? _self.flashSaleId : flashSaleId // ignore: cast_nullable_to_non_nullable
as String?,offerId: freezed == offerId ? _self.offerId : offerId // ignore: cast_nullable_to_non_nullable
as String?,orderId: freezed == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Purchase].
extension PurchasePatterns on Purchase {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Purchase value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Purchase() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Purchase value)  $default,){
final _that = this;
switch (_that) {
case _Purchase():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Purchase value)?  $default,){
final _that = this;
switch (_that) {
case _Purchase() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? liveId,  String itemId,  String buyerId,  String sellerId,  int priceMillimes,  int position,  PurchaseStatus status,  DateTime createdAt,  String? auctionId,  String? flashSaleId,  String? offerId,  String? orderId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Purchase() when $default != null:
return $default(_that.id,_that.liveId,_that.itemId,_that.buyerId,_that.sellerId,_that.priceMillimes,_that.position,_that.status,_that.createdAt,_that.auctionId,_that.flashSaleId,_that.offerId,_that.orderId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? liveId,  String itemId,  String buyerId,  String sellerId,  int priceMillimes,  int position,  PurchaseStatus status,  DateTime createdAt,  String? auctionId,  String? flashSaleId,  String? offerId,  String? orderId)  $default,) {final _that = this;
switch (_that) {
case _Purchase():
return $default(_that.id,_that.liveId,_that.itemId,_that.buyerId,_that.sellerId,_that.priceMillimes,_that.position,_that.status,_that.createdAt,_that.auctionId,_that.flashSaleId,_that.offerId,_that.orderId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? liveId,  String itemId,  String buyerId,  String sellerId,  int priceMillimes,  int position,  PurchaseStatus status,  DateTime createdAt,  String? auctionId,  String? flashSaleId,  String? offerId,  String? orderId)?  $default,) {final _that = this;
switch (_that) {
case _Purchase() when $default != null:
return $default(_that.id,_that.liveId,_that.itemId,_that.buyerId,_that.sellerId,_that.priceMillimes,_that.position,_that.status,_that.createdAt,_that.auctionId,_that.flashSaleId,_that.offerId,_that.orderId);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Purchase implements Purchase {
  const _Purchase({required this.id, required this.liveId, required this.itemId, required this.buyerId, required this.sellerId, required this.priceMillimes, required this.position, required this.status, required this.createdAt, this.auctionId, this.flashSaleId, this.offerId, this.orderId});
  factory _Purchase.fromJson(Map<String, dynamic> json) => _$PurchaseFromJson(json);

@override final  String id;
/// Null when bought outside a live; [position] is then always 1.
@override final  String? liveId;
@override final  String itemId;
@override final  String buyerId;
@override final  String sellerId;
@override final  int priceMillimes;
@override final  int position;
@override final  PurchaseStatus status;
@override final  DateTime createdAt;
/// Set when the purchase is an auction win (P1-07).
@override final  String? auctionId;
/// Set when the buyer got the flash sale price (P3-06).
@override final  String? flashSaleId;
/// The price offer it came from (P3-07), if any.
@override final  String? offerId;
/// The order it is a line of (P1-10): set while reserved, kept after the
/// order itself expired or was cancelled, so the order keeps its history.
@override final  String? orderId;

/// Create a copy of Purchase
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PurchaseCopyWith<_Purchase> get copyWith => __$PurchaseCopyWithImpl<_Purchase>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PurchaseToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Purchase&&(identical(other.id, id) || other.id == id)&&(identical(other.liveId, liveId) || other.liveId == liveId)&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.buyerId, buyerId) || other.buyerId == buyerId)&&(identical(other.sellerId, sellerId) || other.sellerId == sellerId)&&(identical(other.priceMillimes, priceMillimes) || other.priceMillimes == priceMillimes)&&(identical(other.position, position) || other.position == position)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.auctionId, auctionId) || other.auctionId == auctionId)&&(identical(other.flashSaleId, flashSaleId) || other.flashSaleId == flashSaleId)&&(identical(other.offerId, offerId) || other.offerId == offerId)&&(identical(other.orderId, orderId) || other.orderId == orderId));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,liveId,itemId,buyerId,sellerId,priceMillimes,position,status,createdAt,auctionId,flashSaleId,offerId,orderId);
}

@override
String toString() {
    return 'Purchase(id: $id, liveId: $liveId, itemId: $itemId, buyerId: $buyerId, sellerId: $sellerId, priceMillimes: $priceMillimes, position: $position, status: $status, createdAt: $createdAt, auctionId: $auctionId, flashSaleId: $flashSaleId, offerId: $offerId, orderId: $orderId)';
}


}

/// @nodoc
abstract mixin class _$PurchaseCopyWith<$Res> implements $PurchaseCopyWith<$Res> {
  factory _$PurchaseCopyWith(_Purchase value, $Res Function(_Purchase) _then) = __$PurchaseCopyWithImpl;
@override @useResult
$Res call({
 String id, String? liveId, String itemId, String buyerId, String sellerId, int priceMillimes, int position, PurchaseStatus status, DateTime createdAt, String? auctionId, String? flashSaleId, String? offerId, String? orderId
});




}
/// @nodoc
class __$PurchaseCopyWithImpl<$Res>
    implements _$PurchaseCopyWith<$Res> {
  __$PurchaseCopyWithImpl(this._self, this._then);

  final _Purchase _self;
  final $Res Function(_Purchase) _then;

/// Create a copy of Purchase
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? liveId = freezed,Object? itemId = null,Object? buyerId = null,Object? sellerId = null,Object? priceMillimes = null,Object? position = null,Object? status = null,Object? createdAt = null,Object? auctionId = freezed,Object? flashSaleId = freezed,Object? offerId = freezed,Object? orderId = freezed,}) {
  return _then(_Purchase(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,liveId: freezed == liveId ? _self.liveId : liveId // ignore: cast_nullable_to_non_nullable
as String?,itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,buyerId: null == buyerId ? _self.buyerId : buyerId // ignore: cast_nullable_to_non_nullable
as String,sellerId: null == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String,priceMillimes: null == priceMillimes ? _self.priceMillimes : priceMillimes // ignore: cast_nullable_to_non_nullable
as int,position: null == position ? _self.position : position // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as PurchaseStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,auctionId: freezed == auctionId ? _self.auctionId : auctionId // ignore: cast_nullable_to_non_nullable
as String?,flashSaleId: freezed == flashSaleId ? _self.flashSaleId : flashSaleId // ignore: cast_nullable_to_non_nullable
as String?,offerId: freezed == offerId ? _self.offerId : offerId // ignore: cast_nullable_to_non_nullable
as String?,orderId: freezed == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
