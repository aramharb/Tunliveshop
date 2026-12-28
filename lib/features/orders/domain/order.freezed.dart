// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'order.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Order {

 String get id;/// Shown as FRP-10248.
 int get number;/// Null for an order made outside a live.
 String? get liveId; String get sellerId; String get buyerId; DateTime get createdAt; OrderStatus get status;/// Where the package goes, copied from the buyer's address at checkout
/// (P1-11), so a later change of address book does not move it.
 OrderDelivery? get delivery;/// The shop's fee for [delivery]'s governorate, set at checkout.
 int? get deliveryFeeMillimes; DateTime? get checkedOutAt;/// The subtotal the buyer confirmed. When products are added or passed
/// on afterwards, the order goes back to [OrderStatus.open] and the buyer
/// confirms the new amount.
 int? get confirmedSubtotalMillimes;/// When the seller confirmed it (P1-12).
 DateTime? get sellerConfirmedAt;/// When it expired or was cancelled.
 DateTime? get closedAt;/// The seller's reason for cancelling (scope 2.15).
 String? get cancelReason; CashStatus get cashStatus; int? get cashCollectedMillimes; CashCollector? get cashCollectedBy; SettlementStatus get settlementStatus; DateTime? get settledAt;/// The seller's note on the latest step: why a delivery failed or was
/// refused.
 String? get statusNote; DateTime? get deliveredAt; DateTime? get completedAt;/// How it travels (P2-03): the delivery company, its tracking number and
/// how many packages it is split into.
 String? get carrier; String? get trackingNumber; int get packageCount;/// The settlement that paid its cash to the seller (P2-03).
 String? get settlementId;/// The order whose package this one travels in (P4-05): set at checkout
/// when the buyer has an order of the same seller to the same address
/// that has not left yet. A joined order pays no delivery fee.
 String? get packageLeadId;/// The discount code used at checkout and its settings at that time
/// (P3-07), so the discount follows the subtotal.
 String? get couponId; String? get couponCode; DiscountKind? get couponKind; int? get couponValue;
/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderCopyWith<Order> get copyWith => _$OrderCopyWithImpl<Order>(this as Order, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Order;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Order&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.liveId, _this.liveId) || other.liveId == _this.liveId)&&(identical(other.sellerId, _this.sellerId) || other.sellerId == _this.sellerId)&&(identical(other.buyerId, _this.buyerId) || other.buyerId == _this.buyerId)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.delivery, _this.delivery) || other.delivery == _this.delivery)&&(identical(other.deliveryFeeMillimes, _this.deliveryFeeMillimes) || other.deliveryFeeMillimes == _this.deliveryFeeMillimes)&&(identical(other.checkedOutAt, _this.checkedOutAt) || other.checkedOutAt == _this.checkedOutAt)&&(identical(other.confirmedSubtotalMillimes, _this.confirmedSubtotalMillimes) || other.confirmedSubtotalMillimes == _this.confirmedSubtotalMillimes)&&(identical(other.sellerConfirmedAt, _this.sellerConfirmedAt) || other.sellerConfirmedAt == _this.sellerConfirmedAt)&&(identical(other.closedAt, _this.closedAt) || other.closedAt == _this.closedAt)&&(identical(other.cancelReason, _this.cancelReason) || other.cancelReason == _this.cancelReason)&&(identical(other.cashStatus, _this.cashStatus) || other.cashStatus == _this.cashStatus)&&(identical(other.cashCollectedMillimes, _this.cashCollectedMillimes) || other.cashCollectedMillimes == _this.cashCollectedMillimes)&&(identical(other.cashCollectedBy, _this.cashCollectedBy) || other.cashCollectedBy == _this.cashCollectedBy)&&(identical(other.settlementStatus, _this.settlementStatus) || other.settlementStatus == _this.settlementStatus)&&(identical(other.settledAt, _this.settledAt) || other.settledAt == _this.settledAt)&&(identical(other.statusNote, _this.statusNote) || other.statusNote == _this.statusNote)&&(identical(other.deliveredAt, _this.deliveredAt) || other.deliveredAt == _this.deliveredAt)&&(identical(other.completedAt, _this.completedAt) || other.completedAt == _this.completedAt)&&(identical(other.carrier, _this.carrier) || other.carrier == _this.carrier)&&(identical(other.trackingNumber, _this.trackingNumber) || other.trackingNumber == _this.trackingNumber)&&(identical(other.packageCount, _this.packageCount) || other.packageCount == _this.packageCount)&&(identical(other.settlementId, _this.settlementId) || other.settlementId == _this.settlementId)&&(identical(other.packageLeadId, _this.packageLeadId) || other.packageLeadId == _this.packageLeadId)&&(identical(other.couponId, _this.couponId) || other.couponId == _this.couponId)&&(identical(other.couponCode, _this.couponCode) || other.couponCode == _this.couponCode)&&(identical(other.couponKind, _this.couponKind) || other.couponKind == _this.couponKind)&&(identical(other.couponValue, _this.couponValue) || other.couponValue == _this.couponValue));
}


@override
int get hashCode {
  final _this = this as Order;
  return Object.hashAll([runtimeType,_this.id,_this.number,_this.liveId,_this.sellerId,_this.buyerId,_this.createdAt,_this.status,_this.delivery,_this.deliveryFeeMillimes,_this.checkedOutAt,_this.confirmedSubtotalMillimes,_this.sellerConfirmedAt,_this.closedAt,_this.cancelReason,_this.cashStatus,_this.cashCollectedMillimes,_this.cashCollectedBy,_this.settlementStatus,_this.settledAt,_this.statusNote,_this.deliveredAt,_this.completedAt,_this.carrier,_this.trackingNumber,_this.packageCount,_this.settlementId,_this.packageLeadId,_this.couponId,_this.couponCode,_this.couponKind,_this.couponValue]);
}

@override
String toString() {
  final _this = this as Order;
  return 'Order(id: ${_this.id}, number: ${_this.number}, liveId: ${_this.liveId}, sellerId: ${_this.sellerId}, buyerId: ${_this.buyerId}, createdAt: ${_this.createdAt}, status: ${_this.status}, delivery: ${_this.delivery}, deliveryFeeMillimes: ${_this.deliveryFeeMillimes}, checkedOutAt: ${_this.checkedOutAt}, confirmedSubtotalMillimes: ${_this.confirmedSubtotalMillimes}, sellerConfirmedAt: ${_this.sellerConfirmedAt}, closedAt: ${_this.closedAt}, cancelReason: ${_this.cancelReason}, cashStatus: ${_this.cashStatus}, cashCollectedMillimes: ${_this.cashCollectedMillimes}, cashCollectedBy: ${_this.cashCollectedBy}, settlementStatus: ${_this.settlementStatus}, settledAt: ${_this.settledAt}, statusNote: ${_this.statusNote}, deliveredAt: ${_this.deliveredAt}, completedAt: ${_this.completedAt}, carrier: ${_this.carrier}, trackingNumber: ${_this.trackingNumber}, packageCount: ${_this.packageCount}, settlementId: ${_this.settlementId}, packageLeadId: ${_this.packageLeadId}, couponId: ${_this.couponId}, couponCode: ${_this.couponCode}, couponKind: ${_this.couponKind}, couponValue: ${_this.couponValue})';
}


}

