// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'price_offer.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$PriceOffer {

 String get id;/// Null when made outside a live: its steps are then in the messages.
 String? get liveId; String get itemId; String get buyerId; String get sellerId; int get regularPriceMillimes; int get amountMillimes; OfferStatus get status; DateTime get createdAt; DateTime get expiresAt;/// The seller's price when [status] is countered.
 int? get counterMillimes;/// The piece held for the buyer once accepted.
 String? get purchaseId; DateTime? get answeredAt;
/// Create a copy of PriceOffer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PriceOfferCopyWith<PriceOffer> get copyWith => _$PriceOfferCopyWithImpl<PriceOffer>(this as PriceOffer, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PriceOffer;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PriceOffer&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.liveId, _this.liveId) || other.liveId == _this.liveId)&&(identical(other.itemId, _this.itemId) || other.itemId == _this.itemId)&&(identical(other.buyerId, _this.buyerId) || other.buyerId == _this.buyerId)&&(identical(other.sellerId, _this.sellerId) || other.sellerId == _this.sellerId)&&(identical(other.regularPriceMillimes, _this.regularPriceMillimes) || other.regularPriceMillimes == _this.regularPriceMillimes)&&(identical(other.amountMillimes, _this.amountMillimes) || other.amountMillimes == _this.amountMillimes)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.counterMillimes, _this.counterMillimes) || other.counterMillimes == _this.counterMillimes)&&(identical(other.purchaseId, _this.purchaseId) || other.purchaseId == _this.purchaseId)&&(identical(other.answeredAt, _this.answeredAt) || other.answeredAt == _this.answeredAt));
}


@override
int get hashCode {
  final _this = this as PriceOffer;
  return Object.hash(runtimeType,_this.id,_this.liveId,_this.itemId,_this.buyerId,_this.sellerId,_this.regularPriceMillimes,_this.amountMillimes,_this.status,_this.createdAt,_this.expiresAt,_this.counterMillimes,_this.purchaseId,_this.answeredAt);
}

@override
String toString() {
  final _this = this as PriceOffer;
  return 'PriceOffer(id: ${_this.id}, liveId: ${_this.liveId}, itemId: ${_this.itemId}, buyerId: ${_this.buyerId}, sellerId: ${_this.sellerId}, regularPriceMillimes: ${_this.regularPriceMillimes}, amountMillimes: ${_this.amountMillimes}, status: ${_this.status}, createdAt: ${_this.createdAt}, expiresAt: ${_this.expiresAt}, counterMillimes: ${_this.counterMillimes}, purchaseId: ${_this.purchaseId}, answeredAt: ${_this.answeredAt})';
}


}

