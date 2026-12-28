// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'live_filter.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$LiveFilter {

 String get query; String? get category;/// Ticked tags: one of each tag group is enough (`tagFilterGroups`).
 List<String> get tags; int? get minPriceMillimes; int? get maxPriceMillimes; LiveStatus? get status; String? get sellerId;/// The seller's shop is in this governorate (P3-02).
 Governorate? get governorate;/// The seller's average stars are at least this (P3-02).
 double? get minRating;/// The live shows at least one product sold this way: Buy Now or
/// auction (P3-02).
 SellingMethod? get format; LiveSort get sort; int get page;
/// Create a copy of LiveFilter
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LiveFilterCopyWith<LiveFilter> get copyWith => _$LiveFilterCopyWithImpl<LiveFilter>(this as LiveFilter, _$identity);

  /// Serializes this LiveFilter to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as LiveFilter;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LiveFilter&&(identical(other.query, _this.query) || other.query == _this.query)&&(identical(other.category, _this.category) || other.category == _this.category)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&(identical(other.minPriceMillimes, _this.minPriceMillimes) || other.minPriceMillimes == _this.minPriceMillimes)&&(identical(other.maxPriceMillimes, _this.maxPriceMillimes) || other.maxPriceMillimes == _this.maxPriceMillimes)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.sellerId, _this.sellerId) || other.sellerId == _this.sellerId)&&(identical(other.governorate, _this.governorate) || other.governorate == _this.governorate)&&(identical(other.minRating, _this.minRating) || other.minRating == _this.minRating)&&(identical(other.format, _this.format) || other.format == _this.format)&&(identical(other.sort, _this.sort) || other.sort == _this.sort)&&(identical(other.page, _this.page) || other.page == _this.page));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as LiveFilter;
  return Object.hash(runtimeType,_this.query,_this.category,const DeepCollectionEquality().hash(_this.tags),_this.minPriceMillimes,_this.maxPriceMillimes,_this.status,_this.sellerId,_this.governorate,_this.minRating,_this.format,_this.sort,_this.page);
}

@override
String toString() {
  final _this = this as LiveFilter;
  return 'LiveFilter(query: ${_this.query}, category: ${_this.category}, tags: ${_this.tags}, minPriceMillimes: ${_this.minPriceMillimes}, maxPriceMillimes: ${_this.maxPriceMillimes}, status: ${_this.status}, sellerId: ${_this.sellerId}, governorate: ${_this.governorate}, minRating: ${_this.minRating}, format: ${_this.format}, sort: ${_this.sort}, page: ${_this.page})';
}


}

