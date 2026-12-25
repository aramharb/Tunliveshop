// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'broadcast.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$BroadcastControls {

 bool get micOn; bool get cameraOn; bool get frontCamera; bool get faceMaskOn;
/// Create a copy of BroadcastControls
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BroadcastControlsCopyWith<BroadcastControls> get copyWith => _$BroadcastControlsCopyWithImpl<BroadcastControls>(this as BroadcastControls, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as BroadcastControls;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BroadcastControls&&(identical(other.micOn, _this.micOn) || other.micOn == _this.micOn)&&(identical(other.cameraOn, _this.cameraOn) || other.cameraOn == _this.cameraOn)&&(identical(other.frontCamera, _this.frontCamera) || other.frontCamera == _this.frontCamera)&&(identical(other.faceMaskOn, _this.faceMaskOn) || other.faceMaskOn == _this.faceMaskOn));
}


@override
int get hashCode {
  final _this = this as BroadcastControls;
  return Object.hash(runtimeType,_this.micOn,_this.cameraOn,_this.frontCamera,_this.faceMaskOn);
}

@override
String toString() {
  final _this = this as BroadcastControls;
  return 'BroadcastControls(micOn: ${_this.micOn}, cameraOn: ${_this.cameraOn}, frontCamera: ${_this.frontCamera}, faceMaskOn: ${_this.faceMaskOn})';
}


}

/// @nodoc
abstract mixin class $BroadcastControlsCopyWith<$Res>  {
  factory $BroadcastControlsCopyWith(BroadcastControls value, $Res Function(BroadcastControls) _then) = _$BroadcastControlsCopyWithImpl;
@useResult
$Res call({
 bool micOn, bool cameraOn, bool frontCamera, bool faceMaskOn
});




}
/// @nodoc
class _$BroadcastControlsCopyWithImpl<$Res>
    implements $BroadcastControlsCopyWith<$Res> {
  _$BroadcastControlsCopyWithImpl(this._self, this._then);

  final BroadcastControls _self;
  final $Res Function(BroadcastControls) _then;

/// Create a copy of BroadcastControls
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? micOn = null,Object? cameraOn = null,Object? frontCamera = null,Object? faceMaskOn = null,}) {
  return _then(BroadcastControls(
micOn: null == micOn ? _self.micOn : micOn // ignore: cast_nullable_to_non_nullable
as bool,cameraOn: null == cameraOn ? _self.cameraOn : cameraOn // ignore: cast_nullable_to_non_nullable
as bool,frontCamera: null == frontCamera ? _self.frontCamera : frontCamera // ignore: cast_nullable_to_non_nullable
as bool,faceMaskOn: null == faceMaskOn ? _self.faceMaskOn : faceMaskOn // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [BroadcastControls].
extension BroadcastControlsPatterns on BroadcastControls {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BroadcastControls value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BroadcastControls() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BroadcastControls value)  $default,){
final _that = this;
switch (_that) {
case _BroadcastControls():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BroadcastControls value)?  $default,){
final _that = this;
switch (_that) {
case _BroadcastControls() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool micOn,  bool cameraOn,  bool frontCamera,  bool faceMaskOn)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BroadcastControls() when $default != null:
return $default(_that.micOn,_that.cameraOn,_that.frontCamera,_that.faceMaskOn);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool micOn,  bool cameraOn,  bool frontCamera,  bool faceMaskOn)  $default,) {final _that = this;
switch (_that) {
case _BroadcastControls():
return $default(_that.micOn,_that.cameraOn,_that.frontCamera,_that.faceMaskOn);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool micOn,  bool cameraOn,  bool frontCamera,  bool faceMaskOn)?  $default,) {final _that = this;
switch (_that) {
case _BroadcastControls() when $default != null:
return $default(_that.micOn,_that.cameraOn,_that.frontCamera,_that.faceMaskOn);case _:
  return null;

}
}

}

/// @nodoc


class _BroadcastControls implements BroadcastControls {
  const _BroadcastControls({this.micOn = true, this.cameraOn = true, this.frontCamera = true, this.faceMaskOn = false});
  

@override@JsonKey() final  bool micOn;
@override@JsonKey() final  bool cameraOn;
@override@JsonKey() final  bool frontCamera;
@override@JsonKey() final  bool faceMaskOn;

/// Create a copy of BroadcastControls
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BroadcastControlsCopyWith<_BroadcastControls> get copyWith => __$BroadcastControlsCopyWithImpl<_BroadcastControls>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BroadcastControls&&(identical(other.micOn, micOn) || other.micOn == micOn)&&(identical(other.cameraOn, cameraOn) || other.cameraOn == cameraOn)&&(identical(other.frontCamera, frontCamera) || other.frontCamera == frontCamera)&&(identical(other.faceMaskOn, faceMaskOn) || other.faceMaskOn == faceMaskOn));
}


@override
int get hashCode {
    return Object.hash(runtimeType,micOn,cameraOn,frontCamera,faceMaskOn);
}

@override
String toString() {
    return 'BroadcastControls(micOn: $micOn, cameraOn: $cameraOn, frontCamera: $frontCamera, faceMaskOn: $faceMaskOn)';
}


}

/// @nodoc
abstract mixin class _$BroadcastControlsCopyWith<$Res> implements $BroadcastControlsCopyWith<$Res> {
  factory _$BroadcastControlsCopyWith(_BroadcastControls value, $Res Function(_BroadcastControls) _then) = __$BroadcastControlsCopyWithImpl;
@override @useResult
$Res call({
 bool micOn, bool cameraOn, bool frontCamera, bool faceMaskOn
});




}
/// @nodoc
class __$BroadcastControlsCopyWithImpl<$Res>
    implements _$BroadcastControlsCopyWith<$Res> {
  __$BroadcastControlsCopyWithImpl(this._self, this._then);

  final _BroadcastControls _self;
  final $Res Function(_BroadcastControls) _then;

/// Create a copy of BroadcastControls
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? micOn = null,Object? cameraOn = null,Object? frontCamera = null,Object? faceMaskOn = null,}) {
  return _then(_BroadcastControls(
micOn: null == micOn ? _self.micOn : micOn // ignore: cast_nullable_to_non_nullable
as bool,cameraOn: null == cameraOn ? _self.cameraOn : cameraOn // ignore: cast_nullable_to_non_nullable
as bool,frontCamera: null == frontCamera ? _self.frontCamera : frontCamera // ignore: cast_nullable_to_non_nullable
as bool,faceMaskOn: null == faceMaskOn ? _self.faceMaskOn : faceMaskOn // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

// dart format on
