// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'live_stats.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$LiveStats {

 int get viewers; int get peakViewers; Duration? get duration;/// Every Buy now tap that reached the server, backups included.
 int get purchaseRequests;/// Products held by a buyer right now.
 int get productsPurchased;/// The live's orders that are still going ahead.
 int get activeOrders; int get grossMillimes; int get auctionMillimes; int get fixedPriceMillimes; int get newFollowers; int get reactions; int get comments; int get shares;/// The three biggest spenders.
 List<LiveBuyer> get topBuyers;/// Bidders in the auction running now.
 int get activeBidders;/// Pieces left of the live's products.
 int get stockRemaining;/// Buyers per peak viewer, 0 to 1; null without viewers.
 double? get conversion;
/// Create a copy of LiveStats
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LiveStatsCopyWith<LiveStats> get copyWith => _$LiveStatsCopyWithImpl<LiveStats>(this as LiveStats, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LiveStats;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LiveStats&&(identical(other.viewers, _this.viewers) || other.viewers == _this.viewers)&&(identical(other.peakViewers, _this.peakViewers) || other.peakViewers == _this.peakViewers)&&(identical(other.duration, _this.duration) || other.duration == _this.duration)&&(identical(other.purchaseRequests, _this.purchaseRequests) || other.purchaseRequests == _this.purchaseRequests)&&(identical(other.productsPurchased, _this.productsPurchased) || other.productsPurchased == _this.productsPurchased)&&(identical(other.activeOrders, _this.activeOrders) || other.activeOrders == _this.activeOrders)&&(identical(other.grossMillimes, _this.grossMillimes) || other.grossMillimes == _this.grossMillimes)&&(identical(other.auctionMillimes, _this.auctionMillimes) || other.auctionMillimes == _this.auctionMillimes)&&(identical(other.fixedPriceMillimes, _this.fixedPriceMillimes) || other.fixedPriceMillimes == _this.fixedPriceMillimes)&&(identical(other.newFollowers, _this.newFollowers) || other.newFollowers == _this.newFollowers)&&(identical(other.reactions, _this.reactions) || other.reactions == _this.reactions)&&(identical(other.comments, _this.comments) || other.comments == _this.comments)&&(identical(other.shares, _this.shares) || other.shares == _this.shares)&&const DeepCollectionEquality().equals(other.topBuyers, _this.topBuyers)&&(identical(other.activeBidders, _this.activeBidders) || other.activeBidders == _this.activeBidders)&&(identical(other.stockRemaining, _this.stockRemaining) || other.stockRemaining == _this.stockRemaining)&&(identical(other.conversion, _this.conversion) || other.conversion == _this.conversion));
}


@override
int get hashCode {
  final _this = this as LiveStats;
  return Object.hash(runtimeType,_this.viewers,_this.peakViewers,_this.duration,_this.purchaseRequests,_this.productsPurchased,_this.activeOrders,_this.grossMillimes,_this.auctionMillimes,_this.fixedPriceMillimes,_this.newFollowers,_this.reactions,_this.comments,_this.shares,const DeepCollectionEquality().hash(_this.topBuyers),_this.activeBidders,_this.stockRemaining,_this.conversion);
}

@override
String toString() {
  final _this = this as LiveStats;
  return 'LiveStats(viewers: ${_this.viewers}, peakViewers: ${_this.peakViewers}, duration: ${_this.duration}, purchaseRequests: ${_this.purchaseRequests}, productsPurchased: ${_this.productsPurchased}, activeOrders: ${_this.activeOrders}, grossMillimes: ${_this.grossMillimes}, auctionMillimes: ${_this.auctionMillimes}, fixedPriceMillimes: ${_this.fixedPriceMillimes}, newFollowers: ${_this.newFollowers}, reactions: ${_this.reactions}, comments: ${_this.comments}, shares: ${_this.shares}, topBuyers: ${_this.topBuyers}, activeBidders: ${_this.activeBidders}, stockRemaining: ${_this.stockRemaining}, conversion: ${_this.conversion})';
}


}

