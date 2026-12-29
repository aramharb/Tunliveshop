import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/theme.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/catalog/categories.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/category_icons.dart';
import 'package:souk_live/core/ui/category_picker.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/core/ui/load_failed.dart';
import 'package:souk_live/core/ui/return_listener.dart';
import 'package:souk_live/features/discovery/domain/live_filter.dart';
import 'package:souk_live/features/discovery/domain/ranking.dart';
import 'package:souk_live/features/discovery/presentation/active_filters.dart';
import 'package:souk_live/features/discovery/presentation/discovery_screen.dart';
import 'package:souk_live/features/discovery/presentation/live_feed_view_model.dart';
import 'package:souk_live/features/discovery/presentation/live_grid_card.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/live/presentation/live_room_screen.dart';
import 'package:souk_live/features/shop/data/shop_repository.dart';
import 'package:souk_live/features/shop/presentation/shop_providers.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

part 'lives_screen.g.dart';

/// A failed load waits for the buyer, it is not repeated by itself.
Duration? _noRetry(int count, Object error) => null;

/// Lives for the Live tab: on now first (most viewers), then upcoming, and
/// when they were loaded. Loading again keeps the old list until the new one
/// is there, also when it fails.
@Riverpod(retry: _noRetry)
Future<({List<LiveSession> lives, DateTime loadedAt})> homeLives(
  Ref ref,
) async {
  final loadedAt = ref.watch(appClockProvider)();
  final result = await ref
      .watch(liveRepositoryProvider)
      .search(const LiveFilter());
  return switch (result) {
    Ok(:final value) => (lives: value.items, loadedAt: loadedAt),
    Err(:final failure) => throw failure,
  };
}

/// Lives picked for the signed-in buyer, best first (P3-03); empty when
/// signed out. The Live tab follows this order.
@Riverpod(retry: _noRetry)
Future<List<Recommendation>> forYou(Ref ref) async {
  final me = ref.watch(currentUserProvider).value?.id;
  if (me == null) return const [];
  final result = await ref
      .watch(liveRepositoryProvider)
      .recommended(userId: me, limit: 50);
  return switch (result) {
    Ok(:final value) => value,
    Err(:final failure) => throw failure,
  };
}

/// Seller ids for one home list (P3-02).
@Riverpod(retry: _noRetry)
Future<List<String>> homeSellers(Ref ref, HomeSellerKind kind) async {
  final result = await ref.watch(shopRepositoryProvider).homeSellers(kind);
  return switch (result) {
    Ok(:final value) => value,
    Err(:final failure) => throw failure,
  };
}

/// The buyer's Live tab (scope 14): the lives on air, one per screen, swiped
/// up and down like short videos. The live on screen plays in place (the
/// usual live room); the others show a preview until the swipe stops on
/// them. A bar over the top holds the search, the categories, the filter
/// sheet, the upcoming lives with the seller lists, and the messages.
class LivesScreen extends ConsumerStatefulWidget {
  const LivesScreen({super.key});

  @override
  ConsumerState<LivesScreen> createState() => _LivesScreenState();
}

class _LivesScreenState extends ConsumerState<LivesScreen> {
  final _pages = PageController();
  late final _query = TextEditingController(
    text: ref.read(liveFeedViewModelProvider).filter.query,
  );

  /// The page the swipe stopped on: only that live is joined.
  int _current = 0;

  /// Height of the top bar, status bar included.
  double _barHeight = 0;

  @override
  void dispose() {
    _pages.dispose();
    _query.dispose();
    super.dispose();
  }

