// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'audience.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LiveViewer {

 String get userId; String get name; DateTime get joinedAt; DateTime get lastSeenAt;/// Has already received an order (see [isVerifiedBuyer]).
 bool get verified;/// Set while the seller has muted them in this live.
 DateTime? get mutedUntil;
/// Create a copy of LiveViewer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LiveViewerCopyWith<LiveViewer> get copyWith => _$LiveViewerCopyWithImpl<LiveViewer>(this as LiveViewer, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LiveViewer;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LiveViewer&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.joinedAt, _this.joinedAt) || other.joinedAt == _this.joinedAt)&&(identical(other.lastSeenAt, _this.lastSeenAt) || other.lastSeenAt == _this.lastSeenAt)&&(identical(other.verified, _this.verified) || other.verified == _this.verified)&&(identical(other.mutedUntil, _this.mutedUntil) || other.mutedUntil == _this.mutedUntil));
}


@override
int get hashCode {
  final _this = this as LiveViewer;
  return Object.hash(runtimeType,_this.userId,_this.name,_this.joinedAt,_this.lastSeenAt,_this.verified,_this.mutedUntil);
}

@override
String toString() {
  final _this = this as LiveViewer;
  return 'LiveViewer(userId: ${_this.userId}, name: ${_this.name}, joinedAt: ${_this.joinedAt}, lastSeenAt: ${_this.lastSeenAt}, verified: ${_this.verified}, mutedUntil: ${_this.mutedUntil})';
}


}

/// @nodoc
abstract mixin class $LiveViewerCopyWith<$Res>  {
  factory $LiveViewerCopyWith(LiveViewer value, $Res Function(LiveViewer) _then) = _$LiveViewerCopyWithImpl;
@useResult
$Res call({
 String userId, String name, DateTime joinedAt, DateTime lastSeenAt, bool verified, DateTime? mutedUntil
});




}
/// @nodoc
class _$LiveViewerCopyWithImpl<$Res>
    implements $LiveViewerCopyWith<$Res> {
  _$LiveViewerCopyWithImpl(this._self, this._then);

  final LiveViewer _self;
  final $Res Function(LiveViewer) _then;

/// Create a copy of LiveViewer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? name = null,Object? joinedAt = null,Object? lastSeenAt = null,Object? verified = null,Object? mutedUntil = freezed,}) {
  return _then(LiveViewer(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,joinedAt: null == joinedAt ? _self.joinedAt : joinedAt // ignore: cast_nullable_to_non_nullable
as DateTime,lastSeenAt: null == lastSeenAt ? _self.lastSeenAt : lastSeenAt // ignore: cast_nullable_to_non_nullable
as DateTime,verified: null == verified ? _self.verified : verified // ignore: cast_nullable_to_non_nullable
as bool,mutedUntil: freezed == mutedUntil ? _self.mutedUntil : mutedUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [LiveViewer].
extension LiveViewerPatterns on LiveViewer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LiveViewer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LiveViewer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LiveViewer value)  $default,){
final _that = this;
switch (_that) {
case _LiveViewer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LiveViewer value)?  $default,){
final _that = this;
switch (_that) {
case _LiveViewer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  String name,  DateTime joinedAt,  DateTime lastSeenAt,  bool verified,  DateTime? mutedUntil)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LiveViewer() when $default != null:
return $default(_that.userId,_that.name,_that.joinedAt,_that.lastSeenAt,_that.verified,_that.mutedUntil);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  String name,  DateTime joinedAt,  DateTime lastSeenAt,  bool verified,  DateTime? mutedUntil)  $default,) {final _that = this;
switch (_that) {
case _LiveViewer():
return $default(_that.userId,_that.name,_that.joinedAt,_that.lastSeenAt,_that.verified,_that.mutedUntil);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  String name,  DateTime joinedAt,  DateTime lastSeenAt,  bool verified,  DateTime? mutedUntil)?  $default,) {final _that = this;
switch (_that) {
case _LiveViewer() when $default != null:
return $default(_that.userId,_that.name,_that.joinedAt,_that.lastSeenAt,_that.verified,_that.mutedUntil);case _:
  return null;

}
}

}

/// @nodoc


class _LiveViewer implements LiveViewer {
  const _LiveViewer({required this.userId, required this.name, required this.joinedAt, required this.lastSeenAt, this.verified = false, this.mutedUntil});
  

@override final  String userId;
@override final  String name;
@override final  DateTime joinedAt;
@override final  DateTime lastSeenAt;
/// Has already received an order (see [isVerifiedBuyer]).
@override@JsonKey() final  bool verified;
/// Set while the seller has muted them in this live.
@override final  DateTime? mutedUntil;

/// Create a copy of LiveViewer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LiveViewerCopyWith<_LiveViewer> get copyWith => __$LiveViewerCopyWithImpl<_LiveViewer>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LiveViewer&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.name, name) || other.name == name)&&(identical(other.joinedAt, joinedAt) || other.joinedAt == joinedAt)&&(identical(other.lastSeenAt, lastSeenAt) || other.lastSeenAt == lastSeenAt)&&(identical(other.verified, verified) || other.verified == verified)&&(identical(other.mutedUntil, mutedUntil) || other.mutedUntil == mutedUntil));
}


