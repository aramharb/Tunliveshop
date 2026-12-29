import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/theme.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/catalog/categories.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/product_ticket.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/discovery/presentation/product_photo.dart';
import 'package:souk_live/features/seller_items/domain/inventory.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/seller_items/presentation/inventory_providers.dart';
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
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    final l10n = AppLocalizations.of(context);
    if (action == 'delete') {
      // Sold or held by a buyer: say why at once, nothing to confirm.
      if (item.soldCount > 0 || reserved > 0) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.ruleItemHasSales)));
        return;
      }
      final yes = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          key: const Key('deleteItemDialog'),
          title: Text(l10n.itemDeleteTitle(formatProductCode(item.code))),
          content: Text(l10n.itemDeleteBody),
          actions: [
            TextButton(
              key: const Key('deleteItemCancel'),
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              key: const Key('deleteItemConfirm'),
              style: FilledButton.styleFrom(
                backgroundColor: AppTheme.live,
                foregroundColor: AppTheme.white,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.delete),
            ),
          ],
        ),
      );
      if (yes != true) return;
    }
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
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(switch (result) {
            Ok() => action == 'delete' ? l10n.deleted : l10n.saved,
            Err(:final failure) => failureText(l10n, failure),
          }),
        ),
      );
  }

  void _edit(BuildContext context) =>
      unawaited(context.push(AppRoutes.editItemFor(item.id)));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final low = item.stock > 0 && item.stock <= lowStockThreshold;
    final photos = item.photoUrls.length;
    return ProductTicket(
      key: Key('inventory-${item.id}'),
      onTap: () => _edit(context),
      photo: (side) => Stack(
        fit: StackFit.expand,
        children: [
          ProductPhoto(
            url: item.photoUrls.isEmpty ? null : item.photoUrls.first,
            width: side,
          ),
          if (photos > 1)
            PositionedDirectional(
              bottom: 4,
              end: 4,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1,
                  ),
                  child: Text('$photos', style: const TextStyle(fontSize: 11)),
                ),
              ),
            ),
        ],
      ),
      code: item.code,
      title: item.title,
      priceNote: item.sellingMethod == SellingMethod.auction
          ? l10n.itemStartPrice
          : sellingMethodLabel(l10n, item.sellingMethod),
      price: formatMillimes(item.priceMillimes),
      flags: [
        if (item.status != ItemStatus.active)
          TicketFlag(itemStatusLabel(l10n, item.status)),
        if (item.stock == 0)
          TicketFlag(
            l10n.inventorySoldOut,
            alert: true,
            key: Key('soldOut-${item.id}'),
          )
        else if (low)
          TicketFlag(
            l10n.inventoryLowStock,
            alert: true,
            key: Key('lowStock-${item.id}'),
          ),
        if (item.liveOnly) TicketFlag(l10n.itemLiveOnlyBadge),
        if (item.sellingMethod == SellingMethod.auction)
          TicketFlag(sellingMethodLabel(l10n, item.sellingMethod)),
      ],
      details: [
        if (item.category.isNotEmpty) categoryLabel(l10n, item.category),
        if (item.size case final size?) '${l10n.itemSize}: $size',
        if (item.color case final color?) '${l10n.itemColor}: $color',
        if (item.condition case final condition?)
          conditionLabel(l10n, condition),
        for (final tag in item.tags) '#${tagLabel(l10n, tag)}',
      ],
      description: item.description,
      footer: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          Row(
            key: Key('itemCounts-${item.id}'),
            children: [
              _Count(value: item.stock, label: l10n.inventoryAvailable),
              _Count(value: reserved, label: l10n.inventoryReserved),
              _Count(value: item.soldCount, label: l10n.inventorySold),
            ],
          ),
          Row(
            spacing: 8,
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  key: Key('itemEdit-${item.id}'),
                  style: OutlinedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                  ),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: Text(l10n.itemEdit, maxLines: 1),
                  onPressed: () => _edit(context),
                ),
              ),
              Expanded(
                child: OutlinedButton.icon(
                  key: Key('itemDelete-${item.id}'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.live,
                    visualDensity: VisualDensity.compact,
                  ),
                  icon: const Icon(Icons.delete_outline, size: 18),
                  label: Text(l10n.delete, maxLines: 1),
                  onPressed: () => unawaited(_act(context, ref, 'delete')),
                ),
              ),
              PopupMenuButton<String>(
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
                  PopupMenuItem(
                    value: 'duplicate',
                    child: Text(l10n.itemDuplicate),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One count of the stock: the number over its name.
class _Count extends StatelessWidget {
  const _Count({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      children: [
        Text('$value', style: Theme.of(context).textTheme.titleMedium),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            maxLines: 1,
            style: const TextStyle(color: AppTheme.muted, fontSize: 12),
          ),
        ),
      ],
    ),
  );
}
