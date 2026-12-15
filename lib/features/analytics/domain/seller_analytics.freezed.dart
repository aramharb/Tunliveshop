// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'seller_analytics.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Ranked {

 String get key; String get label; int get valueMillimes; int get count;/// For a live: its buyers per peak viewer, 0 to 1 (P3-11).
 double? get conversion;
/// Create a copy of Ranked
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RankedCopyWith<Ranked> get copyWith => _$RankedCopyWithImpl<Ranked>(this as Ranked, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Ranked;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Ranked&&(identical(other.key, _this.key) || other.key == _this.key)&&(identical(other.label, _this.label) || other.label == _this.label)&&(identical(other.valueMillimes, _this.valueMillimes) || other.valueMillimes == _this.valueMillimes)&&(identical(other.count, _this.count) || other.count == _this.count)&&(identical(other.conversion, _this.conversion) || other.conversion == _this.conversion));
}


@override
int get hashCode {
  final _this = this as Ranked;
  return Object.hash(runtimeType,_this.key,_this.label,_this.valueMillimes,_this.count,_this.conversion);
}

@override
String toString() {
  final _this = this as Ranked;
  return 'Ranked(key: ${_this.key}, label: ${_this.label}, valueMillimes: ${_this.valueMillimes}, count: ${_this.count}, conversion: ${_this.conversion})';
}


}

/// @nodoc
abstract mixin class $RankedCopyWith<$Res>  {
  factory $RankedCopyWith(Ranked value, $Res Function(Ranked) _then) = _$RankedCopyWithImpl;
@useResult
$Res call({
 String key, String label, int valueMillimes, int count, double? conversion
});




}
/// @nodoc
class _$RankedCopyWithImpl<$Res>
    implements $RankedCopyWith<$Res> {
  _$RankedCopyWithImpl(this._self, this._then);

  final Ranked _self;
  final $Res Function(Ranked) _then;

/// Create a copy of Ranked
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? key = null,Object? label = null,Object? valueMillimes = null,Object? count = null,Object? conversion = freezed,}) {
  return _then(Ranked(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,valueMillimes: null == valueMillimes ? _self.valueMillimes : valueMillimes // ignore: cast_nullable_to_non_nullable
as int,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,conversion: freezed == conversion ? _self.conversion : conversion // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [Ranked].
extension RankedPatterns on Ranked {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Ranked value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Ranked() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Ranked value)  $default,){
final _that = this;
switch (_that) {
case _Ranked():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Ranked value)?  $default,){
final _that = this;
switch (_that) {
case _Ranked() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String key,  String label,  int valueMillimes,  int count,  double? conversion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Ranked() when $default != null:
return $default(_that.key,_that.label,_that.valueMillimes,_that.count,_that.conversion);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String key,  String label,  int valueMillimes,  int count,  double? conversion)  $default,) {final _that = this;
switch (_that) {
case _Ranked():
return $default(_that.key,_that.label,_that.valueMillimes,_that.count,_that.conversion);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String key,  String label,  int valueMillimes,  int count,  double? conversion)?  $default,) {final _that = this;
switch (_that) {
case _Ranked() when $default != null:
return $default(_that.key,_that.label,_that.valueMillimes,_that.count,_that.conversion);case _:
  return null;

}
}

}

/// @nodoc


class _Ranked implements Ranked {
  const _Ranked({required this.key, required this.label, required this.valueMillimes, required this.count, this.conversion});
  

@override final  String key;
@override final  String label;
@override final  int valueMillimes;
@override final  int count;
/// For a live: its buyers per peak viewer, 0 to 1 (P3-11).
@override final  double? conversion;

/// Create a copy of Ranked
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RankedCopyWith<_Ranked> get copyWith => __$RankedCopyWithImpl<_Ranked>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Ranked&&(identical(other.key, key) || other.key == key)&&(identical(other.label, label) || other.label == label)&&(identical(other.valueMillimes, valueMillimes) || other.valueMillimes == valueMillimes)&&(identical(other.count, count) || other.count == count)&&(identical(other.conversion, conversion) || other.conversion == conversion));
}


@override
int get hashCode {
    return Object.hash(runtimeType,key,label,valueMillimes,count,conversion);
}

@override
String toString() {
    return 'Ranked(key: $key, label: $label, valueMillimes: $valueMillimes, count: $count, conversion: $conversion)';
}


}

