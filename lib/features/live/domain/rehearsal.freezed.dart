// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'rehearsal.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$RehearsalSale {

 String get itemId; int get buyer; int get priceMillimes; bool get fromAuction;
/// Create a copy of RehearsalSale
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RehearsalSaleCopyWith<RehearsalSale> get copyWith => _$RehearsalSaleCopyWithImpl<RehearsalSale>(this as RehearsalSale, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RehearsalSale;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RehearsalSale&&(identical(other.itemId, _this.itemId) || other.itemId == _this.itemId)&&(identical(other.buyer, _this.buyer) || other.buyer == _this.buyer)&&(identical(other.priceMillimes, _this.priceMillimes) || other.priceMillimes == _this.priceMillimes)&&(identical(other.fromAuction, _this.fromAuction) || other.fromAuction == _this.fromAuction));
}


@override
int get hashCode {
  final _this = this as RehearsalSale;
  return Object.hash(runtimeType,_this.itemId,_this.buyer,_this.priceMillimes,_this.fromAuction);
}

@override
String toString() {
  final _this = this as RehearsalSale;
  return 'RehearsalSale(itemId: ${_this.itemId}, buyer: ${_this.buyer}, priceMillimes: ${_this.priceMillimes}, fromAuction: ${_this.fromAuction})';
}


}

/// @nodoc
abstract mixin class $RehearsalSaleCopyWith<$Res>  {
  factory $RehearsalSaleCopyWith(RehearsalSale value, $Res Function(RehearsalSale) _then) = _$RehearsalSaleCopyWithImpl;
@useResult
$Res call({
 String itemId, int buyer, int priceMillimes, bool fromAuction
});




}
/// @nodoc
class _$RehearsalSaleCopyWithImpl<$Res>
    implements $RehearsalSaleCopyWith<$Res> {
  _$RehearsalSaleCopyWithImpl(this._self, this._then);

  final RehearsalSale _self;
  final $Res Function(RehearsalSale) _then;

/// Create a copy of RehearsalSale
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? itemId = null,Object? buyer = null,Object? priceMillimes = null,Object? fromAuction = null,}) {
  return _then(RehearsalSale(
itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,buyer: null == buyer ? _self.buyer : buyer // ignore: cast_nullable_to_non_nullable
as int,priceMillimes: null == priceMillimes ? _self.priceMillimes : priceMillimes // ignore: cast_nullable_to_non_nullable
as int,fromAuction: null == fromAuction ? _self.fromAuction : fromAuction // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [RehearsalSale].
extension RehearsalSalePatterns on RehearsalSale {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RehearsalSale value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RehearsalSale() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RehearsalSale value)  $default,){
final _that = this;
switch (_that) {
case _RehearsalSale():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RehearsalSale value)?  $default,){
final _that = this;
switch (_that) {
case _RehearsalSale() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String itemId,  int buyer,  int priceMillimes,  bool fromAuction)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RehearsalSale() when $default != null:
return $default(_that.itemId,_that.buyer,_that.priceMillimes,_that.fromAuction);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String itemId,  int buyer,  int priceMillimes,  bool fromAuction)  $default,) {final _that = this;
switch (_that) {
case _RehearsalSale():
return $default(_that.itemId,_that.buyer,_that.priceMillimes,_that.fromAuction);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String itemId,  int buyer,  int priceMillimes,  bool fromAuction)?  $default,) {final _that = this;
switch (_that) {
case _RehearsalSale() when $default != null:
return $default(_that.itemId,_that.buyer,_that.priceMillimes,_that.fromAuction);case _:
  return null;

}
}

}

/// @nodoc


class _RehearsalSale implements RehearsalSale {
  const _RehearsalSale({required this.itemId, required this.buyer, required this.priceMillimes, this.fromAuction = false});
  

@override final  String itemId;
@override final  int buyer;
@override final  int priceMillimes;
@override@JsonKey() final  bool fromAuction;

/// Create a copy of RehearsalSale
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RehearsalSaleCopyWith<_RehearsalSale> get copyWith => __$RehearsalSaleCopyWithImpl<_RehearsalSale>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RehearsalSale&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.buyer, buyer) || other.buyer == buyer)&&(identical(other.priceMillimes, priceMillimes) || other.priceMillimes == priceMillimes)&&(identical(other.fromAuction, fromAuction) || other.fromAuction == fromAuction));
}


@override
int get hashCode {
    return Object.hash(runtimeType,itemId,buyer,priceMillimes,fromAuction);
}

@override
String toString() {
    return 'RehearsalSale(itemId: $itemId, buyer: $buyer, priceMillimes: $priceMillimes, fromAuction: $fromAuction)';
}


}

