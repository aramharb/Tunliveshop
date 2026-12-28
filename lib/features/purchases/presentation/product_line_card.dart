import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/messages/presentation/thread_screen.dart';
import 'package:souk_live/features/purchases/domain/buy_now.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Groups purchases by product, keeping the order products were first bought.
Map<String, List<Purchase>> purchasesByProduct(List<Purchase> purchases) {
  final byItem = <String, List<Purchase>>{};
  for (final p in purchases) {
    (byItem[p.itemId] ??= []).add(p);
  }
  return byItem;
}

/// One product and the buyers who pressed Buy, in order (scope 18.1). The
/// seller passes a buyer who does not confirm to the next one in one tap
/// (FE-19).
class ProductLineCard extends ConsumerWidget {
  const ProductLineCard({
    required this.itemId,
    required this.line,
    this.sideMargin = 12,
    super.key,
  });

  final String itemId;
  final List<Purchase> line;

  /// Space at both sides of the card; a page passes its own side margin.
  final double sideMargin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final item = ref.watch(itemProvider(itemId)).value;
    final buyers = buyersInLine(line);
    return Card(
      margin: EdgeInsets.symmetric(horizontal: sideMargin, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                item == null
                    ? ''
                    : '${formatProductCode(item.code)} · ${item.title} · '
                          '${formatMillimes(item.priceMillimes)}',
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            for (final p in buyers) _BuyerRow(purchase: p, l10n: l10n),
          ],
        ),
      ),
    );
  }
}

class _BuyerRow extends ConsumerWidget {
  const _BuyerRow({required this.purchase, required this.l10n});

  final Purchase purchase;
  final AppLocalizations l10n;

  Future<void> _pass(BuildContext context, WidgetRef ref) async {
    final result = await ref
        .read(purchaseRepositoryProvider)
        .passToNext(purchaseId: purchase.id, sellerId: purchase.sellerId);
    if (!context.mounted) return;
    final text = switch (result) {
      Ok() => l10n.passedToNext,
      Err(:final failure) => failureText(l10n, failure),
    };
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final name = ref.watch(userNameProvider(purchase.buyerId));
    final reserved = purchase.status == PurchaseStatus.reserved;
    return ListTile(
      key: Key('buyer-${purchase.id}'),
      dense: true,
      title: Text(l10n.buyerPosition(purchase.position, name)),
      subtitle: Text(purchaseStatusLabel(l10n, purchase.status)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Write to this buyer about the product, held or in line.
          IconButton(
            key: Key('chatBuyer-${purchase.id}'),
            tooltip: l10n.chatWithBuyer,
            icon: const Icon(Icons.chat_bubble_outline),
            onPressed: () => unawaited(
              showThreadSheet(
                context,
                otherId: purchase.buyerId,
                itemId: purchase.itemId,
              ),
            ),
          ),
          if (reserved)
            // A long label wraps instead of pushing the name off the row.
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 160),
              child: TextButton(
                key: Key('pass-${purchase.id}'),
                onPressed: () => unawaited(_pass(context, ref)),
                child: Tooltip(
                  message: l10n.passToNextTooltip,
                  child: Text(l10n.passToNext, textAlign: TextAlign.center),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