/// @nodoc
abstract mixin class $LiveStatsCopyWith<$Res>  {
  factory $LiveStatsCopyWith(LiveStats value, $Res Function(LiveStats) _then) = _$LiveStatsCopyWithImpl;
@useResult
$Res call({
 int viewers, int peakViewers, Duration? duration, int purchaseRequests, int productsPurchased, int activeOrders, int grossMillimes, int auctionMillimes, int fixedPriceMillimes, int newFollowers, int reactions, int comments, int shares, List<LiveBuyer> topBuyers, int activeBidders, int stockRemaining, double? conversion
});




}
/// @nodoc
class _$LiveStatsCopyWithImpl<$Res>
    implements $LiveStatsCopyWith<$Res> {
  _$LiveStatsCopyWithImpl(this._self, this._then);

  final LiveStats _self;
  final $Res Function(LiveStats) _then;

/// Create a copy of LiveStats
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? viewers = null,Object? peakViewers = null,Object? duration = freezed,Object? purchaseRequests = null,Object? productsPurchased = null,Object? activeOrders = null,Object? grossMillimes = null,Object? auctionMillimes = null,Object? fixedPriceMillimes = null,Object? newFollowers = null,Object? reactions = null,Object? comments = null,Object? shares = null,Object? topBuyers = null,Object? activeBidders = null,Object? stockRemaining = null,Object? conversion = freezed,}) {
  return _then(LiveStats(
viewers: null == viewers ? _self.viewers : viewers // ignore: cast_nullable_to_non_nullable
as int,peakViewers: null == peakViewers ? _self.peakViewers : peakViewers // ignore: cast_nullable_to_non_nullable
as int,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration?,purchaseRequests: null == purchaseRequests ? _self.purchaseRequests : purchaseRequests // ignore: cast_nullable_to_non_nullable
as int,productsPurchased: null == productsPurchased ? _self.productsPurchased : productsPurchased // ignore: cast_nullable_to_non_nullable
as int,activeOrders: null == activeOrders ? _self.activeOrders : activeOrders // ignore: cast_nullable_to_non_nullable
as int,grossMillimes: null == grossMillimes ? _self.grossMillimes : grossMillimes // ignore: cast_nullable_to_non_nullable
as int,auctionMillimes: null == auctionMillimes ? _self.auctionMillimes : auctionMillimes // ignore: cast_nullable_to_non_nullable
as int,fixedPriceMillimes: null == fixedPriceMillimes ? _self.fixedPriceMillimes : fixedPriceMillimes // ignore: cast_nullable_to_non_nullable
as int,newFollowers: null == newFollowers ? _self.newFollowers : newFollowers // ignore: cast_nullable_to_non_nullable
as int,reactions: null == reactions ? _self.reactions : reactions // ignore: cast_nullable_to_non_nullable
as int,comments: null == comments ? _self.comments : comments // ignore: cast_nullable_to_non_nullable
as int,shares: null == shares ? _self.shares : shares // ignore: cast_nullable_to_non_nullable
as int,topBuyers: null == topBuyers ? _self.topBuyers : topBuyers // ignore: cast_nullable_to_non_nullable
as List<LiveBuyer>,activeBidders: null == activeBidders ? _self.activeBidders : activeBidders // ignore: cast_nullable_to_non_nullable
as int,stockRemaining: null == stockRemaining ? _self.stockRemaining : stockRemaining // ignore: cast_nullable_to_non_nullable
as int,conversion: freezed == conversion ? _self.conversion : conversion // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}

}


/// Adds pattern-matching-related methods to [LiveStats].
extension LiveStatsPatterns on LiveStats {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LiveStats value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LiveStats() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LiveStats value)  $default,){
final _that = this;
switch (_that) {
case _LiveStats():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LiveStats value)?  $default,){
final _that = this;
switch (_that) {
case _LiveStats() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int viewers,  int peakViewers,  Duration? duration,  int purchaseRequests,  int productsPurchased,  int activeOrders,  int grossMillimes,  int auctionMillimes,  int fixedPriceMillimes,  int newFollowers,  int reactions,  int comments,  int shares,  List<LiveBuyer> topBuyers,  int activeBidders,  int stockRemaining,  double? conversion)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LiveStats() when $default != null:
return $default(_that.viewers,_that.peakViewers,_that.duration,_that.purchaseRequests,_that.productsPurchased,_that.activeOrders,_that.grossMillimes,_that.auctionMillimes,_that.fixedPriceMillimes,_that.newFollowers,_that.reactions,_that.comments,_that.shares,_that.topBuyers,_that.activeBidders,_that.stockRemaining,_that.conversion);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int viewers,  int peakViewers,  Duration? duration,  int purchaseRequests,  int productsPurchased,  int activeOrders,  int grossMillimes,  int auctionMillimes,  int fixedPriceMillimes,  int newFollowers,  int reactions,  int comments,  int shares,  List<LiveBuyer> topBuyers,  int activeBidders,  int stockRemaining,  double? conversion)  $default,) {final _that = this;
switch (_that) {
case _LiveStats():
return $default(_that.viewers,_that.peakViewers,_that.duration,_that.purchaseRequests,_that.productsPurchased,_that.activeOrders,_that.grossMillimes,_that.auctionMillimes,_that.fixedPriceMillimes,_that.newFollowers,_that.reactions,_that.comments,_that.shares,_that.topBuyers,_that.activeBidders,_that.stockRemaining,_that.conversion);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int viewers,  int peakViewers,  Duration? duration,  int purchaseRequests,  int productsPurchased,  int activeOrders,  int grossMillimes,  int auctionMillimes,  int fixedPriceMillimes,  int newFollowers,  int reactions,  int comments,  int shares,  List<LiveBuyer> topBuyers,  int activeBidders,  int stockRemaining,  double? conversion)?  $default,) {final _that = this;
switch (_that) {
case _LiveStats() when $default != null:
return $default(_that.viewers,_that.peakViewers,_that.duration,_that.purchaseRequests,_that.productsPurchased,_that.activeOrders,_that.grossMillimes,_that.auctionMillimes,_that.fixedPriceMillimes,_that.newFollowers,_that.reactions,_that.comments,_that.shares,_that.topBuyers,_that.activeBidders,_that.stockRemaining,_that.conversion);case _:
  return null;

}
}

}