/// @nodoc
abstract mixin class $OrderCopyWith<$Res>  {
  factory $OrderCopyWith(Order value, $Res Function(Order) _then) = _$OrderCopyWithImpl;
@useResult
$Res call({
 String id, int number, String? liveId, String sellerId, String buyerId, DateTime createdAt, OrderStatus status, OrderDelivery? delivery, int? deliveryFeeMillimes, DateTime? checkedOutAt, int? confirmedSubtotalMillimes, DateTime? sellerConfirmedAt, DateTime? closedAt, String? cancelReason, CashStatus cashStatus, int? cashCollectedMillimes, CashCollector? cashCollectedBy, SettlementStatus settlementStatus, DateTime? settledAt, String? statusNote, DateTime? deliveredAt, DateTime? completedAt, String? carrier, String? trackingNumber, int packageCount, String? settlementId, String? packageLeadId, String? couponId, String? couponCode, DiscountKind? couponKind, int? couponValue
});


$OrderDeliveryCopyWith<$Res>? get delivery;

}
/// @nodoc
class _$OrderCopyWithImpl<$Res>
    implements $OrderCopyWith<$Res> {
  _$OrderCopyWithImpl(this._self, this._then);

  final Order _self;
  final $Res Function(Order) _then;

/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? number = null,Object? liveId = freezed,Object? sellerId = null,Object? buyerId = null,Object? createdAt = null,Object? status = null,Object? delivery = freezed,Object? deliveryFeeMillimes = freezed,Object? checkedOutAt = freezed,Object? confirmedSubtotalMillimes = freezed,Object? sellerConfirmedAt = freezed,Object? closedAt = freezed,Object? cancelReason = freezed,Object? cashStatus = null,Object? cashCollectedMillimes = freezed,Object? cashCollectedBy = freezed,Object? settlementStatus = null,Object? settledAt = freezed,Object? statusNote = freezed,Object? deliveredAt = freezed,Object? completedAt = freezed,Object? carrier = freezed,Object? trackingNumber = freezed,Object? packageCount = null,Object? settlementId = freezed,Object? packageLeadId = freezed,Object? couponId = freezed,Object? couponCode = freezed,Object? couponKind = freezed,Object? couponValue = freezed,}) {
  return _then(Order(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,liveId: freezed == liveId ? _self.liveId : liveId // ignore: cast_nullable_to_non_nullable
as String?,sellerId: null == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String,buyerId: null == buyerId ? _self.buyerId : buyerId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrderStatus,delivery: freezed == delivery ? _self.delivery : delivery // ignore: cast_nullable_to_non_nullable
as OrderDelivery?,deliveryFeeMillimes: freezed == deliveryFeeMillimes ? _self.deliveryFeeMillimes : deliveryFeeMillimes // ignore: cast_nullable_to_non_nullable
as int?,checkedOutAt: freezed == checkedOutAt ? _self.checkedOutAt : checkedOutAt // ignore: cast_nullable_to_non_nullable
as DateTime?,confirmedSubtotalMillimes: freezed == confirmedSubtotalMillimes ? _self.confirmedSubtotalMillimes : confirmedSubtotalMillimes // ignore: cast_nullable_to_non_nullable
as int?,sellerConfirmedAt: freezed == sellerConfirmedAt ? _self.sellerConfirmedAt : sellerConfirmedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,closedAt: freezed == closedAt ? _self.closedAt : closedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cancelReason: freezed == cancelReason ? _self.cancelReason : cancelReason // ignore: cast_nullable_to_non_nullable
as String?,cashStatus: null == cashStatus ? _self.cashStatus : cashStatus // ignore: cast_nullable_to_non_nullable
as CashStatus,cashCollectedMillimes: freezed == cashCollectedMillimes ? _self.cashCollectedMillimes : cashCollectedMillimes // ignore: cast_nullable_to_non_nullable
as int?,cashCollectedBy: freezed == cashCollectedBy ? _self.cashCollectedBy : cashCollectedBy // ignore: cast_nullable_to_non_nullable
as CashCollector?,settlementStatus: null == settlementStatus ? _self.settlementStatus : settlementStatus // ignore: cast_nullable_to_non_nullable
as SettlementStatus,settledAt: freezed == settledAt ? _self.settledAt : settledAt // ignore: cast_nullable_to_non_nullable
as DateTime?,statusNote: freezed == statusNote ? _self.statusNote : statusNote // ignore: cast_nullable_to_non_nullable
as String?,deliveredAt: freezed == deliveredAt ? _self.deliveredAt : deliveredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,carrier: freezed == carrier ? _self.carrier : carrier // ignore: cast_nullable_to_non_nullable
as String?,trackingNumber: freezed == trackingNumber ? _self.trackingNumber : trackingNumber // ignore: cast_nullable_to_non_nullable
as String?,packageCount: null == packageCount ? _self.packageCount : packageCount // ignore: cast_nullable_to_non_nullable
as int,settlementId: freezed == settlementId ? _self.settlementId : settlementId // ignore: cast_nullable_to_non_nullable
as String?,packageLeadId: freezed == packageLeadId ? _self.packageLeadId : packageLeadId // ignore: cast_nullable_to_non_nullable
as String?,couponId: freezed == couponId ? _self.couponId : couponId // ignore: cast_nullable_to_non_nullable
as String?,couponCode: freezed == couponCode ? _self.couponCode : couponCode // ignore: cast_nullable_to_non_nullable
as String?,couponKind: freezed == couponKind ? _self.couponKind : couponKind // ignore: cast_nullable_to_non_nullable
as DiscountKind?,couponValue: freezed == couponValue ? _self.couponValue : couponValue // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderDeliveryCopyWith<$Res>? get delivery {
    if (_self.delivery == null) {
    return null;
  }

  return $OrderDeliveryCopyWith<$Res>(_self.delivery!, (value) {
    return _then(_self.copyWith(delivery: value));
  });
}
}


/// Adds pattern-matching-related methods to [Order].
extension OrderPatterns on Order {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Order value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Order() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Order value)  $default,){
final _that = this;
switch (_that) {
case _Order():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Order value)?  $default,){
final _that = this;
switch (_that) {
case _Order() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int number,  String? liveId,  String sellerId,  String buyerId,  DateTime createdAt,  OrderStatus status,  OrderDelivery? delivery,  int? deliveryFeeMillimes,  DateTime? checkedOutAt,  int? confirmedSubtotalMillimes,  DateTime? sellerConfirmedAt,  DateTime? closedAt,  String? cancelReason,  CashStatus cashStatus,  int? cashCollectedMillimes,  CashCollector? cashCollectedBy,  SettlementStatus settlementStatus,  DateTime? settledAt,  String? statusNote,  DateTime? deliveredAt,  DateTime? completedAt,  String? carrier,  String? trackingNumber,  int packageCount,  String? settlementId,  String? packageLeadId,  String? couponId,  String? couponCode,  DiscountKind? couponKind,  int? couponValue)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Order() when $default != null:
return $default(_that.id,_that.number,_that.liveId,_that.sellerId,_that.buyerId,_that.createdAt,_that.status,_that.delivery,_that.deliveryFeeMillimes,_that.checkedOutAt,_that.confirmedSubtotalMillimes,_that.sellerConfirmedAt,_that.closedAt,_that.cancelReason,_that.cashStatus,_that.cashCollectedMillimes,_that.cashCollectedBy,_that.settlementStatus,_that.settledAt,_that.statusNote,_that.deliveredAt,_that.completedAt,_that.carrier,_that.trackingNumber,_that.packageCount,_that.settlementId,_that.packageLeadId,_that.couponId,_that.couponCode,_that.couponKind,_that.couponValue);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int number,  String? liveId,  String sellerId,  String buyerId,  DateTime createdAt,  OrderStatus status,  OrderDelivery? delivery,  int? deliveryFeeMillimes,  DateTime? checkedOutAt,  int? confirmedSubtotalMillimes,  DateTime? sellerConfirmedAt,  DateTime? closedAt,  String? cancelReason,  CashStatus cashStatus,  int? cashCollectedMillimes,  CashCollector? cashCollectedBy,  SettlementStatus settlementStatus,  DateTime? settledAt,  String? statusNote,  DateTime? deliveredAt,  DateTime? completedAt,  String? carrier,  String? trackingNumber,  int packageCount,  String? settlementId,  String? packageLeadId,  String? couponId,  String? couponCode,  DiscountKind? couponKind,  int? couponValue)  $default,) {final _that = this;
switch (_that) {
case _Order():
return $default(_that.id,_that.number,_that.liveId,_that.sellerId,_that.buyerId,_that.createdAt,_that.status,_that.delivery,_that.deliveryFeeMillimes,_that.checkedOutAt,_that.confirmedSubtotalMillimes,_that.sellerConfirmedAt,_that.closedAt,_that.cancelReason,_that.cashStatus,_that.cashCollectedMillimes,_that.cashCollectedBy,_that.settlementStatus,_that.settledAt,_that.statusNote,_that.deliveredAt,_that.completedAt,_that.carrier,_that.trackingNumber,_that.packageCount,_that.settlementId,_that.packageLeadId,_that.couponId,_that.couponCode,_that.couponKind,_that.couponValue);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int number,  String? liveId,  String sellerId,  String buyerId,  DateTime createdAt,  OrderStatus status,  OrderDelivery? delivery,  int? deliveryFeeMillimes,  DateTime? checkedOutAt,  int? confirmedSubtotalMillimes,  DateTime? sellerConfirmedAt,  DateTime? closedAt,  String? cancelReason,  CashStatus cashStatus,  int? cashCollectedMillimes,  CashCollector? cashCollectedBy,  SettlementStatus settlementStatus,  DateTime? settledAt,  String? statusNote,  DateTime? deliveredAt,  DateTime? completedAt,  String? carrier,  String? trackingNumber,  int packageCount,  String? settlementId,  String? packageLeadId,  String? couponId,  String? couponCode,  DiscountKind? couponKind,  int? couponValue)?  $default,) {final _that = this;
switch (_that) {
case _Order() when $default != null:
return $default(_that.id,_that.number,_that.liveId,_that.sellerId,_that.buyerId,_that.createdAt,_that.status,_that.delivery,_that.deliveryFeeMillimes,_that.checkedOutAt,_that.confirmedSubtotalMillimes,_that.sellerConfirmedAt,_that.closedAt,_that.cancelReason,_that.cashStatus,_that.cashCollectedMillimes,_that.cashCollectedBy,_that.settlementStatus,_that.settledAt,_that.statusNote,_that.deliveredAt,_that.completedAt,_that.carrier,_that.trackingNumber,_that.packageCount,_that.settlementId,_that.packageLeadId,_that.couponId,_that.couponCode,_that.couponKind,_that.couponValue);case _:
  return null;

}
}

}

/// @nodoc


