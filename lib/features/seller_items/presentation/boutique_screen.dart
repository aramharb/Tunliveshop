import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/theme.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/ui/load_failed.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/orders/presentation/order_providers.dart';
import 'package:souk_live/features/seller_items/domain/inventory.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/seller_items/presentation/inventory_providers.dart';
import 'package:souk_live/features/seller_items/presentation/stock_ticket.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// The mini boutique of a buyer who is not a seller (scope 18.8, ADR 0022):
/// their items as tickets, how many are on sale out of 5, and the orders they
/// received.
class BoutiqueScreen extends ConsumerWidget {
  const BoutiqueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final me = ref.watch(currentUserProvider.select((u) => u.value?.id));
    final loaded = me == null ? null : ref.watch(sellerItemsProvider(me));
    final reserved = ref.watch(reservedCountsProvider).value ?? const {};
    final unseen = ref.watch(unseenSellerOrdersProvider);
    // The last one added on top.
    final items = [...?loaded?.value]..sort((a, b) => b.code.compareTo(a.code));
    final onSale = items.where(isOnSale).length;
    final full = onSale >= buyerItemsOnSale;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.miniShopTitle)),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('boutiqueNewItem'),
        icon: const Icon(Icons.add),
        label: Text(l10n.miniShopSellTile),
        onPressed: () {
          if (full) {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(l10n.miniShopLimit)));
            return;
          }
          unawaited(context.push(AppRoutes.boutiqueNewItem));
        },
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            key: const Key('boutiqueOrders'),
            leading: Badge(
              isLabelVisible: unseen > 0,
              label: Text('$unseen'),
              child: const Icon(Icons.receipt_long_outlined),
            ),
            title: Text(l10n.ordersTitle),
            subtitle: unseen > 0 ? Text(l10n.ordersUnseen(unseen)) : null,
            trailing: const Icon(Icons.chevron_right),
            onTap: () => unawaited(context.push(AppRoutes.boutiqueOrders)),
          ),
          if (loaded?.hasValue ?? false)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                4,
                AppSpacing.page,
                4,
              ),
              child: Text(
                l10n.miniShopOnSale('$onSale', '$buyerItemsOnSale'),
                key: const Key('boutiqueOnSale'),
                style: const TextStyle(color: AppTheme.muted),
              ),
            ),
          Expanded(
            child: loaded == null || !loaded.hasValue && !loaded.hasError
                ? const Center(child: CircularProgressIndicator())
                : !loaded.hasValue
                ? LoadFailed(
                    error: loaded.error,
                    busy: loaded.isLoading && !loaded.retrying,
                    onRetry: () => ref.invalidate(sellerItemsProvider(me!)),
                  )
                : items.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Text(
                        l10n.miniShopEmpty,
                        key: const Key('boutiqueEmpty'),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : _Tickets(items: items, reserved: reserved),
          ),
        ],
      ),
    );
  }
}

class _Tickets extends StatelessWidget {
  const _Tickets({required this.items, required this.reserved});

  final List<SellerItem> items;
  final Map<String, int> reserved;

  @override
  Widget build(BuildContext context) => ListView.builder(
    key: const Key('boutiqueItems'),
    // Room for the button over the last ticket.
    padding: const EdgeInsets.only(bottom: 88),
    itemCount: items.length,
    itemBuilder: (context, i) => StockTicket(
      item: items[i],
      reserved: reserved[items[i].id] ?? 0,
      boutique: true,
    ),
  );
}
