import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/shopping_mode.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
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
    final open =
        ref.watch(openPurchasesForSellerProvider(seller.id)).value ?? [];
    final byProduct = purchasesByProduct(open).entries.toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.sellerStudioTitle),
        actions: [
          TextButton.icon(
            key: const Key('switchToBuying'),
            icon: const Icon(Icons.shopping_bag_outlined),
            label: Text(l10n.switchToBuying),
            onPressed: () {
              ref.read(shoppingModeProvider.notifier).set(shopping: true);
              context.go(AppRoutes.discovery);
            },
          ),
        ],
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
            key: const Key('finance'),
            leading: const Icon(Icons.insights_outlined),
            title: Text(l10n.financeOpen),
            onTap: () => unawaited(context.push(AppRoutes.finance)),
          ),
          ListTile(
            key: const Key('analytics'),
            leading: const Icon(Icons.bar_chart),
            title: Text(l10n.analyticsOpen),
            onTap: () => unawaited(context.push(AppRoutes.analytics)),
          ),
          ListTile(
            key: const Key('coupons'),
            leading: const Icon(Icons.local_offer_outlined),
            title: Text(l10n.couponsTitle),
            onTap: () => unawaited(context.push(AppRoutes.coupons)),
          ),
          ListTile(
            key: const Key('sellerLoyalty'),
            leading: const Icon(Icons.workspace_premium_outlined),
            title: Text(l10n.sellerLoyaltyTitle),
            onTap: () => unawaited(context.push(AppRoutes.sellerLoyalty)),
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
                sideMargin: AppSpacing.page,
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