  void _goTo(int page) {
    setState(() => _current = page);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_pages.hasClients && _pages.page?.round() != page) {
        _pages.jumpToPage(page);
      }
    });
  }

  /// A new filter starts again from the first live; a plain reload stays on
  /// the live being watched, wherever it moved in the list.
  void _follow(LiveFeedState? prev, LiveFeedState next) {
    if (prev == null) return;
    if (prev.filterGeneration != next.filterGeneration) {
      if (_current != 0) _goTo(0);
      return;
    }
    if (identical(prev.lives, next.lives)) return;
    final watched = _current < prev.lives.length
        ? prev.lives[_current].id
        : null;
    final moved = watched == null
        ? -1
        : next.lives.indexWhere((l) => l.id == watched);
    if (moved >= 0) {
      if (moved != _current) _goTo(moved);
    } else if (_current > next.lives.length) {
      _goTo(next.lives.length);
    }
  }

  bool _onScroll(ScrollNotification n) {
    // The live room's own lists scroll inside the pages.
    if (n.depth != 0 || n is! ScrollEndNotification) return false;
    final page = _pages.hasClients ? _pages.page?.round() : null;
    if (page != null && page != _current) setState(() => _current = page);
    return false;
  }

  void _reload() {
    for (final kind in HomeSellerKind.values) {
      ref.invalidate(homeSellersProvider(kind));
    }
    ref
      ..invalidate(forYouProvider)
      ..invalidate(homeLivesProvider);
    unawaited(ref.read(liveFeedViewModelProvider.notifier).refresh());
  }

  Future<void> _pullToRefresh() async {
    final l10n = AppLocalizations.of(context);
    _reload();
    await ref.read(liveFeedViewModelProvider.notifier).refresh();
    if (!mounted) return;
    final failure = ref.read(liveFeedViewModelProvider).failure;
    if (failure == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(failureText(l10n, failure))));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    ref.listen(liveFeedViewModelProvider, _follow);
    final feed = ref.watch(liveFeedViewModelProvider);
    // Another tab hides this one but keeps it built: the live stops there.
    final shown = TickerMode.valuesOf(context).enabled;
    final topInset = math.max(
      0.0,
      _barHeight - MediaQuery.paddingOf(context).top,
    );
    final lives = feed.lives;
    final watched = _current < lives.length ? lives[_current] : null;
    final reason = watched == null || hasSearch(feed.filter)
        ? null
        : reasonLabel(l10n, feed.reasons[watched.id]);
    return Scaffold(
      backgroundColor: AppTheme.black,
      body: ReturnListener(
        onReturn: () {
          final loadedAt = ref.read(liveFeedViewModelProvider).loadedAt;
          final now = ref.read(appClockProvider)();
          if (loadedAt == null || now.difference(loadedAt) >= staleAfter) {
            _reload();
          }
        },
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (lives.isEmpty)
              _NoLives(
                loading: feed.loading,
                failure: feed.failure,
                filtered: hasSearch(feed.filter),
                top: _barHeight,
                onRefresh: _pullToRefresh,
              )
            else
              RefreshIndicator(
                edgeOffset: _barHeight,
                onRefresh: _pullToRefresh,
                child: NotificationListener<ScrollNotification>(
                  onNotification: _onScroll,
                  child: PageView.builder(
                    key: const Key('liveFeed'),
                    controller: _pages,
                    scrollDirection: Axis.vertical,
                    itemCount: lives.length + 1,
                    onPageChanged: (page) {
                      if (page >= lives.length - 2) {
                        unawaited(
                          ref
                              .read(liveFeedViewModelProvider.notifier)
                              .loadMore(),
                        );
                      }
                    },
                    itemBuilder: (context, page) {
                      if (page == lives.length) {
                        return feed.nextPage != null
                            ? const Center(child: CircularProgressIndicator())
                            : _FeedEnd(filtered: hasSearch(feed.filter));
                      }
                      final live = lives[page];
                      return KeyedSubtree(
                        key: Key('feedLive-${live.id}'),
                        child: page == _current && shown
                            ? LiveRoomScreen(
                                key: ValueKey('feedRoom-${live.id}'),
                                liveId: live.id,
                                embedded: true,
                                topInset: topInset,
                              )
                            : _LivePreview(live: live, topInset: topInset),
                      );
                    },
                  ),
                ),
              ),
            PositionedDirectional(
              top: 0,
              start: 0,
              end: 0,
              child: _MeasureSize(
                onSize: (size) {
                  if (size.height != _barHeight) {
                    setState(() => _barHeight = size.height);
                  }
                },
                child: _FeedTopBar(
                  query: _query,
                  reason: reason,
                  reasonLiveId: watched?.id,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Over the top of the feed: search, filter sheet, upcoming and sellers,
/// messages; the category groups, then the subcategories of the picked
/// group, the filters in use, and why the live on screen was picked.
class _FeedTopBar extends ConsumerWidget {
  const _FeedTopBar({
    required this.query,
    required this.reason,
    required this.reasonLiveId,
  });

  final TextEditingController query;
  final String? reason;
  final String? reasonLiveId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final filter = ref.watch(liveFeedViewModelProvider.select((s) => s.filter));
    final vm = ref.read(liveFeedViewModelProvider.notifier);
    // Clearing the filters empties the box too.
    ref.listen(liveFeedViewModelProvider.select((s) => s.filter.query), (
      _,
      words,
    ) {
      if (query.text != words && words.isEmpty) query.clear();
    });
    final count = activeSheetFilters(filter);
    final why = reason;
    return DecoratedBox(
      // Keeps the white text and chips readable over any video.
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xCC000000), Color(0x00000000)],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.page,
                8,
                4,
                4,
              ),
              child: Row(
                children: [
                  Expanded(child: _SearchField(controller: query)),
                  IconButton(
                    key: const Key('feedFilters'),
                    tooltip: l10n.filterTitle,
                    icon: Badge(
                      isLabelVisible: count > 0,
                      label: Text('$count'),
                      child: const Icon(Icons.tune),
                    ),
                    onPressed: () async {
                      final picked = await showModalBottomSheet<LiveFilter>(
                        context: context,
                        isScrollControlled: true,
                        showDragHandle: true,
                        useSafeArea: true,
                        builder: (context) => FilterSheet(initial: filter),
                      );
                      if (picked != null) vm.applyFilter(picked);
                    },
                  ),
                  IconButton(
                    key: const Key('feedMore'),
                    tooltip: l10n.feedMore,
                    icon: const Icon(Icons.event_note_outlined),
                    onPressed: () => unawaited(openUpcomingAndSellers(context)),
                  ),
                  IconButton(
                    key: const Key('homeMessages'),
                    tooltip: l10n.messagesTitle,
                    icon: const Icon(Icons.chat_bubble_outline),
                    onPressed: () =>
                        unawaited(context.push(AppRoutes.messages)),
                  ),
                ],
              ),
            ),
            _CategoryChips(selected: filter.category, onPick: vm.setCategory),
            _LeafChips(selected: filter.category, onPick: vm.setCategory),
            ActiveFilterChips(
              filter: filter,
              onChange: vm.change,
              showCategory: false,
              scroll: true,
            ),
            if (why != null)
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(
                  AppSpacing.page,
                  0,
                  AppSpacing.page,
                  4,
                ),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: _Pill(
                    key: Key('forYouReason-$reasonLiveId'),
                    color: Colors.black54,
                    text: why,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The round search box: the feed narrows as the buyer types.
class _SearchField extends ConsumerWidget {
  const _SearchField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final vm = ref.read(liveFeedViewModelProvider.notifier);
    const border = OutlineInputBorder(
      borderRadius: BorderRadius.all(Radius.circular(24)),
      borderSide: BorderSide.none,
    );
    return ValueListenableBuilder(
      valueListenable: controller,
      builder: (context, value, _) => TextField(
        key: const Key('feedSearch'),
        controller: controller,
        onChanged: vm.setQuery,
        textInputAction: TextInputAction.search,
        onSubmitted: (_) => FocusManager.instance.primaryFocus?.unfocus(),
        decoration: InputDecoration(
          hintText: l10n.discoverySearchHint,
          hintStyle: const TextStyle(color: AppTheme.muted),
          prefixIcon: const Icon(Icons.search, size: 20),
          suffixIcon: value.text.isEmpty
              ? null
              : IconButton(
                  key: const Key('feedSearchClear'),
                  tooltip: l10n.filterRemove,
                  icon: const Icon(Icons.close, size: 18),
                  onPressed: () {
                    controller.clear();
                    vm.clearQuery();
                  },
                ),
          filled: true,
          fillColor: AppTheme.surface2.withValues(alpha: 0.85),
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
          border: border,
          enabledBorder: border,
          focusedBorder: border,
        ),
      ),
    );
  }
}

/// "Kol chay" and the category groups, then a button with every category.
class _CategoryChips extends StatelessWidget {
  const _CategoryChips({required this.selected, required this.onPick});

  final String? selected;
  final ValueChanged<String?> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final picked = selected;
    final group = picked == null ? null : groupOf(picked);
    return Row(
      key: const Key('homeCategories'),
      children: [
        Expanded(
          child: _ChipRow(
            chips: [
              for (final id in <String?>[null, ...Categories.groups])
                ChoiceChip(
                  key: Key('feedCategory-${id ?? 'all'}'),
                  avatar: id == null ? null : Icon(categoryIcon(id), size: 18),
                  label: Text(
                    id == null ? l10n.categoryAll : categoryLabel(l10n, id),
                  ),
                  selected: group == id,
                  onSelected: (_) => onPick(id),
                ),
            ],
          ),
        ),
        IconButton(
          key: const Key('feedCategoryPicker'),
          tooltip: l10n.categoryPickerTitle,
          icon: const Icon(Icons.apps),
          onPressed: () async {
            final id = await pickCategory(context, selected: picked);
            if (id != null) onPick(id);
          },
        ),
      ],
    );
  }
}

/// The subcategories of the picked group; hidden until a group is picked.
class _LeafChips extends StatelessWidget {
  const _LeafChips({required this.selected, required this.onPick});

  final String? selected;
  final ValueChanged<String?> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final picked = selected;
    if (picked == null) return const SizedBox.shrink();
    final group = groupOf(picked);
    final leaves = Categories.leavesOf(group);
    if (leaves.isEmpty) return const SizedBox.shrink();
    return _ChipRow(
      // Starts from the first chip again when the group changes.
      key: ValueKey(group),
      chips: [
        for (final id in [group, ...leaves])
          ChoiceChip(
            key: Key('feedLeaf-$id'),
            label: Text(
              id == group
                  ? l10n.categoryWholeGroup(categoryLabel(l10n, group))
                  : categoryLabel(l10n, id),
            ),
            selected: picked == id,
            onSelected: (_) => onPick(id),
          ),
      ],
    );
  }
}

/// One line of chips that scrolls sideways.
class _ChipRow extends StatelessWidget {
  const _ChipRow({required this.chips, super.key});

  final List<Widget> chips;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 48,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsetsDirectional.only(start: AppSpacing.page),
      itemCount: chips.length,
      separatorBuilder: (_, _) => const SizedBox(width: 8),
      itemBuilder: (_, i) => Center(child: chips[i]),
    ),
  );
}

