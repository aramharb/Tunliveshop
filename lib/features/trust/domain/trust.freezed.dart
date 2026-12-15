// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'trust.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$AccountRestriction {

 RestrictionKind get kind; String? get reason; DateTime? get until;
/// Create a copy of AccountRestriction
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AccountRestrictionCopyWith<AccountRestriction> get copyWith => _$AccountRestrictionCopyWithImpl<AccountRestriction>(this as AccountRestriction, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AccountRestriction;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AccountRestriction&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.reason, _this.reason) || other.reason == _this.reason)&&(identical(other.until, _this.until) || other.until == _this.until));
}


@override
int get hashCode {
  final _this = this as AccountRestriction;
  return Object.hash(runtimeType,_this.kind,_this.reason,_this.until);
}

@override
String toString() {
  final _this = this as AccountRestriction;
  return 'AccountRestriction(kind: ${_this.kind}, reason: ${_this.reason}, until: ${_this.until})';
}


}

/// @nodoc
abstract mixin class $AccountRestrictionCopyWith<$Res>  {
  factory $AccountRestrictionCopyWith(AccountRestriction value, $Res Function(AccountRestriction) _then) = _$AccountRestrictionCopyWithImpl;
@useResult
$Res call({
 RestrictionKind kind, String? reason, DateTime? until
});




}
/// @nodoc
class _$AccountRestrictionCopyWithImpl<$Res>
    implements $AccountRestrictionCopyWith<$Res> {
  _$AccountRestrictionCopyWithImpl(this._self, this._then);

  final AccountRestriction _self;
  final $Res Function(AccountRestriction) _then;

/// Create a copy of AccountRestriction
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? kind = null,Object? reason = freezed,Object? until = freezed,}) {
  return _then(AccountRestriction(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as RestrictionKind,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,until: freezed == until ? _self.until : until // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [AccountRestriction].
extension AccountRestrictionPatterns on AccountRestriction {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AccountRestriction value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AccountRestriction() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AccountRestriction value)  $default,){
final _that = this;
switch (_that) {
case _AccountRestriction():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AccountRestriction value)?  $default,){
final _that = this;
switch (_that) {
case _AccountRestriction() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( RestrictionKind kind,  String? reason,  DateTime? until)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AccountRestriction() when $default != null:
return $default(_that.kind,_that.reason,_that.until);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( RestrictionKind kind,  String? reason,  DateTime? until)  $default,) {final _that = this;
switch (_that) {
case _AccountRestriction():
return $default(_that.kind,_that.reason,_that.until);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( RestrictionKind kind,  String? reason,  DateTime? until)?  $default,) {final _that = this;
switch (_that) {
case _AccountRestriction() when $default != null:
return $default(_that.kind,_that.reason,_that.until);case _:
  return null;

}
}

}

/// @nodoc


class _AccountRestriction implements AccountRestriction {
  const _AccountRestriction({required this.kind, this.reason, this.until});
  

@override final  RestrictionKind kind;
@override final  String? reason;
@override final  DateTime? until;

/// Create a copy of AccountRestriction
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AccountRestrictionCopyWith<_AccountRestriction> get copyWith => __$AccountRestrictionCopyWithImpl<_AccountRestriction>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AccountRestriction&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.reason, reason) || other.reason == reason)&&(identical(other.until, until) || other.until == until));
}


@override
int get hashCode {
    return Object.hash(runtimeType,kind,reason,until);
}

@override
String toString() {
    return 'AccountRestriction(kind: $kind, reason: $reason, until: $until)';
}


}

