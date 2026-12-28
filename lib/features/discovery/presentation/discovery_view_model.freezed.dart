// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'discovery_view_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$DiscoveryState {

 LiveFilter get filter; List<LiveSession> get lives; int? get nextPage; bool get loading; AppFailure? get failure;/// Products matching the search or filter; empty without one.
 List<SellerItem> get products; int? get productsNextPage; bool get productsLoading; AppFailure? get productsFailure;
/// Create a copy of DiscoveryState
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DiscoveryStateCopyWith<DiscoveryState> get copyWith => _$DiscoveryStateCopyWithImpl<DiscoveryState>(this as DiscoveryState, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DiscoveryState;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DiscoveryState&&(identical(other.filter, _this.filter) || other.filter == _this.filter)&&const DeepCollectionEquality().equals(other.lives, _this.lives)&&(identical(other.nextPage, _this.nextPage) || other.nextPage == _this.nextPage)&&(identical(other.loading, _this.loading) || other.loading == _this.loading)&&(identical(other.failure, _this.failure) || other.failure == _this.failure)&&const DeepCollectionEquality().equals(other.products, _this.products)&&(identical(other.productsNextPage, _this.productsNextPage) || other.productsNextPage == _this.productsNextPage)&&(identical(other.productsLoading, _this.productsLoading) || other.productsLoading == _this.productsLoading)&&(identical(other.productsFailure, _this.productsFailure) || other.productsFailure == _this.productsFailure));
}


@override
int get hashCode {
  final _this = this as DiscoveryState;
  return Object.hash(runtimeType,_this.filter,const DeepCollectionEquality().hash(_this.lives),_this.nextPage,_this.loading,_this.failure,const DeepCollectionEquality().hash(_this.products),_this.productsNextPage,_this.productsLoading,_this.productsFailure);
}

@override
String toString() {
  final _this = this as DiscoveryState;
  return 'DiscoveryState(filter: ${_this.filter}, lives: ${_this.lives}, nextPage: ${_this.nextPage}, loading: ${_this.loading}, failure: ${_this.failure}, products: ${_this.products}, productsNextPage: ${_this.productsNextPage}, productsLoading: ${_this.productsLoading}, productsFailure: ${_this.productsFailure})';
}


}

/// @nodoc
abstract mixin class $DiscoveryStateCopyWith<$Res>  {
  factory $DiscoveryStateCopyWith(DiscoveryState value, $Res Function(DiscoveryState) _then) = _$DiscoveryStateCopyWithImpl;
@useResult
$Res call({
 LiveFilter filter, List<LiveSession> lives, int? nextPage, bool loading, AppFailure? failure, List<SellerItem> products, int? productsNextPage, bool productsLoading, AppFailure? productsFailure
});


$LiveFilterCopyWith<$Res> get filter;

}
/// @nodoc
class _$DiscoveryStateCopyWithImpl<$Res>
    implements $DiscoveryStateCopyWith<$Res> {
  _$DiscoveryStateCopyWithImpl(this._self, this._then);

  final DiscoveryState _self;
  final $Res Function(DiscoveryState) _then;

/// Create a copy of DiscoveryState
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? filter = null,Object? lives = null,Object? nextPage = freezed,Object? loading = null,Object? failure = freezed,Object? products = null,Object? productsNextPage = freezed,Object? productsLoading = null,Object? productsFailure = freezed,}) {
  return _then(DiscoveryState(
filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as LiveFilter,lives: null == lives ? _self.lives : lives // ignore: cast_nullable_to_non_nullable
as List<LiveSession>,nextPage: freezed == nextPage ? _self.nextPage : nextPage // ignore: cast_nullable_to_non_nullable
as int?,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,products: null == products ? _self.products : products // ignore: cast_nullable_to_non_nullable
as List<SellerItem>,productsNextPage: freezed == productsNextPage ? _self.productsNextPage : productsNextPage // ignore: cast_nullable_to_non_nullable
as int?,productsLoading: null == productsLoading ? _self.productsLoading : productsLoading // ignore: cast_nullable_to_non_nullable
as bool,productsFailure: freezed == productsFailure ? _self.productsFailure : productsFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}
/// Create a copy of DiscoveryState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LiveFilterCopyWith<$Res> get filter {
  
  return $LiveFilterCopyWith<$Res>(_self.filter, (value) {
    return _then(_self.copyWith(filter: value));
  });
}
}


