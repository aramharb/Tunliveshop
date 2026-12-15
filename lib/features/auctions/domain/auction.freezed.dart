// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'auction.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Auction {

 String get id; String get liveId; String get itemId; String get sellerId; int get startPriceMillimes; int get minIncrementMillimes; AuctionMode get mode; DateTime get startedAt; DateTime get endsAt; AuctionStatus get status; int? get highestBidMillimes; String? get highestBidderId; int get bidderCount;/// Set when the auction ends with a winner (the winner's reservation).
 String? get winnerPurchaseId;
/// Create a copy of Auction
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuctionCopyWith<Auction> get copyWith => _$AuctionCopyWithImpl<Auction>(this as Auction, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Auction;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Auction&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.liveId, _this.liveId) || other.liveId == _this.liveId)&&(identical(other.itemId, _this.itemId) || other.itemId == _this.itemId)&&(identical(other.sellerId, _this.sellerId) || other.sellerId == _this.sellerId)&&(identical(other.startPriceMillimes, _this.startPriceMillimes) || other.startPriceMillimes == _this.startPriceMillimes)&&(identical(other.minIncrementMillimes, _this.minIncrementMillimes) || other.minIncrementMillimes == _this.minIncrementMillimes)&&(identical(other.mode, _this.mode) || other.mode == _this.mode)&&(identical(other.startedAt, _this.startedAt) || other.startedAt == _this.startedAt)&&(identical(other.endsAt, _this.endsAt) || other.endsAt == _this.endsAt)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.highestBidMillimes, _this.highestBidMillimes) || other.highestBidMillimes == _this.highestBidMillimes)&&(identical(other.highestBidderId, _this.highestBidderId) || other.highestBidderId == _this.highestBidderId)&&(identical(other.bidderCount, _this.bidderCount) || other.bidderCount == _this.bidderCount)&&(identical(other.winnerPurchaseId, _this.winnerPurchaseId) || other.winnerPurchaseId == _this.winnerPurchaseId));
}


@override
int get hashCode {
  final _this = this as Auction;
  return Object.hash(runtimeType,_this.id,_this.liveId,_this.itemId,_this.sellerId,_this.startPriceMillimes,_this.minIncrementMillimes,_this.mode,_this.startedAt,_this.endsAt,_this.status,_this.highestBidMillimes,_this.highestBidderId,_this.bidderCount,_this.winnerPurchaseId);
}

@override
String toString() {
  final _this = this as Auction;
  return 'Auction(id: ${_this.id}, liveId: ${_this.liveId}, itemId: ${_this.itemId}, sellerId: ${_this.sellerId}, startPriceMillimes: ${_this.startPriceMillimes}, minIncrementMillimes: ${_this.minIncrementMillimes}, mode: ${_this.mode}, startedAt: ${_this.startedAt}, endsAt: ${_this.endsAt}, status: ${_this.status}, highestBidMillimes: ${_this.highestBidMillimes}, highestBidderId: ${_this.highestBidderId}, bidderCount: ${_this.bidderCount}, winnerPurchaseId: ${_this.winnerPurchaseId})';
}


}

