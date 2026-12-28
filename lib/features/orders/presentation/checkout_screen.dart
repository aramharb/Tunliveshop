import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/messages/presentation/order_confirmation_message.dart';
import 'package:souk_live/features/messages/presentation/thread_screen.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/orders/domain/order_package.dart';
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

  /// The discount code typed by the buyer (P3-07), the one that applies and
  /// what it takes off, or why it does not apply.
  final _couponText = TextEditingController();
  bool _couponPrefilled = false;
  String? _coupon;
  int _discount = 0;
  String? _couponError;

  @override
  void dispose() {
    _couponText.dispose();
    super.dispose();
  }

  Future<void> _applyCoupon() async {
    final buyerId = ref.read(currentUserProvider).value?.id;
    final code = _couponText.text.trim();
    if (buyerId == null || code.isEmpty) return;
    final l10n = AppLocalizations.of(context);
    final result = await ref
        .read(couponRepositoryProvider)
        .preview(buyerId: buyerId, orderId: widget.orderId, code: code);
    if (!mounted) return;
    setState(() {
      switch (result) {
        case Ok(:final value):
          _coupon = code.toUpperCase();
          _discount = value;
          _couponError = null;
        case Err(:final failure):
          _coupon = null;
          _discount = 0;
          _couponError = failureText(l10n, failure);
      }
    });
  }

  void _removeCoupon() => setState(() {
    _coupon = null;
    _discount = 0;
    _couponError = null;
    _couponText.clear();
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final order = ref.watch(orderProvider(widget.orderId)).value;
    final addresses = ref.watch(myAddressesProvider).value ?? const [];
    final chosen = _chosen(addresses);
    final shop = order == null
        ? null
        : ref.watch(shopProvider(order.order.sellerId)).value;
    // A code from an earlier checkout of this order is offered again.
    if (!_couponPrefilled && order != null) {
      _couponPrefilled = true;
      if (order.order.couponCode case final code?) {
        _couponText.text = code;
        unawaited(Future.microtask(_applyCoupon));
      }
    }
    // Joins the package of an order to the same address (P4-05).
    final lead = chosen == null || order == null
        ? null
        : packageLeadFor(order.order, OrderDelivery.fromAddress(chosen), [
            for (final o in ref.watch(buyerOrdersProvider).value ?? const [])
              o.order,
          ]);
    final fee = chosen == null || order == null
        ? null
        : lead != null
        ? 0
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
              padding: const EdgeInsets.all(AppSpacing.page),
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
                AppSpacing.fieldGap,
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        key: const Key('checkoutCoupon'),
                        controller: _couponText,
                        enabled: _coupon == null,
                        textCapitalization: TextCapitalization.characters,
                        decoration: InputDecoration(
                          labelText: l10n.checkoutCouponLabel,
                          prefixIcon: const Icon(Icons.local_offer_outlined),
                          errorText: _couponError,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (_coupon == null)
                      TextButton(
                        key: const Key('checkoutCouponApply'),
                        onPressed: () => unawaited(_applyCoupon()),
                        child: Text(l10n.checkoutCouponApply),
                      )
                    else
                      IconButton(
                        key: const Key('checkoutCouponRemove'),
                        tooltip: l10n.checkoutCouponRemove,
                        icon: const Icon(Icons.close),
                        onPressed: _removeCoupon,
                      ),
                  ],
                ),
                if (_coupon case final code?)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.discount_outlined),
                    title: Text(l10n.orderDiscount(code)),
                    trailing: Text(
                      formatMillimes(-_discount),
                      key: const Key('checkoutDiscount'),
                    ),
                  ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.local_shipping_outlined),
                  title: Text(l10n.checkoutDeliveryOption),
                  trailing: Text(
                    fee == null ? '—' : formatMillimes(fee),
                    key: const Key('checkoutFee'),
                  ),
                  subtitle: lead == null
                      ? null
                      : Text(
                          l10n.checkoutJoinsPackage(
                            formatOrderNumber(lead.number),
                          ),
                          key: const Key('checkoutPackage'),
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
                        codTotal(
                          order.subtotalMillimes,
                          fee ?? 0,
                          discountMillimes: _discount,
                        ),
                      ),
                      key: const Key('checkoutTotal'),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(l10n.checkoutCashNote),
                AppSpacing.actionGap,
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
          couponCode: _coupon,
        );
    if (!mounted) return;
    setState(() => _sending = false);
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    switch (result) {
      case Ok(:final value):
        // The first message goes with the confirmation: who, where, which
        // phone, which pieces at which price.
        final sent = await sendOrderConfirmationMessage(ref, l10n, value);
        if (!mounted) return;
        final talk = await showOrderSentSheet(context, toldSeller: sent is Ok);
        if (!mounted) return;
        if (talk) {
          await showThreadSheet(
            context,
            otherId: value.order.sellerId,
            orderId: value.order.id,
          );
          if (!mounted) return;
        } else if (sent is! Ok) {
          messenger.showSnackBar(SnackBar(content: Text(l10n.checkoutSent)));
        }
        context.pop();
      case Err(:final failure):
        messenger.showSnackBar(
          SnackBar(content: Text(failureText(l10n, failure))),
        );
    }
  }
}

/// Shown once the order is sent: it went to the seller with the buyer's
/// details, and the buyer can talk to the seller now. True when the buyer
/// chose to talk.
Future<bool> showOrderSentSheet(
  BuildContext context, {
  required bool toldSeller,
}) async {
  final talk = await showModalBottomSheet<bool>(
    context: context,
    useSafeArea: true,
    // As tall as its text needs, not capped at 9/16 of the screen.
    isScrollControlled: true,
    builder: (context) => _OrderSentSheet(toldSeller: toldSeller),
  );
  return talk ?? false;
}

class _OrderSentSheet extends StatelessWidget {
  const _OrderSentSheet({required this.toldSeller});

  final bool toldSeller;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return Padding(
      key: const Key('orderSentSheet'),
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.check_circle_outline, size: 48),
          const SizedBox(height: 12),
          Text(
            l10n.orderSentTitle,
            style: text.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            toldSeller ? l10n.orderSentBody : l10n.checkoutSent,
            style: text.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            key: const Key('talkToSeller'),
            icon: const Icon(Icons.chat_bubble_outline),
            label: Text(l10n.talkToSeller),
            onPressed: () => Navigator.of(context).pop(true),
          ),
          TextButton(
            key: const Key('orderSentDone'),
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.orderSentLater),
          ),
        ],
      ),
    );
  }
}
