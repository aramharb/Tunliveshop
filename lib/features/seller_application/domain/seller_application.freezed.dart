// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'seller_application.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$SellerApplication {

 String get id; String get userId; String get shopName;/// `+216XXXXXXXX`.
 String get phone; Governorate get governorate; String get idFrontPath; String get idBackPath; DateTime get createdAt; BusinessKind get businessKind; String? get businessName; String? get registrationNumber; String? get selfiePath; ApplicationStatus get status;/// The owner's reason when refused.
 String? get ownerNote; DateTime? get reviewedAt;
/// Create a copy of SellerApplication
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SellerApplicationCopyWith<SellerApplication> get copyWith => _$SellerApplicationCopyWithImpl<SellerApplication>(this as SellerApplication, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SellerApplication;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SellerApplication&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.userId, _this.userId) || other.userId == _this.userId)&&(identical(other.shopName, _this.shopName) || other.shopName == _this.shopName)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.governorate, _this.governorate) || other.governorate == _this.governorate)&&(identical(other.idFrontPath, _this.idFrontPath) || other.idFrontPath == _this.idFrontPath)&&(identical(other.idBackPath, _this.idBackPath) || other.idBackPath == _this.idBackPath)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.businessKind, _this.businessKind) || other.businessKind == _this.businessKind)&&(identical(other.businessName, _this.businessName) || other.businessName == _this.businessName)&&(identical(other.registrationNumber, _this.registrationNumber) || other.registrationNumber == _this.registrationNumber)&&(identical(other.selfiePath, _this.selfiePath) || other.selfiePath == _this.selfiePath)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.ownerNote, _this.ownerNote) || other.ownerNote == _this.ownerNote)&&(identical(other.reviewedAt, _this.reviewedAt) || other.reviewedAt == _this.reviewedAt));
}


@override
int get hashCode {
  final _this = this as SellerApplication;
  return Object.hash(runtimeType,_this.id,_this.userId,_this.shopName,_this.phone,_this.governorate,_this.idFrontPath,_this.idBackPath,_this.createdAt,_this.businessKind,_this.businessName,_this.registrationNumber,_this.selfiePath,_this.status,_this.ownerNote,_this.reviewedAt);
}

@override
String toString() {
  final _this = this as SellerApplication;
  return 'SellerApplication(id: ${_this.id}, userId: ${_this.userId}, shopName: ${_this.shopName}, phone: ${_this.phone}, governorate: ${_this.governorate}, idFrontPath: ${_this.idFrontPath}, idBackPath: ${_this.idBackPath}, createdAt: ${_this.createdAt}, businessKind: ${_this.businessKind}, businessName: ${_this.businessName}, registrationNumber: ${_this.registrationNumber}, selfiePath: ${_this.selfiePath}, status: ${_this.status}, ownerNote: ${_this.ownerNote}, reviewedAt: ${_this.reviewedAt})';
}


}

