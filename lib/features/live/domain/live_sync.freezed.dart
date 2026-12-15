// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'live_sync.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$ItemTick {

 int get priceMillimes; int get stock;
/// Create a copy of ItemTick
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItemTickCopyWith<ItemTick> get copyWith => _$ItemTickCopyWithImpl<ItemTick>(this as ItemTick, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ItemTick;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ItemTick&&(identical(other.priceMillimes, _this.priceMillimes) || other.priceMillimes == _this.priceMillimes)&&(identical(other.stock, _this.stock) || other.stock == _this.stock));
}


@override
int get hashCode {
  final _this = this as ItemTick;
  return Object.hash(runtimeType,_this.priceMillimes,_this.stock);
}

@override
String toString() {
  final _this = this as ItemTick;
  return 'ItemTick(priceMillimes: ${_this.priceMillimes}, stock: ${_this.stock})';
}


}

/// @nodoc
abstract mixin class $ItemTickCopyWith<$Res>  {
  factory $ItemTickCopyWith(ItemTick value, $Res Function(ItemTick) _then) = _$ItemTickCopyWithImpl;
@useResult
$Res call({
 int priceMillimes, int stock
});




}
/// @nodoc
class _$ItemTickCopyWithImpl<$Res>
    implements $ItemTickCopyWith<$Res> {
  _$ItemTickCopyWithImpl(this._self, this._then);

  final ItemTick _self;
  final $Res Function(ItemTick) _then;

/// Create a copy of ItemTick
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? priceMillimes = null,Object? stock = null,}) {
  return _then(ItemTick(
priceMillimes: null == priceMillimes ? _self.priceMillimes : priceMillimes // ignore: cast_nullable_to_non_nullable
as int,stock: null == stock ? _self.stock : stock // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [ItemTick].
extension ItemTickPatterns on ItemTick {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ItemTick value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ItemTick() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ItemTick value)  $default,){
final _that = this;
switch (_that) {
case _ItemTick():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ItemTick value)?  $default,){
final _that = this;
switch (_that) {
case _ItemTick() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int priceMillimes,  int stock)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ItemTick() when $default != null:
return $default(_that.priceMillimes,_that.stock);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int priceMillimes,  int stock)  $default,) {final _that = this;
switch (_that) {
case _ItemTick():
return $default(_that.priceMillimes,_that.stock);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int priceMillimes,  int stock)?  $default,) {final _that = this;
switch (_that) {
case _ItemTick() when $default != null:
return $default(_that.priceMillimes,_that.stock);case _:
  return null;

}
}

}

/// @nodoc


class _ItemTick implements ItemTick {
  const _ItemTick({required this.priceMillimes, required this.stock});
  

@override final  int priceMillimes;
@override final  int stock;

/// Create a copy of ItemTick
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ItemTickCopyWith<_ItemTick> get copyWith => __$ItemTickCopyWithImpl<_ItemTick>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ItemTick&&(identical(other.priceMillimes, priceMillimes) || other.priceMillimes == priceMillimes)&&(identical(other.stock, stock) || other.stock == stock));
}


@override
int get hashCode {
    return Object.hash(runtimeType,priceMillimes,stock);
}

@override
String toString() {
    return 'ItemTick(priceMillimes: $priceMillimes, stock: $stock)';
}


}