/// @nodoc
abstract mixin class $AuctionCopyWith<$Res>  {
  factory $AuctionCopyWith(Auction value, $Res Function(Auction) _then) = _$AuctionCopyWithImpl;
@useResult
$Res call({
 String id, String liveId, String itemId, String sellerId, int startPriceMillimes, int minIncrementMillimes, AuctionMode mode, DateTime startedAt, DateTime endsAt, AuctionStatus status, int? highestBidMillimes, String? highestBidderId, int bidderCount, String? winnerPurchaseId
});




}
/// @nodoc
class _$AuctionCopyWithImpl<$Res>
    implements $AuctionCopyWith<$Res> {
  _$AuctionCopyWithImpl(this._self, this._then);

  final Auction _self;
  final $Res Function(Auction) _then;

/// Create a copy of Auction
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? liveId = null,Object? itemId = null,Object? sellerId = null,Object? startPriceMillimes = null,Object? minIncrementMillimes = null,Object? mode = null,Object? startedAt = null,Object? endsAt = null,Object? status = null,Object? highestBidMillimes = freezed,Object? highestBidderId = freezed,Object? bidderCount = null,Object? winnerPurchaseId = freezed,}) {
  return _then(Auction(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,liveId: null == liveId ? _self.liveId : liveId // ignore: cast_nullable_to_non_nullable
as String,itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,sellerId: null == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String,startPriceMillimes: null == startPriceMillimes ? _self.startPriceMillimes : startPriceMillimes // ignore: cast_nullable_to_non_nullable
as int,minIncrementMillimes: null == minIncrementMillimes ? _self.minIncrementMillimes : minIncrementMillimes // ignore: cast_nullable_to_non_nullable
as int,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AuctionMode,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AuctionStatus,highestBidMillimes: freezed == highestBidMillimes ? _self.highestBidMillimes : highestBidMillimes // ignore: cast_nullable_to_non_nullable
as int?,highestBidderId: freezed == highestBidderId ? _self.highestBidderId : highestBidderId // ignore: cast_nullable_to_non_nullable
as String?,bidderCount: null == bidderCount ? _self.bidderCount : bidderCount // ignore: cast_nullable_to_non_nullable
as int,winnerPurchaseId: freezed == winnerPurchaseId ? _self.winnerPurchaseId : winnerPurchaseId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Auction].
extension AuctionPatterns on Auction {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Auction value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Auction() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Auction value)  $default,){
final _that = this;
switch (_that) {
case _Auction():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Auction value)?  $default,){
final _that = this;
switch (_that) {
case _Auction() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String liveId,  String itemId,  String sellerId,  int startPriceMillimes,  int minIncrementMillimes,  AuctionMode mode,  DateTime startedAt,  DateTime endsAt,  AuctionStatus status,  int? highestBidMillimes,  String? highestBidderId,  int bidderCount,  String? winnerPurchaseId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Auction() when $default != null:
return $default(_that.id,_that.liveId,_that.itemId,_that.sellerId,_that.startPriceMillimes,_that.minIncrementMillimes,_that.mode,_that.startedAt,_that.endsAt,_that.status,_that.highestBidMillimes,_that.highestBidderId,_that.bidderCount,_that.winnerPurchaseId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String liveId,  String itemId,  String sellerId,  int startPriceMillimes,  int minIncrementMillimes,  AuctionMode mode,  DateTime startedAt,  DateTime endsAt,  AuctionStatus status,  int? highestBidMillimes,  String? highestBidderId,  int bidderCount,  String? winnerPurchaseId)  $default,) {final _that = this;
switch (_that) {
case _Auction():
return $default(_that.id,_that.liveId,_that.itemId,_that.sellerId,_that.startPriceMillimes,_that.minIncrementMillimes,_that.mode,_that.startedAt,_that.endsAt,_that.status,_that.highestBidMillimes,_that.highestBidderId,_that.bidderCount,_that.winnerPurchaseId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String liveId,  String itemId,  String sellerId,  int startPriceMillimes,  int minIncrementMillimes,  AuctionMode mode,  DateTime startedAt,  DateTime endsAt,  AuctionStatus status,  int? highestBidMillimes,  String? highestBidderId,  int bidderCount,  String? winnerPurchaseId)?  $default,) {final _that = this;
switch (_that) {
case _Auction() when $default != null:
return $default(_that.id,_that.liveId,_that.itemId,_that.sellerId,_that.startPriceMillimes,_that.minIncrementMillimes,_that.mode,_that.startedAt,_that.endsAt,_that.status,_that.highestBidMillimes,_that.highestBidderId,_that.bidderCount,_that.winnerPurchaseId);case _:
  return null;

}
}

}

/// @nodoc


class _Auction implements Auction {
  const _Auction({required this.id, required this.liveId, required this.itemId, required this.sellerId, required this.startPriceMillimes, required this.minIncrementMillimes, required this.mode, required this.startedAt, required this.endsAt, this.status = AuctionStatus.running, this.highestBidMillimes, this.highestBidderId, this.bidderCount = 0, this.winnerPurchaseId});
  

@override final  String id;
@override final  String liveId;
@override final  String itemId;
@override final  String sellerId;
@override final  int startPriceMillimes;
@override final  int minIncrementMillimes;
@override final  AuctionMode mode;
@override final  DateTime startedAt;
@override final  DateTime endsAt;
@override@JsonKey() final  AuctionStatus status;
@override final  int? highestBidMillimes;
@override final  String? highestBidderId;
@override@JsonKey() final  int bidderCount;
/// Set when the auction ends with a winner (the winner's reservation).
@override final  String? winnerPurchaseId;

/// Create a copy of Auction
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AuctionCopyWith<_Auction> get copyWith => __$AuctionCopyWithImpl<_Auction>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Auction&&(identical(other.id, id) || other.id == id)&&(identical(other.liveId, liveId) || other.liveId == liveId)&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.sellerId, sellerId) || other.sellerId == sellerId)&&(identical(other.startPriceMillimes, startPriceMillimes) || other.startPriceMillimes == startPriceMillimes)&&(identical(other.minIncrementMillimes, minIncrementMillimes) || other.minIncrementMillimes == minIncrementMillimes)&&(identical(other.mode, mode) || other.mode == mode)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.endsAt, endsAt) || other.endsAt == endsAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.highestBidMillimes, highestBidMillimes) || other.highestBidMillimes == highestBidMillimes)&&(identical(other.highestBidderId, highestBidderId) || other.highestBidderId == highestBidderId)&&(identical(other.bidderCount, bidderCount) || other.bidderCount == bidderCount)&&(identical(other.winnerPurchaseId, winnerPurchaseId) || other.winnerPurchaseId == winnerPurchaseId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,liveId,itemId,sellerId,startPriceMillimes,minIncrementMillimes,mode,startedAt,endsAt,status,highestBidMillimes,highestBidderId,bidderCount,winnerPurchaseId);
}

