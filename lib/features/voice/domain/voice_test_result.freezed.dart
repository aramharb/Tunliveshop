// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'voice_test_result.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PhraseResult {

/// A number, never a name.
 int get speaker; VoiceRound get round; int get phrase; PhraseScore get score;/// The raw text of the recogniser.
 String get heard;/// Every command understood in the recording, usually one.
 List<VoiceCommand> get commands;/// From the end of the phrase to the card; null when no card appeared.
 int? get delayMs;/// Time spent recognising, and length of the audio.
 int get workMs; int get audioMs;/// Extra memory of the recogniser, at its highest.
 int get memoryMb;
/// Create a copy of PhraseResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PhraseResultCopyWith<PhraseResult> get copyWith => _$PhraseResultCopyWithImpl<PhraseResult>(this as PhraseResult, _$identity);

  /// Serializes this PhraseResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PhraseResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PhraseResult&&(identical(other.speaker, _this.speaker) || other.speaker == _this.speaker)&&(identical(other.round, _this.round) || other.round == _this.round)&&(identical(other.phrase, _this.phrase) || other.phrase == _this.phrase)&&(identical(other.score, _this.score) || other.score == _this.score)&&(identical(other.heard, _this.heard) || other.heard == _this.heard)&&const DeepCollectionEquality().equals(other.commands, _this.commands)&&(identical(other.delayMs, _this.delayMs) || other.delayMs == _this.delayMs)&&(identical(other.workMs, _this.workMs) || other.workMs == _this.workMs)&&(identical(other.audioMs, _this.audioMs) || other.audioMs == _this.audioMs)&&(identical(other.memoryMb, _this.memoryMb) || other.memoryMb == _this.memoryMb));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PhraseResult;
  return Object.hash(runtimeType,_this.speaker,_this.round,_this.phrase,_this.score,_this.heard,const DeepCollectionEquality().hash(_this.commands),_this.delayMs,_this.workMs,_this.audioMs,_this.memoryMb);
}

@override
String toString() {
  final _this = this as PhraseResult;
  return 'PhraseResult(speaker: ${_this.speaker}, round: ${_this.round}, phrase: ${_this.phrase}, score: ${_this.score}, heard: ${_this.heard}, commands: ${_this.commands}, delayMs: ${_this.delayMs}, workMs: ${_this.workMs}, audioMs: ${_this.audioMs}, memoryMb: ${_this.memoryMb})';
}


}

