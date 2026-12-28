import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/orders/domain/order_package.dart';
import 'package:souk_live/features/orders/presentation/checkout_widgets.dart';
import 'package:souk_live/features/orders/presentation/direct_refusal.dart';
import 'package:souk_live/features/orders/presentation/order_providers.dart';
import 'package:souk_live/features/profile/presentation/profile_providers.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/shop/domain/shop.dart';
import 'package:souk_live/features/shop/presentation/shop_providers.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// "Echri taw" outside a live (ADR 0021): one piece of [itemId], where to
/// deliver it, product + delivery = total, cash on delivery. Confirming
/// holds the piece and sends the order in one step; nothing is held before.
class DirectCheckoutScreen extends ConsumerStatefulWidget {
  const DirectCheckoutScreen({required this.itemId, super.key});

  final String itemId;

  @override
  ConsumerState<DirectCheckoutScreen> createState() =>
      _DirectCheckoutScreenState();
}

class _DirectCheckoutScreenState extends ConsumerState<DirectCheckoutScreen> {
  /// Made once when the page opens: a double tap, or trying again after a
  /// lost answer, is the same purchase.
  final String _purchaseId = const Uuid().v4();
  final _couponText = TextEditingController();
  String? _addressId;
  bool _sending = false;
  bool _priceChanged = false;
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
        .previewDirect(buyerId: buyerId, itemId: widget.itemId, code: code);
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

  Future<void> _confirm({
    required SellerItem item,
    required String addressId,
    required int totalMillimes,
  }) async {
    final buyerId = ref.read(currentUserProvider).value?.id;
    if (buyerId == null || _sending) return;
    setState(() => _sending = true);
    final result = await ref
        .read(orderRepositoryProvider)
        .buyDirect(
          purchaseId: _purchaseId,
          buyerId: buyerId,
          itemId: item.id,
          addressId: addressId,
          expectedPriceMillimes: item.priceMillimes,
          expectedTotalMillimes: totalMillimes,
          couponCode: _coupon,
        );
    if (!mounted) return;
    switch (result) {
      case Ok(:final value):
        // The product page behind shows one piece less.
        ref.invalidate(itemProvider(item.id));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).checkoutSent)),
        );
        context.pushReplacement(AppRoutes.orderFor(value.order.id));
      case Err(failure: RuleFailure(code: RuleCode.priceChanged)):
        await _reload(item);
      case Err(:final failure):
        setState(() => _sending = false);
        await showDirectRefusal(
          context,
          ref,
          failure,
          sellerId: item.sellerId,
        );
    }
  }

  /// Reads the price, the fee and the discount again, then shows the new
  /// total for the buyer to confirm.
  Future<void> _reload(SellerItem item) async {
    ref
      ..invalidate(shopProvider(item.sellerId))
      ..invalidate(itemProvider(item.id));
    try {
      await (
        ref.read(shopProvider(item.sellerId).future),
        ref.read(itemProvider(item.id).future),
      ).wait;
      if (mounted && _coupon != null) await _applyCoupon();
      if (mounted) setState(() => _priceChanged = true);
    } on Object {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).networkError)),
        );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final loaded = ref.watch(itemProvider(widget.itemId));
    final item = loaded.value;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.checkoutTitle)),
      body: item != null
          ? _content(l10n, item)
          : loaded.isLoading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(
                  loaded.hasError ? l10n.networkError : l10n.productGone,
                  key: const Key('directGone'),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
    );
  }

  Widget _content(AppLocalizations l10n, SellerItem item) {
    final buyerId = ref.watch(currentUserProvider).value?.id ?? '';
    final addresses = ref.watch(myAddressesProvider).value ?? const [];
    final chosen = chosenAddress(addresses, _addressId);
    // The fee is only known once the shop is loaded: the total sent with the
    // order must be the one the buyer saw.
    final loadedShop = ref.watch(shopProvider(item.sellerId));
    final myOrders = ref.watch(buyerOrdersProvider);
    final ready = loadedShop.hasValue && myOrders.hasValue;
    // Joins the package of an order to the same address (P4-05).
    final lead = chosen == null
        ? null
        : packageLeadFor(
            Order(
              id: '',
              number: 0,
              liveId: null,
              sellerId: item.sellerId,
              buyerId: buyerId,
              createdAt: ref.read(appClockProvider)(),
            ),
            OrderDelivery.fromAddress(chosen),
            [for (final o in myOrders.value ?? const []) o.order],
          );
    final fee = chosen == null || !ready
        ? null
        : lead != null
        ? 0
        : checkoutFee(
            loadedShop.value ?? Shop(sellerId: item.sellerId, name: ''),
            chosen.governorate,
            item.priceMillimes,
          );
    final total = codTotal(
      item.priceMillimes,
      fee ?? 0,
      discountMillimes: _discount,
    );
    return ListView(
      key: const Key('directCheckout'),
      padding: const EdgeInsets.all(AppSpacing.page),
      children: [
        ListTile(
          key: const Key('directItem'),
          contentPadding: EdgeInsets.zero,
          title: Text('${formatProductCode(item.code)} · ${item.title}'),
          trailing: Text(
            formatMillimes(item.priceMillimes),
            key: const Key('directPrice'),
          ),
        ),
        const SizedBox(height: 16),
        CheckoutAddressPicker(
          addresses: addresses,
          chosen: chosen,
          onChanged: (id) => setState(() => _addressId = id),
          onAdd: () => unawaited(
            context.push(AppRoutes.directCheckoutAddressFor(item.id)),
          ),
        ),
        const Divider(),
        AppSpacing.fieldGap,
        CheckoutCouponField(
          controller: _couponText,
          applied: _coupon,
          discountMillimes: _discount,
          error: _couponError,
          onApply: () => unawaited(_applyCoupon()),
          onRemove: _removeCoupon,
        ),
        CheckoutTotals(
          subtotalMillimes: item.priceMillimes,
          discountMillimes: _discount,
          feeMillimes: fee,
          packageLead: lead,
        ),
        if (_priceChanged) ...[
          const SizedBox(height: 12),
          Text(
            l10n.checkoutPriceChanged(formatMillimes(total)),
            key: const Key('directPriceChanged'),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ],
        AppSpacing.actionGap,
        FilledButton(
          key: const Key('confirmDirect'),
          onPressed: chosen == null || fee == null || _sending
              ? null
              : () => unawaited(
                  _confirm(
                    item: item,
                    addressId: chosen.id,
                    totalMillimes: total,
                  ),
                ),
          child: Text(l10n.checkoutConfirm),
        ),
      ],
    );
  }
}
