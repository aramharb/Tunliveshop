import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/money.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/orders/presentation/order_providers.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// The buyer's running order in a live: "3 produits · 65.000 DT". Opens the
/// order's lines. Nothing before the first reservation.
class CurrentOrderChip extends ConsumerWidget {
  const CurrentOrderChip({required this.liveId, super.key});

  final String liveId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(myOrderInLiveProvider(liveId)).value;
    if (order == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return ActionChip(
      key: const Key('currentOrder'),
      avatar: const Icon(Icons.shopping_bag_outlined, size: 18),
      label: Text(
        l10n.orderRunning(
          order.itemCount,
          formatMillimes(order.subtotalMillimes),
        ),
        overflow: TextOverflow.ellipsis,
      ),
      onPressed: () => unawaited(
        showModalBottomSheet<void>(
          context: context,
          showDragHandle: true,
          builder: (_) => _OrderSheet(liveId: liveId),
        ),
      ),
    );
  }
}

class _OrderSheet extends ConsumerWidget {
  const _OrderSheet({required this.liveId});

  final String liveId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final order = ref.watch(myOrderInLiveProvider(liveId)).value;
    if (order == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      key: const Key('orderSheet'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.orderTitle(formatOrderNumber(order.order.number)),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(l10n.orderOneParcel),
            const SizedBox(height: 8),
            OrderLines(order: order),
          ],
        ),
      ),
    );
  }
}

/// The lines of an order and its subtotal.
class OrderLines extends StatelessWidget {
  const OrderLines({required this.order, super.key});

  final OrderSummary order;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final line in order.lines)
          ListTile(
            key: Key('orderLine-${line.purchaseId}'),
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: CircleAvatar(child: Text('#${line.code}')),
            title: Text(line.title, overflow: TextOverflow.ellipsis),
            subtitle: Text(
              line.method == SellingMethod.auction
                  ? l10n.orderLineAuction
                  : l10n.orderLineBuyNow,
            ),
            trailing: Text(formatMillimes(line.priceMillimes)),
          ),
        const Divider(),
        Row(
          children: [
            Expanded(child: Text(l10n.orderSubtotal)),
            Text(
              formatMillimes(order.subtotalMillimes),
              key: const Key('orderSubtotal'),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ],
    );
  }
}
