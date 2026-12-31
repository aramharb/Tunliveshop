// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'product_feed.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$FeedProduct {

 String get id; String get sellerId; String get title; int get priceMillimes; DateTime get createdAt; SellingMethod get sellingMethod;/// In the seller's order, at most [maxFeedPhotos]; empty without photos.
 List<String> get photoUrls;/// Where the seller's shop is, or the item itself for a buyer who sells
/// (ADR 0022); null when the seller has not said.
 Governorate? get governorate;/// The details a buyer sees on a shop page ticket (owner, 29 Dec 2026).
/// Null when the seller did not give them.
 int? get code; String? get category; String? get size; String? get color; ItemCondition? get condition; String? get description;/// Listed by a buyer in their mini boutique, not by a seller (ADR 0022).
 bool get fromBuyer;
/// Create a copy of FeedProduct
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FeedProductCopyWith<FeedProduct> get copyWith => _$FeedProductCopyWithImpl<FeedProduct>(this as FeedProduct, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FeedProduct;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FeedProduct&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.sellerId, _this.sellerId) || other.sellerId == _this.sellerId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.priceMillimes, _this.priceMillimes) || other.priceMillimes == _this.priceMillimes)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.sellingMethod, _this.sellingMethod) || other.sellingMethod == _this.sellingMethod)&&const DeepCollectionEquality().equals(other.photoUrls, _this.photoUrls)&&(identical(other.governorate, _this.governorate) || other.governorate == _this.governorate)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.size, _this.size) || other.size == _this.size)&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.condition, _this.condition) || other.condition == _this.condition)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.fromBuyer, _this.fromBuyer) || other.fromBuyer == _this.fromBuyer));
}


@override
int get hashCode {
  final _this = this as FeedProduct;
  return Object.hash(runtimeType,_this.id,_this.sellerId,_this.title,_this.priceMillimes,_this.createdAt,_this.sellingMethod,const DeepCollectionEquality().hash(_this.photoUrls),_this.governorate,_this.code,_this.category,_this.size,_this.color,_this.condition,_this.description,_this.fromBuyer);
}

@override
String toString() {
  final _this = this as FeedProduct;
  return 'FeedProduct(id: ${_this.id}, sellerId: ${_this.sellerId}, title: ${_this.title}, priceMillimes: ${_this.priceMillimes}, createdAt: ${_this.createdAt}, sellingMethod: ${_this.sellingMethod}, photoUrls: ${_this.photoUrls}, governorate: ${_this.governorate}, code: ${_this.code}, category: ${_this.category}, size: ${_this.size}, color: ${_this.color}, condition: ${_this.condition}, description: ${_this.description}, fromBuyer: ${_this.fromBuyer})';
}


}