@override
String toString() {
    return 'Auction(id: $id, liveId: $liveId, itemId: $itemId, sellerId: $sellerId, startPriceMillimes: $startPriceMillimes, minIncrementMillimes: $minIncrementMillimes, mode: $mode, startedAt: $startedAt, endsAt: $endsAt, status: $status, highestBidMillimes: $highestBidMillimes, highestBidderId: $highestBidderId, bidderCount: $bidderCount, winnerPurchaseId: $winnerPurchaseId)';
}


}

/// @nodoc
abstract mixin class _$AuctionCopyWith<$Res> implements $AuctionCopyWith<$Res> {
  factory _$AuctionCopyWith(_Auction value, $Res Function(_Auction) _then) = __$AuctionCopyWithImpl;
@override @useResult
$Res call({
 String id, String liveId, String itemId, String sellerId, int startPriceMillimes, int minIncrementMillimes, AuctionMode mode, DateTime startedAt, DateTime endsAt, AuctionStatus status, int? highestBidMillimes, String? highestBidderId, int bidderCount, String? winnerPurchaseId
});




}
/// @nodoc
class __$AuctionCopyWithImpl<$Res>
    implements _$AuctionCopyWith<$Res> {
  __$AuctionCopyWithImpl(this._self, this._then);

  final _Auction _self;
  final $Res Function(_Auction) _then;

/// Create a copy of Auction
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? liveId = null,Object? itemId = null,Object? sellerId = null,Object? startPriceMillimes = null,Object? minIncrementMillimes = null,Object? mode = null,Object? startedAt = null,Object? endsAt = null,Object? status = null,Object? highestBidMillimes = freezed,Object? highestBidderId = freezed,Object? bidderCount = null,Object? winnerPurchaseId = freezed,}) {
  return _then(_Auction(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,liveId: null == liveId ? _self.liveId : liveId // ignore: cast_nullable_to_non_nullable
as String,itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,sellerId: null == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String,startPriceMillimes: null == startPriceMillimes ? _self.startPriceMillimes : startPriceMillimes // ignore: cast_nullable_to_non_nullable
as int,minIncrementMillimes: null == minIncrementMillimes ? _self.minIncrementMillimes : minIncrementMillimes // ignore: cast_nullable_to_non_nullable
as int,mode: null == mode ? _self.mode : mode // ignore: cast_nullable_to_non_nullable
as AuctionMode,startedAt: null == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime,endsAt: null == endsAt ? _self.endsAt : endsAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as AuctionStatus,highestBidMillimes: freezed == highestBidMillimes ? _self.highestBidMillimes : highestBidMillimes // ignore: cast_nullable_to_non_nullable
as int?,highestBidderId: freezed == highestBidderId ? _self.highestBidderId : highestBidderId // ignore: cast_nullable_to_non_nullable
as String?,bidderCount: null == bidderCount ? _self.bidderCount : bidderCount // ignore: cast_nullable_to_non_nullable
as int,winnerPurchaseId: freezed == winnerPurchaseId ? _self.winnerPurchaseId : winnerPurchaseId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$Bid {

 String get id; String get auctionId; String get bidderId; int get amountMillimes; DateTime get createdAt;/// Placed by the bidder's automatic bid (P4-01).
 bool get auto;
/// Create a copy of Bid
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BidCopyWith<Bid> get copyWith => _$BidCopyWithImpl<Bid>(this as Bid, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Bid;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Bid&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.auctionId, _this.auctionId) || other.auctionId == _this.auctionId)&&(identical(other.bidderId, _this.bidderId) || other.bidderId == _this.bidderId)&&(identical(other.amountMillimes, _this.amountMillimes) || other.amountMillimes == _this.amountMillimes)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.auto, _this.auto) || other.auto == _this.auto));
}