/// @nodoc
abstract mixin class $PhraseResultCopyWith<$Res>  {
  factory $PhraseResultCopyWith(PhraseResult value, $Res Function(PhraseResult) _then) = _$PhraseResultCopyWithImpl;
@useResult
$Res call({
 int speaker, VoiceRound round, int phrase, PhraseScore score, String heard, List<VoiceCommand> commands, int? delayMs, int workMs, int audioMs, int memoryMb
});




}
/// @nodoc
class _$PhraseResultCopyWithImpl<$Res>
    implements $PhraseResultCopyWith<$Res> {
  _$PhraseResultCopyWithImpl(this._self, this._then);

  final PhraseResult _self;
  final $Res Function(PhraseResult) _then;

/// Create a copy of PhraseResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? speaker = null,Object? round = null,Object? phrase = null,Object? score = null,Object? heard = null,Object? commands = null,Object? delayMs = freezed,Object? workMs = null,Object? audioMs = null,Object? memoryMb = null,}) {
  return _then(PhraseResult(
speaker: null == speaker ? _self.speaker : speaker // ignore: cast_nullable_to_non_nullable
as int,round: null == round ? _self.round : round // ignore: cast_nullable_to_non_nullable
as VoiceRound,phrase: null == phrase ? _self.phrase : phrase // ignore: cast_nullable_to_non_nullable
as int,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as PhraseScore,heard: null == heard ? _self.heard : heard // ignore: cast_nullable_to_non_nullable
as String,commands: null == commands ? _self.commands : commands // ignore: cast_nullable_to_non_nullable
as List<VoiceCommand>,delayMs: freezed == delayMs ? _self.delayMs : delayMs // ignore: cast_nullable_to_non_nullable
as int?,workMs: null == workMs ? _self.workMs : workMs // ignore: cast_nullable_to_non_nullable
as int,audioMs: null == audioMs ? _self.audioMs : audioMs // ignore: cast_nullable_to_non_nullable
as int,memoryMb: null == memoryMb ? _self.memoryMb : memoryMb // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PhraseResult].
extension PhraseResultPatterns on PhraseResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PhraseResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PhraseResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PhraseResult value)  $default,){
final _that = this;
switch (_that) {
case _PhraseResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PhraseResult value)?  $default,){
final _that = this;
switch (_that) {
case _PhraseResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int speaker,  VoiceRound round,  int phrase,  PhraseScore score,  String heard,  List<VoiceCommand> commands,  int? delayMs,  int workMs,  int audioMs,  int memoryMb)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PhraseResult() when $default != null:
return $default(_that.speaker,_that.round,_that.phrase,_that.score,_that.heard,_that.commands,_that.delayMs,_that.workMs,_that.audioMs,_that.memoryMb);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int speaker,  VoiceRound round,  int phrase,  PhraseScore score,  String heard,  List<VoiceCommand> commands,  int? delayMs,  int workMs,  int audioMs,  int memoryMb)  $default,) {final _that = this;
switch (_that) {
case _PhraseResult():
return $default(_that.speaker,_that.round,_that.phrase,_that.score,_that.heard,_that.commands,_that.delayMs,_that.workMs,_that.audioMs,_that.memoryMb);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int speaker,  VoiceRound round,  int phrase,  PhraseScore score,  String heard,  List<VoiceCommand> commands,  int? delayMs,  int workMs,  int audioMs,  int memoryMb)?  $default,) {final _that = this;
switch (_that) {
case _PhraseResult() when $default != null:
return $default(_that.speaker,_that.round,_that.phrase,_that.score,_that.heard,_that.commands,_that.delayMs,_that.workMs,_that.audioMs,_that.memoryMb);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PhraseResult implements PhraseResult {
  const _PhraseResult({required this.speaker, required this.round, required this.phrase, required this.score, required this.heard, required  List<VoiceCommand> commands, this.delayMs, required this.workMs, required this.audioMs, required this.memoryMb}): _commands = commands;
  factory _PhraseResult.fromJson(Map<String, dynamic> json) => _$PhraseResultFromJson(json);

/// A number, never a name.
@override final  int speaker;
@override final  VoiceRound round;
@override final  int phrase;
@override final  PhraseScore score;
/// The raw text of the recogniser.
@override final  String heard;
/// Every command understood in the recording, usually one.
 final  List<VoiceCommand> _commands;
/// Every command understood in the recording, usually one.
@override List<VoiceCommand> get commands {
  if (_commands is EqualUnmodifiableListView) return _commands;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_commands);
}

/// From the end of the phrase to the card; null when no card appeared.
@override final  int? delayMs;
/// Time spent recognising, and length of the audio.
@override final  int workMs;
@override final  int audioMs;
/// Extra memory of the recogniser, at its highest.
@override final  int memoryMb;

/// Create a copy of PhraseResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PhraseResultCopyWith<_PhraseResult> get copyWith => __$PhraseResultCopyWithImpl<_PhraseResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PhraseResultToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PhraseResult&&(identical(other.speaker, speaker) || other.speaker == speaker)&&(identical(other.round, round) || other.round == round)&&(identical(other.phrase, phrase) || other.phrase == phrase)&&(identical(other.score, score) || other.score == score)&&(identical(other.heard, heard) || other.heard == heard)&&const DeepCollectionEquality().equals(other.commands, _commands)&&(identical(other.delayMs, delayMs) || other.delayMs == delayMs)&&(identical(other.workMs, workMs) || other.workMs == workMs)&&(identical(other.audioMs, audioMs) || other.audioMs == audioMs)&&(identical(other.memoryMb, memoryMb) || other.memoryMb == memoryMb));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,speaker,round,phrase,score,heard,const DeepCollectionEquality().hash(_commands),delayMs,workMs,audioMs,memoryMb);
}

@override
String toString() {
    return 'PhraseResult(speaker: $speaker, round: $round, phrase: $phrase, score: $score, heard: $heard, commands: $commands, delayMs: $delayMs, workMs: $workMs, audioMs: $audioMs, memoryMb: $memoryMb)';
}


}

