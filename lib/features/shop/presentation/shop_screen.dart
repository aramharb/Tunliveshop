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
import 'package:souk_live/features/discovery/presentation/product_feed_slivers.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/reviews/presentation/review_providers.dart';
import 'package:souk_live/features/reviews/presentation/review_widgets.dart';
import 'package:souk_live/features/score/presentation/profile_figures.dart';
import 'package:souk_live/features/score/presentation/report_seller.dart';
import 'package:souk_live/features/score/presentation/score_providers.dart';
import 'package:souk_live/features/shop/domain/shop.dart';
import 'package:souk_live/features/shop/presentation/shop_product_ticket.dart';
import 'package:souk_live/features/shop/presentation/shop_providers.dart';
import 'package:souk_live/features/social/presentation/social_widgets.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';
import 'package:souk_live/features/discovery/domain/browsing.dart';
import 'package:souk_live/features/discovery/presentation/for_you_providers.dart';

/// Public shop page (scope 2.2, 3.3, 14): who the seller is and their lives,
/// then two tabs: the products, one ticket each, and everything about the
/// shop.
/// The products never end while scrolling, so the rest is not under them.
class ShopScreen extends ConsumerWidget {
  const ShopScreen({required this.sellerId, super.key});

  final String sellerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shop = ref.watch(shopProvider(sellerId));
    final sellerName = ref.watch(userNameProvider(sellerId));
    final name = shop.value?.name ?? sellerName;
    return Scaffold(
      appBar: AppBar(
        title: Text(name),
        actions: [
          ReportSellerButton(sellerId: sellerId),
          ShareLinkButton.shop(sellerId: sellerId, name: name),
        ],
      ),
      body: shop.hasValue
          ? _ShopBody(sellerId: sellerId, shop: shop.value, name: name)
          : shop.hasError
          ? LoadFailed(
              error: shop.error,
              busy: shop.isLoading && !shop.retrying,
              onRetry: () => ref.invalidate(shopProvider(sellerId)),
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }
}

class _ShopBody extends ConsumerStatefulWidget {
  const _ShopBody({
    required this.sellerId,
    required this.shop,
    required this.name,
  });

  final String sellerId;

  /// Null when the seller has not made their shop yet.
  final Shop? shop;
  final String name;

  @override
  ConsumerState<_ShopBody> createState() => _ShopBodyState();
}

class _ShopBodyState extends ConsumerState<_ShopBody> {
  /// Lives shown above the tabs; the others are in the "about" tab.
  static const int _livesOnTop = 2;

  final ScrollController _scroll = ScrollController();
  final GlobalKey _top = GlobalKey();
  bool _about = false;

