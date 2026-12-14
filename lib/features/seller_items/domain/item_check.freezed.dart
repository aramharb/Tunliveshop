// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'item_check.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ItemCheck {

 String get itemId; String get liveId; bool get photoOk; bool get priceOk; bool get sizeOk; bool get conditionOk; bool get stockOk;
/// Create a copy of ItemCheck
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItemCheckCopyWith<ItemCheck> get copyWith => _$ItemCheckCopyWithImpl<ItemCheck>(this as ItemCheck, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ItemCheck;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ItemCheck&&(identical(other.itemId, _this.itemId) || other.itemId == _this.itemId)&&(identical(other.liveId, _this.liveId) || other.liveId == _this.liveId)&&(identical(other.photoOk, _this.photoOk) || other.photoOk == _this.photoOk)&&(identical(other.priceOk, _this.priceOk) || other.priceOk == _this.priceOk)&&(identical(other.sizeOk, _this.sizeOk) || other.sizeOk == _this.sizeOk)&&(identical(other.conditionOk, _this.conditionOk) || other.conditionOk == _this.conditionOk)&&(identical(other.stockOk, _this.stockOk) || other.stockOk == _this.stockOk));
}


@override
int get hashCode {
  final _this = this as ItemCheck;
  return Object.hash(runtimeType,_this.itemId,_this.liveId,_this.photoOk,_this.priceOk,_this.sizeOk,_this.conditionOk,_this.stockOk);
}

@override
String toString() {
  final _this = this as ItemCheck;
  return 'ItemCheck(itemId: ${_this.itemId}, liveId: ${_this.liveId}, photoOk: ${_this.photoOk}, priceOk: ${_this.priceOk}, sizeOk: ${_this.sizeOk}, conditionOk: ${_this.conditionOk}, stockOk: ${_this.stockOk})';
}


}

/// @nodoc
abstract mixin class $ItemCheckCopyWith<$Res>  {
  factory $ItemCheckCopyWith(ItemCheck value, $Res Function(ItemCheck) _then) = _$ItemCheckCopyWithImpl;
@useResult
$Res call({
 String itemId, String liveId, bool photoOk, bool priceOk, bool sizeOk, bool conditionOk, bool stockOk
});




}
/// @nodoc
class _$ItemCheckCopyWithImpl<$Res>
    implements $ItemCheckCopyWith<$Res> {
  _$ItemCheckCopyWithImpl(this._self, this._then);

  final ItemCheck _self;
  final $Res Function(ItemCheck) _then;

/// Create a copy of ItemCheck
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? itemId = null,Object? liveId = null,Object? photoOk = null,Object? priceOk = null,Object? sizeOk = null,Object? conditionOk = null,Object? stockOk = null,}) {
  return _then(ItemCheck(
itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,liveId: null == liveId ? _self.liveId : liveId // ignore: cast_nullable_to_non_nullable
as String,photoOk: null == photoOk ? _self.photoOk : photoOk // ignore: cast_nullable_to_non_nullable
as bool,priceOk: null == priceOk ? _self.priceOk : priceOk // ignore: cast_nullable_to_non_nullable
as bool,sizeOk: null == sizeOk ? _self.sizeOk : sizeOk // ignore: cast_nullable_to_non_nullable
as bool,conditionOk: null == conditionOk ? _self.conditionOk : conditionOk // ignore: cast_nullable_to_non_nullable
as bool,stockOk: null == stockOk ? _self.stockOk : stockOk // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [ItemCheck].
extension ItemCheckPatterns on ItemCheck {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ItemCheck value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ItemCheck() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ItemCheck value)  $default,){
final _that = this;
switch (_that) {
case _ItemCheck():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ItemCheck value)?  $default,){
final _that = this;
switch (_that) {
case _ItemCheck() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String itemId,  String liveId,  bool photoOk,  bool priceOk,  bool sizeOk,  bool conditionOk,  bool stockOk)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ItemCheck() when $default != null:
return $default(_that.itemId,_that.liveId,_that.photoOk,_that.priceOk,_that.sizeOk,_that.conditionOk,_that.stockOk);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String itemId,  String liveId,  bool photoOk,  bool priceOk,  bool sizeOk,  bool conditionOk,  bool stockOk)  $default,) {final _that = this;
switch (_that) {
case _ItemCheck():
return $default(_that.itemId,_that.liveId,_that.photoOk,_that.priceOk,_that.sizeOk,_that.conditionOk,_that.stockOk);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String itemId,  String liveId,  bool photoOk,  bool priceOk,  bool sizeOk,  bool conditionOk,  bool stockOk)?  $default,) {final _that = this;
switch (_that) {
case _ItemCheck() when $default != null:
return $default(_that.itemId,_that.liveId,_that.photoOk,_that.priceOk,_that.sizeOk,_that.conditionOk,_that.stockOk);case _:
  return null;

}
}

}