/// @nodoc
abstract mixin class _$RehearsalSaleCopyWith<$Res> implements $RehearsalSaleCopyWith<$Res> {
  factory _$RehearsalSaleCopyWith(_RehearsalSale value, $Res Function(_RehearsalSale) _then) = __$RehearsalSaleCopyWithImpl;
@override @useResult
$Res call({
 String itemId, int buyer, int priceMillimes, bool fromAuction
});




}
/// @nodoc
class __$RehearsalSaleCopyWithImpl<$Res>
    implements _$RehearsalSaleCopyWith<$Res> {
  __$RehearsalSaleCopyWithImpl(this._self, this._then);

  final _RehearsalSale _self;
  final $Res Function(_RehearsalSale) _then;

/// Create a copy of RehearsalSale
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? itemId = null,Object? buyer = null,Object? priceMillimes = null,Object? fromAuction = null,}) {
  return _then(_RehearsalSale(
itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,buyer: null == buyer ? _self.buyer : buyer // ignore: cast_nullable_to_non_nullable
as int,priceMillimes: null == priceMillimes ? _self.priceMillimes : priceMillimes // ignore: cast_nullable_to_non_nullable
as int,fromAuction: null == fromAuction ? _self.fromAuction : fromAuction // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$RehearsalState {

 List<SellerItem> get items; Map<String, int> get stock; String? get pinnedItemId; Auction? get auction; List<RehearsalSale> get sales; int get testBuyers;
/// Create a copy of RehearsalState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RehearsalStateCopyWith<RehearsalState> get copyWith => _$RehearsalStateCopyWithImpl<RehearsalState>(this as RehearsalState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as RehearsalState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RehearsalState&&const DeepCollectionEquality().equals(other.items, _this.items)&&const DeepCollectionEquality().equals(other.stock, _this.stock)&&(identical(other.pinnedItemId, _this.pinnedItemId) || other.pinnedItemId == _this.pinnedItemId)&&(identical(other.auction, _this.auction) || other.auction == _this.auction)&&const DeepCollectionEquality().equals(other.sales, _this.sales)&&(identical(other.testBuyers, _this.testBuyers) || other.testBuyers == _this.testBuyers));
}


@override
int get hashCode {
  final _this = this as RehearsalState;
  return Object.hash(runtimeType,const DeepCollectionEquality().hash(_this.items),const DeepCollectionEquality().hash(_this.stock),_this.pinnedItemId,_this.auction,const DeepCollectionEquality().hash(_this.sales),_this.testBuyers);
}

@override
String toString() {
  final _this = this as RehearsalState;
  return 'RehearsalState(items: ${_this.items}, stock: ${_this.stock}, pinnedItemId: ${_this.pinnedItemId}, auction: ${_this.auction}, sales: ${_this.sales}, testBuyers: ${_this.testBuyers})';
}


}

/// @nodoc
abstract mixin class $RehearsalStateCopyWith<$Res>  {
  factory $RehearsalStateCopyWith(RehearsalState value, $Res Function(RehearsalState) _then) = _$RehearsalStateCopyWithImpl;
@useResult
$Res call({
 List<SellerItem> items, Map<String, int> stock, String? pinnedItemId, Auction? auction, List<RehearsalSale> sales, int testBuyers
});


$AuctionCopyWith<$Res>? get auction;

}
/// @nodoc
class _$RehearsalStateCopyWithImpl<$Res>
    implements $RehearsalStateCopyWith<$Res> {
  _$RehearsalStateCopyWithImpl(this._self, this._then);

  final RehearsalState _self;
  final $Res Function(RehearsalState) _then;

/// Create a copy of RehearsalState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? items = null,Object? stock = null,Object? pinnedItemId = freezed,Object? auction = freezed,Object? sales = null,Object? testBuyers = null,}) {
  return _then(RehearsalState(
items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as List<SellerItem>,stock: null == stock ? _self.stock : stock // ignore: cast_nullable_to_non_nullable
as Map<String, int>,pinnedItemId: freezed == pinnedItemId ? _self.pinnedItemId : pinnedItemId // ignore: cast_nullable_to_non_nullable
as String?,auction: freezed == auction ? _self.auction : auction // ignore: cast_nullable_to_non_nullable
as Auction?,sales: null == sales ? _self.sales : sales // ignore: cast_nullable_to_non_nullable
as List<RehearsalSale>,testBuyers: null == testBuyers ? _self.testBuyers : testBuyers // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of RehearsalState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuctionCopyWith<$Res>? get auction {
    if (_self.auction == null) {
    return null;
  }

  return $AuctionCopyWith<$Res>(_self.auction!, (value) {
    return _then(_self.copyWith(auction: value));
  });
}
}


/// Adds pattern-matching-related methods to [RehearsalState].
extension RehearsalStatePatterns on RehearsalState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RehearsalState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RehearsalState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RehearsalState value)  $default,){
final _that = this;
switch (_that) {
case _RehearsalState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RehearsalState value)?  $default,){
final _that = this;
switch (_that) {
case _RehearsalState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( List<SellerItem> items,  Map<String, int> stock,  String? pinnedItemId,  Auction? auction,  List<RehearsalSale> sales,  int testBuyers)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RehearsalState() when $default != null:
return $default(_that.items,_that.stock,_that.pinnedItemId,_that.auction,_that.sales,_that.testBuyers);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( List<SellerItem> items,  Map<String, int> stock,  String? pinnedItemId,  Auction? auction,  List<RehearsalSale> sales,  int testBuyers)  $default,) {final _that = this;
switch (_that) {
case _RehearsalState():
return $default(_that.items,_that.stock,_that.pinnedItemId,_that.auction,_that.sales,_that.testBuyers);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( List<SellerItem> items,  Map<String, int> stock,  String? pinnedItemId,  Auction? auction,  List<RehearsalSale> sales,  int testBuyers)?  $default,) {final _that = this;
switch (_that) {
case _RehearsalState() when $default != null:
return $default(_that.items,_that.stock,_that.pinnedItemId,_that.auction,_that.sales,_that.testBuyers);case _:
  return null;

}
}

}

/// @nodoc


class _RehearsalState implements RehearsalState {
  const _RehearsalState({required  List<SellerItem> items, required  Map<String, int> stock, this.pinnedItemId, this.auction,  List<RehearsalSale> sales = const <RehearsalSale>[], this.testBuyers = 0}): _items = items,_stock = stock,_sales = sales;
  

 final  List<SellerItem> _items;
@override List<SellerItem> get items {
  if (_items is EqualUnmodifiableListView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_items);
}

 final  Map<String, int> _stock;
@override Map<String, int> get stock {
  if (_stock is EqualUnmodifiableMapView) return _stock;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_stock);
}

@override final  String? pinnedItemId;
@override final  Auction? auction;
 final  List<RehearsalSale> _sales;
@override@JsonKey() List<RehearsalSale> get sales {
  if (_sales is EqualUnmodifiableListView) return _sales;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sales);
}

