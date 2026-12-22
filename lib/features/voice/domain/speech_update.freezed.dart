// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'speech_update.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SpeechUpdate {

/// The words of the current phrase so far.
 String get text;/// The phrase is over: [text] will not change any more.
 bool get isFinal;/// How much audio was read.
 int get audioMs;/// When this was known, counting the time the phone needed to compute it.
 int get readyMs;/// When the voice stopped, seen from the sound level.
 int get speechEndMs;
/// Create a copy of SpeechUpdate
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SpeechUpdateCopyWith<SpeechUpdate> get copyWith => _$SpeechUpdateCopyWithImpl<SpeechUpdate>(this as SpeechUpdate, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SpeechUpdate;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SpeechUpdate&&(identical(other.text, _this.text) || other.text == _this.text)&&(identical(other.isFinal, _this.isFinal) || other.isFinal == _this.isFinal)&&(identical(other.audioMs, _this.audioMs) || other.audioMs == _this.audioMs)&&(identical(other.readyMs, _this.readyMs) || other.readyMs == _this.readyMs)&&(identical(other.speechEndMs, _this.speechEndMs) || other.speechEndMs == _this.speechEndMs));
}


@override
int get hashCode {
  final _this = this as SpeechUpdate;
  return Object.hash(runtimeType,_this.text,_this.isFinal,_this.audioMs,_this.readyMs,_this.speechEndMs);
}

@override
String toString() {
  final _this = this as SpeechUpdate;
  return 'SpeechUpdate(text: ${_this.text}, isFinal: ${_this.isFinal}, audioMs: ${_this.audioMs}, readyMs: ${_this.readyMs}, speechEndMs: ${_this.speechEndMs})';
}


}

/// @nodoc
abstract mixin class $SpeechUpdateCopyWith<$Res>  {
  factory $SpeechUpdateCopyWith(SpeechUpdate value, $Res Function(SpeechUpdate) _then) = _$SpeechUpdateCopyWithImpl;
@useResult
$Res call({
 String text, bool isFinal, int audioMs, int readyMs, int speechEndMs
});




}
/// @nodoc
class _$SpeechUpdateCopyWithImpl<$Res>
    implements $SpeechUpdateCopyWith<$Res> {
  _$SpeechUpdateCopyWithImpl(this._self, this._then);

  final SpeechUpdate _self;
  final $Res Function(SpeechUpdate) _then;

/// Create a copy of SpeechUpdate
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? text = null,Object? isFinal = null,Object? audioMs = null,Object? readyMs = null,Object? speechEndMs = null,}) {
  return _then(SpeechUpdate(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,isFinal: null == isFinal ? _self.isFinal : isFinal // ignore: cast_nullable_to_non_nullable
as bool,audioMs: null == audioMs ? _self.audioMs : audioMs // ignore: cast_nullable_to_non_nullable
as int,readyMs: null == readyMs ? _self.readyMs : readyMs // ignore: cast_nullable_to_non_nullable
as int,speechEndMs: null == speechEndMs ? _self.speechEndMs : speechEndMs // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SpeechUpdate].
extension SpeechUpdatePatterns on SpeechUpdate {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SpeechUpdate value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SpeechUpdate() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SpeechUpdate value)  $default,){
final _that = this;
switch (_that) {
case _SpeechUpdate():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SpeechUpdate value)?  $default,){
final _that = this;
switch (_that) {
case _SpeechUpdate() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String text,  bool isFinal,  int audioMs,  int readyMs,  int speechEndMs)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SpeechUpdate() when $default != null:
return $default(_that.text,_that.isFinal,_that.audioMs,_that.readyMs,_that.speechEndMs);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String text,  bool isFinal,  int audioMs,  int readyMs,  int speechEndMs)  $default,) {final _that = this;
switch (_that) {
case _SpeechUpdate():
return $default(_that.text,_that.isFinal,_that.audioMs,_that.readyMs,_that.speechEndMs);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String text,  bool isFinal,  int audioMs,  int readyMs,  int speechEndMs)?  $default,) {final _that = this;
switch (_that) {
case _SpeechUpdate() when $default != null:
return $default(_that.text,_that.isFinal,_that.audioMs,_that.readyMs,_that.speechEndMs);case _:
  return null;

}
}

}

/// @nodoc


