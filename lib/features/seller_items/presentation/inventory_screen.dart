import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/catalog/categories.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/seller_items/domain/inventory.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/seller_items/presentation/inventory_providers.dart';
import 'package:souk_live/features/seller_items/presentation/stock_ticket.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// The seller's stock (scope 2.3): search by name or code, filters, and each
/// product as a ticket with all its data, its counts, edit and delete.
class InventoryScreen extends ConsumerWidget {
  const InventoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final items = ref.watch(filteredInventoryProvider);
    final reserved = ref.watch(reservedCountsProvider).value ?? const {};
    return Scaffold(
      appBar: AppBar(title: Text(l10n.inventoryTitle)),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('newItem'),
        icon: const Icon(Icons.add),
        label: Text(l10n.inventoryNewItem),
        onPressed: () => unawaited(context.push(AppRoutes.newItem)),
      ),
      body: Column(
        children: [
          const _SearchAndFilters(),
          Expanded(
            child: items.isEmpty
                ? Center(child: Text(l10n.inventoryEmpty))
                : ListView.builder(
                    padding: const EdgeInsets.only(top: 4, bottom: 88),
                    itemCount: items.length,
                    itemBuilder: (context, i) => StockTicket(
                      item: items[i],
                      reserved: reserved[items[i].id] ?? 0,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _SearchAndFilters extends ConsumerWidget {
  const _SearchAndFilters();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final q = ref.watch(inventoryQueryStateProvider);
    final notifier = ref.read(inventoryQueryStateProvider.notifier);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            8,
            AppSpacing.page,
            0,
          ),
          child: TextField(
            key: const Key('inventorySearch'),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: l10n.inventorySearchHint,
              contentPadding: AppSpacing.hintField,
            ),
            onChanged: (text) => notifier.update(q.copyWith(text: text)),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.page,
            vertical: 4,
          ),
          child: Row(
            spacing: 6,
            children: [
              for (final s in StockFilter.values.skip(1))
                FilterChip(
                  key: Key('stockFilter-${s.name}'),
                  label: Text(stockFilterLabel(l10n, s)),
                  selected: q.stock == s,
                  onSelected: (on) => notifier.update(
                    q.copyWith(stock: on ? s : StockFilter.all),
                  ),
                ),
              for (final m in SellingMethod.values)
                FilterChip(
                  key: Key('methodFilter-${m.name}'),
                  label: Text(sellingMethodLabel(l10n, m)),
                  selected: q.method == m,
                  onSelected: (on) =>
                      notifier.update(q.copyWith(method: () => on ? m : null)),
                ),
              for (final s in ItemStatus.values)
                FilterChip(
                  key: Key('statusFilter-${s.name}'),
                  label: Text(itemStatusLabel(l10n, s)),
                  selected: q.status == s,
                  onSelected: (on) =>
                      notifier.update(q.copyWith(status: () => on ? s : null)),
                ),
              for (final c in Categories.groups)
                FilterChip(
                  key: Key('categoryFilter-$c'),
                  label: Text(categoryLabel(l10n, c)),
                  selected: q.category == c,
                  onSelected: (on) => notifier.update(
                    q.copyWith(category: () => on ? c : null),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