/// @nodoc
abstract mixin class _$PhraseResultCopyWith<$Res> implements $PhraseResultCopyWith<$Res> {
  factory _$PhraseResultCopyWith(_PhraseResult value, $Res Function(_PhraseResult) _then) = __$PhraseResultCopyWithImpl;
@override @useResult
$Res call({
 int speaker, VoiceRound round, int phrase, PhraseScore score, String heard, List<VoiceCommand> commands, int? delayMs, int workMs, int audioMs, int memoryMb
});




}
/// @nodoc
class __$PhraseResultCopyWithImpl<$Res>
    implements _$PhraseResultCopyWith<$Res> {
  __$PhraseResultCopyWithImpl(this._self, this._then);

  final _PhraseResult _self;
  final $Res Function(_PhraseResult) _then;

/// Create a copy of PhraseResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? speaker = null,Object? round = null,Object? phrase = null,Object? score = null,Object? heard = null,Object? commands = null,Object? delayMs = freezed,Object? workMs = null,Object? audioMs = null,Object? memoryMb = null,}) {
  return _then(_PhraseResult(
speaker: null == speaker ? _self.speaker : speaker // ignore: cast_nullable_to_non_nullable
as int,round: null == round ? _self.round : round // ignore: cast_nullable_to_non_nullable
as VoiceRound,phrase: null == phrase ? _self.phrase : phrase // ignore: cast_nullable_to_non_nullable
as int,score: null == score ? _self.score : score // ignore: cast_nullable_to_non_nullable
as PhraseScore,heard: null == heard ? _self.heard : heard // ignore: cast_nullable_to_non_nullable
as String,commands: null == commands ? _self._commands : commands // ignore: cast_nullable_to_non_nullable
as List<VoiceCommand>,delayMs: freezed == delayMs ? _self.delayMs : delayMs // ignore: cast_nullable_to_non_nullable
as int?,workMs: null == workMs ? _self.workMs : workMs // ignore: cast_nullable_to_non_nullable
as int,audioMs: null == audioMs ? _self.audioMs : audioMs // ignore: cast_nullable_to_non_nullable
as int,memoryMb: null == memoryMb ? _self.memoryMb : memoryMb // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$TalkResult {

 int get audioMs; int get falseCards;
/// Create a copy of TalkResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TalkResultCopyWith<TalkResult> get copyWith => _$TalkResultCopyWithImpl<TalkResult>(this as TalkResult, _$identity);

  /// Serializes this TalkResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TalkResult;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TalkResult&&(identical(other.audioMs, _this.audioMs) || other.audioMs == _this.audioMs)&&(identical(other.falseCards, _this.falseCards) || other.falseCards == _this.falseCards));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TalkResult;
  return Object.hash(runtimeType,_this.audioMs,_this.falseCards);
}

@override
String toString() {
  final _this = this as TalkResult;
  return 'TalkResult(audioMs: ${_this.audioMs}, falseCards: ${_this.falseCards})';
}


}

/// @nodoc
abstract mixin class $TalkResultCopyWith<$Res>  {
  factory $TalkResultCopyWith(TalkResult value, $Res Function(TalkResult) _then) = _$TalkResultCopyWithImpl;
@useResult
$Res call({
 int audioMs, int falseCards
});




}
/// @nodoc
class _$TalkResultCopyWithImpl<$Res>
    implements $TalkResultCopyWith<$Res> {
  _$TalkResultCopyWithImpl(this._self, this._then);

  final TalkResult _self;
  final $Res Function(TalkResult) _then;

/// Create a copy of TalkResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? audioMs = null,Object? falseCards = null,}) {
  return _then(TalkResult(
audioMs: null == audioMs ? _self.audioMs : audioMs // ignore: cast_nullable_to_non_nullable
as int,falseCards: null == falseCards ? _self.falseCards : falseCards // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [TalkResult].
extension TalkResultPatterns on TalkResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TalkResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TalkResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TalkResult value)  $default,){
final _that = this;
switch (_that) {
case _TalkResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TalkResult value)?  $default,){
final _that = this;
switch (_that) {
case _TalkResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int audioMs,  int falseCards)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TalkResult() when $default != null:
return $default(_that.audioMs,_that.falseCards);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int audioMs,  int falseCards)  $default,) {final _that = this;
switch (_that) {
case _TalkResult():
return $default(_that.audioMs,_that.falseCards);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int audioMs,  int falseCards)?  $default,) {final _that = this;
switch (_that) {
case _TalkResult() when $default != null:
return $default(_that.audioMs,_that.falseCards);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TalkResult implements TalkResult {
  const _TalkResult({required this.audioMs, required this.falseCards});
  factory _TalkResult.fromJson(Map<String, dynamic> json) => _$TalkResultFromJson(json);

@override final  int audioMs;
@override final  int falseCards;

/// Create a copy of TalkResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TalkResultCopyWith<_TalkResult> get copyWith => __$TalkResultCopyWithImpl<_TalkResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TalkResultToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TalkResult&&(identical(other.audioMs, audioMs) || other.audioMs == audioMs)&&(identical(other.falseCards, falseCards) || other.falseCards == falseCards));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,audioMs,falseCards);
}

@override
String toString() {
    return 'TalkResult(audioMs: $audioMs, falseCards: $falseCards)';
}


}

/// @nodoc
abstract mixin class _$TalkResultCopyWith<$Res> implements $TalkResultCopyWith<$Res> {
  factory _$TalkResultCopyWith(_TalkResult value, $Res Function(_TalkResult) _then) = __$TalkResultCopyWithImpl;
@override @useResult
$Res call({
 int audioMs, int falseCards
});




}
/// @nodoc
class __$TalkResultCopyWithImpl<$Res>
    implements _$TalkResultCopyWith<$Res> {
  __$TalkResultCopyWithImpl(this._self, this._then);

  final _TalkResult _self;
  final $Res Function(_TalkResult) _then;

/// Create a copy of TalkResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? audioMs = null,Object? falseCards = null,}) {
  return _then(_TalkResult(
audioMs: null == audioMs ? _self.audioMs : audioMs // ignore: cast_nullable_to_non_nullable
as int,falseCards: null == falseCards ? _self.falseCards : falseCards // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$VoiceTestData {

 List<PhraseResult> get phrases; List<TalkResult> get talks;
/// Create a copy of VoiceTestData
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VoiceTestDataCopyWith<VoiceTestData> get copyWith => _$VoiceTestDataCopyWithImpl<VoiceTestData>(this as VoiceTestData, _$identity);

  /// Serializes this VoiceTestData to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as VoiceTestData;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VoiceTestData&&const DeepCollectionEquality().equals(other.phrases, _this.phrases)&&const DeepCollectionEquality().equals(other.talks, _this.talks));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as VoiceTestData;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.phrases),const DeepCollectionEquality().hash(_this.talks));
}

@override
String toString() {
  final _this = this as VoiceTestData;
  return 'VoiceTestData(phrases: ${_this.phrases}, talks: ${_this.talks})';
}


}

/// @nodoc
abstract mixin class $VoiceTestDataCopyWith<$Res>  {
  factory $VoiceTestDataCopyWith(VoiceTestData value, $Res Function(VoiceTestData) _then) = _$VoiceTestDataCopyWithImpl;
@useResult
$Res call({
 List<PhraseResult> phrases, List<TalkResult> talks
});




}
/// @nodoc
class _$VoiceTestDataCopyWithImpl<$Res>
    implements $VoiceTestDataCopyWith<$Res> {
  _$VoiceTestDataCopyWithImpl(this._self, this._then);

  final VoiceTestData _self;
  final $Res Function(VoiceTestData) _then;

/// Create a copy of VoiceTestData
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phrases = null,Object? talks = null,}) {
  return _then(VoiceTestData(
phrases: null == phrases ? _self.phrases : phrases // ignore: cast_nullable_to_non_nullable
as List<PhraseResult>,talks: null == talks ? _self.talks : talks // ignore: cast_nullable_to_non_nullable
as List<TalkResult>,
  ));
}

}


/// Adds pattern-matching-related methods to [VoiceTestData].
extension VoiceTestDataPatterns on VoiceTestData {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VoiceTestData value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VoiceTestData() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VoiceTestData value)  $default,){
final _that = this;
switch (_that) {
case _VoiceTestData():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VoiceTestData value)?  $default,){
final _that = this;
switch (_that) {
case _VoiceTestData() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<PhraseResult> phrases,  List<TalkResult> talks)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VoiceTestData() when $default != null:
return $default(_that.phrases,_that.talks);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<PhraseResult> phrases,  List<TalkResult> talks)  $default,) {final _that = this;
switch (_that) {
case _VoiceTestData():
return $default(_that.phrases,_that.talks);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<PhraseResult> phrases,  List<TalkResult> talks)?  $default,) {final _that = this;
switch (_that) {
case _VoiceTestData() when $default != null:
return $default(_that.phrases,_that.talks);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _VoiceTestData implements VoiceTestData {
  const _VoiceTestData({ List<PhraseResult> phrases = const [],  List<TalkResult> talks = const []}): _phrases = phrases,_talks = talks;
  factory _VoiceTestData.fromJson(Map<String, dynamic> json) => _$VoiceTestDataFromJson(json);

 final  List<PhraseResult> _phrases;
@override@JsonKey() List<PhraseResult> get phrases {
  if (_phrases is EqualUnmodifiableListView) return _phrases;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_phrases);
}

 final  List<TalkResult> _talks;
@override@JsonKey() List<TalkResult> get talks {
  if (_talks is EqualUnmodifiableListView) return _talks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_talks);
}


/// Create a copy of VoiceTestData
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VoiceTestDataCopyWith<_VoiceTestData> get copyWith => __$VoiceTestDataCopyWithImpl<_VoiceTestData>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VoiceTestDataToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VoiceTestData&&const DeepCollectionEquality().equals(other.phrases, _phrases)&&const DeepCollectionEquality().equals(other.talks, _talks));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_phrases),const DeepCollectionEquality().hash(_talks));
}