class _SpeechUpdate implements SpeechUpdate {
  const _SpeechUpdate({required this.text, required this.isFinal, required this.audioMs, required this.readyMs, required this.speechEndMs});
  

/// The words of the current phrase so far.
@override final  String text;
/// The phrase is over: [text] will not change any more.
@override final  bool isFinal;
/// How much audio was read.
@override final  int audioMs;
/// When this was known, counting the time the phone needed to compute it.
@override final  int readyMs;
/// When the voice stopped, seen from the sound level.
@override final  int speechEndMs;

/// Create a copy of SpeechUpdate
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SpeechUpdateCopyWith<_SpeechUpdate> get copyWith => __$SpeechUpdateCopyWithImpl<_SpeechUpdate>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SpeechUpdate&&(identical(other.text, text) || other.text == text)&&(identical(other.isFinal, isFinal) || other.isFinal == isFinal)&&(identical(other.audioMs, audioMs) || other.audioMs == audioMs)&&(identical(other.readyMs, readyMs) || other.readyMs == readyMs)&&(identical(other.speechEndMs, speechEndMs) || other.speechEndMs == speechEndMs));
}


@override
int get hashCode {
    return Object.hash(runtimeType,text,isFinal,audioMs,readyMs,speechEndMs);
}

@override
String toString() {
    return 'SpeechUpdate(text: $text, isFinal: $isFinal, audioMs: $audioMs, readyMs: $readyMs, speechEndMs: $speechEndMs)';
}


}

/// @nodoc
abstract mixin class _$SpeechUpdateCopyWith<$Res> implements $SpeechUpdateCopyWith<$Res> {
  factory _$SpeechUpdateCopyWith(_SpeechUpdate value, $Res Function(_SpeechUpdate) _then) = __$SpeechUpdateCopyWithImpl;
@override @useResult
$Res call({
 String text, bool isFinal, int audioMs, int readyMs, int speechEndMs
});




}
/// @nodoc
class __$SpeechUpdateCopyWithImpl<$Res>
    implements _$SpeechUpdateCopyWith<$Res> {
  __$SpeechUpdateCopyWithImpl(this._self, this._then);

  final _SpeechUpdate _self;
  final $Res Function(_SpeechUpdate) _then;

/// Create a copy of SpeechUpdate
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? text = null,Object? isFinal = null,Object? audioMs = null,Object? readyMs = null,Object? speechEndMs = null,}) {
  return _then(_SpeechUpdate(
text: null == text ? _self.text : text // ignore: cast_nullable_to_non_nullable
as String,isFinal: null == isFinal ? _self.isFinal : isFinal // ignore: cast_nullable_to_non_nullable
as bool,audioMs: null == audioMs ? _self.audioMs : audioMs // ignore: cast_nullable_to_non_nullable
as int,readyMs: null == readyMs ? _self.readyMs : readyMs // ignore: cast_nullable_to_non_nullable
as int,speechEndMs: null == speechEndMs ? _self.speechEndMs : speechEndMs // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$SpeechReading {

/// The finished phrases, in order.
 List<SpeechUpdate> get phrases;/// Time spent recognising.
 int get workMs;/// Extra memory since before the model was loaded, at its highest.
 int get memoryMb;
/// Create a copy of SpeechReading
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SpeechReadingCopyWith<SpeechReading> get copyWith => _$SpeechReadingCopyWithImpl<SpeechReading>(this as SpeechReading, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SpeechReading;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SpeechReading&&const DeepCollectionEquality().equals(other.phrases, _this.phrases)&&(identical(other.workMs, _this.workMs) || other.workMs == _this.workMs)&&(identical(other.memoryMb, _this.memoryMb) || other.memoryMb == _this.memoryMb));
}


@override
int get hashCode {
  final _this = this as SpeechReading;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.phrases),_this.workMs,_this.memoryMb);
}

@override
String toString() {
  final _this = this as SpeechReading;
  return 'SpeechReading(phrases: ${_this.phrases}, workMs: ${_this.workMs}, memoryMb: ${_this.memoryMb})';
}


}