/// @nodoc


class _LiveStats implements LiveStats {
  const _LiveStats({required this.viewers, required this.peakViewers, required this.duration, required this.purchaseRequests, required this.productsPurchased, required this.activeOrders, required this.grossMillimes, required this.auctionMillimes, required this.fixedPriceMillimes, required this.newFollowers, required this.reactions, required this.comments, required this.shares, required  List<LiveBuyer> topBuyers, required this.activeBidders, required this.stockRemaining, required this.conversion}): _topBuyers = topBuyers;
  

@override final  int viewers;
@override final  int peakViewers;
@override final  Duration? duration;
/// Every Buy now tap that reached the server, backups included.
@override final  int purchaseRequests;
/// Products held by a buyer right now.
@override final  int productsPurchased;
/// The live's orders that are still going ahead.
@override final  int activeOrders;
@override final  int grossMillimes;
@override final  int auctionMillimes;
@override final  int fixedPriceMillimes;
@override final  int newFollowers;
@override final  int reactions;
@override final  int comments;
@override final  int shares;
/// The three biggest spenders.
 final  List<LiveBuyer> _topBuyers;
/// The three biggest spenders.
@override List<LiveBuyer> get topBuyers {
  if (_topBuyers is EqualUnmodifiableListView) return _topBuyers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_topBuyers);
}

/// Bidders in the auction running now.
@override final  int activeBidders;
/// Pieces left of the live's products.
@override final  int stockRemaining;
/// Buyers per peak viewer, 0 to 1; null without viewers.
@override final  double? conversion;

/// Create a copy of LiveStats
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LiveStatsCopyWith<_LiveStats> get copyWith => __$LiveStatsCopyWithImpl<_LiveStats>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LiveStats&&(identical(other.viewers, viewers) || other.viewers == viewers)&&(identical(other.peakViewers, peakViewers) || other.peakViewers == peakViewers)&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.purchaseRequests, purchaseRequests) || other.purchaseRequests == purchaseRequests)&&(identical(other.productsPurchased, productsPurchased) || other.productsPurchased == productsPurchased)&&(identical(other.activeOrders, activeOrders) || other.activeOrders == activeOrders)&&(identical(other.grossMillimes, grossMillimes) || other.grossMillimes == grossMillimes)&&(identical(other.auctionMillimes, auctionMillimes) || other.auctionMillimes == auctionMillimes)&&(identical(other.fixedPriceMillimes, fixedPriceMillimes) || other.fixedPriceMillimes == fixedPriceMillimes)&&(identical(other.newFollowers, newFollowers) || other.newFollowers == newFollowers)&&(identical(other.reactions, reactions) || other.reactions == reactions)&&(identical(other.comments, comments) || other.comments == comments)&&(identical(other.shares, shares) || other.shares == shares)&&const DeepCollectionEquality().equals(other.topBuyers, _topBuyers)&&(identical(other.activeBidders, activeBidders) || other.activeBidders == activeBidders)&&(identical(other.stockRemaining, stockRemaining) || other.stockRemaining == stockRemaining)&&(identical(other.conversion, conversion) || other.conversion == conversion));
}