/// A live the swipe is passing over: who, what, and how many watch. It
/// turns into the live itself once the swipe stops on it.
class _LivePreview extends ConsumerWidget {
  const _LivePreview({required this.live, required this.topInset});

  final LiveSession live;
  final double topInset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final seller = ref.watch(userNameProvider(live.sellerId));
    return Stack(
      fit: StackFit.expand,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppTheme.surface3, AppTheme.surface1],
            ),
          ),
        ),
        const Center(
          child: Icon(
            Icons.play_arrow_rounded,
            size: 72,
            color: Colors.white24,
          ),
        ),
        PositionedDirectional(
          start: AppSpacing.page,
          end: AppSpacing.page,
          bottom: 32,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              _Pill(
                color: AppTheme.live,
                text: '${l10n.liveNowBadge} · ${live.viewerCount}',
              ),
              const SizedBox(height: 10),
              Text(
                seller,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
              Text(
                live.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: text.bodyLarge,
              ),
              Text(
                categoryLabel(l10n, live.category),
                style: text.bodySmall?.copyWith(color: AppTheme.muted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// After the last live: nothing more on air, and where to look next.
class _FeedEnd extends ConsumerWidget {
  const _FeedEnd({required this.filtered});

  final bool filtered;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Center(
      key: const Key('feedEnd'),
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.feedEnd, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            _NextSteps(filtered: filtered),
          ],
        ),
      ),
    );
  }
}