/// @nodoc
abstract mixin class $SpeechReadingCopyWith<$Res>  {
  factory $SpeechReadingCopyWith(SpeechReading value, $Res Function(SpeechReading) _then) = _$SpeechReadingCopyWithImpl;
@useResult
$Res call({
 List<SpeechUpdate> phrases, int workMs, int memoryMb
});




}
/// @nodoc
class _$SpeechReadingCopyWithImpl<$Res>
    implements $SpeechReadingCopyWith<$Res> {
  _$SpeechReadingCopyWithImpl(this._self, this._then);

  final SpeechReading _self;
  final $Res Function(SpeechReading) _then;

/// Create a copy of SpeechReading
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phrases = null,Object? workMs = null,Object? memoryMb = null,}) {
  return _then(SpeechReading(
phrases: null == phrases ? _self.phrases : phrases // ignore: cast_nullable_to_non_nullable
as List<SpeechUpdate>,workMs: null == workMs ? _self.workMs : workMs // ignore: cast_nullable_to_non_nullable
as int,memoryMb: null == memoryMb ? _self.memoryMb : memoryMb // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SpeechReading].
extension SpeechReadingPatterns on SpeechReading {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SpeechReading value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SpeechReading() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SpeechReading value)  $default,){
final _that = this;
switch (_that) {
case _SpeechReading():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SpeechReading value)?  $default,){
final _that = this;
switch (_that) {
case _SpeechReading() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<SpeechUpdate> phrases,  int workMs,  int memoryMb)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SpeechReading() when $default != null:
return $default(_that.phrases,_that.workMs,_that.memoryMb);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<SpeechUpdate> phrases,  int workMs,  int memoryMb)  $default,) {final _that = this;
switch (_that) {
case _SpeechReading():
return $default(_that.phrases,_that.workMs,_that.memoryMb);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<SpeechUpdate> phrases,  int workMs,  int memoryMb)?  $default,) {final _that = this;
switch (_that) {
case _SpeechReading() when $default != null:
return $default(_that.phrases,_that.workMs,_that.memoryMb);case _:
  return null;

}
}

}

/// @nodoc


class _SpeechReading implements SpeechReading {
  const _SpeechReading({required  List<SpeechUpdate> phrases, required this.workMs, required this.memoryMb}): _phrases = phrases;
  

/// The finished phrases, in order.
 final  List<SpeechUpdate> _phrases;
/// The finished phrases, in order.
@override List<SpeechUpdate> get phrases {
  if (_phrases is EqualUnmodifiableListView) return _phrases;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_phrases);
}

/// Time spent recognising.
@override final  int workMs;
/// Extra memory since before the model was loaded, at its highest.
@override final  int memoryMb;

/// Create a copy of SpeechReading
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SpeechReadingCopyWith<_SpeechReading> get copyWith => __$SpeechReadingCopyWithImpl<_SpeechReading>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SpeechReading&&const DeepCollectionEquality().equals(other.phrases, _phrases)&&(identical(other.workMs, workMs) || other.workMs == workMs)&&(identical(other.memoryMb, memoryMb) || other.memoryMb == memoryMb));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_phrases),workMs,memoryMb);
}

@override
String toString() {
    return 'SpeechReading(phrases: $phrases, workMs: $workMs, memoryMb: $memoryMb)';
}


}

/// @nodoc
abstract mixin class _$SpeechReadingCopyWith<$Res> implements $SpeechReadingCopyWith<$Res> {
  factory _$SpeechReadingCopyWith(_SpeechReading value, $Res Function(_SpeechReading) _then) = __$SpeechReadingCopyWithImpl;
@override @useResult
$Res call({
 List<SpeechUpdate> phrases, int workMs, int memoryMb
});




}
/// @nodoc
class __$SpeechReadingCopyWithImpl<$Res>
    implements _$SpeechReadingCopyWith<$Res> {
  __$SpeechReadingCopyWithImpl(this._self, this._then);

  final _SpeechReading _self;
  final $Res Function(_SpeechReading) _then;

/// Create a copy of SpeechReading
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phrases = null,Object? workMs = null,Object? memoryMb = null,}) {
  return _then(_SpeechReading(
phrases: null == phrases ? _self._phrases : phrases // ignore: cast_nullable_to_non_nullable
as List<SpeechUpdate>,workMs: null == workMs ? _self.workMs : workMs // ignore: cast_nullable_to_non_nullable
as int,memoryMb: null == memoryMb ? _self.memoryMb : memoryMb // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
