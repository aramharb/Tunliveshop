// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'market_view_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$MarketState {

 ProductFeedFilter get filter; List<FeedProduct> get products; ProductFeedCursor? get next; bool get loading; AppFailure? get failure;
/// Create a copy of MarketState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$MarketStateCopyWith<MarketState> get copyWith => _$MarketStateCopyWithImpl<MarketState>(this as MarketState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as MarketState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is MarketState&&(identical(other.filter, _this.filter) || other.filter == _this.filter)&&const DeepCollectionEquality().equals(other.products, _this.products)&&(identical(other.next, _this.next) || other.next == _this.next)&&(identical(other.loading, _this.loading) || other.loading == _this.loading)&&(identical(other.failure, _this.failure) || other.failure == _this.failure));
}


@override
int get hashCode {
  final _this = this as MarketState;
  return Object.hash(runtimeType,_this.filter,const DeepCollectionEquality().hash(_this.products),_this.next,_this.loading,_this.failure);
}

@override
String toString() {
  final _this = this as MarketState;
  return 'MarketState(filter: ${_this.filter}, products: ${_this.products}, next: ${_this.next}, loading: ${_this.loading}, failure: ${_this.failure})';
}


}

/// @nodoc
abstract mixin class $MarketStateCopyWith<$Res>  {
  factory $MarketStateCopyWith(MarketState value, $Res Function(MarketState) _then) = _$MarketStateCopyWithImpl;
@useResult
$Res call({
 ProductFeedFilter filter, List<FeedProduct> products, ProductFeedCursor? next, bool loading, AppFailure? failure
});


$ProductFeedFilterCopyWith<$Res> get filter;$ProductFeedCursorCopyWith<$Res>? get next;

}
/// @nodoc
class _$MarketStateCopyWithImpl<$Res>
    implements $MarketStateCopyWith<$Res> {
  _$MarketStateCopyWithImpl(this._self, this._then);

  final MarketState _self;
  final $Res Function(MarketState) _then;

/// Create a copy of MarketState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? filter = null,Object? products = null,Object? next = freezed,Object? loading = null,Object? failure = freezed,}) {
  return _then(MarketState(
filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as ProductFeedFilter,products: null == products ? _self.products : products // ignore: cast_nullable_to_non_nullable
as List<FeedProduct>,next: freezed == next ? _self.next : next // ignore: cast_nullable_to_non_nullable
as ProductFeedCursor?,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}
/// Create a copy of MarketState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProductFeedFilterCopyWith<$Res> get filter {
  
  return $ProductFeedFilterCopyWith<$Res>(_self.filter, (value) {
    return _then(_self.copyWith(filter: value));
  });
}/// Create a copy of MarketState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProductFeedCursorCopyWith<$Res>? get next {
    if (_self.next == null) {
    return null;
  }

  return $ProductFeedCursorCopyWith<$Res>(_self.next!, (value) {
    return _then(_self.copyWith(next: value));
  });
}
}


/// Adds pattern-matching-related methods to [MarketState].
extension MarketStatePatterns on MarketState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _MarketState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _MarketState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _MarketState value)  $default,){
final _that = this;
switch (_that) {
case _MarketState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _MarketState value)?  $default,){
final _that = this;
switch (_that) {
case _MarketState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ProductFeedFilter filter,  List<FeedProduct> products,  ProductFeedCursor? next,  bool loading,  AppFailure? failure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _MarketState() when $default != null:
return $default(_that.filter,_that.products,_that.next,_that.loading,_that.failure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ProductFeedFilter filter,  List<FeedProduct> products,  ProductFeedCursor? next,  bool loading,  AppFailure? failure)  $default,) {final _that = this;
switch (_that) {
case _MarketState():
return $default(_that.filter,_that.products,_that.next,_that.loading,_that.failure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ProductFeedFilter filter,  List<FeedProduct> products,  ProductFeedCursor? next,  bool loading,  AppFailure? failure)?  $default,) {final _that = this;
switch (_that) {
case _MarketState() when $default != null:
return $default(_that.filter,_that.products,_that.next,_that.loading,_that.failure);case _:
  return null;

}
}

}

/// @nodoc


class _MarketState implements MarketState {
  const _MarketState({this.filter = const ProductFeedFilter(),  List<FeedProduct> products = const <FeedProduct>[], this.next, this.loading = true, this.failure}): _products = products;
  

@override@JsonKey() final  ProductFeedFilter filter;
 final  List<FeedProduct> _products;
@override@JsonKey() List<FeedProduct> get products {
  if (_products is EqualUnmodifiableListView) return _products;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_products);
}

@override final  ProductFeedCursor? next;
@override@JsonKey() final  bool loading;
@override final  AppFailure? failure;

/// Create a copy of MarketState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$MarketStateCopyWith<_MarketState> get copyWith => __$MarketStateCopyWithImpl<_MarketState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _MarketState&&(identical(other.filter, filter) || other.filter == filter)&&const DeepCollectionEquality().equals(other.products, _products)&&(identical(other.next, next) || other.next == next)&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.failure, failure) || other.failure == failure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,filter,const DeepCollectionEquality().hash(_products),next,loading,failure);
}

@override
String toString() {
    return 'MarketState(filter: $filter, products: $products, next: $next, loading: $loading, failure: $failure)';
}


}

/// @nodoc
abstract mixin class _$MarketStateCopyWith<$Res> implements $MarketStateCopyWith<$Res> {
  factory _$MarketStateCopyWith(_MarketState value, $Res Function(_MarketState) _then) = __$MarketStateCopyWithImpl;
@override @useResult
$Res call({
 ProductFeedFilter filter, List<FeedProduct> products, ProductFeedCursor? next, bool loading, AppFailure? failure
});


@override $ProductFeedFilterCopyWith<$Res> get filter;@override $ProductFeedCursorCopyWith<$Res>? get next;

}
/// @nodoc
class __$MarketStateCopyWithImpl<$Res>
    implements _$MarketStateCopyWith<$Res> {
  __$MarketStateCopyWithImpl(this._self, this._then);

  final _MarketState _self;
  final $Res Function(_MarketState) _then;

/// Create a copy of MarketState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? filter = null,Object? products = null,Object? next = freezed,Object? loading = null,Object? failure = freezed,}) {
  return _then(_MarketState(
filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as ProductFeedFilter,products: null == products ? _self._products : products // ignore: cast_nullable_to_non_nullable
as List<FeedProduct>,next: freezed == next ? _self.next : next // ignore: cast_nullable_to_non_nullable
as ProductFeedCursor?,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}

/// Create a copy of MarketState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProductFeedFilterCopyWith<$Res> get filter {
  
  return $ProductFeedFilterCopyWith<$Res>(_self.filter, (value) {
    return _then(_self.copyWith(filter: value));
  });
}/// Create a copy of MarketState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$ProductFeedCursorCopyWith<$Res>? get next {
    if (_self.next == null) {
    return null;
  }

  return $ProductFeedCursorCopyWith<$Res>(_self.next!, (value) {
    return _then(_self.copyWith(next: value));
  });
}
}

// dart format on