/// Adds pattern-matching-related methods to [DiscoveryState].
extension DiscoveryStatePatterns on DiscoveryState {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DiscoveryState value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DiscoveryState() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DiscoveryState value)  $default,){
final _that = this;
switch (_that) {
case _DiscoveryState():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DiscoveryState value)?  $default,){
final _that = this;
switch (_that) {
case _DiscoveryState() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( LiveFilter filter,  List<LiveSession> lives,  int? nextPage,  bool loading,  AppFailure? failure,  List<SellerItem> products,  int? productsNextPage,  bool productsLoading,  AppFailure? productsFailure)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DiscoveryState() when $default != null:
return $default(_that.filter,_that.lives,_that.nextPage,_that.loading,_that.failure,_that.products,_that.productsNextPage,_that.productsLoading,_that.productsFailure);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( LiveFilter filter,  List<LiveSession> lives,  int? nextPage,  bool loading,  AppFailure? failure,  List<SellerItem> products,  int? productsNextPage,  bool productsLoading,  AppFailure? productsFailure)  $default,) {final _that = this;
switch (_that) {
case _DiscoveryState():
return $default(_that.filter,_that.lives,_that.nextPage,_that.loading,_that.failure,_that.products,_that.productsNextPage,_that.productsLoading,_that.productsFailure);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( LiveFilter filter,  List<LiveSession> lives,  int? nextPage,  bool loading,  AppFailure? failure,  List<SellerItem> products,  int? productsNextPage,  bool productsLoading,  AppFailure? productsFailure)?  $default,) {final _that = this;
switch (_that) {
case _DiscoveryState() when $default != null:
return $default(_that.filter,_that.lives,_that.nextPage,_that.loading,_that.failure,_that.products,_that.productsNextPage,_that.productsLoading,_that.productsFailure);case _:
  return null;

}
}

}

/// @nodoc


class _DiscoveryState implements DiscoveryState {
  const _DiscoveryState({this.filter = const LiveFilter(),  List<LiveSession> lives = const <LiveSession>[], this.nextPage, this.loading = true, this.failure,  List<SellerItem> products = const <SellerItem>[], this.productsNextPage, this.productsLoading = false, this.productsFailure}): _lives = lives,_products = products;
  

@override@JsonKey() final  LiveFilter filter;
 final  List<LiveSession> _lives;
@override@JsonKey() List<LiveSession> get lives {
  if (_lives is EqualUnmodifiableListView) return _lives;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lives);
}

@override final  int? nextPage;
@override@JsonKey() final  bool loading;
@override final  AppFailure? failure;
/// Products matching the search or filter; empty without one.
 final  List<SellerItem> _products;
/// Products matching the search or filter; empty without one.
@override@JsonKey() List<SellerItem> get products {
  if (_products is EqualUnmodifiableListView) return _products;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_products);
}

@override final  int? productsNextPage;
@override@JsonKey() final  bool productsLoading;
@override final  AppFailure? productsFailure;

/// Create a copy of DiscoveryState
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DiscoveryStateCopyWith<_DiscoveryState> get copyWith => __$DiscoveryStateCopyWithImpl<_DiscoveryState>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DiscoveryState&&(identical(other.filter, filter) || other.filter == filter)&&const DeepCollectionEquality().equals(other.lives, _lives)&&(identical(other.nextPage, nextPage) || other.nextPage == nextPage)&&(identical(other.loading, loading) || other.loading == loading)&&(identical(other.failure, failure) || other.failure == failure)&&const DeepCollectionEquality().equals(other.products, _products)&&(identical(other.productsNextPage, productsNextPage) || other.productsNextPage == productsNextPage)&&(identical(other.productsLoading, productsLoading) || other.productsLoading == productsLoading)&&(identical(other.productsFailure, productsFailure) || other.productsFailure == productsFailure));
}


@override
int get hashCode {
    return Object.hash(runtimeType,filter,const DeepCollectionEquality().hash(_lives),nextPage,loading,failure,const DeepCollectionEquality().hash(_products),productsNextPage,productsLoading,productsFailure);
}

@override
String toString() {
    return 'DiscoveryState(filter: $filter, lives: $lives, nextPage: $nextPage, loading: $loading, failure: $failure, products: $products, productsNextPage: $productsNextPage, productsLoading: $productsLoading, productsFailure: $productsFailure)';
}


}

/// @nodoc
abstract mixin class _$DiscoveryStateCopyWith<$Res> implements $DiscoveryStateCopyWith<$Res> {
  factory _$DiscoveryStateCopyWith(_DiscoveryState value, $Res Function(_DiscoveryState) _then) = __$DiscoveryStateCopyWithImpl;
@override @useResult
$Res call({
 LiveFilter filter, List<LiveSession> lives, int? nextPage, bool loading, AppFailure? failure, List<SellerItem> products, int? productsNextPage, bool productsLoading, AppFailure? productsFailure
});


@override $LiveFilterCopyWith<$Res> get filter;

}
/// @nodoc
class __$DiscoveryStateCopyWithImpl<$Res>
    implements _$DiscoveryStateCopyWith<$Res> {
  __$DiscoveryStateCopyWithImpl(this._self, this._then);

  final _DiscoveryState _self;
  final $Res Function(_DiscoveryState) _then;

/// Create a copy of DiscoveryState
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? filter = null,Object? lives = null,Object? nextPage = freezed,Object? loading = null,Object? failure = freezed,Object? products = null,Object? productsNextPage = freezed,Object? productsLoading = null,Object? productsFailure = freezed,}) {
  return _then(_DiscoveryState(
filter: null == filter ? _self.filter : filter // ignore: cast_nullable_to_non_nullable
as LiveFilter,lives: null == lives ? _self._lives : lives // ignore: cast_nullable_to_non_nullable
as List<LiveSession>,nextPage: freezed == nextPage ? _self.nextPage : nextPage // ignore: cast_nullable_to_non_nullable
as int?,loading: null == loading ? _self.loading : loading // ignore: cast_nullable_to_non_nullable
as bool,failure: freezed == failure ? _self.failure : failure // ignore: cast_nullable_to_non_nullable
as AppFailure?,products: null == products ? _self._products : products // ignore: cast_nullable_to_non_nullable
as List<SellerItem>,productsNextPage: freezed == productsNextPage ? _self.productsNextPage : productsNextPage // ignore: cast_nullable_to_non_nullable
as int?,productsLoading: null == productsLoading ? _self.productsLoading : productsLoading // ignore: cast_nullable_to_non_nullable
as bool,productsFailure: freezed == productsFailure ? _self.productsFailure : productsFailure // ignore: cast_nullable_to_non_nullable
as AppFailure?,
  ));
}

/// Create a copy of DiscoveryState
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$LiveFilterCopyWith<$Res> get filter {
  
  return $LiveFilterCopyWith<$Res>(_self.filter, (value) {
    return _then(_self.copyWith(filter: value));
  });
}
}

// dart format on