@override@JsonKey() final  int testBuyers;

/// Create a copy of RehearsalState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RehearsalStateCopyWith<_RehearsalState> get copyWith => __$RehearsalStateCopyWithImpl<_RehearsalState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RehearsalState&&const DeepCollectionEquality().equals(other.items, _items)&&const DeepCollectionEquality().equals(other.stock, _stock)&&(identical(other.pinnedItemId, pinnedItemId) || other.pinnedItemId == pinnedItemId)&&(identical(other.auction, auction) || other.auction == auction)&&const DeepCollectionEquality().equals(other.sales, _sales)&&(identical(other.testBuyers, testBuyers) || other.testBuyers == testBuyers));
}


@override
int get hashCode {
    return Object.hash(runtimeType,const DeepCollectionEquality().hash(_items),const DeepCollectionEquality().hash(_stock),pinnedItemId,auction,const DeepCollectionEquality().hash(_sales),testBuyers);
}

@override
String toString() {
    return 'RehearsalState(items: $items, stock: $stock, pinnedItemId: $pinnedItemId, auction: $auction, sales: $sales, testBuyers: $testBuyers)';
}


}

/// @nodoc
abstract mixin class _$RehearsalStateCopyWith<$Res> implements $RehearsalStateCopyWith<$Res> {
  factory _$RehearsalStateCopyWith(_RehearsalState value, $Res Function(_RehearsalState) _then) = __$RehearsalStateCopyWithImpl;
@override @useResult
$Res call({
 List<SellerItem> items, Map<String, int> stock, String? pinnedItemId, Auction? auction, List<RehearsalSale> sales, int testBuyers
});


@override $AuctionCopyWith<$Res>? get auction;

}
/// @nodoc
class __$RehearsalStateCopyWithImpl<$Res>
    implements _$RehearsalStateCopyWith<$Res> {
  __$RehearsalStateCopyWithImpl(this._self, this._then);

  final _RehearsalState _self;
  final $Res Function(_RehearsalState) _then;

/// Create a copy of RehearsalState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? items = null,Object? stock = null,Object? pinnedItemId = freezed,Object? auction = freezed,Object? sales = null,Object? testBuyers = null,}) {
  return _then(_RehearsalState(
items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as List<SellerItem>,stock: null == stock ? _self._stock : stock // ignore: cast_nullable_to_non_nullable
as Map<String, int>,pinnedItemId: freezed == pinnedItemId ? _self.pinnedItemId : pinnedItemId // ignore: cast_nullable_to_non_nullable
as String?,auction: freezed == auction ? _self.auction : auction // ignore: cast_nullable_to_non_nullable
as Auction?,sales: null == sales ? _self._sales : sales // ignore: cast_nullable_to_non_nullable
as List<RehearsalSale>,testBuyers: null == testBuyers ? _self.testBuyers : testBuyers // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of RehearsalState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuctionCopyWith<$Res>? get auction {
    if (_self.auction == null) {
    return null;
  }

  return $AuctionCopyWith<$Res>(_self.auction!, (value) {
    return _then(_self.copyWith(auction: value));
  });
}
}

// dart format on
