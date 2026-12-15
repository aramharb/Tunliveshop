// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'flash_sale.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FlashSale {

 String get id; String get liveId; String get itemId; String get sellerId; FlashDiscountKind get kind; int get value; int get regularPriceMillimes; int get salePriceMillimes; int get quantity; DateTime get startedAt; DateTime get endsAt; int get claimed;/// Set when the last sale piece went or the seller stopped the sale.
 DateTime? get endedAt;
/// Create a copy of FlashSale
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FlashSaleCopyWith<FlashSale> get copyWith => _$FlashSaleCopyWithImpl<FlashSale>(this as FlashSale, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FlashSale;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FlashSale&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.liveId, _this.liveId) || other.liveId == _this.liveId)&&(identical(other.itemId, _this.itemId) || other.itemId == _this.itemId)&&(identical(other.sellerId, _this.sellerId) || other.sellerId == _this.sellerId)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.regularPriceMillimes, _this.regularPriceMillimes) || other.regularPriceMillimes == _this.regularPriceMillimes)&&(identical(other.salePriceMillimes, _this.salePriceMillimes) || other.salePriceMillimes == _this.salePriceMillimes)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.startedAt, _this.startedAt) || other.startedAt == _this.startedAt)&&(identical(other.endsAt, _this.endsAt) || other.endsAt == _this.endsAt)&&(identical(other.claimed, _this.claimed) || other.claimed == _this.claimed)&&(identical(other.endedAt, _this.endedAt) || other.endedAt == _this.endedAt));
}


@override
int get hashCode {
  final _this = this as FlashSale;
  return Object.hash(runtimeType,_this.id,_this.liveId,_this.itemId,_this.sellerId,_this.kind,_this.value,_this.regularPriceMillimes,_this.salePriceMillimes,_this.quantity,_this.startedAt,_this.endsAt,_this.claimed,_this.endedAt);
}

@override
String toString() {
  final _this = this as FlashSale;
  return 'FlashSale(id: ${_this.id}, liveId: ${_this.liveId}, itemId: ${_this.itemId}, sellerId: ${_this.sellerId}, kind: ${_this.kind}, value: ${_this.value}, regularPriceMillimes: ${_this.regularPriceMillimes}, salePriceMillimes: ${_this.salePriceMillimes}, quantity: ${_this.quantity}, startedAt: ${_this.startedAt}, endsAt: ${_this.endsAt}, claimed: ${_this.claimed}, endedAt: ${_this.endedAt})';
}


}

