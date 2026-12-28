import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/discovery/domain/product_feed.dart';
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

/// The product feed of the Accueil (scope 14): every filter is a new server
/// query, one page at a time (FE-22).
@riverpod
class MarketViewModel extends _$MarketViewModel {
  int _generation = 0;

  @override
  MarketState build() {
    unawaited(Future.microtask(() => _load(reset: true)));
    return const MarketState();
  }

  /// Découvrir: everything, newest first.
  void showAll() => _apply(const ProductFeedFilter());

  /// Locale: the products of one governorate, in the category already picked.
  void showGovernorate(Governorate governorate) =>
      _apply(state.filter.copyWith(governorate: governorate));

  void setCategory(String? category) =>
      _apply(state.filter.copyWith(category: category));

  Future<void> refresh() => _load(reset: true);

  /// The next page while scrolling. After a failure it waits for [retry].
  Future<void> loadMore() async {
    if (state.loading || state.next == null || state.failure != null) return;
    await _load(reset: false);
  }

  Future<void> retry() => _load(reset: state.products.isEmpty);

  void _apply(ProductFeedFilter filter) {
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
    state = switch (result) {
      Ok(:final value) => state.copyWith(
        products: reset
            ? value.products
            : [...state.products, ...value.products],
        next: value.next,
        loading: false,
      ),
      Err(:final failure) => state.copyWith(loading: false, failure: failure),
    };
  }
}
