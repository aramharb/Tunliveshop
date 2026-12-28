import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/core/ui/load_failed.dart';
import 'package:souk_live/core/ui/return_listener.dart';
import 'package:souk_live/features/discovery/presentation/discovery_screen.dart';
import 'package:souk_live/features/discovery/presentation/discovery_view_model.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/social/domain/social.dart';
import 'package:souk_live/features/social/presentation/social_providers.dart';
import 'package:souk_live/features/social/presentation/social_widgets.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// What the buyer keeps (scope 3.2, 3.3, 14; P3-01), opened from the profile:
/// followed sellers' lives on air and coming up, bookmarked lives and
/// products, and saved searches. The sellers themselves are on the profile.
/// What is no longer there is left out; a failed load says so.
class SavedScreen extends ConsumerStatefulWidget {
  const SavedScreen({super.key});

  @override
  ConsumerState<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends ConsumerState<SavedScreen> {
  late DateTime _loadedAt;

  DateTime _now() => ref.read(appClockProvider)();

  @override
  void initState() {
    super.initState();
    _loadedAt = _now();
  }

  /// Products are read once: read them again when the list got old. The rest
  /// follows the server by itself.
  void _reloadIfStale() {
    if (_now().difference(_loadedAt) < staleAfter) return;
    _loadedAt = _now();
    for (final b in ref.read(myBookmarksProvider).value ?? <Bookmark>[]) {
      if (b.itemId case final id?) ref.invalidate(itemProvider(id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final followed = ref.watch(followedSellersProvider);
    final followedLives = ref.watch(followedLivesProvider);
    final bookmarks = ref.watch(myBookmarksProvider);
    final searches = ref.watch(mySavedSearchesProvider);
    final marks = bookmarks.value ?? const <Bookmark>[];
    final markedLives = [
      for (final b in marks)
        if (b.liveId case final id?) (id, ref.watch(liveProvider(id))),
    ];
    final markedItems = [
      for (final b in marks)
        if (b.itemId case final id?) (id, ref.watch(itemProvider(id))),
    ];
    final parts = <AsyncValue<Object?>>[
      followed,
      followedLives,
      bookmarks,
      searches,
      for (final (_, live) in markedLives) live,
      for (final (_, item) in markedItems) item,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileSaved)),
      body: ReturnListener(
        onReturn: _reloadIfStale,
        child: switch (parts
            .where((p) => !p.hasValue && p.hasError)
            .firstOrNull) {
          final failed? => LoadFailed(
            error: failed.error,
            busy: failed.isLoading && !failed.retrying,
            onRetry: () {
              ref
                ..invalidate(followedSellersProvider)
                ..invalidate(followedLivesProvider)
                ..invalidate(myBookmarksProvider)
                ..invalidate(mySavedSearchesProvider);
              for (final (id, _) in markedLives) {
                ref.invalidate(liveProvider(id));
              }
              for (final (id, _) in markedItems) {
                ref.invalidate(itemProvider(id));
              }
            },
          ),
          null when parts.any((p) => !p.hasValue) => const Center(
            child: CircularProgressIndicator(),
          ),
          null => _SavedList(
            feed: followingFeed(followedLives.value!, followed.value!),
            lives: [for (final (_, live) in markedLives) ?live.value],
            items: [for (final (_, item) in markedItems) ?item.value],
            searches: searches.value!,
          ),
        },
      ),
    );
  }
}

class _SavedList extends StatelessWidget {
  const _SavedList({
    required this.feed,
    required this.lives,
    required this.items,
    required this.searches,
  });

  final ({List<LiveSession> now, List<LiveSession> upcoming}) feed;
  final List<LiveSession> lives;
  final List<SellerItem> items;
  final List<SavedSearch> searches;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (feed.now.isEmpty &&
        feed.upcoming.isEmpty &&
        lives.isEmpty &&
        items.isEmpty &&
        searches.isEmpty) {
      return const _Empty();
    }
    return ListView(
      key: const Key('savedList'),
      children: [
        if (feed.now.isNotEmpty) ...[
          _Title(l10n.followingLiveNow),
          for (final l in feed.now) LiveTile(live: l),
        ],
        if (feed.upcoming.isNotEmpty) ...[
          _Title(l10n.followingUpcoming),
          for (final l in feed.upcoming) LiveTile(live: l),
        ],
        if (lives.isNotEmpty) ...[
          _Title(l10n.followingBookmarkedLives),
          for (final l in lives) LiveTile(live: l),
        ],
        if (items.isNotEmpty) ...[
          _Title(l10n.followingBookmarkedItems),
          for (final i in items) _ItemMarkTile(item: i),
        ],
        if (searches.isNotEmpty) ...[
          _Title(l10n.followingSavedSearches),
          for (final s in searches) _SearchTile(search: s),
        ],
        const SizedBox(height: 24),
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.bookmark_outline, size: 48),
            const SizedBox(height: 12),
            Text(l10n.followingNothingYet, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(
              key: const Key('followingDiscover'),
              onPressed: () => context.go(AppRoutes.discover),
              child: Text(l10n.navDiscover),
            ),
          ],
        ),
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}

class _ItemMarkTile extends ConsumerWidget {
  const _ItemMarkTile({required this.item});

  final SellerItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final seller = ref.watch(userNameProvider(item.sellerId));
    // Null while the buyer can still get it.
    final status = switch (item.status) {
      ItemStatus.draft || ItemStatus.inactive => l10n.productGone,
      ItemStatus.active when item.stock <= 0 => l10n.inventorySoldOut,
      ItemStatus.active when item.liveOnly => l10n.itemLiveOnlyBadge,
      ItemStatus.active => null,
    };
    return ListTile(
      key: Key('markedItem-${item.id}'),
      title: Text(item.title),
      subtitle: Text(
        [
          buyerPriceLabel(l10n, item.sellingMethod, item.priceMillimes),
          ?status,
          l10n.sellerBy(seller),
        ].join(' · '),
      ),
      trailing: BookmarkButton(itemId: item.id),
      onTap: () => unawaited(context.push(AppRoutes.productFor(item.id))),
    );
  }
}

class _SearchTile extends ConsumerWidget {
  const _SearchTile({required this.search});

  final SavedSearch search;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return ListTile(
      key: Key('savedSearch-${search.id}'),
      leading: const Icon(Icons.search),
      title: Text(search.name),
      trailing: IconButton(
        key: Key('deleteSavedSearch-${search.id}'),
        tooltip: l10n.deleteSavedSearch,
        icon: const Icon(Icons.delete_outline),
        onPressed: () => unawaited(
          ref.read(socialRepositoryProvider).deleteSavedSearch(search.id),
        ),
      ),
      onTap: () {
        ref
            .read(discoveryViewModelProvider.notifier)
            .applyFilter(search.filter);
        context.go(AppRoutes.discover);
      },
    );
  }
}
