// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'review.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Review {

 String get id; String get orderId; String get sellerId; String get buyerId; int get stars; DateTime get createdAt; Map<ReviewAspect, int> get aspects; String? get body; List<String> get photoUrls; String? get sellerReply; DateTime? get repliedAt;/// Hidden by the owner after a report; only its buyer still sees it.
 bool get hidden;
/// Create a copy of Review
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewCopyWith<Review> get copyWith => _$ReviewCopyWithImpl<Review>(this as Review, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Review;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Review&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.orderId, _this.orderId) || other.orderId == _this.orderId)&&(identical(other.sellerId, _this.sellerId) || other.sellerId == _this.sellerId)&&(identical(other.buyerId, _this.buyerId) || other.buyerId == _this.buyerId)&&(identical(other.stars, _this.stars) || other.stars == _this.stars)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&const DeepCollectionEquality().equals(other.aspects, _this.aspects)&&(identical(other.body, _this.body) || other.body == _this.body)&&const DeepCollectionEquality().equals(other.photoUrls, _this.photoUrls)&&(identical(other.sellerReply, _this.sellerReply) || other.sellerReply == _this.sellerReply)&&(identical(other.repliedAt, _this.repliedAt) || other.repliedAt == _this.repliedAt)&&(identical(other.hidden, _this.hidden) || other.hidden == _this.hidden));
}


@override
int get hashCode {
  final _this = this as Review;
  return Object.hash(runtimeType,_this.id,_this.orderId,_this.sellerId,_this.buyerId,_this.stars,_this.createdAt,const DeepCollectionEquality().hash(_this.aspects),_this.body,const DeepCollectionEquality().hash(_this.photoUrls),_this.sellerReply,_this.repliedAt,_this.hidden);
}

@override
String toString() {
  final _this = this as Review;
  return 'Review(id: ${_this.id}, orderId: ${_this.orderId}, sellerId: ${_this.sellerId}, buyerId: ${_this.buyerId}, stars: ${_this.stars}, createdAt: ${_this.createdAt}, aspects: ${_this.aspects}, body: ${_this.body}, photoUrls: ${_this.photoUrls}, sellerReply: ${_this.sellerReply}, repliedAt: ${_this.repliedAt}, hidden: ${_this.hidden})';
}


}

/// @nodoc
abstract mixin class $ReviewCopyWith<$Res>  {
  factory $ReviewCopyWith(Review value, $Res Function(Review) _then) = _$ReviewCopyWithImpl;
@useResult
$Res call({
 String id, String orderId, String sellerId, String buyerId, int stars, DateTime createdAt, Map<ReviewAspect, int> aspects, String? body, List<String> photoUrls, String? sellerReply, DateTime? repliedAt, bool hidden
});




}
/// @nodoc
class _$ReviewCopyWithImpl<$Res>
    implements $ReviewCopyWith<$Res> {
  _$ReviewCopyWithImpl(this._self, this._then);

  final Review _self;
  final $Res Function(Review) _then;

/// Create a copy of Review
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? orderId = null,Object? sellerId = null,Object? buyerId = null,Object? stars = null,Object? createdAt = null,Object? aspects = null,Object? body = freezed,Object? photoUrls = null,Object? sellerReply = freezed,Object? repliedAt = freezed,Object? hidden = null,}) {
  return _then(Review(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String,sellerId: null == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String,buyerId: null == buyerId ? _self.buyerId : buyerId // ignore: cast_nullable_to_non_nullable
as String,stars: null == stars ? _self.stars : stars // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,aspects: null == aspects ? _self.aspects : aspects // ignore: cast_nullable_to_non_nullable
as Map<ReviewAspect, int>,body: freezed == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String?,photoUrls: null == photoUrls ? _self.photoUrls : photoUrls // ignore: cast_nullable_to_non_nullable
as List<String>,sellerReply: freezed == sellerReply ? _self.sellerReply : sellerReply // ignore: cast_nullable_to_non_nullable
as String?,repliedAt: freezed == repliedAt ? _self.repliedAt : repliedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,hidden: null == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Review].
extension ReviewPatterns on Review {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Review value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Review() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Review value)  $default,){
final _that = this;
switch (_that) {
case _Review():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Review value)?  $default,){
final _that = this;
switch (_that) {
case _Review() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String orderId,  String sellerId,  String buyerId,  int stars,  DateTime createdAt,  Map<ReviewAspect, int> aspects,  String? body,  List<String> photoUrls,  String? sellerReply,  DateTime? repliedAt,  bool hidden)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Review() when $default != null:
return $default(_that.id,_that.orderId,_that.sellerId,_that.buyerId,_that.stars,_that.createdAt,_that.aspects,_that.body,_that.photoUrls,_that.sellerReply,_that.repliedAt,_that.hidden);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String orderId,  String sellerId,  String buyerId,  int stars,  DateTime createdAt,  Map<ReviewAspect, int> aspects,  String? body,  List<String> photoUrls,  String? sellerReply,  DateTime? repliedAt,  bool hidden)  $default,) {final _that = this;
switch (_that) {
case _Review():
return $default(_that.id,_that.orderId,_that.sellerId,_that.buyerId,_that.stars,_that.createdAt,_that.aspects,_that.body,_that.photoUrls,_that.sellerReply,_that.repliedAt,_that.hidden);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String orderId,  String sellerId,  String buyerId,  int stars,  DateTime createdAt,  Map<ReviewAspect, int> aspects,  String? body,  List<String> photoUrls,  String? sellerReply,  DateTime? repliedAt,  bool hidden)?  $default,) {final _that = this;
switch (_that) {
case _Review() when $default != null:
return $default(_that.id,_that.orderId,_that.sellerId,_that.buyerId,_that.stars,_that.createdAt,_that.aspects,_that.body,_that.photoUrls,_that.sellerReply,_that.repliedAt,_that.hidden);case _:
  return null;

}
}

}