/// @nodoc
abstract mixin class $FeedProductCopyWith<$Res>  {
  factory $FeedProductCopyWith(FeedProduct value, $Res Function(FeedProduct) _then) = _$FeedProductCopyWithImpl;
@useResult
$Res call({
 String id, String sellerId, String title, int priceMillimes, DateTime createdAt, SellingMethod sellingMethod, List<String> photoUrls, Governorate? governorate, int? code, String? category, String? size, String? color, ItemCondition? condition, String? description, bool fromBuyer
});




}
/// @nodoc
class _$FeedProductCopyWithImpl<$Res>
    implements $FeedProductCopyWith<$Res> {
  _$FeedProductCopyWithImpl(this._self, this._then);

  final FeedProduct _self;
  final $Res Function(FeedProduct) _then;

/// Create a copy of FeedProduct
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? sellerId = null,Object? title = null,Object? priceMillimes = null,Object? createdAt = null,Object? sellingMethod = null,Object? photoUrls = null,Object? governorate = freezed,Object? code = freezed,Object? category = freezed,Object? size = freezed,Object? color = freezed,Object? condition = freezed,Object? description = freezed,Object? fromBuyer = null,}) {
  return _then(FeedProduct(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sellerId: null == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,priceMillimes: null == priceMillimes ? _self.priceMillimes : priceMillimes // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,sellingMethod: null == sellingMethod ? _self.sellingMethod : sellingMethod // ignore: cast_nullable_to_non_nullable
as SellingMethod,photoUrls: null == photoUrls ? _self.photoUrls : photoUrls // ignore: cast_nullable_to_non_nullable
as List<String>,governorate: freezed == governorate ? _self.governorate : governorate // ignore: cast_nullable_to_non_nullable
as Governorate?,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as int?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,condition: freezed == condition ? _self.condition : condition // ignore: cast_nullable_to_non_nullable
as ItemCondition?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,fromBuyer: null == fromBuyer ? _self.fromBuyer : fromBuyer // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [FeedProduct].
extension FeedProductPatterns on FeedProduct {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FeedProduct value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FeedProduct() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FeedProduct value)  $default,){
final _that = this;
switch (_that) {
case _FeedProduct():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FeedProduct value)?  $default,){
final _that = this;
switch (_that) {
case _FeedProduct() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String sellerId,  String title,  int priceMillimes,  DateTime createdAt,  SellingMethod sellingMethod,  List<String> photoUrls,  Governorate? governorate,  int? code,  String? category,  String? size,  String? color,  ItemCondition? condition,  String? description,  bool fromBuyer)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FeedProduct() when $default != null:
return $default(_that.id,_that.sellerId,_that.title,_that.priceMillimes,_that.createdAt,_that.sellingMethod,_that.photoUrls,_that.governorate,_that.code,_that.category,_that.size,_that.color,_that.condition,_that.description,_that.fromBuyer);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String sellerId,  String title,  int priceMillimes,  DateTime createdAt,  SellingMethod sellingMethod,  List<String> photoUrls,  Governorate? governorate,  int? code,  String? category,  String? size,  String? color,  ItemCondition? condition,  String? description,  bool fromBuyer)  $default,) {final _that = this;
switch (_that) {
case _FeedProduct():
return $default(_that.id,_that.sellerId,_that.title,_that.priceMillimes,_that.createdAt,_that.sellingMethod,_that.photoUrls,_that.governorate,_that.code,_that.category,_that.size,_that.color,_that.condition,_that.description,_that.fromBuyer);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String sellerId,  String title,  int priceMillimes,  DateTime createdAt,  SellingMethod sellingMethod,  List<String> photoUrls,  Governorate? governorate,  int? code,  String? category,  String? size,  String? color,  ItemCondition? condition,  String? description,  bool fromBuyer)?  $default,) {final _that = this;
switch (_that) {
case _FeedProduct() when $default != null:
return $default(_that.id,_that.sellerId,_that.title,_that.priceMillimes,_that.createdAt,_that.sellingMethod,_that.photoUrls,_that.governorate,_that.code,_that.category,_that.size,_that.color,_that.condition,_that.description,_that.fromBuyer);case _:
  return null;

}
}

}

/// @nodoc


class _FeedProduct implements FeedProduct {
  const _FeedProduct({required this.id, required this.sellerId, required this.title, required this.priceMillimes, required this.createdAt, this.sellingMethod = SellingMethod.fixedPrice,  List<String> photoUrls = const <String>[], this.governorate, this.code, this.category, this.size, this.color, this.condition, this.description, this.fromBuyer = false}): _photoUrls = photoUrls;
  

@override final  String id;
@override final  String sellerId;
@override final  String title;
@override final  int priceMillimes;
@override final  DateTime createdAt;
@override@JsonKey() final  SellingMethod sellingMethod;
/// In the seller's order, at most [maxFeedPhotos]; empty without photos.
 final  List<String> _photoUrls;
/// In the seller's order, at most [maxFeedPhotos]; empty without photos.
@override@JsonKey() List<String> get photoUrls {
  if (_photoUrls is EqualUnmodifiableListView) return _photoUrls;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photoUrls);
}

/// Where the seller's shop is, or the item itself for a buyer who sells
/// (ADR 0022); null when the seller has not said.
@override final  Governorate? governorate;
/// The details a buyer sees on a shop page ticket (owner, 29 Dec 2026).
/// Null when the seller did not give them.
@override final  int? code;
@override final  String? category;
@override final  String? size;
@override final  String? color;
@override final  ItemCondition? condition;
@override final  String? description;
/// Listed by a buyer in their mini boutique, not by a seller (ADR 0022).
@override@JsonKey() final  bool fromBuyer;