@override
int get hashCode {
  final _this = this as Bid;
  return Object.hash(runtimeType,_this.id,_this.auctionId,_this.bidderId,_this.amountMillimes,_this.createdAt,_this.auto);
}

@override
String toString() {
  final _this = this as Bid;
  return 'Bid(id: ${_this.id}, auctionId: ${_this.auctionId}, bidderId: ${_this.bidderId}, amountMillimes: ${_this.amountMillimes}, createdAt: ${_this.createdAt}, auto: ${_this.auto})';
}


}

/// @nodoc
abstract mixin class $BidCopyWith<$Res>  {
  factory $BidCopyWith(Bid value, $Res Function(Bid) _then) = _$BidCopyWithImpl;
@useResult
$Res call({
 String id, String auctionId, String bidderId, int amountMillimes, DateTime createdAt, bool auto
});




}
/// @nodoc
class _$BidCopyWithImpl<$Res>
    implements $BidCopyWith<$Res> {
  _$BidCopyWithImpl(this._self, this._then);

  final Bid _self;
  final $Res Function(Bid) _then;

/// Create a copy of Bid
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? auctionId = null,Object? bidderId = null,Object? amountMillimes = null,Object? createdAt = null,Object? auto = null,}) {
  return _then(Bid(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,auctionId: null == auctionId ? _self.auctionId : auctionId // ignore: cast_nullable_to_non_nullable
as String,bidderId: null == bidderId ? _self.bidderId : bidderId // ignore: cast_nullable_to_non_nullable
as String,amountMillimes: null == amountMillimes ? _self.amountMillimes : amountMillimes // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,auto: null == auto ? _self.auto : auto // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [Bid].
extension BidPatterns on Bid {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Bid value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Bid() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Bid value)  $default,){
final _that = this;
switch (_that) {
case _Bid():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Bid value)?  $default,){
final _that = this;
switch (_that) {
case _Bid() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String auctionId,  String bidderId,  int amountMillimes,  DateTime createdAt,  bool auto)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Bid() when $default != null:
return $default(_that.id,_that.auctionId,_that.bidderId,_that.amountMillimes,_that.createdAt,_that.auto);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String auctionId,  String bidderId,  int amountMillimes,  DateTime createdAt,  bool auto)  $default,) {final _that = this;
switch (_that) {
case _Bid():
return $default(_that.id,_that.auctionId,_that.bidderId,_that.amountMillimes,_that.createdAt,_that.auto);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String auctionId,  String bidderId,  int amountMillimes,  DateTime createdAt,  bool auto)?  $default,) {final _that = this;
switch (_that) {
case _Bid() when $default != null:
return $default(_that.id,_that.auctionId,_that.bidderId,_that.amountMillimes,_that.createdAt,_that.auto);case _:
  return null;

}
}

}

/// @nodoc


class _Bid implements Bid {
  const _Bid({required this.id, required this.auctionId, required this.bidderId, required this.amountMillimes, required this.createdAt, this.auto = false});
  

@override final  String id;
@override final  String auctionId;
@override final  String bidderId;
@override final  int amountMillimes;
@override final  DateTime createdAt;
/// Placed by the bidder's automatic bid (P4-01).
@override@JsonKey() final  bool auto;

/// Create a copy of Bid
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BidCopyWith<_Bid> get copyWith => __$BidCopyWithImpl<_Bid>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Bid&&(identical(other.id, id) || other.id == id)&&(identical(other.auctionId, auctionId) || other.auctionId == auctionId)&&(identical(other.bidderId, bidderId) || other.bidderId == bidderId)&&(identical(other.amountMillimes, amountMillimes) || other.amountMillimes == amountMillimes)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.auto, auto) || other.auto == auto));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,auctionId,bidderId,amountMillimes,createdAt,auto);
}

