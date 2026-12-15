import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/fake/fake_seed.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/discovery/presentation/discovery_view_model.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Buyer home: search and filter across lives (FE-22).
class DiscoveryScreen extends ConsumerWidget {
  const DiscoveryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final vm = ref.read(discoveryViewModelProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.discoveryTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: SearchBar(
              hintText: l10n.discoverySearchHint,
              leading: const Icon(Icons.search),
              onChanged: vm.setQuery,
            ),
          ),
          const _CategoryChips(),
          const Expanded(child: _LiveList()),
        ],
      ),
    );
  }
}

class _CategoryChips extends ConsumerWidget {
  const _CategoryChips();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selected = ref.watch(
      discoveryViewModelProvider.select((s) => s.filter.category),
    );
    final vm = ref.read(discoveryViewModelProvider.notifier);
    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        children: [
          for (final category in <String?>[null, ...Categories.all])
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: ChoiceChip(
                label: Text(
                  category == null
                      ? l10n.categoryAll
                      : categoryLabel(l10n, category),
                ),
                selected: selected == category,
                onSelected: (_) => vm.setCategory(category),
              ),
            ),
        ],
      ),
    );
  }
}

class _LiveList extends ConsumerWidget {
  const _LiveList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(discoveryViewModelProvider);
    final vm = ref.read(discoveryViewModelProvider.notifier);

    if (state.lives.isEmpty) {
      if (state.loading) {
        return const Center(child: CircularProgressIndicator());
      }
      final failure = state.failure;
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              failure == null
                  ? l10n.discoveryEmpty
                  : failureText(l10n, failure),
            ),
            if (failure != null)
              TextButton(
                onPressed: () => unawaited(vm.refresh()),
                child: Text(l10n.retry),
              ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: vm.refresh,
      child: NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.metrics.extentAfter < 400) unawaited(vm.loadMore());
          return false;
        },
        child: ListView.builder(
          itemCount: state.lives.length + (state.nextPage == null ? 0 : 1),
          itemBuilder: (context, index) {
            if (index == state.lives.length) {
              return const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              );
            }
            return LiveTile(live: state.lives[index]);
          },
        ),
      ),
    );
  }
}

/// One live in the discovery list.
class LiveTile extends ConsumerWidget {
  const LiveTile({required this.live, super.key});

  final LiveSession live;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final seller = ref.watch(userNameProvider(live.sellerId));
    final onAir = live.status == LiveStatus.live;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        key: Key('live-${live.id}'),
        onTap: onAir
            ? () => unawaited(context.push(AppRoutes.liveRoomFor(live.id)))
            : null,
        leading: CircleAvatar(
          backgroundColor: onAir
              ? theme.colorScheme.primary
              : theme.colorScheme.surfaceContainerHighest,
          child: Icon(
            onAir ? Icons.videocam : Icons.schedule,
            color: onAir ? theme.colorScheme.onPrimary : null,
          ),
        ),
        title: Text(live.title),
        subtitle: Text(
          [
            l10n.sellerBy(seller),
            categoryLabel(l10n, live.category),
            if (onAir) l10n.viewerCount(live.viewerCount),
          ].join(' · '),
        ),
        trailing: Text(
          onAir ? l10n.liveNowBadge : l10n.upcomingBadge,
          style: theme.textTheme.labelMedium?.copyWith(
            color: onAir ? theme.colorScheme.primary : null,
          ),
        ),
      ),
    );
  }
}
