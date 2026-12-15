// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'finance.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$Expense {

 String get id; String get sellerId; ExpenseCategory get category; int get amountMillimes;/// The day it was paid (no time of day).
 DateTime get spentOn; String? get note;
/// Create a copy of Expense
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExpenseCopyWith<Expense> get copyWith => _$ExpenseCopyWithImpl<Expense>(this as Expense, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as Expense;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Expense&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.sellerId, _this.sellerId) || other.sellerId == _this.sellerId)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.amountMillimes, _this.amountMillimes) || other.amountMillimes == _this.amountMillimes)&&(identical(other.spentOn, _this.spentOn) || other.spentOn == _this.spentOn)&&(identical(other.note, _this.note) || other.note == _this.note));
}


@override
int get hashCode {
  final _this = this as Expense;
  return Object.hash(runtimeType,_this.id,_this.sellerId,_this.category,_this.amountMillimes,_this.spentOn,_this.note);
}

@override
String toString() {
  final _this = this as Expense;
  return 'Expense(id: ${_this.id}, sellerId: ${_this.sellerId}, category: ${_this.category}, amountMillimes: ${_this.amountMillimes}, spentOn: ${_this.spentOn}, note: ${_this.note})';
}


}

/// @nodoc
abstract mixin class $ExpenseCopyWith<$Res>  {
  factory $ExpenseCopyWith(Expense value, $Res Function(Expense) _then) = _$ExpenseCopyWithImpl;
@useResult
$Res call({
 String id, String sellerId, ExpenseCategory category, int amountMillimes, DateTime spentOn, String? note
});




}
/// @nodoc
class _$ExpenseCopyWithImpl<$Res>
    implements $ExpenseCopyWith<$Res> {
  _$ExpenseCopyWithImpl(this._self, this._then);

  final Expense _self;
  final $Res Function(Expense) _then;

/// Create a copy of Expense
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? sellerId = null,Object? category = null,Object? amountMillimes = null,Object? spentOn = null,Object? note = freezed,}) {
  return _then(Expense(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sellerId: null == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as ExpenseCategory,amountMillimes: null == amountMillimes ? _self.amountMillimes : amountMillimes // ignore: cast_nullable_to_non_nullable
as int,spentOn: null == spentOn ? _self.spentOn : spentOn // ignore: cast_nullable_to_non_nullable
as DateTime,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [Expense].
extension ExpensePatterns on Expense {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Expense value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Expense() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Expense value)  $default,){
final _that = this;
switch (_that) {
case _Expense():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Expense value)?  $default,){
final _that = this;
switch (_that) {
case _Expense() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String sellerId,  ExpenseCategory category,  int amountMillimes,  DateTime spentOn,  String? note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Expense() when $default != null:
return $default(_that.id,_that.sellerId,_that.category,_that.amountMillimes,_that.spentOn,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String sellerId,  ExpenseCategory category,  int amountMillimes,  DateTime spentOn,  String? note)  $default,) {final _that = this;
switch (_that) {
case _Expense():
return $default(_that.id,_that.sellerId,_that.category,_that.amountMillimes,_that.spentOn,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String sellerId,  ExpenseCategory category,  int amountMillimes,  DateTime spentOn,  String? note)?  $default,) {final _that = this;
switch (_that) {
case _Expense() when $default != null:
return $default(_that.id,_that.sellerId,_that.category,_that.amountMillimes,_that.spentOn,_that.note);case _:
  return null;

}
}

}

/// @nodoc


class _Expense implements Expense {
  const _Expense({required this.id, required this.sellerId, required this.category, required this.amountMillimes, required this.spentOn, this.note});
  

@override final  String id;
@override final  String sellerId;
@override final  ExpenseCategory category;
@override final  int amountMillimes;
/// The day it was paid (no time of day).
@override final  DateTime spentOn;
@override final  String? note;

/// Create a copy of Expense
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExpenseCopyWith<_Expense> get copyWith => __$ExpenseCopyWithImpl<_Expense>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Expense&&(identical(other.id, id) || other.id == id)&&(identical(other.sellerId, sellerId) || other.sellerId == sellerId)&&(identical(other.category, category) || other.category == category)&&(identical(other.amountMillimes, amountMillimes) || other.amountMillimes == amountMillimes)&&(identical(other.spentOn, spentOn) || other.spentOn == spentOn)&&(identical(other.note, note) || other.note == note));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,sellerId,category,amountMillimes,spentOn,note);
}

@override
String toString() {
    return 'Expense(id: $id, sellerId: $sellerId, category: $category, amountMillimes: $amountMillimes, spentOn: $spentOn, note: $note)';
}


}