/// Create a copy of FeedProduct
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FeedProductCopyWith<_FeedProduct> get copyWith => __$FeedProductCopyWithImpl<_FeedProduct>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FeedProduct&&(identical(other.id, id) || other.id == id)&&(identical(other.sellerId, sellerId) || other.sellerId == sellerId)&&(identical(other.title, title) || other.title == title)&&(identical(other.priceMillimes, priceMillimes) || other.priceMillimes == priceMillimes)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.sellingMethod, sellingMethod) || other.sellingMethod == sellingMethod)&&const DeepCollectionEquality().equals(other.photoUrls, _photoUrls)&&(identical(other.governorate, governorate) || other.governorate == governorate)&&(identical(other.code, code) || other.code == code)&&(identical(other.category, category) || other.category == category)&&(identical(other.size, size) || other.size == size)&&(identical(other.color, color) || other.color == color)&&(identical(other.condition, condition) || other.condition == condition)&&(identical(other.description, description) || other.description == description)&&(identical(other.fromBuyer, fromBuyer) || other.fromBuyer == fromBuyer));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,sellerId,title,priceMillimes,createdAt,sellingMethod,const DeepCollectionEquality().hash(_photoUrls),governorate,code,category,size,color,condition,description,fromBuyer);
}

@override
String toString() {
    return 'FeedProduct(id: $id, sellerId: $sellerId, title: $title, priceMillimes: $priceMillimes, createdAt: $createdAt, sellingMethod: $sellingMethod, photoUrls: $photoUrls, governorate: $governorate, code: $code, category: $category, size: $size, color: $color, condition: $condition, description: $description, fromBuyer: $fromBuyer)';
}


}

/// @nodoc
abstract mixin class _$FeedProductCopyWith<$Res> implements $FeedProductCopyWith<$Res> {
  factory _$FeedProductCopyWith(_FeedProduct value, $Res Function(_FeedProduct) _then) = __$FeedProductCopyWithImpl;
@override @useResult
$Res call({
 String id, String sellerId, String title, int priceMillimes, DateTime createdAt, SellingMethod sellingMethod, List<String> photoUrls, Governorate? governorate, int? code, String? category, String? size, String? color, ItemCondition? condition, String? description, bool fromBuyer
});




}
/// @nodoc
class __$FeedProductCopyWithImpl<$Res>
    implements _$FeedProductCopyWith<$Res> {
  __$FeedProductCopyWithImpl(this._self, this._then);

  final _FeedProduct _self;
  final $Res Function(_FeedProduct) _then;

/// Create a copy of FeedProduct
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? sellerId = null,Object? title = null,Object? priceMillimes = null,Object? createdAt = null,Object? sellingMethod = null,Object? photoUrls = null,Object? governorate = freezed,Object? code = freezed,Object? category = freezed,Object? size = freezed,Object? color = freezed,Object? condition = freezed,Object? description = freezed,Object? fromBuyer = null,}) {
  return _then(_FeedProduct(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sellerId: null == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,priceMillimes: null == priceMillimes ? _self.priceMillimes : priceMillimes // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,sellingMethod: null == sellingMethod ? _self.sellingMethod : sellingMethod // ignore: cast_nullable_to_non_nullable
as SellingMethod,photoUrls: null == photoUrls ? _self._photoUrls : photoUrls // ignore: cast_nullable_to_non_nullable
as List<String>,governorate: freezed == governorate ? _self.governorate : governorate // ignore: cast_nullable_to_non_nullable
as Governorate?,code: freezed == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as int?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,condition: freezed == condition ? _self.condition : condition // ignore: cast_nullable_to_non_nullable
as ItemCondition?,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,fromBuyer: null == fromBuyer ? _self.fromBuyer : fromBuyer // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$ProductFeedFilter {

 String? get category; Governorate? get governorate;/// Only the products of this seller: their shop page (scope 14).
 String? get sellerId;
/// Create a copy of ProductFeedFilter
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductFeedFilterCopyWith<ProductFeedFilter> get copyWith => _$ProductFeedFilterCopyWithImpl<ProductFeedFilter>(this as ProductFeedFilter, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ProductFeedFilter;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductFeedFilter&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.governorate, _this.governorate) || other.governorate == _this.governorate)&&(identical(other.sellerId, _this.sellerId) || other.sellerId == _this.sellerId));
}


@override
int get hashCode {
  final _this = this as ProductFeedFilter;
  return Object.hash(runtimeType,_this.category,_this.governorate,_this.sellerId);
}

@override
String toString() {
  final _this = this as ProductFeedFilter;
  return 'ProductFeedFilter(category: ${_this.category}, governorate: ${_this.governorate}, sellerId: ${_this.sellerId})';
}


}