class _Order extends Order {
  const _Order({required this.id, required this.number, required this.liveId, required this.sellerId, required this.buyerId, required this.createdAt, this.status = OrderStatus.open, this.delivery, this.deliveryFeeMillimes, this.checkedOutAt, this.confirmedSubtotalMillimes, this.sellerConfirmedAt, this.closedAt, this.cancelReason, this.cashStatus = CashStatus.none, this.cashCollectedMillimes, this.cashCollectedBy, this.settlementStatus = SettlementStatus.none, this.settledAt, this.statusNote, this.deliveredAt, this.completedAt, this.carrier, this.trackingNumber, this.packageCount = 1, this.settlementId, this.packageLeadId, this.couponId, this.couponCode, this.couponKind, this.couponValue}): super._();
  

@override final  String id;
/// Shown as FRP-10248.
@override final  int number;
/// Null for an order made outside a live.
@override final  String? liveId;
@override final  String sellerId;
@override final  String buyerId;
@override final  DateTime createdAt;
@override@JsonKey() final  OrderStatus status;
/// Where the package goes, copied from the buyer's address at checkout
/// (P1-11), so a later change of address book does not move it.
@override final  OrderDelivery? delivery;
/// The shop's fee for [delivery]'s governorate, set at checkout.
@override final  int? deliveryFeeMillimes;
@override final  DateTime? checkedOutAt;
/// The subtotal the buyer confirmed. When products are added or passed
/// on afterwards, the order goes back to [OrderStatus.open] and the buyer
/// confirms the new amount.
@override final  int? confirmedSubtotalMillimes;
/// When the seller confirmed it (P1-12).
@override final  DateTime? sellerConfirmedAt;
/// When it expired or was cancelled.
@override final  DateTime? closedAt;
/// The seller's reason for cancelling (scope 2.15).
@override final  String? cancelReason;
@override@JsonKey() final  CashStatus cashStatus;
@override final  int? cashCollectedMillimes;
@override final  CashCollector? cashCollectedBy;
@override@JsonKey() final  SettlementStatus settlementStatus;
@override final  DateTime? settledAt;
/// The seller's note on the latest step: why a delivery failed or was
/// refused.
@override final  String? statusNote;
@override final  DateTime? deliveredAt;
@override final  DateTime? completedAt;
/// How it travels (P2-03): the delivery company, its tracking number and
/// how many packages it is split into.
@override final  String? carrier;
@override final  String? trackingNumber;
@override@JsonKey() final  int packageCount;
/// The settlement that paid its cash to the seller (P2-03).
@override final  String? settlementId;
/// The order whose package this one travels in (P4-05): set at checkout
/// when the buyer has an order of the same seller to the same address
/// that has not left yet. A joined order pays no delivery fee.
@override final  String? packageLeadId;
/// The discount code used at checkout and its settings at that time
/// (P3-07), so the discount follows the subtotal.
@override final  String? couponId;
@override final  String? couponCode;
@override final  DiscountKind? couponKind;
@override final  int? couponValue;

/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderCopyWith<_Order> get copyWith => __$OrderCopyWithImpl<_Order>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Order&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.liveId, liveId) || other.liveId == liveId)&&(identical(other.sellerId, sellerId) || other.sellerId == sellerId)&&(identical(other.buyerId, buyerId) || other.buyerId == buyerId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.delivery, delivery) || other.delivery == delivery)&&(identical(other.deliveryFeeMillimes, deliveryFeeMillimes) || other.deliveryFeeMillimes == deliveryFeeMillimes)&&(identical(other.checkedOutAt, checkedOutAt) || other.checkedOutAt == checkedOutAt)&&(identical(other.confirmedSubtotalMillimes, confirmedSubtotalMillimes) || other.confirmedSubtotalMillimes == confirmedSubtotalMillimes)&&(identical(other.sellerConfirmedAt, sellerConfirmedAt) || other.sellerConfirmedAt == sellerConfirmedAt)&&(identical(other.closedAt, closedAt) || other.closedAt == closedAt)&&(identical(other.cancelReason, cancelReason) || other.cancelReason == cancelReason)&&(identical(other.cashStatus, cashStatus) || other.cashStatus == cashStatus)&&(identical(other.cashCollectedMillimes, cashCollectedMillimes) || other.cashCollectedMillimes == cashCollectedMillimes)&&(identical(other.cashCollectedBy, cashCollectedBy) || other.cashCollectedBy == cashCollectedBy)&&(identical(other.settlementStatus, settlementStatus) || other.settlementStatus == settlementStatus)&&(identical(other.settledAt, settledAt) || other.settledAt == settledAt)&&(identical(other.statusNote, statusNote) || other.statusNote == statusNote)&&(identical(other.deliveredAt, deliveredAt) || other.deliveredAt == deliveredAt)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.carrier, carrier) || other.carrier == carrier)&&(identical(other.trackingNumber, trackingNumber) || other.trackingNumber == trackingNumber)&&(identical(other.packageCount, packageCount) || other.packageCount == packageCount)&&(identical(other.settlementId, settlementId) || other.settlementId == settlementId)&&(identical(other.packageLeadId, packageLeadId) || other.packageLeadId == packageLeadId)&&(identical(other.couponId, couponId) || other.couponId == couponId)&&(identical(other.couponCode, couponCode) || other.couponCode == couponCode)&&(identical(other.couponKind, couponKind) || other.couponKind == couponKind)&&(identical(other.couponValue, couponValue) || other.couponValue == couponValue));
}


@override
int get hashCode {
    return Object.hashAll([runtimeType,id,number,liveId,sellerId,buyerId,createdAt,status,delivery,deliveryFeeMillimes,checkedOutAt,confirmedSubtotalMillimes,sellerConfirmedAt,closedAt,cancelReason,cashStatus,cashCollectedMillimes,cashCollectedBy,settlementStatus,settledAt,statusNote,deliveredAt,completedAt,carrier,trackingNumber,packageCount,settlementId,packageLeadId,couponId,couponCode,couponKind,couponValue]);
}

@override
String toString() {
    return 'Order(id: $id, number: $number, liveId: $liveId, sellerId: $sellerId, buyerId: $buyerId, createdAt: $createdAt, status: $status, delivery: $delivery, deliveryFeeMillimes: $deliveryFeeMillimes, checkedOutAt: $checkedOutAt, confirmedSubtotalMillimes: $confirmedSubtotalMillimes, sellerConfirmedAt: $sellerConfirmedAt, closedAt: $closedAt, cancelReason: $cancelReason, cashStatus: $cashStatus, cashCollectedMillimes: $cashCollectedMillimes, cashCollectedBy: $cashCollectedBy, settlementStatus: $settlementStatus, settledAt: $settledAt, statusNote: $statusNote, deliveredAt: $deliveredAt, completedAt: $completedAt, carrier: $carrier, trackingNumber: $trackingNumber, packageCount: $packageCount, settlementId: $settlementId, packageLeadId: $packageLeadId, couponId: $couponId, couponCode: $couponCode, couponKind: $couponKind, couponValue: $couponValue)';
}


}

/// @nodoc
abstract mixin class _$OrderCopyWith<$Res> implements $OrderCopyWith<$Res> {
  factory _$OrderCopyWith(_Order value, $Res Function(_Order) _then) = __$OrderCopyWithImpl;
@override @useResult
$Res call({
 String id, int number, String? liveId, String sellerId, String buyerId, DateTime createdAt, OrderStatus status, OrderDelivery? delivery, int? deliveryFeeMillimes, DateTime? checkedOutAt, int? confirmedSubtotalMillimes, DateTime? sellerConfirmedAt, DateTime? closedAt, String? cancelReason, CashStatus cashStatus, int? cashCollectedMillimes, CashCollector? cashCollectedBy, SettlementStatus settlementStatus, DateTime? settledAt, String? statusNote, DateTime? deliveredAt, DateTime? completedAt, String? carrier, String? trackingNumber, int packageCount, String? settlementId, String? packageLeadId, String? couponId, String? couponCode, DiscountKind? couponKind, int? couponValue
});


@override $OrderDeliveryCopyWith<$Res>? get delivery;

}
/// @nodoc
class __$OrderCopyWithImpl<$Res>
    implements _$OrderCopyWith<$Res> {
  __$OrderCopyWithImpl(this._self, this._then);

  final _Order _self;
  final $Res Function(_Order) _then;

/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? number = null,Object? liveId = freezed,Object? sellerId = null,Object? buyerId = null,Object? createdAt = null,Object? status = null,Object? delivery = freezed,Object? deliveryFeeMillimes = freezed,Object? checkedOutAt = freezed,Object? confirmedSubtotalMillimes = freezed,Object? sellerConfirmedAt = freezed,Object? closedAt = freezed,Object? cancelReason = freezed,Object? cashStatus = null,Object? cashCollectedMillimes = freezed,Object? cashCollectedBy = freezed,Object? settlementStatus = null,Object? settledAt = freezed,Object? statusNote = freezed,Object? deliveredAt = freezed,Object? completedAt = freezed,Object? carrier = freezed,Object? trackingNumber = freezed,Object? packageCount = null,Object? settlementId = freezed,Object? packageLeadId = freezed,Object? couponId = freezed,Object? couponCode = freezed,Object? couponKind = freezed,Object? couponValue = freezed,}) {
  return _then(_Order(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,liveId: freezed == liveId ? _self.liveId : liveId // ignore: cast_nullable_to_non_nullable
as String?,sellerId: null == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String,buyerId: null == buyerId ? _self.buyerId : buyerId // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrderStatus,delivery: freezed == delivery ? _self.delivery : delivery // ignore: cast_nullable_to_non_nullable
as OrderDelivery?,deliveryFeeMillimes: freezed == deliveryFeeMillimes ? _self.deliveryFeeMillimes : deliveryFeeMillimes // ignore: cast_nullable_to_non_nullable
as int?,checkedOutAt: freezed == checkedOutAt ? _self.checkedOutAt : checkedOutAt // ignore: cast_nullable_to_non_nullable
as DateTime?,confirmedSubtotalMillimes: freezed == confirmedSubtotalMillimes ? _self.confirmedSubtotalMillimes : confirmedSubtotalMillimes // ignore: cast_nullable_to_non_nullable
as int?,sellerConfirmedAt: freezed == sellerConfirmedAt ? _self.sellerConfirmedAt : sellerConfirmedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,closedAt: freezed == closedAt ? _self.closedAt : closedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,cancelReason: freezed == cancelReason ? _self.cancelReason : cancelReason // ignore: cast_nullable_to_non_nullable
as String?,cashStatus: null == cashStatus ? _self.cashStatus : cashStatus // ignore: cast_nullable_to_non_nullable
as CashStatus,cashCollectedMillimes: freezed == cashCollectedMillimes ? _self.cashCollectedMillimes : cashCollectedMillimes // ignore: cast_nullable_to_non_nullable
as int?,cashCollectedBy: freezed == cashCollectedBy ? _self.cashCollectedBy : cashCollectedBy // ignore: cast_nullable_to_non_nullable
as CashCollector?,settlementStatus: null == settlementStatus ? _self.settlementStatus : settlementStatus // ignore: cast_nullable_to_non_nullable
as SettlementStatus,settledAt: freezed == settledAt ? _self.settledAt : settledAt // ignore: cast_nullable_to_non_nullable
as DateTime?,statusNote: freezed == statusNote ? _self.statusNote : statusNote // ignore: cast_nullable_to_non_nullable
as String?,deliveredAt: freezed == deliveredAt ? _self.deliveredAt : deliveredAt // ignore: cast_nullable_to_non_nullable
as DateTime?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,carrier: freezed == carrier ? _self.carrier : carrier // ignore: cast_nullable_to_non_nullable
as String?,trackingNumber: freezed == trackingNumber ? _self.trackingNumber : trackingNumber // ignore: cast_nullable_to_non_nullable
as String?,packageCount: null == packageCount ? _self.packageCount : packageCount // ignore: cast_nullable_to_non_nullable
as int,settlementId: freezed == settlementId ? _self.settlementId : settlementId // ignore: cast_nullable_to_non_nullable
as String?,packageLeadId: freezed == packageLeadId ? _self.packageLeadId : packageLeadId // ignore: cast_nullable_to_non_nullable
as String?,couponId: freezed == couponId ? _self.couponId : couponId // ignore: cast_nullable_to_non_nullable
as String?,couponCode: freezed == couponCode ? _self.couponCode : couponCode // ignore: cast_nullable_to_non_nullable
as String?,couponKind: freezed == couponKind ? _self.couponKind : couponKind // ignore: cast_nullable_to_non_nullable
as DiscountKind?,couponValue: freezed == couponValue ? _self.couponValue : couponValue // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderDeliveryCopyWith<$Res>? get delivery {
    if (_self.delivery == null) {
    return null;
  }

  return $OrderDeliveryCopyWith<$Res>(_self.delivery!, (value) {
    return _then(_self.copyWith(delivery: value));
  });
}
}

/// @nodoc
mixin _$Settlement {

 String get id; String get sellerId; int get amountMillimes; int get orderCount; DateTime get createdAt; String? get reference;
/// Create a copy of Settlement
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SettlementCopyWith<Settlement> get copyWith => _$SettlementCopyWithImpl<Settlement>(this as Settlement, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Settlement;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Settlement&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.sellerId, _this.sellerId) || other.sellerId == _this.sellerId)&&(identical(other.amountMillimes, _this.amountMillimes) || other.amountMillimes == _this.amountMillimes)&&(identical(other.orderCount, _this.orderCount) || other.orderCount == _this.orderCount)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.reference, _this.reference) || other.reference == _this.reference));
}