/// @nodoc
abstract mixin class $SellerApplicationCopyWith<$Res>  {
  factory $SellerApplicationCopyWith(SellerApplication value, $Res Function(SellerApplication) _then) = _$SellerApplicationCopyWithImpl;
@useResult
$Res call({
 String id, String userId, String shopName, String phone, Governorate governorate, String idFrontPath, String idBackPath, DateTime createdAt, BusinessKind businessKind, String? businessName, String? registrationNumber, String? selfiePath, ApplicationStatus status, String? ownerNote, DateTime? reviewedAt
});




}
/// @nodoc
class _$SellerApplicationCopyWithImpl<$Res>
    implements $SellerApplicationCopyWith<$Res> {
  _$SellerApplicationCopyWithImpl(this._self, this._then);

  final SellerApplication _self;
  final $Res Function(SellerApplication) _then;

/// Create a copy of SellerApplication
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? userId = null,Object? shopName = null,Object? phone = null,Object? governorate = null,Object? idFrontPath = null,Object? idBackPath = null,Object? createdAt = null,Object? businessKind = null,Object? businessName = freezed,Object? registrationNumber = freezed,Object? selfiePath = freezed,Object? status = null,Object? ownerNote = freezed,Object? reviewedAt = freezed,}) {
  return _then(SellerApplication(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,shopName: null == shopName ? _self.shopName : shopName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,governorate: null == governorate ? _self.governorate : governorate // ignore: cast_nullable_to_non_nullable
as Governorate,idFrontPath: null == idFrontPath ? _self.idFrontPath : idFrontPath // ignore: cast_nullable_to_non_nullable
as String,idBackPath: null == idBackPath ? _self.idBackPath : idBackPath // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,businessKind: null == businessKind ? _self.businessKind : businessKind // ignore: cast_nullable_to_non_nullable
as BusinessKind,businessName: freezed == businessName ? _self.businessName : businessName // ignore: cast_nullable_to_non_nullable
as String?,registrationNumber: freezed == registrationNumber ? _self.registrationNumber : registrationNumber // ignore: cast_nullable_to_non_nullable
as String?,selfiePath: freezed == selfiePath ? _self.selfiePath : selfiePath // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ApplicationStatus,ownerNote: freezed == ownerNote ? _self.ownerNote : ownerNote // ignore: cast_nullable_to_non_nullable
as String?,reviewedAt: freezed == reviewedAt ? _self.reviewedAt : reviewedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [SellerApplication].
extension SellerApplicationPatterns on SellerApplication {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SellerApplication value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SellerApplication() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SellerApplication value)  $default,){
final _that = this;
switch (_that) {
case _SellerApplication():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SellerApplication value)?  $default,){
final _that = this;
switch (_that) {
case _SellerApplication() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String userId,  String shopName,  String phone,  Governorate governorate,  String idFrontPath,  String idBackPath,  DateTime createdAt,  BusinessKind businessKind,  String? businessName,  String? registrationNumber,  String? selfiePath,  ApplicationStatus status,  String? ownerNote,  DateTime? reviewedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SellerApplication() when $default != null:
return $default(_that.id,_that.userId,_that.shopName,_that.phone,_that.governorate,_that.idFrontPath,_that.idBackPath,_that.createdAt,_that.businessKind,_that.businessName,_that.registrationNumber,_that.selfiePath,_that.status,_that.ownerNote,_that.reviewedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String userId,  String shopName,  String phone,  Governorate governorate,  String idFrontPath,  String idBackPath,  DateTime createdAt,  BusinessKind businessKind,  String? businessName,  String? registrationNumber,  String? selfiePath,  ApplicationStatus status,  String? ownerNote,  DateTime? reviewedAt)  $default,) {final _that = this;
switch (_that) {
case _SellerApplication():
return $default(_that.id,_that.userId,_that.shopName,_that.phone,_that.governorate,_that.idFrontPath,_that.idBackPath,_that.createdAt,_that.businessKind,_that.businessName,_that.registrationNumber,_that.selfiePath,_that.status,_that.ownerNote,_that.reviewedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String userId,  String shopName,  String phone,  Governorate governorate,  String idFrontPath,  String idBackPath,  DateTime createdAt,  BusinessKind businessKind,  String? businessName,  String? registrationNumber,  String? selfiePath,  ApplicationStatus status,  String? ownerNote,  DateTime? reviewedAt)?  $default,) {final _that = this;
switch (_that) {
case _SellerApplication() when $default != null:
return $default(_that.id,_that.userId,_that.shopName,_that.phone,_that.governorate,_that.idFrontPath,_that.idBackPath,_that.createdAt,_that.businessKind,_that.businessName,_that.registrationNumber,_that.selfiePath,_that.status,_that.ownerNote,_that.reviewedAt);case _:
  return null;

}
}

}

/// @nodoc


class _SellerApplication implements SellerApplication {
  const _SellerApplication({required this.id, required this.userId, required this.shopName, required this.phone, required this.governorate, required this.idFrontPath, required this.idBackPath, required this.createdAt, this.businessKind = BusinessKind.individual, this.businessName, this.registrationNumber, this.selfiePath, this.status = ApplicationStatus.pending, this.ownerNote, this.reviewedAt});
  

@override final  String id;
@override final  String userId;
@override final  String shopName;
/// `+216XXXXXXXX`.
@override final  String phone;
@override final  Governorate governorate;
@override final  String idFrontPath;
@override final  String idBackPath;
@override final  DateTime createdAt;
@override@JsonKey() final  BusinessKind businessKind;
@override final  String? businessName;
@override final  String? registrationNumber;
@override final  String? selfiePath;
@override@JsonKey() final  ApplicationStatus status;
/// The owner's reason when refused.
@override final  String? ownerNote;
@override final  DateTime? reviewedAt;

/// Create a copy of SellerApplication
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SellerApplicationCopyWith<_SellerApplication> get copyWith => __$SellerApplicationCopyWithImpl<_SellerApplication>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SellerApplication&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.shopName, shopName) || other.shopName == shopName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.governorate, governorate) || other.governorate == governorate)&&(identical(other.idFrontPath, idFrontPath) || other.idFrontPath == idFrontPath)&&(identical(other.idBackPath, idBackPath) || other.idBackPath == idBackPath)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.businessKind, businessKind) || other.businessKind == businessKind)&&(identical(other.businessName, businessName) || other.businessName == businessName)&&(identical(other.registrationNumber, registrationNumber) || other.registrationNumber == registrationNumber)&&(identical(other.selfiePath, selfiePath) || other.selfiePath == selfiePath)&&(identical(other.status, status) || other.status == status)&&(identical(other.ownerNote, ownerNote) || other.ownerNote == ownerNote)&&(identical(other.reviewedAt, reviewedAt) || other.reviewedAt == reviewedAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,userId,shopName,phone,governorate,idFrontPath,idBackPath,createdAt,businessKind,businessName,registrationNumber,selfiePath,status,ownerNote,reviewedAt);
}

