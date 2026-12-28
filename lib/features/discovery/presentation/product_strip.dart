import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/theme.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/media/photo_image.dart';
import 'package:souk_live/core/ui/category_icons.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/discovery/presentation/discovery_view_model.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Products that match the search, above the lives; more load on scroll.
/// Hidden when there is no search or nothing on sale matches it.
class ProductStrip extends ConsumerWidget {
  const ProductStrip({super.key});

  static const double _photo = 112;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final (products, nextPage, failure) = ref.watch(
      discoveryViewModelProvider.select(
        (s) => (s.products, s.productsNextPage, s.productsFailure),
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
          SizedBox(
            // Room for the photo and three lines, at the phone's text size.
            height: _photo + 12 + MediaQuery.textScalerOf(context).scale(66),
            child: NotificationListener<ScrollNotification>(
              onNotification: (n) {
                if (n.metrics.extentAfter < 200) {
                  unawaited(vm.loadMoreProducts());
                }
                return false;
              },
              child: ListView.separated(
                key: const Key('productStrip'),
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.page,
                ),
                itemCount: products.length + (nextPage == null ? 0 : 1),
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (_, i) => i == products.length
                    ? const SizedBox(
                        width: 48,
                        child: Center(child: CircularProgressIndicator()),
                      )
                    : _ProductCard(item: products[i], size: _photo),
              ),
            ),
          ),
      ],
    );
  }
}

/// Photo, name and price; a tap opens the product page.
class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.item, required this.size});

  final SellerItem item;
  final double size;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final photo = item.photoUrls.isEmpty
        ? null
        : photoImage(item.photoUrls.first);
    return InkWell(
      key: Key('product-${item.id}'),
      borderRadius: BorderRadius.circular(10),
      onTap: () => unawaited(context.push(AppRoutes.productFor(item.id))),
      child: SizedBox(
        width: size,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: AppTheme.surface2,
                borderRadius: BorderRadius.circular(10),
                image: photo == null
                    ? null
                    : DecorationImage(image: photo, fit: BoxFit.cover),
              ),
              child: photo == null
                  ? Icon(categoryIcon(item.category), size: 40)
                  : null,
            ),
            const SizedBox(height: 6),
            Text(
              item.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: text.bodySmall,
            ),
            Text(
              buyerPriceLabel(l10n, item.sellingMethod, item.priceMillimes),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: text.labelLarge,
            ),
          ],
        ),
      ),
    );
  }
}