/// @nodoc
abstract mixin class $PriceOfferCopyWith<$Res>  {
  factory $PriceOfferCopyWith(PriceOffer value, $Res Function(PriceOffer) _then) = _$PriceOfferCopyWithImpl;
@useResult
$Res call({
 String id, String? liveId, String itemId, String buyerId, String sellerId, int regularPriceMillimes, int amountMillimes, OfferStatus status, DateTime createdAt, DateTime expiresAt, int? counterMillimes, String? purchaseId, DateTime? answeredAt
});




}
/// @nodoc
class _$PriceOfferCopyWithImpl<$Res>
    implements $PriceOfferCopyWith<$Res> {
  _$PriceOfferCopyWithImpl(this._self, this._then);

  final PriceOffer _self;
  final $Res Function(PriceOffer) _then;

/// Create a copy of PriceOffer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? liveId = freezed,Object? itemId = null,Object? buyerId = null,Object? sellerId = null,Object? regularPriceMillimes = null,Object? amountMillimes = null,Object? status = null,Object? createdAt = null,Object? expiresAt = null,Object? counterMillimes = freezed,Object? purchaseId = freezed,Object? answeredAt = freezed,}) {
  return _then(PriceOffer(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,liveId: freezed == liveId ? _self.liveId : liveId // ignore: cast_nullable_to_non_nullable
as String?,itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,buyerId: null == buyerId ? _self.buyerId : buyerId // ignore: cast_nullable_to_non_nullable
as String,sellerId: null == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String,regularPriceMillimes: null == regularPriceMillimes ? _self.regularPriceMillimes : regularPriceMillimes // ignore: cast_nullable_to_non_nullable
as int,amountMillimes: null == amountMillimes ? _self.amountMillimes : amountMillimes // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OfferStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,counterMillimes: freezed == counterMillimes ? _self.counterMillimes : counterMillimes // ignore: cast_nullable_to_non_nullable
as int?,purchaseId: freezed == purchaseId ? _self.purchaseId : purchaseId // ignore: cast_nullable_to_non_nullable
as String?,answeredAt: freezed == answeredAt ? _self.answeredAt : answeredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [PriceOffer].
extension PriceOfferPatterns on PriceOffer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PriceOffer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PriceOffer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PriceOffer value)  $default,){
final _that = this;
switch (_that) {
case _PriceOffer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PriceOffer value)?  $default,){
final _that = this;
switch (_that) {
case _PriceOffer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? liveId,  String itemId,  String buyerId,  String sellerId,  int regularPriceMillimes,  int amountMillimes,  OfferStatus status,  DateTime createdAt,  DateTime expiresAt,  int? counterMillimes,  String? purchaseId,  DateTime? answeredAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PriceOffer() when $default != null:
return $default(_that.id,_that.liveId,_that.itemId,_that.buyerId,_that.sellerId,_that.regularPriceMillimes,_that.amountMillimes,_that.status,_that.createdAt,_that.expiresAt,_that.counterMillimes,_that.purchaseId,_that.answeredAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? liveId,  String itemId,  String buyerId,  String sellerId,  int regularPriceMillimes,  int amountMillimes,  OfferStatus status,  DateTime createdAt,  DateTime expiresAt,  int? counterMillimes,  String? purchaseId,  DateTime? answeredAt)  $default,) {final _that = this;
switch (_that) {
case _PriceOffer():
return $default(_that.id,_that.liveId,_that.itemId,_that.buyerId,_that.sellerId,_that.regularPriceMillimes,_that.amountMillimes,_that.status,_that.createdAt,_that.expiresAt,_that.counterMillimes,_that.purchaseId,_that.answeredAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? liveId,  String itemId,  String buyerId,  String sellerId,  int regularPriceMillimes,  int amountMillimes,  OfferStatus status,  DateTime createdAt,  DateTime expiresAt,  int? counterMillimes,  String? purchaseId,  DateTime? answeredAt)?  $default,) {final _that = this;
switch (_that) {
case _PriceOffer() when $default != null:
return $default(_that.id,_that.liveId,_that.itemId,_that.buyerId,_that.sellerId,_that.regularPriceMillimes,_that.amountMillimes,_that.status,_that.createdAt,_that.expiresAt,_that.counterMillimes,_that.purchaseId,_that.answeredAt);case _:
  return null;

}
}

}

/// @nodoc


class _PriceOffer extends PriceOffer {
  const _PriceOffer({required this.id, required this.liveId, required this.itemId, required this.buyerId, required this.sellerId, required this.regularPriceMillimes, required this.amountMillimes, required this.status, required this.createdAt, required this.expiresAt, this.counterMillimes, this.purchaseId, this.answeredAt}): super._();
  

@override final  String id;
/// Null when made outside a live: its steps are then in the messages.
@override final  String? liveId;
@override final  String itemId;
@override final  String buyerId;
@override final  String sellerId;
@override final  int regularPriceMillimes;
@override final  int amountMillimes;
@override final  OfferStatus status;
@override final  DateTime createdAt;
@override final  DateTime expiresAt;
/// The seller's price when [status] is countered.
@override final  int? counterMillimes;
/// The piece held for the buyer once accepted.
@override final  String? purchaseId;
@override final  DateTime? answeredAt;

/// Create a copy of PriceOffer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PriceOfferCopyWith<_PriceOffer> get copyWith => __$PriceOfferCopyWithImpl<_PriceOffer>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PriceOffer&&(identical(other.id, id) || other.id == id)&&(identical(other.liveId, liveId) || other.liveId == liveId)&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.buyerId, buyerId) || other.buyerId == buyerId)&&(identical(other.sellerId, sellerId) || other.sellerId == sellerId)&&(identical(other.regularPriceMillimes, regularPriceMillimes) || other.regularPriceMillimes == regularPriceMillimes)&&(identical(other.amountMillimes, amountMillimes) || other.amountMillimes == amountMillimes)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.counterMillimes, counterMillimes) || other.counterMillimes == counterMillimes)&&(identical(other.purchaseId, purchaseId) || other.purchaseId == purchaseId)&&(identical(other.answeredAt, answeredAt) || other.answeredAt == answeredAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,liveId,itemId,buyerId,sellerId,regularPriceMillimes,amountMillimes,status,createdAt,expiresAt,counterMillimes,purchaseId,answeredAt);
}

@override
String toString() {
    return 'PriceOffer(id: $id, liveId: $liveId, itemId: $itemId, buyerId: $buyerId, sellerId: $sellerId, regularPriceMillimes: $regularPriceMillimes, amountMillimes: $amountMillimes, status: $status, createdAt: $createdAt, expiresAt: $expiresAt, counterMillimes: $counterMillimes, purchaseId: $purchaseId, answeredAt: $answeredAt)';
}


}

/// @nodoc
abstract mixin class _$PriceOfferCopyWith<$Res> implements $PriceOfferCopyWith<$Res> {
  factory _$PriceOfferCopyWith(_PriceOffer value, $Res Function(_PriceOffer) _then) = __$PriceOfferCopyWithImpl;
@override @useResult
$Res call({
 String id, String? liveId, String itemId, String buyerId, String sellerId, int regularPriceMillimes, int amountMillimes, OfferStatus status, DateTime createdAt, DateTime expiresAt, int? counterMillimes, String? purchaseId, DateTime? answeredAt
});




}
/// @nodoc
class __$PriceOfferCopyWithImpl<$Res>
    implements _$PriceOfferCopyWith<$Res> {
  __$PriceOfferCopyWithImpl(this._self, this._then);

  final _PriceOffer _self;
  final $Res Function(_PriceOffer) _then;

/// Create a copy of PriceOffer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? liveId = freezed,Object? itemId = null,Object? buyerId = null,Object? sellerId = null,Object? regularPriceMillimes = null,Object? amountMillimes = null,Object? status = null,Object? createdAt = null,Object? expiresAt = null,Object? counterMillimes = freezed,Object? purchaseId = freezed,Object? answeredAt = freezed,}) {
  return _then(_PriceOffer(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,liveId: freezed == liveId ? _self.liveId : liveId // ignore: cast_nullable_to_non_nullable
as String?,itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,buyerId: null == buyerId ? _self.buyerId : buyerId // ignore: cast_nullable_to_non_nullable
as String,sellerId: null == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String,regularPriceMillimes: null == regularPriceMillimes ? _self.regularPriceMillimes : regularPriceMillimes // ignore: cast_nullable_to_non_nullable
as int,amountMillimes: null == amountMillimes ? _self.amountMillimes : amountMillimes // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OfferStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,counterMillimes: freezed == counterMillimes ? _self.counterMillimes : counterMillimes // ignore: cast_nullable_to_non_nullable
as int?,purchaseId: freezed == purchaseId ? _self.purchaseId : purchaseId // ignore: cast_nullable_to_non_nullable
as String?,answeredAt: freezed == answeredAt ? _self.answeredAt : answeredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