/// @nodoc
abstract mixin class _$AccountRestrictionCopyWith<$Res> implements $AccountRestrictionCopyWith<$Res> {
  factory _$AccountRestrictionCopyWith(_AccountRestriction value, $Res Function(_AccountRestriction) _then) = __$AccountRestrictionCopyWithImpl;
@override @useResult
$Res call({
 RestrictionKind kind, String? reason, DateTime? until
});




}
/// @nodoc
class __$AccountRestrictionCopyWithImpl<$Res>
    implements _$AccountRestrictionCopyWith<$Res> {
  __$AccountRestrictionCopyWithImpl(this._self, this._then);

  final _AccountRestriction _self;
  final $Res Function(_AccountRestriction) _then;

/// Create a copy of AccountRestriction
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? kind = null,Object? reason = freezed,Object? until = freezed,}) {
  return _then(_AccountRestriction(
kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as RestrictionKind,reason: freezed == reason ? _self.reason : reason // ignore: cast_nullable_to_non_nullable
as String?,until: freezed == until ? _self.until : until // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
mixin _$TrustSettings {

 int get maxOpenReservations; int get restrictedMaxOpenReservations; int get historyDays;
/// Create a copy of TrustSettings
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TrustSettingsCopyWith<TrustSettings> get copyWith => _$TrustSettingsCopyWithImpl<TrustSettings>(this as TrustSettings, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TrustSettings;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TrustSettings&&(identical(other.maxOpenReservations, _this.maxOpenReservations) || other.maxOpenReservations == _this.maxOpenReservations)&&(identical(other.restrictedMaxOpenReservations, _this.restrictedMaxOpenReservations) || other.restrictedMaxOpenReservations == _this.restrictedMaxOpenReservations)&&(identical(other.historyDays, _this.historyDays) || other.historyDays == _this.historyDays));
}


@override
int get hashCode {
  final _this = this as TrustSettings;
  return Object.hash(runtimeType,_this.maxOpenReservations,_this.restrictedMaxOpenReservations,_this.historyDays);
}

@override
String toString() {
  final _this = this as TrustSettings;
  return 'TrustSettings(maxOpenReservations: ${_this.maxOpenReservations}, restrictedMaxOpenReservations: ${_this.restrictedMaxOpenReservations}, historyDays: ${_this.historyDays})';
}


}

/// @nodoc
abstract mixin class $TrustSettingsCopyWith<$Res>  {
  factory $TrustSettingsCopyWith(TrustSettings value, $Res Function(TrustSettings) _then) = _$TrustSettingsCopyWithImpl;
@useResult
$Res call({
 int maxOpenReservations, int restrictedMaxOpenReservations, int historyDays
});




}
/// @nodoc
class _$TrustSettingsCopyWithImpl<$Res>
    implements $TrustSettingsCopyWith<$Res> {
  _$TrustSettingsCopyWithImpl(this._self, this._then);

  final TrustSettings _self;
  final $Res Function(TrustSettings) _then;

/// Create a copy of TrustSettings
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? maxOpenReservations = null,Object? restrictedMaxOpenReservations = null,Object? historyDays = null,}) {
  return _then(TrustSettings(
maxOpenReservations: null == maxOpenReservations ? _self.maxOpenReservations : maxOpenReservations // ignore: cast_nullable_to_non_nullable
as int,restrictedMaxOpenReservations: null == restrictedMaxOpenReservations ? _self.restrictedMaxOpenReservations : restrictedMaxOpenReservations // ignore: cast_nullable_to_non_nullable
as int,historyDays: null == historyDays ? _self.historyDays : historyDays // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [TrustSettings].
extension TrustSettingsPatterns on TrustSettings {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TrustSettings value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TrustSettings() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TrustSettings value)  $default,){
final _that = this;
switch (_that) {
case _TrustSettings():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TrustSettings value)?  $default,){
final _that = this;
switch (_that) {
case _TrustSettings() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int maxOpenReservations,  int restrictedMaxOpenReservations,  int historyDays)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TrustSettings() when $default != null:
return $default(_that.maxOpenReservations,_that.restrictedMaxOpenReservations,_that.historyDays);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int maxOpenReservations,  int restrictedMaxOpenReservations,  int historyDays)  $default,) {final _that = this;
switch (_that) {
case _TrustSettings():
return $default(_that.maxOpenReservations,_that.restrictedMaxOpenReservations,_that.historyDays);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int maxOpenReservations,  int restrictedMaxOpenReservations,  int historyDays)?  $default,) {final _that = this;
switch (_that) {
case _TrustSettings() when $default != null:
return $default(_that.maxOpenReservations,_that.restrictedMaxOpenReservations,_that.historyDays);case _:
  return null;

}
}

}

/// @nodoc


class _TrustSettings implements TrustSettings {
  const _TrustSettings({this.maxOpenReservations = 10, this.restrictedMaxOpenReservations = 2, this.historyDays = 180});
  

@override@JsonKey() final  int maxOpenReservations;
@override@JsonKey() final  int restrictedMaxOpenReservations;
@override@JsonKey() final  int historyDays;

/// Create a copy of TrustSettings
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TrustSettingsCopyWith<_TrustSettings> get copyWith => __$TrustSettingsCopyWithImpl<_TrustSettings>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TrustSettings&&(identical(other.maxOpenReservations, maxOpenReservations) || other.maxOpenReservations == maxOpenReservations)&&(identical(other.restrictedMaxOpenReservations, restrictedMaxOpenReservations) || other.restrictedMaxOpenReservations == restrictedMaxOpenReservations)&&(identical(other.historyDays, historyDays) || other.historyDays == historyDays));
}