/// @nodoc
abstract mixin class $LiveFilterCopyWith<$Res>  {
  factory $LiveFilterCopyWith(LiveFilter value, $Res Function(LiveFilter) _then) = _$LiveFilterCopyWithImpl;
@useResult
$Res call({
 String query, String? category, List<String> tags, int? minPriceMillimes, int? maxPriceMillimes, LiveStatus? status, String? sellerId, Governorate? governorate, double? minRating, SellingMethod? format, LiveSort sort, int page
});




}
/// @nodoc
class _$LiveFilterCopyWithImpl<$Res>
    implements $LiveFilterCopyWith<$Res> {
  _$LiveFilterCopyWithImpl(this._self, this._then);

  final LiveFilter _self;
  final $Res Function(LiveFilter) _then;

/// Create a copy of LiveFilter
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? query = null,Object? category = freezed,Object? tags = null,Object? minPriceMillimes = freezed,Object? maxPriceMillimes = freezed,Object? status = freezed,Object? sellerId = freezed,Object? governorate = freezed,Object? minRating = freezed,Object? format = freezed,Object? sort = null,Object? page = null,}) {
  return _then(LiveFilter(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,minPriceMillimes: freezed == minPriceMillimes ? _self.minPriceMillimes : minPriceMillimes // ignore: cast_nullable_to_non_nullable
as int?,maxPriceMillimes: freezed == maxPriceMillimes ? _self.maxPriceMillimes : maxPriceMillimes // ignore: cast_nullable_to_non_nullable
as int?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as LiveStatus?,sellerId: freezed == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String?,governorate: freezed == governorate ? _self.governorate : governorate // ignore: cast_nullable_to_non_nullable
as Governorate?,minRating: freezed == minRating ? _self.minRating : minRating // ignore: cast_nullable_to_non_nullable
as double?,format: freezed == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as SellingMethod?,sort: null == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as LiveSort,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [LiveFilter].
extension LiveFilterPatterns on LiveFilter {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LiveFilter value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LiveFilter() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LiveFilter value)  $default,){
final _that = this;
switch (_that) {
case _LiveFilter():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LiveFilter value)?  $default,){
final _that = this;
switch (_that) {
case _LiveFilter() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String query,  String? category,  List<String> tags,  int? minPriceMillimes,  int? maxPriceMillimes,  LiveStatus? status,  String? sellerId,  Governorate? governorate,  double? minRating,  SellingMethod? format,  LiveSort sort,  int page)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LiveFilter() when $default != null:
return $default(_that.query,_that.category,_that.tags,_that.minPriceMillimes,_that.maxPriceMillimes,_that.status,_that.sellerId,_that.governorate,_that.minRating,_that.format,_that.sort,_that.page);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String query,  String? category,  List<String> tags,  int? minPriceMillimes,  int? maxPriceMillimes,  LiveStatus? status,  String? sellerId,  Governorate? governorate,  double? minRating,  SellingMethod? format,  LiveSort sort,  int page)  $default,) {final _that = this;
switch (_that) {
case _LiveFilter():
return $default(_that.query,_that.category,_that.tags,_that.minPriceMillimes,_that.maxPriceMillimes,_that.status,_that.sellerId,_that.governorate,_that.minRating,_that.format,_that.sort,_that.page);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String query,  String? category,  List<String> tags,  int? minPriceMillimes,  int? maxPriceMillimes,  LiveStatus? status,  String? sellerId,  Governorate? governorate,  double? minRating,  SellingMethod? format,  LiveSort sort,  int page)?  $default,) {final _that = this;
switch (_that) {
case _LiveFilter() when $default != null:
return $default(_that.query,_that.category,_that.tags,_that.minPriceMillimes,_that.maxPriceMillimes,_that.status,_that.sellerId,_that.governorate,_that.minRating,_that.format,_that.sort,_that.page);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _LiveFilter implements LiveFilter {
  const _LiveFilter({this.query = '', this.category,  List<String> tags = const <String>[], this.minPriceMillimes, this.maxPriceMillimes, this.status, this.sellerId, this.governorate, this.minRating, this.format, this.sort = LiveSort.viewers, this.page = 1}): _tags = tags;
  factory _LiveFilter.fromJson(Map<String, dynamic> json) => _$LiveFilterFromJson(json);

@override@JsonKey() final  String query;
@override final  String? category;
/// Ticked tags: one of each tag group is enough (`tagFilterGroups`).
 final  List<String> _tags;
/// Ticked tags: one of each tag group is enough (`tagFilterGroups`).
@override@JsonKey() List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

@override final  int? minPriceMillimes;
@override final  int? maxPriceMillimes;
@override final  LiveStatus? status;
@override final  String? sellerId;
/// The seller's shop is in this governorate (P3-02).
@override final  Governorate? governorate;
/// The seller's average stars are at least this (P3-02).
@override final  double? minRating;
/// The live shows at least one product sold this way: Buy Now or
/// auction (P3-02).
@override final  SellingMethod? format;
@override@JsonKey() final  LiveSort sort;
@override@JsonKey() final  int page;

/// Create a copy of LiveFilter
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LiveFilterCopyWith<_LiveFilter> get copyWith => __$LiveFilterCopyWithImpl<_LiveFilter>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$LiveFilterToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LiveFilter&&(identical(other.query, query) || other.query == query)&&(identical(other.category, category) || other.category == category)&&const DeepCollectionEquality().equals(other.tags, _tags)&&(identical(other.minPriceMillimes, minPriceMillimes) || other.minPriceMillimes == minPriceMillimes)&&(identical(other.maxPriceMillimes, maxPriceMillimes) || other.maxPriceMillimes == maxPriceMillimes)&&(identical(other.status, status) || other.status == status)&&(identical(other.sellerId, sellerId) || other.sellerId == sellerId)&&(identical(other.governorate, governorate) || other.governorate == governorate)&&(identical(other.minRating, minRating) || other.minRating == minRating)&&(identical(other.format, format) || other.format == format)&&(identical(other.sort, sort) || other.sort == sort)&&(identical(other.page, page) || other.page == page));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,query,category,const DeepCollectionEquality().hash(_tags),minPriceMillimes,maxPriceMillimes,status,sellerId,governorate,minRating,format,sort,page);
}

@override
String toString() {
    return 'LiveFilter(query: $query, category: $category, tags: $tags, minPriceMillimes: $minPriceMillimes, maxPriceMillimes: $maxPriceMillimes, status: $status, sellerId: $sellerId, governorate: $governorate, minRating: $minRating, format: $format, sort: $sort, page: $page)';
}


}

/// @nodoc
abstract mixin class _$LiveFilterCopyWith<$Res> implements $LiveFilterCopyWith<$Res> {
  factory _$LiveFilterCopyWith(_LiveFilter value, $Res Function(_LiveFilter) _then) = __$LiveFilterCopyWithImpl;
@override @useResult
$Res call({
 String query, String? category, List<String> tags, int? minPriceMillimes, int? maxPriceMillimes, LiveStatus? status, String? sellerId, Governorate? governorate, double? minRating, SellingMethod? format, LiveSort sort, int page
});




}
/// @nodoc
class __$LiveFilterCopyWithImpl<$Res>
    implements _$LiveFilterCopyWith<$Res> {
  __$LiveFilterCopyWithImpl(this._self, this._then);

  final _LiveFilter _self;
  final $Res Function(_LiveFilter) _then;

/// Create a copy of LiveFilter
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? query = null,Object? category = freezed,Object? tags = null,Object? minPriceMillimes = freezed,Object? maxPriceMillimes = freezed,Object? status = freezed,Object? sellerId = freezed,Object? governorate = freezed,Object? minRating = freezed,Object? format = freezed,Object? sort = null,Object? page = null,}) {
  return _then(_LiveFilter(
query: null == query ? _self.query : query // ignore: cast_nullable_to_non_nullable
as String,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,minPriceMillimes: freezed == minPriceMillimes ? _self.minPriceMillimes : minPriceMillimes // ignore: cast_nullable_to_non_nullable
as int?,maxPriceMillimes: freezed == maxPriceMillimes ? _self.maxPriceMillimes : maxPriceMillimes // ignore: cast_nullable_to_non_nullable
as int?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as LiveStatus?,sellerId: freezed == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String?,governorate: freezed == governorate ? _self.governorate : governorate // ignore: cast_nullable_to_non_nullable
as Governorate?,minRating: freezed == minRating ? _self.minRating : minRating // ignore: cast_nullable_to_non_nullable
as double?,format: freezed == format ? _self.format : format // ignore: cast_nullable_to_non_nullable
as SellingMethod?,sort: null == sort ? _self.sort : sort // ignore: cast_nullable_to_non_nullable
as LiveSort,page: null == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
