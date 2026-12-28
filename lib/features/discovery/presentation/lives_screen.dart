import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/theme.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/fake/fake_seed.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/core/ui/load_failed.dart';
import 'package:souk_live/core/ui/return_listener.dart';
import 'package:souk_live/features/discovery/domain/live_filter.dart';
import 'package:souk_live/features/discovery/presentation/category_icon.dart';
import 'package:souk_live/features/discovery/presentation/discovery_screen.dart';
import 'package:souk_live/features/discovery/domain/ranking.dart';
import 'package:souk_live/features/discovery/presentation/discovery_view_model.dart';
import 'package:souk_live/features/discovery/presentation/live_grid_card.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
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

/// The buyer's Live tab (scope 14): what is live now and what is coming.
class LivesScreen extends ConsumerWidget {
  const LivesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lives = ref.watch(homeLivesProvider);
    final all = lives.value?.lives ?? const <LiveSession>[];
    // Picked lives first, in the buyer's order (P3-03); the rest keep the
    // server's order (most viewers, then soonest).
    final picks = ref.watch(forYouProvider).value ?? const <Recommendation>[];
    final rank = {for (final (i, r) in picks.indexed) r.liveId: i};
    final reasons = {for (final r in picks) r.liveId: r.reason};
    int byPick(LiveSession a, LiveSession b) =>
        (rank[a.id] ?? picks.length).compareTo(rank[b.id] ?? picks.length);
    final now = mergeSort(
      all.where((l) => l.status == LiveStatus.live).toList(),
      byPick,
    );
    final soon = mergeSort(
      all.where((l) => l.status == LiveStatus.scheduled).toList(),
      byPick,
    );
    return Scaffold(
      body: SafeArea(
        child: ReturnListener(
          onReturn: () {
            final loadedAt = ref.read(homeLivesProvider).value?.loadedAt;
            final now = ref.read(appClockProvider)();
            if (loadedAt == null || now.difference(loadedAt) >= staleAfter) {
              _reload(ref);
            }
          },
          child: !lives.hasValue
              ? lives.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : LoadFailed(
                        error: lives.error,
                        onRetry: () => _reload(ref),
                      )
              : RefreshIndicator(
                  onRefresh: () async {
                    _reload(ref);
                    try {
                      await ref.read(homeLivesProvider.future);
                    } on AppFailure catch (failure) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context)
                        ..hideCurrentSnackBar()
                        ..showSnackBar(
                          SnackBar(content: Text(failureText(l10n, failure))),
                        );
                    }
                  },
                  child: ListView(
                    children: [
                      const _SearchBar(),
                      const _CategoryRow(),
                      if (all.isEmpty)
                        Padding(
                          padding: const EdgeInsets.all(32),
                          child: Center(child: Text(l10n.discoveryEmpty)),
                        ),
                      if (now.isNotEmpty)
                        _Title(
                          key: const Key('homeLiveNow'),
                          text: l10n.homeLiveNow,
                        ),
                      // Two tall cards per row, like a short-video grid.
                      for (var i = 0; i < now.length; i += 2)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.page,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: LiveGridCard(
                                  live: now[i],
                                  reason: reasons[now[i].id],
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: i + 1 < now.length
                                    ? LiveGridCard(
                                        live: now[i + 1],
                                        reason: reasons[now[i + 1].id],
                                      )
                                    : const SizedBox.shrink(),
                              ),
                            ],
                          ),
                        ),
                      if (soon.isNotEmpty)
                        _Title(
                          key: const Key('homeUpcoming'),
                          text: l10n.homeUpcoming,
                        ),
                      for (final live in soon)
                        _PickedTile(live: live, reason: reasons[live.id]),
                      for (final kind in HomeSellerKind.values)
                        _SellerRow(kind: kind),
                      const _SellersFailed(),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  static void _reload(WidgetRef ref) {
    for (final kind in HomeSellerKind.values) {
      ref.invalidate(homeSellersProvider(kind));
    }
    ref
      ..invalidate(forYouProvider)
      ..invalidate(homeLivesProvider);
  }
}

/// The round search field on top (opens Discover) and the messages button.
class _SearchBar extends StatelessWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(AppSpacing.page, 8, 4, 8),
      child: Row(
        children: [
          Expanded(
            child: Material(
              color: AppTheme.surface2,
              shape: const StadiumBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                key: const Key('homeSearch'),
                onTap: () => context.go(AppRoutes.discover),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.search, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.discoverySearchHint,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(color: AppTheme.muted),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            key: const Key('homeMessages'),
            tooltip: l10n.messagesTitle,
            icon: const Icon(Icons.chat_bubble_outline),
            onPressed: () => unawaited(context.push(AppRoutes.messages)),
          ),
        ],
      ),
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

/// Category tiles: a tap opens Discover filtered on that category.
class _CategoryRow extends ConsumerWidget {
  const _CategoryRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      key: const Key('homeCategories'),
      height: 104,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        children: [
          for (final category in Categories.all)
            SizedBox(
              width: 76,
              child: InkWell(
                key: Key('homeCategory-$category'),
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  ref
                      .read(discoveryViewModelProvider.notifier)
                      .applyFilter(LiveFilter(category: category));
                  context.go(AppRoutes.discover);
                },
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Column(
                    children: [
                      SizedBox(
                        height: 30,
                        child: Center(
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              categoryLabel(l10n, category),
                              maxLines: 1,
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: AppTheme.surface2,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(categoryIcon(category), size: 30),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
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