@override
int get hashCode {
    return Object.hash(runtimeType,maxOpenReservations,restrictedMaxOpenReservations,historyDays);
}

@override
String toString() {
    return 'TrustSettings(maxOpenReservations: $maxOpenReservations, restrictedMaxOpenReservations: $restrictedMaxOpenReservations, historyDays: $historyDays)';
}


}

/// @nodoc
abstract mixin class _$TrustSettingsCopyWith<$Res> implements $TrustSettingsCopyWith<$Res> {
  factory _$TrustSettingsCopyWith(_TrustSettings value, $Res Function(_TrustSettings) _then) = __$TrustSettingsCopyWithImpl;
@override @useResult
$Res call({
 int maxOpenReservations, int restrictedMaxOpenReservations, int historyDays
});




}
/// @nodoc
class __$TrustSettingsCopyWithImpl<$Res>
    implements _$TrustSettingsCopyWith<$Res> {
  __$TrustSettingsCopyWithImpl(this._self, this._then);

  final _TrustSettings _self;
  final $Res Function(_TrustSettings) _then;

/// Create a copy of TrustSettings
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? maxOpenReservations = null,Object? restrictedMaxOpenReservations = null,Object? historyDays = null,}) {
  return _then(_TrustSettings(
maxOpenReservations: null == maxOpenReservations ? _self.maxOpenReservations : maxOpenReservations // ignore: cast_nullable_to_non_nullable
as int,restrictedMaxOpenReservations: null == restrictedMaxOpenReservations ? _self.restrictedMaxOpenReservations : restrictedMaxOpenReservations // ignore: cast_nullable_to_non_nullable
as int,historyDays: null == historyDays ? _self.historyDays : historyDays // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$RestrictionAppeal {

 String get id; String get userId; String get message; AppealStatus get status; DateTime get createdAt; String? get answer;
/// Create a copy of RestrictionAppeal
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RestrictionAppealCopyWith<RestrictionAppeal> get copyWith => _$RestrictionAppealCopyWithImpl<RestrictionAppeal>(this as RestrictionAppeal, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RestrictionAppeal;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RestrictionAppeal&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.message, _this.message) || other.message == _this.message)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.answer, _this.answer) || other.answer == _this.answer));
}


@override
int get hashCode {
  final _this = this as RestrictionAppeal;
  return Object.hash(runtimeType,_this.id,_this.userId,_this.message,_this.status,_this.createdAt,_this.answer);
}

@override
String toString() {
  final _this = this as RestrictionAppeal;
  return 'RestrictionAppeal(id: ${_this.id}, userId: ${_this.userId}, message: ${_this.message}, status: ${_this.status}, createdAt: ${_this.createdAt}, answer: ${_this.answer})';
}


}

/// @nodoc
abstract mixin class $RestrictionAppealCopyWith<$Res>  {
  factory $RestrictionAppealCopyWith(RestrictionAppeal value, $Res Function(RestrictionAppeal) _then) = _$RestrictionAppealCopyWithImpl;
@useResult
$Res call({
 String id, String userId, String message, AppealStatus status, DateTime createdAt, String? answer
});




}
/// @nodoc
class _$RestrictionAppealCopyWithImpl<$Res>
    implements $RestrictionAppealCopyWith<$Res> {
  _$RestrictionAppealCopyWithImpl(this._self, this._then);

  final RestrictionAppeal _self;
  final $Res Function(RestrictionAppeal) _then;

/// Create a copy of RestrictionAppeal
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? userId = null,Object? message = null,Object? status = null,Object? createdAt = null,Object? answer = freezed,}) {
  return _then(RestrictionAppeal(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppealStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,answer: freezed == answer ? _self.answer : answer // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [RestrictionAppeal].
extension RestrictionAppealPatterns on RestrictionAppeal {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RestrictionAppeal value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RestrictionAppeal() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RestrictionAppeal value)  $default,){
final _that = this;
switch (_that) {
case _RestrictionAppeal():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RestrictionAppeal value)?  $default,){
final _that = this;
switch (_that) {
case _RestrictionAppeal() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String userId,  String message,  AppealStatus status,  DateTime createdAt,  String? answer)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RestrictionAppeal() when $default != null:
return $default(_that.id,_that.userId,_that.message,_that.status,_that.createdAt,_that.answer);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String userId,  String message,  AppealStatus status,  DateTime createdAt,  String? answer)  $default,) {final _that = this;
switch (_that) {
case _RestrictionAppeal():
return $default(_that.id,_that.userId,_that.message,_that.status,_that.createdAt,_that.answer);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String userId,  String message,  AppealStatus status,  DateTime createdAt,  String? answer)?  $default,) {final _that = this;
switch (_that) {
case _RestrictionAppeal() when $default != null:
return $default(_that.id,_that.userId,_that.message,_that.status,_that.createdAt,_that.answer);case _:
  return null;

}
}

}