/// @nodoc
abstract mixin class _$ItemTickCopyWith<$Res> implements $ItemTickCopyWith<$Res> {
  factory _$ItemTickCopyWith(_ItemTick value, $Res Function(_ItemTick) _then) = __$ItemTickCopyWithImpl;
@override @useResult
$Res call({
 int priceMillimes, int stock
});




}
/// @nodoc
class __$ItemTickCopyWithImpl<$Res>
    implements _$ItemTickCopyWith<$Res> {
  __$ItemTickCopyWithImpl(this._self, this._then);

  final _ItemTick _self;
  final $Res Function(_ItemTick) _then;

/// Create a copy of ItemTick
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? priceMillimes = null,Object? stock = null,}) {
  return _then(_ItemTick(
priceMillimes: null == priceMillimes ? _self.priceMillimes : priceMillimes // ignore: cast_nullable_to_non_nullable
as int,stock: null == stock ? _self.stock : stock // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$LiveState {

 String get liveId;/// Server time of the snapshot.
 DateTime get asOf; String? get pinnedItemId; Map<String, ItemTick> get items; Auction? get auction; Map<String, Purchase> get purchases; int get viewerCount; List<ChatMessage> get chat; Map<String, DateTime> get seenAt;/// True while the connection is down or a new snapshot is on its way:
/// what is shown may be behind.
 bool get stale;
/// Create a copy of LiveState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LiveStateCopyWith<LiveState> get copyWith => _$LiveStateCopyWithImpl<LiveState>(this as LiveState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LiveState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LiveState&&(identical(other.liveId, _this.liveId) || other.liveId == _this.liveId)&&(identical(other.asOf, _this.asOf) || other.asOf == _this.asOf)&&(identical(other.pinnedItemId, _this.pinnedItemId) || other.pinnedItemId == _this.pinnedItemId)&&const DeepCollectionEquality().equals(other.items, _this.items)&&(identical(other.auction, _this.auction) || other.auction == _this.auction)&&const DeepCollectionEquality().equals(other.purchases, _this.purchases)&&(identical(other.viewerCount, _this.viewerCount) || other.viewerCount == _this.viewerCount)&&const DeepCollectionEquality().equals(other.chat, _this.chat)&&const DeepCollectionEquality().equals(other.seenAt, _this.seenAt)&&(identical(other.stale, _this.stale) || other.stale == _this.stale));
}


@override
int get hashCode {
  final _this = this as LiveState;
  return Object.hash(runtimeType,_this.liveId,_this.asOf,_this.pinnedItemId,const DeepCollectionEquality().hash(_this.items),_this.auction,const DeepCollectionEquality().hash(_this.purchases),_this.viewerCount,const DeepCollectionEquality().hash(_this.chat),const DeepCollectionEquality().hash(_this.seenAt),_this.stale);
}

@override
String toString() {
  final _this = this as LiveState;
  return 'LiveState(liveId: ${_this.liveId}, asOf: ${_this.asOf}, pinnedItemId: ${_this.pinnedItemId}, items: ${_this.items}, auction: ${_this.auction}, purchases: ${_this.purchases}, viewerCount: ${_this.viewerCount}, chat: ${_this.chat}, seenAt: ${_this.seenAt}, stale: ${_this.stale})';
}


}

/// @nodoc
abstract mixin class $LiveStateCopyWith<$Res>  {
  factory $LiveStateCopyWith(LiveState value, $Res Function(LiveState) _then) = _$LiveStateCopyWithImpl;
@useResult
$Res call({
 String liveId, DateTime asOf, String? pinnedItemId, Map<String, ItemTick> items, Auction? auction, Map<String, Purchase> purchases, int viewerCount, List<ChatMessage> chat, Map<String, DateTime> seenAt, bool stale
});


$AuctionCopyWith<$Res>? get auction;

}
/// @nodoc
class _$LiveStateCopyWithImpl<$Res>
    implements $LiveStateCopyWith<$Res> {
  _$LiveStateCopyWithImpl(this._self, this._then);

  final LiveState _self;
  final $Res Function(LiveState) _then;

/// Create a copy of LiveState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? liveId = null,Object? asOf = null,Object? pinnedItemId = freezed,Object? items = null,Object? auction = freezed,Object? purchases = null,Object? viewerCount = null,Object? chat = null,Object? seenAt = null,Object? stale = null,}) {
  return _then(LiveState(
liveId: null == liveId ? _self.liveId : liveId // ignore: cast_nullable_to_non_nullable
as String,asOf: null == asOf ? _self.asOf : asOf // ignore: cast_nullable_to_non_nullable
as DateTime,pinnedItemId: freezed == pinnedItemId ? _self.pinnedItemId : pinnedItemId // ignore: cast_nullable_to_non_nullable
as String?,items: null == items ? _self.items : items // ignore: cast_nullable_to_non_nullable
as Map<String, ItemTick>,auction: freezed == auction ? _self.auction : auction // ignore: cast_nullable_to_non_nullable
as Auction?,purchases: null == purchases ? _self.purchases : purchases // ignore: cast_nullable_to_non_nullable
as Map<String, Purchase>,viewerCount: null == viewerCount ? _self.viewerCount : viewerCount // ignore: cast_nullable_to_non_nullable
as int,chat: null == chat ? _self.chat : chat // ignore: cast_nullable_to_non_nullable
as List<ChatMessage>,seenAt: null == seenAt ? _self.seenAt : seenAt // ignore: cast_nullable_to_non_nullable
as Map<String, DateTime>,stale: null == stale ? _self.stale : stale // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}
/// Create a copy of LiveState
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


/// Adds pattern-matching-related methods to [LiveState].
extension LiveStatePatterns on LiveState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _LiveState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _LiveState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _LiveState value)  $default,){
final _that = this;
switch (_that) {
case _LiveState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _LiveState value)?  $default,){
final _that = this;
switch (_that) {
case _LiveState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String liveId,  DateTime asOf,  String? pinnedItemId,  Map<String, ItemTick> items,  Auction? auction,  Map<String, Purchase> purchases,  int viewerCount,  List<ChatMessage> chat,  Map<String, DateTime> seenAt,  bool stale)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _LiveState() when $default != null:
return $default(_that.liveId,_that.asOf,_that.pinnedItemId,_that.items,_that.auction,_that.purchases,_that.viewerCount,_that.chat,_that.seenAt,_that.stale);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String liveId,  DateTime asOf,  String? pinnedItemId,  Map<String, ItemTick> items,  Auction? auction,  Map<String, Purchase> purchases,  int viewerCount,  List<ChatMessage> chat,  Map<String, DateTime> seenAt,  bool stale)  $default,) {final _that = this;
switch (_that) {
case _LiveState():
return $default(_that.liveId,_that.asOf,_that.pinnedItemId,_that.items,_that.auction,_that.purchases,_that.viewerCount,_that.chat,_that.seenAt,_that.stale);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String liveId,  DateTime asOf,  String? pinnedItemId,  Map<String, ItemTick> items,  Auction? auction,  Map<String, Purchase> purchases,  int viewerCount,  List<ChatMessage> chat,  Map<String, DateTime> seenAt,  bool stale)?  $default,) {final _that = this;
switch (_that) {
case _LiveState() when $default != null:
return $default(_that.liveId,_that.asOf,_that.pinnedItemId,_that.items,_that.auction,_that.purchases,_that.viewerCount,_that.chat,_that.seenAt,_that.stale);case _:
  return null;

}
}

}