/// @nodoc
abstract mixin class $FlashSaleCopyWith<$Res>  {
  factory $FlashSaleCopyWith(FlashSale value, $Res Function(FlashSale) _then) = _$FlashSaleCopyWithImpl;
@useResult
$Res call({
 String id, String liveId, String itemId, String sellerId, FlashDiscountKind kind, int value, int regularPriceMillimes, int salePriceMillimes, int quantity, DateTime startedAt, DateTime endsAt, int claimed, DateTime? endedAt
});




}
/// @nodoc
class _$FlashSaleCopyWithImpl<$Res>
    implements $FlashSaleCopyWith<$Res> {
  _$FlashSaleCopyWithImpl(this._self, this._then);

  final FlashSale _self;
  final $Res Function(FlashSale) _then;

/// Create a copy of FlashSale
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? liveId = null,Object? itemId = null,Object? sellerId = null,Object? kind = null,Object? value = null,Object? regularPriceMillimes = null,Object? salePriceMillimes = null,Object? quantity = null,Object? startedAt = null,Object? endsAt = null,Object? claimed = null,Object? endedAt = freezed,}) {
  return _then(FlashSale(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,liveId: null == liveId ? _self.liveId : liveId // ignore: cast_nullable_to_non_nullable
as String,itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,sellerId: null == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as FlashDiscountKind,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as int,regularPriceMillimes: null == regularPriceMillimes ? _self.regularPriceMillimes : regularPriceMillimes // ignore: cast_nullable_to_non_nullable
as int,salePriceMillimes: null == salePriceMillimes ? _self.salePriceMillimes : salePriceMillimes // ignore: cast_nullable_to_non_nullable
as int,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,claimed: null == claimed ? _self.claimed : claimed // ignore: cast_nullable_to_non_nullable
as int,endedAt: freezed == endedAt ? _self.endedAt : endedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [FlashSale].
extension FlashSalePatterns on FlashSale {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FlashSale value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FlashSale() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FlashSale value)  $default,){
final _that = this;
switch (_that) {
case _FlashSale():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FlashSale value)?  $default,){
final _that = this;
switch (_that) {
case _FlashSale() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String liveId,  String itemId,  String sellerId,  FlashDiscountKind kind,  int value,  int regularPriceMillimes,  int salePriceMillimes,  int quantity,  DateTime startedAt,  DateTime endsAt,  int claimed,  DateTime? endedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FlashSale() when $default != null:
return $default(_that.id,_that.liveId,_that.itemId,_that.sellerId,_that.kind,_that.value,_that.regularPriceMillimes,_that.salePriceMillimes,_that.quantity,_that.startedAt,_that.endsAt,_that.claimed,_that.endedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String liveId,  String itemId,  String sellerId,  FlashDiscountKind kind,  int value,  int regularPriceMillimes,  int salePriceMillimes,  int quantity,  DateTime startedAt,  DateTime endsAt,  int claimed,  DateTime? endedAt)  $default,) {final _that = this;
switch (_that) {
case _FlashSale():
return $default(_that.id,_that.liveId,_that.itemId,_that.sellerId,_that.kind,_that.value,_that.regularPriceMillimes,_that.salePriceMillimes,_that.quantity,_that.startedAt,_that.endsAt,_that.claimed,_that.endedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String liveId,  String itemId,  String sellerId,  FlashDiscountKind kind,  int value,  int regularPriceMillimes,  int salePriceMillimes,  int quantity,  DateTime startedAt,  DateTime endsAt,  int claimed,  DateTime? endedAt)?  $default,) {final _that = this;
switch (_that) {
case _FlashSale() when $default != null:
return $default(_that.id,_that.liveId,_that.itemId,_that.sellerId,_that.kind,_that.value,_that.regularPriceMillimes,_that.salePriceMillimes,_that.quantity,_that.startedAt,_that.endsAt,_that.claimed,_that.endedAt);case _:
  return null;

}
}

}

/// @nodoc


class _FlashSale extends FlashSale {
  const _FlashSale({required this.id, required this.liveId, required this.itemId, required this.sellerId, required this.kind, required this.value, required this.regularPriceMillimes, required this.salePriceMillimes, required this.quantity, required this.startedAt, required this.endsAt, this.claimed = 0, this.endedAt}): super._();
  

@override final  String id;
@override final  String liveId;
@override final  String itemId;
@override final  String sellerId;
@override final  FlashDiscountKind kind;
@override final  int value;
@override final  int regularPriceMillimes;
@override final  int salePriceMillimes;
@override final  int quantity;
@override final  DateTime startedAt;
@override final  DateTime endsAt;
@override@JsonKey() final  int claimed;
/// Set when the last sale piece went or the seller stopped the sale.
@override final  DateTime? endedAt;

/// Create a copy of FlashSale
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FlashSaleCopyWith<_FlashSale> get copyWith => __$FlashSaleCopyWithImpl<_FlashSale>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FlashSale&&(identical(other.id, id) || other.id == id)&&(identical(other.liveId, liveId) || other.liveId == liveId)&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.sellerId, sellerId) || other.sellerId == sellerId)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.value, value) || other.value == value)&&(identical(other.regularPriceMillimes, regularPriceMillimes) || other.regularPriceMillimes == regularPriceMillimes)&&(identical(other.salePriceMillimes, salePriceMillimes) || other.salePriceMillimes == salePriceMillimes)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.claimed, claimed) || other.claimed == claimed)&&(identical(other.endedAt, endedAt) || other.endedAt == endedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,liveId,itemId,sellerId,kind,value,regularPriceMillimes,salePriceMillimes,quantity,startedAt,endsAt,claimed,endedAt);
}

@override
String toString() {
    return 'FlashSale(id: $id, liveId: $liveId, itemId: $itemId, sellerId: $sellerId, kind: $kind, value: $value, regularPriceMillimes: $regularPriceMillimes, salePriceMillimes: $salePriceMillimes, quantity: $quantity, startedAt: $startedAt, endsAt: $endsAt, claimed: $claimed, endedAt: $endedAt)';
}


}

/// @nodoc
abstract mixin class _$FlashSaleCopyWith<$Res> implements $FlashSaleCopyWith<$Res> {
  factory _$FlashSaleCopyWith(_FlashSale value, $Res Function(_FlashSale) _then) = __$FlashSaleCopyWithImpl;
@override @useResult
$Res call({
 String id, String liveId, String itemId, String sellerId, FlashDiscountKind kind, int value, int regularPriceMillimes, int salePriceMillimes, int quantity, DateTime startedAt, DateTime endsAt, int claimed, DateTime? endedAt
});




}
/// @nodoc
class __$FlashSaleCopyWithImpl<$Res>
    implements _$FlashSaleCopyWith<$Res> {
  __$FlashSaleCopyWithImpl(this._self, this._then);

  final _FlashSale _self;
  final $Res Function(_FlashSale) _then;

/// Create a copy of FlashSale
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? liveId = null,Object? itemId = null,Object? sellerId = null,Object? kind = null,Object? value = null,Object? regularPriceMillimes = null,Object? salePriceMillimes = null,Object? quantity = null,Object? startedAt = null,Object? endsAt = null,Object? claimed = null,Object? endedAt = freezed,}) {
  return _then(_FlashSale(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,liveId: null == liveId ? _self.liveId : liveId // ignore: cast_nullable_to_non_nullable
as String,itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,sellerId: null == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as FlashDiscountKind,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as int,regularPriceMillimes: null == regularPriceMillimes ? _self.regularPriceMillimes : regularPriceMillimes // ignore: cast_nullable_to_non_nullable
as int,salePriceMillimes: null == salePriceMillimes ? _self.salePriceMillimes : salePriceMillimes // ignore: cast_nullable_to_non_nullable
as int,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,claimed: null == claimed ? _self.claimed : claimed // ignore: cast_nullable_to_non_nullable
as int,endedAt: freezed == endedAt ? _self.endedAt : endedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
