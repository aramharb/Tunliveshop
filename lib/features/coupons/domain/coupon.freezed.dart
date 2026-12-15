// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'coupon.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Coupon {

 String get id; String get sellerId; String get code; DiscountKind get kind; int get value; DateTime get expiresAt; DateTime get createdAt; int get minSubtotalMillimes;/// Orders that may use it in all; null for no limit.
 int? get maxUses; bool get oncePerBuyer; bool get followersOnly;/// Only for buyers with a completed order in the shop (P3-09).
 bool get returningOnly;/// A loyalty reward for this one buyer (P3-09); null for everyone.
 String? get buyerId;/// The completed order that earned the reward.
 String? get rewardOrderId; bool get active;/// Orders sent with it and not cancelled or expired.
 int get uses;
/// Create a copy of Coupon
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CouponCopyWith<Coupon> get copyWith => _$CouponCopyWithImpl<Coupon>(this as Coupon, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Coupon;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Coupon&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.sellerId, _this.sellerId) || other.sellerId == _this.sellerId)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.minSubtotalMillimes, _this.minSubtotalMillimes) || other.minSubtotalMillimes == _this.minSubtotalMillimes)&&(identical(other.maxUses, _this.maxUses) || other.maxUses == _this.maxUses)&&(identical(other.oncePerBuyer, _this.oncePerBuyer) || other.oncePerBuyer == _this.oncePerBuyer)&&(identical(other.followersOnly, _this.followersOnly) || other.followersOnly == _this.followersOnly)&&(identical(other.returningOnly, _this.returningOnly) || other.returningOnly == _this.returningOnly)&&(identical(other.buyerId, _this.buyerId) || other.buyerId == _this.buyerId)&&(identical(other.rewardOrderId, _this.rewardOrderId) || other.rewardOrderId == _this.rewardOrderId)&&(identical(other.active, _this.active) || other.active == _this.active)&&(identical(other.uses, _this.uses) || other.uses == _this.uses));
}


@override
int get hashCode {
  final _this = this as Coupon;
  return Object.hash(runtimeType,_this.id,_this.sellerId,_this.code,_this.kind,_this.value,_this.expiresAt,_this.createdAt,_this.minSubtotalMillimes,_this.maxUses,_this.oncePerBuyer,_this.followersOnly,_this.returningOnly,_this.buyerId,_this.rewardOrderId,_this.active,_this.uses);
}

@override
String toString() {
  final _this = this as Coupon;
  return 'Coupon(id: ${_this.id}, sellerId: ${_this.sellerId}, code: ${_this.code}, kind: ${_this.kind}, value: ${_this.value}, expiresAt: ${_this.expiresAt}, createdAt: ${_this.createdAt}, minSubtotalMillimes: ${_this.minSubtotalMillimes}, maxUses: ${_this.maxUses}, oncePerBuyer: ${_this.oncePerBuyer}, followersOnly: ${_this.followersOnly}, returningOnly: ${_this.returningOnly}, buyerId: ${_this.buyerId}, rewardOrderId: ${_this.rewardOrderId}, active: ${_this.active}, uses: ${_this.uses})';
}


}