@override
String toString() {
    return 'Bid(id: $id, auctionId: $auctionId, bidderId: $bidderId, amountMillimes: $amountMillimes, createdAt: $createdAt, auto: $auto)';
}


}

/// @nodoc
abstract mixin class _$BidCopyWith<$Res> implements $BidCopyWith<$Res> {
  factory _$BidCopyWith(_Bid value, $Res Function(_Bid) _then) = __$BidCopyWithImpl;
@override @useResult
$Res call({
 String id, String auctionId, String bidderId, int amountMillimes, DateTime createdAt, bool auto
});




}
/// @nodoc
class __$BidCopyWithImpl<$Res>
    implements _$BidCopyWith<$Res> {
  __$BidCopyWithImpl(this._self, this._then);

  final _Bid _self;
  final $Res Function(_Bid) _then;

/// Create a copy of Bid
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? auctionId = null,Object? bidderId = null,Object? amountMillimes = null,Object? createdAt = null,Object? auto = null,}) {
  return _then(_Bid(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,auctionId: null == auctionId ? _self.auctionId : auctionId // ignore: cast_nullable_to_non_nullable
as String,bidderId: null == bidderId ? _self.bidderId : bidderId // ignore: cast_nullable_to_non_nullable
as String,amountMillimes: null == amountMillimes ? _self.amountMillimes : amountMillimes // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,auto: null == auto ? _self.auto : auto // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$AutoBid {

 String get auctionId; String get bidderId; int get maxMillimes; int get seq;
/// Create a copy of AutoBid
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AutoBidCopyWith<AutoBid> get copyWith => _$AutoBidCopyWithImpl<AutoBid>(this as AutoBid, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as AutoBid;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AutoBid&&(identical(other.auctionId, _this.auctionId) || other.auctionId == _this.auctionId)&&(identical(other.bidderId, _this.bidderId) || other.bidderId == _this.bidderId)&&(identical(other.maxMillimes, _this.maxMillimes) || other.maxMillimes == _this.maxMillimes)&&(identical(other.seq, _this.seq) || other.seq == _this.seq));
}


@override
int get hashCode {
  final _this = this as AutoBid;
  return Object.hash(runtimeType,_this.auctionId,_this.bidderId,_this.maxMillimes,_this.seq);
}

@override
String toString() {
  final _this = this as AutoBid;
  return 'AutoBid(auctionId: ${_this.auctionId}, bidderId: ${_this.bidderId}, maxMillimes: ${_this.maxMillimes}, seq: ${_this.seq})';
}


}

/// @nodoc
abstract mixin class $AutoBidCopyWith<$Res>  {
  factory $AutoBidCopyWith(AutoBid value, $Res Function(AutoBid) _then) = _$AutoBidCopyWithImpl;
@useResult
$Res call({
 String auctionId, String bidderId, int maxMillimes, int seq
});




}
/// @nodoc
class _$AutoBidCopyWithImpl<$Res>
    implements $AutoBidCopyWith<$Res> {
  _$AutoBidCopyWithImpl(this._self, this._then);

  final AutoBid _self;
  final $Res Function(AutoBid) _then;

/// Create a copy of AutoBid
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? auctionId = null,Object? bidderId = null,Object? maxMillimes = null,Object? seq = null,}) {
  return _then(AutoBid(
auctionId: null == auctionId ? _self.auctionId : auctionId // ignore: cast_nullable_to_non_nullable
as String,bidderId: null == bidderId ? _self.bidderId : bidderId // ignore: cast_nullable_to_non_nullable
as String,maxMillimes: null == maxMillimes ? _self.maxMillimes : maxMillimes // ignore: cast_nullable_to_non_nullable
as int,seq: null == seq ? _self.seq : seq // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [AutoBid].
extension AutoBidPatterns on AutoBid {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AutoBid value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AutoBid() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AutoBid value)  $default,){
final _that = this;
switch (_that) {
case _AutoBid():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AutoBid value)?  $default,){
final _that = this;
switch (_that) {
case _AutoBid() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String auctionId,  String bidderId,  int maxMillimes,  int seq)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AutoBid() when $default != null:
return $default(_that.auctionId,_that.bidderId,_that.maxMillimes,_that.seq);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String auctionId,  String bidderId,  int maxMillimes,  int seq)  $default,) {final _that = this;
switch (_that) {
case _AutoBid():
return $default(_that.auctionId,_that.bidderId,_that.maxMillimes,_that.seq);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String auctionId,  String bidderId,  int maxMillimes,  int seq)?  $default,) {final _that = this;
switch (_that) {
case _AutoBid() when $default != null:
return $default(_that.auctionId,_that.bidderId,_that.maxMillimes,_that.seq);case _:
  return null;

}
}

}