/// @nodoc
abstract mixin class _$ExpenseCopyWith<$Res> implements $ExpenseCopyWith<$Res> {
  factory _$ExpenseCopyWith(_Expense value, $Res Function(_Expense) _then) = __$ExpenseCopyWithImpl;
@override @useResult
$Res call({
 String id, String sellerId, ExpenseCategory category, int amountMillimes, DateTime spentOn, String? note
});




}
/// @nodoc
class __$ExpenseCopyWithImpl<$Res>
    implements _$ExpenseCopyWith<$Res> {
  __$ExpenseCopyWithImpl(this._self, this._then);

  final _Expense _self;
  final $Res Function(_Expense) _then;

/// Create a copy of Expense
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? sellerId = null,Object? category = null,Object? amountMillimes = null,Object? spentOn = null,Object? note = freezed,}) {
  return _then(_Expense(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,sellerId: null == sellerId ? _self.sellerId : sellerId // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as ExpenseCategory,amountMillimes: null == amountMillimes ? _self.amountMillimes : amountMillimes // ignore: cast_nullable_to_non_nullable
as int,spentOn: null == spentOn ? _self.spentOn : spentOn // ignore: cast_nullable_to_non_nullable
as DateTime,note: freezed == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

/// @nodoc
mixin _$FinanceReport {

 int get orderCount;/// Every order received, whatever became of it.
 int get totalOrderValue;/// Orders the seller confirmed.
 int get confirmedValue;/// Confirmed orders not delivered yet: revenue still to come.
 int get activeEstimate;/// Cash collected on delivery.
 int get deliveredRevenue;/// Of that, what the delivery companies collected.
 int get courierCollected;/// Collected by a delivery company, not handed over yet.
 int get awaitingSettlement;/// Handed over to the seller.
 int get settledCash; int get deliveryExpenses; int get otherExpenses; int get discounts;/// Refunds recorded on buyer requests (P2-06).
 int get refunds; int get cancelledValue; int get refusedValue; int get returnedValue;
/// Create a copy of FinanceReport
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FinanceReportCopyWith<FinanceReport> get copyWith => _$FinanceReportCopyWithImpl<FinanceReport>(this as FinanceReport, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FinanceReport;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FinanceReport&&(identical(other.orderCount, _this.orderCount) || other.orderCount == _this.orderCount)&&(identical(other.totalOrderValue, _this.totalOrderValue) || other.totalOrderValue == _this.totalOrderValue)&&(identical(other.confirmedValue, _this.confirmedValue) || other.confirmedValue == _this.confirmedValue)&&(identical(other.activeEstimate, _this.activeEstimate) || other.activeEstimate == _this.activeEstimate)&&(identical(other.deliveredRevenue, _this.deliveredRevenue) || other.deliveredRevenue == _this.deliveredRevenue)&&(identical(other.courierCollected, _this.courierCollected) || other.courierCollected == _this.courierCollected)&&(identical(other.awaitingSettlement, _this.awaitingSettlement) || other.awaitingSettlement == _this.awaitingSettlement)&&(identical(other.settledCash, _this.settledCash) || other.settledCash == _this.settledCash)&&(identical(other.deliveryExpenses, _this.deliveryExpenses) || other.deliveryExpenses == _this.deliveryExpenses)&&(identical(other.otherExpenses, _this.otherExpenses) || other.otherExpenses == _this.otherExpenses)&&(identical(other.discounts, _this.discounts) || other.discounts == _this.discounts)&&(identical(other.refunds, _this.refunds) || other.refunds == _this.refunds)&&(identical(other.cancelledValue, _this.cancelledValue) || other.cancelledValue == _this.cancelledValue)&&(identical(other.refusedValue, _this.refusedValue) || other.refusedValue == _this.refusedValue)&&(identical(other.returnedValue, _this.returnedValue) || other.returnedValue == _this.returnedValue));
}


@override
int get hashCode {
  final _this = this as FinanceReport;
  return Object.hash(runtimeType,_this.orderCount,_this.totalOrderValue,_this.confirmedValue,_this.activeEstimate,_this.deliveredRevenue,_this.courierCollected,_this.awaitingSettlement,_this.settledCash,_this.deliveryExpenses,_this.otherExpenses,_this.discounts,_this.refunds,_this.cancelledValue,_this.refusedValue,_this.returnedValue);
}

@override
String toString() {
  final _this = this as FinanceReport;
  return 'FinanceReport(orderCount: ${_this.orderCount}, totalOrderValue: ${_this.totalOrderValue}, confirmedValue: ${_this.confirmedValue}, activeEstimate: ${_this.activeEstimate}, deliveredRevenue: ${_this.deliveredRevenue}, courierCollected: ${_this.courierCollected}, awaitingSettlement: ${_this.awaitingSettlement}, settledCash: ${_this.settledCash}, deliveryExpenses: ${_this.deliveryExpenses}, otherExpenses: ${_this.otherExpenses}, discounts: ${_this.discounts}, refunds: ${_this.refunds}, cancelledValue: ${_this.cancelledValue}, refusedValue: ${_this.refusedValue}, returnedValue: ${_this.returnedValue})';
}


}

/// @nodoc
abstract mixin class $FinanceReportCopyWith<$Res>  {
  factory $FinanceReportCopyWith(FinanceReport value, $Res Function(FinanceReport) _then) = _$FinanceReportCopyWithImpl;
@useResult
$Res call({
 int orderCount, int totalOrderValue, int confirmedValue, int activeEstimate, int deliveredRevenue, int courierCollected, int awaitingSettlement, int settledCash, int deliveryExpenses, int otherExpenses, int discounts, int refunds, int cancelledValue, int refusedValue, int returnedValue
});




}
/// @nodoc
class _$FinanceReportCopyWithImpl<$Res>
    implements $FinanceReportCopyWith<$Res> {
  _$FinanceReportCopyWithImpl(this._self, this._then);

  final FinanceReport _self;
  final $Res Function(FinanceReport) _then;

/// Create a copy of FinanceReport
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? orderCount = null,Object? totalOrderValue = null,Object? confirmedValue = null,Object? activeEstimate = null,Object? deliveredRevenue = null,Object? courierCollected = null,Object? awaitingSettlement = null,Object? settledCash = null,Object? deliveryExpenses = null,Object? otherExpenses = null,Object? discounts = null,Object? refunds = null,Object? cancelledValue = null,Object? refusedValue = null,Object? returnedValue = null,}) {
  return _then(FinanceReport(
orderCount: null == orderCount ? _self.orderCount : orderCount // ignore: cast_nullable_to_non_nullable
as int,totalOrderValue: null == totalOrderValue ? _self.totalOrderValue : totalOrderValue // ignore: cast_nullable_to_non_nullable
as int,confirmedValue: null == confirmedValue ? _self.confirmedValue : confirmedValue // ignore: cast_nullable_to_non_nullable
as int,activeEstimate: null == activeEstimate ? _self.activeEstimate : activeEstimate // ignore: cast_nullable_to_non_nullable
as int,deliveredRevenue: null == deliveredRevenue ? _self.deliveredRevenue : deliveredRevenue // ignore: cast_nullable_to_non_nullable
as int,courierCollected: null == courierCollected ? _self.courierCollected : courierCollected // ignore: cast_nullable_to_non_nullable
as int,awaitingSettlement: null == awaitingSettlement ? _self.awaitingSettlement : awaitingSettlement // ignore: cast_nullable_to_non_nullable
as int,settledCash: null == settledCash ? _self.settledCash : settledCash // ignore: cast_nullable_to_non_nullable
as int,deliveryExpenses: null == deliveryExpenses ? _self.deliveryExpenses : deliveryExpenses // ignore: cast_nullable_to_non_nullable
as int,otherExpenses: null == otherExpenses ? _self.otherExpenses : otherExpenses // ignore: cast_nullable_to_non_nullable
as int,discounts: null == discounts ? _self.discounts : discounts // ignore: cast_nullable_to_non_nullable
as int,refunds: null == refunds ? _self.refunds : refunds // ignore: cast_nullable_to_non_nullable
as int,cancelledValue: null == cancelledValue ? _self.cancelledValue : cancelledValue // ignore: cast_nullable_to_non_nullable
as int,refusedValue: null == refusedValue ? _self.refusedValue : refusedValue // ignore: cast_nullable_to_non_nullable
as int,returnedValue: null == returnedValue ? _self.returnedValue : returnedValue // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [FinanceReport].
extension FinanceReportPatterns on FinanceReport {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FinanceReport value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FinanceReport() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FinanceReport value)  $default,){
final _that = this;
switch (_that) {
case _FinanceReport():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FinanceReport value)?  $default,){
final _that = this;
switch (_that) {
case _FinanceReport() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int orderCount,  int totalOrderValue,  int confirmedValue,  int activeEstimate,  int deliveredRevenue,  int courierCollected,  int awaitingSettlement,  int settledCash,  int deliveryExpenses,  int otherExpenses,  int discounts,  int refunds,  int cancelledValue,  int refusedValue,  int returnedValue)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FinanceReport() when $default != null:
return $default(_that.orderCount,_that.totalOrderValue,_that.confirmedValue,_that.activeEstimate,_that.deliveredRevenue,_that.courierCollected,_that.awaitingSettlement,_that.settledCash,_that.deliveryExpenses,_that.otherExpenses,_that.discounts,_that.refunds,_that.cancelledValue,_that.refusedValue,_that.returnedValue);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int orderCount,  int totalOrderValue,  int confirmedValue,  int activeEstimate,  int deliveredRevenue,  int courierCollected,  int awaitingSettlement,  int settledCash,  int deliveryExpenses,  int otherExpenses,  int discounts,  int refunds,  int cancelledValue,  int refusedValue,  int returnedValue)  $default,) {final _that = this;
switch (_that) {
case _FinanceReport():
return $default(_that.orderCount,_that.totalOrderValue,_that.confirmedValue,_that.activeEstimate,_that.deliveredRevenue,_that.courierCollected,_that.awaitingSettlement,_that.settledCash,_that.deliveryExpenses,_that.otherExpenses,_that.discounts,_that.refunds,_that.cancelledValue,_that.refusedValue,_that.returnedValue);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int orderCount,  int totalOrderValue,  int confirmedValue,  int activeEstimate,  int deliveredRevenue,  int courierCollected,  int awaitingSettlement,  int settledCash,  int deliveryExpenses,  int otherExpenses,  int discounts,  int refunds,  int cancelledValue,  int refusedValue,  int returnedValue)?  $default,) {final _that = this;
switch (_that) {
case _FinanceReport() when $default != null:
return $default(_that.orderCount,_that.totalOrderValue,_that.confirmedValue,_that.activeEstimate,_that.deliveredRevenue,_that.courierCollected,_that.awaitingSettlement,_that.settledCash,_that.deliveryExpenses,_that.otherExpenses,_that.discounts,_that.refunds,_that.cancelledValue,_that.refusedValue,_that.returnedValue);case _:
  return null;

}
}

}

/// @nodoc


class _FinanceReport extends FinanceReport {
  const _FinanceReport({required this.orderCount, required this.totalOrderValue, required this.confirmedValue, required this.activeEstimate, required this.deliveredRevenue, required this.courierCollected, required this.awaitingSettlement, required this.settledCash, required this.deliveryExpenses, required this.otherExpenses, required this.discounts, required this.refunds, required this.cancelledValue, required this.refusedValue, required this.returnedValue}): super._();
  

@override final  int orderCount;
/// Every order received, whatever became of it.
@override final  int totalOrderValue;
/// Orders the seller confirmed.
@override final  int confirmedValue;
/// Confirmed orders not delivered yet: revenue still to come.
@override final  int activeEstimate;
/// Cash collected on delivery.
@override final  int deliveredRevenue;
/// Of that, what the delivery companies collected.
@override final  int courierCollected;
/// Collected by a delivery company, not handed over yet.
@override final  int awaitingSettlement;
/// Handed over to the seller.
@override final  int settledCash;
@override final  int deliveryExpenses;
@override final  int otherExpenses;
@override final  int discounts;
/// Refunds recorded on buyer requests (P2-06).
@override final  int refunds;
@override final  int cancelledValue;
@override final  int refusedValue;
@override final  int returnedValue;

/// Create a copy of FinanceReport
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FinanceReportCopyWith<_FinanceReport> get copyWith => __$FinanceReportCopyWithImpl<_FinanceReport>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FinanceReport&&(identical(other.orderCount, orderCount) || other.orderCount == orderCount)&&(identical(other.totalOrderValue, totalOrderValue) || other.totalOrderValue == totalOrderValue)&&(identical(other.confirmedValue, confirmedValue) || other.confirmedValue == confirmedValue)&&(identical(other.activeEstimate, activeEstimate) || other.activeEstimate == activeEstimate)&&(identical(other.deliveredRevenue, deliveredRevenue) || other.deliveredRevenue == deliveredRevenue)&&(identical(other.courierCollected, courierCollected) || other.courierCollected == courierCollected)&&(identical(other.awaitingSettlement, awaitingSettlement) || other.awaitingSettlement == awaitingSettlement)&&(identical(other.settledCash, settledCash) || other.settledCash == settledCash)&&(identical(other.deliveryExpenses, deliveryExpenses) || other.deliveryExpenses == deliveryExpenses)&&(identical(other.otherExpenses, otherExpenses) || other.otherExpenses == otherExpenses)&&(identical(other.discounts, discounts) || other.discounts == discounts)&&(identical(other.refunds, refunds) || other.refunds == refunds)&&(identical(other.cancelledValue, cancelledValue) || other.cancelledValue == cancelledValue)&&(identical(other.refusedValue, refusedValue) || other.refusedValue == refusedValue)&&(identical(other.returnedValue, returnedValue) || other.returnedValue == returnedValue));
}


