import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/theme.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/core/ui/product_ticket.dart';
import 'package:souk_live/features/discovery/domain/product_feed.dart';
import 'package:souk_live/features/discovery/presentation/market_view_model.dart';
import 'package:souk_live/features/discovery/presentation/rotating_product_photo.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/social/presentation/social_widgets.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// A product of a shop page as a ticket (owner, 29 Dec 2026): what a buyer
/// needs to choose it, nothing of the seller's own counts. A tap opens the
/// product page; "Echri taw" and the bookmark work from the ticket too.
class ShopProductTicket extends ConsumerWidget {
  const ShopProductTicket({
    required this.product,
    required this.index,
    super.key,
  });

  final FeedProduct product;

  /// Place in the list; it sets when the photo changes.
  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final me = ref.watch(currentUserProvider).value?.id;
    final badge = feedBadge(
      product,
      now: ref.watch(appClockProvider)(),
      buyerGovernorate: ref.watch(buyerGovernorateProvider),
    );
    final auction = product.sellingMethod == SellingMethod.auction;
    void open() => unawaited(context.push(AppRoutes.productFor(product.id)));
    return ProductTicket(
      key: Key('product-${product.id}'),
      onTap: open,
      photo: (side) => RotatingProductPhoto(
        urls: product.photoUrls,
        width: side,
        index: index,
      ),
      code: product.code,
      title: product.title,
      price: buyerPriceLabel(
        l10n,
        product.sellingMethod,
        product.priceMillimes,
      ),
      flags: [
        if (badge != null)
          TicketFlag(switch (badge) {
            FeedBadge.fresh => l10n.marketBadgeNew,
            FeedBadge.nearby => l10n.marketBadgeNearby,
          }),
        if (auction)
          TicketFlag(sellingMethodLabel(l10n, product.sellingMethod)),
      ],
      details: [
        if (product.category case final category? when category.isNotEmpty)
          categoryLabel(l10n, category),
        if (product.size case final size?) '${l10n.itemSize}: $size',
        if (product.color case final color?) '${l10n.itemColor}: $color',
        if (product.condition case final condition?)
          conditionLabel(l10n, condition),
      ],
      description: product.description,
      footer: Row(
        children: [
          Expanded(
            child: auction
                ? Row(
                    children: [
                      const Icon(
                        Icons.live_tv,
                        size: 18,
                        color: AppTheme.muted,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          l10n.productOnlyInLive,
                          style: const TextStyle(color: AppTheme.muted),
                        ),
                      ),
                    ],
                  )
                : me != null && me != product.sellerId
                ? Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FilledButton(
                      key: Key('ticketBuy-${product.id}'),
                      onPressed: () => unawaited(
                        context.push(AppRoutes.directCheckoutFor(product.id)),
                      ),
                      child: Text(l10n.buyNow),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          BookmarkButton(itemId: product.id),
          IconButton(
            key: Key('ticketOpen-${product.id}'),
            tooltip: l10n.productTitle,
            icon: const Icon(Icons.chevron_right),
            onPressed: open,
          ),
        ],
      ),
    );
  }
}