/// @nodoc


class _AutoBid implements AutoBid {
  const _AutoBid({required this.auctionId, required this.bidderId, required this.maxMillimes, required this.seq});
  

@override final  String auctionId;
@override final  String bidderId;
@override final  int maxMillimes;
@override final  int seq;

/// Create a copy of AutoBid
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AutoBidCopyWith<_AutoBid> get copyWith => __$AutoBidCopyWithImpl<_AutoBid>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AutoBid&&(identical(other.auctionId, auctionId) || other.auctionId == auctionId)&&(identical(other.bidderId, bidderId) || other.bidderId == bidderId)&&(identical(other.maxMillimes, maxMillimes) || other.maxMillimes == maxMillimes)&&(identical(other.seq, seq) || other.seq == seq));
}


@override
int get hashCode {
    return Object.hash(runtimeType,auctionId,bidderId,maxMillimes,seq);
}

@override
String toString() {
    return 'AutoBid(auctionId: $auctionId, bidderId: $bidderId, maxMillimes: $maxMillimes, seq: $seq)';
}


}

/// @nodoc
abstract mixin class _$AutoBidCopyWith<$Res> implements $AutoBidCopyWith<$Res> {
  factory _$AutoBidCopyWith(_AutoBid value, $Res Function(_AutoBid) _then) = __$AutoBidCopyWithImpl;
@override @useResult
$Res call({
 String auctionId, String bidderId, int maxMillimes, int seq
});




}
/// @nodoc
class __$AutoBidCopyWithImpl<$Res>
    implements _$AutoBidCopyWith<$Res> {
  __$AutoBidCopyWithImpl(this._self, this._then);

  final _AutoBid _self;
  final $Res Function(_AutoBid) _then;

/// Create a copy of AutoBid
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? auctionId = null,Object? bidderId = null,Object? maxMillimes = null,Object? seq = null,}) {
  return _then(_AutoBid(
auctionId: null == auctionId ? _self.auctionId : auctionId // ignore: cast_nullable_to_non_nullable
as String,bidderId: null == bidderId ? _self.bidderId : bidderId // ignore: cast_nullable_to_non_nullable
as String,maxMillimes: null == maxMillimes ? _self.maxMillimes : maxMillimes // ignore: cast_nullable_to_non_nullable
as int,seq: null == seq ? _self.seq : seq // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$PreBid {

 String get liveId; String get itemId; String get bidderId; int get maxMillimes; int get seq;
/// Create a copy of PreBid
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PreBidCopyWith<PreBid> get copyWith => _$PreBidCopyWithImpl<PreBid>(this as PreBid, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as PreBid;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PreBid&&(identical(other.liveId, _this.liveId) || other.liveId == _this.liveId)&&(identical(other.itemId, _this.itemId) || other.itemId == _this.itemId)&&(identical(other.bidderId, _this.bidderId) || other.bidderId == _this.bidderId)&&(identical(other.maxMillimes, _this.maxMillimes) || other.maxMillimes == _this.maxMillimes)&&(identical(other.seq, _this.seq) || other.seq == _this.seq));
}


@override
int get hashCode {
  final _this = this as PreBid;
  return Object.hash(runtimeType,_this.liveId,_this.itemId,_this.bidderId,_this.maxMillimes,_this.seq);
}

@override
String toString() {
  final _this = this as PreBid;
  return 'PreBid(liveId: ${_this.liveId}, itemId: ${_this.itemId}, bidderId: ${_this.bidderId}, maxMillimes: ${_this.maxMillimes}, seq: ${_this.seq})';
}


}

/// @nodoc
abstract mixin class $PreBidCopyWith<$Res>  {
  factory $PreBidCopyWith(PreBid value, $Res Function(PreBid) _then) = _$PreBidCopyWithImpl;
@useResult
$Res call({
 String liveId, String itemId, String bidderId, int maxMillimes, int seq
});




}
/// @nodoc
class _$PreBidCopyWithImpl<$Res>
    implements $PreBidCopyWith<$Res> {
  _$PreBidCopyWithImpl(this._self, this._then);

  final PreBid _self;
  final $Res Function(PreBid) _then;

/// Create a copy of PreBid
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? liveId = null,Object? itemId = null,Object? bidderId = null,Object? maxMillimes = null,Object? seq = null,}) {
  return _then(PreBid(
liveId: null == liveId ? _self.liveId : liveId // ignore: cast_nullable_to_non_nullable
as String,itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,bidderId: null == bidderId ? _self.bidderId : bidderId // ignore: cast_nullable_to_non_nullable
as String,maxMillimes: null == maxMillimes ? _self.maxMillimes : maxMillimes // ignore: cast_nullable_to_non_nullable
as int,seq: null == seq ? _self.seq : seq // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PreBid].
extension PreBidPatterns on PreBid {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PreBid value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PreBid() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PreBid value)  $default,){
final _that = this;
switch (_that) {
case _PreBid():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PreBid value)?  $default,){
final _that = this;
switch (_that) {
case _PreBid() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String liveId,  String itemId,  String bidderId,  int maxMillimes,  int seq)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PreBid() when $default != null:
return $default(_that.liveId,_that.itemId,_that.bidderId,_that.maxMillimes,_that.seq);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String liveId,  String itemId,  String bidderId,  int maxMillimes,  int seq)  $default,) {final _that = this;
switch (_that) {
case _PreBid():
return $default(_that.liveId,_that.itemId,_that.bidderId,_that.maxMillimes,_that.seq);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String liveId,  String itemId,  String bidderId,  int maxMillimes,  int seq)?  $default,) {final _that = this;
switch (_that) {
case _PreBid() when $default != null:
return $default(_that.liveId,_that.itemId,_that.bidderId,_that.maxMillimes,_that.seq);case _:
  return null;

}
}

}