@override
int get hashCode {
  final _this = this as Settlement;
  return Object.hash(runtimeType,_this.id,_this.sellerId,_this.amountMillimes,_this.orderCount,_this.createdAt,_this.reference);
}

@override
String toString() {
  final _this = this as Settlement;
  return 'Settlement(id: ${_this.id}, sellerId: ${_this.sellerId}, amountMillimes: ${_this.amountMillimes}, orderCount: ${_this.orderCount}, createdAt: ${_this.createdAt}, reference: ${_this.reference})';
}


}

/// @nodoc
abstract mixin class $SettlementCopyWith<$Res>  {
  factory $SettlementCopyWith(Settlement value, $Res Function(Settlement) _then) = _$SettlementCopyWithImpl;
@useResult
$Res call({
 String id, String sellerId, int amountMillimes, int orderCount, DateTime createdAt, String? reference
});




}
/// @nodoc
class _$SettlementCopyWithImpl<$Res>
    implements $SettlementCopyWith<$Res> {
  _$SettlementCopyWithImpl(this._self, this._then);

  final Settlement _self;
  final $Res Function(Settlement) _then;

/// Create a copy of Settlement
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? sellerId = null,Object? amountMillimes = null,Object? orderCount = null,Object? createdAt = null,Object? reference = freezed,}) {
  return _then(Settlement(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sellerId: null == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String,amountMillimes: null == amountMillimes ? _self.amountMillimes : amountMillimes // ignore: cast_nullable_to_non_nullable
as int,orderCount: null == orderCount ? _self.orderCount : orderCount // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,reference: freezed == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Settlement].
extension SettlementPatterns on Settlement {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Settlement value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Settlement() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Settlement value)  $default,){
final _that = this;
switch (_that) {
case _Settlement():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Settlement value)?  $default,){
final _that = this;
switch (_that) {
case _Settlement() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String sellerId,  int amountMillimes,  int orderCount,  DateTime createdAt,  String? reference)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Settlement() when $default != null:
return $default(_that.id,_that.sellerId,_that.amountMillimes,_that.orderCount,_that.createdAt,_that.reference);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String sellerId,  int amountMillimes,  int orderCount,  DateTime createdAt,  String? reference)  $default,) {final _that = this;
switch (_that) {
case _Settlement():
return $default(_that.id,_that.sellerId,_that.amountMillimes,_that.orderCount,_that.createdAt,_that.reference);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String sellerId,  int amountMillimes,  int orderCount,  DateTime createdAt,  String? reference)?  $default,) {final _that = this;
switch (_that) {
case _Settlement() when $default != null:
return $default(_that.id,_that.sellerId,_that.amountMillimes,_that.orderCount,_that.createdAt,_that.reference);case _:
  return null;

}
}

}

/// @nodoc


class _Settlement implements Settlement {
  const _Settlement({required this.id, required this.sellerId, required this.amountMillimes, required this.orderCount, required this.createdAt, this.reference});
  

@override final  String id;
@override final  String sellerId;
@override final  int amountMillimes;
@override final  int orderCount;
@override final  DateTime createdAt;
@override final  String? reference;

/// Create a copy of Settlement
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SettlementCopyWith<_Settlement> get copyWith => __$SettlementCopyWithImpl<_Settlement>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Settlement&&(identical(other.id, id) || other.id == id)&&(identical(other.sellerId, sellerId) || other.sellerId == sellerId)&&(identical(other.amountMillimes, amountMillimes) || other.amountMillimes == amountMillimes)&&(identical(other.orderCount, orderCount) || other.orderCount == orderCount)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.reference, reference) || other.reference == reference));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,sellerId,amountMillimes,orderCount,createdAt,reference);
}

@override
String toString() {
    return 'Settlement(id: $id, sellerId: $sellerId, amountMillimes: $amountMillimes, orderCount: $orderCount, createdAt: $createdAt, reference: $reference)';
}


}

