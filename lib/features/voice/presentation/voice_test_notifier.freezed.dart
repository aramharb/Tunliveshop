// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'voice_test_notifier.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$VoiceTestState {

 int get speaker; VoiceRound get round; int get phraseIndex; VoiceActivity get activity; VoiceProblem? get problem; VoiceTestData get data;/// Speakers who agreed to be recorded.
 Set<int> get agreed;/// Live listening: the words so far, and the last finished phrase.
 String get liveText; VoiceParse? get liveParse; int? get liveDelayMs; int get liveCards; int get liveSeconds; int get replayed;
/// Create a copy of VoiceTestState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VoiceTestStateCopyWith<VoiceTestState> get copyWith => _$VoiceTestStateCopyWithImpl<VoiceTestState>(this as VoiceTestState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as VoiceTestState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is VoiceTestState&&(identical(other.speaker, _this.speaker) || other.speaker == _this.speaker)&&(identical(other.round, _this.round) || other.round == _this.round)&&(identical(other.phraseIndex, _this.phraseIndex) || other.phraseIndex == _this.phraseIndex)&&(identical(other.activity, _this.activity) || other.activity == _this.activity)&&(identical(other.problem, _this.problem) || other.problem == _this.problem)&&(identical(other.data, _this.data) || other.data == _this.data)&&const DeepCollectionEquality().equals(other.agreed, _this.agreed)&&(identical(other.liveText, _this.liveText) || other.liveText == _this.liveText)&&(identical(other.liveParse, _this.liveParse) || other.liveParse == _this.liveParse)&&(identical(other.liveDelayMs, _this.liveDelayMs) || other.liveDelayMs == _this.liveDelayMs)&&(identical(other.liveCards, _this.liveCards) || other.liveCards == _this.liveCards)&&(identical(other.liveSeconds, _this.liveSeconds) || other.liveSeconds == _this.liveSeconds)&&(identical(other.replayed, _this.replayed) || other.replayed == _this.replayed));
}


@override
int get hashCode {
  final _this = this as VoiceTestState;
  return Object.hash(runtimeType,_this.speaker,_this.round,_this.phraseIndex,_this.activity,_this.problem,_this.data,const DeepCollectionEquality().hash(_this.agreed),_this.liveText,_this.liveParse,_this.liveDelayMs,_this.liveCards,_this.liveSeconds,_this.replayed);
}

@override
String toString() {
  final _this = this as VoiceTestState;
  return 'VoiceTestState(speaker: ${_this.speaker}, round: ${_this.round}, phraseIndex: ${_this.phraseIndex}, activity: ${_this.activity}, problem: ${_this.problem}, data: ${_this.data}, agreed: ${_this.agreed}, liveText: ${_this.liveText}, liveParse: ${_this.liveParse}, liveDelayMs: ${_this.liveDelayMs}, liveCards: ${_this.liveCards}, liveSeconds: ${_this.liveSeconds}, replayed: ${_this.replayed})';
}


}

