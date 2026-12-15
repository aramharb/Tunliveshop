import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/fake/fake_seed.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/discovery/domain/live_filter.dart';
import 'package:souk_live/features/discovery/presentation/discovery_screen.dart';
import 'package:souk_live/features/discovery/domain/ranking.dart';
import 'package:souk_live/features/discovery/presentation/discovery_view_model.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/shop/data/shop_repository.dart';
import 'package:souk_live/features/shop/presentation/shop_providers.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

part 'home_screen.g.dart';

/// Lives for the home feed: on now first (most viewers), then upcoming.
@riverpod
Future<List<LiveSession>> homeLives(Ref ref) async {
  final result = await ref
      .watch(liveRepositoryProvider)
      .search(const LiveFilter());
  return switch (result) {
    Ok(:final value) => value.items,
    Err() => const [],
  };
}

/// Lives picked for the signed-in buyer, best first (P3-03); empty when
/// signed out. The home lists follow this order.
@riverpod
Future<List<Recommendation>> forYou(Ref ref) async {
  final me = ref.watch(currentUserProvider).value?.id;
  if (me == null) return const [];
  final result = await ref
      .watch(liveRepositoryProvider)
      .recommended(userId: me, limit: 50);
  return switch (result) {
    Ok(:final value) => value,
    Err() => const [],
  };
}

/// Seller ids for one home list (P3-02); empty when the server is away.
@riverpod
Future<List<String>> homeSellers(Ref ref, HomeSellerKind kind) async {
  final result = await ref.watch(shopRepositoryProvider).homeSellers(kind);
  return switch (result) {
    Ok(:final value) => value,
    Err() => const [],
  };
}

/// Buyer home (scope 14): what is live now and what is coming.
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lives = ref.watch(homeLivesProvider);
    final all = lives.value ?? const <LiveSession>[];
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
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          IconButton(
            key: const Key('homeSearch'),
            icon: const Icon(Icons.search),
            onPressed: () => context.go(AppRoutes.discover),
          ),
        ],
      ),
      body: lives.isLoading && all.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () {
                for (final kind in HomeSellerKind.values) {
                  ref.invalidate(homeSellersProvider(kind));
                }
                ref.invalidate(forYouProvider);
                return ref.refresh(homeLivesProvider.future);
              },
              child: ListView(
                children: [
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
                  for (final live in now)
                    _PickedTile(live: live, reason: reasons[live.id]),
                  if (soon.isNotEmpty)
                    _Title(
                      key: const Key('homeUpcoming'),
                      text: l10n.homeUpcoming,
                    ),
                  for (final live in soon)
                    _PickedTile(live: live, reason: reasons[live.id]),
                  _Title(
                    key: const Key('homeCategories'),
                    text: l10n.homeCategories,
                  ),
                  const _CategoryRow(),
                  for (final kind in HomeSellerKind.values)
                    _SellerRow(kind: kind),
                  const SizedBox(height: 16),
                ],
              ),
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

/// Category chips: a tap opens Discover filtered on that category.
class _CategoryRow extends ConsumerWidget {
  const _CategoryRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: 52,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        children: [
          for (final category in Categories.all)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ActionChip(
                key: Key('homeCategory-$category'),
                label: Text(categoryLabel(l10n, category)),
                onPressed: () {
                  ref
                      .read(discoveryViewModelProvider.notifier)
                      .applyFilter(LiveFilter(category: category));
                  context.go(AppRoutes.discover);
                },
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
    final l10n = AppLocalizations.of(context);
    final label = switch (reason) {
      RecommendReason.followed => l10n.reasonFollowed,
      RecommendReason.interest => l10n.reasonInterest,
      RecommendReason.similar => l10n.reasonSimilar,
      RecommendReason.newSeller => l10n.reasonNewSeller,
      RecommendReason.popular || null => null,
    };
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