/// @nodoc


class _RestrictionAppeal implements RestrictionAppeal {
  const _RestrictionAppeal({required this.id, required this.userId, required this.message, required this.status, required this.createdAt, this.answer});
  

@override final  String id;
@override final  String userId;
@override final  String message;
@override final  AppealStatus status;
@override final  DateTime createdAt;
@override final  String? answer;

/// Create a copy of RestrictionAppeal
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RestrictionAppealCopyWith<_RestrictionAppeal> get copyWith => __$RestrictionAppealCopyWithImpl<_RestrictionAppeal>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RestrictionAppeal&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.message, message) || other.message == message)&&(identical(other.status, status) || other.status == status)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.answer, answer) || other.answer == answer));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,userId,message,status,createdAt,answer);
}

@override
String toString() {
    return 'RestrictionAppeal(id: $id, userId: $userId, message: $message, status: $status, createdAt: $createdAt, answer: $answer)';
}


}

/// @nodoc
abstract mixin class _$RestrictionAppealCopyWith<$Res> implements $RestrictionAppealCopyWith<$Res> {
  factory _$RestrictionAppealCopyWith(_RestrictionAppeal value, $Res Function(_RestrictionAppeal) _then) = __$RestrictionAppealCopyWithImpl;
@override @useResult
$Res call({
 String id, String userId, String message, AppealStatus status, DateTime createdAt, String? answer
});




}
/// @nodoc
class __$RestrictionAppealCopyWithImpl<$Res>
    implements _$RestrictionAppealCopyWith<$Res> {
  __$RestrictionAppealCopyWithImpl(this._self, this._then);

  final _RestrictionAppeal _self;
  final $Res Function(_RestrictionAppeal) _then;

/// Create a copy of RestrictionAppeal
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? userId = null,Object? message = null,Object? status = null,Object? createdAt = null,Object? answer = freezed,}) {
  return _then(_RestrictionAppeal(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AppealStatus,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,answer: freezed == answer ? _self.answer : answer // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$MyTrust {

 TrustLevel get level; int get openReservations; int get reservationLimit; DateTime? get restrictedUntil; AppealStatus? get appealStatus;
/// Create a copy of MyTrust
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MyTrustCopyWith<MyTrust> get copyWith => _$MyTrustCopyWithImpl<MyTrust>(this as MyTrust, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MyTrust;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MyTrust&&(identical(other.level, _this.level) || other.level == _this.level)&&(identical(other.openReservations, _this.openReservations) || other.openReservations == _this.openReservations)&&(identical(other.reservationLimit, _this.reservationLimit) || other.reservationLimit == _this.reservationLimit)&&(identical(other.restrictedUntil, _this.restrictedUntil) || other.restrictedUntil == _this.restrictedUntil)&&(identical(other.appealStatus, _this.appealStatus) || other.appealStatus == _this.appealStatus));
}


@override
int get hashCode {
  final _this = this as MyTrust;
  return Object.hash(runtimeType,_this.level,_this.openReservations,_this.reservationLimit,_this.restrictedUntil,_this.appealStatus);
}

@override
String toString() {
  final _this = this as MyTrust;
  return 'MyTrust(level: ${_this.level}, openReservations: ${_this.openReservations}, reservationLimit: ${_this.reservationLimit}, restrictedUntil: ${_this.restrictedUntil}, appealStatus: ${_this.appealStatus})';
}


}

/// @nodoc
abstract mixin class $MyTrustCopyWith<$Res>  {
  factory $MyTrustCopyWith(MyTrust value, $Res Function(MyTrust) _then) = _$MyTrustCopyWithImpl;
@useResult
$Res call({
 TrustLevel level, int openReservations, int reservationLimit, DateTime? restrictedUntil, AppealStatus? appealStatus
});




}
/// @nodoc
class _$MyTrustCopyWithImpl<$Res>
    implements $MyTrustCopyWith<$Res> {
  _$MyTrustCopyWithImpl(this._self, this._then);

  final MyTrust _self;
  final $Res Function(MyTrust) _then;

/// Create a copy of MyTrust
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? level = null,Object? openReservations = null,Object? reservationLimit = null,Object? restrictedUntil = freezed,Object? appealStatus = freezed,}) {
  return _then(MyTrust(
level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as TrustLevel,openReservations: null == openReservations ? _self.openReservations : openReservations // ignore: cast_nullable_to_non_nullable
as int,reservationLimit: null == reservationLimit ? _self.reservationLimit : reservationLimit // ignore: cast_nullable_to_non_nullable
as int,restrictedUntil: freezed == restrictedUntil ? _self.restrictedUntil : restrictedUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,appealStatus: freezed == appealStatus ? _self.appealStatus : appealStatus // ignore: cast_nullable_to_non_nullable
as AppealStatus?,
  ));
}

}