@override
String toString() {
    return 'SellerApplication(id: $id, userId: $userId, shopName: $shopName, phone: $phone, governorate: $governorate, idFrontPath: $idFrontPath, idBackPath: $idBackPath, createdAt: $createdAt, businessKind: $businessKind, businessName: $businessName, registrationNumber: $registrationNumber, selfiePath: $selfiePath, status: $status, ownerNote: $ownerNote, reviewedAt: $reviewedAt)';
}


}

/// @nodoc
abstract mixin class _$SellerApplicationCopyWith<$Res> implements $SellerApplicationCopyWith<$Res> {
  factory _$SellerApplicationCopyWith(_SellerApplication value, $Res Function(_SellerApplication) _then) = __$SellerApplicationCopyWithImpl;
@override @useResult
$Res call({
 String id, String userId, String shopName, String phone, Governorate governorate, String idFrontPath, String idBackPath, DateTime createdAt, BusinessKind businessKind, String? businessName, String? registrationNumber, String? selfiePath, ApplicationStatus status, String? ownerNote, DateTime? reviewedAt
});




}
/// @nodoc
class __$SellerApplicationCopyWithImpl<$Res>
    implements _$SellerApplicationCopyWith<$Res> {
  __$SellerApplicationCopyWithImpl(this._self, this._then);

  final _SellerApplication _self;
  final $Res Function(_SellerApplication) _then;

/// Create a copy of SellerApplication
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? userId = null,Object? shopName = null,Object? phone = null,Object? governorate = null,Object? idFrontPath = null,Object? idBackPath = null,Object? createdAt = null,Object? businessKind = null,Object? businessName = freezed,Object? registrationNumber = freezed,Object? selfiePath = freezed,Object? status = null,Object? ownerNote = freezed,Object? reviewedAt = freezed,}) {
  return _then(_SellerApplication(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,shopName: null == shopName ? _self.shopName : shopName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,governorate: null == governorate ? _self.governorate : governorate // ignore: cast_nullable_to_non_nullable
as Governorate,idFrontPath: null == idFrontPath ? _self.idFrontPath : idFrontPath // ignore: cast_nullable_to_non_nullable
as String,idBackPath: null == idBackPath ? _self.idBackPath : idBackPath // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,businessKind: null == businessKind ? _self.businessKind : businessKind // ignore: cast_nullable_to_non_nullable
as BusinessKind,businessName: freezed == businessName ? _self.businessName : businessName // ignore: cast_nullable_to_non_nullable
as String?,registrationNumber: freezed == registrationNumber ? _self.registrationNumber : registrationNumber // ignore: cast_nullable_to_non_nullable
as String?,selfiePath: freezed == selfiePath ? _self.selfiePath : selfiePath // ignore: cast_nullable_to_non_nullable
as String?,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ApplicationStatus,ownerNote: freezed == ownerNote ? _self.ownerNote : ownerNote // ignore: cast_nullable_to_non_nullable
as String?,reviewedAt: freezed == reviewedAt ? _self.reviewedAt : reviewedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

/// @nodoc
mixin _$ApplicationDraft {

 String get shopName; String get phone; Governorate get governorate; String get idFrontPath; String get idBackPath; BusinessKind get businessKind; String? get businessName; String? get registrationNumber; String? get selfiePath;
/// Create a copy of ApplicationDraft
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ApplicationDraftCopyWith<ApplicationDraft> get copyWith => _$ApplicationDraftCopyWithImpl<ApplicationDraft>(this as ApplicationDraft, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as ApplicationDraft;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ApplicationDraft&&(identical(other.shopName, _this.shopName) || other.shopName == _this.shopName)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.governorate, _this.governorate) || other.governorate == _this.governorate)&&(identical(other.idFrontPath, _this.idFrontPath) || other.idFrontPath == _this.idFrontPath)&&(identical(other.idBackPath, _this.idBackPath) || other.idBackPath == _this.idBackPath)&&(identical(other.businessKind, _this.businessKind) || other.businessKind == _this.businessKind)&&(identical(other.businessName, _this.businessName) || other.businessName == _this.businessName)&&(identical(other.registrationNumber, _this.registrationNumber) || other.registrationNumber == _this.registrationNumber)&&(identical(other.selfiePath, _this.selfiePath) || other.selfiePath == _this.selfiePath));
}


@override
int get hashCode {
  final _this = this as ApplicationDraft;
  return Object.hash(runtimeType,_this.shopName,_this.phone,_this.governorate,_this.idFrontPath,_this.idBackPath,_this.businessKind,_this.businessName,_this.registrationNumber,_this.selfiePath);
}

@override
String toString() {
  final _this = this as ApplicationDraft;
  return 'ApplicationDraft(shopName: ${_this.shopName}, phone: ${_this.phone}, governorate: ${_this.governorate}, idFrontPath: ${_this.idFrontPath}, idBackPath: ${_this.idBackPath}, businessKind: ${_this.businessKind}, businessName: ${_this.businessName}, registrationNumber: ${_this.registrationNumber}, selfiePath: ${_this.selfiePath})';
}


}

