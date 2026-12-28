// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'shop.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Shop {

 String get sellerId; String get name; String? get description; String? get logoUrl; String? get coverUrl; List<String> get categories;/// New, used or both; empty when the seller has not said.
 List<ItemCondition> get conditions;/// `+216XXXXXXXX`, shown to buyers on the shop page.
 String? get contactPhone; Governorate? get governorate; String? get city;/// Fee for governorates not listed in [deliveryFees].
 int get defaultDeliveryFeeMillimes; Map<Governorate, int> get deliveryFees; String? get deliveryPolicy; String? get returnPolicy; String? get exchangePolicy;/// Delivery is free when the order's products reach this amount
/// (scope 2.16); null means never free.
 int? get freeDeliveryFromMillimes;/// Days after delivery a buyer can report a problem or ask for a return
/// (P2-06); 0 = no returns.
 int get returnWindowDays;/// Usual days from the order to the buyer's door (scope 2.2), shown in
/// the shop and the live room; null when the seller has not said.
 int? get deliveryDays;/// When the shop was made; set by the server. Shops made in the last
/// [newShopDays] days show as new sellers on the home page (P3-02).
 DateTime? get createdAt;
/// Create a copy of Shop
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ShopCopyWith<Shop> get copyWith => _$ShopCopyWithImpl<Shop>(this as Shop, _$identity);

  /// Serializes this Shop to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Shop;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Shop&&(identical(other.sellerId, _this.sellerId) || other.sellerId == _this.sellerId)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.logoUrl, _this.logoUrl) || other.logoUrl == _this.logoUrl)&&(identical(other.coverUrl, _this.coverUrl) || other.coverUrl == _this.coverUrl)&&const DeepCollectionEquality().equals(other.categories, _this.categories)&&const DeepCollectionEquality().equals(other.conditions, _this.conditions)&&(identical(other.contactPhone, _this.contactPhone) || other.contactPhone == _this.contactPhone)&&(identical(other.governorate, _this.governorate) || other.governorate == _this.governorate)&&(identical(other.city, _this.city) || other.city == _this.city)&&(identical(other.defaultDeliveryFeeMillimes, _this.defaultDeliveryFeeMillimes) || other.defaultDeliveryFeeMillimes == _this.defaultDeliveryFeeMillimes)&&const DeepCollectionEquality().equals(other.deliveryFees, _this.deliveryFees)&&(identical(other.deliveryPolicy, _this.deliveryPolicy) || other.deliveryPolicy == _this.deliveryPolicy)&&(identical(other.returnPolicy, _this.returnPolicy) || other.returnPolicy == _this.returnPolicy)&&(identical(other.exchangePolicy, _this.exchangePolicy) || other.exchangePolicy == _this.exchangePolicy)&&(identical(other.freeDeliveryFromMillimes, _this.freeDeliveryFromMillimes) || other.freeDeliveryFromMillimes == _this.freeDeliveryFromMillimes)&&(identical(other.returnWindowDays, _this.returnWindowDays) || other.returnWindowDays == _this.returnWindowDays)&&(identical(other.deliveryDays, _this.deliveryDays) || other.deliveryDays == _this.deliveryDays)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Shop;
  return Object.hashAll([runtimeType,_this.sellerId,_this.name,_this.description,_this.logoUrl,_this.coverUrl,const DeepCollectionEquality().hash(_this.categories),const DeepCollectionEquality().hash(_this.conditions),_this.contactPhone,_this.governorate,_this.city,_this.defaultDeliveryFeeMillimes,const DeepCollectionEquality().hash(_this.deliveryFees),_this.deliveryPolicy,_this.returnPolicy,_this.exchangePolicy,_this.freeDeliveryFromMillimes,_this.returnWindowDays,_this.deliveryDays,_this.createdAt]);
}

