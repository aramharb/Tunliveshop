import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/money.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/profile/domain/delivery_address.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

// The parts shared by the checkout of an order and of one product bought
// outside a live (ADR 0021).

/// The address picked, else the default one, else the first.
DeliveryAddress? chosenAddress(List<DeliveryAddress> addresses, String? id) =>
    addresses.where((a) => a.id == id).firstOrNull ??
    addresses.where((a) => a.isDefault).firstOrNull ??
    addresses.firstOrNull;

/// Where to deliver: one of the buyer's saved addresses, or a new one.
class CheckoutAddressPicker extends StatelessWidget {
  const CheckoutAddressPicker({
    required this.addresses,
    required this.chosen,
    required this.onChanged,
    required this.onAdd,
    super.key,
  });

  final List<DeliveryAddress> addresses;
  final DeliveryAddress? chosen;
  final ValueChanged<String?> onChanged;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.checkoutAddress,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        RadioGroup<String>(
          groupValue: chosen?.id,
          onChanged: onChanged,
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
          onPressed: onAdd,
        ),
      ],
    );
  }
}

/// The discount code (P3-07): typed and applied, or the one that applies
/// with what it takes off.
class CheckoutCouponField extends StatelessWidget {
  const CheckoutCouponField({
    required this.controller,
    required this.applied,
    required this.discountMillimes,
    required this.error,
    required this.onApply,
    required this.onRemove,
    super.key,
  });

  final TextEditingController controller;
  final String? applied;
  final int discountMillimes;
  final String? error;
  final VoidCallback onApply;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const Key('checkoutCoupon'),
                controller: controller,
                enabled: applied == null,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: l10n.checkoutCouponLabel,
                  prefixIcon: const Icon(Icons.local_offer_outlined),
                  errorText: error,
                ),
              ),
            ),
            const SizedBox(width: 8),
            if (applied == null)
              TextButton(
                key: const Key('checkoutCouponApply'),
                onPressed: onApply,
                child: Text(l10n.checkoutCouponApply),
              )
            else
              IconButton(
                key: const Key('checkoutCouponRemove'),
                tooltip: l10n.checkoutCouponRemove,
                icon: const Icon(Icons.close),
                onPressed: onRemove,
              ),
          ],
        ),
        if (applied case final code?)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.discount_outlined),
            title: Text(l10n.orderDiscount(code)),
            trailing: Text(
              formatMillimes(-discountMillimes),
              key: const Key('checkoutDiscount'),
            ),
          ),
      ],
    );
  }
}

/// The delivery fee and the cash to pay on delivery. [feeMillimes] is null
/// until an address is chosen; [packageLead] is the order whose package this
/// one joins (P4-05).
class CheckoutTotals extends StatelessWidget {
  const CheckoutTotals({
    required this.subtotalMillimes,
    required this.discountMillimes,
    required this.feeMillimes,
    required this.packageLead,
    super.key,
  });

  final int subtotalMillimes;
  final int discountMillimes;
  final int? feeMillimes;
  final Order? packageLead;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    const bold = TextStyle(fontWeight: FontWeight.bold);
    final fee = feeMillimes;
    final lead = packageLead;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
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
                  l10n.checkoutJoinsPackage(formatOrderNumber(lead.number)),
                  key: const Key('checkoutPackage'),
                ),
        ),
        Row(
          children: [
            Expanded(child: Text(l10n.checkoutCashTotal, style: bold)),
            Text(
              formatMillimes(
                codTotal(
                  subtotalMillimes,
                  fee ?? 0,
                  discountMillimes: discountMillimes,
                ),
              ),
              key: const Key('checkoutTotal'),
              style: bold,
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(l10n.checkoutCashNote),
      ],
    );
  }
}