/// @nodoc
abstract mixin class $CouponCopyWith<$Res>  {
  factory $CouponCopyWith(Coupon value, $Res Function(Coupon) _then) = _$CouponCopyWithImpl;
@useResult
$Res call({
 String id, String sellerId, String code, DiscountKind kind, int value, DateTime expiresAt, DateTime createdAt, int minSubtotalMillimes, int? maxUses, bool oncePerBuyer, bool followersOnly, bool returningOnly, String? buyerId, String? rewardOrderId, bool active, int uses
});




}
/// @nodoc
class _$CouponCopyWithImpl<$Res>
    implements $CouponCopyWith<$Res> {
  _$CouponCopyWithImpl(this._self, this._then);

  final Coupon _self;
  final $Res Function(Coupon) _then;

/// Create a copy of Coupon
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? sellerId = null,Object? code = null,Object? kind = null,Object? value = null,Object? expiresAt = null,Object? createdAt = null,Object? minSubtotalMillimes = null,Object? maxUses = freezed,Object? oncePerBuyer = null,Object? followersOnly = null,Object? returningOnly = null,Object? buyerId = freezed,Object? rewardOrderId = freezed,Object? active = null,Object? uses = null,}) {
  return _then(Coupon(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sellerId: null == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as DiscountKind,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as int,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,minSubtotalMillimes: null == minSubtotalMillimes ? _self.minSubtotalMillimes : minSubtotalMillimes // ignore: cast_nullable_to_non_nullable
as int,maxUses: freezed == maxUses ? _self.maxUses : maxUses // ignore: cast_nullable_to_non_nullable
as int?,oncePerBuyer: null == oncePerBuyer ? _self.oncePerBuyer : oncePerBuyer // ignore: cast_nullable_to_non_nullable
as bool,followersOnly: null == followersOnly ? _self.followersOnly : followersOnly // ignore: cast_nullable_to_non_nullable
as bool,returningOnly: null == returningOnly ? _self.returningOnly : returningOnly // ignore: cast_nullable_to_non_nullable
as bool,buyerId: freezed == buyerId ? _self.buyerId : buyerId // ignore: cast_nullable_to_non_nullable
as String?,rewardOrderId: freezed == rewardOrderId ? _self.rewardOrderId : rewardOrderId // ignore: cast_nullable_to_non_nullable
as String?,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,uses: null == uses ? _self.uses : uses // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Coupon].
extension CouponPatterns on Coupon {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Coupon value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Coupon() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Coupon value)  $default,){
final _that = this;
switch (_that) {
case _Coupon():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Coupon value)?  $default,){
final _that = this;
switch (_that) {
case _Coupon() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String sellerId,  String code,  DiscountKind kind,  int value,  DateTime expiresAt,  DateTime createdAt,  int minSubtotalMillimes,  int? maxUses,  bool oncePerBuyer,  bool followersOnly,  bool returningOnly,  String? buyerId,  String? rewardOrderId,  bool active,  int uses)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Coupon() when $default != null:
return $default(_that.id,_that.sellerId,_that.code,_that.kind,_that.value,_that.expiresAt,_that.createdAt,_that.minSubtotalMillimes,_that.maxUses,_that.oncePerBuyer,_that.followersOnly,_that.returningOnly,_that.buyerId,_that.rewardOrderId,_that.active,_that.uses);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String sellerId,  String code,  DiscountKind kind,  int value,  DateTime expiresAt,  DateTime createdAt,  int minSubtotalMillimes,  int? maxUses,  bool oncePerBuyer,  bool followersOnly,  bool returningOnly,  String? buyerId,  String? rewardOrderId,  bool active,  int uses)  $default,) {final _that = this;
switch (_that) {
case _Coupon():
return $default(_that.id,_that.sellerId,_that.code,_that.kind,_that.value,_that.expiresAt,_that.createdAt,_that.minSubtotalMillimes,_that.maxUses,_that.oncePerBuyer,_that.followersOnly,_that.returningOnly,_that.buyerId,_that.rewardOrderId,_that.active,_that.uses);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String sellerId,  String code,  DiscountKind kind,  int value,  DateTime expiresAt,  DateTime createdAt,  int minSubtotalMillimes,  int? maxUses,  bool oncePerBuyer,  bool followersOnly,  bool returningOnly,  String? buyerId,  String? rewardOrderId,  bool active,  int uses)?  $default,) {final _that = this;
switch (_that) {
case _Coupon() when $default != null:
return $default(_that.id,_that.sellerId,_that.code,_that.kind,_that.value,_that.expiresAt,_that.createdAt,_that.minSubtotalMillimes,_that.maxUses,_that.oncePerBuyer,_that.followersOnly,_that.returningOnly,_that.buyerId,_that.rewardOrderId,_that.active,_that.uses);case _:
  return null;

}
}

}

/// @nodoc