@override
String toString() {
  final _this = this as Shop;
  return 'Shop(sellerId: ${_this.sellerId}, name: ${_this.name}, description: ${_this.description}, logoUrl: ${_this.logoUrl}, coverUrl: ${_this.coverUrl}, categories: ${_this.categories}, conditions: ${_this.conditions}, contactPhone: ${_this.contactPhone}, governorate: ${_this.governorate}, city: ${_this.city}, defaultDeliveryFeeMillimes: ${_this.defaultDeliveryFeeMillimes}, deliveryFees: ${_this.deliveryFees}, deliveryPolicy: ${_this.deliveryPolicy}, returnPolicy: ${_this.returnPolicy}, exchangePolicy: ${_this.exchangePolicy}, freeDeliveryFromMillimes: ${_this.freeDeliveryFromMillimes}, returnWindowDays: ${_this.returnWindowDays}, deliveryDays: ${_this.deliveryDays}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $ShopCopyWith<$Res>  {
  factory $ShopCopyWith(Shop value, $Res Function(Shop) _then) = _$ShopCopyWithImpl;
@useResult
$Res call({
 String sellerId, String name, String? description, String? logoUrl, String? coverUrl, List<String> categories, List<ItemCondition> conditions, String? contactPhone, Governorate? governorate, String? city, int defaultDeliveryFeeMillimes, Map<Governorate, int> deliveryFees, String? deliveryPolicy, String? returnPolicy, String? exchangePolicy, int? freeDeliveryFromMillimes, int returnWindowDays, int? deliveryDays, DateTime? createdAt
});




}
/// @nodoc
class _$ShopCopyWithImpl<$Res>
    implements $ShopCopyWith<$Res> {
  _$ShopCopyWithImpl(this._self, this._then);

  final Shop _self;
  final $Res Function(Shop) _then;

/// Create a copy of Shop
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sellerId = null,Object? name = null,Object? description = freezed,Object? logoUrl = freezed,Object? coverUrl = freezed,Object? categories = null,Object? conditions = null,Object? contactPhone = freezed,Object? governorate = freezed,Object? city = freezed,Object? defaultDeliveryFeeMillimes = null,Object? deliveryFees = null,Object? deliveryPolicy = freezed,Object? returnPolicy = freezed,Object? exchangePolicy = freezed,Object? freeDeliveryFromMillimes = freezed,Object? returnWindowDays = null,Object? deliveryDays = freezed,Object? createdAt = freezed,}) {
  return _then(Shop(
sellerId: null == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,logoUrl: freezed == logoUrl ? _self.logoUrl : logoUrl // ignore: cast_nullable_to_non_nullable
as String?,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,categories: null == categories ? _self.categories : categories // ignore: cast_nullable_to_non_nullable
as List<String>,conditions: null == conditions ? _self.conditions : conditions // ignore: cast_nullable_to_non_nullable
as List<ItemCondition>,contactPhone: freezed == contactPhone ? _self.contactPhone : contactPhone // ignore: cast_nullable_to_non_nullable
as String?,governorate: freezed == governorate ? _self.governorate : governorate // ignore: cast_nullable_to_non_nullable
as Governorate?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,defaultDeliveryFeeMillimes: null == defaultDeliveryFeeMillimes ? _self.defaultDeliveryFeeMillimes : defaultDeliveryFeeMillimes // ignore: cast_nullable_to_non_nullable
as int,deliveryFees: null == deliveryFees ? _self.deliveryFees : deliveryFees // ignore: cast_nullable_to_non_nullable
as Map<Governorate, int>,deliveryPolicy: freezed == deliveryPolicy ? _self.deliveryPolicy : deliveryPolicy // ignore: cast_nullable_to_non_nullable
as String?,returnPolicy: freezed == returnPolicy ? _self.returnPolicy : returnPolicy // ignore: cast_nullable_to_non_nullable
as String?,exchangePolicy: freezed == exchangePolicy ? _self.exchangePolicy : exchangePolicy // ignore: cast_nullable_to_non_nullable
as String?,freeDeliveryFromMillimes: freezed == freeDeliveryFromMillimes ? _self.freeDeliveryFromMillimes : freeDeliveryFromMillimes // ignore: cast_nullable_to_non_nullable
as int?,returnWindowDays: null == returnWindowDays ? _self.returnWindowDays : returnWindowDays // ignore: cast_nullable_to_non_nullable
as int,deliveryDays: freezed == deliveryDays ? _self.deliveryDays : deliveryDays // ignore: cast_nullable_to_non_nullable
as int?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [Shop].
extension ShopPatterns on Shop {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Shop value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Shop() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Shop value)  $default,){
final _that = this;
switch (_that) {
case _Shop():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Shop value)?  $default,){
final _that = this;
switch (_that) {
case _Shop() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String sellerId,  String name,  String? description,  String? logoUrl,  String? coverUrl,  List<String> categories,  List<ItemCondition> conditions,  String? contactPhone,  Governorate? governorate,  String? city,  int defaultDeliveryFeeMillimes,  Map<Governorate, int> deliveryFees,  String? deliveryPolicy,  String? returnPolicy,  String? exchangePolicy,  int? freeDeliveryFromMillimes,  int returnWindowDays,  int? deliveryDays,  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Shop() when $default != null:
return $default(_that.sellerId,_that.name,_that.description,_that.logoUrl,_that.coverUrl,_that.categories,_that.conditions,_that.contactPhone,_that.governorate,_that.city,_that.defaultDeliveryFeeMillimes,_that.deliveryFees,_that.deliveryPolicy,_that.returnPolicy,_that.exchangePolicy,_that.freeDeliveryFromMillimes,_that.returnWindowDays,_that.deliveryDays,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String sellerId,  String name,  String? description,  String? logoUrl,  String? coverUrl,  List<String> categories,  List<ItemCondition> conditions,  String? contactPhone,  Governorate? governorate,  String? city,  int defaultDeliveryFeeMillimes,  Map<Governorate, int> deliveryFees,  String? deliveryPolicy,  String? returnPolicy,  String? exchangePolicy,  int? freeDeliveryFromMillimes,  int returnWindowDays,  int? deliveryDays,  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _Shop():
return $default(_that.sellerId,_that.name,_that.description,_that.logoUrl,_that.coverUrl,_that.categories,_that.conditions,_that.contactPhone,_that.governorate,_that.city,_that.defaultDeliveryFeeMillimes,_that.deliveryFees,_that.deliveryPolicy,_that.returnPolicy,_that.exchangePolicy,_that.freeDeliveryFromMillimes,_that.returnWindowDays,_that.deliveryDays,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String sellerId,  String name,  String? description,  String? logoUrl,  String? coverUrl,  List<String> categories,  List<ItemCondition> conditions,  String? contactPhone,  Governorate? governorate,  String? city,  int defaultDeliveryFeeMillimes,  Map<Governorate, int> deliveryFees,  String? deliveryPolicy,  String? returnPolicy,  String? exchangePolicy,  int? freeDeliveryFromMillimes,  int returnWindowDays,  int? deliveryDays,  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _Shop() when $default != null:
return $default(_that.sellerId,_that.name,_that.description,_that.logoUrl,_that.coverUrl,_that.categories,_that.conditions,_that.contactPhone,_that.governorate,_that.city,_that.defaultDeliveryFeeMillimes,_that.deliveryFees,_that.deliveryPolicy,_that.returnPolicy,_that.exchangePolicy,_that.freeDeliveryFromMillimes,_that.returnWindowDays,_that.deliveryDays,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Shop implements Shop {
  const _Shop({required this.sellerId, required this.name, this.description, this.logoUrl, this.coverUrl,  List<String> categories = const <String>[],  List<ItemCondition> conditions = const <ItemCondition>[], this.contactPhone, this.governorate, this.city, this.defaultDeliveryFeeMillimes = 7000,  Map<Governorate, int> deliveryFees = const <Governorate, int>{}, this.deliveryPolicy, this.returnPolicy, this.exchangePolicy, this.freeDeliveryFromMillimes, this.returnWindowDays = 7, this.deliveryDays, this.createdAt}): _categories = categories,_conditions = conditions,_deliveryFees = deliveryFees;
  factory _Shop.fromJson(Map<String, dynamic> json) => _$ShopFromJson(json);

@override final  String sellerId;
@override final  String name;
@override final  String? description;
@override final  String? logoUrl;
@override final  String? coverUrl;
 final  List<String> _categories;
@override@JsonKey() List<String> get categories {
  if (_categories is EqualUnmodifiableListView) return _categories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_categories);
}

/// New, used or both; empty when the seller has not said.
 final  List<ItemCondition> _conditions;
/// New, used or both; empty when the seller has not said.
@override@JsonKey() List<ItemCondition> get conditions {
  if (_conditions is EqualUnmodifiableListView) return _conditions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_conditions);
}

/// `+216XXXXXXXX`, shown to buyers on the shop page.
@override final  String? contactPhone;
@override final  Governorate? governorate;
@override final  String? city;
/// Fee for governorates not listed in [deliveryFees].
@override@JsonKey() final  int defaultDeliveryFeeMillimes;
 final  Map<Governorate, int> _deliveryFees;
@override@JsonKey() Map<Governorate, int> get deliveryFees {
  if (_deliveryFees is EqualUnmodifiableMapView) return _deliveryFees;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_deliveryFees);
}

@override final  String? deliveryPolicy;
@override final  String? returnPolicy;
@override final  String? exchangePolicy;
/// Delivery is free when the order's products reach this amount
/// (scope 2.16); null means never free.
@override final  int? freeDeliveryFromMillimes;
/// Days after delivery a buyer can report a problem or ask for a return
/// (P2-06); 0 = no returns.
@override@JsonKey() final  int returnWindowDays;
/// Usual days from the order to the buyer's door (scope 2.2), shown in
/// the shop and the live room; null when the seller has not said.
@override final  int? deliveryDays;
/// When the shop was made; set by the server. Shops made in the last
/// [newShopDays] days show as new sellers on the home page (P3-02).
@override final  DateTime? createdAt;

/// Create a copy of Shop
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ShopCopyWith<_Shop> get copyWith => __$ShopCopyWithImpl<_Shop>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ShopToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Shop&&(identical(other.sellerId, sellerId) || other.sellerId == sellerId)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.logoUrl, logoUrl) || other.logoUrl == logoUrl)&&(identical(other.coverUrl, coverUrl) || other.coverUrl == coverUrl)&&const DeepCollectionEquality().equals(other.categories, _categories)&&const DeepCollectionEquality().equals(other.conditions, _conditions)&&(identical(other.contactPhone, contactPhone) || other.contactPhone == contactPhone)&&(identical(other.governorate, governorate) || other.governorate == governorate)&&(identical(other.city, city) || other.city == city)&&(identical(other.defaultDeliveryFeeMillimes, defaultDeliveryFeeMillimes) || other.defaultDeliveryFeeMillimes == defaultDeliveryFeeMillimes)&&const DeepCollectionEquality().equals(other.deliveryFees, _deliveryFees)&&(identical(other.deliveryPolicy, deliveryPolicy) || other.deliveryPolicy == deliveryPolicy)&&(identical(other.returnPolicy, returnPolicy) || other.returnPolicy == returnPolicy)&&(identical(other.exchangePolicy, exchangePolicy) || other.exchangePolicy == exchangePolicy)&&(identical(other.freeDeliveryFromMillimes, freeDeliveryFromMillimes) || other.freeDeliveryFromMillimes == freeDeliveryFromMillimes)&&(identical(other.returnWindowDays, returnWindowDays) || other.returnWindowDays == returnWindowDays)&&(identical(other.deliveryDays, deliveryDays) || other.deliveryDays == deliveryDays)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,sellerId,name,description,logoUrl,coverUrl,const DeepCollectionEquality().hash(_categories),const DeepCollectionEquality().hash(_conditions),contactPhone,governorate,city,defaultDeliveryFeeMillimes,const DeepCollectionEquality().hash(_deliveryFees),deliveryPolicy,returnPolicy,exchangePolicy,freeDeliveryFromMillimes,returnWindowDays,deliveryDays,createdAt]);
}