/// No live on air (for this search), still loading, or failed to load. Can
/// be pulled down to load again.
class _NoLives extends StatelessWidget {
  const _NoLives({
    required this.loading,
    required this.failure,
    required this.filtered,
    required this.top,
    required this.onRefresh,
  });

  final bool loading;
  final AppFailure? failure;
  final bool filtered;
  final double top;
  final Future<void> Function() onRefresh;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (loading && failure == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return RefreshIndicator(
      edgeOffset: top,
      onRefresh: onRefresh,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(32, top + 48, 32, 32),
        children: [
          if (failure case final failure?)
            Consumer(
              builder: (context, ref, _) => LoadFailed(
                error: failure,
                onRetry: () => unawaited(
                  ref.read(liveFeedViewModelProvider.notifier).refresh(),
                ),
              ),
            )
          else
            Text(
              l10n.discoveryEmpty,
              key: const Key('feedEmpty'),
              textAlign: TextAlign.center,
            ),
          const SizedBox(height: 16),
          _NextSteps(filtered: filtered),
        ],
      ),
    );
  }
}

/// Clear the filters (when some are set) and see the upcoming lives and the
/// sellers.
class _NextSteps extends ConsumerWidget {
  const _NextSteps({required this.filtered});

  final bool filtered;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        if (filtered)
          OutlinedButton(
            key: const Key('feedClearFilters'),
            onPressed: ref
                .read(liveFeedViewModelProvider.notifier)
                .clearFilters,
            child: Text(l10n.filterClear),
          ),
        FilledButton(
          key: const Key('feedMoreButton'),
          onPressed: () => unawaited(openUpcomingAndSellers(context)),
          child: Text(l10n.feedMore),
        ),
      ],
    );
  }
}