@override
int get hashCode {
    return Object.hash(runtimeType,orderCount,totalOrderValue,confirmedValue,activeEstimate,deliveredRevenue,courierCollected,awaitingSettlement,settledCash,deliveryExpenses,otherExpenses,discounts,refunds,cancelledValue,refusedValue,returnedValue);
}

@override
String toString() {
    return 'FinanceReport(orderCount: $orderCount, totalOrderValue: $totalOrderValue, confirmedValue: $confirmedValue, activeEstimate: $activeEstimate, deliveredRevenue: $deliveredRevenue, courierCollected: $courierCollected, awaitingSettlement: $awaitingSettlement, settledCash: $settledCash, deliveryExpenses: $deliveryExpenses, otherExpenses: $otherExpenses, discounts: $discounts, refunds: $refunds, cancelledValue: $cancelledValue, refusedValue: $refusedValue, returnedValue: $returnedValue)';
}


}

/// @nodoc
abstract mixin class _$FinanceReportCopyWith<$Res> implements $FinanceReportCopyWith<$Res> {
  factory _$FinanceReportCopyWith(_FinanceReport value, $Res Function(_FinanceReport) _then) = __$FinanceReportCopyWithImpl;
@override @useResult
$Res call({
 int orderCount, int totalOrderValue, int confirmedValue, int activeEstimate, int deliveredRevenue, int courierCollected, int awaitingSettlement, int settledCash, int deliveryExpenses, int otherExpenses, int discounts, int refunds, int cancelledValue, int refusedValue, int returnedValue
});




}
/// @nodoc
class __$FinanceReportCopyWithImpl<$Res>
    implements _$FinanceReportCopyWith<$Res> {
  __$FinanceReportCopyWithImpl(this._self, this._then);

  final _FinanceReport _self;
  final $Res Function(_FinanceReport) _then;

/// Create a copy of FinanceReport
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? orderCount = null,Object? totalOrderValue = null,Object? confirmedValue = null,Object? activeEstimate = null,Object? deliveredRevenue = null,Object? courierCollected = null,Object? awaitingSettlement = null,Object? settledCash = null,Object? deliveryExpenses = null,Object? otherExpenses = null,Object? discounts = null,Object? refunds = null,Object? cancelledValue = null,Object? refusedValue = null,Object? returnedValue = null,}) {
  return _then(_FinanceReport(
orderCount: null == orderCount ? _self.orderCount : orderCount // ignore: cast_nullable_to_non_nullable
as int,totalOrderValue: null == totalOrderValue ? _self.totalOrderValue : totalOrderValue // ignore: cast_nullable_to_non_nullable
as int,confirmedValue: null == confirmedValue ? _self.confirmedValue : confirmedValue // ignore: cast_nullable_to_non_nullable
as int,activeEstimate: null == activeEstimate ? _self.activeEstimate : activeEstimate // ignore: cast_nullable_to_non_nullable
as int,deliveredRevenue: null == deliveredRevenue ? _self.deliveredRevenue : deliveredRevenue // ignore: cast_nullable_to_non_nullable
as int,courierCollected: null == courierCollected ? _self.courierCollected : courierCollected // ignore: cast_nullable_to_non_nullable
as int,awaitingSettlement: null == awaitingSettlement ? _self.awaitingSettlement : awaitingSettlement // ignore: cast_nullable_to_non_nullable
as int,settledCash: null == settledCash ? _self.settledCash : settledCash // ignore: cast_nullable_to_non_nullable
as int,deliveryExpenses: null == deliveryExpenses ? _self.deliveryExpenses : deliveryExpenses // ignore: cast_nullable_to_non_nullable
as int,otherExpenses: null == otherExpenses ? _self.otherExpenses : otherExpenses // ignore: cast_nullable_to_non_nullable
as int,discounts: null == discounts ? _self.discounts : discounts // ignore: cast_nullable_to_non_nullable
as int,refunds: null == refunds ? _self.refunds : refunds // ignore: cast_nullable_to_non_nullable
as int,cancelledValue: null == cancelledValue ? _self.cancelledValue : cancelledValue // ignore: cast_nullable_to_non_nullable
as int,refusedValue: null == refusedValue ? _self.refusedValue : refusedValue // ignore: cast_nullable_to_non_nullable
as int,returnedValue: null == returnedValue ? _self.returnedValue : returnedValue // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$FinanceBucket {

 DateTime get start; int get orderCount; int get orderValue; int get deliveredRevenue;
/// Create a copy of FinanceBucket
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$FinanceBucketCopyWith<FinanceBucket> get copyWith => _$FinanceBucketCopyWithImpl<FinanceBucket>(this as FinanceBucket, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as FinanceBucket;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is FinanceBucket&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.orderCount, _this.orderCount) || other.orderCount == _this.orderCount)&&(identical(other.orderValue, _this.orderValue) || other.orderValue == _this.orderValue)&&(identical(other.deliveredRevenue, _this.deliveredRevenue) || other.deliveredRevenue == _this.deliveredRevenue));
}