/// @nodoc
abstract mixin class _$RankedCopyWith<$Res> implements $RankedCopyWith<$Res> {
  factory _$RankedCopyWith(_Ranked value, $Res Function(_Ranked) _then) = __$RankedCopyWithImpl;
@override @useResult
$Res call({
 String key, String label, int valueMillimes, int count, double? conversion
});




}
/// @nodoc
class __$RankedCopyWithImpl<$Res>
    implements _$RankedCopyWith<$Res> {
  __$RankedCopyWithImpl(this._self, this._then);

  final _Ranked _self;
  final $Res Function(_Ranked) _then;

/// Create a copy of Ranked
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? key = null,Object? label = null,Object? valueMillimes = null,Object? count = null,Object? conversion = freezed,}) {
  return _then(_Ranked(
key: null == key ? _self.key : key // ignore: cast_nullable_to_non_nullable
as String,label: null == label ? _self.label : label // ignore: cast_nullable_to_non_nullable
as String,valueMillimes: null == valueMillimes ? _self.valueMillimes : valueMillimes // ignore: cast_nullable_to_non_nullable
as int,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,conversion: freezed == conversion ? _self.conversion : conversion // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

/// @nodoc
mixin _$SellerAnalytics {

 int get orderCount;/// Value of orders that went ahead (confirmed or later, not lost).
 int get salesMillimes; int get completedOrders; int get productsSold; int? get averageOrderMillimes; int? get averageAuctionMillimes; double? get confirmationRate; double? get deliverySuccessRate; double? get cancellationRate; double? get refusalRate; double? get returnRate; double? get repeatBuyerRate;/// Best first, at most 5.
 List<Ranked> get topLives; List<Ranked> get topCategories;/// Products by pieces sold, best first, at most 5 (P3-11).
 List<Ranked> get topProducts;/// Buyers per peak viewer over the lives with orders in the range.
 double? get conversionRate;/// People who started following in the range.
 int get newFollowers;
/// Create a copy of SellerAnalytics
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SellerAnalyticsCopyWith<SellerAnalytics> get copyWith => _$SellerAnalyticsCopyWithImpl<SellerAnalytics>(this as SellerAnalytics, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SellerAnalytics;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SellerAnalytics&&(identical(other.orderCount, _this.orderCount) || other.orderCount == _this.orderCount)&&(identical(other.salesMillimes, _this.salesMillimes) || other.salesMillimes == _this.salesMillimes)&&(identical(other.completedOrders, _this.completedOrders) || other.completedOrders == _this.completedOrders)&&(identical(other.productsSold, _this.productsSold) || other.productsSold == _this.productsSold)&&(identical(other.averageOrderMillimes, _this.averageOrderMillimes) || other.averageOrderMillimes == _this.averageOrderMillimes)&&(identical(other.averageAuctionMillimes, _this.averageAuctionMillimes) || other.averageAuctionMillimes == _this.averageAuctionMillimes)&&(identical(other.confirmationRate, _this.confirmationRate) || other.confirmationRate == _this.confirmationRate)&&(identical(other.deliverySuccessRate, _this.deliverySuccessRate) || other.deliverySuccessRate == _this.deliverySuccessRate)&&(identical(other.cancellationRate, _this.cancellationRate) || other.cancellationRate == _this.cancellationRate)&&(identical(other.refusalRate, _this.refusalRate) || other.refusalRate == _this.refusalRate)&&(identical(other.returnRate, _this.returnRate) || other.returnRate == _this.returnRate)&&(identical(other.repeatBuyerRate, _this.repeatBuyerRate) || other.repeatBuyerRate == _this.repeatBuyerRate)&&const DeepCollectionEquality().equals(other.topLives, _this.topLives)&&const DeepCollectionEquality().equals(other.topCategories, _this.topCategories)&&const DeepCollectionEquality().equals(other.topProducts, _this.topProducts)&&(identical(other.conversionRate, _this.conversionRate) || other.conversionRate == _this.conversionRate)&&(identical(other.newFollowers, _this.newFollowers) || other.newFollowers == _this.newFollowers));
}


@override
int get hashCode {
  final _this = this as SellerAnalytics;
  return Object.hash(runtimeType,_this.orderCount,_this.salesMillimes,_this.completedOrders,_this.productsSold,_this.averageOrderMillimes,_this.averageAuctionMillimes,_this.confirmationRate,_this.deliverySuccessRate,_this.cancellationRate,_this.refusalRate,_this.returnRate,_this.repeatBuyerRate,const DeepCollectionEquality().hash(_this.topLives),const DeepCollectionEquality().hash(_this.topCategories),const DeepCollectionEquality().hash(_this.topProducts),_this.conversionRate,_this.newFollowers);
}

@override
String toString() {
  final _this = this as SellerAnalytics;
  return 'SellerAnalytics(orderCount: ${_this.orderCount}, salesMillimes: ${_this.salesMillimes}, completedOrders: ${_this.completedOrders}, productsSold: ${_this.productsSold}, averageOrderMillimes: ${_this.averageOrderMillimes}, averageAuctionMillimes: ${_this.averageAuctionMillimes}, confirmationRate: ${_this.confirmationRate}, deliverySuccessRate: ${_this.deliverySuccessRate}, cancellationRate: ${_this.cancellationRate}, refusalRate: ${_this.refusalRate}, returnRate: ${_this.returnRate}, repeatBuyerRate: ${_this.repeatBuyerRate}, topLives: ${_this.topLives}, topCategories: ${_this.topCategories}, topProducts: ${_this.topProducts}, conversionRate: ${_this.conversionRate}, newFollowers: ${_this.newFollowers})';
}


}

/// @nodoc
abstract mixin class $SellerAnalyticsCopyWith<$Res>  {
  factory $SellerAnalyticsCopyWith(SellerAnalytics value, $Res Function(SellerAnalytics) _then) = _$SellerAnalyticsCopyWithImpl;
@useResult
$Res call({
 int orderCount, int salesMillimes, int completedOrders, int productsSold, int? averageOrderMillimes, int? averageAuctionMillimes, double? confirmationRate, double? deliverySuccessRate, double? cancellationRate, double? refusalRate, double? returnRate, double? repeatBuyerRate, List<Ranked> topLives, List<Ranked> topCategories, List<Ranked> topProducts, double? conversionRate, int newFollowers
});




}
/// @nodoc
class _$SellerAnalyticsCopyWithImpl<$Res>
    implements $SellerAnalyticsCopyWith<$Res> {
  _$SellerAnalyticsCopyWithImpl(this._self, this._then);

  final SellerAnalytics _self;
  final $Res Function(SellerAnalytics) _then;

/// Create a copy of SellerAnalytics
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? orderCount = null,Object? salesMillimes = null,Object? completedOrders = null,Object? productsSold = null,Object? averageOrderMillimes = freezed,Object? averageAuctionMillimes = freezed,Object? confirmationRate = freezed,Object? deliverySuccessRate = freezed,Object? cancellationRate = freezed,Object? refusalRate = freezed,Object? returnRate = freezed,Object? repeatBuyerRate = freezed,Object? topLives = null,Object? topCategories = null,Object? topProducts = null,Object? conversionRate = freezed,Object? newFollowers = null,}) {
  return _then(SellerAnalytics(
orderCount: null == orderCount ? _self.orderCount : orderCount // ignore: cast_nullable_to_non_nullable
as int,salesMillimes: null == salesMillimes ? _self.salesMillimes : salesMillimes // ignore: cast_nullable_to_non_nullable
as int,completedOrders: null == completedOrders ? _self.completedOrders : completedOrders // ignore: cast_nullable_to_non_nullable
as int,productsSold: null == productsSold ? _self.productsSold : productsSold // ignore: cast_nullable_to_non_nullable
as int,averageOrderMillimes: freezed == averageOrderMillimes ? _self.averageOrderMillimes : averageOrderMillimes // ignore: cast_nullable_to_non_nullable
as int?,averageAuctionMillimes: freezed == averageAuctionMillimes ? _self.averageAuctionMillimes : averageAuctionMillimes // ignore: cast_nullable_to_non_nullable
as int?,confirmationRate: freezed == confirmationRate ? _self.confirmationRate : confirmationRate // ignore: cast_nullable_to_non_nullable
as double?,deliverySuccessRate: freezed == deliverySuccessRate ? _self.deliverySuccessRate : deliverySuccessRate // ignore: cast_nullable_to_non_nullable
as double?,cancellationRate: freezed == cancellationRate ? _self.cancellationRate : cancellationRate // ignore: cast_nullable_to_non_nullable
as double?,refusalRate: freezed == refusalRate ? _self.refusalRate : refusalRate // ignore: cast_nullable_to_non_nullable
as double?,returnRate: freezed == returnRate ? _self.returnRate : returnRate // ignore: cast_nullable_to_non_nullable
as double?,repeatBuyerRate: freezed == repeatBuyerRate ? _self.repeatBuyerRate : repeatBuyerRate // ignore: cast_nullable_to_non_nullable
as double?,topLives: null == topLives ? _self.topLives : topLives // ignore: cast_nullable_to_non_nullable
as List<Ranked>,topCategories: null == topCategories ? _self.topCategories : topCategories // ignore: cast_nullable_to_non_nullable
as List<Ranked>,topProducts: null == topProducts ? _self.topProducts : topProducts // ignore: cast_nullable_to_non_nullable
as List<Ranked>,conversionRate: freezed == conversionRate ? _self.conversionRate : conversionRate // ignore: cast_nullable_to_non_nullable
as double?,newFollowers: null == newFollowers ? _self.newFollowers : newFollowers // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SellerAnalytics].
extension SellerAnalyticsPatterns on SellerAnalytics {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SellerAnalytics value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SellerAnalytics() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SellerAnalytics value)  $default,){
final _that = this;
switch (_that) {
case _SellerAnalytics():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SellerAnalytics value)?  $default,){
final _that = this;
switch (_that) {
case _SellerAnalytics() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int orderCount,  int salesMillimes,  int completedOrders,  int productsSold,  int? averageOrderMillimes,  int? averageAuctionMillimes,  double? confirmationRate,  double? deliverySuccessRate,  double? cancellationRate,  double? refusalRate,  double? returnRate,  double? repeatBuyerRate,  List<Ranked> topLives,  List<Ranked> topCategories,  List<Ranked> topProducts,  double? conversionRate,  int newFollowers)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SellerAnalytics() when $default != null:
return $default(_that.orderCount,_that.salesMillimes,_that.completedOrders,_that.productsSold,_that.averageOrderMillimes,_that.averageAuctionMillimes,_that.confirmationRate,_that.deliverySuccessRate,_that.cancellationRate,_that.refusalRate,_that.returnRate,_that.repeatBuyerRate,_that.topLives,_that.topCategories,_that.topProducts,_that.conversionRate,_that.newFollowers);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int orderCount,  int salesMillimes,  int completedOrders,  int productsSold,  int? averageOrderMillimes,  int? averageAuctionMillimes,  double? confirmationRate,  double? deliverySuccessRate,  double? cancellationRate,  double? refusalRate,  double? returnRate,  double? repeatBuyerRate,  List<Ranked> topLives,  List<Ranked> topCategories,  List<Ranked> topProducts,  double? conversionRate,  int newFollowers)  $default,) {final _that = this;
switch (_that) {
case _SellerAnalytics():
return $default(_that.orderCount,_that.salesMillimes,_that.completedOrders,_that.productsSold,_that.averageOrderMillimes,_that.averageAuctionMillimes,_that.confirmationRate,_that.deliverySuccessRate,_that.cancellationRate,_that.refusalRate,_that.returnRate,_that.repeatBuyerRate,_that.topLives,_that.topCategories,_that.topProducts,_that.conversionRate,_that.newFollowers);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int orderCount,  int salesMillimes,  int completedOrders,  int productsSold,  int? averageOrderMillimes,  int? averageAuctionMillimes,  double? confirmationRate,  double? deliverySuccessRate,  double? cancellationRate,  double? refusalRate,  double? returnRate,  double? repeatBuyerRate,  List<Ranked> topLives,  List<Ranked> topCategories,  List<Ranked> topProducts,  double? conversionRate,  int newFollowers)?  $default,) {final _that = this;
switch (_that) {
case _SellerAnalytics() when $default != null:
return $default(_that.orderCount,_that.salesMillimes,_that.completedOrders,_that.productsSold,_that.averageOrderMillimes,_that.averageAuctionMillimes,_that.confirmationRate,_that.deliverySuccessRate,_that.cancellationRate,_that.refusalRate,_that.returnRate,_that.repeatBuyerRate,_that.topLives,_that.topCategories,_that.topProducts,_that.conversionRate,_that.newFollowers);case _:
  return null;

}
}

}

/// @nodoc


class _SellerAnalytics implements SellerAnalytics {
  const _SellerAnalytics({required this.orderCount, required this.salesMillimes, required this.completedOrders, required this.productsSold, required this.averageOrderMillimes, required this.averageAuctionMillimes, required this.confirmationRate, required this.deliverySuccessRate, required this.cancellationRate, required this.refusalRate, required this.returnRate, required this.repeatBuyerRate, required  List<Ranked> topLives, required  List<Ranked> topCategories,  List<Ranked> topProducts = const <Ranked>[], this.conversionRate, this.newFollowers = 0}): _topLives = topLives,_topCategories = topCategories,_topProducts = topProducts;
  

@override final  int orderCount;
/// Value of orders that went ahead (confirmed or later, not lost).
@override final  int salesMillimes;
@override final  int completedOrders;
@override final  int productsSold;
@override final  int? averageOrderMillimes;
@override final  int? averageAuctionMillimes;
@override final  double? confirmationRate;
@override final  double? deliverySuccessRate;
@override final  double? cancellationRate;
@override final  double? refusalRate;
@override final  double? returnRate;
@override final  double? repeatBuyerRate;
/// Best first, at most 5.
 final  List<Ranked> _topLives;
/// Best first, at most 5.
@override List<Ranked> get topLives {
  if (_topLives is EqualUnmodifiableListView) return _topLives;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_topLives);
}

 final  List<Ranked> _topCategories;
@override List<Ranked> get topCategories {
  if (_topCategories is EqualUnmodifiableListView) return _topCategories;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_topCategories);
}

