// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'voice_command.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
VoiceCommand _$VoiceCommandFromJson(
  Map<String, dynamic> json
) {
        switch (json['type']) {
                  case 'product':
          return ProductVoiceCommand.fromJson(
            json
          );
                case 'next':
          return NextVoiceCommand.fromJson(
            json
          );
                case 'cancel':
          return CancelVoiceCommand.fromJson(
            json
          );
        
          default:
            throw CheckedFromJsonException(
  json,
  'type',
  'VoiceCommand',
  'Invalid union type "${json['type']}"!'
);
        }
      
}

/// @nodoc
mixin _$VoiceCommand {



  /// Serializes this VoiceCommand to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is VoiceCommand);
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'VoiceCommand()';
}


}

/// @nodoc
class $VoiceCommandCopyWith<$Res>  {
$VoiceCommandCopyWith(VoiceCommand _, $Res Function(VoiceCommand) __);
}


/// Adds pattern-matching-related methods to [VoiceCommand].
extension VoiceCommandPatterns on VoiceCommand {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>({TResult Function( ProductVoiceCommand value)?  product,TResult Function( NextVoiceCommand value)?  next,TResult Function( CancelVoiceCommand value)?  cancel,required TResult orElse(),}){
final _that = this;
switch (_that) {
case ProductVoiceCommand() when product != null:
return product(_that);case NextVoiceCommand() when next != null:
return next(_that);case CancelVoiceCommand() when cancel != null:
return cancel(_that);case _:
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

@optionalTypeArgs TResult map<TResult extends Object?>({required TResult Function( ProductVoiceCommand value)  product,required TResult Function( NextVoiceCommand value)  next,required TResult Function( CancelVoiceCommand value)  cancel,}){
final _that = this;
switch (_that) {
case ProductVoiceCommand():
return product(_that);case NextVoiceCommand():
return next(_that);case CancelVoiceCommand():
return cancel(_that);}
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>({TResult? Function( ProductVoiceCommand value)?  product,TResult? Function( NextVoiceCommand value)?  next,TResult? Function( CancelVoiceCommand value)?  cancel,}){
final _that = this;
switch (_that) {
case ProductVoiceCommand() when product != null:
return product(_that);case NextVoiceCommand() when next != null:
return next(_that);case CancelVoiceCommand() when cancel != null:
return cancel(_that);case _:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>({TResult Function( int code,  int? priceMillimes,  int? quantity)?  product,TResult Function()?  next,TResult Function()?  cancel,required TResult orElse(),}) {final _that = this;
switch (_that) {
case ProductVoiceCommand() when product != null:
return product(_that.code,_that.priceMillimes,_that.quantity);case NextVoiceCommand() when next != null:
return next();case CancelVoiceCommand() when cancel != null:
return cancel();case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>({required TResult Function( int code,  int? priceMillimes,  int? quantity)  product,required TResult Function()  next,required TResult Function()  cancel,}) {final _that = this;
switch (_that) {
case ProductVoiceCommand():
return product(_that.code,_that.priceMillimes,_that.quantity);case NextVoiceCommand():
return next();case CancelVoiceCommand():
return cancel();}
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>({TResult? Function( int code,  int? priceMillimes,  int? quantity)?  product,TResult? Function()?  next,TResult? Function()?  cancel,}) {final _that = this;
switch (_that) {
case ProductVoiceCommand() when product != null:
return product(_that.code,_that.priceMillimes,_that.quantity);case NextVoiceCommand() when next != null:
return next();case CancelVoiceCommand() when cancel != null:
return cancel();case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class ProductVoiceCommand implements VoiceCommand {
  const ProductVoiceCommand({required this.code, this.priceMillimes, this.quantity,  String? $type}): $type = $type ?? 'product';
  factory ProductVoiceCommand.fromJson(Map<String, dynamic> json) => _$ProductVoiceCommandFromJson(json);

 final  int code;
 final  int? priceMillimes;
 final  int? quantity;

@JsonKey(name: 'type')
final String $type;


/// Create a copy of VoiceCommand
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ProductVoiceCommandCopyWith<ProductVoiceCommand> get copyWith => _$ProductVoiceCommandCopyWithImpl<ProductVoiceCommand>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ProductVoiceCommandToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is ProductVoiceCommand&&(identical(other.code, code) || other.code == code)&&(identical(other.priceMillimes, priceMillimes) || other.priceMillimes == priceMillimes)&&(identical(other.quantity, quantity) || other.quantity == quantity));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,code,priceMillimes,quantity);
}

@override
String toString() {
    return 'VoiceCommand.product(code: $code, priceMillimes: $priceMillimes, quantity: $quantity)';
}


}

/// @nodoc
abstract mixin class $ProductVoiceCommandCopyWith<$Res> implements $VoiceCommandCopyWith<$Res> {
  factory $ProductVoiceCommandCopyWith(ProductVoiceCommand value, $Res Function(ProductVoiceCommand) _then) = _$ProductVoiceCommandCopyWithImpl;
@useResult
$Res call({
 int code, int? priceMillimes, int? quantity
});




}
/// @nodoc
class _$ProductVoiceCommandCopyWithImpl<$Res>
    implements $ProductVoiceCommandCopyWith<$Res> {
  _$ProductVoiceCommandCopyWithImpl(this._self, this._then);

  final ProductVoiceCommand _self;
  final $Res Function(ProductVoiceCommand) _then;

/// Create a copy of VoiceCommand
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') $Res call({Object? code = null,Object? priceMillimes = freezed,Object? quantity = freezed,}) {
  return _then(ProductVoiceCommand(
code: null == code ? _self.code : code // ignore: cast_nullable_to_non_nullable
as int,priceMillimes: freezed == priceMillimes ? _self.priceMillimes : priceMillimes // ignore: cast_nullable_to_non_nullable
as int?,quantity: freezed == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}


}

/// @nodoc
@JsonSerializable()

class NextVoiceCommand implements VoiceCommand {
  const NextVoiceCommand({ String? $type}): $type = $type ?? 'next';
  factory NextVoiceCommand.fromJson(Map<String, dynamic> json) => _$NextVoiceCommandFromJson(json);



@JsonKey(name: 'type')
final String $type;



@override
Map<String, dynamic> toJson() {
  return _$NextVoiceCommandToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is NextVoiceCommand);
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'VoiceCommand.next()';
}


}




/// @nodoc
@JsonSerializable()

class CancelVoiceCommand implements VoiceCommand {
  const CancelVoiceCommand({ String? $type}): $type = $type ?? 'cancel';
  factory CancelVoiceCommand.fromJson(Map<String, dynamic> json) => _$CancelVoiceCommandFromJson(json);



@JsonKey(name: 'type')
final String $type;



@override
Map<String, dynamic> toJson() {
  return _$CancelVoiceCommandToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is CancelVoiceCommand);
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => runtimeType.hashCode;

@override
String toString() {
    return 'VoiceCommand.cancel()';
}


}




// dart format on