/// @nodoc


class _LiveState implements LiveState {
  const _LiveState({required this.liveId, required this.asOf, this.pinnedItemId,  Map<String, ItemTick> items = const <String, ItemTick>{}, this.auction,  Map<String, Purchase> purchases = const <String, Purchase>{}, this.viewerCount = 0,  List<ChatMessage> chat = const <ChatMessage>[],  Map<String, DateTime> seenAt = const <String, DateTime>{}, this.stale = false}): _items = items,_purchases = purchases,_chat = chat,_seenAt = seenAt;
  

@override final  String liveId;
/// Server time of the snapshot.
@override final  DateTime asOf;
@override final  String? pinnedItemId;
 final  Map<String, ItemTick> _items;
@override@JsonKey() Map<String, ItemTick> get items {
  if (_items is EqualUnmodifiableMapView) return _items;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_items);
}

@override final  Auction? auction;
 final  Map<String, Purchase> _purchases;
@override@JsonKey() Map<String, Purchase> get purchases {
  if (_purchases is EqualUnmodifiableMapView) return _purchases;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_purchases);
}

@override@JsonKey() final  int viewerCount;
 final  List<ChatMessage> _chat;
@override@JsonKey() List<ChatMessage> get chat {
  if (_chat is EqualUnmodifiableListView) return _chat;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_chat);
}

 final  Map<String, DateTime> _seenAt;
@override@JsonKey() Map<String, DateTime> get seenAt {
  if (_seenAt is EqualUnmodifiableMapView) return _seenAt;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_seenAt);
}

/// True while the connection is down or a new snapshot is on its way:
/// what is shown may be behind.
@override@JsonKey() final  bool stale;

/// Create a copy of LiveState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$LiveStateCopyWith<_LiveState> get copyWith => __$LiveStateCopyWithImpl<_LiveState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _LiveState&&(identical(other.liveId, liveId) || other.liveId == liveId)&&(identical(other.asOf, asOf) || other.asOf == asOf)&&(identical(other.pinnedItemId, pinnedItemId) || other.pinnedItemId == pinnedItemId)&&const DeepCollectionEquality().equals(other.items, _items)&&(identical(other.auction, auction) || other.auction == auction)&&const DeepCollectionEquality().equals(other.purchases, _purchases)&&(identical(other.viewerCount, viewerCount) || other.viewerCount == viewerCount)&&const DeepCollectionEquality().equals(other.chat, _chat)&&const DeepCollectionEquality().equals(other.seenAt, _seenAt)&&(identical(other.stale, stale) || other.stale == stale));
}