/// @nodoc


class _Review implements Review {
  const _Review({required this.id, required this.orderId, required this.sellerId, required this.buyerId, required this.stars, required this.createdAt,  Map<ReviewAspect, int> aspects = const <ReviewAspect, int>{}, this.body,  List<String> photoUrls = const <String>[], this.sellerReply, this.repliedAt, this.hidden = false}): _aspects = aspects,_photoUrls = photoUrls;
  

@override final  String id;
@override final  String orderId;
@override final  String sellerId;
@override final  String buyerId;
@override final  int stars;
@override final  DateTime createdAt;
 final  Map<ReviewAspect, int> _aspects;
@override@JsonKey() Map<ReviewAspect, int> get aspects {
  if (_aspects is EqualUnmodifiableMapView) return _aspects;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_aspects);
}

@override final  String? body;
 final  List<String> _photoUrls;
@override@JsonKey() List<String> get photoUrls {
  if (_photoUrls is EqualUnmodifiableListView) return _photoUrls;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photoUrls);
}

@override final  String? sellerReply;
@override final  DateTime? repliedAt;
/// Hidden by the owner after a report; only its buyer still sees it.
@override@JsonKey() final  bool hidden;

/// Create a copy of Review
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewCopyWith<_Review> get copyWith => __$ReviewCopyWithImpl<_Review>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Review&&(identical(other.id, id) || other.id == id)&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.sellerId, sellerId) || other.sellerId == sellerId)&&(identical(other.buyerId, buyerId) || other.buyerId == buyerId)&&(identical(other.stars, stars) || other.stars == stars)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&const DeepCollectionEquality().equals(other.aspects, _aspects)&&(identical(other.body, body) || other.body == body)&&const DeepCollectionEquality().equals(other.photoUrls, _photoUrls)&&(identical(other.sellerReply, sellerReply) || other.sellerReply == sellerReply)&&(identical(other.repliedAt, repliedAt) || other.repliedAt == repliedAt)&&(identical(other.hidden, hidden) || other.hidden == hidden));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,orderId,sellerId,buyerId,stars,createdAt,const DeepCollectionEquality().hash(_aspects),body,const DeepCollectionEquality().hash(_photoUrls),sellerReply,repliedAt,hidden);
}

@override
String toString() {
    return 'Review(id: $id, orderId: $orderId, sellerId: $sellerId, buyerId: $buyerId, stars: $stars, createdAt: $createdAt, aspects: $aspects, body: $body, photoUrls: $photoUrls, sellerReply: $sellerReply, repliedAt: $repliedAt, hidden: $hidden)';
}


}