@override
String toString() {
    return 'VoiceTestData(phrases: $phrases, talks: $talks)';
}


}

/// @nodoc
abstract mixin class _$VoiceTestDataCopyWith<$Res> implements $VoiceTestDataCopyWith<$Res> {
  factory _$VoiceTestDataCopyWith(_VoiceTestData value, $Res Function(_VoiceTestData) _then) = __$VoiceTestDataCopyWithImpl;
@override @useResult
$Res call({
 List<PhraseResult> phrases, List<TalkResult> talks
});




}
/// @nodoc
class __$VoiceTestDataCopyWithImpl<$Res>
    implements _$VoiceTestDataCopyWith<$Res> {
  __$VoiceTestDataCopyWithImpl(this._self, this._then);

  final _VoiceTestData _self;
  final $Res Function(_VoiceTestData) _then;

/// Create a copy of VoiceTestData
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phrases = null,Object? talks = null,}) {
  return _then(_VoiceTestData(
phrases: null == phrases ? _self._phrases : phrases // ignore: cast_nullable_to_non_nullable
as List<PhraseResult>,talks: null == talks ? _self._talks : talks // ignore: cast_nullable_to_non_nullable
as List<TalkResult>,
  ));
}


}

/// @nodoc
mixin _$VoiceTotals {

 int get phrases; int get correct; int get wrong; int get missed;/// 9 cards out of 10 came at least this fast.
 int? get delayP90Ms; double? get realTimeFactor; int? get memoryMb;
/// Create a copy of VoiceTotals
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VoiceTotalsCopyWith<VoiceTotals> get copyWith => _$VoiceTotalsCopyWithImpl<VoiceTotals>(this as VoiceTotals, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as VoiceTotals;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VoiceTotals&&(identical(other.phrases, _this.phrases) || other.phrases == _this.phrases)&&(identical(other.correct, _this.correct) || other.correct == _this.correct)&&(identical(other.wrong, _this.wrong) || other.wrong == _this.wrong)&&(identical(other.missed, _this.missed) || other.missed == _this.missed)&&(identical(other.delayP90Ms, _this.delayP90Ms) || other.delayP90Ms == _this.delayP90Ms)&&(identical(other.realTimeFactor, _this.realTimeFactor) || other.realTimeFactor == _this.realTimeFactor)&&(identical(other.memoryMb, _this.memoryMb) || other.memoryMb == _this.memoryMb));
}