/// @nodoc
abstract mixin class $ApplicationDraftCopyWith<$Res>  {
  factory $ApplicationDraftCopyWith(ApplicationDraft value, $Res Function(ApplicationDraft) _then) = _$ApplicationDraftCopyWithImpl;
@useResult
$Res call({
 String shopName, String phone, Governorate governorate, String idFrontPath, String idBackPath, BusinessKind businessKind, String? businessName, String? registrationNumber, String? selfiePath
});




}
/// @nodoc
class _$ApplicationDraftCopyWithImpl<$Res>
    implements $ApplicationDraftCopyWith<$Res> {
  _$ApplicationDraftCopyWithImpl(this._self, this._then);

  final ApplicationDraft _self;
  final $Res Function(ApplicationDraft) _then;

/// Create a copy of ApplicationDraft
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? shopName = null,Object? phone = null,Object? governorate = null,Object? idFrontPath = null,Object? idBackPath = null,Object? businessKind = null,Object? businessName = freezed,Object? registrationNumber = freezed,Object? selfiePath = freezed,}) {
  return _then(ApplicationDraft(
shopName: null == shopName ? _self.shopName : shopName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,governorate: null == governorate ? _self.governorate : governorate // ignore: cast_nullable_to_non_nullable
as Governorate,idFrontPath: null == idFrontPath ? _self.idFrontPath : idFrontPath // ignore: cast_nullable_to_non_nullable
as String,idBackPath: null == idBackPath ? _self.idBackPath : idBackPath // ignore: cast_nullable_to_non_nullable
as String,businessKind: null == businessKind ? _self.businessKind : businessKind // ignore: cast_nullable_to_non_nullable
as BusinessKind,businessName: freezed == businessName ? _self.businessName : businessName // ignore: cast_nullable_to_non_nullable
as String?,registrationNumber: freezed == registrationNumber ? _self.registrationNumber : registrationNumber // ignore: cast_nullable_to_non_nullable
as String?,selfiePath: freezed == selfiePath ? _self.selfiePath : selfiePath // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [ApplicationDraft].
extension ApplicationDraftPatterns on ApplicationDraft {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ApplicationDraft value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ApplicationDraft() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ApplicationDraft value)  $default,){
final _that = this;
switch (_that) {
case _ApplicationDraft():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ApplicationDraft value)?  $default,){
final _that = this;
switch (_that) {
case _ApplicationDraft() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String shopName,  String phone,  Governorate governorate,  String idFrontPath,  String idBackPath,  BusinessKind businessKind,  String? businessName,  String? registrationNumber,  String? selfiePath)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ApplicationDraft() when $default != null:
return $default(_that.shopName,_that.phone,_that.governorate,_that.idFrontPath,_that.idBackPath,_that.businessKind,_that.businessName,_that.registrationNumber,_that.selfiePath);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String shopName,  String phone,  Governorate governorate,  String idFrontPath,  String idBackPath,  BusinessKind businessKind,  String? businessName,  String? registrationNumber,  String? selfiePath)  $default,) {final _that = this;
switch (_that) {
case _ApplicationDraft():
return $default(_that.shopName,_that.phone,_that.governorate,_that.idFrontPath,_that.idBackPath,_that.businessKind,_that.businessName,_that.registrationNumber,_that.selfiePath);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String shopName,  String phone,  Governorate governorate,  String idFrontPath,  String idBackPath,  BusinessKind businessKind,  String? businessName,  String? registrationNumber,  String? selfiePath)?  $default,) {final _that = this;
switch (_that) {
case _ApplicationDraft() when $default != null:
return $default(_that.shopName,_that.phone,_that.governorate,_that.idFrontPath,_that.idBackPath,_that.businessKind,_that.businessName,_that.registrationNumber,_that.selfiePath);case _:
  return null;

}
}

}