/// @nodoc
abstract mixin class _$SettlementCopyWith<$Res> implements $SettlementCopyWith<$Res> {
  factory _$SettlementCopyWith(_Settlement value, $Res Function(_Settlement) _then) = __$SettlementCopyWithImpl;
@override @useResult
$Res call({
 String id, String sellerId, int amountMillimes, int orderCount, DateTime createdAt, String? reference
});




}
/// @nodoc
class __$SettlementCopyWithImpl<$Res>
    implements _$SettlementCopyWith<$Res> {
  __$SettlementCopyWithImpl(this._self, this._then);

  final _Settlement _self;
  final $Res Function(_Settlement) _then;

/// Create a copy of Settlement
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? sellerId = null,Object? amountMillimes = null,Object? orderCount = null,Object? createdAt = null,Object? reference = freezed,}) {
  return _then(_Settlement(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sellerId: null == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String,amountMillimes: null == amountMillimes ? _self.amountMillimes : amountMillimes // ignore: cast_nullable_to_non_nullable
as int,orderCount: null == orderCount ? _self.orderCount : orderCount // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,reference: freezed == reference ? _self.reference : reference // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$CashSummary {

/// Still to collect on confirmed orders not delivered yet.
 int get expectedMillimes;/// Collected by the delivery company, not handed over yet.
 int get awaitingMillimes; int get awaitingCount;/// In the seller's hands.
 int get settledMillimes;
/// Create a copy of CashSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CashSummaryCopyWith<CashSummary> get copyWith => _$CashSummaryCopyWithImpl<CashSummary>(this as CashSummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as CashSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CashSummary&&(identical(other.expectedMillimes, _this.expectedMillimes) || other.expectedMillimes == _this.expectedMillimes)&&(identical(other.awaitingMillimes, _this.awaitingMillimes) || other.awaitingMillimes == _this.awaitingMillimes)&&(identical(other.awaitingCount, _this.awaitingCount) || other.awaitingCount == _this.awaitingCount)&&(identical(other.settledMillimes, _this.settledMillimes) || other.settledMillimes == _this.settledMillimes));
}


@override
int get hashCode {
  final _this = this as CashSummary;
  return Object.hash(runtimeType,_this.expectedMillimes,_this.awaitingMillimes,_this.awaitingCount,_this.settledMillimes);
}

@override
String toString() {
  final _this = this as CashSummary;
  return 'CashSummary(expectedMillimes: ${_this.expectedMillimes}, awaitingMillimes: ${_this.awaitingMillimes}, awaitingCount: ${_this.awaitingCount}, settledMillimes: ${_this.settledMillimes})';
}


}

/// @nodoc
abstract mixin class $CashSummaryCopyWith<$Res>  {
  factory $CashSummaryCopyWith(CashSummary value, $Res Function(CashSummary) _then) = _$CashSummaryCopyWithImpl;
@useResult
$Res call({
 int expectedMillimes, int awaitingMillimes, int awaitingCount, int settledMillimes
});




}
/// @nodoc
class _$CashSummaryCopyWithImpl<$Res>
    implements $CashSummaryCopyWith<$Res> {
  _$CashSummaryCopyWithImpl(this._self, this._then);

  final CashSummary _self;
  final $Res Function(CashSummary) _then;

/// Create a copy of CashSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? expectedMillimes = null,Object? awaitingMillimes = null,Object? awaitingCount = null,Object? settledMillimes = null,}) {
  return _then(CashSummary(
expectedMillimes: null == expectedMillimes ? _self.expectedMillimes : expectedMillimes // ignore: cast_nullable_to_non_nullable
as int,awaitingMillimes: null == awaitingMillimes ? _self.awaitingMillimes : awaitingMillimes // ignore: cast_nullable_to_non_nullable
as int,awaitingCount: null == awaitingCount ? _self.awaitingCount : awaitingCount // ignore: cast_nullable_to_non_nullable
as int,settledMillimes: null == settledMillimes ? _self.settledMillimes : settledMillimes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [CashSummary].
extension CashSummaryPatterns on CashSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CashSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CashSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CashSummary value)  $default,){
final _that = this;
switch (_that) {
case _CashSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CashSummary value)?  $default,){
final _that = this;
switch (_that) {
case _CashSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int expectedMillimes,  int awaitingMillimes,  int awaitingCount,  int settledMillimes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CashSummary() when $default != null:
return $default(_that.expectedMillimes,_that.awaitingMillimes,_that.awaitingCount,_that.settledMillimes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int expectedMillimes,  int awaitingMillimes,  int awaitingCount,  int settledMillimes)  $default,) {final _that = this;
switch (_that) {
case _CashSummary():
return $default(_that.expectedMillimes,_that.awaitingMillimes,_that.awaitingCount,_that.settledMillimes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int expectedMillimes,  int awaitingMillimes,  int awaitingCount,  int settledMillimes)?  $default,) {final _that = this;
switch (_that) {
case _CashSummary() when $default != null:
return $default(_that.expectedMillimes,_that.awaitingMillimes,_that.awaitingCount,_that.settledMillimes);case _:
  return null;

}
}

}

/// @nodoc


class _CashSummary implements CashSummary {
  const _CashSummary({required this.expectedMillimes, required this.awaitingMillimes, required this.awaitingCount, required this.settledMillimes});
  

/// Still to collect on confirmed orders not delivered yet.
@override final  int expectedMillimes;
/// Collected by the delivery company, not handed over yet.
@override final  int awaitingMillimes;
@override final  int awaitingCount;
/// In the seller's hands.
@override final  int settledMillimes;

/// Create a copy of CashSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CashSummaryCopyWith<_CashSummary> get copyWith => __$CashSummaryCopyWithImpl<_CashSummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CashSummary&&(identical(other.expectedMillimes, expectedMillimes) || other.expectedMillimes == expectedMillimes)&&(identical(other.awaitingMillimes, awaitingMillimes) || other.awaitingMillimes == awaitingMillimes)&&(identical(other.awaitingCount, awaitingCount) || other.awaitingCount == awaitingCount)&&(identical(other.settledMillimes, settledMillimes) || other.settledMillimes == settledMillimes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,expectedMillimes,awaitingMillimes,awaitingCount,settledMillimes);
}

@override
String toString() {
    return 'CashSummary(expectedMillimes: $expectedMillimes, awaitingMillimes: $awaitingMillimes, awaitingCount: $awaitingCount, settledMillimes: $settledMillimes)';
}


}

/// @nodoc
abstract mixin class _$CashSummaryCopyWith<$Res> implements $CashSummaryCopyWith<$Res> {
  factory _$CashSummaryCopyWith(_CashSummary value, $Res Function(_CashSummary) _then) = __$CashSummaryCopyWithImpl;
@override @useResult
$Res call({
 int expectedMillimes, int awaitingMillimes, int awaitingCount, int settledMillimes
});




}
/// @nodoc
class __$CashSummaryCopyWithImpl<$Res>
    implements _$CashSummaryCopyWith<$Res> {
  __$CashSummaryCopyWithImpl(this._self, this._then);

  final _CashSummary _self;
  final $Res Function(_CashSummary) _then;

/// Create a copy of CashSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? expectedMillimes = null,Object? awaitingMillimes = null,Object? awaitingCount = null,Object? settledMillimes = null,}) {
  return _then(_CashSummary(
expectedMillimes: null == expectedMillimes ? _self.expectedMillimes : expectedMillimes // ignore: cast_nullable_to_non_nullable
as int,awaitingMillimes: null == awaitingMillimes ? _self.awaitingMillimes : awaitingMillimes // ignore: cast_nullable_to_non_nullable
as int,awaitingCount: null == awaitingCount ? _self.awaitingCount : awaitingCount // ignore: cast_nullable_to_non_nullable
as int,settledMillimes: null == settledMillimes ? _self.settledMillimes : settledMillimes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$OrderEvent {

 String get orderId; OrderStatus get status; DateTime get at; String? get note; String? get actorId;
/// Create a copy of OrderEvent
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderEventCopyWith<OrderEvent> get copyWith => _$OrderEventCopyWithImpl<OrderEvent>(this as OrderEvent, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OrderEvent;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderEvent&&(identical(other.orderId, _this.orderId) || other.orderId == _this.orderId)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.at, _this.at) || other.at == _this.at)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.actorId, _this.actorId) || other.actorId == _this.actorId));
}


@override
int get hashCode {
  final _this = this as OrderEvent;
  return Object.hash(runtimeType,_this.orderId,_this.status,_this.at,_this.note,_this.actorId);
}

@override
String toString() {
  final _this = this as OrderEvent;
  return 'OrderEvent(orderId: ${_this.orderId}, status: ${_this.status}, at: ${_this.at}, note: ${_this.note}, actorId: ${_this.actorId})';
}


}

/// @nodoc
abstract mixin class $OrderEventCopyWith<$Res>  {
  factory $OrderEventCopyWith(OrderEvent value, $Res Function(OrderEvent) _then) = _$OrderEventCopyWithImpl;
@useResult
$Res call({
 String orderId, OrderStatus status, DateTime at, String? note, String? actorId
});




}
/// @nodoc
class _$OrderEventCopyWithImpl<$Res>
    implements $OrderEventCopyWith<$Res> {
  _$OrderEventCopyWithImpl(this._self, this._then);

  final OrderEvent _self;
  final $Res Function(OrderEvent) _then;

/// Create a copy of OrderEvent
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? orderId = null,Object? status = null,Object? at = null,Object? note = freezed,Object? actorId = freezed,}) {
  return _then(OrderEvent(
orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrderStatus,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,actorId: freezed == actorId ? _self.actorId : actorId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderEvent].
extension OrderEventPatterns on OrderEvent {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderEvent value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderEvent() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderEvent value)  $default,){
final _that = this;
switch (_that) {
case _OrderEvent():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderEvent value)?  $default,){
final _that = this;
switch (_that) {
case _OrderEvent() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String orderId,  OrderStatus status,  DateTime at,  String? note,  String? actorId)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderEvent() when $default != null:
return $default(_that.orderId,_that.status,_that.at,_that.note,_that.actorId);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String orderId,  OrderStatus status,  DateTime at,  String? note,  String? actorId)  $default,) {final _that = this;
switch (_that) {
case _OrderEvent():
return $default(_that.orderId,_that.status,_that.at,_that.note,_that.actorId);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String orderId,  OrderStatus status,  DateTime at,  String? note,  String? actorId)?  $default,) {final _that = this;
switch (_that) {
case _OrderEvent() when $default != null:
return $default(_that.orderId,_that.status,_that.at,_that.note,_that.actorId);case _:
  return null;

}
}

}

/// @nodoc


class _OrderEvent implements OrderEvent {
  const _OrderEvent({required this.orderId, required this.status, required this.at, this.note, this.actorId});
  

@override final  String orderId;
@override final  OrderStatus status;
@override final  DateTime at;
@override final  String? note;
@override final  String? actorId;

/// Create a copy of OrderEvent
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderEventCopyWith<_OrderEvent> get copyWith => __$OrderEventCopyWithImpl<_OrderEvent>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderEvent&&(identical(other.orderId, orderId) || other.orderId == orderId)&&(identical(other.status, status) || other.status == status)&&(identical(other.at, at) || other.at == at)&&(identical(other.note, note) || other.note == note)&&(identical(other.actorId, actorId) || other.actorId == actorId));
}


@override
int get hashCode {
    return Object.hash(runtimeType,orderId,status,at,note,actorId);
}

@override
String toString() {
    return 'OrderEvent(orderId: $orderId, status: $status, at: $at, note: $note, actorId: $actorId)';
}


}