@override
int get hashCode {
  final _this = this as VoiceTotals;
  return Object.hash(runtimeType,_this.phrases,_this.correct,_this.wrong,_this.missed,_this.delayP90Ms,_this.realTimeFactor,_this.memoryMb);
}

@override
String toString() {
  final _this = this as VoiceTotals;
  return 'VoiceTotals(phrases: ${_this.phrases}, correct: ${_this.correct}, wrong: ${_this.wrong}, missed: ${_this.missed}, delayP90Ms: ${_this.delayP90Ms}, realTimeFactor: ${_this.realTimeFactor}, memoryMb: ${_this.memoryMb})';
}


}

/// @nodoc
abstract mixin class $VoiceTotalsCopyWith<$Res>  {
  factory $VoiceTotalsCopyWith(VoiceTotals value, $Res Function(VoiceTotals) _then) = _$VoiceTotalsCopyWithImpl;
@useResult
$Res call({
 int phrases, int correct, int wrong, int missed, int? delayP90Ms, double? realTimeFactor, int? memoryMb
});




}
/// @nodoc
class _$VoiceTotalsCopyWithImpl<$Res>
    implements $VoiceTotalsCopyWith<$Res> {
  _$VoiceTotalsCopyWithImpl(this._self, this._then);

  final VoiceTotals _self;
  final $Res Function(VoiceTotals) _then;

/// Create a copy of VoiceTotals
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? phrases = null,Object? correct = null,Object? wrong = null,Object? missed = null,Object? delayP90Ms = freezed,Object? realTimeFactor = freezed,Object? memoryMb = freezed,}) {
  return _then(VoiceTotals(
phrases: null == phrases ? _self.phrases : phrases // ignore: cast_nullable_to_non_nullable
as int,correct: null == correct ? _self.correct : correct // ignore: cast_nullable_to_non_nullable
as int,wrong: null == wrong ? _self.wrong : wrong // ignore: cast_nullable_to_non_nullable
as int,missed: null == missed ? _self.missed : missed // ignore: cast_nullable_to_non_nullable
as int,delayP90Ms: freezed == delayP90Ms ? _self.delayP90Ms : delayP90Ms // ignore: cast_nullable_to_non_nullable
as int?,realTimeFactor: freezed == realTimeFactor ? _self.realTimeFactor : realTimeFactor // ignore: cast_nullable_to_non_nullable
as double?,memoryMb: freezed == memoryMb ? _self.memoryMb : memoryMb // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [VoiceTotals].
extension VoiceTotalsPatterns on VoiceTotals {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VoiceTotals value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VoiceTotals() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VoiceTotals value)  $default,){
final _that = this;
switch (_that) {
case _VoiceTotals():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VoiceTotals value)?  $default,){
final _that = this;
switch (_that) {
case _VoiceTotals() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int phrases,  int correct,  int wrong,  int missed,  int? delayP90Ms,  double? realTimeFactor,  int? memoryMb)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VoiceTotals() when $default != null:
return $default(_that.phrases,_that.correct,_that.wrong,_that.missed,_that.delayP90Ms,_that.realTimeFactor,_that.memoryMb);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int phrases,  int correct,  int wrong,  int missed,  int? delayP90Ms,  double? realTimeFactor,  int? memoryMb)  $default,) {final _that = this;
switch (_that) {
case _VoiceTotals():
return $default(_that.phrases,_that.correct,_that.wrong,_that.missed,_that.delayP90Ms,_that.realTimeFactor,_that.memoryMb);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int phrases,  int correct,  int wrong,  int missed,  int? delayP90Ms,  double? realTimeFactor,  int? memoryMb)?  $default,) {final _that = this;
switch (_that) {
case _VoiceTotals() when $default != null:
return $default(_that.phrases,_that.correct,_that.wrong,_that.missed,_that.delayP90Ms,_that.realTimeFactor,_that.memoryMb);case _:
  return null;

}
}

}