@override
int get hashCode {
    return Object.hash(runtimeType,userId,name,joinedAt,lastSeenAt,verified,mutedUntil);
}

@override
String toString() {
    return 'LiveViewer(userId: $userId, name: $name, joinedAt: $joinedAt, lastSeenAt: $lastSeenAt, verified: $verified, mutedUntil: $mutedUntil)';
}


}

/// @nodoc
abstract mixin class _$LiveViewerCopyWith<$Res> implements $LiveViewerCopyWith<$Res> {
  factory _$LiveViewerCopyWith(_LiveViewer value, $Res Function(_LiveViewer) _then) = __$LiveViewerCopyWithImpl;
@override @useResult
$Res call({
 String userId, String name, DateTime joinedAt, DateTime lastSeenAt, bool verified, DateTime? mutedUntil
});




}
/// @nodoc
class __$LiveViewerCopyWithImpl<$Res>
    implements _$LiveViewerCopyWith<$Res> {
  __$LiveViewerCopyWithImpl(this._self, this._then);

  final _LiveViewer _self;
  final $Res Function(_LiveViewer) _then;

/// Create a copy of LiveViewer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? name = null,Object? joinedAt = null,Object? lastSeenAt = null,Object? verified = null,Object? mutedUntil = freezed,}) {
  return _then(_LiveViewer(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,joinedAt: null == joinedAt ? _self.joinedAt : joinedAt // ignore: cast_nullable_to_non_nullable
as DateTime,lastSeenAt: null == lastSeenAt ? _self.lastSeenAt : lastSeenAt // ignore: cast_nullable_to_non_nullable
as DateTime,verified: null == verified ? _self.verified : verified // ignore: cast_nullable_to_non_nullable
as bool,mutedUntil: freezed == mutedUntil ? _self.mutedUntil : mutedUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
mixin _$LivePoll {

 String get id; String get liveId; String get question; List<String> get options; List<int> get counts; DateTime get createdAt; DateTime? get closedAt;/// The answer this viewer picked, if any.
 int? get myVote;
/// Create a copy of LivePoll
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LivePollCopyWith<LivePoll> get copyWith => _$LivePollCopyWithImpl<LivePoll>(this as LivePoll, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LivePoll;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LivePoll&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.liveId, _this.liveId) || other.liveId == _this.liveId)&&(identical(other.question, _this.question) || other.question == _this.question)&&const DeepCollectionEquality().equals(other.options, _this.options)&&const DeepCollectionEquality().equals(other.counts, _this.counts)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.closedAt, _this.closedAt) || other.closedAt == _this.closedAt)&&(identical(other.myVote, _this.myVote) || other.myVote == _this.myVote));
}


@override
int get hashCode {
  final _this = this as LivePoll;
  return Object.hash(runtimeType,_this.id,_this.liveId,_this.question,const DeepCollectionEquality().hash(_this.options),const DeepCollectionEquality().hash(_this.counts),_this.createdAt,_this.closedAt,_this.myVote);
}

@override
String toString() {
  final _this = this as LivePoll;
  return 'LivePoll(id: ${_this.id}, liveId: ${_this.liveId}, question: ${_this.question}, options: ${_this.options}, counts: ${_this.counts}, createdAt: ${_this.createdAt}, closedAt: ${_this.closedAt}, myVote: ${_this.myVote})';
}


}

