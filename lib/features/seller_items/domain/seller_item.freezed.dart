// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'seller_item.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SellerItem {

 String get id; String get sellerId; int get code; String get title; String get category; int get priceMillimes; int get stock; SellingMethod get sellingMethod; ItemStatus get status; String? get description; String? get size; String? get color; ItemCondition? get condition; List<String> get photoUrls;/// Ticked from the tag catalogue, 10 at most (scope 18.6).
 List<String> get tags;/// Sold only during lives, not from the shop page (scope 2.3).
 bool get liveOnly; int get soldCount;/// Where the item is, for a buyer's mini boutique (ADR 0022). Ignored for
/// a seller, whose shop decides.
 Governorate? get governorate;
/// Create a copy of SellerItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SellerItemCopyWith<SellerItem> get copyWith => _$SellerItemCopyWithImpl<SellerItem>(this as SellerItem, _$identity);

  /// Serializes this SellerItem to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SellerItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SellerItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.sellerId, _this.sellerId) || other.sellerId == _this.sellerId)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.priceMillimes, _this.priceMillimes) || other.priceMillimes == _this.priceMillimes)&&(identical(other.stock, _this.stock) || other.stock == _this.stock)&&(identical(other.sellingMethod, _this.sellingMethod) || other.sellingMethod == _this.sellingMethod)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.size, _this.size) || other.size == _this.size)&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.condition, _this.condition) || other.condition == _this.condition)&&const DeepCollectionEquality().equals(other.photoUrls, _this.photoUrls)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&(identical(other.liveOnly, _this.liveOnly) || other.liveOnly == _this.liveOnly)&&(identical(other.soldCount, _this.soldCount) || other.soldCount == _this.soldCount)&&(identical(other.governorate, _this.governorate) || other.governorate == _this.governorate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SellerItem;
  return Object.hash(runtimeType,_this.id,_this.sellerId,_this.code,_this.title,_this.category,_this.priceMillimes,_this.stock,_this.sellingMethod,_this.status,_this.description,_this.size,_this.color,_this.condition,const DeepCollectionEquality().hash(_this.photoUrls),const DeepCollectionEquality().hash(_this.tags),_this.liveOnly,_this.soldCount,_this.governorate);
}

@override
String toString() {
  final _this = this as SellerItem;
  return 'SellerItem(id: ${_this.id}, sellerId: ${_this.sellerId}, code: ${_this.code}, title: ${_this.title}, category: ${_this.category}, priceMillimes: ${_this.priceMillimes}, stock: ${_this.stock}, sellingMethod: ${_this.sellingMethod}, status: ${_this.status}, description: ${_this.description}, size: ${_this.size}, color: ${_this.color}, condition: ${_this.condition}, photoUrls: ${_this.photoUrls}, tags: ${_this.tags}, liveOnly: ${_this.liveOnly}, soldCount: ${_this.soldCount}, governorate: ${_this.governorate})';
}


}

/// @nodoc
abstract mixin class $SellerItemCopyWith<$Res>  {
  factory $SellerItemCopyWith(SellerItem value, $Res Function(SellerItem) _then) = _$SellerItemCopyWithImpl;
@useResult
$Res call({
 String id, String sellerId, int code, String title, String category, int priceMillimes, int stock, SellingMethod sellingMethod, ItemStatus status, String? description, String? size, String? color, ItemCondition? condition, List<String> photoUrls, List<String> tags, bool liveOnly, int soldCount, Governorate? governorate
});




}
/// @nodoc
class _$SellerItemCopyWithImpl<$Res>
    implements $SellerItemCopyWith<$Res> {
  _$SellerItemCopyWithImpl(this._self, this._then);

  final SellerItem _self;
  final $Res Function(SellerItem) _then;

/// Create a copy of SellerItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? sellerId = null,Object? code = null,Object? title = null,Object? category = null,Object? priceMillimes = null,Object? stock = null,Object? sellingMethod = null,Object? status = null,Object? description = freezed,Object? size = freezed,Object? color = freezed,Object? condition = freezed,Object? photoUrls = null,Object? tags = null,Object? liveOnly = null,Object? soldCount = null,Object? governorate = freezed,}) {
  return _then(SellerItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sellerId: null == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,priceMillimes: null == priceMillimes ? _self.priceMillimes : priceMillimes // ignore: cast_nullable_to_non_nullable
as int,stock: null == stock ? _self.stock : stock // ignore: cast_nullable_to_non_nullable
as int,sellingMethod: null == sellingMethod ? _self.sellingMethod : sellingMethod // ignore: cast_nullable_to_non_nullable
as SellingMethod,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ItemStatus,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,condition: freezed == condition ? _self.condition : condition // ignore: cast_nullable_to_non_nullable
as ItemCondition?,photoUrls: null == photoUrls ? _self.photoUrls : photoUrls // ignore: cast_nullable_to_non_nullable
as List<String>,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,liveOnly: null == liveOnly ? _self.liveOnly : liveOnly // ignore: cast_nullable_to_non_nullable
as bool,soldCount: null == soldCount ? _self.soldCount : soldCount // ignore: cast_nullable_to_non_nullable
as int,governorate: freezed == governorate ? _self.governorate : governorate // ignore: cast_nullable_to_non_nullable
as Governorate?,
  ));
}

}