/// Products by pieces sold, best first, at most 5 (P3-11).
 final  List<Ranked> _topProducts;
/// Products by pieces sold, best first, at most 5 (P3-11).
@override@JsonKey() List<Ranked> get topProducts {
  if (_topProducts is EqualUnmodifiableListView) return _topProducts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_topProducts);
}

/// Buyers per peak viewer over the lives with orders in the range.
@override final  double? conversionRate;
/// People who started following in the range.
@override@JsonKey() final  int newFollowers;

/// Create a copy of SellerAnalytics
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SellerAnalyticsCopyWith<_SellerAnalytics> get copyWith => __$SellerAnalyticsCopyWithImpl<_SellerAnalytics>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SellerAnalytics&&(identical(other.orderCount, orderCount) || other.orderCount == orderCount)&&(identical(other.salesMillimes, salesMillimes) || other.salesMillimes == salesMillimes)&&(identical(other.completedOrders, completedOrders) || other.completedOrders == completedOrders)&&(identical(other.productsSold, productsSold) || other.productsSold == productsSold)&&(identical(other.averageOrderMillimes, averageOrderMillimes) || other.averageOrderMillimes == averageOrderMillimes)&&(identical(other.averageAuctionMillimes, averageAuctionMillimes) || other.averageAuctionMillimes == averageAuctionMillimes)&&(identical(other.confirmationRate, confirmationRate) || other.confirmationRate == confirmationRate)&&(identical(other.deliverySuccessRate, deliverySuccessRate) || other.deliverySuccessRate == deliverySuccessRate)&&(identical(other.cancellationRate, cancellationRate) || other.cancellationRate == cancellationRate)&&(identical(other.refusalRate, refusalRate) || other.refusalRate == refusalRate)&&(identical(other.returnRate, returnRate) || other.returnRate == returnRate)&&(identical(other.repeatBuyerRate, repeatBuyerRate) || other.repeatBuyerRate == repeatBuyerRate)&&const DeepCollectionEquality().equals(other.topLives, _topLives)&&const DeepCollectionEquality().equals(other.topCategories, _topCategories)&&const DeepCollectionEquality().equals(other.topProducts, _topProducts)&&(identical(other.conversionRate, conversionRate) || other.conversionRate == conversionRate)&&(identical(other.newFollowers, newFollowers) || other.newFollowers == newFollowers));
}