/// @nodoc


class _VoiceTotals extends VoiceTotals {
  const _VoiceTotals({required this.phrases, required this.correct, required this.wrong, required this.missed, this.delayP90Ms, this.realTimeFactor, this.memoryMb}): super._();
  

@override final  int phrases;
@override final  int correct;
@override final  int wrong;
@override final  int missed;
/// 9 cards out of 10 came at least this fast.
@override final  int? delayP90Ms;
@override final  double? realTimeFactor;
@override final  int? memoryMb;

/// Create a copy of VoiceTotals
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VoiceTotalsCopyWith<_VoiceTotals> get copyWith => __$VoiceTotalsCopyWithImpl<_VoiceTotals>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VoiceTotals&&(identical(other.phrases, phrases) || other.phrases == phrases)&&(identical(other.correct, correct) || other.correct == correct)&&(identical(other.wrong, wrong) || other.wrong == wrong)&&(identical(other.missed, missed) || other.missed == missed)&&(identical(other.delayP90Ms, delayP90Ms) || other.delayP90Ms == delayP90Ms)&&(identical(other.realTimeFactor, realTimeFactor) || other.realTimeFactor == realTimeFactor)&&(identical(other.memoryMb, memoryMb) || other.memoryMb == memoryMb));
}


@override
int get hashCode {
    return Object.hash(runtimeType,phrases,correct,wrong,missed,delayP90Ms,realTimeFactor,memoryMb);
}