/// @nodoc
abstract mixin class $ProductFeedFilterCopyWith<$Res>  {
  factory $ProductFeedFilterCopyWith(ProductFeedFilter value, $Res Function(ProductFeedFilter) _then) = _$ProductFeedFilterCopyWithImpl;
@useResult
$Res call({
 String? category, Governorate? governorate, String? sellerId
});




}
/// @nodoc
class _$ProductFeedFilterCopyWithImpl<$Res>
    implements $ProductFeedFilterCopyWith<$Res> {
  _$ProductFeedFilterCopyWithImpl(this._self, this._then);

  final ProductFeedFilter _self;
  final $Res Function(ProductFeedFilter) _then;

/// Create a copy of ProductFeedFilter
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? category = freezed,Object? governorate = freezed,Object? sellerId = freezed,}) {
  return _then(ProductFeedFilter(
category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,governorate: freezed == governorate ? _self.governorate : governorate // ignore: cast_nullable_to_non_nullable
as Governorate?,sellerId: freezed == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ProductFeedFilter].
extension ProductFeedFilterPatterns on ProductFeedFilter {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProductFeedFilter value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProductFeedFilter() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProductFeedFilter value)  $default,){
final _that = this;
switch (_that) {
case _ProductFeedFilter():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProductFeedFilter value)?  $default,){
final _that = this;
switch (_that) {
case _ProductFeedFilter() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String? category,  Governorate? governorate,  String? sellerId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProductFeedFilter() when $default != null:
return $default(_that.category,_that.governorate,_that.sellerId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String? category,  Governorate? governorate,  String? sellerId)  $default,) {final _that = this;
switch (_that) {
case _ProductFeedFilter():
return $default(_that.category,_that.governorate,_that.sellerId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String? category,  Governorate? governorate,  String? sellerId)?  $default,) {final _that = this;
switch (_that) {
case _ProductFeedFilter() when $default != null:
return $default(_that.category,_that.governorate,_that.sellerId);case _:
  return null;

}
}

}

/// @nodoc


class _ProductFeedFilter implements ProductFeedFilter {
  const _ProductFeedFilter({this.category, this.governorate, this.sellerId});
  

@override final  String? category;
@override final  Governorate? governorate;
/// Only the products of this seller: their shop page (scope 14).
@override final  String? sellerId;

/// Create a copy of ProductFeedFilter
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductFeedFilterCopyWith<_ProductFeedFilter> get copyWith => __$ProductFeedFilterCopyWithImpl<_ProductFeedFilter>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProductFeedFilter&&(identical(other.category, category) || other.category == category)&&(identical(other.governorate, governorate) || other.governorate == governorate)&&(identical(other.sellerId, sellerId) || other.sellerId == sellerId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,category,governorate,sellerId);
}

@override
String toString() {
    return 'ProductFeedFilter(category: $category, governorate: $governorate, sellerId: $sellerId)';
}


}

/// @nodoc
abstract mixin class _$ProductFeedFilterCopyWith<$Res> implements $ProductFeedFilterCopyWith<$Res> {
  factory _$ProductFeedFilterCopyWith(_ProductFeedFilter value, $Res Function(_ProductFeedFilter) _then) = __$ProductFeedFilterCopyWithImpl;
@override @useResult
$Res call({
 String? category, Governorate? governorate, String? sellerId
});




}
/// @nodoc
class __$ProductFeedFilterCopyWithImpl<$Res>
    implements _$ProductFeedFilterCopyWith<$Res> {
  __$ProductFeedFilterCopyWithImpl(this._self, this._then);

  final _ProductFeedFilter _self;
  final $Res Function(_ProductFeedFilter) _then;

/// Create a copy of ProductFeedFilter
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? category = freezed,Object? governorate = freezed,Object? sellerId = freezed,}) {
  return _then(_ProductFeedFilter(
category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String?,governorate: freezed == governorate ? _self.governorate : governorate // ignore: cast_nullable_to_non_nullable
as Governorate?,sellerId: freezed == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$ProductFeedCursor {

 DateTime get createdAt; String get id; bool get fromBuyer; String? get sellerId;
/// Create a copy of ProductFeedCursor
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductFeedCursorCopyWith<ProductFeedCursor> get copyWith => _$ProductFeedCursorCopyWithImpl<ProductFeedCursor>(this as ProductFeedCursor, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ProductFeedCursor;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductFeedCursor&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.fromBuyer, _this.fromBuyer) || other.fromBuyer == _this.fromBuyer)&&(identical(other.sellerId, _this.sellerId) || other.sellerId == _this.sellerId));
}


@override
int get hashCode {
  final _this = this as ProductFeedCursor;
  return Object.hash(runtimeType,_this.createdAt,_this.id,_this.fromBuyer,_this.sellerId);
}

@override
String toString() {
  final _this = this as ProductFeedCursor;
  return 'ProductFeedCursor(createdAt: ${_this.createdAt}, id: ${_this.id}, fromBuyer: ${_this.fromBuyer}, sellerId: ${_this.sellerId})';
}


}

