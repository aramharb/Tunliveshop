import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/orders/presentation/order_providers.dart';
import 'package:souk_live/features/orders/presentation/order_widgets.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// One order, for its buyer (scope 3.10) or its seller (scope 2.15): status,
/// products, amounts and delivery. The buyer confirms an open order here;
/// the seller confirms a sent one, or cancels with a reason.
class OrderDetailsScreen extends ConsumerWidget {
  const OrderDetailsScreen({required this.orderId, super.key});

  final String orderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final summary = ref.watch(orderProvider(orderId)).value;
    final me = ref.watch(currentUserProvider).value?.id;
    if (summary == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final order = summary.order;
    final asSeller = order.sellerId == me;
    final delivery = order.delivery;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.orderTitle(formatOrderNumber(order.number))),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Chip(
            key: const Key('orderDetailsStatus'),
            label: Text(orderStatusLabel(l10n, order.status)),
          ),
          if (summary.confirmBy case final by?)
            Text(
              l10n.orderConfirmBy(DateFormat('dd/MM HH:mm').format(by)),
              key: const Key('orderConfirmBy'),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          if (order.cancelReason case final reason?)
            Text(l10n.orderCancelReason(reason)),
          const SizedBox(height: 8),
          Text(
            asSeller
                ? l10n.orderBuyer(summary.buyerName)
                : l10n.orderSeller(summary.sellerName),
          ),
          Text(l10n.orderFromLive(summary.liveTitle)),
          const SizedBox(height: 8),
          OrderLines(order: summary),
          if (delivery != null) ...[
            const Divider(),
            ListTile(
              key: const Key('orderDeliveryAddress'),
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.location_on_outlined),
              title: Text(delivery.recipientName),
              subtitle: Text(
                [
                  '${delivery.street}, ${delivery.delegation}, '
                      '${delivery.governorate.label}',
                  [delivery.phone, ?delivery.secondPhone].join(' · '),
                  ?delivery.instructions,
                ].join('\n'),
              ),
            ),
          ],
          const SizedBox(height: 16),
          if (!asSeller && order.status == OrderStatus.open)
            FilledButton(
              key: const Key('goCheckout'),
              onPressed: () =>
                  unawaited(context.push(AppRoutes.checkoutFor(order.id))),
              child: Text(l10n.orderGoCheckout),
            ),
          if (asSeller && order.status == OrderStatus.awaitingSeller) ...[
            if (delivery != null) Text(l10n.orderCallBuyer(delivery.phone)),
            const SizedBox(height: 8),
            FilledButton(
              key: const Key('sellerConfirm'),
              onPressed: () => unawaited(_confirm(context, ref, me!)),
              child: Text(l10n.sellerConfirmOrder),
            ),
          ],
          if (asSeller && order.isActive)
            TextButton(
              key: const Key('sellerCancel'),
              onPressed: () => unawaited(_cancel(context, ref, me!)),
              child: Text(l10n.sellerCancelOrder),
            ),
        ],
      ),
    );
  }

  Future<void> _confirm(
    BuildContext context,
    WidgetRef ref,
    String sellerId,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final result = await ref
        .read(orderRepositoryProvider)
        .confirmOrder(orderId: orderId, sellerId: sellerId);
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          Ok() => l10n.orderConfirmedDone,
          Err(:final failure) => failureText(l10n, failure),
        }),
      ),
    );
  }

  Future<void> _cancel(
    BuildContext context,
    WidgetRef ref,
    String sellerId,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => const _CancelDialog(),
    );
    if (reason == null) return;
    final result = await ref
        .read(orderRepositoryProvider)
        .cancelOrder(orderId: orderId, sellerId: sellerId, reason: reason);
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          Ok() => l10n.orderCancelledDone,
          Err(:final failure) => failureText(l10n, failure),
        }),
      ),
    );
  }
}

class _CancelDialog extends StatefulWidget {
  const _CancelDialog();

  @override
  State<_CancelDialog> createState() => _CancelDialogState();
}

class _CancelDialogState extends State<_CancelDialog> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.sellerCancelTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(l10n.sellerCancelNote),
          TextField(
            key: const Key('cancelReason'),
            controller: _reason,
            maxLength: 300,
            decoration: InputDecoration(hintText: l10n.sellerCancelHint),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          key: const Key('cancelSubmit'),
          onPressed: validCancelReason(_reason.text) == null
              ? null
              : () => Navigator.of(context).pop(_reason.text),
          child: Text(l10n.sellerCancelSubmit),
        ),
      ],
    );
  }
}