/// @nodoc
abstract mixin class _$OrderEventCopyWith<$Res> implements $OrderEventCopyWith<$Res> {
  factory _$OrderEventCopyWith(_OrderEvent value, $Res Function(_OrderEvent) _then) = __$OrderEventCopyWithImpl;
@override @useResult
$Res call({
 String orderId, OrderStatus status, DateTime at, String? note, String? actorId
});




}
/// @nodoc
class __$OrderEventCopyWithImpl<$Res>
    implements _$OrderEventCopyWith<$Res> {
  __$OrderEventCopyWithImpl(this._self, this._then);

  final _OrderEvent _self;
  final $Res Function(_OrderEvent) _then;

/// Create a copy of OrderEvent
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? orderId = null,Object? status = null,Object? at = null,Object? note = freezed,Object? actorId = freezed,}) {
  return _then(_OrderEvent(
orderId: null == orderId ? _self.orderId : orderId // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OrderStatus,at: null == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,actorId: freezed == actorId ? _self.actorId : actorId // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$OrderDelivery {

 String get recipientName; String get phone; Governorate get governorate; String get delegation; String get street; String? get secondPhone; String? get instructions;
/// Create a copy of OrderDelivery
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderDeliveryCopyWith<OrderDelivery> get copyWith => _$OrderDeliveryCopyWithImpl<OrderDelivery>(this as OrderDelivery, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OrderDelivery;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderDelivery&&(identical(other.recipientName, _this.recipientName) || other.recipientName == _this.recipientName)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.governorate, _this.governorate) || other.governorate == _this.governorate)&&(identical(other.delegation, _this.delegation) || other.delegation == _this.delegation)&&(identical(other.street, _this.street) || other.street == _this.street)&&(identical(other.secondPhone, _this.secondPhone) || other.secondPhone == _this.secondPhone)&&(identical(other.instructions, _this.instructions) || other.instructions == _this.instructions));
}


@override
int get hashCode {
  final _this = this as OrderDelivery;
  return Object.hash(runtimeType,_this.recipientName,_this.phone,_this.governorate,_this.delegation,_this.street,_this.secondPhone,_this.instructions);
}

@override
String toString() {
  final _this = this as OrderDelivery;
  return 'OrderDelivery(recipientName: ${_this.recipientName}, phone: ${_this.phone}, governorate: ${_this.governorate}, delegation: ${_this.delegation}, street: ${_this.street}, secondPhone: ${_this.secondPhone}, instructions: ${_this.instructions})';
}


}

/// @nodoc
abstract mixin class $OrderDeliveryCopyWith<$Res>  {
  factory $OrderDeliveryCopyWith(OrderDelivery value, $Res Function(OrderDelivery) _then) = _$OrderDeliveryCopyWithImpl;
@useResult
$Res call({
 String recipientName, String phone, Governorate governorate, String delegation, String street, String? secondPhone, String? instructions
});




}
/// @nodoc
class _$OrderDeliveryCopyWithImpl<$Res>
    implements $OrderDeliveryCopyWith<$Res> {
  _$OrderDeliveryCopyWithImpl(this._self, this._then);

  final OrderDelivery _self;
  final $Res Function(OrderDelivery) _then;

/// Create a copy of OrderDelivery
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? recipientName = null,Object? phone = null,Object? governorate = null,Object? delegation = null,Object? street = null,Object? secondPhone = freezed,Object? instructions = freezed,}) {
  return _then(OrderDelivery(
recipientName: null == recipientName ? _self.recipientName : recipientName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,governorate: null == governorate ? _self.governorate : governorate // ignore: cast_nullable_to_non_nullable
as Governorate,delegation: null == delegation ? _self.delegation : delegation // ignore: cast_nullable_to_non_nullable
as String,street: null == street ? _self.street : street // ignore: cast_nullable_to_non_nullable
as String,secondPhone: freezed == secondPhone ? _self.secondPhone : secondPhone // ignore: cast_nullable_to_non_nullable
as String?,instructions: freezed == instructions ? _self.instructions : instructions // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderDelivery].
extension OrderDeliveryPatterns on OrderDelivery {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderDelivery value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderDelivery() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderDelivery value)  $default,){
final _that = this;
switch (_that) {
case _OrderDelivery():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderDelivery value)?  $default,){
final _that = this;
switch (_that) {
case _OrderDelivery() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String recipientName,  String phone,  Governorate governorate,  String delegation,  String street,  String? secondPhone,  String? instructions)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderDelivery() when $default != null:
return $default(_that.recipientName,_that.phone,_that.governorate,_that.delegation,_that.street,_that.secondPhone,_that.instructions);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String recipientName,  String phone,  Governorate governorate,  String delegation,  String street,  String? secondPhone,  String? instructions)  $default,) {final _that = this;
switch (_that) {
case _OrderDelivery():
return $default(_that.recipientName,_that.phone,_that.governorate,_that.delegation,_that.street,_that.secondPhone,_that.instructions);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String recipientName,  String phone,  Governorate governorate,  String delegation,  String street,  String? secondPhone,  String? instructions)?  $default,) {final _that = this;
switch (_that) {
case _OrderDelivery() when $default != null:
return $default(_that.recipientName,_that.phone,_that.governorate,_that.delegation,_that.street,_that.secondPhone,_that.instructions);case _:
  return null;

}
}

}

/// @nodoc


class _OrderDelivery implements OrderDelivery {
  const _OrderDelivery({required this.recipientName, required this.phone, required this.governorate, required this.delegation, required this.street, this.secondPhone, this.instructions});
  

@override final  String recipientName;
@override final  String phone;
@override final  Governorate governorate;
@override final  String delegation;
@override final  String street;
@override final  String? secondPhone;
@override final  String? instructions;

/// Create a copy of OrderDelivery
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderDeliveryCopyWith<_OrderDelivery> get copyWith => __$OrderDeliveryCopyWithImpl<_OrderDelivery>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderDelivery&&(identical(other.recipientName, recipientName) || other.recipientName == recipientName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.governorate, governorate) || other.governorate == governorate)&&(identical(other.delegation, delegation) || other.delegation == delegation)&&(identical(other.street, street) || other.street == street)&&(identical(other.secondPhone, secondPhone) || other.secondPhone == secondPhone)&&(identical(other.instructions, instructions) || other.instructions == instructions));
}


@override
int get hashCode {
    return Object.hash(runtimeType,recipientName,phone,governorate,delegation,street,secondPhone,instructions);
}

@override
String toString() {
    return 'OrderDelivery(recipientName: $recipientName, phone: $phone, governorate: $governorate, delegation: $delegation, street: $street, secondPhone: $secondPhone, instructions: $instructions)';
}


}

/// @nodoc
abstract mixin class _$OrderDeliveryCopyWith<$Res> implements $OrderDeliveryCopyWith<$Res> {
  factory _$OrderDeliveryCopyWith(_OrderDelivery value, $Res Function(_OrderDelivery) _then) = __$OrderDeliveryCopyWithImpl;
@override @useResult
$Res call({
 String recipientName, String phone, Governorate governorate, String delegation, String street, String? secondPhone, String? instructions
});




}
/// @nodoc
class __$OrderDeliveryCopyWithImpl<$Res>
    implements _$OrderDeliveryCopyWith<$Res> {
  __$OrderDeliveryCopyWithImpl(this._self, this._then);

  final _OrderDelivery _self;
  final $Res Function(_OrderDelivery) _then;

/// Create a copy of OrderDelivery
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? recipientName = null,Object? phone = null,Object? governorate = null,Object? delegation = null,Object? street = null,Object? secondPhone = freezed,Object? instructions = freezed,}) {
  return _then(_OrderDelivery(
recipientName: null == recipientName ? _self.recipientName : recipientName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,governorate: null == governorate ? _self.governorate : governorate // ignore: cast_nullable_to_non_nullable
as Governorate,delegation: null == delegation ? _self.delegation : delegation // ignore: cast_nullable_to_non_nullable
as String,street: null == street ? _self.street : street // ignore: cast_nullable_to_non_nullable
as String,secondPhone: freezed == secondPhone ? _self.secondPhone : secondPhone // ignore: cast_nullable_to_non_nullable
as String?,instructions: freezed == instructions ? _self.instructions : instructions // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$OrderLine {

 String get purchaseId; String get itemId; int get code; String get title; SellingMethod get method; int get priceMillimes;
/// Create a copy of OrderLine
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderLineCopyWith<OrderLine> get copyWith => _$OrderLineCopyWithImpl<OrderLine>(this as OrderLine, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OrderLine;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderLine&&(identical(other.purchaseId, _this.purchaseId) || other.purchaseId == _this.purchaseId)&&(identical(other.itemId, _this.itemId) || other.itemId == _this.itemId)&&(identical(other.code, _this.code) || other.code == _this.code)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.method, _this.method) || other.method == _this.method)&&(identical(other.priceMillimes, _this.priceMillimes) || other.priceMillimes == _this.priceMillimes));
}


@override
int get hashCode {
  final _this = this as OrderLine;
  return Object.hash(runtimeType,_this.purchaseId,_this.itemId,_this.code,_this.title,_this.method,_this.priceMillimes);
}

@override
String toString() {
  final _this = this as OrderLine;
  return 'OrderLine(purchaseId: ${_this.purchaseId}, itemId: ${_this.itemId}, code: ${_this.code}, title: ${_this.title}, method: ${_this.method}, priceMillimes: ${_this.priceMillimes})';
}


}