/// @nodoc


class _ApplicationDraft implements ApplicationDraft {
  const _ApplicationDraft({required this.shopName, required this.phone, required this.governorate, required this.idFrontPath, required this.idBackPath, this.businessKind = BusinessKind.individual, this.businessName, this.registrationNumber, this.selfiePath});
  

@override final  String shopName;
@override final  String phone;
@override final  Governorate governorate;
@override final  String idFrontPath;
@override final  String idBackPath;
@override@JsonKey() final  BusinessKind businessKind;
@override final  String? businessName;
@override final  String? registrationNumber;
@override final  String? selfiePath;

/// Create a copy of ApplicationDraft
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ApplicationDraftCopyWith<_ApplicationDraft> get copyWith => __$ApplicationDraftCopyWithImpl<_ApplicationDraft>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ApplicationDraft&&(identical(other.shopName, shopName) || other.shopName == shopName)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.governorate, governorate) || other.governorate == governorate)&&(identical(other.idFrontPath, idFrontPath) || other.idFrontPath == idFrontPath)&&(identical(other.idBackPath, idBackPath) || other.idBackPath == idBackPath)&&(identical(other.businessKind, businessKind) || other.businessKind == businessKind)&&(identical(other.businessName, businessName) || other.businessName == businessName)&&(identical(other.registrationNumber, registrationNumber) || other.registrationNumber == registrationNumber)&&(identical(other.selfiePath, selfiePath) || other.selfiePath == selfiePath));
}


@override
int get hashCode {
    return Object.hash(runtimeType,shopName,phone,governorate,idFrontPath,idBackPath,businessKind,businessName,registrationNumber,selfiePath);
}

@override
String toString() {
    return 'ApplicationDraft(shopName: $shopName, phone: $phone, governorate: $governorate, idFrontPath: $idFrontPath, idBackPath: $idBackPath, businessKind: $businessKind, businessName: $businessName, registrationNumber: $registrationNumber, selfiePath: $selfiePath)';
}


}

/// @nodoc
abstract mixin class _$ApplicationDraftCopyWith<$Res> implements $ApplicationDraftCopyWith<$Res> {
  factory _$ApplicationDraftCopyWith(_ApplicationDraft value, $Res Function(_ApplicationDraft) _then) = __$ApplicationDraftCopyWithImpl;
@override @useResult
$Res call({
 String shopName, String phone, Governorate governorate, String idFrontPath, String idBackPath, BusinessKind businessKind, String? businessName, String? registrationNumber, String? selfiePath
});




}
/// @nodoc
class __$ApplicationDraftCopyWithImpl<$Res>
    implements _$ApplicationDraftCopyWith<$Res> {
  __$ApplicationDraftCopyWithImpl(this._self, this._then);

  final _ApplicationDraft _self;
  final $Res Function(_ApplicationDraft) _then;

/// Create a copy of ApplicationDraft
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? shopName = null,Object? phone = null,Object? governorate = null,Object? idFrontPath = null,Object? idBackPath = null,Object? businessKind = null,Object? businessName = freezed,Object? registrationNumber = freezed,Object? selfiePath = freezed,}) {
  return _then(_ApplicationDraft(
shopName: null == shopName ? _self.shopName : shopName // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,governorate: null == governorate ? _self.governorate : governorate // ignore: cast_nullable_to_non_nullable
as Governorate,idFrontPath: null == idFrontPath ? _self.idFrontPath : idFrontPath // ignore: cast_nullable_to_non_nullable
as String,idBackPath: null == idBackPath ? _self.idBackPath : idBackPath // ignore: cast_nullable_to_non_nullable
as String,businessKind: null == businessKind ? _self.businessKind : businessKind // ignore: cast_nullable_to_non_nullable
as BusinessKind,businessName: freezed == businessName ? _self.businessName : businessName // ignore: cast_nullable_to_non_nullable
as String?,registrationNumber: freezed == registrationNumber ? _self.registrationNumber : registrationNumber // ignore: cast_nullable_to_non_nullable
as String?,selfiePath: freezed == selfiePath ? _self.selfiePath : selfiePath // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}

// dart format on