  @override
  void initState() {
    super.initState();
    // Opening a shop feeds "Lik inti" (P4-21).
    recordBrowseFrom(ref, BrowseKind.shop, sellerId: widget.sellerId);
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _show({required bool about}) {
    if (about == _about) return;
    setState(() => _about = about);
    // Each tab starts from its top, with the tabs where they are.
    final top = (_top.currentContext!.findRenderObject()! as RenderBox).size;
    if (_scroll.offset > top.height) _scroll.jumpTo(top.height);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sellerId = widget.sellerId;
    final shop = widget.shop;
    final provider = shopProductsProvider(sellerId);
    final state = ref.watch(provider);
    final feed = ref.read(provider.notifier);
    final closed =
        ref.watch(profileScoreProvider(sellerId)).value?.closed ?? false;
    // A closed seller goes on air no more (scope 18.7).
    final lives = closed
        ? const <LiveSession>[]
        : _openLives(ref.watch(sellerLivesProvider(sellerId)).value);
    return ReturnListener(
      onReturn: () => unawaited(feed.refreshIfStale()),
      child: RefreshIndicator(
        onRefresh: () async {
          await feed.refresh();
          if (!context.mounted) return;
          showRefreshFailure(context, ref.read(provider));
        },
        child: NotificationListener<ScrollNotification>(
          onNotification: (n) {
            if (!_about && n.metrics.extentAfter < feedLoadAhead) {
              unawaited(feed.loadMore());
            }
            return false;
          },
          child: DefaultTabController(
            length: 2,
            child: CustomScrollView(
              key: const Key('shopPage'),
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    key: _top,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Header(
                        sellerId: sellerId,
                        shop: shop,
                        name: widget.name,
                      ),
                      for (final live in lives.take(_livesOnTop))
                        _LiveTile(live: live),
                    ],
                  ),
                ),
                PinnedHeaderSliver(
                  child: ColoredBox(
                    color: Theme.of(context).colorScheme.surface,
                    child: TabBar(
                      onTap: (i) => _show(about: i == 1),
                      tabs: [
                        Tab(
                          key: const Key('shopTabProducts'),
                          text: l10n.shopProducts,
                        ),
                        Tab(
                          key: const Key('shopTabAbout'),
                          text: l10n.shopAboutTab,
                        ),
                      ],
                    ),
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 4)),
                if (_about)
                  SliverToBoxAdapter(
                    child: _About(
                      sellerId: sellerId,
                      shop: shop,
                      moreLives: lives.skip(_livesOnTop).toList(),
                    ),
                  )
                else
                  ...productFeedSlivers(
                    state: state,
                    onRetry: () => unawaited(feed.retry()),
                    emptyText: l10n.shopNoProducts,
                    ticket: (product, i) =>
                        ShopProductTicket(product: product, index: i),
                  ),
                SliverPadding(
                  padding: EdgeInsets.only(
                    bottom: MediaQuery.paddingOf(context).bottom,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// On now first, then the soonest.
  static List<LiveSession> _openLives(List<LiveSession>? all) {
    int rank(LiveSession l) => l.status == LiveStatus.live ? 0 : 1;
    int at(LiveSession l) => l.scheduledAt?.millisecondsSinceEpoch ?? 0;
    return [...?all?.where((l) => l.status != LiveStatus.ended)]..sort(
      (a, b) => rank(a) != rank(b)
          ? rank(a).compareTo(rank(b))
          : at(a).compareTo(at(b)),
    );
  }
}

/// Cover, logo, name, rating, follow and message, location and delivery.
class _Header extends ConsumerWidget {
  const _Header({
    required this.sellerId,
    required this.shop,
    required this.name,
  });

  final String sellerId;
  final Shop? shop;
  final String name;

  static const double _cover = 72;
  static const double _logo = 32;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final shop = this.shop;
    final user = ref.watch(currentUserProvider).value;
    final me = user?.id;
    final cover = photoImage(shop?.coverUrl);
    final logo = photoImage(shop?.logoUrl);
    final place = {?shop?.city, ?shop?.governorate?.label}.join(', ');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              height: _cover,
              child: cover == null
                  ? ColoredBox(color: theme.colorScheme.primaryContainer)
                  : Image(image: cover, fit: BoxFit.cover),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.page,
                _cover - _logo,
                AppSpacing.page,
                0,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: _logo,
                    backgroundColor: theme.colorScheme.surface,
                    child: CircleAvatar(
                      radius: _logo - 3,
                      backgroundImage: logo,
                      child: logo == null && name.isNotEmpty
                          ? Text(name.characters.first)
                          : null,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: _logo + 6),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, style: theme.textTheme.titleLarge),
                          // A shop opens only once the owner approved the
                          // seller (P2-08).
                          if (shop != null)
                            _Line(
                              key: const Key('sellerVerified'),
                              icon: Icons.verified,
                              text: l10n.sellerVerified,
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            8,
            AppSpacing.page,
            8,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              if (shop != null) ...[
                Wrap(
                  spacing: 16,
                  runSpacing: 4,
                  children: [
                    if (place.isNotEmpty)
                      _Line(
                        key: const Key('shopPlace'),
                        icon: Icons.place_outlined,
                        text: place,
                      ),
                    _Line(
                      key: const Key('shopDeliveryFee'),
                      icon: Icons.local_shipping_outlined,
                      text: l10n.shopDeliveryFrom(
                        formatMillimes(lowestDeliveryFee(shop)),
                      ),
                    ),
                    if (shop.deliveryDays case final days?)
                      _Line(
                        key: const Key('shopDeliveryTime'),
                        icon: Icons.schedule,
                        text: l10n.shopDeliveryTime(days),
                      ),
                  ],
                ),
                Wrap(
                  spacing: 12,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ShopRatingLine(sellerId: sellerId),
                    FollowerCount(sellerId: sellerId),
                  ],
                ),
              ],
              ProfileFigures(userId: sellerId, oneLine: shop != null),
              if (shop != null) ...[
                if (me != null && me != sellerId)
                  Row(
                    spacing: 8,
                    children: [
                      Expanded(child: FollowButton(sellerId: sellerId)),
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const Key('messageSeller'),
                          icon: const Icon(Icons.chat_bubble_outline),
                          label: Text(
                            l10n.messageSeller,
                            textAlign: TextAlign.center,
                          ),
                          onPressed: () => unawaited(
                            context.push(AppRoutes.threadWith(sellerId)),
                          ),
                        ),
                      ),
                    ],
                  ),
              ],
              if (user != null && me == sellerId && !user.isSeller)
                FilledButton.icon(
                  key: const Key('openMyBoutique'),
                  icon: const Icon(Icons.sell_outlined),
                  label: Text(l10n.miniShopTitle),
                  onPressed: () => unawaited(context.push(AppRoutes.boutique)),
                )
              else if (me == sellerId)
                FilledButton.icon(
                  key: const Key('editMyShop'),
                  icon: const Icon(Icons.edit_outlined),
                  label: Text(l10n.shopEditOpen),
                  onPressed: () =>
                      unawaited(context.push(AppRoutes.editShopFor(sellerId))),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A small icon and a short text.
class _Line extends StatelessWidget {
  const _Line({required this.icon, required this.text, super.key});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 16),
      const SizedBox(width: 4),
      Flexible(child: Text(text)),
    ],
  );
}

/// The "about" tab: what the shop sells, contact, policies and reviews.
class _About extends ConsumerWidget {
  const _About({
    required this.sellerId,
    required this.shop,
    required this.moreLives,
  });

  final String sellerId;
  final Shop? shop;
  final List<LiveSession> moreLives;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final shop = this.shop;
    final title = Theme.of(context).textTheme.titleMedium;
    final reviews = ref.watch(sellerReviewsProvider(sellerId));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (shop != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              8,
              AppSpacing.page,
              0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                if (shop.description case final description?)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(description, key: const Key('shopDescription')),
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
                if (shop.contactPhone case final phone?)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.phone_outlined),
                    title: Text(
                      formatTunisianPhone(phone),
                      key: const Key('shopPhone'),
                    ),
                  ),
              ],
            ),
          ),
        if (moreLives.isNotEmpty) ...[
          ListTile(title: Text(l10n.shopLives, style: title)),
          for (final live in moreLives) _LiveTile(live: live),
        ],
        ListTile(title: Text(l10n.reviewsTitle, style: title)),
        if (reviews.hasError && !reviews.hasValue)
          LoadFailed(
            error: reviews.error,
            busy: reviews.isLoading && !reviews.retrying,
            onRetry: () => ref.invalidate(sellerReviewsProvider(sellerId)),
          )
        else if (reviews.value?.isEmpty ?? false)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
            child: Text(l10n.reviewNone, key: const Key('shopNoReviews')),
          )
        else
          ShopReviews(sellerId: sellerId),
        const SizedBox(height: 24),
      ],
    );
  }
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
      dense: true,
      visualDensity: VisualDensity.compact,
      leading: Icon(
        isLive ? Icons.videocam : Icons.schedule,
        color: isLive ? AppTheme.live : null,
      ),
      title: Text(live.title),
      subtitle: Text(isLive ? l10n.liveNowBadge : l10n.upcomingBadge),
      trailing: isLive ? null : BookmarkButton(liveId: live.id),
      onTap: isLive
          ? () => unawaited(context.push(AppRoutes.liveRoomFor(live.id)))
          : null,
    );
  }
}