/// @nodoc
abstract mixin class $VoiceTestStateCopyWith<$Res>  {
  factory $VoiceTestStateCopyWith(VoiceTestState value, $Res Function(VoiceTestState) _then) = _$VoiceTestStateCopyWithImpl;
@useResult
$Res call({
 int speaker, VoiceRound round, int phraseIndex, VoiceActivity activity, VoiceProblem? problem, VoiceTestData data, Set<int> agreed, String liveText, VoiceParse? liveParse, int? liveDelayMs, int liveCards, int liveSeconds, int replayed
});


$VoiceTestDataCopyWith<$Res> get data;

}
/// @nodoc
class _$VoiceTestStateCopyWithImpl<$Res>
    implements $VoiceTestStateCopyWith<$Res> {
  _$VoiceTestStateCopyWithImpl(this._self, this._then);

  final VoiceTestState _self;
  final $Res Function(VoiceTestState) _then;

/// Create a copy of VoiceTestState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? speaker = null,Object? round = null,Object? phraseIndex = null,Object? activity = null,Object? problem = freezed,Object? data = null,Object? agreed = null,Object? liveText = null,Object? liveParse = freezed,Object? liveDelayMs = freezed,Object? liveCards = null,Object? liveSeconds = null,Object? replayed = null,}) {
  return _then(VoiceTestState(
speaker: null == speaker ? _self.speaker : speaker // ignore: cast_nullable_to_non_nullable
as int,round: null == round ? _self.round : round // ignore: cast_nullable_to_non_nullable
as VoiceRound,phraseIndex: null == phraseIndex ? _self.phraseIndex : phraseIndex // ignore: cast_nullable_to_non_nullable
as int,activity: null == activity ? _self.activity : activity // ignore: cast_nullable_to_non_nullable
as VoiceActivity,problem: freezed == problem ? _self.problem : problem // ignore: cast_nullable_to_non_nullable
as VoiceProblem?,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as VoiceTestData,agreed: null == agreed ? _self.agreed : agreed // ignore: cast_nullable_to_non_nullable
as Set<int>,liveText: null == liveText ? _self.liveText : liveText // ignore: cast_nullable_to_non_nullable
as String,liveParse: freezed == liveParse ? _self.liveParse : liveParse // ignore: cast_nullable_to_non_nullable
as VoiceParse?,liveDelayMs: freezed == liveDelayMs ? _self.liveDelayMs : liveDelayMs // ignore: cast_nullable_to_non_nullable
as int?,liveCards: null == liveCards ? _self.liveCards : liveCards // ignore: cast_nullable_to_non_nullable
as int,liveSeconds: null == liveSeconds ? _self.liveSeconds : liveSeconds // ignore: cast_nullable_to_non_nullable
as int,replayed: null == replayed ? _self.replayed : replayed // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of VoiceTestState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VoiceTestDataCopyWith<$Res> get data {
  
  return $VoiceTestDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}


/// Adds pattern-matching-related methods to [VoiceTestState].
extension VoiceTestStatePatterns on VoiceTestState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _VoiceTestState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _VoiceTestState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _VoiceTestState value)  $default,){
final _that = this;
switch (_that) {
case _VoiceTestState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _VoiceTestState value)?  $default,){
final _that = this;
switch (_that) {
case _VoiceTestState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int speaker,  VoiceRound round,  int phraseIndex,  VoiceActivity activity,  VoiceProblem? problem,  VoiceTestData data,  Set<int> agreed,  String liveText,  VoiceParse? liveParse,  int? liveDelayMs,  int liveCards,  int liveSeconds,  int replayed)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _VoiceTestState() when $default != null:
return $default(_that.speaker,_that.round,_that.phraseIndex,_that.activity,_that.problem,_that.data,_that.agreed,_that.liveText,_that.liveParse,_that.liveDelayMs,_that.liveCards,_that.liveSeconds,_that.replayed);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int speaker,  VoiceRound round,  int phraseIndex,  VoiceActivity activity,  VoiceProblem? problem,  VoiceTestData data,  Set<int> agreed,  String liveText,  VoiceParse? liveParse,  int? liveDelayMs,  int liveCards,  int liveSeconds,  int replayed)  $default,) {final _that = this;
switch (_that) {
case _VoiceTestState():
return $default(_that.speaker,_that.round,_that.phraseIndex,_that.activity,_that.problem,_that.data,_that.agreed,_that.liveText,_that.liveParse,_that.liveDelayMs,_that.liveCards,_that.liveSeconds,_that.replayed);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int speaker,  VoiceRound round,  int phraseIndex,  VoiceActivity activity,  VoiceProblem? problem,  VoiceTestData data,  Set<int> agreed,  String liveText,  VoiceParse? liveParse,  int? liveDelayMs,  int liveCards,  int liveSeconds,  int replayed)?  $default,) {final _that = this;
switch (_that) {
case _VoiceTestState() when $default != null:
return $default(_that.speaker,_that.round,_that.phraseIndex,_that.activity,_that.problem,_that.data,_that.agreed,_that.liveText,_that.liveParse,_that.liveDelayMs,_that.liveCards,_that.liveSeconds,_that.replayed);case _:
  return null;

}
}

}

/// @nodoc


class _VoiceTestState extends VoiceTestState {
  const _VoiceTestState({this.speaker = practiceSpeaker, this.round = VoiceRound.quiet, this.phraseIndex = 0, this.activity = VoiceActivity.idle, this.problem, this.data = const VoiceTestData(),  Set<int> agreed = const <int>{}, this.liveText = '', this.liveParse, this.liveDelayMs, this.liveCards = 0, this.liveSeconds = 0, this.replayed = 0}): _agreed = agreed,super._();
  

@override@JsonKey() final  int speaker;
@override@JsonKey() final  VoiceRound round;
@override@JsonKey() final  int phraseIndex;
@override@JsonKey() final  VoiceActivity activity;
@override final  VoiceProblem? problem;
@override@JsonKey() final  VoiceTestData data;
/// Speakers who agreed to be recorded.
 final  Set<int> _agreed;
/// Speakers who agreed to be recorded.
@override@JsonKey() Set<int> get agreed {
  if (_agreed is EqualUnmodifiableSetView) return _agreed;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableSetView(_agreed);
}

/// Live listening: the words so far, and the last finished phrase.
@override@JsonKey() final  String liveText;
@override final  VoiceParse? liveParse;
@override final  int? liveDelayMs;
@override@JsonKey() final  int liveCards;
@override@JsonKey() final  int liveSeconds;
@override@JsonKey() final  int replayed;

/// Create a copy of VoiceTestState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VoiceTestStateCopyWith<_VoiceTestState> get copyWith => __$VoiceTestStateCopyWithImpl<_VoiceTestState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _VoiceTestState&&(identical(other.speaker, speaker) || other.speaker == speaker)&&(identical(other.round, round) || other.round == round)&&(identical(other.phraseIndex, phraseIndex) || other.phraseIndex == phraseIndex)&&(identical(other.activity, activity) || other.activity == activity)&&(identical(other.problem, problem) || other.problem == problem)&&(identical(other.data, data) || other.data == data)&&const DeepCollectionEquality().equals(other.agreed, _agreed)&&(identical(other.liveText, liveText) || other.liveText == liveText)&&(identical(other.liveParse, liveParse) || other.liveParse == liveParse)&&(identical(other.liveDelayMs, liveDelayMs) || other.liveDelayMs == liveDelayMs)&&(identical(other.liveCards, liveCards) || other.liveCards == liveCards)&&(identical(other.liveSeconds, liveSeconds) || other.liveSeconds == liveSeconds)&&(identical(other.replayed, replayed) || other.replayed == replayed));
}