@override
int get hashCode {
  final _this = this as FinanceBucket;
  return Object.hash(runtimeType,_this.start,_this.orderCount,_this.orderValue,_this.deliveredRevenue);
}

@override
String toString() {
  final _this = this as FinanceBucket;
  return 'FinanceBucket(start: ${_this.start}, orderCount: ${_this.orderCount}, orderValue: ${_this.orderValue}, deliveredRevenue: ${_this.deliveredRevenue})';
}


}

/// @nodoc
abstract mixin class $FinanceBucketCopyWith<$Res>  {
  factory $FinanceBucketCopyWith(FinanceBucket value, $Res Function(FinanceBucket) _then) = _$FinanceBucketCopyWithImpl;
@useResult
$Res call({
 DateTime start, int orderCount, int orderValue, int deliveredRevenue
});




}
/// @nodoc
class _$FinanceBucketCopyWithImpl<$Res>
    implements $FinanceBucketCopyWith<$Res> {
  _$FinanceBucketCopyWithImpl(this._self, this._then);

  final FinanceBucket _self;
  final $Res Function(FinanceBucket) _then;

/// Create a copy of FinanceBucket
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? start = null,Object? orderCount = null,Object? orderValue = null,Object? deliveredRevenue = null,}) {
  return _then(FinanceBucket(
start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime,orderCount: null == orderCount ? _self.orderCount : orderCount // ignore: cast_nullable_to_non_nullable
as int,orderValue: null == orderValue ? _self.orderValue : orderValue // ignore: cast_nullable_to_non_nullable
as int,deliveredRevenue: null == deliveredRevenue ? _self.deliveredRevenue : deliveredRevenue // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [FinanceBucket].
extension FinanceBucketPatterns on FinanceBucket {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _FinanceBucket value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _FinanceBucket() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _FinanceBucket value)  $default,){
final _that = this;
switch (_that) {
case _FinanceBucket():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _FinanceBucket value)?  $default,){
final _that = this;
switch (_that) {
case _FinanceBucket() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DateTime start,  int orderCount,  int orderValue,  int deliveredRevenue)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _FinanceBucket() when $default != null:
return $default(_that.start,_that.orderCount,_that.orderValue,_that.deliveredRevenue);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DateTime start,  int orderCount,  int orderValue,  int deliveredRevenue)  $default,) {final _that = this;
switch (_that) {
case _FinanceBucket():
return $default(_that.start,_that.orderCount,_that.orderValue,_that.deliveredRevenue);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DateTime start,  int orderCount,  int orderValue,  int deliveredRevenue)?  $default,) {final _that = this;
switch (_that) {
case _FinanceBucket() when $default != null:
return $default(_that.start,_that.orderCount,_that.orderValue,_that.deliveredRevenue);case _:
  return null;

}
}

}