/// @nodoc
abstract mixin class _$ReviewCopyWith<$Res> implements $ReviewCopyWith<$Res> {
  factory _$ReviewCopyWith(_Review value, $Res Function(_Review) _then) = __$ReviewCopyWithImpl;
@override @useResult
$Res call({
 String id, String orderId, String sellerId, String buyerId, int stars, DateTime createdAt, Map<ReviewAspect, int> aspects, String? body, List<String> photoUrls, String? sellerReply, DateTime? repliedAt, bool hidden
});




}
/// @nodoc
class __$ReviewCopyWithImpl<$Res>
    implements _$ReviewCopyWith<$Res> {
  __$ReviewCopyWithImpl(this._self, this._then);

  final _Review _self;
  final $Res Function(_Review) _then;

/// Create a copy of Review
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? orderId = null,Object? sellerId = null,Object? buyerId = null,Object? stars = null,Object? createdAt = null,Object? aspects = null,Object? body = freezed,Object? photoUrls = null,Object? sellerReply = freezed,Object? repliedAt = freezed,Object? hidden = null,}) {
  return _then(_Review(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String,sellerId: null == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String,buyerId: null == buyerId ? _self.buyerId : buyerId // ignore: cast_nullable_to_non_nullable
as String,stars: null == stars ? _self.stars : stars // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,aspects: null == aspects ? _self._aspects : aspects // ignore: cast_nullable_to_non_nullable
as Map<ReviewAspect, int>,body: freezed == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String?,photoUrls: null == photoUrls ? _self._photoUrls : photoUrls // ignore: cast_nullable_to_non_nullable
as List<String>,sellerReply: freezed == sellerReply ? _self.sellerReply : sellerReply // ignore: cast_nullable_to_non_nullable
as String?,repliedAt: freezed == repliedAt ? _self.repliedAt : repliedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,hidden: null == hidden ? _self.hidden : hidden // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$ReviewDraft {

 int get stars; Map<ReviewAspect, int> get aspects; String get body; List<String> get photoUrls;
/// Create a copy of ReviewDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReviewDraftCopyWith<ReviewDraft> get copyWith => _$ReviewDraftCopyWithImpl<ReviewDraft>(this as ReviewDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ReviewDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ReviewDraft&&(identical(other.stars, _this.stars) || other.stars == _this.stars)&&const DeepCollectionEquality().equals(other.aspects, _this.aspects)&&(identical(other.body, _this.body) || other.body == _this.body)&&const DeepCollectionEquality().equals(other.photoUrls, _this.photoUrls));
}


@override
int get hashCode {
  final _this = this as ReviewDraft;
  return Object.hash(runtimeType,_this.stars,const DeepCollectionEquality().hash(_this.aspects),_this.body,const DeepCollectionEquality().hash(_this.photoUrls));
}

@override
String toString() {
  final _this = this as ReviewDraft;
  return 'ReviewDraft(stars: ${_this.stars}, aspects: ${_this.aspects}, body: ${_this.body}, photoUrls: ${_this.photoUrls})';
}


}

/// @nodoc
abstract mixin class $ReviewDraftCopyWith<$Res>  {
  factory $ReviewDraftCopyWith(ReviewDraft value, $Res Function(ReviewDraft) _then) = _$ReviewDraftCopyWithImpl;
@useResult
$Res call({
 int stars, Map<ReviewAspect, int> aspects, String body, List<String> photoUrls
});




}
/// @nodoc
class _$ReviewDraftCopyWithImpl<$Res>
    implements $ReviewDraftCopyWith<$Res> {
  _$ReviewDraftCopyWithImpl(this._self, this._then);

  final ReviewDraft _self;
  final $Res Function(ReviewDraft) _then;

/// Create a copy of ReviewDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? stars = null,Object? aspects = null,Object? body = null,Object? photoUrls = null,}) {
  return _then(ReviewDraft(
stars: null == stars ? _self.stars : stars // ignore: cast_nullable_to_non_nullable
as int,aspects: null == aspects ? _self.aspects : aspects // ignore: cast_nullable_to_non_nullable
as Map<ReviewAspect, int>,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,photoUrls: null == photoUrls ? _self.photoUrls : photoUrls // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}

}


/// Adds pattern-matching-related methods to [ReviewDraft].
extension ReviewDraftPatterns on ReviewDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ReviewDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ReviewDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ReviewDraft value)  $default,){
final _that = this;
switch (_that) {
case _ReviewDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ReviewDraft value)?  $default,){
final _that = this;
switch (_that) {
case _ReviewDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int stars,  Map<ReviewAspect, int> aspects,  String body,  List<String> photoUrls)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ReviewDraft() when $default != null:
return $default(_that.stars,_that.aspects,_that.body,_that.photoUrls);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int stars,  Map<ReviewAspect, int> aspects,  String body,  List<String> photoUrls)  $default,) {final _that = this;
switch (_that) {
case _ReviewDraft():
return $default(_that.stars,_that.aspects,_that.body,_that.photoUrls);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int stars,  Map<ReviewAspect, int> aspects,  String body,  List<String> photoUrls)?  $default,) {final _that = this;
switch (_that) {
case _ReviewDraft() when $default != null:
return $default(_that.stars,_that.aspects,_that.body,_that.photoUrls);case _:
  return null;

}
}

}

