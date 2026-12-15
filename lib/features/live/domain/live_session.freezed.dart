// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'live_session.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LiveSession {

 String get id; String get sellerId; String get title; String get category; LiveStatus get status; int get viewerCount;/// The highest [viewerCount] reached, kept by the server (P2-09).
 int get peakViewerCount; String? get thumbnailUrl; DateTime? get scheduledAt;/// When the live went on air; drives the elapsed time (scope 2.6).
 DateTime? get startedAt;/// When the seller ended it; starts the buyers' confirmation window.
 DateTime? get endedAt; String? get description; List<String> get tags;/// Products to present, in presentation order (scope 2.4).
 List<String> get productIds;/// Only buyers who already received an order may buy or bid (P3-10).
 bool get verifiedBuyersOnly;/// When it ends, the next live is planned a week later (P4-07).
 bool get repeatWeekly;/// The weekly live this one follows, if any.
 String? get repeatOf;
/// Create a copy of LiveSession
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LiveSessionCopyWith<LiveSession> get copyWith => _$LiveSessionCopyWithImpl<LiveSession>(this as LiveSession, _$identity);

  /// Serializes this LiveSession to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LiveSession;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LiveSession&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.sellerId, _this.sellerId) || other.sellerId == _this.sellerId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.viewerCount, _this.viewerCount) || other.viewerCount == _this.viewerCount)&&(identical(other.peakViewerCount, _this.peakViewerCount) || other.peakViewerCount == _this.peakViewerCount)&&(identical(other.thumbnailUrl, _this.thumbnailUrl) || other.thumbnailUrl == _this.thumbnailUrl)&&(identical(other.scheduledAt, _this.scheduledAt) || other.scheduledAt == _this.scheduledAt)&&(identical(other.startedAt, _this.startedAt) || other.startedAt == _this.startedAt)&&(identical(other.endedAt, _this.endedAt) || other.endedAt == _this.endedAt)&&(identical(other.description, _this.description) || other.description == _this.description)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&const DeepCollectionEquality().equals(other.productIds, _this.productIds)&&(identical(other.verifiedBuyersOnly, _this.verifiedBuyersOnly) || other.verifiedBuyersOnly == _this.verifiedBuyersOnly)&&(identical(other.repeatWeekly, _this.repeatWeekly) || other.repeatWeekly == _this.repeatWeekly)&&(identical(other.repeatOf, _this.repeatOf) || other.repeatOf == _this.repeatOf));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LiveSession;
  return Object.hash(runtimeType,_this.id,_this.sellerId,_this.title,_this.category,_this.status,_this.viewerCount,_this.peakViewerCount,_this.thumbnailUrl,_this.scheduledAt,_this.startedAt,_this.endedAt,_this.description,const DeepCollectionEquality().hash(_this.tags),const DeepCollectionEquality().hash(_this.productIds),_this.verifiedBuyersOnly,_this.repeatWeekly,_this.repeatOf);
}

@override
String toString() {
  final _this = this as LiveSession;
  return 'LiveSession(id: ${_this.id}, sellerId: ${_this.sellerId}, title: ${_this.title}, category: ${_this.category}, status: ${_this.status}, viewerCount: ${_this.viewerCount}, peakViewerCount: ${_this.peakViewerCount}, thumbnailUrl: ${_this.thumbnailUrl}, scheduledAt: ${_this.scheduledAt}, startedAt: ${_this.startedAt}, endedAt: ${_this.endedAt}, description: ${_this.description}, tags: ${_this.tags}, productIds: ${_this.productIds}, verifiedBuyersOnly: ${_this.verifiedBuyersOnly}, repeatWeekly: ${_this.repeatWeekly}, repeatOf: ${_this.repeatOf})';
}


}

