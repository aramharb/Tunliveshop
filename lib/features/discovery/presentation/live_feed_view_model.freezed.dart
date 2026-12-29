// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'live_feed_view_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LiveFeedState {

/// What the buyer searched and picked in the top bar. Only lives on air
/// are ever asked for, whatever this says.
 LiveFilter get filter; List<LiveSession> get lives;/// Why each live was picked for the buyer (P3-03), by live id.
 Map<String, RecommendReason> get reasons; int? get nextPage; bool get loading; AppFailure? get failure;/// Goes up each time the filter changes, so the feed starts again from
/// its first live. A plain reload keeps it.
 int get filterGeneration;/// When the first page was loaded, to check it again after a while.
 DateTime? get loadedAt;
/// Create a copy of LiveFeedState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LiveFeedStateCopyWith<LiveFeedState> get copyWith => _$LiveFeedStateCopyWithImpl<LiveFeedState>(this as LiveFeedState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LiveFeedState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LiveFeedState&&(identical(other.filter, _this.filter) || other.filter == _this.filter)&&const DeepCollectionEquality().equals(other.lives, _this.lives)&&const DeepCollectionEquality().equals(other.reasons, _this.reasons)&&(identical(other.nextPage, _this.nextPage) || other.nextPage == _this.nextPage)&&(identical(other.loading, _this.loading) || other.loading == _this.loading)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&(identical(other.filterGeneration, _this.filterGeneration) || other.filterGeneration == _this.filterGeneration)&&(identical(other.loadedAt, _this.loadedAt) || other.loadedAt == _this.loadedAt));
}


@override
int get hashCode {
  final _this = this as LiveFeedState;
  return Object.hash(runtimeType,_this.filter,const DeepCollectionEquality().hash(_this.lives),const DeepCollectionEquality().hash(_this.reasons),_this.nextPage,_this.loading,_this.failure,_this.filterGeneration,_this.loadedAt);
}

@override
String toString() {
  final _this = this as LiveFeedState;
  return 'LiveFeedState(filter: ${_this.filter}, lives: ${_this.lives}, reasons: ${_this.reasons}, nextPage: ${_this.nextPage}, loading: ${_this.loading}, failure: ${_this.failure}, filterGeneration: ${_this.filterGeneration}, loadedAt: ${_this.loadedAt})';
}


}