@override
int get hashCode {
    return Object.hash(runtimeType,speaker,round,phraseIndex,activity,problem,data,const DeepCollectionEquality().hash(_agreed),liveText,liveParse,liveDelayMs,liveCards,liveSeconds,replayed);
}

@override
String toString() {
    return 'VoiceTestState(speaker: $speaker, round: $round, phraseIndex: $phraseIndex, activity: $activity, problem: $problem, data: $data, agreed: $agreed, liveText: $liveText, liveParse: $liveParse, liveDelayMs: $liveDelayMs, liveCards: $liveCards, liveSeconds: $liveSeconds, replayed: $replayed)';
}


}

/// @nodoc
abstract mixin class _$VoiceTestStateCopyWith<$Res> implements $VoiceTestStateCopyWith<$Res> {
  factory _$VoiceTestStateCopyWith(_VoiceTestState value, $Res Function(_VoiceTestState) _then) = __$VoiceTestStateCopyWithImpl;
@override @useResult
$Res call({
 int speaker, VoiceRound round, int phraseIndex, VoiceActivity activity, VoiceProblem? problem, VoiceTestData data, Set<int> agreed, String liveText, VoiceParse? liveParse, int? liveDelayMs, int liveCards, int liveSeconds, int replayed
});


@override $VoiceTestDataCopyWith<$Res> get data;

}
/// @nodoc
class __$VoiceTestStateCopyWithImpl<$Res>
    implements _$VoiceTestStateCopyWith<$Res> {
  __$VoiceTestStateCopyWithImpl(this._self, this._then);

  final _VoiceTestState _self;
  final $Res Function(_VoiceTestState) _then;

/// Create a copy of VoiceTestState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? speaker = null,Object? round = null,Object? phraseIndex = null,Object? activity = null,Object? problem = freezed,Object? data = null,Object? agreed = null,Object? liveText = null,Object? liveParse = freezed,Object? liveDelayMs = freezed,Object? liveCards = null,Object? liveSeconds = null,Object? replayed = null,}) {
  return _then(_VoiceTestState(
speaker: null == speaker ? _self.speaker : speaker // ignore: cast_nullable_to_non_nullable
as int,round: null == round ? _self.round : round // ignore: cast_nullable_to_non_nullable
as VoiceRound,phraseIndex: null == phraseIndex ? _self.phraseIndex : phraseIndex // ignore: cast_nullable_to_non_nullable
as int,activity: null == activity ? _self.activity : activity // ignore: cast_nullable_to_non_nullable
as VoiceActivity,problem: freezed == problem ? _self.problem : problem // ignore: cast_nullable_to_non_nullable
as VoiceProblem?,data: null == data ? _self.data : data // ignore: cast_nullable_to_non_nullable
as VoiceTestData,agreed: null == agreed ? _self._agreed : agreed // ignore: cast_nullable_to_non_nullable
as Set<int>,liveText: null == liveText ? _self.liveText : liveText // ignore: cast_nullable_to_non_nullable
as String,liveParse: freezed == liveParse ? _self.liveParse : liveParse // ignore: cast_nullable_to_non_nullable
as VoiceParse?,liveDelayMs: freezed == liveDelayMs ? _self.liveDelayMs : liveDelayMs // ignore: cast_nullable_to_non_nullable
as int?,liveCards: null == liveCards ? _self.liveCards : liveCards // ignore: cast_nullable_to_non_nullable
as int,liveSeconds: null == liveSeconds ? _self.liveSeconds : liveSeconds // ignore: cast_nullable_to_non_nullable
as int,replayed: null == replayed ? _self.replayed : replayed // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of VoiceTestState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VoiceTestDataCopyWith<$Res> get data {
  
  return $VoiceTestDataCopyWith<$Res>(_self.data, (value) {
    return _then(_self.copyWith(data: value));
  });
}
}

// dart format on