class _Coupon extends Coupon {
  const _Coupon({required this.id, required this.sellerId, required this.code, required this.kind, required this.value, required this.expiresAt, required this.createdAt, this.minSubtotalMillimes = 0, this.maxUses, this.oncePerBuyer = true, this.followersOnly = false, this.returningOnly = false, this.buyerId, this.rewardOrderId, this.active = true, this.uses = 0}): super._();
  

@override final  String id;
@override final  String sellerId;
@override final  String code;
@override final  DiscountKind kind;
@override final  int value;
@override final  DateTime expiresAt;
@override final  DateTime createdAt;
@override@JsonKey() final  int minSubtotalMillimes;
/// Orders that may use it in all; null for no limit.
@override final  int? maxUses;
@override@JsonKey() final  bool oncePerBuyer;
@override@JsonKey() final  bool followersOnly;
/// Only for buyers with a completed order in the shop (P3-09).
@override@JsonKey() final  bool returningOnly;
/// A loyalty reward for this one buyer (P3-09); null for everyone.
@override final  String? buyerId;
/// The completed order that earned the reward.
@override final  String? rewardOrderId;
@override@JsonKey() final  bool active;
/// Orders sent with it and not cancelled or expired.
@override@JsonKey() final  int uses;

/// Create a copy of Coupon
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CouponCopyWith<_Coupon> get copyWith => __$CouponCopyWithImpl<_Coupon>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Coupon&&(identical(other.id, id) || other.id == id)&&(identical(other.sellerId, sellerId) || other.sellerId == sellerId)&&(identical(other.code, code) || other.code == code)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.value, value) || other.value == value)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.minSubtotalMillimes, minSubtotalMillimes) || other.minSubtotalMillimes == minSubtotalMillimes)&&(identical(other.maxUses, maxUses) || other.maxUses == maxUses)&&(identical(other.oncePerBuyer, oncePerBuyer) || other.oncePerBuyer == oncePerBuyer)&&(identical(other.followersOnly, followersOnly) || other.followersOnly == followersOnly)&&(identical(other.returningOnly, returningOnly) || other.returningOnly == returningOnly)&&(identical(other.buyerId, buyerId) || other.buyerId == buyerId)&&(identical(other.rewardOrderId, rewardOrderId) || other.rewardOrderId == rewardOrderId)&&(identical(other.active, active) || other.active == active)&&(identical(other.uses, uses) || other.uses == uses));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,sellerId,code,kind,value,expiresAt,createdAt,minSubtotalMillimes,maxUses,oncePerBuyer,followersOnly,returningOnly,buyerId,rewardOrderId,active,uses);
}

@override
String toString() {
    return 'Coupon(id: $id, sellerId: $sellerId, code: $code, kind: $kind, value: $value, expiresAt: $expiresAt, createdAt: $createdAt, minSubtotalMillimes: $minSubtotalMillimes, maxUses: $maxUses, oncePerBuyer: $oncePerBuyer, followersOnly: $followersOnly, returningOnly: $returningOnly, buyerId: $buyerId, rewardOrderId: $rewardOrderId, active: $active, uses: $uses)';
}


}

/// @nodoc
abstract mixin class _$CouponCopyWith<$Res> implements $CouponCopyWith<$Res> {
  factory _$CouponCopyWith(_Coupon value, $Res Function(_Coupon) _then) = __$CouponCopyWithImpl;
@override @useResult
$Res call({
 String id, String sellerId, String code, DiscountKind kind, int value, DateTime expiresAt, DateTime createdAt, int minSubtotalMillimes, int? maxUses, bool oncePerBuyer, bool followersOnly, bool returningOnly, String? buyerId, String? rewardOrderId, bool active, int uses
});




}
/// @nodoc
class __$CouponCopyWithImpl<$Res>
    implements _$CouponCopyWith<$Res> {
  __$CouponCopyWithImpl(this._self, this._then);

  final _Coupon _self;
  final $Res Function(_Coupon) _then;

/// Create a copy of Coupon
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? sellerId = null,Object? code = null,Object? kind = null,Object? value = null,Object? expiresAt = null,Object? createdAt = null,Object? minSubtotalMillimes = null,Object? maxUses = freezed,Object? oncePerBuyer = null,Object? followersOnly = null,Object? returningOnly = null,Object? buyerId = freezed,Object? rewardOrderId = freezed,Object? active = null,Object? uses = null,}) {
  return _then(_Coupon(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sellerId: null == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as DiscountKind,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as int,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,minSubtotalMillimes: null == minSubtotalMillimes ? _self.minSubtotalMillimes : minSubtotalMillimes // ignore: cast_nullable_to_non_nullable
as int,maxUses: freezed == maxUses ? _self.maxUses : maxUses // ignore: cast_nullable_to_non_nullable
as int?,oncePerBuyer: null == oncePerBuyer ? _self.oncePerBuyer : oncePerBuyer // ignore: cast_nullable_to_non_nullable
as bool,followersOnly: null == followersOnly ? _self.followersOnly : followersOnly // ignore: cast_nullable_to_non_nullable
as bool,returningOnly: null == returningOnly ? _self.returningOnly : returningOnly // ignore: cast_nullable_to_non_nullable
as bool,buyerId: freezed == buyerId ? _self.buyerId : buyerId // ignore: cast_nullable_to_non_nullable
as String?,rewardOrderId: freezed == rewardOrderId ? _self.rewardOrderId : rewardOrderId // ignore: cast_nullable_to_non_nullable
as String?,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,uses: null == uses ? _self.uses : uses // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