/// @nodoc


class _ItemCheck extends ItemCheck {
  const _ItemCheck({required this.itemId, required this.liveId, this.photoOk = false, this.priceOk = false, this.sizeOk = false, this.conditionOk = false, this.stockOk = false}): super._();
  

@override final  String itemId;
@override final  String liveId;
@override@JsonKey() final  bool photoOk;
@override@JsonKey() final  bool priceOk;
@override@JsonKey() final  bool sizeOk;
@override@JsonKey() final  bool conditionOk;
@override@JsonKey() final  bool stockOk;

/// Create a copy of ItemCheck
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItemCheckCopyWith<_ItemCheck> get copyWith => __$ItemCheckCopyWithImpl<_ItemCheck>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ItemCheck&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.liveId, liveId) || other.liveId == liveId)&&(identical(other.photoOk, photoOk) || other.photoOk == photoOk)&&(identical(other.priceOk, priceOk) || other.priceOk == priceOk)&&(identical(other.sizeOk, sizeOk) || other.sizeOk == sizeOk)&&(identical(other.conditionOk, conditionOk) || other.conditionOk == conditionOk)&&(identical(other.stockOk, stockOk) || other.stockOk == stockOk));
}


@override
int get hashCode {
    return Object.hash(runtimeType,itemId,liveId,photoOk,priceOk,sizeOk,conditionOk,stockOk);
}

@override
String toString() {
    return 'ItemCheck(itemId: $itemId, liveId: $liveId, photoOk: $photoOk, priceOk: $priceOk, sizeOk: $sizeOk, conditionOk: $conditionOk, stockOk: $stockOk)';
}


}

/// @nodoc
abstract mixin class _$ItemCheckCopyWith<$Res> implements $ItemCheckCopyWith<$Res> {
  factory _$ItemCheckCopyWith(_ItemCheck value, $Res Function(_ItemCheck) _then) = __$ItemCheckCopyWithImpl;
@override @useResult
$Res call({
 String itemId, String liveId, bool photoOk, bool priceOk, bool sizeOk, bool conditionOk, bool stockOk
});




}
/// @nodoc
class __$ItemCheckCopyWithImpl<$Res>
    implements _$ItemCheckCopyWith<$Res> {
  __$ItemCheckCopyWithImpl(this._self, this._then);

  final _ItemCheck _self;
  final $Res Function(_ItemCheck) _then;

/// Create a copy of ItemCheck
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? itemId = null,Object? liveId = null,Object? photoOk = null,Object? priceOk = null,Object? sizeOk = null,Object? conditionOk = null,Object? stockOk = null,}) {
  return _then(_ItemCheck(
itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,liveId: null == liveId ? _self.liveId : liveId // ignore: cast_nullable_to_non_nullable
as String,photoOk: null == photoOk ? _self.photoOk : photoOk // ignore: cast_nullable_to_non_nullable
as bool,priceOk: null == priceOk ? _self.priceOk : priceOk // ignore: cast_nullable_to_non_nullable
as bool,sizeOk: null == sizeOk ? _self.sizeOk : sizeOk // ignore: cast_nullable_to_non_nullable
as bool,conditionOk: null == conditionOk ? _self.conditionOk : conditionOk // ignore: cast_nullable_to_non_nullable
as bool,stockOk: null == stockOk ? _self.stockOk : stockOk // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
