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
 int get number; String get liveId; String get sellerId; String get buyerId; DateTime get createdAt; OrderStatus get status;/// Where the package goes, copied from the buyer's address at checkout
/// (P1-11), so a later change of address book does not move it.
 OrderDelivery? get delivery;/// The shop's fee for [delivery]'s governorate, set at checkout.
 int? get deliveryFeeMillimes; DateTime? get checkedOutAt;/// The subtotal the buyer confirmed. When products are added or passed
/// on afterwards, the order goes back to [OrderStatus.open] and the buyer
/// confirms the new amount.
 int? get confirmedSubtotalMillimes;/// When the seller confirmed it (P1-12).
 DateTime? get sellerConfirmedAt;/// When it expired or was cancelled.
 DateTime? get closedAt;/// The seller's reason for cancelling (scope 2.15).
 String? get cancelReason;
/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderCopyWith<Order> get copyWith => _$OrderCopyWithImpl<Order>(this as Order, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Order;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Order&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.liveId, _this.liveId) || other.liveId == _this.liveId)&&(identical(other.sellerId, _this.sellerId) || other.sellerId == _this.sellerId)&&(identical(other.buyerId, _this.buyerId) || other.buyerId == _this.buyerId)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.delivery, _this.delivery) || other.delivery == _this.delivery)&&(identical(other.deliveryFeeMillimes, _this.deliveryFeeMillimes) || other.deliveryFeeMillimes == _this.deliveryFeeMillimes)&&(identical(other.checkedOutAt, _this.checkedOutAt) || other.checkedOutAt == _this.checkedOutAt)&&(identical(other.confirmedSubtotalMillimes, _this.confirmedSubtotalMillimes) || other.confirmedSubtotalMillimes == _this.confirmedSubtotalMillimes)&&(identical(other.sellerConfirmedAt, _this.sellerConfirmedAt) || other.sellerConfirmedAt == _this.sellerConfirmedAt)&&(identical(other.closedAt, _this.closedAt) || other.closedAt == _this.closedAt)&&(identical(other.cancelReason, _this.cancelReason) || other.cancelReason == _this.cancelReason));
}


@override
int get hashCode {
  final _this = this as Order;
  return Object.hash(runtimeType,_this.id,_this.number,_this.liveId,_this.sellerId,_this.buyerId,_this.createdAt,_this.status,_this.delivery,_this.deliveryFeeMillimes,_this.checkedOutAt,_this.confirmedSubtotalMillimes,_this.sellerConfirmedAt,_this.closedAt,_this.cancelReason);
}

@override
String toString() {
  final _this = this as Order;
  return 'Order(id: ${_this.id}, number: ${_this.number}, liveId: ${_this.liveId}, sellerId: ${_this.sellerId}, buyerId: ${_this.buyerId}, createdAt: ${_this.createdAt}, status: ${_this.status}, delivery: ${_this.delivery}, deliveryFeeMillimes: ${_this.deliveryFeeMillimes}, checkedOutAt: ${_this.checkedOutAt}, confirmedSubtotalMillimes: ${_this.confirmedSubtotalMillimes}, sellerConfirmedAt: ${_this.sellerConfirmedAt}, closedAt: ${_this.closedAt}, cancelReason: ${_this.cancelReason})';
}


}

