import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/features/discovery/presentation/discovery_screen.dart';
import 'package:souk_live/features/discovery/presentation/discovery_view_model.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/social/domain/social.dart';
import 'package:souk_live/features/social/presentation/social_providers.dart';
import 'package:souk_live/features/social/presentation/social_widgets.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// What the buyer keeps (scope 3.2, 3.3, 14; P3-01), opened from the profile:
/// followed sellers' lives on air and coming up, bookmarked lives and
/// products, and saved searches. The sellers themselves are on the profile.
class SavedScreen extends ConsumerWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final followed = ref.watch(followedSellersProvider).value ?? const {};
    final feed = followingFeed(
      ref.watch(followedLivesProvider).value ?? const [],
      followed,
    );
    final bookmarks = ref.watch(myBookmarksProvider).value ?? const [];
    final searches = ref.watch(mySavedSearchesProvider).value ?? const [];
    final liveMarks = bookmarks.where((b) => b.liveId != null).toList();
    final itemMarks = bookmarks.where((b) => b.itemId != null).toList();
    final empty =
        feed.now.isEmpty &&
        feed.upcoming.isEmpty &&
        bookmarks.isEmpty &&
        searches.isEmpty;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileSaved)),
      body: empty
          ? const _Empty()
          : ListView(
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
                if (liveMarks.isNotEmpty) ...[
                  _Title(l10n.followingBookmarkedLives),
                  for (final b in liveMarks) _LiveMarkTile(liveId: b.liveId!),
                ],
                if (itemMarks.isNotEmpty) ...[
                  _Title(l10n.followingBookmarkedItems),
                  for (final b in itemMarks) _ItemMarkTile(itemId: b.itemId!),
                ],
                if (searches.isNotEmpty) ...[
                  _Title(l10n.followingSavedSearches),
                  for (final s in searches) _SearchTile(search: s),
                ],
                const SizedBox(height: 24),
              ],
            ),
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

class _LiveMarkTile extends ConsumerWidget {
  const _LiveMarkTile({required this.liveId});

  final String liveId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final live = ref.watch(liveProvider(liveId)).value;
    if (live == null) return const SizedBox.shrink();
    return LiveTile(live: live);
  }
}

class _ItemMarkTile extends ConsumerWidget {
  const _ItemMarkTile({required this.itemId});

  final String itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final item = ref.watch(itemProvider(itemId)).value;
    if (item == null) return const SizedBox.shrink();
    final seller = ref.watch(userNameProvider(item.sellerId));
    return ListTile(
      key: Key('markedItem-$itemId'),
      title: Text(item.title),
      subtitle: Text(
        '${formatMillimes(item.priceMillimes)} · ${l10n.sellerBy(seller)}',
      ),
      trailing: BookmarkButton(itemId: itemId),
      onTap: () => unawaited(context.push(AppRoutes.shopFor(item.sellerId))),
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
