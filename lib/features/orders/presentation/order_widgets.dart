import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/router.dart';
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
            Text(
              '${l10n.orderOneParcel} · ${orderStatusLabel(l10n, order.order.status)}',
              key: const Key('orderStatus'),
            ),
            const SizedBox(height: 8),
            Flexible(
              child: SingleChildScrollView(child: OrderLines(order: order)),
            ),
            if (order.order.status == OrderStatus.open) ...[
              const SizedBox(height: 12),
              FilledButton(
                key: const Key('goCheckout'),
                onPressed: () {
                  final router = GoRouter.of(context);
                  Navigator.of(context).pop();
                  unawaited(router.push(AppRoutes.checkoutFor(order.order.id)));
                },
                child: Text(l10n.orderGoCheckout),
              ),
            ],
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
        _AmountRow(
          label: l10n.orderSubtotal,
          amount: order.subtotalMillimes,
          amountKey: const Key('orderSubtotal'),
        ),
        if (order.order.deliveryFeeMillimes case final fee?) ...[
          _AmountRow(label: l10n.orderDelivery, amount: fee),
          _AmountRow(
            label: l10n.orderCashTotal,
            amount: order.totalMillimes,
            amountKey: const Key('orderTotal'),
          ),
        ],
      ],
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({required this.label, required this.amount, this.amountKey});

  final String label;
  final int amount;
  final Key? amountKey;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Text(label)),
      Text(
        formatMillimes(amount),
        key: amountKey,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
    ],
  );
}

/// Arabizi label for an order status.
String orderStatusLabel(AppLocalizations l10n, OrderStatus status) =>
    switch (status) {
      OrderStatus.open => l10n.orderStatusOpen,
      OrderStatus.awaitingSeller => l10n.orderStatusAwaitingSeller,
      OrderStatus.confirmed => l10n.orderStatusConfirmed,
      OrderStatus.expired => l10n.orderStatusExpired,
      OrderStatus.cancelled => l10n.orderStatusCancelled,
    };
