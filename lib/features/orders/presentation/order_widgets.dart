import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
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
          builder: (_) => LiveOrderSheet(liveId: liveId),
        ),
      ),
    );
  }
}

/// The buyer's order in one live: lines, status and the way to checkout.
class LiveOrderSheet extends ConsumerWidget {
  const LiveOrderSheet({required this.liveId, super.key});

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
  const OrderLines({required this.order, this.onCancelLine, super.key});

  final OrderSummary order;

  /// When set, each line gets a button to take it out (seller, P2-02).
  final void Function(OrderLine line)? onCancelLine;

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
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(formatMillimes(line.priceMillimes)),
                if (onCancelLine case final cancel?)
                  IconButton(
                    key: Key('cancelLine-${line.purchaseId}'),
                    tooltip: l10n.cancelLine,
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: () => cancel(line),
                  ),
              ],
            ),
          ),
        const Divider(),
        _AmountRow(
          label: l10n.orderSubtotal,
          amount: order.subtotalMillimes,
          amountKey: const Key('orderSubtotal'),
        ),
        if (order.order.couponCode case final code?
            when order.discountMillimes > 0)
          _AmountRow(
            label: l10n.orderDiscount(code),
            amount: -order.discountMillimes,
            amountKey: const Key('orderDiscount'),
          ),
        if (order.order.deliveryFeeMillimes case final fee?) ...[
          _AmountRow(
            label: switch (order.packageLeadNumber) {
              final n? => l10n.orderDeliveryInPackage(formatOrderNumber(n)),
              null => l10n.orderDelivery,
            },
            amount: fee,
          ),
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

/// The live an order comes from, or that it was made outside one.
String orderLiveTitle(AppLocalizations l10n, OrderSummary o) =>
    o.order.liveId == null ? l10n.ordersOutsideLive : o.liveTitle;

/// Arabizi label for an order status.
String orderStatusLabel(AppLocalizations l10n, OrderStatus status) =>
    switch (status) {
      OrderStatus.open => l10n.orderStatusOpen,
      OrderStatus.awaitingSeller => l10n.orderStatusAwaitingSeller,
      OrderStatus.confirmed => l10n.orderStatusConfirmed,
      OrderStatus.expired => l10n.orderStatusExpired,
      OrderStatus.cancelled => l10n.orderStatusCancelled,
      OrderStatus.preparing => l10n.orderStatusPreparing,
      OrderStatus.ready => l10n.orderStatusReady,
      OrderStatus.shipped => l10n.orderStatusShipped,
      OrderStatus.outForDelivery => l10n.orderStatusOutForDelivery,
      OrderStatus.delivered => l10n.orderStatusDelivered,
      OrderStatus.completed => l10n.orderStatusCompleted,
      OrderStatus.deliveryFailed => l10n.orderStatusDeliveryFailed,
      OrderStatus.refused => l10n.orderStatusRefused,
      OrderStatus.returning => l10n.orderStatusReturning,
      OrderStatus.returned => l10n.orderStatusReturned,
    };

/// The seller's button for moving an order to [to].
String orderStepLabel(AppLocalizations l10n, OrderStatus to) => switch (to) {
  OrderStatus.preparing => l10n.stepPreparing,
  OrderStatus.ready => l10n.stepReady,
  OrderStatus.shipped => l10n.stepShipped,
  OrderStatus.outForDelivery => l10n.stepOutForDelivery,
  OrderStatus.delivered => l10n.stepDelivered,
  OrderStatus.deliveryFailed => l10n.stepDeliveryFailed,
  OrderStatus.refused => l10n.stepRefused,
  OrderStatus.returning => l10n.stepReturning,
  OrderStatus.returned => l10n.stepReturned,
  _ => orderStatusLabel(l10n, to),
};

/// Where the cash stands, in one line; null before the order is confirmed.
String? orderCashLine(AppLocalizations l10n, OrderSummary summary) {
  final order = summary.order;
  return switch (order.cashStatus) {
    CashStatus.none => null,
    CashStatus.expected => l10n.cashExpected(
      formatMillimes(summary.totalMillimes),
    ),
    CashStatus.notCollected => l10n.cashNotCollected,
    CashStatus.collected => [
      switch (order.cashCollectedBy) {
        CashCollector.seller => l10n.cashCollectedBySeller(
          formatMillimes(order.cashCollectedMillimes ?? 0),
        ),
        _ => l10n.cashCollectedByCourier(
          formatMillimes(order.cashCollectedMillimes ?? 0),
        ),
      },
      switch (order.settlementStatus) {
        SettlementStatus.awaiting => l10n.settlementAwaiting,
        SettlementStatus.settled => l10n.settlementSettled,
        SettlementStatus.none => '',
      },
    ].where((s) => s.isNotEmpty).join('\n'),
  };
}

/// The delivery path of [summary] step by step (P2-05), with when each step
/// was reached. Nothing for an order that left the path (cancelled,
/// refused, returned…), whose status says it all.
class OrderTracker extends StatelessWidget {
  const OrderTracker({required this.summary, super.key});

  final OrderSummary summary;

  @override
  Widget build(BuildContext context) {
    final track = orderTrack(summary.order.status);
    if (track == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final reached = <OrderStatus, DateTime>{
      for (final e in summary.events) e.status: e.at,
    };
    final dates = DateFormat('dd/MM HH:mm');
    return Column(
      key: const Key('orderTracker'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (step, state) in track)
          Semantics(
            key: Key('track-${step.name}'),
            container: true,
            label: '${orderStatusLabel(l10n, step)}: ${state.name}',
            excludeSemantics: true,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Row(
                children: [
                  Icon(
                    switch (state) {
                      TrackState.done => Icons.check_circle,
                      TrackState.current => Icons.radio_button_checked,
                      TrackState.problem => Icons.error,
                      TrackState.todo => Icons.radio_button_unchecked,
                    },
                    size: 20,
                    color: switch (state) {
                      TrackState.done || TrackState.current => colors.primary,
                      TrackState.problem => colors.error,
                      TrackState.todo => colors.outline,
                    },
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      state == TrackState.problem
                          ? orderStatusLabel(l10n, OrderStatus.deliveryFailed)
                          : orderStatusLabel(l10n, step),
                      style: TextStyle(
                        fontWeight:
                            state == TrackState.current ||
                                state == TrackState.problem
                            ? FontWeight.bold
                            : null,
                        color: state == TrackState.todo
                            ? colors.onSurfaceVariant
                            : null,
                      ),
                    ),
                  ),
                  if (state != TrackState.todo && reached[step] != null)
                    Text(
                      dates.format(reached[step]!),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// A dot on an order whose status changed since its reader last opened it.
class OrderUpdateDot extends StatelessWidget {
  const OrderUpdateDot({required this.orderId, super.key});

  final String orderId;

  @override
  Widget build(BuildContext context) => Semantics(
    key: Key('orderUpdate-$orderId'),
    label: AppLocalizations.of(context).orderUpdated,
    child: Badge(
      smallSize: 10,
      backgroundColor: Theme.of(context).colorScheme.primary,
    ),
  );
}