/// @nodoc
abstract mixin class $ProductFeedCursorCopyWith<$Res>  {
  factory $ProductFeedCursorCopyWith(ProductFeedCursor value, $Res Function(ProductFeedCursor) _then) = _$ProductFeedCursorCopyWithImpl;
@useResult
$Res call({
 DateTime createdAt, String id, bool fromBuyer, String? sellerId
});




}
/// @nodoc
class _$ProductFeedCursorCopyWithImpl<$Res>
    implements $ProductFeedCursorCopyWith<$Res> {
  _$ProductFeedCursorCopyWithImpl(this._self, this._then);

  final ProductFeedCursor _self;
  final $Res Function(ProductFeedCursor) _then;

/// Create a copy of ProductFeedCursor
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? createdAt = null,Object? id = null,Object? fromBuyer = null,Object? sellerId = freezed,}) {
  return _then(ProductFeedCursor(
createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromBuyer: null == fromBuyer ? _self.fromBuyer : fromBuyer // ignore: cast_nullable_to_non_nullable
as bool,sellerId: freezed == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ProductFeedCursor].
extension ProductFeedCursorPatterns on ProductFeedCursor {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ProductFeedCursor value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ProductFeedCursor() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ProductFeedCursor value)  $default,){
final _that = this;
switch (_that) {
case _ProductFeedCursor():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ProductFeedCursor value)?  $default,){
final _that = this;
switch (_that) {
case _ProductFeedCursor() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime createdAt,  String id,  bool fromBuyer,  String? sellerId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ProductFeedCursor() when $default != null:
return $default(_that.createdAt,_that.id,_that.fromBuyer,_that.sellerId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime createdAt,  String id,  bool fromBuyer,  String? sellerId)  $default,) {final _that = this;
switch (_that) {
case _ProductFeedCursor():
return $default(_that.createdAt,_that.id,_that.fromBuyer,_that.sellerId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime createdAt,  String id,  bool fromBuyer,  String? sellerId)?  $default,) {final _that = this;
switch (_that) {
case _ProductFeedCursor() when $default != null:
return $default(_that.createdAt,_that.id,_that.fromBuyer,_that.sellerId);case _:
  return null;

}
}

}

/// @nodoc


class _ProductFeedCursor implements ProductFeedCursor {
  const _ProductFeedCursor({required this.createdAt, required this.id, this.fromBuyer = false, this.sellerId});
  

@override final  DateTime createdAt;
@override final  String id;
@override@JsonKey() final  bool fromBuyer;
@override final  String? sellerId;

/// Create a copy of ProductFeedCursor
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ProductFeedCursorCopyWith<_ProductFeedCursor> get copyWith => __$ProductFeedCursorCopyWithImpl<_ProductFeedCursor>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ProductFeedCursor&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.id, id) || other.id == id)&&(identical(other.fromBuyer, fromBuyer) || other.fromBuyer == fromBuyer)&&(identical(other.sellerId, sellerId) || other.sellerId == sellerId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,createdAt,id,fromBuyer,sellerId);
}

@override
String toString() {
    return 'ProductFeedCursor(createdAt: $createdAt, id: $id, fromBuyer: $fromBuyer, sellerId: $sellerId)';
}


}

/// @nodoc
abstract mixin class _$ProductFeedCursorCopyWith<$Res> implements $ProductFeedCursorCopyWith<$Res> {
  factory _$ProductFeedCursorCopyWith(_ProductFeedCursor value, $Res Function(_ProductFeedCursor) _then) = __$ProductFeedCursorCopyWithImpl;
@override @useResult
$Res call({
 DateTime createdAt, String id, bool fromBuyer, String? sellerId
});




}
/// @nodoc
class __$ProductFeedCursorCopyWithImpl<$Res>
    implements _$ProductFeedCursorCopyWith<$Res> {
  __$ProductFeedCursorCopyWithImpl(this._self, this._then);

  final _ProductFeedCursor _self;
  final $Res Function(_ProductFeedCursor) _then;

/// Create a copy of ProductFeedCursor
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? createdAt = null,Object? id = null,Object? fromBuyer = null,Object? sellerId = freezed,}) {
  return _then(_ProductFeedCursor(
createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,fromBuyer: null == fromBuyer ? _self.fromBuyer : fromBuyer // ignore: cast_nullable_to_non_nullable
as bool,sellerId: freezed == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