/// @nodoc


class _FinanceBucket implements FinanceBucket {
  const _FinanceBucket({required this.start, required this.orderCount, required this.orderValue, required this.deliveredRevenue});
  

@override final  DateTime start;
@override final  int orderCount;
@override final  int orderValue;
@override final  int deliveredRevenue;

/// Create a copy of FinanceBucket
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$FinanceBucketCopyWith<_FinanceBucket> get copyWith => __$FinanceBucketCopyWithImpl<_FinanceBucket>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _FinanceBucket&&(identical(other.start, start) || other.start == start)&&(identical(other.orderCount, orderCount) || other.orderCount == orderCount)&&(identical(other.orderValue, orderValue) || other.orderValue == orderValue)&&(identical(other.deliveredRevenue, deliveredRevenue) || other.deliveredRevenue == deliveredRevenue));
}


@override
int get hashCode {
    return Object.hash(runtimeType,start,orderCount,orderValue,deliveredRevenue);
}

@override
String toString() {
    return 'FinanceBucket(start: $start, orderCount: $orderCount, orderValue: $orderValue, deliveredRevenue: $deliveredRevenue)';
}


}

/// @nodoc
abstract mixin class _$FinanceBucketCopyWith<$Res> implements $FinanceBucketCopyWith<$Res> {
  factory _$FinanceBucketCopyWith(_FinanceBucket value, $Res Function(_FinanceBucket) _then) = __$FinanceBucketCopyWithImpl;
@override @useResult
$Res call({
 DateTime start, int orderCount, int orderValue, int deliveredRevenue
});




}
/// @nodoc
class __$FinanceBucketCopyWithImpl<$Res>
    implements _$FinanceBucketCopyWith<$Res> {
  __$FinanceBucketCopyWithImpl(this._self, this._then);

  final _FinanceBucket _self;
  final $Res Function(_FinanceBucket) _then;

/// Create a copy of FinanceBucket
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? start = null,Object? orderCount = null,Object? orderValue = null,Object? deliveredRevenue = null,}) {
  return _then(_FinanceBucket(
start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as DateTime,orderCount: null == orderCount ? _self.orderCount : orderCount // ignore: cast_nullable_to_non_nullable
as int,orderValue: null == orderValue ? _self.orderValue : orderValue // ignore: cast_nullable_to_non_nullable
as int,deliveredRevenue: null == deliveredRevenue ? _self.deliveredRevenue : deliveredRevenue // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
