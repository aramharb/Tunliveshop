import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/return_listener.dart';
import 'package:souk_live/features/discovery/domain/product_feed.dart';
import 'package:souk_live/features/discovery/presentation/near_buyer.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/profile/presentation/profile_providers.dart';

part 'market_view_model.freezed.dart';
part 'market_view_model.g.dart';

/// Where the buyer lives: the governorate of their default address.
@riverpod
Governorate? buyerGovernorate(Ref ref) => ref
    .watch(myAddressesProvider)
    .value
    ?.where((a) => a.isDefault)
    .firstOrNull
    ?.governorate;

@freezed
abstract class MarketState with _$MarketState {
  const factory MarketState({
    @Default(ProductFeedFilter()) ProductFeedFilter filter,
    @Default(<FeedProduct>[]) List<FeedProduct> products,
    ProductFeedCursor? next,
    @Default(true) bool loading,
    AppFailure? failure,
  }) = _MarketState;
}

/// The product feed of the Accueil (scope 14).
@riverpod
class MarketViewModel extends _$MarketViewModel
    with ProductFeedPager, NearBuyer<MarketState> {
  @override
  MarketState build() {
    startNearBuyer();
    return const MarketState();
  }

  @override
  Governorate? get shownGovernorate => state.filter.governorate;

  @override
  void putGovernorate(Governorate? governorate) {
    if (governorate == state.filter.governorate) return;
    _loadedAt = null;
    state = MarketState(
      filter: state.filter.copyWith(governorate: governorate),
    );
  }

  @override
  Future<void> reload() => _load(reset: true);

  /// Découvrir: everything, newest first.
  void showAll() {
    governorateChosen();
    _apply(const ProductFeedFilter());
  }

  /// Locale: the products of one governorate, in the category already picked.
  void showGovernorate(Governorate governorate) {
    governorateChosen();
    _apply(state.filter.copyWith(governorate: governorate));
  }

  void setCategory(String? category) => _apply(
    state.filter.copyWith(
      category: category,
      governorate: startingGovernorate(state.filter.governorate),
    ),
  );

  @override
  bool widenEmpty() => widenDefault();
}

/// Loads a product feed (Accueil, shop page): every filter is a new server
/// query, one page at a time (FE-22).
mixin ProductFeedPager on AnyNotifier<MarketState, MarketState> {
  int _generation = 0;

  /// When the first page was last loaded; null until then.
  DateTime? _loadedAt;

  /// The quiet check under way, as its [_generation].
  int? _checking;
  bool _moreAfterCheck = false;

  /// For `build`: starts on the first page of [filter].
  @protected
  MarketState open([ProductFeedFilter filter = const ProductFeedFilter()]) {
    unawaited(Future.microtask(() => _load(reset: true)));
    return MarketState(filter: filter);
  }

  /// Whether an empty first page changed the filter and is loaded again.
  @protected
  bool widenEmpty() => false;

  Future<void> refresh() => _load(reset: true);

  /// The next page while scrolling. After a failure it waits for [retry].
  Future<void> loadMore() async {
    if (state.loading || state.next == null || state.failure != null) return;
    if (_checking == _generation) {
      _moreAfterCheck = true;
      return;
    }
    await _load(reset: false);
  }

  /// The buyer is back: an old list is loaded again behind the one shown, as
  /// many products or more, then takes its place. If that fails, nothing changes.
  Future<void> refreshIfStale() async {
    final loadedAt = _loadedAt;
    if (state.loading ||
        _checking == _generation ||
        loadedAt != null && _now().difference(loadedAt) < staleAfter) {
      return;
    }
    final generation = _checking = ++_generation;
    _moreAfterCheck = false;
    final startedAt = _now();
    final shown = state.products.length;
    var products = <FeedProduct>[];
    ProductFeedCursor? next;
    do {
      final result = await ref
          .read(productFeedRepositoryProvider)
          .load(state.filter, after: next);
      // The buyer asked for something else meanwhile.
      if (!ref.mounted || generation != _generation) return;
      switch (result) {
        case Ok(:final value):
          products = withoutRepeats(products, value.products, (p) => p.id);
          next = value.next;
        case Err():
          _checking = null;
          if (_moreAfterCheck) await loadMore();
          return;
      }
    } while (next != null && products.length < shown);
    _checking = null;
    _loadedAt = startedAt;
    state = state.copyWith(products: products, next: next, failure: null);
    if (_moreAfterCheck) await loadMore();
  }

  DateTime _now() => ref.read(appClockProvider)();

  Future<void> retry() => _load(reset: state.products.isEmpty);

  void _apply(ProductFeedFilter filter) {
    _loadedAt = null;
    state = MarketState(filter: filter);
    unawaited(_load(reset: true));
  }

  Future<void> _load({required bool reset}) async {
    if (!ref.mounted) return;
    final generation = ++_generation;
    state = state.copyWith(loading: true, failure: null);
    final result = await ref
        .read(productFeedRepositoryProvider)
        .load(state.filter, after: reset ? null : state.next);
    // A newer query started meanwhile: drop this answer.
    if (!ref.mounted || generation != _generation) return;
    if (result case Ok(:final value)
        when reset && value.products.isEmpty && widenEmpty()) {
      return _load(reset: true);
    }
    if (reset && result is Ok) _loadedAt = _now();
    state = switch (result) {
      Ok(:final value) => state.copyWith(
        products: reset
            ? value.products
            : withoutRepeats(state.products, value.products, (p) => p.id),
        next: value.next,
        loading: false,
      ),
      Err(:final failure) => state.copyWith(loading: false, failure: failure),
    };
  }
}
