import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/media/photo_image.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/shop/domain/shop.dart';
import 'package:souk_live/features/shop/presentation/shop_providers.dart';
import 'package:souk_live/features/reviews/presentation/review_widgets.dart';
import 'package:souk_live/features/social/presentation/social_widgets.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Public shop page (scope 2.2, 3.3): cover, logo, description, location,
/// delivery fees, policies, the seller's lives and products.
class ShopScreen extends ConsumerWidget {
  const ShopScreen({required this.sellerId, super.key});

  final String sellerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final shop = ref.watch(shopProvider(sellerId));
    final sellerName = ref.watch(userNameProvider(sellerId));
    final items = (ref.watch(sellerItemsProvider(sellerId)).value ?? [])
        .where(
          (i) => i.status == ItemStatus.active && !i.liveOnly && i.stock > 0,
        )
        .toList();
    final lives = (ref.watch(sellerLivesProvider(sellerId)).value ?? [])
        .where((l) => l.status != LiveStatus.ended)
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(shop.value?.name ?? sellerName),
        actions: [
          ShareLinkButton.shop(
            sellerId: sellerId,
            name: shop.value?.name ?? sellerName,
          ),
        ],
      ),
      body: switch (shop) {
        AsyncLoading() => const Center(child: CircularProgressIndicator()),
        AsyncError() => Center(child: Text(l10n.liveFailed)),
        AsyncData(:final value) => ListView(
          key: const Key('shopPage'),
          children: [
            _Header(shop: value, fallbackName: sellerName),
            if (value != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ShopRatingLine(sellerId: sellerId),
                    FollowButton(sellerId: sellerId),
                    if (ref.watch(currentUserProvider).value?.id case final me?
                        when me != sellerId)
                      OutlinedButton.icon(
                        key: const Key('messageSeller'),
                        icon: const Icon(Icons.chat_bubble_outline),
                        label: Text(l10n.messageSeller),
                        onPressed: () => unawaited(
                          context.push(AppRoutes.threadWith(sellerId)),
                        ),
                      ),
                  ],
                ),
              ),
            if (value != null) _Details(shop: value),
            ListTile(
              title: Text(
                l10n.shopLives,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (lives.isEmpty)
              ListTile(title: Text(l10n.shopNoLives))
            else
              for (final live in lives) _LiveTile(live: live),
            ListTile(
              title: Text(
                l10n.shopProducts,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (items.isEmpty)
              ListTile(title: Text(l10n.shopNoProducts))
            else
              for (final item in items) _ProductTile(item: item),
            ListTile(
              title: Text(
                l10n.reviewsTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            ShopReviews(sellerId: sellerId),
            const SizedBox(height: 24),
          ],
        ),
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.shop, required this.fallbackName});

  final Shop? shop;
  final String fallbackName;

  @override
  Widget build(BuildContext context) {
    final cover = photoImage(shop?.coverUrl);
    final logo = photoImage(shop?.logoUrl);
    final name = shop?.name ?? fallbackName;
    return SizedBox(
      height: 168,
      child: Stack(
        children: [
          Positioned.fill(
            bottom: 40,
            child: cover == null
                ? ColoredBox(
                    color: Theme.of(context).colorScheme.primaryContainer,
                  )
                : Image(image: cover, fit: BoxFit.cover),
          ),
          PositionedDirectional(
            start: 16,
            bottom: 0,
            child: CircleAvatar(
              radius: 40,
              backgroundColor: Theme.of(context).colorScheme.surface,
              child: CircleAvatar(
                radius: 36,
                backgroundImage: logo,
                child: logo == null && name.isNotEmpty
                    ? Text(name.characters.first)
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.shop});

  final Shop shop;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final place = {?shop.city, ?shop.governorate?.label}.join(', ');
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(shop.name, style: Theme.of(context).textTheme.titleLarge),
          // A shop opens only once the owner approved the seller (P2-08).
          Row(
            key: const Key('sellerVerified'),
            children: [
              Icon(
                Icons.verified,
                size: 16,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: 4),
              Text(l10n.sellerVerified),
            ],
          ),
          if (shop.categories.isNotEmpty || shop.conditions.isNotEmpty)
            Wrap(
              spacing: 6,
              children: [
                for (final c in shop.categories)
                  Chip(label: Text(categoryLabel(l10n, c))),
                for (final c in shop.conditions)
                  Chip(
                    key: Key('shopConditionChip-${c.name}'),
                    label: Text(conditionLabel(l10n, c)),
                  ),
              ],
            ),
          if (shop.description != null) Text(shop.description!),
          if (place.isNotEmpty)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.place_outlined),
              title: Text(place),
            ),
          if (shop.contactPhone != null)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.phone_outlined),
              title: Text(formatTunisianPhone(shop.contactPhone!)),
            ),
          ListTile(
            key: const Key('shopDeliveryFee'),
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.local_shipping_outlined),
            title: Text(
              l10n.shopDeliveryFrom(formatMillimes(_lowestFee(shop))),
            ),
            subtitle: shop.deliveryDays == null
                ? null
                : Text(
                    l10n.shopDeliveryTime(shop.deliveryDays!),
                    key: const Key('shopDeliveryTime'),
                  ),
          ),
          for (final (title, text) in [
            (l10n.shopDeliveryPolicy, shop.deliveryPolicy),
            (l10n.shopReturnPolicy, shop.returnPolicy),
            (l10n.shopExchangePolicy, shop.exchangePolicy),
          ])
            if (text != null)
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text(title),
                children: [
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(text),
                  ),
                ],
              ),
        ],
      ),
    );
  }

  static int _lowestFee(Shop shop) => [
    shop.defaultDeliveryFeeMillimes,
    ...shop.deliveryFees.values,
  ].reduce((a, b) => a < b ? a : b);
}

class _LiveTile extends StatelessWidget {
  const _LiveTile({required this.live});

  final LiveSession live;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isLive = live.status == LiveStatus.live;
    return ListTile(
      key: Key('shopLive-${live.id}'),
      leading: Icon(isLive ? Icons.videocam : Icons.schedule),
      title: Text(live.title),
      subtitle: Text(isLive ? l10n.liveNowBadge : l10n.upcomingBadge),
      trailing: isLive ? null : BookmarkButton(liveId: live.id),
      onTap: isLive
          ? () => unawaited(context.push(AppRoutes.liveRoomFor(live.id)))
          : null,
    );
  }
}

class _ProductTile extends StatelessWidget {
  const _ProductTile({required this.item});

  final SellerItem item;

  @override
  Widget build(BuildContext context) => ListTile(
    key: Key('shopItem-${item.id}'),
    title: Text('${formatProductCode(item.code)} · ${item.title}'),
    subtitle: Text(formatMillimes(item.priceMillimes)),
    trailing: BookmarkButton(itemId: item.id),
  );
}