/// @nodoc
abstract mixin class $LiveFeedStateCopyWith<$Res>  {
  factory $LiveFeedStateCopyWith(LiveFeedState value, $Res Function(LiveFeedState) _then) = _$LiveFeedStateCopyWithImpl;
@useResult
$Res call({
 LiveFilter filter, List<LiveSession> lives, Map<String, RecommendReason> reasons, int? nextPage, bool loading, AppFailure? failure, int filterGeneration, DateTime? loadedAt
});


$LiveFilterCopyWith<$Res> get filter;

}
/// @nodoc
class _$LiveFeedStateCopyWithImpl<$Res>
    implements $LiveFeedStateCopyWith<$Res> {
  _$LiveFeedStateCopyWithImpl(this._self, this._then);

  final LiveFeedState _self;
  final $Res Function(LiveFeedState) _then;

/// Create a copy of LiveFeedState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? filter = null,Object? lives = null,Object? reasons = null,Object? nextPage = freezed,Object? loading = null,Object? failure = freezed,Object? filterGeneration = null,Object? loadedAt = freezed,}) {
  return _then(LiveFeedState(
filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as LiveFilter,lives: null == lives ? _self.lives : lives // ignore: cast_nullable_to_non_nullable
as List<LiveSession>,reasons: null == reasons ? _self.reasons : reasons // ignore: cast_nullable_to_non_nullable
as Map<String, RecommendReason>,nextPage: freezed == nextPage ? _self.nextPage : nextPage // ignore: cast_nullable_to_non_nullable
as int?,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,filterGeneration: null == filterGeneration ? _self.filterGeneration : filterGeneration // ignore: cast_nullable_to_non_nullable
as int,loadedAt: freezed == loadedAt ? _self.loadedAt : loadedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of LiveFeedState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LiveFilterCopyWith<$Res> get filter {
  
  return $LiveFilterCopyWith<$Res>(_self.filter, (value) {
    return _then(_self.copyWith(filter: value));
  });
}
}


/// Adds pattern-matching-related methods to [LiveFeedState].
extension LiveFeedStatePatterns on LiveFeedState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LiveFeedState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LiveFeedState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LiveFeedState value)  $default,){
final _that = this;
switch (_that) {
case _LiveFeedState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LiveFeedState value)?  $default,){
final _that = this;
switch (_that) {
case _LiveFeedState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( LiveFilter filter,  List<LiveSession> lives,  Map<String, RecommendReason> reasons,  int? nextPage,  bool loading,  AppFailure? failure,  int filterGeneration,  DateTime? loadedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LiveFeedState() when $default != null:
return $default(_that.filter,_that.lives,_that.reasons,_that.nextPage,_that.loading,_that.failure,_that.filterGeneration,_that.loadedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( LiveFilter filter,  List<LiveSession> lives,  Map<String, RecommendReason> reasons,  int? nextPage,  bool loading,  AppFailure? failure,  int filterGeneration,  DateTime? loadedAt)  $default,) {final _that = this;
switch (_that) {
case _LiveFeedState():
return $default(_that.filter,_that.lives,_that.reasons,_that.nextPage,_that.loading,_that.failure,_that.filterGeneration,_that.loadedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( LiveFilter filter,  List<LiveSession> lives,  Map<String, RecommendReason> reasons,  int? nextPage,  bool loading,  AppFailure? failure,  int filterGeneration,  DateTime? loadedAt)?  $default,) {final _that = this;
switch (_that) {
case _LiveFeedState() when $default != null:
return $default(_that.filter,_that.lives,_that.reasons,_that.nextPage,_that.loading,_that.failure,_that.filterGeneration,_that.loadedAt);case _:
  return null;

}
}

}

/// @nodoc


class _LiveFeedState implements LiveFeedState {
  const _LiveFeedState({this.filter = const LiveFilter(),  List<LiveSession> lives = const <LiveSession>[],  Map<String, RecommendReason> reasons = const <String, RecommendReason>{}, this.nextPage, this.loading = true, this.failure, this.filterGeneration = 0, this.loadedAt}): _lives = lives,_reasons = reasons;
  

/// What the buyer searched and picked in the top bar. Only lives on air
/// are ever asked for, whatever this says.
@override@JsonKey() final  LiveFilter filter;
 final  List<LiveSession> _lives;
@override@JsonKey() List<LiveSession> get lives {
  if (_lives is EqualUnmodifiableListView) return _lives;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lives);
}

/// Why each live was picked for the buyer (P3-03), by live id.
 final  Map<String, RecommendReason> _reasons;
/// Why each live was picked for the buyer (P3-03), by live id.
@override@JsonKey() Map<String, RecommendReason> get reasons {
  if (_reasons is EqualUnmodifiableMapView) return _reasons;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_reasons);
}

@override final  int? nextPage;
@override@JsonKey() final  bool loading;
@override final  AppFailure? failure;
/// Goes up each time the filter changes, so the feed starts again from
/// its first live. A plain reload keeps it.
@override@JsonKey() final  int filterGeneration;
/// When the first page was loaded, to check it again after a while.
@override final  DateTime? loadedAt;

/// Create a copy of LiveFeedState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LiveFeedStateCopyWith<_LiveFeedState> get copyWith => __$LiveFeedStateCopyWithImpl<_LiveFeedState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LiveFeedState&&(identical(other.filter, filter) || other.filter == filter)&&const DeepCollectionEquality().equals(other.lives, _lives)&&const DeepCollectionEquality().equals(other.reasons, _reasons)&&(identical(other.nextPage, nextPage) || other.nextPage == nextPage)&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.failure, failure) || other.failure == failure)&&(identical(other.filterGeneration, filterGeneration) || other.filterGeneration == filterGeneration)&&(identical(other.loadedAt, loadedAt) || other.loadedAt == loadedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,filter,const DeepCollectionEquality().hash(_lives),const DeepCollectionEquality().hash(_reasons),nextPage,loading,failure,filterGeneration,loadedAt);
}

@override
String toString() {
    return 'LiveFeedState(filter: $filter, lives: $lives, reasons: $reasons, nextPage: $nextPage, loading: $loading, failure: $failure, filterGeneration: $filterGeneration, loadedAt: $loadedAt)';
}


}

/// @nodoc
abstract mixin class _$LiveFeedStateCopyWith<$Res> implements $LiveFeedStateCopyWith<$Res> {
  factory _$LiveFeedStateCopyWith(_LiveFeedState value, $Res Function(_LiveFeedState) _then) = __$LiveFeedStateCopyWithImpl;
@override @useResult
$Res call({
 LiveFilter filter, List<LiveSession> lives, Map<String, RecommendReason> reasons, int? nextPage, bool loading, AppFailure? failure, int filterGeneration, DateTime? loadedAt
});


@override $LiveFilterCopyWith<$Res> get filter;

}
/// @nodoc
class __$LiveFeedStateCopyWithImpl<$Res>
    implements _$LiveFeedStateCopyWith<$Res> {
  __$LiveFeedStateCopyWithImpl(this._self, this._then);

  final _LiveFeedState _self;
  final $Res Function(_LiveFeedState) _then;

/// Create a copy of LiveFeedState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? filter = null,Object? lives = null,Object? reasons = null,Object? nextPage = freezed,Object? loading = null,Object? failure = freezed,Object? filterGeneration = null,Object? loadedAt = freezed,}) {
  return _then(_LiveFeedState(
filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as LiveFilter,lives: null == lives ? _self._lives : lives // ignore: cast_nullable_to_non_nullable
as List<LiveSession>,reasons: null == reasons ? _self._reasons : reasons // ignore: cast_nullable_to_non_nullable
as Map<String, RecommendReason>,nextPage: freezed == nextPage ? _self.nextPage : nextPage // ignore: cast_nullable_to_non_nullable
as int?,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,filterGeneration: null == filterGeneration ? _self.filterGeneration : filterGeneration // ignore: cast_nullable_to_non_nullable
as int,loadedAt: freezed == loadedAt ? _self.loadedAt : loadedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of LiveFeedState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LiveFilterCopyWith<$Res> get filter {
  
  return $LiveFilterCopyWith<$Res>(_self.filter, (value) {
    return _then(_self.copyWith(filter: value));
  });
}
}

// dart format on
