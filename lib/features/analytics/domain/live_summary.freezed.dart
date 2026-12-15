// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'live_summary.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SoldLine {

 String get itemId; int get code; String get title; String get buyerId; int get priceMillimes; bool get byAuction;
/// Create a copy of SoldLine
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SoldLineCopyWith<SoldLine> get copyWith => _$SoldLineCopyWithImpl<SoldLine>(this as SoldLine, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SoldLine;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SoldLine&&(identical(other.itemId, _this.itemId) || other.itemId == _this.itemId)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.buyerId, _this.buyerId) || other.buyerId == _this.buyerId)&&(identical(other.priceMillimes, _this.priceMillimes) || other.priceMillimes == _this.priceMillimes)&&(identical(other.byAuction, _this.byAuction) || other.byAuction == _this.byAuction));
}


@override
int get hashCode {
  final _this = this as SoldLine;
  return Object.hash(runtimeType,_this.itemId,_this.code,_this.title,_this.buyerId,_this.priceMillimes,_this.byAuction);
}

@override
String toString() {
  final _this = this as SoldLine;
  return 'SoldLine(itemId: ${_this.itemId}, code: ${_this.code}, title: ${_this.title}, buyerId: ${_this.buyerId}, priceMillimes: ${_this.priceMillimes}, byAuction: ${_this.byAuction})';
}


}

/// @nodoc
abstract mixin class $SoldLineCopyWith<$Res>  {
  factory $SoldLineCopyWith(SoldLine value, $Res Function(SoldLine) _then) = _$SoldLineCopyWithImpl;
@useResult
$Res call({
 String itemId, int code, String title, String buyerId, int priceMillimes, bool byAuction
});




}
/// @nodoc
class _$SoldLineCopyWithImpl<$Res>
    implements $SoldLineCopyWith<$Res> {
  _$SoldLineCopyWithImpl(this._self, this._then);

  final SoldLine _self;
  final $Res Function(SoldLine) _then;

/// Create a copy of SoldLine
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? itemId = null,Object? code = null,Object? title = null,Object? buyerId = null,Object? priceMillimes = null,Object? byAuction = null,}) {
  return _then(SoldLine(
itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,buyerId: null == buyerId ? _self.buyerId : buyerId // ignore: cast_nullable_to_non_nullable
as String,priceMillimes: null == priceMillimes ? _self.priceMillimes : priceMillimes // ignore: cast_nullable_to_non_nullable
as int,byAuction: null == byAuction ? _self.byAuction : byAuction // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [SoldLine].
extension SoldLinePatterns on SoldLine {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SoldLine value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SoldLine() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SoldLine value)  $default,){
final _that = this;
switch (_that) {
case _SoldLine():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SoldLine value)?  $default,){
final _that = this;
switch (_that) {
case _SoldLine() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String itemId,  int code,  String title,  String buyerId,  int priceMillimes,  bool byAuction)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SoldLine() when $default != null:
return $default(_that.itemId,_that.code,_that.title,_that.buyerId,_that.priceMillimes,_that.byAuction);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String itemId,  int code,  String title,  String buyerId,  int priceMillimes,  bool byAuction)  $default,) {final _that = this;
switch (_that) {
case _SoldLine():
return $default(_that.itemId,_that.code,_that.title,_that.buyerId,_that.priceMillimes,_that.byAuction);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String itemId,  int code,  String title,  String buyerId,  int priceMillimes,  bool byAuction)?  $default,) {final _that = this;
switch (_that) {
case _SoldLine() when $default != null:
return $default(_that.itemId,_that.code,_that.title,_that.buyerId,_that.priceMillimes,_that.byAuction);case _:
  return null;

}
}

}

/// @nodoc


class _SoldLine implements SoldLine {
  const _SoldLine({required this.itemId, required this.code, required this.title, required this.buyerId, required this.priceMillimes, required this.byAuction});
  

@override final  String itemId;
@override final  int code;
@override final  String title;
@override final  String buyerId;
@override final  int priceMillimes;
@override final  bool byAuction;

/// Create a copy of SoldLine
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SoldLineCopyWith<_SoldLine> get copyWith => __$SoldLineCopyWithImpl<_SoldLine>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SoldLine&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.code, code) || other.code == code)&&(identical(other.title, title) || other.title == title)&&(identical(other.buyerId, buyerId) || other.buyerId == buyerId)&&(identical(other.priceMillimes, priceMillimes) || other.priceMillimes == priceMillimes)&&(identical(other.byAuction, byAuction) || other.byAuction == byAuction));
}