@override
String toString() {
    return 'Shop(sellerId: $sellerId, name: $name, description: $description, logoUrl: $logoUrl, coverUrl: $coverUrl, categories: $categories, conditions: $conditions, contactPhone: $contactPhone, governorate: $governorate, city: $city, defaultDeliveryFeeMillimes: $defaultDeliveryFeeMillimes, deliveryFees: $deliveryFees, deliveryPolicy: $deliveryPolicy, returnPolicy: $returnPolicy, exchangePolicy: $exchangePolicy, freeDeliveryFromMillimes: $freeDeliveryFromMillimes, returnWindowDays: $returnWindowDays, deliveryDays: $deliveryDays, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$ShopCopyWith<$Res> implements $ShopCopyWith<$Res> {
  factory _$ShopCopyWith(_Shop value, $Res Function(_Shop) _then) = __$ShopCopyWithImpl;
@override @useResult
$Res call({
 String sellerId, String name, String? description, String? logoUrl, String? coverUrl, List<String> categories, List<ItemCondition> conditions, String? contactPhone, Governorate? governorate, String? city, int defaultDeliveryFeeMillimes, Map<Governorate, int> deliveryFees, String? deliveryPolicy, String? returnPolicy, String? exchangePolicy, int? freeDeliveryFromMillimes, int returnWindowDays, int? deliveryDays, DateTime? createdAt
});




}
/// @nodoc
class __$ShopCopyWithImpl<$Res>
    implements _$ShopCopyWith<$Res> {
  __$ShopCopyWithImpl(this._self, this._then);

  final _Shop _self;
  final $Res Function(_Shop) _then;

/// Create a copy of Shop
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sellerId = null,Object? name = null,Object? description = freezed,Object? logoUrl = freezed,Object? coverUrl = freezed,Object? categories = null,Object? conditions = null,Object? contactPhone = freezed,Object? governorate = freezed,Object? city = freezed,Object? defaultDeliveryFeeMillimes = null,Object? deliveryFees = null,Object? deliveryPolicy = freezed,Object? returnPolicy = freezed,Object? exchangePolicy = freezed,Object? freeDeliveryFromMillimes = freezed,Object? returnWindowDays = null,Object? deliveryDays = freezed,Object? createdAt = freezed,}) {
  return _then(_Shop(
sellerId: null == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,logoUrl: freezed == logoUrl ? _self.logoUrl : logoUrl // ignore: cast_nullable_to_non_nullable
as String?,coverUrl: freezed == coverUrl ? _self.coverUrl : coverUrl // ignore: cast_nullable_to_non_nullable
as String?,categories: null == categories ? _self._categories : categories // ignore: cast_nullable_to_non_nullable
as List<String>,conditions: null == conditions ? _self._conditions : conditions // ignore: cast_nullable_to_non_nullable
as List<ItemCondition>,contactPhone: freezed == contactPhone ? _self.contactPhone : contactPhone // ignore: cast_nullable_to_non_nullable
as String?,governorate: freezed == governorate ? _self.governorate : governorate // ignore: cast_nullable_to_non_nullable
as Governorate?,city: freezed == city ? _self.city : city // ignore: cast_nullable_to_non_nullable
as String?,defaultDeliveryFeeMillimes: null == defaultDeliveryFeeMillimes ? _self.defaultDeliveryFeeMillimes : defaultDeliveryFeeMillimes // ignore: cast_nullable_to_non_nullable
as int,deliveryFees: null == deliveryFees ? _self._deliveryFees : deliveryFees // ignore: cast_nullable_to_non_nullable
as Map<Governorate, int>,deliveryPolicy: freezed == deliveryPolicy ? _self.deliveryPolicy : deliveryPolicy // ignore: cast_nullable_to_non_nullable
as String?,returnPolicy: freezed == returnPolicy ? _self.returnPolicy : returnPolicy // ignore: cast_nullable_to_non_nullable
as String?,exchangePolicy: freezed == exchangePolicy ? _self.exchangePolicy : exchangePolicy // ignore: cast_nullable_to_non_nullable
as String?,freeDeliveryFromMillimes: freezed == freeDeliveryFromMillimes ? _self.freeDeliveryFromMillimes : freeDeliveryFromMillimes // ignore: cast_nullable_to_non_nullable
as int?,returnWindowDays: null == returnWindowDays ? _self.returnWindowDays : returnWindowDays // ignore: cast_nullable_to_non_nullable
as int,deliveryDays: freezed == deliveryDays ? _self.deliveryDays : deliveryDays // ignore: cast_nullable_to_non_nullable
as int?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