/// Adds pattern-matching-related methods to [SellerItem].
extension SellerItemPatterns on SellerItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SellerItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SellerItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SellerItem value)  $default,){
final _that = this;
switch (_that) {
case _SellerItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SellerItem value)?  $default,){
final _that = this;
switch (_that) {
case _SellerItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String sellerId,  int code,  String title,  String category,  int priceMillimes,  int stock,  SellingMethod sellingMethod,  ItemStatus status,  String? description,  String? size,  String? color,  ItemCondition? condition,  List<String> photoUrls,  List<String> tags,  bool liveOnly,  int soldCount,  Governorate? governorate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SellerItem() when $default != null:
return $default(_that.id,_that.sellerId,_that.code,_that.title,_that.category,_that.priceMillimes,_that.stock,_that.sellingMethod,_that.status,_that.description,_that.size,_that.color,_that.condition,_that.photoUrls,_that.tags,_that.liveOnly,_that.soldCount,_that.governorate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String sellerId,  int code,  String title,  String category,  int priceMillimes,  int stock,  SellingMethod sellingMethod,  ItemStatus status,  String? description,  String? size,  String? color,  ItemCondition? condition,  List<String> photoUrls,  List<String> tags,  bool liveOnly,  int soldCount,  Governorate? governorate)  $default,) {final _that = this;
switch (_that) {
case _SellerItem():
return $default(_that.id,_that.sellerId,_that.code,_that.title,_that.category,_that.priceMillimes,_that.stock,_that.sellingMethod,_that.status,_that.description,_that.size,_that.color,_that.condition,_that.photoUrls,_that.tags,_that.liveOnly,_that.soldCount,_that.governorate);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String sellerId,  int code,  String title,  String category,  int priceMillimes,  int stock,  SellingMethod sellingMethod,  ItemStatus status,  String? description,  String? size,  String? color,  ItemCondition? condition,  List<String> photoUrls,  List<String> tags,  bool liveOnly,  int soldCount,  Governorate? governorate)?  $default,) {final _that = this;
switch (_that) {
case _SellerItem() when $default != null:
return $default(_that.id,_that.sellerId,_that.code,_that.title,_that.category,_that.priceMillimes,_that.stock,_that.sellingMethod,_that.status,_that.description,_that.size,_that.color,_that.condition,_that.photoUrls,_that.tags,_that.liveOnly,_that.soldCount,_that.governorate);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SellerItem implements SellerItem {
  const _SellerItem({required this.id, required this.sellerId, required this.code, required this.title, required this.category, required this.priceMillimes, required this.stock, this.sellingMethod = SellingMethod.fixedPrice, this.status = ItemStatus.active, this.description, this.size, this.color, this.condition,  List<String> photoUrls = const <String>[],  List<String> tags = const <String>[], this.liveOnly = false, this.soldCount = 0, this.governorate}): _photoUrls = photoUrls,_tags = tags;
  factory _SellerItem.fromJson(Map<String, dynamic> json) => _$SellerItemFromJson(json);

@override final  String id;
@override final  String sellerId;
@override final  int code;
@override final  String title;
@override final  String category;
@override final  int priceMillimes;
@override final  int stock;
@override@JsonKey() final  SellingMethod sellingMethod;
@override@JsonKey() final  ItemStatus status;
@override final  String? description;
@override final  String? size;
@override final  String? color;
@override final  ItemCondition? condition;
 final  List<String> _photoUrls;
@override@JsonKey() List<String> get photoUrls {
  if (_photoUrls is EqualUnmodifiableListView) return _photoUrls;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_photoUrls);
}

/// Ticked from the tag catalogue, 10 at most (scope 18.6).
 final  List<String> _tags;
/// Ticked from the tag catalogue, 10 at most (scope 18.6).
@override@JsonKey() List<String> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

/// Sold only during lives, not from the shop page (scope 2.3).
@override@JsonKey() final  bool liveOnly;
@override@JsonKey() final  int soldCount;
/// Where the item is, for a buyer's mini boutique (ADR 0022). Ignored for
/// a seller, whose shop decides.
@override final  Governorate? governorate;

/// Create a copy of SellerItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SellerItemCopyWith<_SellerItem> get copyWith => __$SellerItemCopyWithImpl<_SellerItem>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SellerItemToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SellerItem&&(identical(other.id, id) || other.id == id)&&(identical(other.sellerId, sellerId) || other.sellerId == sellerId)&&(identical(other.code, code) || other.code == code)&&(identical(other.title, title) || other.title == title)&&(identical(other.category, category) || other.category == category)&&(identical(other.priceMillimes, priceMillimes) || other.priceMillimes == priceMillimes)&&(identical(other.stock, stock) || other.stock == stock)&&(identical(other.sellingMethod, sellingMethod) || other.sellingMethod == sellingMethod)&&(identical(other.status, status) || other.status == status)&&(identical(other.description, description) || other.description == description)&&(identical(other.size, size) || other.size == size)&&(identical(other.color, color) || other.color == color)&&(identical(other.condition, condition) || other.condition == condition)&&const DeepCollectionEquality().equals(other.photoUrls, _photoUrls)&&const DeepCollectionEquality().equals(other.tags, _tags)&&(identical(other.liveOnly, liveOnly) || other.liveOnly == liveOnly)&&(identical(other.soldCount, soldCount) || other.soldCount == soldCount)&&(identical(other.governorate, governorate) || other.governorate == governorate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,sellerId,code,title,category,priceMillimes,stock,sellingMethod,status,description,size,color,condition,const DeepCollectionEquality().hash(_photoUrls),const DeepCollectionEquality().hash(_tags),liveOnly,soldCount,governorate);
}

@override
String toString() {
    return 'SellerItem(id: $id, sellerId: $sellerId, code: $code, title: $title, category: $category, priceMillimes: $priceMillimes, stock: $stock, sellingMethod: $sellingMethod, status: $status, description: $description, size: $size, color: $color, condition: $condition, photoUrls: $photoUrls, tags: $tags, liveOnly: $liveOnly, soldCount: $soldCount, governorate: $governorate)';
}


}

/// @nodoc
abstract mixin class _$SellerItemCopyWith<$Res> implements $SellerItemCopyWith<$Res> {
  factory _$SellerItemCopyWith(_SellerItem value, $Res Function(_SellerItem) _then) = __$SellerItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String sellerId, int code, String title, String category, int priceMillimes, int stock, SellingMethod sellingMethod, ItemStatus status, String? description, String? size, String? color, ItemCondition? condition, List<String> photoUrls, List<String> tags, bool liveOnly, int soldCount, Governorate? governorate
});




}
/// @nodoc
class __$SellerItemCopyWithImpl<$Res>
    implements _$SellerItemCopyWith<$Res> {
  __$SellerItemCopyWithImpl(this._self, this._then);

  final _SellerItem _self;
  final $Res Function(_SellerItem) _then;

/// Create a copy of SellerItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? sellerId = null,Object? code = null,Object? title = null,Object? category = null,Object? priceMillimes = null,Object? stock = null,Object? sellingMethod = null,Object? status = null,Object? description = freezed,Object? size = freezed,Object? color = freezed,Object? condition = freezed,Object? photoUrls = null,Object? tags = null,Object? liveOnly = null,Object? soldCount = null,Object? governorate = freezed,}) {
  return _then(_SellerItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sellerId: null == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,priceMillimes: null == priceMillimes ? _self.priceMillimes : priceMillimes // ignore: cast_nullable_to_non_nullable
as int,stock: null == stock ? _self.stock : stock // ignore: cast_nullable_to_non_nullable
as int,sellingMethod: null == sellingMethod ? _self.sellingMethod : sellingMethod // ignore: cast_nullable_to_non_nullable
as SellingMethod,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ItemStatus,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,size: freezed == size ? _self.size : size // ignore: cast_nullable_to_non_nullable
as String?,color: freezed == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String?,condition: freezed == condition ? _self.condition : condition // ignore: cast_nullable_to_non_nullable
as ItemCondition?,photoUrls: null == photoUrls ? _self._photoUrls : photoUrls // ignore: cast_nullable_to_non_nullable
as List<String>,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<String>,liveOnly: null == liveOnly ? _self.liveOnly : liveOnly // ignore: cast_nullable_to_non_nullable
as bool,soldCount: null == soldCount ? _self.soldCount : soldCount // ignore: cast_nullable_to_non_nullable
as int,governorate: freezed == governorate ? _self.governorate : governorate // ignore: cast_nullable_to_non_nullable
as Governorate?,
  ));
}


}

// dart format on
