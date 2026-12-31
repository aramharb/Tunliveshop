import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/label_index.dart';
import 'package:souk_live/features/discovery/domain/live_filter.dart';
import 'package:souk_live/features/discovery/domain/product_feed.dart';
import 'package:souk_live/features/discovery/domain/text_match.dart';
import 'package:souk_live/features/discovery/presentation/for_you_providers.dart';
import 'package:souk_live/features/discovery/presentation/near_buyer.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

part 'discovery_view_model.freezed.dart';
part 'discovery_view_model.g.dart';

@freezed
abstract class DiscoveryState with _$DiscoveryState {
  const factory DiscoveryState({
    @Default(LiveFilter()) LiveFilter filter,
    @Default(<LiveSession>[]) List<LiveSession> lives,
    int? nextPage,
    @Default(true) bool loading,
    AppFailure? failure,

    /// Products matching the search or filter; empty without one.
    @Default(<SellerItem>[]) List<SellerItem> products,
    int? productsNextPage,
    @Default(false) bool productsLoading,
    AppFailure? productsFailure,
  }) = _DiscoveryState;
}

/// Search and filter across lives and products, two lists that load and
/// fail on their own. Typing is debounced 300 ms and every
/// filter goes to the server, one page at a time (FE-22). Kept alive so a
/// saved search opened from the saved page is there when Discover shows.
@Riverpod(keepAlive: true)
class DiscoveryViewModel extends _$DiscoveryViewModel
    with NearBuyer<DiscoveryState> {
  static const Duration debounce = Duration(milliseconds: 300);

  Timer? _debounce;
  int _livesGeneration = 0;
  int _productsGeneration = 0;

  @override
  DiscoveryState build() {
    ref.onDispose(() => _debounce?.cancel());
    startNearBuyer();
    return const DiscoveryState();
  }

  @override
  Governorate? get shownGovernorate => state.filter.governorate;

  @override
  Future<void> reload() => refresh();

  @override
  void putGovernorate(Governorate? governorate) {
    if (governorate == state.filter.governorate) return;
    state = state.copyWith(
      filter: state.filter.copyWith(governorate: governorate, page: 1),
    );
  }

  void setQuery(String query) {
    _debounce?.cancel();
    _debounce = Timer(debounce, () => change((f) => f.copyWith(query: query)));
  }

  void setCategory(String? category) =>
      change((f) => f.copyWith(category: category));

  /// Edits the current filter and searches again. Words still being typed
  /// are kept.
  void change(LiveFilter Function(LiveFilter filter) edit) {
    final next = edit(state.filter).copyWith(page: 1);
    if (next.governorate != state.filter.governorate) governorateChosen();
    state = state.copyWith(
      filter: next.copyWith(governorate: startingGovernorate(next.governorate)),
    );
    // What the buyer looks for feeds "Lik inti" (P4-21).
    recordSearch(ref, state.filter);
    unawaited(refresh());
  }

  /// Opens a saved search (P3-01).
  void applyFilter(LiveFilter filter) {
    _debounce?.cancel();
    governorateChosen();
    change((_) => filter);
  }

  Future<void> refresh() async {
    final lives = _livesGeneration + 1;
    final products = _productsGeneration + 1;
    await Future.wait([_loadLives(reset: true), _loadProducts(reset: true)]);
    // Something newer was asked meanwhile, or one of the lists failed.
    if (!ref.mounted ||
        lives != _livesGeneration ||
        products != _productsGeneration ||
        state.failure != null ||
        state.productsFailure != null) {
      return;
    }
    if (state.lives.isEmpty && state.products.isEmpty && widenDefault()) {
      await refresh();
    }
  }

  Future<void> loadMore() async {
    if (state.loading || state.nextPage == null) return;
    await _loadLives(reset: false);
  }

  Future<void> loadMoreProducts() async {
    if (state.productsLoading || state.productsNextPage == null) return;
    await _loadProducts(reset: false);
  }

  Future<void> retryProducts() => _loadProducts(reset: true);

  WordLabels get _labels =>
      ref.read(labelIndexProvider).resolve(state.filter.query);

  Future<void> _loadLives({required bool reset}) async {
    final generation = ++_livesGeneration;
    final page = reset ? 1 : state.nextPage ?? 1;
    state = state.copyWith(loading: true, failure: null);
    final result = await ref
        .read(liveRepositoryProvider)
        .search(state.filter.copyWith(page: page), labels: _labels);
    // A newer search started meanwhile: drop this answer.
    if (!ref.mounted || generation != _livesGeneration) return;
    state = switch (result) {
      Ok(:final value) => state.copyWith(
        lives: reset ? value.items : [...state.lives, ...value.items],
        nextPage: value.nextPage,
        loading: false,
      ),
      Err(:final failure) => state.copyWith(loading: false, failure: failure),
    };
  }

  Future<void> _loadProducts({required bool reset}) async {
    final generation = ++_productsGeneration;
    if (!hasSearch(state.filter)) {
      state = state.copyWith(
        products: const [],
        productsNextPage: null,
        productsLoading: false,
        productsFailure: null,
      );
      return;
    }
    final page = reset ? 1 : state.productsNextPage ?? 1;
    state = state.copyWith(productsLoading: true, productsFailure: null);
    final result = await ref
        .read(liveRepositoryProvider)
        .searchProducts(state.filter.copyWith(page: page), labels: _labels);
    if (!ref.mounted || generation != _productsGeneration) return;
    state = switch (result) {
      Ok(:final value) => state.copyWith(
        // A new buyer score can move their items between two pages (ADR 0022).
        products: reset
            ? value.items
            : withoutRepeats(state.products, value.items, (i) => i.id),
        productsNextPage: value.nextPage,
        productsLoading: false,
      ),
      // Products of the previous search must not show under this one.
      Err(:final failure) => state.copyWith(
        products: reset ? const [] : state.products,
        productsNextPage: reset ? null : state.productsNextPage,
        productsLoading: false,
        productsFailure: failure,
      ),
    };
  }
}