@override
int get hashCode {
    return Object.hash(runtimeType,itemId,code,title,buyerId,priceMillimes,byAuction);
}

@override
String toString() {
    return 'SoldLine(itemId: $itemId, code: $code, title: $title, buyerId: $buyerId, priceMillimes: $priceMillimes, byAuction: $byAuction)';
}


}

/// @nodoc
abstract mixin class _$SoldLineCopyWith<$Res> implements $SoldLineCopyWith<$Res> {
  factory _$SoldLineCopyWith(_SoldLine value, $Res Function(_SoldLine) _then) = __$SoldLineCopyWithImpl;
@override @useResult
$Res call({
 String itemId, int code, String title, String buyerId, int priceMillimes, bool byAuction
});




}
/// @nodoc
class __$SoldLineCopyWithImpl<$Res>
    implements _$SoldLineCopyWith<$Res> {
  __$SoldLineCopyWithImpl(this._self, this._then);

  final _SoldLine _self;
  final $Res Function(_SoldLine) _then;

/// Create a copy of SoldLine
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? itemId = null,Object? code = null,Object? title = null,Object? buyerId = null,Object? priceMillimes = null,Object? byAuction = null,}) {
  return _then(_SoldLine(
itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,buyerId: null == buyerId ? _self.buyerId : buyerId // ignore: cast_nullable_to_non_nullable
as String,priceMillimes: null == priceMillimes ? _self.priceMillimes : priceMillimes // ignore: cast_nullable_to_non_nullable
as int,byAuction: null == byAuction ? _self.byAuction : byAuction // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}

/// @nodoc
mixin _$LiveBuyer {

 String get buyerId; int get itemCount; int get totalMillimes;
/// Create a copy of LiveBuyer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LiveBuyerCopyWith<LiveBuyer> get copyWith => _$LiveBuyerCopyWithImpl<LiveBuyer>(this as LiveBuyer, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LiveBuyer;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LiveBuyer&&(identical(other.buyerId, _this.buyerId) || other.buyerId == _this.buyerId)&&(identical(other.itemCount, _this.itemCount) || other.itemCount == _this.itemCount)&&(identical(other.totalMillimes, _this.totalMillimes) || other.totalMillimes == _this.totalMillimes));
}


@override
int get hashCode {
  final _this = this as LiveBuyer;
  return Object.hash(runtimeType,_this.buyerId,_this.itemCount,_this.totalMillimes);
}

@override
String toString() {
  final _this = this as LiveBuyer;
  return 'LiveBuyer(buyerId: ${_this.buyerId}, itemCount: ${_this.itemCount}, totalMillimes: ${_this.totalMillimes})';
}


}

/// @nodoc
abstract mixin class $LiveBuyerCopyWith<$Res>  {
  factory $LiveBuyerCopyWith(LiveBuyer value, $Res Function(LiveBuyer) _then) = _$LiveBuyerCopyWithImpl;
@useResult
$Res call({
 String buyerId, int itemCount, int totalMillimes
});




}
/// @nodoc
class _$LiveBuyerCopyWithImpl<$Res>
    implements $LiveBuyerCopyWith<$Res> {
  _$LiveBuyerCopyWithImpl(this._self, this._then);

  final LiveBuyer _self;
  final $Res Function(LiveBuyer) _then;

/// Create a copy of LiveBuyer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? buyerId = null,Object? itemCount = null,Object? totalMillimes = null,}) {
  return _then(LiveBuyer(
buyerId: null == buyerId ? _self.buyerId : buyerId // ignore: cast_nullable_to_non_nullable
as String,itemCount: null == itemCount ? _self.itemCount : itemCount // ignore: cast_nullable_to_non_nullable
as int,totalMillimes: null == totalMillimes ? _self.totalMillimes : totalMillimes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [LiveBuyer].
extension LiveBuyerPatterns on LiveBuyer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LiveBuyer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LiveBuyer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LiveBuyer value)  $default,){
final _that = this;
switch (_that) {
case _LiveBuyer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LiveBuyer value)?  $default,){
final _that = this;
switch (_that) {
case _LiveBuyer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String buyerId,  int itemCount,  int totalMillimes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LiveBuyer() when $default != null:
return $default(_that.buyerId,_that.itemCount,_that.totalMillimes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String buyerId,  int itemCount,  int totalMillimes)  $default,) {final _that = this;
switch (_that) {
case _LiveBuyer():
return $default(_that.buyerId,_that.itemCount,_that.totalMillimes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String buyerId,  int itemCount,  int totalMillimes)?  $default,) {final _that = this;
switch (_that) {
case _LiveBuyer() when $default != null:
return $default(_that.buyerId,_that.itemCount,_that.totalMillimes);case _:
  return null;

}
}

}

/// @nodoc


class _LiveBuyer implements LiveBuyer {
  const _LiveBuyer({required this.buyerId, required this.itemCount, required this.totalMillimes});
  

@override final  String buyerId;
@override final  int itemCount;
@override final  int totalMillimes;

/// Create a copy of LiveBuyer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LiveBuyerCopyWith<_LiveBuyer> get copyWith => __$LiveBuyerCopyWithImpl<_LiveBuyer>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LiveBuyer&&(identical(other.buyerId, buyerId) || other.buyerId == buyerId)&&(identical(other.itemCount, itemCount) || other.itemCount == itemCount)&&(identical(other.totalMillimes, totalMillimes) || other.totalMillimes == totalMillimes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,buyerId,itemCount,totalMillimes);
}

@override
String toString() {
    return 'LiveBuyer(buyerId: $buyerId, itemCount: $itemCount, totalMillimes: $totalMillimes)';
}


}

/// @nodoc
abstract mixin class _$LiveBuyerCopyWith<$Res> implements $LiveBuyerCopyWith<$Res> {
  factory _$LiveBuyerCopyWith(_LiveBuyer value, $Res Function(_LiveBuyer) _then) = __$LiveBuyerCopyWithImpl;
@override @useResult
$Res call({
 String buyerId, int itemCount, int totalMillimes
});




}
/// @nodoc
class __$LiveBuyerCopyWithImpl<$Res>
    implements _$LiveBuyerCopyWith<$Res> {
  __$LiveBuyerCopyWithImpl(this._self, this._then);

  final _LiveBuyer _self;
  final $Res Function(_LiveBuyer) _then;

/// Create a copy of LiveBuyer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? buyerId = null,Object? itemCount = null,Object? totalMillimes = null,}) {
  return _then(_LiveBuyer(
buyerId: null == buyerId ? _self.buyerId : buyerId // ignore: cast_nullable_to_non_nullable
as String,itemCount: null == itemCount ? _self.itemCount : itemCount // ignore: cast_nullable_to_non_nullable
as int,totalMillimes: null == totalMillimes ? _self.totalMillimes : totalMillimes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$LiveSummary {

 Duration? get duration; int get peakViewers; List<SoldLine> get sold;/// Products shown in the live that nobody holds.
 List<SellerItem> get unsold; List<Auction> get auctions;/// Biggest spender first.
 List<LiveBuyer> get buyers;/// Sum of the prices of [sold].
 int get orderValueMillimes;/// Delivery fees on the live's orders that are still going ahead.
 int get deliveryFeesMillimes; int get buyNowRequests; int get commentCount; int get reactionCount;
/// Create a copy of LiveSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LiveSummaryCopyWith<LiveSummary> get copyWith => _$LiveSummaryCopyWithImpl<LiveSummary>(this as LiveSummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LiveSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LiveSummary&&(identical(other.duration, _this.duration) || other.duration == _this.duration)&&(identical(other.peakViewers, _this.peakViewers) || other.peakViewers == _this.peakViewers)&&const DeepCollectionEquality().equals(other.sold, _this.sold)&&const DeepCollectionEquality().equals(other.unsold, _this.unsold)&&const DeepCollectionEquality().equals(other.auctions, _this.auctions)&&const DeepCollectionEquality().equals(other.buyers, _this.buyers)&&(identical(other.orderValueMillimes, _this.orderValueMillimes) || other.orderValueMillimes == _this.orderValueMillimes)&&(identical(other.deliveryFeesMillimes, _this.deliveryFeesMillimes) || other.deliveryFeesMillimes == _this.deliveryFeesMillimes)&&(identical(other.buyNowRequests, _this.buyNowRequests) || other.buyNowRequests == _this.buyNowRequests)&&(identical(other.commentCount, _this.commentCount) || other.commentCount == _this.commentCount)&&(identical(other.reactionCount, _this.reactionCount) || other.reactionCount == _this.reactionCount));
}


@override
int get hashCode {
  final _this = this as LiveSummary;
  return Object.hash(runtimeType,_this.duration,_this.peakViewers,const DeepCollectionEquality().hash(_this.sold),const DeepCollectionEquality().hash(_this.unsold),const DeepCollectionEquality().hash(_this.auctions),const DeepCollectionEquality().hash(_this.buyers),_this.orderValueMillimes,_this.deliveryFeesMillimes,_this.buyNowRequests,_this.commentCount,_this.reactionCount);
}

@override
String toString() {
  final _this = this as LiveSummary;
  return 'LiveSummary(duration: ${_this.duration}, peakViewers: ${_this.peakViewers}, sold: ${_this.sold}, unsold: ${_this.unsold}, auctions: ${_this.auctions}, buyers: ${_this.buyers}, orderValueMillimes: ${_this.orderValueMillimes}, deliveryFeesMillimes: ${_this.deliveryFeesMillimes}, buyNowRequests: ${_this.buyNowRequests}, commentCount: ${_this.commentCount}, reactionCount: ${_this.reactionCount})';
}


}

/// @nodoc
abstract mixin class $LiveSummaryCopyWith<$Res>  {
  factory $LiveSummaryCopyWith(LiveSummary value, $Res Function(LiveSummary) _then) = _$LiveSummaryCopyWithImpl;
@useResult
$Res call({
 Duration? duration, int peakViewers, List<SoldLine> sold, List<SellerItem> unsold, List<Auction> auctions, List<LiveBuyer> buyers, int orderValueMillimes, int deliveryFeesMillimes, int buyNowRequests, int commentCount, int reactionCount
});




}
/// @nodoc
class _$LiveSummaryCopyWithImpl<$Res>
    implements $LiveSummaryCopyWith<$Res> {
  _$LiveSummaryCopyWithImpl(this._self, this._then);

  final LiveSummary _self;
  final $Res Function(LiveSummary) _then;

/// Create a copy of LiveSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? duration = freezed,Object? peakViewers = null,Object? sold = null,Object? unsold = null,Object? auctions = null,Object? buyers = null,Object? orderValueMillimes = null,Object? deliveryFeesMillimes = null,Object? buyNowRequests = null,Object? commentCount = null,Object? reactionCount = null,}) {
  return _then(LiveSummary(
duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration?,peakViewers: null == peakViewers ? _self.peakViewers : peakViewers // ignore: cast_nullable_to_non_nullable
as int,sold: null == sold ? _self.sold : sold // ignore: cast_nullable_to_non_nullable
as List<SoldLine>,unsold: null == unsold ? _self.unsold : unsold // ignore: cast_nullable_to_non_nullable
as List<SellerItem>,auctions: null == auctions ? _self.auctions : auctions // ignore: cast_nullable_to_non_nullable
as List<Auction>,buyers: null == buyers ? _self.buyers : buyers // ignore: cast_nullable_to_non_nullable
as List<LiveBuyer>,orderValueMillimes: null == orderValueMillimes ? _self.orderValueMillimes : orderValueMillimes // ignore: cast_nullable_to_non_nullable
as int,deliveryFeesMillimes: null == deliveryFeesMillimes ? _self.deliveryFeesMillimes : deliveryFeesMillimes // ignore: cast_nullable_to_non_nullable
as int,buyNowRequests: null == buyNowRequests ? _self.buyNowRequests : buyNowRequests // ignore: cast_nullable_to_non_nullable
as int,commentCount: null == commentCount ? _self.commentCount : commentCount // ignore: cast_nullable_to_non_nullable
as int,reactionCount: null == reactionCount ? _self.reactionCount : reactionCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [LiveSummary].
extension LiveSummaryPatterns on LiveSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LiveSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LiveSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LiveSummary value)  $default,){
final _that = this;
switch (_that) {
case _LiveSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LiveSummary value)?  $default,){
final _that = this;
switch (_that) {
case _LiveSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Duration? duration,  int peakViewers,  List<SoldLine> sold,  List<SellerItem> unsold,  List<Auction> auctions,  List<LiveBuyer> buyers,  int orderValueMillimes,  int deliveryFeesMillimes,  int buyNowRequests,  int commentCount,  int reactionCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LiveSummary() when $default != null:
return $default(_that.duration,_that.peakViewers,_that.sold,_that.unsold,_that.auctions,_that.buyers,_that.orderValueMillimes,_that.deliveryFeesMillimes,_that.buyNowRequests,_that.commentCount,_that.reactionCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Duration? duration,  int peakViewers,  List<SoldLine> sold,  List<SellerItem> unsold,  List<Auction> auctions,  List<LiveBuyer> buyers,  int orderValueMillimes,  int deliveryFeesMillimes,  int buyNowRequests,  int commentCount,  int reactionCount)  $default,) {final _that = this;
switch (_that) {
case _LiveSummary():
return $default(_that.duration,_that.peakViewers,_that.sold,_that.unsold,_that.auctions,_that.buyers,_that.orderValueMillimes,_that.deliveryFeesMillimes,_that.buyNowRequests,_that.commentCount,_that.reactionCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Duration? duration,  int peakViewers,  List<SoldLine> sold,  List<SellerItem> unsold,  List<Auction> auctions,  List<LiveBuyer> buyers,  int orderValueMillimes,  int deliveryFeesMillimes,  int buyNowRequests,  int commentCount,  int reactionCount)?  $default,) {final _that = this;
switch (_that) {
case _LiveSummary() when $default != null:
return $default(_that.duration,_that.peakViewers,_that.sold,_that.unsold,_that.auctions,_that.buyers,_that.orderValueMillimes,_that.deliveryFeesMillimes,_that.buyNowRequests,_that.commentCount,_that.reactionCount);case _:
  return null;

}
}

}

/// @nodoc


class _LiveSummary extends LiveSummary {
  const _LiveSummary({required this.duration, required this.peakViewers, required  List<SoldLine> sold, required  List<SellerItem> unsold, required  List<Auction> auctions, required  List<LiveBuyer> buyers, required this.orderValueMillimes, required this.deliveryFeesMillimes, required this.buyNowRequests, required this.commentCount, required this.reactionCount}): _sold = sold,_unsold = unsold,_auctions = auctions,_buyers = buyers,super._();
  

@override final  Duration? duration;
@override final  int peakViewers;
 final  List<SoldLine> _sold;
@override List<SoldLine> get sold {
  if (_sold is EqualUnmodifiableListView) return _sold;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_sold);
}

/// Products shown in the live that nobody holds.
 final  List<SellerItem> _unsold;
/// Products shown in the live that nobody holds.
@override List<SellerItem> get unsold {
  if (_unsold is EqualUnmodifiableListView) return _unsold;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_unsold);
}

 final  List<Auction> _auctions;
@override List<Auction> get auctions {
  if (_auctions is EqualUnmodifiableListView) return _auctions;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_auctions);
}

/// Biggest spender first.
 final  List<LiveBuyer> _buyers;
/// Biggest spender first.
@override List<LiveBuyer> get buyers {
  if (_buyers is EqualUnmodifiableListView) return _buyers;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_buyers);
}

/// Sum of the prices of [sold].
@override final  int orderValueMillimes;
/// Delivery fees on the live's orders that are still going ahead.
@override final  int deliveryFeesMillimes;
@override final  int buyNowRequests;
@override final  int commentCount;
@override final  int reactionCount;

/// Create a copy of LiveSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LiveSummaryCopyWith<_LiveSummary> get copyWith => __$LiveSummaryCopyWithImpl<_LiveSummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LiveSummary&&(identical(other.duration, duration) || other.duration == duration)&&(identical(other.peakViewers, peakViewers) || other.peakViewers == peakViewers)&&const DeepCollectionEquality().equals(other.sold, _sold)&&const DeepCollectionEquality().equals(other.unsold, _unsold)&&const DeepCollectionEquality().equals(other.auctions, _auctions)&&const DeepCollectionEquality().equals(other.buyers, _buyers)&&(identical(other.orderValueMillimes, orderValueMillimes) || other.orderValueMillimes == orderValueMillimes)&&(identical(other.deliveryFeesMillimes, deliveryFeesMillimes) || other.deliveryFeesMillimes == deliveryFeesMillimes)&&(identical(other.buyNowRequests, buyNowRequests) || other.buyNowRequests == buyNowRequests)&&(identical(other.commentCount, commentCount) || other.commentCount == commentCount)&&(identical(other.reactionCount, reactionCount) || other.reactionCount == reactionCount));
}


@override
int get hashCode {
    return Object.hash(runtimeType,duration,peakViewers,const DeepCollectionEquality().hash(_sold),const DeepCollectionEquality().hash(_unsold),const DeepCollectionEquality().hash(_auctions),const DeepCollectionEquality().hash(_buyers),orderValueMillimes,deliveryFeesMillimes,buyNowRequests,commentCount,reactionCount);
}

@override
String toString() {
    return 'LiveSummary(duration: $duration, peakViewers: $peakViewers, sold: $sold, unsold: $unsold, auctions: $auctions, buyers: $buyers, orderValueMillimes: $orderValueMillimes, deliveryFeesMillimes: $deliveryFeesMillimes, buyNowRequests: $buyNowRequests, commentCount: $commentCount, reactionCount: $reactionCount)';
}


}

/// @nodoc
abstract mixin class _$LiveSummaryCopyWith<$Res> implements $LiveSummaryCopyWith<$Res> {
  factory _$LiveSummaryCopyWith(_LiveSummary value, $Res Function(_LiveSummary) _then) = __$LiveSummaryCopyWithImpl;
@override @useResult
$Res call({
 Duration? duration, int peakViewers, List<SoldLine> sold, List<SellerItem> unsold, List<Auction> auctions, List<LiveBuyer> buyers, int orderValueMillimes, int deliveryFeesMillimes, int buyNowRequests, int commentCount, int reactionCount
});




}
/// @nodoc
class __$LiveSummaryCopyWithImpl<$Res>
    implements _$LiveSummaryCopyWith<$Res> {
  __$LiveSummaryCopyWithImpl(this._self, this._then);

  final _LiveSummary _self;
  final $Res Function(_LiveSummary) _then;

/// Create a copy of LiveSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? duration = freezed,Object? peakViewers = null,Object? sold = null,Object? unsold = null,Object? auctions = null,Object? buyers = null,Object? orderValueMillimes = null,Object? deliveryFeesMillimes = null,Object? buyNowRequests = null,Object? commentCount = null,Object? reactionCount = null,}) {
  return _then(_LiveSummary(
duration: freezed == duration ? _self.duration : duration // ignore: cast_nullable_to_non_nullable
as Duration?,peakViewers: null == peakViewers ? _self.peakViewers : peakViewers // ignore: cast_nullable_to_non_nullable
as int,sold: null == sold ? _self._sold : sold // ignore: cast_nullable_to_non_nullable
as List<SoldLine>,unsold: null == unsold ? _self._unsold : unsold // ignore: cast_nullable_to_non_nullable
as List<SellerItem>,auctions: null == auctions ? _self._auctions : auctions // ignore: cast_nullable_to_non_nullable
as List<Auction>,buyers: null == buyers ? _self._buyers : buyers // ignore: cast_nullable_to_non_nullable
as List<LiveBuyer>,orderValueMillimes: null == orderValueMillimes ? _self.orderValueMillimes : orderValueMillimes // ignore: cast_nullable_to_non_nullable
as int,deliveryFeesMillimes: null == deliveryFeesMillimes ? _self.deliveryFeesMillimes : deliveryFeesMillimes // ignore: cast_nullable_to_non_nullable
as int,buyNowRequests: null == buyNowRequests ? _self.buyNowRequests : buyNowRequests // ignore: cast_nullable_to_non_nullable
as int,commentCount: null == commentCount ? _self.commentCount : commentCount // ignore: cast_nullable_to_non_nullable
as int,reactionCount: null == reactionCount ? _self.reactionCount : reactionCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