/// @nodoc
abstract mixin class $OrderLineCopyWith<$Res>  {
  factory $OrderLineCopyWith(OrderLine value, $Res Function(OrderLine) _then) = _$OrderLineCopyWithImpl;
@useResult
$Res call({
 String purchaseId, String itemId, int code, String title, SellingMethod method, int priceMillimes
});




}
/// @nodoc
class _$OrderLineCopyWithImpl<$Res>
    implements $OrderLineCopyWith<$Res> {
  _$OrderLineCopyWithImpl(this._self, this._then);

  final OrderLine _self;
  final $Res Function(OrderLine) _then;

/// Create a copy of OrderLine
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? purchaseId = null,Object? itemId = null,Object? code = null,Object? title = null,Object? method = null,Object? priceMillimes = null,}) {
  return _then(OrderLine(
purchaseId: null == purchaseId ? _self.purchaseId : purchaseId // ignore: cast_nullable_to_non_nullable
as String,itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as SellingMethod,priceMillimes: null == priceMillimes ? _self.priceMillimes : priceMillimes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [OrderLine].
extension OrderLinePatterns on OrderLine {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderLine value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderLine() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderLine value)  $default,){
final _that = this;
switch (_that) {
case _OrderLine():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderLine value)?  $default,){
final _that = this;
switch (_that) {
case _OrderLine() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String purchaseId,  String itemId,  int code,  String title,  SellingMethod method,  int priceMillimes)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderLine() when $default != null:
return $default(_that.purchaseId,_that.itemId,_that.code,_that.title,_that.method,_that.priceMillimes);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String purchaseId,  String itemId,  int code,  String title,  SellingMethod method,  int priceMillimes)  $default,) {final _that = this;
switch (_that) {
case _OrderLine():
return $default(_that.purchaseId,_that.itemId,_that.code,_that.title,_that.method,_that.priceMillimes);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String purchaseId,  String itemId,  int code,  String title,  SellingMethod method,  int priceMillimes)?  $default,) {final _that = this;
switch (_that) {
case _OrderLine() when $default != null:
return $default(_that.purchaseId,_that.itemId,_that.code,_that.title,_that.method,_that.priceMillimes);case _:
  return null;

}
}

}

/// @nodoc


class _OrderLine implements OrderLine {
  const _OrderLine({required this.purchaseId, required this.itemId, required this.code, required this.title, required this.method, required this.priceMillimes});
  

@override final  String purchaseId;
@override final  String itemId;
@override final  int code;
@override final  String title;
@override final  SellingMethod method;
@override final  int priceMillimes;

/// Create a copy of OrderLine
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderLineCopyWith<_OrderLine> get copyWith => __$OrderLineCopyWithImpl<_OrderLine>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderLine&&(identical(other.purchaseId, purchaseId) || other.purchaseId == purchaseId)&&(identical(other.itemId, itemId) || other.itemId == itemId)&&(identical(other.code, code) || other.code == code)&&(identical(other.title, title) || other.title == title)&&(identical(other.method, method) || other.method == method)&&(identical(other.priceMillimes, priceMillimes) || other.priceMillimes == priceMillimes));
}


@override
int get hashCode {
    return Object.hash(runtimeType,purchaseId,itemId,code,title,method,priceMillimes);
}

@override
String toString() {
    return 'OrderLine(purchaseId: $purchaseId, itemId: $itemId, code: $code, title: $title, method: $method, priceMillimes: $priceMillimes)';
}


}

/// @nodoc
abstract mixin class _$OrderLineCopyWith<$Res> implements $OrderLineCopyWith<$Res> {
  factory _$OrderLineCopyWith(_OrderLine value, $Res Function(_OrderLine) _then) = __$OrderLineCopyWithImpl;
@override @useResult
$Res call({
 String purchaseId, String itemId, int code, String title, SellingMethod method, int priceMillimes
});




}
/// @nodoc
class __$OrderLineCopyWithImpl<$Res>
    implements _$OrderLineCopyWith<$Res> {
  __$OrderLineCopyWithImpl(this._self, this._then);

  final _OrderLine _self;
  final $Res Function(_OrderLine) _then;

/// Create a copy of OrderLine
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? purchaseId = null,Object? itemId = null,Object? code = null,Object? title = null,Object? method = null,Object? priceMillimes = null,}) {
  return _then(_OrderLine(
purchaseId: null == purchaseId ? _self.purchaseId : purchaseId // ignore: cast_nullable_to_non_nullable
as String,itemId: null == itemId ? _self.itemId : itemId // ignore: cast_nullable_to_non_nullable
as String,code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as int,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,method: null == method ? _self.method : method // ignore: cast_nullable_to_non_nullable
as SellingMethod,priceMillimes: null == priceMillimes ? _self.priceMillimes : priceMillimes // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$OrderSummary {

 Order get order; List<OrderLine> get lines; String get buyerName; String get liveTitle; String get sellerName;/// Open orders only: when it expires unless the buyer confirms.
 DateTime? get confirmBy;/// Every status it went through, oldest first.
 List<OrderEvent> get events;/// The seller's private preparation note; only ever filled for the
/// seller (P2-02).
 String? get sellerNote;/// The order changed since the person reading it last opened it (P2-05).
 bool get hasUpdate;/// The buyer's requests on the order, newest first (P2-06).
 List<OrderRequest> get requests;/// Until when the buyer can report a problem after delivery (P2-06).
 DateTime? get reportUntil;/// The number of the order whose package this one travels in (P4-05).
 int? get packageLeadNumber;
/// Create a copy of OrderSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderSummaryCopyWith<OrderSummary> get copyWith => _$OrderSummaryCopyWithImpl<OrderSummary>(this as OrderSummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OrderSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderSummary&&(identical(other.order, _this.order) || other.order == _this.order)&&const DeepCollectionEquality().equals(other.lines, _this.lines)&&(identical(other.buyerName, _this.buyerName) || other.buyerName == _this.buyerName)&&(identical(other.liveTitle, _this.liveTitle) || other.liveTitle == _this.liveTitle)&&(identical(other.sellerName, _this.sellerName) || other.sellerName == _this.sellerName)&&(identical(other.confirmBy, _this.confirmBy) || other.confirmBy == _this.confirmBy)&&const DeepCollectionEquality().equals(other.events, _this.events)&&(identical(other.sellerNote, _this.sellerNote) || other.sellerNote == _this.sellerNote)&&(identical(other.hasUpdate, _this.hasUpdate) || other.hasUpdate == _this.hasUpdate)&&const DeepCollectionEquality().equals(other.requests, _this.requests)&&(identical(other.reportUntil, _this.reportUntil) || other.reportUntil == _this.reportUntil)&&(identical(other.packageLeadNumber, _this.packageLeadNumber) || other.packageLeadNumber == _this.packageLeadNumber));
}


@override
int get hashCode {
  final _this = this as OrderSummary;
  return Object.hash(runtimeType,_this.order,const DeepCollectionEquality().hash(_this.lines),_this.buyerName,_this.liveTitle,_this.sellerName,_this.confirmBy,const DeepCollectionEquality().hash(_this.events),_this.sellerNote,_this.hasUpdate,const DeepCollectionEquality().hash(_this.requests),_this.reportUntil,_this.packageLeadNumber);
}

@override
String toString() {
  final _this = this as OrderSummary;
  return 'OrderSummary(order: ${_this.order}, lines: ${_this.lines}, buyerName: ${_this.buyerName}, liveTitle: ${_this.liveTitle}, sellerName: ${_this.sellerName}, confirmBy: ${_this.confirmBy}, events: ${_this.events}, sellerNote: ${_this.sellerNote}, hasUpdate: ${_this.hasUpdate}, requests: ${_this.requests}, reportUntil: ${_this.reportUntil}, packageLeadNumber: ${_this.packageLeadNumber})';
}


}

/// @nodoc
abstract mixin class $OrderSummaryCopyWith<$Res>  {
  factory $OrderSummaryCopyWith(OrderSummary value, $Res Function(OrderSummary) _then) = _$OrderSummaryCopyWithImpl;
@useResult
$Res call({
 Order order, List<OrderLine> lines, String buyerName, String liveTitle, String sellerName, DateTime? confirmBy, List<OrderEvent> events, String? sellerNote, bool hasUpdate, List<OrderRequest> requests, DateTime? reportUntil, int? packageLeadNumber
});


$OrderCopyWith<$Res> get order;

}
/// @nodoc
class _$OrderSummaryCopyWithImpl<$Res>
    implements $OrderSummaryCopyWith<$Res> {
  _$OrderSummaryCopyWithImpl(this._self, this._then);

  final OrderSummary _self;
  final $Res Function(OrderSummary) _then;

/// Create a copy of OrderSummary
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? order = null,Object? lines = null,Object? buyerName = null,Object? liveTitle = null,Object? sellerName = null,Object? confirmBy = freezed,Object? events = null,Object? sellerNote = freezed,Object? hasUpdate = null,Object? requests = null,Object? reportUntil = freezed,Object? packageLeadNumber = freezed,}) {
  return _then(OrderSummary(
order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as Order,lines: null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as List<OrderLine>,buyerName: null == buyerName ? _self.buyerName : buyerName // ignore: cast_nullable_to_non_nullable
as String,liveTitle: null == liveTitle ? _self.liveTitle : liveTitle // ignore: cast_nullable_to_non_nullable
as String,sellerName: null == sellerName ? _self.sellerName : sellerName // ignore: cast_nullable_to_non_nullable
as String,confirmBy: freezed == confirmBy ? _self.confirmBy : confirmBy // ignore: cast_nullable_to_non_nullable
as DateTime?,events: null == events ? _self.events : events // ignore: cast_nullable_to_non_nullable
as List<OrderEvent>,sellerNote: freezed == sellerNote ? _self.sellerNote : sellerNote // ignore: cast_nullable_to_non_nullable
as String?,hasUpdate: null == hasUpdate ? _self.hasUpdate : hasUpdate // ignore: cast_nullable_to_non_nullable
as bool,requests: null == requests ? _self.requests : requests // ignore: cast_nullable_to_non_nullable
as List<OrderRequest>,reportUntil: freezed == reportUntil ? _self.reportUntil : reportUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,packageLeadNumber: freezed == packageLeadNumber ? _self.packageLeadNumber : packageLeadNumber // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of OrderSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderCopyWith<$Res> get order {
  
  return $OrderCopyWith<$Res>(_self.order, (value) {
    return _then(_self.copyWith(order: value));
  });
}
}


/// Adds pattern-matching-related methods to [OrderSummary].
extension OrderSummaryPatterns on OrderSummary {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _OrderSummary value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _OrderSummary() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _OrderSummary value)  $default,){
final _that = this;
switch (_that) {
case _OrderSummary():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _OrderSummary value)?  $default,){
final _that = this;
switch (_that) {
case _OrderSummary() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Order order,  List<OrderLine> lines,  String buyerName,  String liveTitle,  String sellerName,  DateTime? confirmBy,  List<OrderEvent> events,  String? sellerNote,  bool hasUpdate,  List<OrderRequest> requests,  DateTime? reportUntil,  int? packageLeadNumber)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderSummary() when $default != null:
return $default(_that.order,_that.lines,_that.buyerName,_that.liveTitle,_that.sellerName,_that.confirmBy,_that.events,_that.sellerNote,_that.hasUpdate,_that.requests,_that.reportUntil,_that.packageLeadNumber);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Order order,  List<OrderLine> lines,  String buyerName,  String liveTitle,  String sellerName,  DateTime? confirmBy,  List<OrderEvent> events,  String? sellerNote,  bool hasUpdate,  List<OrderRequest> requests,  DateTime? reportUntil,  int? packageLeadNumber)  $default,) {final _that = this;
switch (_that) {
case _OrderSummary():
return $default(_that.order,_that.lines,_that.buyerName,_that.liveTitle,_that.sellerName,_that.confirmBy,_that.events,_that.sellerNote,_that.hasUpdate,_that.requests,_that.reportUntil,_that.packageLeadNumber);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Order order,  List<OrderLine> lines,  String buyerName,  String liveTitle,  String sellerName,  DateTime? confirmBy,  List<OrderEvent> events,  String? sellerNote,  bool hasUpdate,  List<OrderRequest> requests,  DateTime? reportUntil,  int? packageLeadNumber)?  $default,) {final _that = this;
switch (_that) {
case _OrderSummary() when $default != null:
return $default(_that.order,_that.lines,_that.buyerName,_that.liveTitle,_that.sellerName,_that.confirmBy,_that.events,_that.sellerNote,_that.hasUpdate,_that.requests,_that.reportUntil,_that.packageLeadNumber);case _:
  return null;

}
}

}

