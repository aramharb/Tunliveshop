// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'loyalty.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LoyaltyEntry {

 String get userId; String get orderId; String get sellerId; LoyaltyEntryKind get kind; int get points; DateTime get createdAt;
/// Create a copy of LoyaltyEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LoyaltyEntryCopyWith<LoyaltyEntry> get copyWith => _$LoyaltyEntryCopyWithImpl<LoyaltyEntry>(this as LoyaltyEntry, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LoyaltyEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LoyaltyEntry&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.orderId, _this.orderId) || other.orderId == _this.orderId)&&(identical(other.sellerId, _this.sellerId) || other.sellerId == _this.sellerId)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.points, _this.points) || other.points == _this.points)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}


@override
int get hashCode {
  final _this = this as LoyaltyEntry;
  return Object.hash(runtimeType,_this.userId,_this.orderId,_this.sellerId,_this.kind,_this.points,_this.createdAt);
}

@override
String toString() {
  final _this = this as LoyaltyEntry;
  return 'LoyaltyEntry(userId: ${_this.userId}, orderId: ${_this.orderId}, sellerId: ${_this.sellerId}, kind: ${_this.kind}, points: ${_this.points}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $LoyaltyEntryCopyWith<$Res>  {
  factory $LoyaltyEntryCopyWith(LoyaltyEntry value, $Res Function(LoyaltyEntry) _then) = _$LoyaltyEntryCopyWithImpl;
@useResult
$Res call({
 String userId, String orderId, String sellerId, LoyaltyEntryKind kind, int points, DateTime createdAt
});




}
/// @nodoc
class _$LoyaltyEntryCopyWithImpl<$Res>
    implements $LoyaltyEntryCopyWith<$Res> {
  _$LoyaltyEntryCopyWithImpl(this._self, this._then);

  final LoyaltyEntry _self;
  final $Res Function(LoyaltyEntry) _then;

/// Create a copy of LoyaltyEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? orderId = null,Object? sellerId = null,Object? kind = null,Object? points = null,Object? createdAt = null,}) {
  return _then(LoyaltyEntry(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String,sellerId: null == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as LoyaltyEntryKind,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [LoyaltyEntry].
extension LoyaltyEntryPatterns on LoyaltyEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LoyaltyEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LoyaltyEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LoyaltyEntry value)  $default,){
final _that = this;
switch (_that) {
case _LoyaltyEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LoyaltyEntry value)?  $default,){
final _that = this;
switch (_that) {
case _LoyaltyEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  String orderId,  String sellerId,  LoyaltyEntryKind kind,  int points,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LoyaltyEntry() when $default != null:
return $default(_that.userId,_that.orderId,_that.sellerId,_that.kind,_that.points,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  String orderId,  String sellerId,  LoyaltyEntryKind kind,  int points,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _LoyaltyEntry():
return $default(_that.userId,_that.orderId,_that.sellerId,_that.kind,_that.points,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  String orderId,  String sellerId,  LoyaltyEntryKind kind,  int points,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _LoyaltyEntry() when $default != null:
return $default(_that.userId,_that.orderId,_that.sellerId,_that.kind,_that.points,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc


class _LoyaltyEntry implements LoyaltyEntry {
  const _LoyaltyEntry({required this.userId, required this.orderId, required this.sellerId, required this.kind, required this.points, required this.createdAt});
  

@override final  String userId;
@override final  String orderId;
@override final  String sellerId;
@override final  LoyaltyEntryKind kind;
@override final  int points;
@override final  DateTime createdAt;

/// Create a copy of LoyaltyEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoyaltyEntryCopyWith<_LoyaltyEntry> get copyWith => __$LoyaltyEntryCopyWithImpl<_LoyaltyEntry>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LoyaltyEntry&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.sellerId, sellerId) || other.sellerId == sellerId)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.points, points) || other.points == points)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,userId,orderId,sellerId,kind,points,createdAt);
}

@override
String toString() {
    return 'LoyaltyEntry(userId: $userId, orderId: $orderId, sellerId: $sellerId, kind: $kind, points: $points, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$LoyaltyEntryCopyWith<$Res> implements $LoyaltyEntryCopyWith<$Res> {
  factory _$LoyaltyEntryCopyWith(_LoyaltyEntry value, $Res Function(_LoyaltyEntry) _then) = __$LoyaltyEntryCopyWithImpl;
@override @useResult
$Res call({
 String userId, String orderId, String sellerId, LoyaltyEntryKind kind, int points, DateTime createdAt
});




}
/// @nodoc
class __$LoyaltyEntryCopyWithImpl<$Res>
    implements _$LoyaltyEntryCopyWith<$Res> {
  __$LoyaltyEntryCopyWithImpl(this._self, this._then);

  final _LoyaltyEntry _self;
  final $Res Function(_LoyaltyEntry) _then;

/// Create a copy of LoyaltyEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? orderId = null,Object? sellerId = null,Object? kind = null,Object? points = null,Object? createdAt = null,}) {
  return _then(_LoyaltyEntry(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String,sellerId: null == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as LoyaltyEntryKind,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc
mixin _$LoyaltyProgram {

 String get sellerId; int get ordersNeeded; DiscountKind get kind; int get value; int get days; bool get active;
/// Create a copy of LoyaltyProgram
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LoyaltyProgramCopyWith<LoyaltyProgram> get copyWith => _$LoyaltyProgramCopyWithImpl<LoyaltyProgram>(this as LoyaltyProgram, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LoyaltyProgram;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LoyaltyProgram&&(identical(other.sellerId, _this.sellerId) || other.sellerId == _this.sellerId)&&(identical(other.ordersNeeded, _this.ordersNeeded) || other.ordersNeeded == _this.ordersNeeded)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.value, _this.value) || other.value == _this.value)&&(identical(other.days, _this.days) || other.days == _this.days)&&(identical(other.active, _this.active) || other.active == _this.active));
}


@override
int get hashCode {
  final _this = this as LoyaltyProgram;
  return Object.hash(runtimeType,_this.sellerId,_this.ordersNeeded,_this.kind,_this.value,_this.days,_this.active);
}

@override
String toString() {
  final _this = this as LoyaltyProgram;
  return 'LoyaltyProgram(sellerId: ${_this.sellerId}, ordersNeeded: ${_this.ordersNeeded}, kind: ${_this.kind}, value: ${_this.value}, days: ${_this.days}, active: ${_this.active})';
}


}

/// @nodoc
abstract mixin class $LoyaltyProgramCopyWith<$Res>  {
  factory $LoyaltyProgramCopyWith(LoyaltyProgram value, $Res Function(LoyaltyProgram) _then) = _$LoyaltyProgramCopyWithImpl;
@useResult
$Res call({
 String sellerId, int ordersNeeded, DiscountKind kind, int value, int days, bool active
});




}
/// @nodoc
class _$LoyaltyProgramCopyWithImpl<$Res>
    implements $LoyaltyProgramCopyWith<$Res> {
  _$LoyaltyProgramCopyWithImpl(this._self, this._then);

  final LoyaltyProgram _self;
  final $Res Function(LoyaltyProgram) _then;

/// Create a copy of LoyaltyProgram
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sellerId = null,Object? ordersNeeded = null,Object? kind = null,Object? value = null,Object? days = null,Object? active = null,}) {
  return _then(LoyaltyProgram(
sellerId: null == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String,ordersNeeded: null == ordersNeeded ? _self.ordersNeeded : ordersNeeded // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as DiscountKind,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as int,days: null == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as int,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [LoyaltyProgram].
extension LoyaltyProgramPatterns on LoyaltyProgram {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LoyaltyProgram value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LoyaltyProgram() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LoyaltyProgram value)  $default,){
final _that = this;
switch (_that) {
case _LoyaltyProgram():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LoyaltyProgram value)?  $default,){
final _that = this;
switch (_that) {
case _LoyaltyProgram() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String sellerId,  int ordersNeeded,  DiscountKind kind,  int value,  int days,  bool active)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LoyaltyProgram() when $default != null:
return $default(_that.sellerId,_that.ordersNeeded,_that.kind,_that.value,_that.days,_that.active);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String sellerId,  int ordersNeeded,  DiscountKind kind,  int value,  int days,  bool active)  $default,) {final _that = this;
switch (_that) {
case _LoyaltyProgram():
return $default(_that.sellerId,_that.ordersNeeded,_that.kind,_that.value,_that.days,_that.active);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String sellerId,  int ordersNeeded,  DiscountKind kind,  int value,  int days,  bool active)?  $default,) {final _that = this;
switch (_that) {
case _LoyaltyProgram() when $default != null:
return $default(_that.sellerId,_that.ordersNeeded,_that.kind,_that.value,_that.days,_that.active);case _:
  return null;

}
}

}

/// @nodoc


class _LoyaltyProgram implements LoyaltyProgram {
  const _LoyaltyProgram({required this.sellerId, required this.ordersNeeded, required this.kind, required this.value, required this.days, this.active = true});
  

@override final  String sellerId;
@override final  int ordersNeeded;
@override final  DiscountKind kind;
@override final  int value;
@override final  int days;
@override@JsonKey() final  bool active;

/// Create a copy of LoyaltyProgram
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LoyaltyProgramCopyWith<_LoyaltyProgram> get copyWith => __$LoyaltyProgramCopyWithImpl<_LoyaltyProgram>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LoyaltyProgram&&(identical(other.sellerId, sellerId) || other.sellerId == sellerId)&&(identical(other.ordersNeeded, ordersNeeded) || other.ordersNeeded == ordersNeeded)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.value, value) || other.value == value)&&(identical(other.days, days) || other.days == days)&&(identical(other.active, active) || other.active == active));
}


@override
int get hashCode {
    return Object.hash(runtimeType,sellerId,ordersNeeded,kind,value,days,active);
}

@override
String toString() {
    return 'LoyaltyProgram(sellerId: $sellerId, ordersNeeded: $ordersNeeded, kind: $kind, value: $value, days: $days, active: $active)';
}


}

/// @nodoc
abstract mixin class _$LoyaltyProgramCopyWith<$Res> implements $LoyaltyProgramCopyWith<$Res> {
  factory _$LoyaltyProgramCopyWith(_LoyaltyProgram value, $Res Function(_LoyaltyProgram) _then) = __$LoyaltyProgramCopyWithImpl;
@override @useResult
$Res call({
 String sellerId, int ordersNeeded, DiscountKind kind, int value, int days, bool active
});




}
/// @nodoc
class __$LoyaltyProgramCopyWithImpl<$Res>
    implements _$LoyaltyProgramCopyWith<$Res> {
  __$LoyaltyProgramCopyWithImpl(this._self, this._then);

  final _LoyaltyProgram _self;
  final $Res Function(_LoyaltyProgram) _then;

/// Create a copy of LoyaltyProgram
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sellerId = null,Object? ordersNeeded = null,Object? kind = null,Object? value = null,Object? days = null,Object? active = null,}) {
  return _then(_LoyaltyProgram(
sellerId: null == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String,ordersNeeded: null == ordersNeeded ? _self.ordersNeeded : ordersNeeded // ignore: cast_nullable_to_non_nullable
as int,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as DiscountKind,value: null == value ? _self.value : value // ignore: cast_nullable_to_non_nullable
as int,days: null == days ? _self.days : days // ignore: cast_nullable_to_non_nullable
as int,active: null == active ? _self.active : active // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