/// @nodoc
abstract mixin class $LivePollCopyWith<$Res>  {
  factory $LivePollCopyWith(LivePoll value, $Res Function(LivePoll) _then) = _$LivePollCopyWithImpl;
@useResult
$Res call({
 String id, String liveId, String question, List<String> options, List<int> counts, DateTime createdAt, DateTime? closedAt, int? myVote
});




}
/// @nodoc
class _$LivePollCopyWithImpl<$Res>
    implements $LivePollCopyWith<$Res> {
  _$LivePollCopyWithImpl(this._self, this._then);

  final LivePoll _self;
  final $Res Function(LivePoll) _then;

/// Create a copy of LivePoll
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? liveId = null,Object? question = null,Object? options = null,Object? counts = null,Object? createdAt = null,Object? closedAt = freezed,Object? myVote = freezed,}) {
  return _then(LivePoll(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,liveId: null == liveId ? _self.liveId : liveId // ignore: cast_nullable_to_non_nullable
as String,question: null == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as String,options: null == options ? _self.options : options // ignore: cast_nullable_to_non_nullable
as List<String>,counts: null == counts ? _self.counts : counts // ignore: cast_nullable_to_non_nullable
as List<int>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,closedAt: freezed == closedAt ? _self.closedAt : closedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,myVote: freezed == myVote ? _self.myVote : myVote // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

}


/// Adds pattern-matching-related methods to [LivePoll].
extension LivePollPatterns on LivePoll {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LivePoll value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LivePoll() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LivePoll value)  $default,){
final _that = this;
switch (_that) {
case _LivePoll():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LivePoll value)?  $default,){
final _that = this;
switch (_that) {
case _LivePoll() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String liveId,  String question,  List<String> options,  List<int> counts,  DateTime createdAt,  DateTime? closedAt,  int? myVote)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LivePoll() when $default != null:
return $default(_that.id,_that.liveId,_that.question,_that.options,_that.counts,_that.createdAt,_that.closedAt,_that.myVote);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String liveId,  String question,  List<String> options,  List<int> counts,  DateTime createdAt,  DateTime? closedAt,  int? myVote)  $default,) {final _that = this;
switch (_that) {
case _LivePoll():
return $default(_that.id,_that.liveId,_that.question,_that.options,_that.counts,_that.createdAt,_that.closedAt,_that.myVote);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String liveId,  String question,  List<String> options,  List<int> counts,  DateTime createdAt,  DateTime? closedAt,  int? myVote)?  $default,) {final _that = this;
switch (_that) {
case _LivePoll() when $default != null:
return $default(_that.id,_that.liveId,_that.question,_that.options,_that.counts,_that.createdAt,_that.closedAt,_that.myVote);case _:
  return null;

}
}

}

/// @nodoc


class _LivePoll implements LivePoll {
  const _LivePoll({required this.id, required this.liveId, required this.question, required  List<String> options, required  List<int> counts, required this.createdAt, this.closedAt, this.myVote}): _options = options,_counts = counts;
  

@override final  String id;
@override final  String liveId;
@override final  String question;
 final  List<String> _options;
@override List<String> get options {
  if (_options is EqualUnmodifiableListView) return _options;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_options);
}

 final  List<int> _counts;
@override List<int> get counts {
  if (_counts is EqualUnmodifiableListView) return _counts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_counts);
}

@override final  DateTime createdAt;
@override final  DateTime? closedAt;
/// The answer this viewer picked, if any.
@override final  int? myVote;

/// Create a copy of LivePoll
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LivePollCopyWith<_LivePoll> get copyWith => __$LivePollCopyWithImpl<_LivePoll>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LivePoll&&(identical(other.id, id) || other.id == id)&&(identical(other.liveId, liveId) || other.liveId == liveId)&&(identical(other.question, question) || other.question == question)&&const DeepCollectionEquality().equals(other.options, _options)&&const DeepCollectionEquality().equals(other.counts, _counts)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.closedAt, closedAt) || other.closedAt == closedAt)&&(identical(other.myVote, myVote) || other.myVote == myVote));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,liveId,question,const DeepCollectionEquality().hash(_options),const DeepCollectionEquality().hash(_counts),createdAt,closedAt,myVote);
}

@override
String toString() {
    return 'LivePoll(id: $id, liveId: $liveId, question: $question, options: $options, counts: $counts, createdAt: $createdAt, closedAt: $closedAt, myVote: $myVote)';
}


}

/// @nodoc
abstract mixin class _$LivePollCopyWith<$Res> implements $LivePollCopyWith<$Res> {
  factory _$LivePollCopyWith(_LivePoll value, $Res Function(_LivePoll) _then) = __$LivePollCopyWithImpl;
@override @useResult
$Res call({
 String id, String liveId, String question, List<String> options, List<int> counts, DateTime createdAt, DateTime? closedAt, int? myVote
});




}
/// @nodoc
class __$LivePollCopyWithImpl<$Res>
    implements _$LivePollCopyWith<$Res> {
  __$LivePollCopyWithImpl(this._self, this._then);

  final _LivePoll _self;
  final $Res Function(_LivePoll) _then;

/// Create a copy of LivePoll
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? liveId = null,Object? question = null,Object? options = null,Object? counts = null,Object? createdAt = null,Object? closedAt = freezed,Object? myVote = freezed,}) {
  return _then(_LivePoll(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,liveId: null == liveId ? _self.liveId : liveId // ignore: cast_nullable_to_non_nullable
as String,question: null == question ? _self.question : question // ignore: cast_nullable_to_non_nullable
as String,options: null == options ? _self._options : options // ignore: cast_nullable_to_non_nullable
as List<String>,counts: null == counts ? _self._counts : counts // ignore: cast_nullable_to_non_nullable
as List<int>,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,closedAt: freezed == closedAt ? _self.closedAt : closedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,myVote: freezed == myVote ? _self.myVote : myVote // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

// dart format on