@override
int get hashCode {
    return Object.hash(runtimeType,viewers,peakViewers,duration,purchaseRequests,productsPurchased,activeOrders,grossMillimes,auctionMillimes,fixedPriceMillimes,newFollowers,reactions,comments,shares,const DeepCollectionEquality().hash(_topBuyers),activeBidders,stockRemaining,conversion);
}

@override
String toString() {
    return 'LiveStats(viewers: $viewers, peakViewers: $peakViewers, duration: $duration, purchaseRequests: $purchaseRequests, productsPurchased: $productsPurchased, activeOrders: $activeOrders, grossMillimes: $grossMillimes, auctionMillimes: $auctionMillimes, fixedPriceMillimes: $fixedPriceMillimes, newFollowers: $newFollowers, reactions: $reactions, comments: $comments, shares: $shares, topBuyers: $topBuyers, activeBidders: $activeBidders, stockRemaining: $stockRemaining, conversion: $conversion)';
}


}

/// @nodoc
abstract mixin class _$LiveStatsCopyWith<$Res> implements $LiveStatsCopyWith<$Res> {
  factory _$LiveStatsCopyWith(_LiveStats value, $Res Function(_LiveStats) _then) = __$LiveStatsCopyWithImpl;
@override @useResult
$Res call({
 int viewers, int peakViewers, Duration? duration, int purchaseRequests, int productsPurchased, int activeOrders, int grossMillimes, int auctionMillimes, int fixedPriceMillimes, int newFollowers, int reactions, int comments, int shares, List<LiveBuyer> topBuyers, int activeBidders, int stockRemaining, double? conversion
});




}
/// @nodoc
class __$LiveStatsCopyWithImpl<$Res>
    implements _$LiveStatsCopyWith<$Res> {
  __$LiveStatsCopyWithImpl(this._self, this._then);

  final _LiveStats _self;
  final $Res Function(_LiveStats) _then;

/// Create a copy of LiveStats
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? viewers = null,Object? peakViewers = null,Object? duration = freezed,Object? purchaseRequests = null,Object? productsPurchased = null,Object? activeOrders = null,Object? grossMillimes = null,Object? auctionMillimes = null,Object? fixedPriceMillimes = null,Object? newFollowers = null,Object? reactions = null,Object? comments = null,Object? shares = null,Object? topBuyers = null,Object? activeBidders = null,Object? stockRemaining = null,Object? conversion = freezed,}) {
  return _then(_LiveStats(
viewers: null == viewers ? _self.viewers : viewers // ignore: cast_nullable_to_non_nullable
as int,peakViewers: null == peakViewers ? _self.peakViewers : peakViewers // ignore: cast_nullable_to_non_nullable
as int,duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration?,purchaseRequests: null == purchaseRequests ? _self.purchaseRequests : purchaseRequests // ignore: cast_nullable_to_non_nullable
as int,productsPurchased: null == productsPurchased ? _self.productsPurchased : productsPurchased // ignore: cast_nullable_to_non_nullable
as int,activeOrders: null == activeOrders ? _self.activeOrders : activeOrders // ignore: cast_nullable_to_non_nullable
as int,grossMillimes: null == grossMillimes ? _self.grossMillimes : grossMillimes // ignore: cast_nullable_to_non_nullable
as int,auctionMillimes: null == auctionMillimes ? _self.auctionMillimes : auctionMillimes // ignore: cast_nullable_to_non_nullable
as int,fixedPriceMillimes: null == fixedPriceMillimes ? _self.fixedPriceMillimes : fixedPriceMillimes // ignore: cast_nullable_to_non_nullable
as int,newFollowers: null == newFollowers ? _self.newFollowers : newFollowers // ignore: cast_nullable_to_non_nullable
as int,reactions: null == reactions ? _self.reactions : reactions // ignore: cast_nullable_to_non_nullable
as int,comments: null == comments ? _self.comments : comments // ignore: cast_nullable_to_non_nullable
as int,shares: null == shares ? _self.shares : shares // ignore: cast_nullable_to_non_nullable
as int,topBuyers: null == topBuyers ? _self._topBuyers : topBuyers // ignore: cast_nullable_to_non_nullable
as List<LiveBuyer>,activeBidders: null == activeBidders ? _self.activeBidders : activeBidders // ignore: cast_nullable_to_non_nullable
as int,stockRemaining: null == stockRemaining ? _self.stockRemaining : stockRemaining // ignore: cast_nullable_to_non_nullable
as int,conversion: freezed == conversion ? _self.conversion : conversion // ignore: cast_nullable_to_non_nullable
as double?,
  ));
}


}

// dart format on
