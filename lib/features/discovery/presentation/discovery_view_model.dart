import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/discovery/domain/live_filter.dart';
import 'package:souk_live/features/live/domain/live_session.dart';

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
  }) = _DiscoveryState;
}

/// Search and filter across lives. Typing is debounced 300 ms and every
/// filter goes to the server, one page at a time (FE-22). Kept alive so a
/// saved search opened from the saved page is there when Discover shows.
@Riverpod(keepAlive: true)
class DiscoveryViewModel extends _$DiscoveryViewModel {
  static const Duration debounce = Duration(milliseconds: 300);

  Timer? _debounce;
  int _generation = 0;

  @override
  DiscoveryState build() {
    ref.onDispose(() => _debounce?.cancel());
    Future.microtask(() => _load(reset: true));
    return const DiscoveryState();
  }

  void setQuery(String query) {
    _debounce?.cancel();
    _debounce = Timer(debounce, () {
      state = state.copyWith(filter: state.filter.copyWith(query: query));
      unawaited(_load(reset: true));
    });
  }

  void setCategory(String? category) {
    state = state.copyWith(filter: state.filter.copyWith(category: category));
    unawaited(_load(reset: true));
  }

  /// Opens a saved search (P3-01).
  void applyFilter(LiveFilter filter) {
    _debounce?.cancel();
    state = state.copyWith(filter: filter.copyWith(page: 1));
    unawaited(_load(reset: true));
  }

  Future<void> refresh() => _load(reset: true);

  Future<void> loadMore() async {
    if (state.loading || state.nextPage == null) return;
    await _load(reset: false);
  }

  Future<void> _load({required bool reset}) async {
    final generation = ++_generation;
    final page = reset ? 1 : state.nextPage ?? 1;
    state = state.copyWith(loading: true, failure: null);
    final result = await ref
        .read(liveRepositoryProvider)
        .search(state.filter.copyWith(page: page));
    // A newer search started meanwhile: drop this answer.
    if (!ref.mounted || generation != _generation) return;
    state = switch (result) {
      Ok(:final value) => state.copyWith(
        lives: reset ? value.items : [...state.lives, ...value.items],
        nextPage: value.nextPage,
        loading: false,
      ),
      Err(:final failure) => state.copyWith(loading: false, failure: failure),
    };
  }
}
