import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/discovery/domain/product_feed.dart';
import 'package:souk_live/features/discovery/presentation/market_view_model.dart';
import 'package:souk_live/features/discovery/presentation/rotating_product_photo.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// A product of the Accueil: a square photo, then one line with the title
/// and the price. Only the title is shortened, never the price.
class MarketProductCard extends ConsumerWidget {
  const MarketProductCard({
    required this.product,
    required this.width,
    required this.index,
    this.keyPrefix = 'product',
    super.key,
  });

  final FeedProduct product;
  final double width;

  /// Place in the grid; it sets when the photo changes.
  final int index;

  /// Start of the keys of the card and its price, so that a product shown
  /// both in "Lik inti" and in the grid has keys of its own in each.
  final String keyPrefix;

  static const double _side = 8;
  static const double _separator = 16;
  static const TextStyle _style = TextStyle(
    fontSize: 15,
    height: 1.3,
    fontWeight: FontWeight.w700,
  );

  /// Height of a card of [width]: the square photo and the line under it.
  static double heightFor(BuildContext context, double width) =>
      width +
      MediaQuery.textScalerOf(context).scale(_style.fontSize!) *
          _style.height! +
      2 * _side +
      2;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final badge = feedBadge(
      product,
      now: ref.watch(appClockProvider)(),
      buyerGovernorate: ref.watch(buyerGovernorateProvider),
    );
    return InkWell(
      key: Key('$keyPrefix-${product.id}'),
      onTap: () => unawaited(context.push(AppRoutes.productFor(product.id))),
      child: Column(
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                RotatingProductPhoto(
                  urls: product.photoUrls,
                  width: width,
                  index: index,
                ),
                if (badge != null)
                  PositionedDirectional(
                    top: _side,
                    start: _side,
                    end: _side,
                    child: Align(
                      alignment: AlignmentDirectional.topStart,
                      child: _Badge(
                        text: switch (badge) {
                          FeedBadge.fresh => l10n.marketBadgeNew,
                          FeedBadge.nearby => l10n.marketBadgeNearby,
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(_side),
            child: Row(
              children: [
                Flexible(
                  child: Text(
                    product.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: _style,
                  ),
                ),
                const SizedBox(
                  width: _separator,
                  child: Text('·', textAlign: TextAlign.center, style: _style),
                ),
                // A very long price gets smaller instead of being cut.
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: width - 2 * _side - _separator,
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      buyerPriceLabel(
                        l10n,
                        product.sellingMethod,
                        product.priceMillimes,
                      ),
                      key: Key('${keyPrefix}Price-${product.id}'),
                      maxLines: 1,
                      // "Men" follows the language, a bare price does not.
                      textDirection: switch (product.sellingMethod) {
                        SellingMethod.fixedPrice => TextDirection.ltr,
                        SellingMethod.auction => null,
                      },
                      style: _style,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(6),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(
          color: Colors.black,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    ),
  );
}