@override
int get hashCode {
    return Object.hash(runtimeType,liveId,asOf,pinnedItemId,const DeepCollectionEquality().hash(_items),auction,const DeepCollectionEquality().hash(_purchases),viewerCount,const DeepCollectionEquality().hash(_chat),const DeepCollectionEquality().hash(_seenAt),stale);
}

@override
String toString() {
    return 'LiveState(liveId: $liveId, asOf: $asOf, pinnedItemId: $pinnedItemId, items: $items, auction: $auction, purchases: $purchases, viewerCount: $viewerCount, chat: $chat, seenAt: $seenAt, stale: $stale)';
}


}

/// @nodoc
abstract mixin class _$LiveStateCopyWith<$Res> implements $LiveStateCopyWith<$Res> {
  factory _$LiveStateCopyWith(_LiveState value, $Res Function(_LiveState) _then) = __$LiveStateCopyWithImpl;
@override @useResult
$Res call({
 String liveId, DateTime asOf, String? pinnedItemId, Map<String, ItemTick> items, Auction? auction, Map<String, Purchase> purchases, int viewerCount, List<ChatMessage> chat, Map<String, DateTime> seenAt, bool stale
});


@override $AuctionCopyWith<$Res>? get auction;

}
/// @nodoc
class __$LiveStateCopyWithImpl<$Res>
    implements _$LiveStateCopyWith<$Res> {
  __$LiveStateCopyWithImpl(this._self, this._then);

  final _LiveState _self;
  final $Res Function(_LiveState) _then;

/// Create a copy of LiveState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? liveId = null,Object? asOf = null,Object? pinnedItemId = freezed,Object? items = null,Object? auction = freezed,Object? purchases = null,Object? viewerCount = null,Object? chat = null,Object? seenAt = null,Object? stale = null,}) {
  return _then(_LiveState(
liveId: null == liveId ? _self.liveId : liveId // ignore: cast_nullable_to_non_nullable
as String,asOf: null == asOf ? _self.asOf : asOf // ignore: cast_nullable_to_non_nullable
as DateTime,pinnedItemId: freezed == pinnedItemId ? _self.pinnedItemId : pinnedItemId // ignore: cast_nullable_to_non_nullable
as String?,items: null == items ? _self._items : items // ignore: cast_nullable_to_non_nullable
as Map<String, ItemTick>,auction: freezed == auction ? _self.auction : auction // ignore: cast_nullable_to_non_nullable
as Auction?,purchases: null == purchases ? _self._purchases : purchases // ignore: cast_nullable_to_non_nullable
as Map<String, Purchase>,viewerCount: null == viewerCount ? _self.viewerCount : viewerCount // ignore: cast_nullable_to_non_nullable
as int,chat: null == chat ? _self._chat : chat // ignore: cast_nullable_to_non_nullable
as List<ChatMessage>,seenAt: null == seenAt ? _self._seenAt : seenAt // ignore: cast_nullable_to_non_nullable
as Map<String, DateTime>,stale: null == stale ? _self.stale : stale // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

/// Create a copy of LiveState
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

/// @nodoc
mixin _$LiveEvent {

 DateTime get at;
/// Create a copy of LiveEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$LiveEventCopyWith<LiveEvent> get copyWith => _$LiveEventCopyWithImpl<LiveEvent>(this as LiveEvent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as LiveEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is LiveEvent&&(identical(other.at, _this.at) || other.at == _this.at));
}


@override
int get hashCode {
  final _this = this as LiveEvent;
  return Object.hash(runtimeType,_this.at);
}

@override
String toString() {
  final _this = this as LiveEvent;
  return 'LiveEvent(at: ${_this.at})';
}


}

/// @nodoc
abstract mixin class $LiveEventCopyWith<$Res>  {
  factory $LiveEventCopyWith(LiveEvent value, $Res Function(LiveEvent) _then) = _$LiveEventCopyWithImpl;
@useResult
$Res call({
 DateTime at
});




}
/// @nodoc
class _$LiveEventCopyWithImpl<$Res>
    implements $LiveEventCopyWith<$Res> {
  _$LiveEventCopyWithImpl(this._self, this._then);

  final LiveEvent _self;
  final $Res Function(LiveEvent) _then;

/// Create a copy of LiveEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? at = null,}) {
  return _then(_self.copyWith(
at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [LiveEvent].
extension LiveEventPatterns on LiveEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( PinnedEvent value)?  pinned,TResult Function( ItemEvent value)?  item,TResult Function( AuctionEvent value)?  auction,TResult Function( PurchaseEvent value)?  purchase,TResult Function( ViewersEvent value)?  viewers,TResult Function( ChatEvent value)?  chat,TResult Function( ReactionSent value)?  reaction,required TResult orElse(),}){
final _that = this;
switch (_that) {
case PinnedEvent() when pinned != null:
return pinned(_that);case ItemEvent() when item != null:
return item(_that);case AuctionEvent() when auction != null:
return auction(_that);case PurchaseEvent() when purchase != null:
return purchase(_that);case ViewersEvent() when viewers != null:
return viewers(_that);case ChatEvent() when chat != null:
return chat(_that);case ReactionSent() when reaction != null:
return reaction(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( PinnedEvent value)  pinned,required TResult Function( ItemEvent value)  item,required TResult Function( AuctionEvent value)  auction,required TResult Function( PurchaseEvent value)  purchase,required TResult Function( ViewersEvent value)  viewers,required TResult Function( ChatEvent value)  chat,required TResult Function( ReactionSent value)  reaction,}){
final _that = this;
switch (_that) {
case PinnedEvent():
return pinned(_that);case ItemEvent():
return item(_that);case AuctionEvent():
return auction(_that);case PurchaseEvent():
return purchase(_that);case ViewersEvent():
return viewers(_that);case ChatEvent():
return chat(_that);case ReactionSent():
return reaction(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( PinnedEvent value)?  pinned,TResult? Function( ItemEvent value)?  item,TResult? Function( AuctionEvent value)?  auction,TResult? Function( PurchaseEvent value)?  purchase,TResult? Function( ViewersEvent value)?  viewers,TResult? Function( ChatEvent value)?  chat,TResult? Function( ReactionSent value)?  reaction,}){
final _that = this;
switch (_that) {
case PinnedEvent() when pinned != null:
return pinned(_that);case ItemEvent() when item != null:
return item(_that);case AuctionEvent() when auction != null:
return auction(_that);case PurchaseEvent() when purchase != null:
return purchase(_that);case ViewersEvent() when viewers != null:
return viewers(_that);case ChatEvent() when chat != null:
return chat(_that);case ReactionSent() when reaction != null:
return reaction(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( DateTime at,  String? itemId)?  pinned,TResult Function( DateTime at,  String itemId,  int priceMillimes,  int stock)?  item,TResult Function( DateTime at,  Auction auction)?  auction,TResult Function( DateTime at,  Purchase purchase)?  purchase,TResult Function( DateTime at,  int count)?  viewers,TResult Function( DateTime at,  ChatMessage message)?  chat,TResult Function( DateTime at,  Reaction reaction)?  reaction,required TResult orElse(),}) {final _that = this;
switch (_that) {
case PinnedEvent() when pinned != null:
return pinned(_that.at,_that.itemId);case ItemEvent() when item != null:
return item(_that.at,_that.itemId,_that.priceMillimes,_that.stock);case AuctionEvent() when auction != null:
return auction(_that.at,_that.auction);case PurchaseEvent() when purchase != null:
return purchase(_that.at,_that.purchase);case ViewersEvent() when viewers != null:
return viewers(_that.at,_that.count);case ChatEvent() when chat != null:
return chat(_that.at,_that.message);case ReactionSent() when reaction != null:
return reaction(_that.at,_that.reaction);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( DateTime at,  String? itemId)  pinned,required TResult Function( DateTime at,  String itemId,  int priceMillimes,  int stock)  item,required TResult Function( DateTime at,  Auction auction)  auction,required TResult Function( DateTime at,  Purchase purchase)  purchase,required TResult Function( DateTime at,  int count)  viewers,required TResult Function( DateTime at,  ChatMessage message)  chat,required TResult Function( DateTime at,  Reaction reaction)  reaction,}) {final _that = this;
switch (_that) {
case PinnedEvent():
return pinned(_that.at,_that.itemId);case ItemEvent():
return item(_that.at,_that.itemId,_that.priceMillimes,_that.stock);case AuctionEvent():
return auction(_that.at,_that.auction);case PurchaseEvent():
return purchase(_that.at,_that.purchase);case ViewersEvent():
return viewers(_that.at,_that.count);case ChatEvent():
return chat(_that.at,_that.message);case ReactionSent():
return reaction(_that.at,_that.reaction);}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( DateTime at,  String? itemId)?  pinned,TResult? Function( DateTime at,  String itemId,  int priceMillimes,  int stock)?  item,TResult? Function( DateTime at,  Auction auction)?  auction,TResult? Function( DateTime at,  Purchase purchase)?  purchase,TResult? Function( DateTime at,  int count)?  viewers,TResult? Function( DateTime at,  ChatMessage message)?  chat,TResult? Function( DateTime at,  Reaction reaction)?  reaction,}) {final _that = this;
switch (_that) {
case PinnedEvent() when pinned != null:
return pinned(_that.at,_that.itemId);case ItemEvent() when item != null:
return item(_that.at,_that.itemId,_that.priceMillimes,_that.stock);case AuctionEvent() when auction != null:
return auction(_that.at,_that.auction);case PurchaseEvent() when purchase != null:
return purchase(_that.at,_that.purchase);case ViewersEvent() when viewers != null:
return viewers(_that.at,_that.count);case ChatEvent() when chat != null:
return chat(_that.at,_that.message);case ReactionSent() when reaction != null:
return reaction(_that.at,_that.reaction);case _:
  return null;

}
}

}

/// @nodoc


class PinnedEvent implements LiveEvent {
  const PinnedEvent({required this.at, this.itemId});
  

@override final  DateTime at;
 final  String? itemId;

/// Create a copy of LiveEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PinnedEventCopyWith<PinnedEvent> get copyWith => _$PinnedEventCopyWithImpl<PinnedEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PinnedEvent&&(identical(other.at, at) || other.at == at)&&(identical(other.itemId, itemId) || other.itemId == itemId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,at,itemId);
}

@override
String toString() {
    return 'LiveEvent.pinned(at: $at, itemId: $itemId)';
}


}

/// @nodoc
abstract mixin class $PinnedEventCopyWith<$Res> implements $LiveEventCopyWith<$Res> {
  factory $PinnedEventCopyWith(PinnedEvent value, $Res Function(PinnedEvent) _then) = _$PinnedEventCopyWithImpl;
@override @useResult
$Res call({
 DateTime at, String? itemId
});




}
/// @nodoc
class _$PinnedEventCopyWithImpl<$Res>
    implements $PinnedEventCopyWith<$Res> {
  _$PinnedEventCopyWithImpl(this._self, this._then);

  final PinnedEvent _self;
  final $Res Function(PinnedEvent) _then;

/// Create a copy of LiveEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? at = null,Object? itemId = freezed,}) {
  return _then(PinnedEvent(
at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,itemId: freezed == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc


class ItemEvent implements LiveEvent {
  const ItemEvent({required this.at, required this.itemId, required this.priceMillimes, required this.stock});
  

@override final  DateTime at;
 final  String itemId;
 final  int priceMillimes;
 final  int stock;

/// Create a copy of LiveEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ItemEventCopyWith<ItemEvent> get copyWith => _$ItemEventCopyWithImpl<ItemEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ItemEvent&&(identical(other.at, at) || other.at == at)&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.priceMillimes, priceMillimes) || other.priceMillimes == priceMillimes)&&(identical(other.stock, stock) || other.stock == stock));
}


@override
int get hashCode {
    return Object.hash(runtimeType,at,itemId,priceMillimes,stock);
}

@override
String toString() {
    return 'LiveEvent.item(at: $at, itemId: $itemId, priceMillimes: $priceMillimes, stock: $stock)';
}


}

/// @nodoc
abstract mixin class $ItemEventCopyWith<$Res> implements $LiveEventCopyWith<$Res> {
  factory $ItemEventCopyWith(ItemEvent value, $Res Function(ItemEvent) _then) = _$ItemEventCopyWithImpl;
@override @useResult
$Res call({
 DateTime at, String itemId, int priceMillimes, int stock
});




}
/// @nodoc
class _$ItemEventCopyWithImpl<$Res>
    implements $ItemEventCopyWith<$Res> {
  _$ItemEventCopyWithImpl(this._self, this._then);

  final ItemEvent _self;
  final $Res Function(ItemEvent) _then;

/// Create a copy of LiveEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? at = null,Object? itemId = null,Object? priceMillimes = null,Object? stock = null,}) {
  return _then(ItemEvent(
at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,priceMillimes: null == priceMillimes ? _self.priceMillimes : priceMillimes // ignore: cast_nullable_to_non_nullable
as int,stock: null == stock ? _self.stock : stock // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class AuctionEvent implements LiveEvent {
  const AuctionEvent({required this.at, required this.auction});
  

@override final  DateTime at;
 final  Auction auction;

/// Create a copy of LiveEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AuctionEventCopyWith<AuctionEvent> get copyWith => _$AuctionEventCopyWithImpl<AuctionEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is AuctionEvent&&(identical(other.at, at) || other.at == at)&&(identical(other.auction, auction) || other.auction == auction));
}


@override
int get hashCode {
    return Object.hash(runtimeType,at,auction);
}

@override
String toString() {
    return 'LiveEvent.auction(at: $at, auction: $auction)';
}


}

/// @nodoc
abstract mixin class $AuctionEventCopyWith<$Res> implements $LiveEventCopyWith<$Res> {
  factory $AuctionEventCopyWith(AuctionEvent value, $Res Function(AuctionEvent) _then) = _$AuctionEventCopyWithImpl;
@override @useResult
$Res call({
 DateTime at, Auction auction
});


$AuctionCopyWith<$Res> get auction;

}
/// @nodoc
class _$AuctionEventCopyWithImpl<$Res>
    implements $AuctionEventCopyWith<$Res> {
  _$AuctionEventCopyWithImpl(this._self, this._then);

  final AuctionEvent _self;
  final $Res Function(AuctionEvent) _then;

/// Create a copy of LiveEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? at = null,Object? auction = null,}) {
  return _then(AuctionEvent(
at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,auction: null == auction ? _self.auction : auction // ignore: cast_nullable_to_non_nullable
as Auction,
  ));
}

/// Create a copy of LiveEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$AuctionCopyWith<$Res> get auction {
  
  return $AuctionCopyWith<$Res>(_self.auction, (value) {
    return _then(_self.copyWith(auction: value));
  });
}
}

/// @nodoc


class PurchaseEvent implements LiveEvent {
  const PurchaseEvent({required this.at, required this.purchase});
  

@override final  DateTime at;
 final  Purchase purchase;

/// Create a copy of LiveEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PurchaseEventCopyWith<PurchaseEvent> get copyWith => _$PurchaseEventCopyWithImpl<PurchaseEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is PurchaseEvent&&(identical(other.at, at) || other.at == at)&&(identical(other.purchase, purchase) || other.purchase == purchase));
}


@override
int get hashCode {
    return Object.hash(runtimeType,at,purchase);
}

@override
String toString() {
    return 'LiveEvent.purchase(at: $at, purchase: $purchase)';
}


}

/// @nodoc
abstract mixin class $PurchaseEventCopyWith<$Res> implements $LiveEventCopyWith<$Res> {
  factory $PurchaseEventCopyWith(PurchaseEvent value, $Res Function(PurchaseEvent) _then) = _$PurchaseEventCopyWithImpl;
@override @useResult
$Res call({
 DateTime at, Purchase purchase
});


$PurchaseCopyWith<$Res> get purchase;

}
/// @nodoc
class _$PurchaseEventCopyWithImpl<$Res>
    implements $PurchaseEventCopyWith<$Res> {
  _$PurchaseEventCopyWithImpl(this._self, this._then);

  final PurchaseEvent _self;
  final $Res Function(PurchaseEvent) _then;

/// Create a copy of LiveEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? at = null,Object? purchase = null,}) {
  return _then(PurchaseEvent(
at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,purchase: null == purchase ? _self.purchase : purchase // ignore: cast_nullable_to_non_nullable
as Purchase,
  ));
}

/// Create a copy of LiveEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$PurchaseCopyWith<$Res> get purchase {
  
  return $PurchaseCopyWith<$Res>(_self.purchase, (value) {
    return _then(_self.copyWith(purchase: value));
  });
}
}

/// @nodoc


class ViewersEvent implements LiveEvent {
  const ViewersEvent({required this.at, required this.count});
  

@override final  DateTime at;
 final  int count;

/// Create a copy of LiveEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ViewersEventCopyWith<ViewersEvent> get copyWith => _$ViewersEventCopyWithImpl<ViewersEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ViewersEvent&&(identical(other.at, at) || other.at == at)&&(identical(other.count, count) || other.count == count));
}


@override
int get hashCode {
    return Object.hash(runtimeType,at,count);
}

@override
String toString() {
    return 'LiveEvent.viewers(at: $at, count: $count)';
}


}