/// Adds pattern-matching-related methods to [MyTrust].
extension MyTrustPatterns on MyTrust {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MyTrust value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MyTrust() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MyTrust value)  $default,){
final _that = this;
switch (_that) {
case _MyTrust():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MyTrust value)?  $default,){
final _that = this;
switch (_that) {
case _MyTrust() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( TrustLevel level,  int openReservations,  int reservationLimit,  DateTime? restrictedUntil,  AppealStatus? appealStatus)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MyTrust() when $default != null:
return $default(_that.level,_that.openReservations,_that.reservationLimit,_that.restrictedUntil,_that.appealStatus);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( TrustLevel level,  int openReservations,  int reservationLimit,  DateTime? restrictedUntil,  AppealStatus? appealStatus)  $default,) {final _that = this;
switch (_that) {
case _MyTrust():
return $default(_that.level,_that.openReservations,_that.reservationLimit,_that.restrictedUntil,_that.appealStatus);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( TrustLevel level,  int openReservations,  int reservationLimit,  DateTime? restrictedUntil,  AppealStatus? appealStatus)?  $default,) {final _that = this;
switch (_that) {
case _MyTrust() when $default != null:
return $default(_that.level,_that.openReservations,_that.reservationLimit,_that.restrictedUntil,_that.appealStatus);case _:
  return null;

}
}

}

/// @nodoc


class _MyTrust extends MyTrust {
  const _MyTrust({required this.level, required this.openReservations, required this.reservationLimit, this.restrictedUntil, this.appealStatus}): super._();
  

@override final  TrustLevel level;
@override final  int openReservations;
@override final  int reservationLimit;
@override final  DateTime? restrictedUntil;
@override final  AppealStatus? appealStatus;

/// Create a copy of MyTrust
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MyTrustCopyWith<_MyTrust> get copyWith => __$MyTrustCopyWithImpl<_MyTrust>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MyTrust&&(identical(other.level, level) || other.level == level)&&(identical(other.openReservations, openReservations) || other.openReservations == openReservations)&&(identical(other.reservationLimit, reservationLimit) || other.reservationLimit == reservationLimit)&&(identical(other.restrictedUntil, restrictedUntil) || other.restrictedUntil == restrictedUntil)&&(identical(other.appealStatus, appealStatus) || other.appealStatus == appealStatus));
}


@override
int get hashCode {
    return Object.hash(runtimeType,level,openReservations,reservationLimit,restrictedUntil,appealStatus);
}

@override
String toString() {
    return 'MyTrust(level: $level, openReservations: $openReservations, reservationLimit: $reservationLimit, restrictedUntil: $restrictedUntil, appealStatus: $appealStatus)';
}


}

/// @nodoc
abstract mixin class _$MyTrustCopyWith<$Res> implements $MyTrustCopyWith<$Res> {
  factory _$MyTrustCopyWith(_MyTrust value, $Res Function(_MyTrust) _then) = __$MyTrustCopyWithImpl;
@override @useResult
$Res call({
 TrustLevel level, int openReservations, int reservationLimit, DateTime? restrictedUntil, AppealStatus? appealStatus
});




}
/// @nodoc
class __$MyTrustCopyWithImpl<$Res>
    implements _$MyTrustCopyWith<$Res> {
  __$MyTrustCopyWithImpl(this._self, this._then);

  final _MyTrust _self;
  final $Res Function(_MyTrust) _then;

/// Create a copy of MyTrust
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? level = null,Object? openReservations = null,Object? reservationLimit = null,Object? restrictedUntil = freezed,Object? appealStatus = freezed,}) {
  return _then(_MyTrust(
level: null == level ? _self.level : level // ignore: cast_nullable_to_non_nullable
as TrustLevel,openReservations: null == openReservations ? _self.openReservations : openReservations // ignore: cast_nullable_to_non_nullable
as int,reservationLimit: null == reservationLimit ? _self.reservationLimit : reservationLimit // ignore: cast_nullable_to_non_nullable
as int,restrictedUntil: freezed == restrictedUntil ? _self.restrictedUntil : restrictedUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,appealStatus: freezed == appealStatus ? _self.appealStatus : appealStatus // ignore: cast_nullable_to_non_nullable
as AppealStatus?,
  ));
}


}

// dart format on
