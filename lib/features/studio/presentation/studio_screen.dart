import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/purchases/presentation/product_line_card.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Seller home: their lives, a new live, and the buyers who still wait on the
/// seller after a live (scope 18.1).
class StudioScreen extends ConsumerWidget {
  const StudioScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final seller = ref.watch(currentUserProvider).value;
    if (seller == null) return const SizedBox.shrink();
    final lives = ref.watch(sellerLivesProvider(seller.id)).value ?? [];
    final open =
        ref.watch(openPurchasesForSellerProvider(seller.id)).value ?? [];
    final byProduct = purchasesByProduct(open).entries.toList();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.sellerStudioTitle)),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('newLive'),
        onPressed: () => unawaited(context.push(AppRoutes.newLive)),
        icon: const Icon(Icons.add),
        label: Text(l10n.studioNewLive),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          ListTile(
            key: const Key('myShop'),
            leading: const Icon(Icons.storefront_outlined),
            title: Text(l10n.shopMyShop),
            subtitle: Text(l10n.shopSetUp),
            onTap: () => unawaited(context.push(AppRoutes.studioShop)),
          ),
          ListTile(
            key: const Key('inventory'),
            leading: const Icon(Icons.inventory_2_outlined),
            title: Text(l10n.studioInventory),
            onTap: () => unawaited(context.push(AppRoutes.inventory)),
          ),
          ListTile(
            key: const Key('openOrders'),
            leading: const Icon(Icons.receipt_long_outlined),
            title: Text(l10n.studioOrders),
            onTap: () => unawaited(context.push(AppRoutes.sellerOrders)),
          ),
          ListTile(
            key: const Key('viewMyShop'),
            leading: const Icon(Icons.visibility_outlined),
            title: Text(l10n.shopOpen),
            onTap: () => unawaited(context.push(AppRoutes.shopFor(seller.id))),
          ),
          const Divider(),
          _SectionTitle(text: l10n.studioOpenPurchasesTitle),
          if (byProduct.isEmpty)
            ListTile(title: Text(l10n.studioOpenPurchasesEmpty))
          else
            for (final entry in byProduct)
              ProductLineCard(
                key: Key('studioLine-${entry.key}'),
                itemId: entry.key,
                line: entry.value,
              ),
          const Divider(),
          _SectionTitle(text: l10n.studioMyLives),
          if (lives.isEmpty)
            ListTile(title: Text(l10n.studioNoLives))
          else
            for (final live in lives)
              ListTile(
                key: Key('studioLive-${live.id}'),
                leading: Icon(
                  switch (live.status) {
                    LiveStatus.live => Icons.videocam,
                    LiveStatus.scheduled => Icons.schedule,
                    LiveStatus.ended => Icons.check,
                    LiveStatus.cancelled => Icons.block,
                  },
                  color: live.status == LiveStatus.live
                      ? theme.colorScheme.primary
                      : null,
                ),
                title: Text(live.title),
                subtitle: Text(
                  [
                    categoryLabel(l10n, live.category),
                    switch (live.status) {
                      LiveStatus.live => l10n.liveNowBadge,
                      LiveStatus.scheduled => l10n.upcomingBadge,
                      LiveStatus.ended => l10n.liveEnded,
                      LiveStatus.cancelled => l10n.liveCancelled,
                    },
                    if (live.status == LiveStatus.scheduled &&
                        live.scheduledAt != null)
                      DateFormat('dd/MM HH:mm').format(live.scheduledAt!),
                    if (live.productIds.isNotEmpty)
                      l10n.liveProducts(live.productIds.length),
                  ].join(' · '),
                ),
                onTap: switch (live.status) {
                  LiveStatus.scheduled => () => unawaited(
                    context.push(AppRoutes.prepareLiveFor(live.id)),
                  ),
                  LiveStatus.live => () => unawaited(
                    context.push(AppRoutes.sellerLiveFor(live.id)),
                  ),
                  LiveStatus.ended || LiveStatus.cancelled => null,
                },
                trailing: live.status == LiveStatus.scheduled
                    ? _ScheduledLiveMenu(live: live)
                    : null,
              ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}

/// Edit, reschedule or cancel a live that has not started (scope 2.4).
class _ScheduledLiveMenu extends ConsumerWidget {
  const _ScheduledLiveMenu({required this.live});

  final LiveSession live;

  Future<void> _cancel(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.liveCancelConfirm),
        content: Text(live.title),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const Key('confirmCancelLive'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.liveCancel),
          ),
        ],
      ),
    );
    if (sure != true) return;
    final result = await ref
        .read(liveRepositoryProvider)
        .cancelLive(callerId: live.sellerId, liveId: live.id);
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          Ok() => l10n.liveCancelled,
          Err(:final failure) => failureText(l10n, failure),
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return PopupMenuButton<String>(
      key: Key('liveMenu-${live.id}'),
      onSelected: (choice) => unawaited(
        choice == 'edit'
            ? context.push(AppRoutes.editLiveFor(live.id))
            : _cancel(context, ref),
      ),
      itemBuilder: (context) => [
        PopupMenuItem(value: 'edit', child: Text(l10n.liveEdit)),
        PopupMenuItem(value: 'cancel', child: Text(l10n.liveCancel)),
      ],
    );
  }
}