/// @nodoc
abstract mixin class $OrderCopyWith<$Res>  {
  factory $OrderCopyWith(Order value, $Res Function(Order) _then) = _$OrderCopyWithImpl;
@useResult
$Res call({
 String id, int number, String liveId, String sellerId, String buyerId, DateTime createdAt, OrderStatus status, OrderDelivery? delivery, int? deliveryFeeMillimes, DateTime? checkedOutAt, int? confirmedSubtotalMillimes, DateTime? sellerConfirmedAt, DateTime? closedAt, String? cancelReason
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
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? number = null,Object? liveId = null,Object? sellerId = null,Object? buyerId = null,Object? createdAt = null,Object? status = null,Object? delivery = freezed,Object? deliveryFeeMillimes = freezed,Object? checkedOutAt = freezed,Object? confirmedSubtotalMillimes = freezed,Object? sellerConfirmedAt = freezed,Object? closedAt = freezed,Object? cancelReason = freezed,}) {
  return _then(Order(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,liveId: null == liveId ? _self.liveId : liveId // ignore: cast_nullable_to_non_nullable
as String,sellerId: null == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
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
as String?,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int number,  String liveId,  String sellerId,  String buyerId,  DateTime createdAt,  OrderStatus status,  OrderDelivery? delivery,  int? deliveryFeeMillimes,  DateTime? checkedOutAt,  int? confirmedSubtotalMillimes,  DateTime? sellerConfirmedAt,  DateTime? closedAt,  String? cancelReason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Order() when $default != null:
return $default(_that.id,_that.number,_that.liveId,_that.sellerId,_that.buyerId,_that.createdAt,_that.status,_that.delivery,_that.deliveryFeeMillimes,_that.checkedOutAt,_that.confirmedSubtotalMillimes,_that.sellerConfirmedAt,_that.closedAt,_that.cancelReason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int number,  String liveId,  String sellerId,  String buyerId,  DateTime createdAt,  OrderStatus status,  OrderDelivery? delivery,  int? deliveryFeeMillimes,  DateTime? checkedOutAt,  int? confirmedSubtotalMillimes,  DateTime? sellerConfirmedAt,  DateTime? closedAt,  String? cancelReason)  $default,) {final _that = this;
switch (_that) {
case _Order():
return $default(_that.id,_that.number,_that.liveId,_that.sellerId,_that.buyerId,_that.createdAt,_that.status,_that.delivery,_that.deliveryFeeMillimes,_that.checkedOutAt,_that.confirmedSubtotalMillimes,_that.sellerConfirmedAt,_that.closedAt,_that.cancelReason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int number,  String liveId,  String sellerId,  String buyerId,  DateTime createdAt,  OrderStatus status,  OrderDelivery? delivery,  int? deliveryFeeMillimes,  DateTime? checkedOutAt,  int? confirmedSubtotalMillimes,  DateTime? sellerConfirmedAt,  DateTime? closedAt,  String? cancelReason)?  $default,) {final _that = this;
switch (_that) {
case _Order() when $default != null:
return $default(_that.id,_that.number,_that.liveId,_that.sellerId,_that.buyerId,_that.createdAt,_that.status,_that.delivery,_that.deliveryFeeMillimes,_that.checkedOutAt,_that.confirmedSubtotalMillimes,_that.sellerConfirmedAt,_that.closedAt,_that.cancelReason);case _:
  return null;

}
}

}

/// @nodoc


class _Order extends Order {
  const _Order({required this.id, required this.number, required this.liveId, required this.sellerId, required this.buyerId, required this.createdAt, this.status = OrderStatus.open, this.delivery, this.deliveryFeeMillimes, this.checkedOutAt, this.confirmedSubtotalMillimes, this.sellerConfirmedAt, this.closedAt, this.cancelReason}): super._();
  

@override final  String id;
/// Shown as FRP-10248.
@override final  int number;
@override final  String liveId;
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

/// Create a copy of Order
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderCopyWith<_Order> get copyWith => __$OrderCopyWithImpl<_Order>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Order&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.liveId, liveId) || other.liveId == liveId)&&(identical(other.sellerId, sellerId) || other.sellerId == sellerId)&&(identical(other.buyerId, buyerId) || other.buyerId == buyerId)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.status, status) || other.status == status)&&(identical(other.delivery, delivery) || other.delivery == delivery)&&(identical(other.deliveryFeeMillimes, deliveryFeeMillimes) || other.deliveryFeeMillimes == deliveryFeeMillimes)&&(identical(other.checkedOutAt, checkedOutAt) || other.checkedOutAt == checkedOutAt)&&(identical(other.confirmedSubtotalMillimes, confirmedSubtotalMillimes) || other.confirmedSubtotalMillimes == confirmedSubtotalMillimes)&&(identical(other.sellerConfirmedAt, sellerConfirmedAt) || other.sellerConfirmedAt == sellerConfirmedAt)&&(identical(other.closedAt, closedAt) || other.closedAt == closedAt)&&(identical(other.cancelReason, cancelReason) || other.cancelReason == cancelReason));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,number,liveId,sellerId,buyerId,createdAt,status,delivery,deliveryFeeMillimes,checkedOutAt,confirmedSubtotalMillimes,sellerConfirmedAt,closedAt,cancelReason);
}