/// @nodoc


class _PreBid implements PreBid {
  const _PreBid({required this.liveId, required this.itemId, required this.bidderId, required this.maxMillimes, required this.seq});
  

@override final  String liveId;
@override final  String itemId;
@override final  String bidderId;
@override final  int maxMillimes;
@override final  int seq;

/// Create a copy of PreBid
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PreBidCopyWith<_PreBid> get copyWith => __$PreBidCopyWithImpl<_PreBid>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PreBid&&(identical(other.liveId, liveId) || other.liveId == liveId)&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.bidderId, bidderId) || other.bidderId == bidderId)&&(identical(other.maxMillimes, maxMillimes) || other.maxMillimes == maxMillimes)&&(identical(other.seq, seq) || other.seq == seq));
}


@override
int get hashCode {
    return Object.hash(runtimeType,liveId,itemId,bidderId,maxMillimes,seq);
}

@override
String toString() {
    return 'PreBid(liveId: $liveId, itemId: $itemId, bidderId: $bidderId, maxMillimes: $maxMillimes, seq: $seq)';
}


}

/// @nodoc
abstract mixin class _$PreBidCopyWith<$Res> implements $PreBidCopyWith<$Res> {
  factory _$PreBidCopyWith(_PreBid value, $Res Function(_PreBid) _then) = __$PreBidCopyWithImpl;
@override @useResult
$Res call({
 String liveId, String itemId, String bidderId, int maxMillimes, int seq
});




}
/// @nodoc
class __$PreBidCopyWithImpl<$Res>
    implements _$PreBidCopyWith<$Res> {
  __$PreBidCopyWithImpl(this._self, this._then);

  final _PreBid _self;
  final $Res Function(_PreBid) _then;

/// Create a copy of PreBid
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? liveId = null,Object? itemId = null,Object? bidderId = null,Object? maxMillimes = null,Object? seq = null,}) {
  return _then(_PreBid(
liveId: null == liveId ? _self.liveId : liveId // ignore: cast_nullable_to_non_nullable
as String,itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,bidderId: null == bidderId ? _self.bidderId : bidderId // ignore: cast_nullable_to_non_nullable
as String,maxMillimes: null == maxMillimes ? _self.maxMillimes : maxMillimes // ignore: cast_nullable_to_non_nullable
as int,seq: null == seq ? _self.seq : seq // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