/// @nodoc
abstract mixin class $ViewersEventCopyWith<$Res> implements $LiveEventCopyWith<$Res> {
  factory $ViewersEventCopyWith(ViewersEvent value, $Res Function(ViewersEvent) _then) = _$ViewersEventCopyWithImpl;
@override @useResult
$Res call({
 DateTime at, int count
});




}
/// @nodoc
class _$ViewersEventCopyWithImpl<$Res>
    implements $ViewersEventCopyWith<$Res> {
  _$ViewersEventCopyWithImpl(this._self, this._then);

  final ViewersEvent _self;
  final $Res Function(ViewersEvent) _then;

/// Create a copy of LiveEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? at = null,Object? count = null,}) {
  return _then(ViewersEvent(
at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,count: null == count ? _self.count : count // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc


class ChatEvent implements LiveEvent {
  const ChatEvent({required this.at, required this.message});
  

@override final  DateTime at;
 final  ChatMessage message;

/// Create a copy of LiveEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ChatEventCopyWith<ChatEvent> get copyWith => _$ChatEventCopyWithImpl<ChatEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ChatEvent&&(identical(other.at, at) || other.at == at)&&(identical(other.message, message) || other.message == message));
}


@override
int get hashCode {
    return Object.hash(runtimeType,at,message);
}

@override
String toString() {
    return 'LiveEvent.chat(at: $at, message: $message)';
}


}

/// @nodoc
abstract mixin class $ChatEventCopyWith<$Res> implements $LiveEventCopyWith<$Res> {
  factory $ChatEventCopyWith(ChatEvent value, $Res Function(ChatEvent) _then) = _$ChatEventCopyWithImpl;
@override @useResult
$Res call({
 DateTime at, ChatMessage message
});


$ChatMessageCopyWith<$Res> get message;

}
/// @nodoc
class _$ChatEventCopyWithImpl<$Res>
    implements $ChatEventCopyWith<$Res> {
  _$ChatEventCopyWithImpl(this._self, this._then);

  final ChatEvent _self;
  final $Res Function(ChatEvent) _then;

/// Create a copy of LiveEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? at = null,Object? message = null,}) {
  return _then(ChatEvent(
at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,message: null == message ? _self.message : message // ignore: cast_nullable_to_non_nullable
as ChatMessage,
  ));
}

/// Create a copy of LiveEvent
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ChatMessageCopyWith<$Res> get message {
  
  return $ChatMessageCopyWith<$Res>(_self.message, (value) {
    return _then(_self.copyWith(message: value));
  });
}
}

/// @nodoc


class ReactionSent implements LiveEvent {
  const ReactionSent({required this.at, required this.reaction});
  

@override final  DateTime at;
 final  Reaction reaction;

/// Create a copy of LiveEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ReactionSentCopyWith<ReactionSent> get copyWith => _$ReactionSentCopyWithImpl<ReactionSent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ReactionSent&&(identical(other.at, at) || other.at == at)&&(identical(other.reaction, reaction) || other.reaction == reaction));
}


@override
int get hashCode {
    return Object.hash(runtimeType,at,reaction);
}

@override
String toString() {
    return 'LiveEvent.reaction(at: $at, reaction: $reaction)';
}


}

/// @nodoc
abstract mixin class $ReactionSentCopyWith<$Res> implements $LiveEventCopyWith<$Res> {
  factory $ReactionSentCopyWith(ReactionSent value, $Res Function(ReactionSent) _then) = _$ReactionSentCopyWithImpl;
@override @useResult
$Res call({
 DateTime at, Reaction reaction
});




}
/// @nodoc
class _$ReactionSentCopyWithImpl<$Res>
    implements $ReactionSentCopyWith<$Res> {
  _$ReactionSentCopyWithImpl(this._self, this._then);

  final ReactionSent _self;
  final $Res Function(ReactionSent) _then;

/// Create a copy of LiveEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? at = null,Object? reaction = null,}) {
  return _then(ReactionSent(
at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,reaction: null == reaction ? _self.reaction : reaction // ignore: cast_nullable_to_non_nullable
as Reaction,
  ));
}


}

// dart format on