@override
String toString() {
    return 'Order(id: $id, number: $number, liveId: $liveId, sellerId: $sellerId, buyerId: $buyerId, createdAt: $createdAt, status: $status, delivery: $delivery, deliveryFeeMillimes: $deliveryFeeMillimes, checkedOutAt: $checkedOutAt, confirmedSubtotalMillimes: $confirmedSubtotalMillimes, sellerConfirmedAt: $sellerConfirmedAt, closedAt: $closedAt, cancelReason: $cancelReason)';
}


}

/// @nodoc
abstract mixin class _$OrderCopyWith<$Res> implements $OrderCopyWith<$Res> {
  factory _$OrderCopyWith(_Order value, $Res Function(_Order) _then) = __$OrderCopyWithImpl;
@override @useResult
$Res call({
 String id, int number, String liveId, String sellerId, String buyerId, DateTime createdAt, OrderStatus status, OrderDelivery? delivery, int? deliveryFeeMillimes, DateTime? checkedOutAt, int? confirmedSubtotalMillimes, DateTime? sellerConfirmedAt, DateTime? closedAt, String? cancelReason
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
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? number = null,Object? liveId = null,Object? sellerId = null,Object? buyerId = null,Object? createdAt = null,Object? status = null,Object? delivery = freezed,Object? deliveryFeeMillimes = freezed,Object? checkedOutAt = freezed,Object? confirmedSubtotalMillimes = freezed,Object? sellerConfirmedAt = freezed,Object? closedAt = freezed,Object? cancelReason = freezed,}) {
  return _then(_Order(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as int,liveId: null == liveId ? _self.liveId : liveId // ignore: cast_nullable_to_non_nullable
as String,sellerId: null == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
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
as String?,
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
 DateTime? get confirmBy;
/// Create a copy of OrderSummary
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OrderSummaryCopyWith<OrderSummary> get copyWith => _$OrderSummaryCopyWithImpl<OrderSummary>(this as OrderSummary, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as OrderSummary;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is OrderSummary&&(identical(other.order, _this.order) || other.order == _this.order)&&const DeepCollectionEquality().equals(other.lines, _this.lines)&&(identical(other.buyerName, _this.buyerName) || other.buyerName == _this.buyerName)&&(identical(other.liveTitle, _this.liveTitle) || other.liveTitle == _this.liveTitle)&&(identical(other.sellerName, _this.sellerName) || other.sellerName == _this.sellerName)&&(identical(other.confirmBy, _this.confirmBy) || other.confirmBy == _this.confirmBy));
}


@override
int get hashCode {
  final _this = this as OrderSummary;
  return Object.hash(runtimeType,_this.order,const DeepCollectionEquality().hash(_this.lines),_this.buyerName,_this.liveTitle,_this.sellerName,_this.confirmBy);
}

@override
String toString() {
  final _this = this as OrderSummary;
  return 'OrderSummary(order: ${_this.order}, lines: ${_this.lines}, buyerName: ${_this.buyerName}, liveTitle: ${_this.liveTitle}, sellerName: ${_this.sellerName}, confirmBy: ${_this.confirmBy})';
}


}

/// @nodoc
abstract mixin class $OrderSummaryCopyWith<$Res>  {
  factory $OrderSummaryCopyWith(OrderSummary value, $Res Function(OrderSummary) _then) = _$OrderSummaryCopyWithImpl;
@useResult
$Res call({
 Order order, List<OrderLine> lines, String buyerName, String liveTitle, String sellerName, DateTime? confirmBy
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
@pragma('vm:prefer-inline') @override $Res call({Object? order = null,Object? lines = null,Object? buyerName = null,Object? liveTitle = null,Object? sellerName = null,Object? confirmBy = freezed,}) {
  return _then(OrderSummary(
order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as Order,lines: null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as List<OrderLine>,buyerName: null == buyerName ? _self.buyerName : buyerName // ignore: cast_nullable_to_non_nullable
as String,liveTitle: null == liveTitle ? _self.liveTitle : liveTitle // ignore: cast_nullable_to_non_nullable
as String,sellerName: null == sellerName ? _self.sellerName : sellerName // ignore: cast_nullable_to_non_nullable
as String,confirmBy: freezed == confirmBy ? _self.confirmBy : confirmBy // ignore: cast_nullable_to_non_nullable
as DateTime?,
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Order order,  List<OrderLine> lines,  String buyerName,  String liveTitle,  String sellerName,  DateTime? confirmBy)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _OrderSummary() when $default != null:
return $default(_that.order,_that.lines,_that.buyerName,_that.liveTitle,_that.sellerName,_that.confirmBy);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Order order,  List<OrderLine> lines,  String buyerName,  String liveTitle,  String sellerName,  DateTime? confirmBy)  $default,) {final _that = this;
switch (_that) {
case _OrderSummary():
return $default(_that.order,_that.lines,_that.buyerName,_that.liveTitle,_that.sellerName,_that.confirmBy);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Order order,  List<OrderLine> lines,  String buyerName,  String liveTitle,  String sellerName,  DateTime? confirmBy)?  $default,) {final _that = this;
switch (_that) {
case _OrderSummary() when $default != null:
return $default(_that.order,_that.lines,_that.buyerName,_that.liveTitle,_that.sellerName,_that.confirmBy);case _:
  return null;

}
}

}

/// @nodoc


class _OrderSummary extends OrderSummary {
  const _OrderSummary({required this.order, required  List<OrderLine> lines, required this.buyerName, required this.liveTitle, this.sellerName = '', this.confirmBy}): _lines = lines,super._();
  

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

/// Create a copy of OrderSummary
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OrderSummaryCopyWith<_OrderSummary> get copyWith => __$OrderSummaryCopyWithImpl<_OrderSummary>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _OrderSummary&&(identical(other.order, order) || other.order == order)&&const DeepCollectionEquality().equals(other.lines, _lines)&&(identical(other.buyerName, buyerName) || other.buyerName == buyerName)&&(identical(other.liveTitle, liveTitle) || other.liveTitle == liveTitle)&&(identical(other.sellerName, sellerName) || other.sellerName == sellerName)&&(identical(other.confirmBy, confirmBy) || other.confirmBy == confirmBy));
}


@override
int get hashCode {
    return Object.hash(runtimeType,order,const DeepCollectionEquality().hash(_lines),buyerName,liveTitle,sellerName,confirmBy);
}

@override
String toString() {
    return 'OrderSummary(order: $order, lines: $lines, buyerName: $buyerName, liveTitle: $liveTitle, sellerName: $sellerName, confirmBy: $confirmBy)';
}


}

/// @nodoc
abstract mixin class _$OrderSummaryCopyWith<$Res> implements $OrderSummaryCopyWith<$Res> {
  factory _$OrderSummaryCopyWith(_OrderSummary value, $Res Function(_OrderSummary) _then) = __$OrderSummaryCopyWithImpl;
@override @useResult
$Res call({
 Order order, List<OrderLine> lines, String buyerName, String liveTitle, String sellerName, DateTime? confirmBy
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
@override @pragma('vm:prefer-inline') $Res call({Object? order = null,Object? lines = null,Object? buyerName = null,Object? liveTitle = null,Object? sellerName = null,Object? confirmBy = freezed,}) {
  return _then(_OrderSummary(
order: null == order ? _self.order : order // ignore: cast_nullable_to_non_nullable
as Order,lines: null == lines ? _self._lines : lines // ignore: cast_nullable_to_non_nullable
as List<OrderLine>,buyerName: null == buyerName ? _self.buyerName : buyerName // ignore: cast_nullable_to_non_nullable
as String,liveTitle: null == liveTitle ? _self.liveTitle : liveTitle // ignore: cast_nullable_to_non_nullable
as String,sellerName: null == sellerName ? _self.sellerName : sellerName // ignore: cast_nullable_to_non_nullable
as String,confirmBy: freezed == confirmBy ? _self.confirmBy : confirmBy // ignore: cast_nullable_to_non_nullable
as DateTime?,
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