/// @nodoc


class _ReviewDraft implements ReviewDraft {
  const _ReviewDraft({this.stars = 0,  Map<ReviewAspect, int> aspects = const <ReviewAspect, int>{}, this.body = '',  List<String> photoUrls = const <String>[]}): _aspects = aspects,_photoUrls = photoUrls;
  

@override@JsonKey() final  int stars;
 final  Map<ReviewAspect, int> _aspects;
@override@JsonKey() Map<ReviewAspect, int> get aspects {
  if (_aspects is EqualUnmodifiableMapView) return _aspects;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_aspects);
}

@override@JsonKey() final  String body;
 final  List<String> _photoUrls;
@override@JsonKey() List<String> get photoUrls {
  if (_photoUrls is EqualUnmodifiableListView) return _photoUrls;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photoUrls);
}


/// Create a copy of ReviewDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ReviewDraftCopyWith<_ReviewDraft> get copyWith => __$ReviewDraftCopyWithImpl<_ReviewDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ReviewDraft&&(identical(other.stars, stars) || other.stars == stars)&&const DeepCollectionEquality().equals(other.aspects, _aspects)&&(identical(other.body, body) || other.body == body)&&const DeepCollectionEquality().equals(other.photoUrls, _photoUrls));
}


@override
int get hashCode {
    return Object.hash(runtimeType,stars,const DeepCollectionEquality().hash(_aspects),body,const DeepCollectionEquality().hash(_photoUrls));
}

@override
String toString() {
    return 'ReviewDraft(stars: $stars, aspects: $aspects, body: $body, photoUrls: $photoUrls)';
}


}

/// @nodoc
abstract mixin class _$ReviewDraftCopyWith<$Res> implements $ReviewDraftCopyWith<$Res> {
  factory _$ReviewDraftCopyWith(_ReviewDraft value, $Res Function(_ReviewDraft) _then) = __$ReviewDraftCopyWithImpl;
@override @useResult
$Res call({
 int stars, Map<ReviewAspect, int> aspects, String body, List<String> photoUrls
});




}
/// @nodoc
class __$ReviewDraftCopyWithImpl<$Res>
    implements _$ReviewDraftCopyWith<$Res> {
  __$ReviewDraftCopyWithImpl(this._self, this._then);

  final _ReviewDraft _self;
  final $Res Function(_ReviewDraft) _then;

/// Create a copy of ReviewDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? stars = null,Object? aspects = null,Object? body = null,Object? photoUrls = null,}) {
  return _then(_ReviewDraft(
stars: null == stars ? _self.stars : stars // ignore: cast_nullable_to_non_nullable
as int,aspects: null == aspects ? _self._aspects : aspects // ignore: cast_nullable_to_non_nullable
as Map<ReviewAspect, int>,body: null == body ? _self.body : body // ignore: cast_nullable_to_non_nullable
as String,photoUrls: null == photoUrls ? _self._photoUrls : photoUrls // ignore: cast_nullable_to_non_nullable
as List<String>,
  ));
}


}

// dart format on
