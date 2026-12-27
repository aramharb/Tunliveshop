// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'voice_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$VoiceModelState {





@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is VoiceModelState);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'VoiceModelState()';
}


}

/// @nodoc
class $VoiceModelStateCopyWith<$Res>  {
$VoiceModelStateCopyWith(VoiceModelState _, $Res Function(VoiceModelState) __);
}


/// Adds pattern-matching-related methods to [VoiceModelState].
extension VoiceModelStatePatterns on VoiceModelState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( VoiceModelChecking value)?  checking,TResult Function( VoiceModelMissing value)?  missing,TResult Function( VoiceModelDownloading value)?  downloading,TResult Function( VoiceModelInstalling value)?  installing,TResult Function( VoiceModelReady value)?  ready,required TResult orElse(),}){
final _that = this;
switch (_that) {
case VoiceModelChecking() when checking != null:
return checking(_that);case VoiceModelMissing() when missing != null:
return missing(_that);case VoiceModelDownloading() when downloading != null:
return downloading(_that);case VoiceModelInstalling() when installing != null:
return installing(_that);case VoiceModelReady() when ready != null:
return ready(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( VoiceModelChecking value)  checking,required TResult Function( VoiceModelMissing value)  missing,required TResult Function( VoiceModelDownloading value)  downloading,required TResult Function( VoiceModelInstalling value)  installing,required TResult Function( VoiceModelReady value)  ready,}){
final _that = this;
switch (_that) {
case VoiceModelChecking():
return checking(_that);case VoiceModelMissing():
return missing(_that);case VoiceModelDownloading():
return downloading(_that);case VoiceModelInstalling():
return installing(_that);case VoiceModelReady():
return ready(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( VoiceModelChecking value)?  checking,TResult? Function( VoiceModelMissing value)?  missing,TResult? Function( VoiceModelDownloading value)?  downloading,TResult? Function( VoiceModelInstalling value)?  installing,TResult? Function( VoiceModelReady value)?  ready,}){
final _that = this;
switch (_that) {
case VoiceModelChecking() when checking != null:
return checking(_that);case VoiceModelMissing() when missing != null:
return missing(_that);case VoiceModelDownloading() when downloading != null:
return downloading(_that);case VoiceModelInstalling() when installing != null:
return installing(_that);case VoiceModelReady() when ready != null:
return ready(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function()?  checking,TResult Function( int partBytes,  VoiceModelProblem? problem)?  missing,TResult Function( int receivedBytes)?  downloading,TResult Function()?  installing,TResult Function( String path)?  ready,required TResult orElse(),}) {final _that = this;
switch (_that) {
case VoiceModelChecking() when checking != null:
return checking();case VoiceModelMissing() when missing != null:
return missing(_that.partBytes,_that.problem);case VoiceModelDownloading() when downloading != null:
return downloading(_that.receivedBytes);case VoiceModelInstalling() when installing != null:
return installing();case VoiceModelReady() when ready != null:
return ready(_that.path);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function()  checking,required TResult Function( int partBytes,  VoiceModelProblem? problem)  missing,required TResult Function( int receivedBytes)  downloading,required TResult Function()  installing,required TResult Function( String path)  ready,}) {final _that = this;
switch (_that) {
case VoiceModelChecking():
return checking();case VoiceModelMissing():
return missing(_that.partBytes,_that.problem);case VoiceModelDownloading():
return downloading(_that.receivedBytes);case VoiceModelInstalling():
return installing();case VoiceModelReady():
return ready(_that.path);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function()?  checking,TResult? Function( int partBytes,  VoiceModelProblem? problem)?  missing,TResult? Function( int receivedBytes)?  downloading,TResult? Function()?  installing,TResult? Function( String path)?  ready,}) {final _that = this;
switch (_that) {
case VoiceModelChecking() when checking != null:
return checking();case VoiceModelMissing() when missing != null:
return missing(_that.partBytes,_that.problem);case VoiceModelDownloading() when downloading != null:
return downloading(_that.receivedBytes);case VoiceModelInstalling() when installing != null:
return installing();case VoiceModelReady() when ready != null:
return ready(_that.path);case _:
  return null;

}
}

}

/// @nodoc


class VoiceModelChecking implements VoiceModelState {
  const VoiceModelChecking();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is VoiceModelChecking);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'VoiceModelState.checking()';
}


}




/// @nodoc


class VoiceModelMissing implements VoiceModelState {
  const VoiceModelMissing({this.partBytes = 0, this.problem});
  

@JsonKey() final  int partBytes;
 final  VoiceModelProblem? problem;

/// Create a copy of VoiceModelState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VoiceModelMissingCopyWith<VoiceModelMissing> get copyWith => _$VoiceModelMissingCopyWithImpl<VoiceModelMissing>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is VoiceModelMissing&&(identical(other.partBytes, partBytes) || other.partBytes == partBytes)&&(identical(other.problem, problem) || other.problem == problem));
}