/// @nodoc
abstract mixin class $LiveSessionCopyWith<$Res>  {
  factory $LiveSessionCopyWith(LiveSession value, $Res Function(LiveSession) _then) = _$LiveSessionCopyWithImpl;
@useResult
$Res call({
 String id, String sellerId, String title, String category, LiveStatus status, int viewerCount, int peakViewerCount, String? thumbnailUrl, DateTime? scheduledAt, DateTime? startedAt, DateTime? endedAt, String? description, List<String> tags, List<String> productIds, bool verifiedBuyersOnly, bool repeatWeekly, String? repeatOf
});




}
/// @nodoc
class _$LiveSessionCopyWithImpl<$Res>
    implements $LiveSessionCopyWith<$Res> {
  _$LiveSessionCopyWithImpl(this._self, this._then);

  final LiveSession _self;
  final $Res Function(LiveSession) _then;

/// Create a copy of LiveSession
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? sellerId = null,Object? title = null,Object? category = null,Object? status = null,Object? viewerCount = null,Object? peakViewerCount = null,Object? thumbnailUrl = freezed,Object? scheduledAt = freezed,Object? startedAt = freezed,Object? endedAt = freezed,Object? description = freezed,Object? tags = null,Object? productIds = null,Object? verifiedBuyersOnly = null,Object? repeatWeekly = null,Object? repeatOf = freezed,}) {
  return _then(LiveSession(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sellerId: null == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as LiveStatus,viewerCount: null == viewerCount ? _self.viewerCount : viewerCount // ignore: cast_nullable_to_non_nullable
as int,peakViewerCount: null == peakViewerCount ? _self.peakViewerCount : peakViewerCount // ignore: cast_nullable_to_non_nullable
as int,thumbnailUrl: freezed == thumbnailUrl ? _self.thumbnailUrl : thumbnailUrl // ignore: cast_nullable_to_non_nullable
as String?,scheduledAt: freezed == scheduledAt ? _self.scheduledAt : scheduledAt // ignore: cast_nullable_to_non_nullable
as DateTime?,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endedAt: freezed == endedAt ? _self.endedAt : endedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,productIds: null == productIds ? _self.productIds : productIds // ignore: cast_nullable_to_non_nullable
as List<String>,verifiedBuyersOnly: null == verifiedBuyersOnly ? _self.verifiedBuyersOnly : verifiedBuyersOnly // ignore: cast_nullable_to_non_nullable
as bool,repeatWeekly: null == repeatWeekly ? _self.repeatWeekly : repeatWeekly // ignore: cast_nullable_to_non_nullable
as bool,repeatOf: freezed == repeatOf ? _self.repeatOf : repeatOf // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [LiveSession].
extension LiveSessionPatterns on LiveSession {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LiveSession value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LiveSession() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LiveSession value)  $default,){
final _that = this;
switch (_that) {
case _LiveSession():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LiveSession value)?  $default,){
final _that = this;
switch (_that) {
case _LiveSession() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String sellerId,  String title,  String category,  LiveStatus status,  int viewerCount,  int peakViewerCount,  String? thumbnailUrl,  DateTime? scheduledAt,  DateTime? startedAt,  DateTime? endedAt,  String? description,  List<String> tags,  List<String> productIds,  bool verifiedBuyersOnly,  bool repeatWeekly,  String? repeatOf)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LiveSession() when $default != null:
return $default(_that.id,_that.sellerId,_that.title,_that.category,_that.status,_that.viewerCount,_that.peakViewerCount,_that.thumbnailUrl,_that.scheduledAt,_that.startedAt,_that.endedAt,_that.description,_that.tags,_that.productIds,_that.verifiedBuyersOnly,_that.repeatWeekly,_that.repeatOf);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String sellerId,  String title,  String category,  LiveStatus status,  int viewerCount,  int peakViewerCount,  String? thumbnailUrl,  DateTime? scheduledAt,  DateTime? startedAt,  DateTime? endedAt,  String? description,  List<String> tags,  List<String> productIds,  bool verifiedBuyersOnly,  bool repeatWeekly,  String? repeatOf)  $default,) {final _that = this;
switch (_that) {
case _LiveSession():
return $default(_that.id,_that.sellerId,_that.title,_that.category,_that.status,_that.viewerCount,_that.peakViewerCount,_that.thumbnailUrl,_that.scheduledAt,_that.startedAt,_that.endedAt,_that.description,_that.tags,_that.productIds,_that.verifiedBuyersOnly,_that.repeatWeekly,_that.repeatOf);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String sellerId,  String title,  String category,  LiveStatus status,  int viewerCount,  int peakViewerCount,  String? thumbnailUrl,  DateTime? scheduledAt,  DateTime? startedAt,  DateTime? endedAt,  String? description,  List<String> tags,  List<String> productIds,  bool verifiedBuyersOnly,  bool repeatWeekly,  String? repeatOf)?  $default,) {final _that = this;
switch (_that) {
case _LiveSession() when $default != null:
return $default(_that.id,_that.sellerId,_that.title,_that.category,_that.status,_that.viewerCount,_that.peakViewerCount,_that.thumbnailUrl,_that.scheduledAt,_that.startedAt,_that.endedAt,_that.description,_that.tags,_that.productIds,_that.verifiedBuyersOnly,_that.repeatWeekly,_that.repeatOf);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LiveSession implements LiveSession {
  const _LiveSession({required this.id, required this.sellerId, required this.title, required this.category, required this.status, this.viewerCount = 0, this.peakViewerCount = 0, this.thumbnailUrl, this.scheduledAt, this.startedAt, this.endedAt, this.description,  List<String> tags = const <String>[],  List<String> productIds = const <String>[], this.verifiedBuyersOnly = false, this.repeatWeekly = false, this.repeatOf}): _tags = tags,_productIds = productIds;
  factory _LiveSession.fromJson(Map<String, dynamic> json) => _$LiveSessionFromJson(json);

@override final  String id;
@override final  String sellerId;
@override final  String title;
@override final  String category;
@override final  LiveStatus status;
@override@JsonKey() final  int viewerCount;
/// The highest [viewerCount] reached, kept by the server (P2-09).
@override@JsonKey() final  int peakViewerCount;
@override final  String? thumbnailUrl;
@override final  DateTime? scheduledAt;
/// When the live went on air; drives the elapsed time (scope 2.6).
@override final  DateTime? startedAt;
/// When the seller ended it; starts the buyers' confirmation window.
@override final  DateTime? endedAt;
@override final  String? description;
 final  List<String> _tags;
@override@JsonKey() List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

/// Products to present, in presentation order (scope 2.4).
 final  List<String> _productIds;
/// Products to present, in presentation order (scope 2.4).
@override@JsonKey() List<String> get productIds {
  if (_productIds is EqualUnmodifiableListView) return _productIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_productIds);
}

/// Only buyers who already received an order may buy or bid (P3-10).
@override@JsonKey() final  bool verifiedBuyersOnly;
/// When it ends, the next live is planned a week later (P4-07).
@override@JsonKey() final  bool repeatWeekly;
/// The weekly live this one follows, if any.
@override final  String? repeatOf;

/// Create a copy of LiveSession
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LiveSessionCopyWith<_LiveSession> get copyWith => __$LiveSessionCopyWithImpl<_LiveSession>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LiveSessionToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LiveSession&&(identical(other.id, id) || other.id == id)&&(identical(other.sellerId, sellerId) || other.sellerId == sellerId)&&(identical(other.title, title) || other.title == title)&&(identical(other.category, category) || other.category == category)&&(identical(other.status, status) || other.status == status)&&(identical(other.viewerCount, viewerCount) || other.viewerCount == viewerCount)&&(identical(other.peakViewerCount, peakViewerCount) || other.peakViewerCount == peakViewerCount)&&(identical(other.thumbnailUrl, thumbnailUrl) || other.thumbnailUrl == thumbnailUrl)&&(identical(other.scheduledAt, scheduledAt) || other.scheduledAt == scheduledAt)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.endedAt, endedAt) || other.endedAt == endedAt)&&(identical(other.description, description) || other.description == description)&&const DeepCollectionEquality().equals(other.tags, _tags)&&const DeepCollectionEquality().equals(other.productIds, _productIds)&&(identical(other.verifiedBuyersOnly, verifiedBuyersOnly) || other.verifiedBuyersOnly == verifiedBuyersOnly)&&(identical(other.repeatWeekly, repeatWeekly) || other.repeatWeekly == repeatWeekly)&&(identical(other.repeatOf, repeatOf) || other.repeatOf == repeatOf));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,sellerId,title,category,status,viewerCount,peakViewerCount,thumbnailUrl,scheduledAt,startedAt,endedAt,description,const DeepCollectionEquality().hash(_tags),const DeepCollectionEquality().hash(_productIds),verifiedBuyersOnly,repeatWeekly,repeatOf);
}