/// @nodoc


class _OrderSummary extends OrderSummary {
  const _OrderSummary({required this.order, required  List<OrderLine> lines, required this.buyerName, required this.liveTitle, this.sellerName = '', this.confirmBy,  List<OrderEvent> events = const <OrderEvent>[], this.sellerNote, this.hasUpdate = false,  List<OrderRequest> requests = const <OrderRequest>[], this.reportUntil, this.packageLeadNumber}): _lines = lines,_events = events,_requests = requests,super._();
  

@override final  Order order;
 final  List<OrderLine> _lines;
@override List<OrderLine> get lines {
  if (_lines is EqualUnmodifiableListView) return _lines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lines);
}

@override final  String buyerName;
@override final  String liveTitle;
@override@JsonKey() final  String sellerName;
/// Open orders only: when it expires unless the buyer confirms.
@override final  DateTime? confirmBy;
/// Every status it went through, oldest first.
 final  List<OrderEvent> _events;
/// Every status it went through, oldest first.
@override@JsonKey() List<OrderEvent> get events {
  if (_events is EqualUnmodifiableListView) return _events;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_events);
}

/// The seller's private preparation note; only ever filled for the
/// seller (P2-02).
@override final  String? sellerNote;
/// The order changed since the person reading it last opened it (P2-05).
@override@JsonKey() final  bool hasUpdate;
/// The buyer's requests on the order, newest first (P2-06).
 final  List<OrderRequest> _requests;
/// The buyer's requests on the order, newest first (P2-06).
@override@JsonKey() List<OrderRequest> get requests {
  if (_requests is EqualUnmodifiableListView) return _requests;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_requests);
}

/// Until when the buyer can report a problem after delivery (P2-06).
@override final  DateTime? reportUntil;
/// The number of the order whose package this one travels in (P4-05).
@override final  int? packageLeadNumber;

/// Create a copy of OrderSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderSummaryCopyWith<_OrderSummary> get copyWith => __$OrderSummaryCopyWithImpl<_OrderSummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderSummary&&(identical(other.order, order) || other.order == order)&&const DeepCollectionEquality().equals(other.lines, _lines)&&(identical(other.buyerName, buyerName) || other.buyerName == buyerName)&&(identical(other.liveTitle, liveTitle) || other.liveTitle == liveTitle)&&(identical(other.sellerName, sellerName) || other.sellerName == sellerName)&&(identical(other.confirmBy, confirmBy) || other.confirmBy == confirmBy)&&const DeepCollectionEquality().equals(other.events, _events)&&(identical(other.sellerNote, sellerNote) || other.sellerNote == sellerNote)&&(identical(other.hasUpdate, hasUpdate) || other.hasUpdate == hasUpdate)&&const DeepCollectionEquality().equals(other.requests, _requests)&&(identical(other.reportUntil, reportUntil) || other.reportUntil == reportUntil)&&(identical(other.packageLeadNumber, packageLeadNumber) || other.packageLeadNumber == packageLeadNumber));
}


@override
int get hashCode {
    return Object.hash(runtimeType,order,const DeepCollectionEquality().hash(_lines),buyerName,liveTitle,sellerName,confirmBy,const DeepCollectionEquality().hash(_events),sellerNote,hasUpdate,const DeepCollectionEquality().hash(_requests),reportUntil,packageLeadNumber);
}

@override
String toString() {
    return 'OrderSummary(order: $order, lines: $lines, buyerName: $buyerName, liveTitle: $liveTitle, sellerName: $sellerName, confirmBy: $confirmBy, events: $events, sellerNote: $sellerNote, hasUpdate: $hasUpdate, requests: $requests, reportUntil: $reportUntil, packageLeadNumber: $packageLeadNumber)';
}


}

/// @nodoc
abstract mixin class _$OrderSummaryCopyWith<$Res> implements $OrderSummaryCopyWith<$Res> {
  factory _$OrderSummaryCopyWith(_OrderSummary value, $Res Function(_OrderSummary) _then) = __$OrderSummaryCopyWithImpl;
@override @useResult
$Res call({
 Order order, List<OrderLine> lines, String buyerName, String liveTitle, String sellerName, DateTime? confirmBy, List<OrderEvent> events, String? sellerNote, bool hasUpdate, List<OrderRequest> requests, DateTime? reportUntil, int? packageLeadNumber
});


@override $OrderCopyWith<$Res> get order;

}
/// @nodoc
class __$OrderSummaryCopyWithImpl<$Res>
    implements _$OrderSummaryCopyWith<$Res> {
  __$OrderSummaryCopyWithImpl(this._self, this._then);

  final _OrderSummary _self;
  final $Res Function(_OrderSummary) _then;

/// Create a copy of OrderSummary
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? order = null,Object? lines = null,Object? buyerName = null,Object? liveTitle = null,Object? sellerName = null,Object? confirmBy = freezed,Object? events = null,Object? sellerNote = freezed,Object? hasUpdate = null,Object? requests = null,Object? reportUntil = freezed,Object? packageLeadNumber = freezed,}) {
  return _then(_OrderSummary(
order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as Order,lines: null == lines ? _self._lines : lines // ignore: cast_nullable_to_non_nullable
as List<OrderLine>,buyerName: null == buyerName ? _self.buyerName : buyerName // ignore: cast_nullable_to_non_nullable
as String,liveTitle: null == liveTitle ? _self.liveTitle : liveTitle // ignore: cast_nullable_to_non_nullable
as String,sellerName: null == sellerName ? _self.sellerName : sellerName // ignore: cast_nullable_to_non_nullable
as String,confirmBy: freezed == confirmBy ? _self.confirmBy : confirmBy // ignore: cast_nullable_to_non_nullable
as DateTime?,events: null == events ? _self._events : events // ignore: cast_nullable_to_non_nullable
as List<OrderEvent>,sellerNote: freezed == sellerNote ? _self.sellerNote : sellerNote // ignore: cast_nullable_to_non_nullable
as String?,hasUpdate: null == hasUpdate ? _self.hasUpdate : hasUpdate // ignore: cast_nullable_to_non_nullable
as bool,requests: null == requests ? _self._requests : requests // ignore: cast_nullable_to_non_nullable
as List<OrderRequest>,reportUntil: freezed == reportUntil ? _self.reportUntil : reportUntil // ignore: cast_nullable_to_non_nullable
as DateTime?,packageLeadNumber: freezed == packageLeadNumber ? _self.packageLeadNumber : packageLeadNumber // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of OrderSummary
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$OrderCopyWith<$Res> get order {
  
  return $OrderCopyWith<$Res>(_self.order, (value) {
    return _then(_self.copyWith(order: value));
  });
}
}

// dart format on