/// The upcoming lives and the seller lists (the rest of the former Live
/// tab), in a sheet over the feed.
Future<void> openUpcomingAndSellers(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (context) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.75,
        minChildSize: 0.4,
        maxChildSize: 1,
        builder: (context, controller) =>
            _UpcomingAndSellers(controller: controller),
      ),
    );

class _UpcomingAndSellers extends ConsumerWidget {
  const _UpcomingAndSellers({required this.controller});

  final ScrollController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lives = ref.watch(homeLivesProvider);
    final all = lives.value?.lives ?? const <LiveSession>[];
    // Picked lives first, in the buyer's order (P3-03); the rest keep the
    // server's order (soonest first).
    final picks = ref.watch(forYouProvider).value ?? const <Recommendation>[];
    final rank = {for (final (i, r) in picks.indexed) r.liveId: i};
    final reasons = {for (final r in picks) r.liveId: r.reason};
    int byPick(LiveSession a, LiveSession b) =>
        (rank[a.id] ?? picks.length).compareTo(rank[b.id] ?? picks.length);
    final soon = mergeSort(
      all.where((l) => l.status == LiveStatus.scheduled).toList(),
      byPick,
    );
    return ListView(
      key: const Key('upcomingAndSellers'),
      controller: controller,
      children: [
        _Title(key: const Key('homeUpcoming'), text: l10n.homeUpcoming),
        if (!lives.hasValue)
          lives.isLoading
              ? const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                )
              : LoadFailed(
                  error: lives.error,
                  onRetry: () => ref.invalidate(homeLivesProvider),
                )
        else if (soon.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.page,
              vertical: 8,
            ),
            child: Text(
              l10n.discoveryEmpty,
              style: const TextStyle(color: AppTheme.muted),
            ),
          ),
        for (final live in soon)
          _PickedTile(live: live, reason: reasons[live.id]),
        for (final kind in HomeSellerKind.values) _SellerRow(kind: kind),
        const _SellersFailed(),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _Title extends StatelessWidget {
  const _Title({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}

class _Pill extends StatelessWidget {
  const _Pill({required this.color, required this.text, super.key});

  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}

/// Tells [onSize] the size of [child] after each layout that changes it.
class _MeasureSize extends SingleChildRenderObjectWidget {
  const _MeasureSize({required this.onSize, required super.child});

  final ValueChanged<Size> onSize;

  @override
  RenderObject createRenderObject(BuildContext context) =>
      _RenderMeasureSize(onSize);

  @override
  void updateRenderObject(
    BuildContext context,
    _RenderMeasureSize renderObject,
  ) => renderObject.onSize = onSize;
}

class _RenderMeasureSize extends RenderProxyBox {
  _RenderMeasureSize(this.onSize);

  ValueChanged<Size> onSize;
  Size? _last;

  @override
  void performLayout() {
    super.performLayout();
    final measured = size;
    if (measured == _last) return;
    _last = measured;
    WidgetsBinding.instance.addPostFrameCallback((_) => onSize(measured));
  }
}

/// One horizontal list of sellers; hidden while empty.
class _SellerRow extends ConsumerWidget {
  const _SellerRow({required this.kind});

  final HomeSellerKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final ids = ref.watch(homeSellersProvider(kind)).value ?? const [];
    if (ids.isEmpty) return const SizedBox.shrink();
    return Column(
      key: Key('homeSellers-${kind.name}'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Title(
          text: switch (kind) {
            HomeSellerKind.popular => l10n.homePopularSellers,
            HomeSellerKind.trending => l10n.homeTrendingSellers,
            HomeSellerKind.newcomers => l10n.homeNewSellers,
          },
        ),
        SizedBox(
          height: 112,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            children: [
              for (final id in ids)
                _SellerCard(
                  key: Key('homeSeller-${kind.name}-$id'),
                  sellerId: id,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Said once when a seller list did not load, instead of hiding it.
class _SellersFailed extends ConsumerWidget {
  const _SellersFailed();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final failed = [
      for (final kind in HomeSellerKind.values)
        if (ref.watch(homeSellersProvider(kind)) case final sellers
            when !sellers.hasValue && sellers.hasError)
          (kind, sellers),
    ];
    if (failed.isEmpty) return const SizedBox.shrink();
    return LoadFailed(
      error: failed.first.$2.error,
      busy: failed.any((f) => f.$2.isLoading),
      onRetry: () {
        for (final (kind, _) in failed) {
          ref.invalidate(homeSellersProvider(kind));
        }
      },
    );
  }
}

class _SellerCard extends ConsumerWidget {
  const _SellerCard({required this.sellerId, super.key});

  final String sellerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shop = ref.watch(shopProvider(sellerId)).value;
    if (shop == null) return const SizedBox.shrink();
    final name = shop.name;
    return SizedBox(
      width: 104,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => unawaited(context.push(AppRoutes.shopFor(sellerId))),
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Column(
            children: [
              CircleAvatar(
                radius: 32,
                child: Text(name.isEmpty ? '?' : name.characters.first),
              ),
              const SizedBox(height: 6),
              Text(
                name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Stable sort (keeps the server's order among equals).
List<T> mergeSort<T>(List<T> list, int Function(T, T) compare) {
  final indexed = list.indexed.toList()
    ..sort((a, b) {
      final c = compare(a.$2, b.$2);
      return c != 0 ? c : a.$1.compareTo(b.$1);
    });
  return [for (final (_, v) in indexed) v];
}

/// A live tile with why it was picked, when there is a reason worth showing.
class _PickedTile extends StatelessWidget {
  const _PickedTile({required this.live, required this.reason});

  final LiveSession live;
  final RecommendReason? reason;

  @override
  Widget build(BuildContext context) {
    final label = reasonLabel(AppLocalizations.of(context), reason);
    if (label == null) return LiveTile(live: live);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LiveTile(live: live),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text(
            label,
            key: Key('forYouReason-${live.id}'),
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ),
      ],
    );
  }
}
