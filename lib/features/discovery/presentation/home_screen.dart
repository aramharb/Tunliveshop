import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/theme.dart';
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
      body: SafeArea(
        child: lives.isLoading && all.isEmpty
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
                        padding: const EdgeInsets.symmetric(horizontal: 12),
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
                    const SizedBox(height: 16),
                  ],
                ),
              ),
      ),
    );
  }
}

/// The round search field on top (opens Discover) and the messages button.
class _SearchBar extends StatelessWidget {
  const _SearchBar();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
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

  static IconData _icon(String category) => switch (category) {
    Categories.clothes => Icons.checkroom,
    Categories.shoes => Icons.directions_run,
    Categories.beauty => Icons.face_retouching_natural,
    Categories.tech => Icons.headphones,
    Categories.home => Icons.chair_outlined,
    _ => Icons.category_outlined,
  };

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
                        child: Icon(_icon(category), size: 30),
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

/// A live on air in the home grid: the seller on top, a tall dark picture
/// with a red "Live" badge and the viewers, then the title and category.
class LiveGridCard extends ConsumerWidget {
  const LiveGridCard({required this.live, this.reason, super.key});

  final LiveSession live;
  final RecommendReason? reason;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final seller = ref.watch(userNameProvider(live.sellerId));
    final why = reasonLabel(l10n, reason);
    return InkWell(
      key: Key('live-${live.id}'),
      borderRadius: BorderRadius.circular(10),
      onTap: () => unawaited(context.push(AppRoutes.liveRoomFor(live.id))),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 10,
                    backgroundColor: Colors.white,
                    foregroundColor: Colors.black,
                    child: Text(
                      seller.isEmpty ? '?' : seller.characters.first,
                      style: const TextStyle(fontSize: 11),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      seller,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            AspectRatio(
              aspectRatio: 0.8,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Stack(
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
                        size: 48,
                        color: Colors.white24,
                      ),
                    ),
                    Positioned(
                      top: 8,
                      left: 8,
                      child: _Pill(
                        color: AppTheme.live,
                        text:
                            '${l10n.liveNowBadge} · '
                            '${live.viewerCount}',
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              live.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            Text(
              categoryLabel(l10n, live.category),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.bodySmall?.copyWith(color: AppTheme.muted),
            ),
            if (why != null)
              Text(
                why,
                key: Key('forYouReason-${live.id}'),
                style: text.labelSmall,
              ),
          ],
        ),
      ),
    );
  }
}

/// Why a live was picked for the buyer, when it is worth showing.
String? reasonLabel(AppLocalizations l10n, RecommendReason? reason) =>
    switch (reason) {
      RecommendReason.followed => l10n.reasonFollowed,
      RecommendReason.interest => l10n.reasonInterest,
      RecommendReason.similar => l10n.reasonSimilar,
      RecommendReason.newSeller => l10n.reasonNewSeller,
      RecommendReason.popular || null => null,
    };

class _Pill extends StatelessWidget {
  const _Pill({required this.color, required this.text});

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
