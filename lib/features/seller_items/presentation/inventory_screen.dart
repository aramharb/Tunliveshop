import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/catalog/categories.dart';
import 'package:souk_live/core/media/photo_image.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/seller_items/domain/inventory.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/seller_items/presentation/inventory_providers.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// The seller's stock (scope 2.3): search by name or code, filters, counts,
/// and actions on each product.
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
                    padding: const EdgeInsets.only(bottom: 88),
                    itemCount: items.length,
                    itemBuilder: (context, i) => _ItemTile(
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

class _ItemTile extends ConsumerWidget {
  const _ItemTile({required this.item, required this.reserved});

  final SellerItem item;
  final int reserved;

  Future<void> _act(BuildContext context, WidgetRef ref, String action) async {
    final repo = ref.read(itemRepositoryProvider);
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context);
    final Result<Object?> result = switch (action) {
      'duplicate' => await repo.duplicateItem(
        sellerId: item.sellerId,
        itemId: item.id,
      ),
      'delete' => await repo.deleteItem(
        sellerId: item.sellerId,
        itemId: item.id,
      ),
      _ => await repo.setStatus(
        sellerId: item.sellerId,
        itemId: item.id,
        status: item.status == ItemStatus.active
            ? ItemStatus.inactive
            : ItemStatus.active,
      ),
    };
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          Ok() => action == 'delete' ? l10n.deleted : l10n.saved,
          Err(:final failure) => failureText(l10n, failure),
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final photo = item.photoUrls.isEmpty
        ? null
        : photoImage(item.photoUrls.first);
    final low = item.stock > 0 && item.stock <= lowStockThreshold;
    return ListTile(
      key: Key('inventory-${item.id}'),
      leading: CircleAvatar(
        backgroundImage: photo,
        child: photo == null ? Text(formatProductCode(item.code)) : null,
      ),
      title: Text('${formatProductCode(item.code)} · ${item.title}'),
      subtitle: Text(
        [
          '${sellingMethodLabel(l10n, item.sellingMethod)} '
              '${formatMillimes(item.priceMillimes)}',
          l10n.inventoryCounts(item.stock, reserved, item.soldCount),
          if (item.stock == 0)
            l10n.inventorySoldOut
          else if (low)
            l10n.inventoryLowStock,
          if (item.status != ItemStatus.active)
            itemStatusLabel(l10n, item.status),
          if (item.liveOnly) l10n.itemLiveOnlyBadge,
        ].join(' · '),
      ),
      isThreeLine: true,
      onTap: () => unawaited(context.push(AppRoutes.editItemFor(item.id))),
      trailing: PopupMenuButton<String>(
        key: Key('itemMenu-${item.id}'),
        onSelected: (a) => unawaited(_act(context, ref, a)),
        itemBuilder: (context) => [
          PopupMenuItem(
            value: 'toggle',
            child: Text(
              item.status == ItemStatus.active
                  ? l10n.itemDeactivate
                  : l10n.itemActivate,
            ),
          ),
          PopupMenuItem(value: 'duplicate', child: Text(l10n.itemDuplicate)),
          PopupMenuItem(value: 'delete', child: Text(l10n.delete)),
        ],
      ),
    );
  }
}
