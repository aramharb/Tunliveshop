import 'dart:async';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/label_index.dart';
import 'package:souk_live/features/discovery/domain/live_filter.dart';
import 'package:souk_live/features/discovery/domain/ranking.dart';
import 'package:souk_live/features/discovery/domain/text_match.dart';
import 'package:souk_live/features/discovery/presentation/for_you_providers.dart';
import 'package:souk_live/features/discovery/presentation/lives_screen.dart';
import 'package:souk_live/features/discovery/presentation/near_buyer.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';

part 'live_feed_view_model.freezed.dart';
part 'live_feed_view_model.g.dart';

@freezed
abstract class LiveFeedState with _$LiveFeedState {
  const factory LiveFeedState({
    /// What the buyer searched and picked in the top bar. Only lives on air
    /// are ever asked for, whatever this says.
    @Default(LiveFilter()) LiveFilter filter,
    @Default(<LiveSession>[]) List<LiveSession> lives,

    /// Why each live was picked for the buyer (P3-03), by live id.
    @Default(<String, RecommendReason>{}) Map<String, RecommendReason> reasons,
    int? nextPage,
    @Default(true) bool loading,
    AppFailure? failure,

    /// Goes up each time the filter changes, so the feed starts again from
    /// its first live. A plain reload keeps it.
    @Default(0) int filterGeneration,

    /// When the first page was loaded, to check it again after a while.
    DateTime? loadedAt,
  }) = _LiveFeedState;
}

/// The Live tab's swipe feed: lives on air, one per screen, narrowed by the
/// top bar's search, category and filter sheet. Every filter goes to the
/// server, one page at a time, like Discover (FE-22). Without a search the
/// buyer's picks come first (P3-03), then the server's order (most viewers).
@Riverpod(keepAlive: true)
class LiveFeedViewModel extends _$LiveFeedViewModel
    with NearBuyer<LiveFeedState> {
  static const Duration debounce = Duration(milliseconds: 300);

  Timer? _debounce;
  int _generation = 0;

  @override
  LiveFeedState build() {
    ref.onDispose(() => _debounce?.cancel());
    startNearBuyer();
    return const LiveFeedState();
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
      filterGeneration: state.filterGeneration + 1,
    );
  }

  void setQuery(String query) {
    _debounce?.cancel();
    _debounce = Timer(debounce, () {
      if (query.trim() == state.filter.query.trim()) return;
      change((f) => f.copyWith(query: query));
    });
  }

  void setCategory(String? category) =>
      change((f) => f.copyWith(category: category));

  /// Edits the filter and loads the feed again from its first live.
  void change(LiveFilter Function(LiveFilter filter) edit) {
    var next = edit(state.filter).copyWith(page: 1);
    if (next.governorate != state.filter.governorate) governorateChosen();
    if (next == state.filter) return;
    next = next.copyWith(governorate: startingGovernorate(next.governorate));
    state = state.copyWith(
      filter: next,
      filterGeneration: state.filterGeneration + 1,
    );
    // What the buyer looks for feeds "Lik inti" (P4-21).
    recordSearch(ref, next);
    unawaited(refresh());
  }

  /// A whole new filter (from the filter sheet).
  void applyFilter(LiveFilter filter) {
    _debounce?.cancel();
    governorateChosen();
    change((_) => filter);
  }

  /// Drops the typed words, also while they still wait to be searched.
  void clearQuery() {
    _debounce?.cancel();
    change((f) => f.copyWith(query: ''));
  }

  /// Back to every live on air; the typed words go too.
  void clearFilters() => applyFilter(const LiveFilter());

  /// Loads the first page again with the same filter.
  Future<void> refresh() => _load(reset: true);

  Future<void> loadMore() async {
    if (state.loading || state.nextPage == null) return;
    await _load(reset: false);
  }

  Future<void> _load({required bool reset}) async {
    final generation = ++_generation;
    final page = reset ? 1 : state.nextPage ?? 1;
    final filter = state.filter;
    state = state.copyWith(loading: true, failure: null);
    final WordLabels labels = ref
        .read(labelIndexProvider)
        .resolve(filter.query);
    final result = await ref
        .read(liveRepositoryProvider)
        .search(
          filter.copyWith(status: LiveStatus.live, page: page),
          labels: labels,
        );
    // Picks only reorder the plain feed, never a search's answers. The
    // buyer's own governorate, put there by the app, is not a search.
    final searched = isDefaultGovernorate
        ? filter.copyWith(governorate: null)
        : filter;
    final picks = reset && !hasSearch(searched)
        ? await _picks()
        : const <Recommendation>[];
    // A newer load started meanwhile: drop this answer.
    if (!ref.mounted || generation != _generation) return;
    if (result case Ok(:final value)
        when reset && value.items.isEmpty && widenDefault()) {
      return _load(reset: true);
    }
    switch (result) {
      case Ok(:final value):
        final rank = {for (final (i, r) in picks.indexed) r.liveId: i};
        int byPick(LiveSession a, LiveSession b) =>
            (rank[a.id] ?? picks.length).compareTo(rank[b.id] ?? picks.length);
        final fresh = picks.isEmpty
            ? value.items
            : mergeSort(value.items, byPick);
        // A live already in the feed is not shown twice when pages move.
        final seen = reset ? <String>{} : {for (final l in state.lives) l.id};
        state = state.copyWith(
          lives: [
            if (!reset) ...state.lives,
            for (final live in fresh)
              if (seen.add(live.id)) live,
          ],
          reasons: reset
              ? {for (final r in picks) r.liveId: r.reason}
              : state.reasons,
          nextPage: value.nextPage,
          loading: false,
          loadedAt: reset ? ref.read(appClockProvider)() : state.loadedAt,
        );
      case Err(:final failure):
        state = state.copyWith(loading: false, failure: failure);
    }
  }

  /// The buyer's picks, or none when they cannot be loaded: the feed still
  /// shows in the server's order.
  Future<List<Recommendation>> _picks() async {
    final sub = ref.listen(forYouProvider.future, (_, _) {});
    try {
      return await sub.read();
    } on Object {
      return const [];
    } finally {
      sub.close();
    }
  }
}
