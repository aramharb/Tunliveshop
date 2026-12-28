import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/theme.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/media/photo_image.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/core/ui/load_failed.dart';
import 'package:souk_live/core/ui/return_listener.dart';
import 'package:souk_live/features/discovery/presentation/product_photo.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/shop/presentation/shop_providers.dart';
import 'package:souk_live/features/social/presentation/social_widgets.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// One product, opened from the Accueil (scope 14). There is no buy button:
/// buying happens in the seller's live.
/// The product is loaded again each time the buyer opens or comes back to it.
class ProductScreen extends ConsumerStatefulWidget {
  const ProductScreen({required this.itemId, super.key});

  final String itemId;

  @override
  ConsumerState<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends ConsumerState<ProductScreen> {
  @override
  void initState() {
    super.initState();
    // Another page under this one may hold an older copy.
    if (ref.read(itemProvider(widget.itemId).exists)) {
      scheduleMicrotask(() {
        if (mounted) _reload();
      });
    }
  }

  void _reload() => ref.invalidate(itemProvider(widget.itemId));

  @override
  Widget build(BuildContext context) {
    final itemId = widget.itemId;
    final l10n = AppLocalizations.of(context);
    final loaded = ref.watch(itemProvider(itemId));
    final item = loaded.value;
    // Drafts, hidden and live-only products are never shown outside a live.
    final shown =
        item != null && item.status == ItemStatus.active && !item.liveOnly;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.productTitle),
        actions: [if (shown) BookmarkButton(itemId: itemId)],
      ),
      body: ReturnListener(
        onReturn: _reload,
        child: shown
            ? _Product(item: item)
            : !loaded.hasValue && loaded.hasError
            ? LoadFailed(
                error: loaded.error,
                busy: loaded.isLoading && !loaded.retrying,
                onRetry: _reload,
              )
            : !loaded.hasValue
            ? const Center(child: CircularProgressIndicator())
            : Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    item?.liveOnly == true && item?.status == ItemStatus.active
                        ? l10n.productOnlyInLive
                        : l10n.productGone,
                    key: const Key('productGone'),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
      ),
    );
  }
}

class _Product extends ConsumerWidget {
  const _Product({required this.item});

  final SellerItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final me = ref.watch(currentUserProvider).value?.id;
    final shop = ref.watch(shopProvider(item.sellerId)).value;
    final String name =
        shop?.name ?? ref.watch(userNameProvider(item.sellerId));
    final logo = photoImage(shop?.logoUrl);
    final place = {?shop?.city, ?shop?.governorate?.label}.join(', ');
    final description = item.description;
    return ListView(
      key: const Key('productPage'),
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        _Photos(urls: item.photoUrls),
        Padding(
          padding: const EdgeInsets.all(AppSpacing.page),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(item.title, style: text.titleLarge),
              const SizedBox(height: 4),
              if (item.sellingMethod == SellingMethod.auction)
                Text(
                  l10n.itemStartPrice,
                  key: const Key('productStartPrice'),
                  style: const TextStyle(color: AppTheme.muted),
                ),
              Text(
                formatMillimes(item.priceMillimes),
                key: const Key('productPrice'),
                textDirection: TextDirection.ltr,
                style: text.titleLarge,
              ),
              if (item.stock <= 0)
                Text(
                  l10n.inventorySoldOut,
                  key: const Key('productSoldOut'),
                  style: const TextStyle(color: AppTheme.live),
                ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (item.size case final size?)
                    Chip(label: Text('${l10n.itemSize}: $size')),
                  if (item.color case final color?)
                    Chip(label: Text('${l10n.itemColor}: $color')),
                  if (item.condition case final condition?)
                    Chip(label: Text(conditionLabel(l10n, condition))),
                ],
              ),
              if (description != null) ...[
                const SizedBox(height: 12),
                Text(description),
              ],
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(Icons.live_tv, size: 20, color: AppTheme.muted),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.productOnlyInLive,
                      style: const TextStyle(color: AppTheme.muted),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        ListTile(
          key: const Key('productShop'),
          leading: CircleAvatar(
            backgroundImage: logo,
            child: logo == null
                ? Text(name.isEmpty ? '?' : name.characters.first)
                : null,
          ),
          title: Text(name),
          subtitle: place.isEmpty ? null : Text(place),
          trailing: const Icon(Icons.chevron_right),
          onTap: () =>
              unawaited(context.push(AppRoutes.shopFor(item.sellerId))),
        ),
        if (me != null && me != item.sellerId)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.page),
            child: OutlinedButton.icon(
              key: const Key('messageSeller'),
              icon: const Icon(Icons.chat_bubble_outline),
              label: Text(l10n.messageSeller),
              onPressed: () => unawaited(
                context.push(
                  AppRoutes.threadWith(item.sellerId, itemId: item.id),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// The photos side by side, one square at a time, with "1/3" when there are
/// several.
class _Photos extends StatefulWidget {
  const _Photos({required this.urls});

  final List<String> urls;

  @override
  State<_Photos> createState() => _PhotosState();
}

class _PhotosState extends State<_Photos> {
  int _page = 0;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      // A square on a phone; not taller than that on a wide screen.
      final height = constraints.maxWidth.clamp(0.0, 480.0);
      final urls = widget.urls;
      return SizedBox(
        height: height,
        child: urls.isEmpty
            ? ProductPhoto(url: null, width: height)
            : Stack(
                children: [
                  PageView(
                    key: const Key('productPhotos'),
                    onPageChanged: (i) => setState(() => _page = i),
                    children: [
                      for (final url in urls)
                        ProductPhoto(url: url, width: constraints.maxWidth),
                    ],
                  ),
                  if (urls.length > 1)
                    PositionedDirectional(
                      bottom: 12,
                      end: 12,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          child: Text(
                            '${_page + 1}/${urls.length}',
                            textDirection: TextDirection.ltr,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
      );
    },
  );
}