@override
String toString() {
    return 'LiveSession(id: $id, sellerId: $sellerId, title: $title, category: $category, status: $status, viewerCount: $viewerCount, peakViewerCount: $peakViewerCount, thumbnailUrl: $thumbnailUrl, scheduledAt: $scheduledAt, startedAt: $startedAt, endedAt: $endedAt, description: $description, tags: $tags, productIds: $productIds, verifiedBuyersOnly: $verifiedBuyersOnly, repeatWeekly: $repeatWeekly, repeatOf: $repeatOf)';
}


}

/// @nodoc
abstract mixin class _$LiveSessionCopyWith<$Res> implements $LiveSessionCopyWith<$Res> {
  factory _$LiveSessionCopyWith(_LiveSession value, $Res Function(_LiveSession) _then) = __$LiveSessionCopyWithImpl;
@override @useResult
$Res call({
 String id, String sellerId, String title, String category, LiveStatus status, int viewerCount, int peakViewerCount, String? thumbnailUrl, DateTime? scheduledAt, DateTime? startedAt, DateTime? endedAt, String? description, List<String> tags, List<String> productIds, bool verifiedBuyersOnly, bool repeatWeekly, String? repeatOf
});




}
/// @nodoc
class __$LiveSessionCopyWithImpl<$Res>
    implements _$LiveSessionCopyWith<$Res> {
  __$LiveSessionCopyWithImpl(this._self, this._then);

  final _LiveSession _self;
  final $Res Function(_LiveSession) _then;

/// Create a copy of LiveSession
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? sellerId = null,Object? title = null,Object? category = null,Object? status = null,Object? viewerCount = null,Object? peakViewerCount = null,Object? thumbnailUrl = freezed,Object? scheduledAt = freezed,Object? startedAt = freezed,Object? endedAt = freezed,Object? description = freezed,Object? tags = null,Object? productIds = null,Object? verifiedBuyersOnly = null,Object? repeatWeekly = null,Object? repeatOf = freezed,}) {
  return _then(_LiveSession(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sellerId: null == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as LiveStatus,viewerCount: null == viewerCount ? _self.viewerCount : viewerCount // ignore: cast_nullable_to_non_nullable
as int,peakViewerCount: null == peakViewerCount ? _self.peakViewerCount : peakViewerCount // ignore: cast_nullable_to_non_nullable
as int,thumbnailUrl: freezed == thumbnailUrl ? _self.thumbnailUrl : thumbnailUrl // ignore: cast_nullable_to_non_nullable
as String?,scheduledAt: freezed == scheduledAt ? _self.scheduledAt : scheduledAt // ignore: cast_nullable_to_non_nullable
as DateTime?,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,endedAt: freezed == endedAt ? _self.endedAt : endedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,productIds: null == productIds ? _self._productIds : productIds // ignore: cast_nullable_to_non_nullable
as List<String>,verifiedBuyersOnly: null == verifiedBuyersOnly ? _self.verifiedBuyersOnly : verifiedBuyersOnly // ignore: cast_nullable_to_non_nullable
as bool,repeatWeekly: null == repeatWeekly ? _self.repeatWeekly : repeatWeekly // ignore: cast_nullable_to_non_nullable
as bool,repeatOf: freezed == repeatOf ? _self.repeatOf : repeatOf // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