@override
int get hashCode {
    return Object.hash(runtimeType,orderCount,salesMillimes,completedOrders,productsSold,averageOrderMillimes,averageAuctionMillimes,confirmationRate,deliverySuccessRate,cancellationRate,refusalRate,returnRate,repeatBuyerRate,const DeepCollectionEquality().hash(_topLives),const DeepCollectionEquality().hash(_topCategories),const DeepCollectionEquality().hash(_topProducts),conversionRate,newFollowers);
}

@override
String toString() {
    return 'SellerAnalytics(orderCount: $orderCount, salesMillimes: $salesMillimes, completedOrders: $completedOrders, productsSold: $productsSold, averageOrderMillimes: $averageOrderMillimes, averageAuctionMillimes: $averageAuctionMillimes, confirmationRate: $confirmationRate, deliverySuccessRate: $deliverySuccessRate, cancellationRate: $cancellationRate, refusalRate: $refusalRate, returnRate: $returnRate, repeatBuyerRate: $repeatBuyerRate, topLives: $topLives, topCategories: $topCategories, topProducts: $topProducts, conversionRate: $conversionRate, newFollowers: $newFollowers)';
}


}

/// @nodoc
abstract mixin class _$SellerAnalyticsCopyWith<$Res> implements $SellerAnalyticsCopyWith<$Res> {
  factory _$SellerAnalyticsCopyWith(_SellerAnalytics value, $Res Function(_SellerAnalytics) _then) = __$SellerAnalyticsCopyWithImpl;
@override @useResult
$Res call({
 int orderCount, int salesMillimes, int completedOrders, int productsSold, int? averageOrderMillimes, int? averageAuctionMillimes, double? confirmationRate, double? deliverySuccessRate, double? cancellationRate, double? refusalRate, double? returnRate, double? repeatBuyerRate, List<Ranked> topLives, List<Ranked> topCategories, List<Ranked> topProducts, double? conversionRate, int newFollowers
});




}
/// @nodoc
class __$SellerAnalyticsCopyWithImpl<$Res>
    implements _$SellerAnalyticsCopyWith<$Res> {
  __$SellerAnalyticsCopyWithImpl(this._self, this._then);

  final _SellerAnalytics _self;
  final $Res Function(_SellerAnalytics) _then;

/// Create a copy of SellerAnalytics
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? orderCount = null,Object? salesMillimes = null,Object? completedOrders = null,Object? productsSold = null,Object? averageOrderMillimes = freezed,Object? averageAuctionMillimes = freezed,Object? confirmationRate = freezed,Object? deliverySuccessRate = freezed,Object? cancellationRate = freezed,Object? refusalRate = freezed,Object? returnRate = freezed,Object? repeatBuyerRate = freezed,Object? topLives = null,Object? topCategories = null,Object? topProducts = null,Object? conversionRate = freezed,Object? newFollowers = null,}) {
  return _then(_SellerAnalytics(
orderCount: null == orderCount ? _self.orderCount : orderCount // ignore: cast_nullable_to_non_nullable
as int,salesMillimes: null == salesMillimes ? _self.salesMillimes : salesMillimes // ignore: cast_nullable_to_non_nullable
as int,completedOrders: null == completedOrders ? _self.completedOrders : completedOrders // ignore: cast_nullable_to_non_nullable
as int,productsSold: null == productsSold ? _self.productsSold : productsSold // ignore: cast_nullable_to_non_nullable
as int,averageOrderMillimes: freezed == averageOrderMillimes ? _self.averageOrderMillimes : averageOrderMillimes // ignore: cast_nullable_to_non_nullable
as int?,averageAuctionMillimes: freezed == averageAuctionMillimes ? _self.averageAuctionMillimes : averageAuctionMillimes // ignore: cast_nullable_to_non_nullable
as int?,confirmationRate: freezed == confirmationRate ? _self.confirmationRate : confirmationRate // ignore: cast_nullable_to_non_nullable
as double?,deliverySuccessRate: freezed == deliverySuccessRate ? _self.deliverySuccessRate : deliverySuccessRate // ignore: cast_nullable_to_non_nullable
as double?,cancellationRate: freezed == cancellationRate ? _self.cancellationRate : cancellationRate // ignore: cast_nullable_to_non_nullable
as double?,refusalRate: freezed == refusalRate ? _self.refusalRate : refusalRate // ignore: cast_nullable_to_non_nullable
as double?,returnRate: freezed == returnRate ? _self.returnRate : returnRate // ignore: cast_nullable_to_non_nullable
as double?,repeatBuyerRate: freezed == repeatBuyerRate ? _self.repeatBuyerRate : repeatBuyerRate // ignore: cast_nullable_to_non_nullable
as double?,topLives: null == topLives ? _self._topLives : topLives // ignore: cast_nullable_to_non_nullable
as List<Ranked>,topCategories: null == topCategories ? _self._topCategories : topCategories // ignore: cast_nullable_to_non_nullable
as List<Ranked>,topProducts: null == topProducts ? _self._topProducts : topProducts // ignore: cast_nullable_to_non_nullable
as List<Ranked>,conversionRate: freezed == conversionRate ? _self.conversionRate : conversionRate // ignore: cast_nullable_to_non_nullable
as double?,newFollowers: null == newFollowers ? _self.newFollowers : newFollowers // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