@override
int get hashCode {
    return Object.hash(runtimeType,partBytes,problem);
}

@override
String toString() {
    return 'VoiceModelState.missing(partBytes: $partBytes, problem: $problem)';
}


}

/// @nodoc
abstract mixin class $VoiceModelMissingCopyWith<$Res> implements $VoiceModelStateCopyWith<$Res> {
  factory $VoiceModelMissingCopyWith(VoiceModelMissing value, $Res Function(VoiceModelMissing) _then) = _$VoiceModelMissingCopyWithImpl;
@useResult
$Res call({
 int partBytes, VoiceModelProblem? problem
});




}
/// @nodoc
class _$VoiceModelMissingCopyWithImpl<$Res>
    implements $VoiceModelMissingCopyWith<$Res> {
  _$VoiceModelMissingCopyWithImpl(this._self, this._then);

  final VoiceModelMissing _self;
  final $Res Function(VoiceModelMissing) _then;

/// Create a copy of VoiceModelState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? partBytes = null,Object? problem = freezed,}) {
  return _then(VoiceModelMissing(
partBytes: null == partBytes ? _self.partBytes : partBytes // ignore: cast_nullable_to_non_nullable
as int,problem: freezed == problem ? _self.problem : problem // ignore: cast_nullable_to_non_nullable
as VoiceModelProblem?,
  ));
}


}

/// @nodoc


class VoiceModelDownloading implements VoiceModelState {
  const VoiceModelDownloading(this.receivedBytes);
  

 final  int receivedBytes;

/// Create a copy of VoiceModelState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VoiceModelDownloadingCopyWith<VoiceModelDownloading> get copyWith => _$VoiceModelDownloadingCopyWithImpl<VoiceModelDownloading>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is VoiceModelDownloading&&(identical(other.receivedBytes, receivedBytes) || other.receivedBytes == receivedBytes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,receivedBytes);
}

@override
String toString() {
    return 'VoiceModelState.downloading(receivedBytes: $receivedBytes)';
}


}

/// @nodoc
abstract mixin class $VoiceModelDownloadingCopyWith<$Res> implements $VoiceModelStateCopyWith<$Res> {
  factory $VoiceModelDownloadingCopyWith(VoiceModelDownloading value, $Res Function(VoiceModelDownloading) _then) = _$VoiceModelDownloadingCopyWithImpl;
@useResult
$Res call({
 int receivedBytes
});




}
/// @nodoc
class _$VoiceModelDownloadingCopyWithImpl<$Res>
    implements $VoiceModelDownloadingCopyWith<$Res> {
  _$VoiceModelDownloadingCopyWithImpl(this._self, this._then);

  final VoiceModelDownloading _self;
  final $Res Function(VoiceModelDownloading) _then;

/// Create a copy of VoiceModelState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? receivedBytes = null,}) {
  return _then(VoiceModelDownloading(
null == receivedBytes ? _self.receivedBytes : receivedBytes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class VoiceModelInstalling implements VoiceModelState {
  const VoiceModelInstalling();
  






@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is VoiceModelInstalling);
}


@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'VoiceModelState.installing()';
}


}




/// @nodoc


class VoiceModelReady implements VoiceModelState {
  const VoiceModelReady(this.path);
  

 final  String path;

/// Create a copy of VoiceModelState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VoiceModelReadyCopyWith<VoiceModelReady> get copyWith => _$VoiceModelReadyCopyWithImpl<VoiceModelReady>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is VoiceModelReady&&(identical(other.path, path) || other.path == path));
}


@override
int get hashCode {
    return Object.hash(runtimeType,path);
}

@override
String toString() {
    return 'VoiceModelState.ready(path: $path)';
}


}

/// @nodoc
abstract mixin class $VoiceModelReadyCopyWith<$Res> implements $VoiceModelStateCopyWith<$Res> {
  factory $VoiceModelReadyCopyWith(VoiceModelReady value, $Res Function(VoiceModelReady) _then) = _$VoiceModelReadyCopyWithImpl;
@useResult
$Res call({
 String path
});




}
/// @nodoc
class _$VoiceModelReadyCopyWithImpl<$Res>
    implements $VoiceModelReadyCopyWith<$Res> {
  _$VoiceModelReadyCopyWithImpl(this._self, this._then);

  final VoiceModelReady _self;
  final $Res Function(VoiceModelReady) _then;

/// Create a copy of VoiceModelState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? path = null,}) {
  return _then(VoiceModelReady(
null == path ? _self.path : path // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