@override
String toString() {
    return 'VoiceTotals(phrases: $phrases, correct: $correct, wrong: $wrong, missed: $missed, delayP90Ms: $delayP90Ms, realTimeFactor: $realTimeFactor, memoryMb: $memoryMb)';
}


}

/// @nodoc
abstract mixin class _$VoiceTotalsCopyWith<$Res> implements $VoiceTotalsCopyWith<$Res> {
  factory _$VoiceTotalsCopyWith(_VoiceTotals value, $Res Function(_VoiceTotals) _then) = __$VoiceTotalsCopyWithImpl;
@override @useResult
$Res call({
 int phrases, int correct, int wrong, int missed, int? delayP90Ms, double? realTimeFactor, int? memoryMb
});




}
/// @nodoc
class __$VoiceTotalsCopyWithImpl<$Res>
    implements _$VoiceTotalsCopyWith<$Res> {
  __$VoiceTotalsCopyWithImpl(this._self, this._then);

  final _VoiceTotals _self;
  final $Res Function(_VoiceTotals) _then;

/// Create a copy of VoiceTotals
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? phrases = null,Object? correct = null,Object? wrong = null,Object? missed = null,Object? delayP90Ms = freezed,Object? realTimeFactor = freezed,Object? memoryMb = freezed,}) {
  return _then(_VoiceTotals(
phrases: null == phrases ? _self.phrases : phrases // ignore: cast_nullable_to_non_nullable
as int,correct: null == correct ? _self.correct : correct // ignore: cast_nullable_to_non_nullable
as int,wrong: null == wrong ? _self.wrong : wrong // ignore: cast_nullable_to_non_nullable
as int,missed: null == missed ? _self.missed : missed // ignore: cast_nullable_to_non_nullable
as int,delayP90Ms: freezed == delayP90Ms ? _self.delayP90Ms : delayP90Ms // ignore: cast_nullable_to_non_nullable
as int?,realTimeFactor: freezed == realTimeFactor ? _self.realTimeFactor : realTimeFactor // ignore: cast_nullable_to_non_nullable
as double?,memoryMb: freezed == memoryMb ? _self.memoryMb : memoryMb // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
