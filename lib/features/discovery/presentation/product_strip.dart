import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/core/ui/product_ticket.dart';
import 'package:souk_live/features/discovery/presentation/discovery_view_model.dart';
import 'package:souk_live/features/discovery/presentation/product_photo.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/shop/presentation/buyer_ticket_footer.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Products that match the search, above the lives; more load on scroll.
/// Hidden when there is no search or nothing on sale matches it.
class ProductStrip extends ConsumerWidget {
  const ProductStrip({super.key});

  /// The width of one ticket; its height follows its text.
  static const double _ticket = 300;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final (products, loadingMore, failure) = ref.watch(
      discoveryViewModelProvider.select(
        (s) => (
          s.products,
          s.productsLoading && s.productsNextPage != null,
          s.productsFailure,
        ),
      ),
    );
    if (products.isEmpty && failure == null) return const SizedBox.shrink();
    final vm = ref.read(discoveryViewModelProvider.notifier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            8,
            AppSpacing.page,
            8,
          ),
          child: Text(
            l10n.discoveryProducts,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        if (products.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
            child: Row(
              children: [
                Expanded(child: Text(failureText(l10n, failure!))),
                TextButton(
                  key: const Key('retryProducts'),
                  onPressed: () => unawaited(vm.retryProducts()),
                  child: Text(l10n.retry),
                ),
              ],
            ),
          )
        else
          NotificationListener<ScrollNotification>(
            onNotification: (n) {
              if (n.metrics.extentAfter < 200) {
                unawaited(vm.loadMoreProducts());
              }
              return false;
            },
            // Not a lazy list: each ticket has its own height.
            child: SingleChildScrollView(
              key: const Key('productStrip'),
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 10,
                children: [
                  for (final item in products)
                    SizedBox(
                      key: ValueKey(item.id),
                      width: min(
                        _ticket,
                        // The next one shows at the edge of a small phone.
                        MediaQuery.sizeOf(context).width * 0.85,
                      ),
                      child: _ResultTicket(item: item),
                    ),
                  // Only while it loads: off screen it would keep turning.
                  if (loadingMore)
                    const SizedBox(
                      width: 48,
                      height: 96,
                      child: Center(child: CircularProgressIndicator()),
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// A result as a ticket (scope 18.8); a tap opens the product page.
class _ResultTicket extends StatelessWidget {
  const _ResultTicket({required this.item});

  final SellerItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ProductTicket(
      key: Key('product-${item.id}'),
      margin: const EdgeInsets.symmetric(vertical: 6),
      onTap: () => unawaited(context.push(AppRoutes.productFor(item.id))),
      photo: (side) =>
          ProductPhoto(url: item.photoUrls.firstOrNull, width: side),
      code: item.code,
      title: item.title,
      price: buyerPriceLabel(l10n, item.sellingMethod, item.priceMillimes),
      flags: [
        if (item.sellingMethod == SellingMethod.auction)
          TicketFlag(sellingMethodLabel(l10n, item.sellingMethod)),
      ],
      details: [
        if (item.category.isNotEmpty) categoryLabel(l10n, item.category),
        if (item.size case final size?) '${l10n.itemSize}: $size',
        if (item.color case final color?) '${l10n.itemColor}: $color',
        if (item.condition case final condition?)
          conditionLabel(l10n, condition),
      ],
      description: item.description,
      footer: BuyerTicketFooter(
        itemId: item.id,
        sellerId: item.sellerId,
        method: item.sellingMethod,
      ),
    );
  }
}
