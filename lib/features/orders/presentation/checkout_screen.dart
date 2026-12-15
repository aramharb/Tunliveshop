import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/orders/presentation/order_providers.dart';
import 'package:souk_live/features/orders/presentation/order_widgets.dart';
import 'package:souk_live/features/profile/domain/delivery_address.dart';
import 'package:souk_live/features/profile/presentation/profile_providers.dart';
import 'package:souk_live/features/shop/domain/shop.dart';
import 'package:souk_live/features/shop/presentation/shop_providers.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Cash-on-delivery checkout (scope 3.9): pick a saved address, see the
/// delivery fee and the cash total, confirm. No card, no wallet.
class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({required this.orderId, super.key});

  final String orderId;

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  String? _addressId;
  bool _sending = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final order = ref.watch(orderProvider(widget.orderId)).value;
    final addresses = ref.watch(myAddressesProvider).value ?? const [];
    final chosen = _chosen(addresses);
    final shop = order == null
        ? null
        : ref.watch(shopProvider(order.order.sellerId)).value;
    final fee = chosen == null || order == null
        ? null
        : checkoutFee(
            shop ?? Shop(sellerId: order.order.sellerId, name: ''),
            chosen.governorate,
            order.subtotalMillimes,
          );
    return Scaffold(
      appBar: AppBar(title: Text(l10n.checkoutTitle)),
      body: order == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  l10n.orderTitle(formatOrderNumber(order.order.number)),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                OrderLines(order: order),
                const SizedBox(height: 16),
                Text(
                  l10n.checkoutAddress,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                RadioGroup<String>(
                  groupValue: chosen?.id,
                  onChanged: (id) => setState(() => _addressId = id),
                  child: Column(
                    children: [
                      for (final a in addresses)
                        RadioListTile<String>(
                          key: Key('address-${a.id}'),
                          value: a.id,
                          contentPadding: EdgeInsets.zero,
                          title: Text(a.recipientName),
                          subtitle: Text(
                            '${a.street}, ${a.delegation}, '
                            '${a.governorate.label}\n${a.phone}',
                          ),
                        ),
                    ],
                  ),
                ),
                TextButton.icon(
                  key: const Key('checkoutAddAddress'),
                  icon: const Icon(Icons.add_location_alt_outlined),
                  label: Text(l10n.checkoutAddAddress),
                  onPressed: () => unawaited(
                    context.push(AppRoutes.checkoutAddressFor(widget.orderId)),
                  ),
                ),
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.local_shipping_outlined),
                  title: Text(l10n.checkoutDeliveryOption),
                  trailing: Text(
                    fee == null ? '—' : formatMillimes(fee),
                    key: const Key('checkoutFee'),
                  ),
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.checkoutCashTotal,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                    Text(
                      formatMillimes(
                        codTotal(order.subtotalMillimes, fee ?? 0),
                      ),
                      key: const Key('checkoutTotal'),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(l10n.checkoutCashNote),
                const SizedBox(height: 16),
                FilledButton(
                  key: const Key('confirmOrder'),
                  onPressed:
                      chosen == null ||
                          _sending ||
                          order.order.status != OrderStatus.open
                      ? null
                      : () => unawaited(_confirm(chosen)),
                  child: Text(l10n.checkoutConfirm),
                ),
              ],
            ),
    );
  }

  DeliveryAddress? _chosen(List<DeliveryAddress> addresses) {
    if (addresses.isEmpty) return null;
    return addresses.where((a) => a.id == _addressId).firstOrNull ??
        addresses.where((a) => a.isDefault).firstOrNull ??
        addresses.first;
  }

  Future<void> _confirm(DeliveryAddress address) async {
    final buyerId = ref.read(currentUserProvider).value?.id;
    if (buyerId == null) return;
    setState(() => _sending = true);
    final result = await ref
        .read(orderRepositoryProvider)
        .checkout(
          orderId: widget.orderId,
          buyerId: buyerId,
          addressId: address.id,
        );
    if (!mounted) return;
    setState(() => _sending = false);
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    switch (result) {
      case Ok():
        messenger.showSnackBar(SnackBar(content: Text(l10n.checkoutSent)));
        context.pop();
      case Err(:final failure):
        messenger.showSnackBar(
          SnackBar(content: Text(failureText(l10n, failure))),
        );
    }
  }
}
