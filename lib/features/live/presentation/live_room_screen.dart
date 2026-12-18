import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/theme.dart';
import 'package:souk_live/core/media/photo_image.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/audience/presentation/audience_widgets.dart';
import 'package:souk_live/features/auctions/domain/auction.dart';
import 'package:souk_live/features/auctions/presentation/auction_providers.dart';
import 'package:souk_live/features/auctions/presentation/auction_widgets.dart';
import 'package:souk_live/features/chat/presentation/live_chat_view.dart';
import 'package:souk_live/features/flash_sales/presentation/flash_sale_widgets.dart';
import 'package:souk_live/features/live/domain/live_connection_state.dart';
import 'package:souk_live/features/live/domain/live_giveaway.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/live/domain/live_shop.dart';
import 'package:souk_live/features/live/presentation/buy_now_action.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/live/presentation/live_shop_sheet.dart';
import 'package:souk_live/features/live/presentation/live_video_view.dart';
import 'package:souk_live/features/live/presentation/live_winner_overlay.dart';
import 'package:souk_live/features/offers/presentation/offer_widgets.dart';
import 'package:souk_live/features/orders/presentation/order_providers.dart';
import 'package:souk_live/features/orders/presentation/order_widgets.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/features/reviews/presentation/review_providers.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/shop/presentation/shop_providers.dart';
import 'package:souk_live/features/social/presentation/social_providers.dart';
import 'package:souk_live/features/social/presentation/social_widgets.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// White text that stays readable over any video.
const List<Shadow> _shadow = [Shadow(blurRadius: 4, color: Colors.black54)];

/// The see-through dark fill of the round buttons over the video.
const Color _glass = Color(0x66000000);

/// The right-side buttons: width, icon size, and how far from the top of the
/// screen they start (under the seller header, with a short gap).
const double _railWidth = 64;
const double _railIcon = 22;
const double _railTop = 64;

/// Buyer view of a live (2026-12-17 layout, after the owner's reference
/// picture): the seller and Follow top left, viewers and leave top right,
/// the giveaway slots under them, the buttons down the right side, the
/// comments bottom left, then the product on show and the two big buttons.
/// A winner shows big in the middle.
class LiveRoomScreen extends ConsumerStatefulWidget {
  const LiveRoomScreen({required this.liveId, super.key});

  final String liveId;

  @override
  ConsumerState<LiveRoomScreen> createState() => _LiveRoomScreenState();
}

class _LiveRoomScreenState extends ConsumerState<LiveRoomScreen> {
  bool _chatHidden = false;
  bool _muted = false;

  String get liveId => widget.liveId;

  void _setMuted(bool muted) {
    setState(() => _muted = muted);
    unawaited(
      ref.read(liveStreamServiceProvider(liveId)).setSoundMuted(muted: muted),
    );
  }

  @override
  Widget build(BuildContext context) {
    final connection = ref
        .watch(liveConnectionProvider(liveId, asSeller: false))
        .value;
    final live = ref.watch(liveProvider(liveId)).value;
    final ended = live?.status == LiveStatus.ended;
    final state = ended
        ? const LiveEnded()
        : connection ?? const LiveConnecting();
    final theme = Theme.of(context);
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    // Messages float above the product card, never over the big buttons.
    return Theme(
      data: theme.copyWith(
        snackBarTheme: theme.snackBarTheme.copyWith(
          behavior: SnackBarBehavior.floating,
          insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 230),
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(child: LiveVideoView(liveId: liveId)),
            const _Shade(),
            if (!ended) ReactionLayer(liveId: liveId),
            if (!ended) ViewerHeartbeat(liveId: liveId),
            SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _TopBar(live: live, state: state),
                  if (state is! LiveOnAir)
                    Center(child: LiveStateBanner(state: state)),
                  if (!ended) _GiveawayRow(liveId: liveId),
                  // The comments, the product and the buttons sit at the
                  // bottom; on a short screen (or with the keyboard up) the
                  // top of that part scrolls instead of overflowing.
                  Expanded(
                    child: ended
                        ? const SizedBox.shrink()
                        : SingleChildScrollView(
                            reverse: true,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
                                        children: [
                                          FlashSalePanel(
                                            liveId: liveId,
                                            asSeller: false,
                                          ),
                                          PollCard(
                                            liveId: liveId,
                                            asSeller: false,
                                          ),
                                          BuyerOffersPanel(liveId: liveId),
                                          ViewerNotices(liveId: liveId),
                                          if (!_chatHidden)
                                            SizedBox(
                                              height: 168,
                                              child: LiveChatList(
                                                liveId: liveId,
                                                asSeller: false,
                                                onVideo: true,
                                              ),
                                            ),
                                          ChatInput(
                                            liveId: liveId,
                                            onVideo: true,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                // While typing a comment, the product
                                // card makes room for the keyboard.
                                if (!typing) _ItemOnShow(liveId: liveId),
                              ],
                            ),
                          ),
                  ),
                ],
              ),
            ),
            // The right-side buttons sit near the top, a short gap under the
            // seller header (owner, 18 Dec). Hidden while typing so they never
            // cover the comment box.
            if (!ended && !typing)
              SafeArea(
                child: Align(
                  alignment: AlignmentDirectional.topEnd,
                  child: Padding(
                    padding: const EdgeInsets.only(top: _railTop),
                    child: _SideRail(
                      live: live,
                      muted: _muted,
                      onMuted: _setMuted,
                      chatHidden: _chatHidden,
                      onChatHidden: (v) => setState(() => _chatHidden = v),
                    ),
                  ),
                ),
              ),
            // The winner shows big in the middle, over everything, and lets
            // taps through.
            if (!ended)
              Center(
                child: FractionallySizedBox(
                  heightFactor: 0.4,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: LiveWinnerOverlay(liveId: liveId),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Darkens the top and the bottom of the video so the white text reads.
class _Shade extends StatelessWidget {
  const _Shade();

  @override
  Widget build(BuildContext context) => const IgnorePointer(
    child: DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          stops: [0, 0.18, 0.5, 1],
          colors: [
            Color(0x8C000000),
            Color(0x00000000),
            Color(0x00000000),
            Color(0xD9000000),
          ],
        ),
      ),
    ),
  );
}

// ---------------------------------------------------------------- top bar --

class _TopBar extends ConsumerWidget {
  const _TopBar({required this.live, required this.state});

  final LiveSession? live;
  final LiveConnectionState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final current = live;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 4),
      child: Row(
        children: [
          Expanded(
            child: current == null
                ? const SizedBox.shrink()
                : _SellerHeader(sellerId: current.sellerId),
          ),
          if (current != null && state is! LiveEnded)
            _ViewerPill(liveId: current.id),
          const SizedBox(width: 8),
          _RoundButton(
            key: const Key('liveLeave'),
            tooltip: l10n.liveLeave,
            icon: Icons.keyboard_arrow_down,
            onPressed: () => context.pop(),
          ),
        ],
      ),
    );
  }
}

/// Shop picture, name, rating and usual delivery days, then Follow. The
/// name opens the shop.
class _SellerHeader extends ConsumerWidget {
  const _SellerHeader({required this.sellerId});

  final String sellerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shop = ref.watch(shopProvider(sellerId)).value;
    final String name = shop?.name ?? ref.watch(userNameProvider(sellerId));
    final rating = ref.watch(shopRatingOfProvider(sellerId)).value?.average;
    final days = shop?.deliveryDays;
    final l10n = AppLocalizations.of(context);
    final logo = photoImage(shop?.logoUrl);
    const meta = TextStyle(
      color: Colors.white70,
      fontSize: 13,
      fontWeight: FontWeight.w600,
      shadows: _shadow,
    );
    return Row(
      children: [
        Flexible(
          child: GestureDetector(
            key: const Key('openShop'),
            behavior: HitTestBehavior.opaque,
            onTap: () => unawaited(context.push(AppRoutes.shopFor(sellerId))),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 21,
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                  backgroundImage: logo,
                  child: logo == null
                      ? Text(
                          name.isEmpty ? '?' : name.characters.first,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        name,
                        key: const Key('liveSellerName'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          shadows: _shadow,
                        ),
                      ),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        child: Row(
                          key: const Key('liveSellerMeta'),
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (rating != null) ...[
                              const Icon(
                                Icons.star,
                                size: 14,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 2),
                              Text(
                                rating.toStringAsFixed(1),
                                key: const Key('liveSellerRating'),
                                style: meta,
                              ),
                            ],
                            if (rating != null && days != null)
                              const Text(' · ', style: meta),
                            if (days != null) ...[
                              const Icon(
                                Icons.local_shipping,
                                size: 14,
                                color: Colors.white70,
                              ),
                              const SizedBox(width: 3),
                              Text(
                                l10n.deliveryDaysShort(days),
                                key: const Key('liveDeliveryDays'),
                                style: meta,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        FollowPill(sellerId: sellerId),
      ],
    );
  }
}

/// Red signal and the viewer count, greyed while the synced state may be
/// behind.
class _ViewerPill extends ConsumerWidget {
  const _ViewerPill({required this.liveId});

  final String liveId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(liveSyncProvider(liveId)).value;
    if (state == null) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return Semantics(
      label: l10n.liveViewers(state.viewerCount),
      child: Opacity(
        key: const Key('syncedViewers'),
        opacity: state.stale ? 0.5 : 1,
        child: Container(
          height: 40,
          padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
          decoration: const ShapeDecoration(
            color: _glass,
            shape: StadiumBorder(),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: AppTheme.live,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.bar_chart,
                  size: 20,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '${state.viewerCount}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --------------------------------------------------------- giveaway slots --

/// "Watch to win" on the left and the giveaway on the right. Both are empty
/// until giveaways exist (P3-08, waiting on the owner's legal check).
class _GiveawayRow extends ConsumerWidget {
  const _GiveawayRow({required this.liveId});

  final String liveId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final teaser = ref.watch(liveGiveawayProvider(liveId)).value;
    if (teaser == null) return const SizedBox.shrink();
    // Leaves room on the right for the side buttons.
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 8 + _railWidth, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (teaser.watchToWin)
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.topLeft,
                child: _WatchToWinCard(teaser: teaser),
              ),
            ),
          const SizedBox(width: 8),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.topRight,
              child: _GiveawayCard(teaser: teaser),
            ),
          ),
        ],
      ),
    );
  }
}

class _WatchToWinCard extends ConsumerStatefulWidget {
  const _WatchToWinCard({required this.teaser});

  final GiveawayTeaser teaser;

  @override
  ConsumerState<_WatchToWinCard> createState() => _WatchToWinCardState();
}

class _WatchToWinCardState extends ConsumerState<_WatchToWinCard> {
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final left = widget.teaser.endsAt.difference(ref.read(appClockProvider)());
    final s = left.isNegative ? 0 : left.inSeconds;
    final mm = (s ~/ 60).toString().padLeft(2, '0');
    final ss = (s % 60).toString().padLeft(2, '0');
    return Container(
      key: const Key('watchToWin'),
      width: 150,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      decoration: BoxDecoration(
        color: _glass,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          const Icon(Icons.card_giftcard, color: Colors.white, size: 22),
          Text(
            l10n.liveWatchToWin,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text('$mm:$ss', style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }
}

class _GiveawayCard extends StatelessWidget {
  const _GiveawayCard({required this.teaser});

  final GiveawayTeaser teaser;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      key: const Key('giveawayCard'),
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
      decoration: BoxDecoration(
        color: _glass,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.liveGiveaway,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 17,
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.redeem, color: Colors.white, size: 20),
              const SizedBox(width: 6),
              Text(
                l10n.liveGiveawayEntries(teaser.entries),
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// -------------------------------------------------------------- side rail --

/// The column down the right side: sound and settings in one tall box,
/// then share (with its count), my order in this live, and the live shop
/// (with its product count).
class _SideRail extends ConsumerWidget {
  const _SideRail({
    required this.live,
    required this.muted,
    required this.onMuted,
    required this.chatHidden,
    required this.onChatHidden,
  });

  final LiveSession? live;
  final bool muted;
  final ValueChanged<bool> onMuted;
  final bool chatHidden;
  final ValueChanged<bool> onChatHidden;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final current = live;
    if (current == null) return const SizedBox(width: _railWidth);
    final shares = ref.watch(liveShareCountProvider(current.id)).value ?? 0;
    final order = ref.watch(myOrderInLiveProvider(current.id)).value;
    final items = ref.watch(sellerItemsProvider(current.sellerId)).value;
    final products = items == null
        ? 0
        : liveShopProducts(current, items).where((i) => i.stock > 0).length;
    final logo = photoImage(
      ref.watch(shopProvider(current.sellerId)).value?.logoUrl,
    );
    // Kept small (owner, 18 Dec).
    return SizedBox(
      width: _railWidth,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            padding: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              color: _glass,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                IconButton(
                  key: const Key('liveSound'),
                  tooltip: muted ? l10n.liveSoundOn : l10n.liveSoundOff,
                  color: Colors.white,
                  iconSize: _railIcon,
                  visualDensity: VisualDensity.compact,
                  isSelected: muted,
                  icon: const Icon(Icons.volume_up),
                  selectedIcon: const Icon(Icons.volume_off),
                  onPressed: () => onMuted(!muted),
                ),
                const SizedBox(
                  width: 20,
                  child: Divider(color: Colors.white24, height: 8),
                ),
                IconButton(
                  key: const Key('liveSettings'),
                  tooltip: l10n.liveSettings,
                  color: Colors.white,
                  iconSize: _railIcon,
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.settings),
                  onPressed: () => unawaited(
                    _openSettings(context, chatHidden, onChatHidden),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          _RailButton(
            key: const Key('shareLive'),
            icon: const Icon(
              Icons.ios_share,
              color: Colors.white,
              size: _railIcon,
            ),
            label: l10n.liveShareLabel,
            badge: shares > 0 ? '$shares' : null,
            onTap: () => shareLiveLink(
              ref,
              l10n,
              liveId: current.id,
              name: current.title,
            ),
          ),
          _RailButton(
            key: const Key('liveWallet'),
            icon: const Icon(
              Icons.account_balance_wallet_outlined,
              color: Colors.white,
              size: _railIcon,
            ),
            label: l10n.liveWalletLabel,
            badge: order == null ? null : '${order.itemCount}',
            tooltip: order == null
                ? l10n.liveWalletTitle
                : l10n.orderRunning(
                    order.itemCount,
                    formatMillimes(order.subtotalMillimes),
                  ),
            onTap: () => unawaited(
              showModalBottomSheet<void>(
                context: context,
                showDragHandle: true,
                builder: (_) => _WalletSheet(liveId: current.id),
              ),
            ),
          ),
          _RailButton(
            key: const Key('openLiveShop'),
            icon: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                image: logo == null
                    ? null
                    : DecorationImage(image: logo, fit: BoxFit.cover),
              ),
              child: logo == null
                  ? const Icon(Icons.storefront, color: Colors.black, size: 22)
                  : null,
            ),
            label: l10n.liveShopLabel,
            badge: '$products',
            onTap: () => unawaited(
              showLiveShop(context, liveId: current.id, asSeller: false),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openSettings(
    BuildContext context,
    bool chatHidden,
    ValueChanged<bool> onChatHidden,
  ) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheet) {
      final l10n = AppLocalizations.of(sheet);
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(title: Text(l10n.liveSettings)),
            SwitchListTile(
              key: const Key('liveHideChat'),
              secondary: const Icon(Icons.chat_bubble_outline),
              title: Text(l10n.liveHideChat),
              value: chatHidden,
              onChanged: (v) {
                onChatHidden(v);
                Navigator.of(sheet).pop();
              },
            ),
            ListTile(
              key: const Key('liveLeaveFromSettings'),
              leading: const Icon(Icons.logout),
              title: Text(l10n.liveLeave),
              onTap: () {
                Navigator.of(sheet).pop();
                context.pop();
              },
            ),
          ],
        ),
      );
    },
  );
}

class _RailButton extends StatelessWidget {
  const _RailButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge,
    this.tooltip,
    super.key,
  });

  final Widget icon;
  final String label;
  final String? badge;
  final String? tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final child = InkWell(
      onTap: onTap,
      customBorder: const StadiumBorder(),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Padding(padding: const EdgeInsets.all(2), child: icon),
                if (badge case final b?)
                  Positioned(
                    top: -6,
                    right: -10,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 18),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: const ShapeDecoration(
                        color: Colors.white,
                        shape: StadiumBorder(),
                      ),
                      child: Text(
                        b,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.visible,
              softWrap: false,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 10,
                fontWeight: FontWeight.w600,
                shadows: _shadow,
              ),
            ),
          ],
        ),
      ),
    );
    return tooltip == null
        ? Semantics(button: true, label: label, child: child)
        : Tooltip(message: tooltip, child: child);
  }
}

/// "Commandti": the buyer's running order in this live, or what buying
/// here does. There is no money in the app (cash on delivery), so it shows
/// the order and its total, never a balance.
class _WalletSheet extends ConsumerWidget {
  const _WalletSheet({required this.liveId});

  final String liveId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final order = ref.watch(myOrderInLiveProvider(liveId)).value;
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (order != null)
            Flexible(child: LiveOrderSheet(liveId: liveId))
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.liveWalletTitle,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(l10n.liveWalletEmpty, key: const Key('walletEmpty')),
                ],
              ),
            ),
          ListTile(
            leading: const Icon(Icons.payments_outlined),
            title: Text(l10n.liveWalletCash),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: OutlinedButton(
              key: const Key('walletMyOrders'),
              onPressed: () {
                final router = GoRouter.of(context);
                Navigator.of(context).pop();
                router.go(AppRoutes.myOrders);
              },
              child: Text(l10n.liveMyOrders),
            ),
          ),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    style: IconButton.styleFrom(
      backgroundColor: _glass,
      foregroundColor: Colors.white,
      fixedSize: const Size(40, 40),
    ),
    icon: Icon(icon, size: 26),
    onPressed: onPressed,
  );
}

// ----------------------------------------------------- the product on show --

/// Who leads, the product on show and the two big buttons: Maximum and Mise
/// for an auction, A3ti soumek and Echri taw for a fixed price.
class _ItemOnShow extends ConsumerWidget {
  const _ItemOnShow({required this.liveId});

  final String liveId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final item = ref.watch(pinnedItemProvider(liveId)).value;
    final latest = ref.watch(latestAuctionProvider(liveId)).value;
    final me = ref.watch(currentUserProvider).value?.id;
    if (item == null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: Text(
          l10n.requestNoPinned,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Colors.white70, shadows: _shadow),
        ),
      );
    }
    final auction = latest != null && latest.itemId == item.id ? latest : null;
    final running = auction?.status == AuctionStatus.running;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 2, 12, 10),
      child: Column(
        key: Key(auction != null ? 'auctionPanel' : 'pinnedPanel'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (auction != null)
            _AuctionLine(auction: auction, me: me)
          else
            _MyStatus(liveId: liveId, itemId: item.id),
          const SizedBox(height: 6),
          _ItemCard(item: item, auction: auction),
          const SizedBox(height: 10),
          if (auction != null && running && me != null && me != item.sellerId)
            _AuctionButtons(auction: auction, bidderId: me)
          else if (auction == null &&
              item.sellingMethod == SellingMethod.fixedPrice)
            _BuyButtons(liveId: liveId, item: item),
        ],
      ),
    );
  }
}

/// "Sami howa el a3la!" while it runs, the result once it ended.
class _AuctionLine extends ConsumerWidget {
  const _AuctionLine({required this.auction, required this.me});

  final Auction auction;
  final String? me;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final leader = auction.highestBidderId;
    final name = leader == null ? '' : ref.watch(userNameProvider(leader));
    const style = TextStyle(
      color: Colors.white,
      fontWeight: FontWeight.w700,
      fontSize: 16,
      shadows: _shadow,
    );
    if (auction.status != AuctionStatus.running) {
      final price = formatMillimes(auction.highestBidMillimes ?? 0);
      return Text(
        switch (auction.status) {
          AuctionStatus.sold when leader == me => l10n.auctionYouWon(price),
          AuctionStatus.sold => l10n.auctionWon(name, price),
          _ => l10n.auctionUnsold,
        },
        key: const Key('auctionResult'),
        style: style,
      );
    }
    if (leader == null) {
      return Text(
        l10n.auctionBidders(auction.bidderCount),
        key: const Key('auctionLeader'),
        style: style.copyWith(color: Colors.white70),
      );
    }
    return Row(
      key: const Key('auctionLeader'),
      children: [
        CircleAvatar(
          radius: 11,
          backgroundColor: Colors.white,
          foregroundColor: Colors.black,
          child: Text(
            name.isEmpty ? '?' : name.characters.first.toUpperCase(),
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            leader == me ? l10n.auctionYouLead : l10n.liveLeading(name),
            overflow: TextOverflow.ellipsis,
            style: style,
          ),
        ),
      ],
    );
  }
}

/// Picture, name and details on the left; price, its second line, the
/// countdown and the heart on the right.
class _ItemCard extends StatelessWidget {
  const _ItemCard({required this.item, required this.auction});

  final SellerItem item;
  final Auction? auction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final a = auction;
    final running = a?.status == AuctionStatus.running;
    final photo = item.photoUrls.isEmpty
        ? null
        : photoImage(item.photoUrls.first);
    final price = a == null
        ? item.priceMillimes
        : a.highestBidMillimes ?? a.startPriceMillimes;
    final second = switch (a) {
      null => l10n.liveStockLeft(item.stock),
      Auction(highestBidMillimes: null) => l10n.auctionNoBid(
        formatMillimes(a.startPriceMillimes),
      ),
      _ => l10n.auctionBidders(a.bidderCount),
    };
    // Smaller than before so the video shows more (owner, 18 Dec).
    const muted = TextStyle(color: Colors.white70, fontSize: 11.5);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Container(
            width: 56,
            height: 56,
            color: Colors.white,
            alignment: Alignment.center,
            child: photo == null
                ? Text(
                    formatProductCode(item.code),
                    style: const TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.w800,
                      fontSize: 14,
                    ),
                  )
                : Image(image: photo, fit: BoxFit.cover, width: 56, height: 56),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                item.title,
                key: const Key('liveItemTitle'),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                [
                  formatProductCode(item.code),
                  ?item.size,
                  if (item.condition case final c?) conditionLabel(l10n, c),
                ].join(' · '),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: muted,
              ),
              Text(l10n.liveDeliveryExtra, style: muted),
            ],
          ),
        ),
        const SizedBox(width: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 140),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatMillimes(price),
                key: Key(a == null ? 'livePrice' : 'auctionPrice'),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 15,
                ),
              ),
              Text(
                second,
                textAlign: TextAlign.end,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: muted,
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (running) AuctionCountdown(auction: a!, compact: true),
                  BookmarkButton(
                    itemId: item.id,
                    heart: true,
                    color: Colors.white,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

ButtonStyle _sideButtonStyle(BuildContext context) => OutlinedButton.styleFrom(
  foregroundColor: Colors.white,
  backgroundColor: const Color(0x55FFFFFF),
  side: BorderSide.none,
  minimumSize: const Size(0, 56),
  shape: const StadiumBorder(),
  textStyle: Theme.of(context).textTheme.labelLarge
      ?.copyWith(fontSize: 18, fontWeight: FontWeight.w700),
);

ButtonStyle _mainButtonStyle(BuildContext context) => FilledButton.styleFrom(
  backgroundColor: Colors.white,
  foregroundColor: Colors.black,
  disabledBackgroundColor: Colors.white38,
  disabledForegroundColor: Colors.black54,
  minimumSize: const Size(0, 56),
  shape: const StadiumBorder(),
  textStyle: Theme.of(context).textTheme.labelLarge
      ?.copyWith(fontSize: 18, fontWeight: FontWeight.w800),
);

class _MainLabel extends StatelessWidget {
  const _MainLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Flexible(
        child: FittedBox(fit: BoxFit.scaleDown, child: Text(text)),
      ),
      const SizedBox(width: 6),
      const Icon(Icons.keyboard_double_arrow_right, size: 20),
    ],
  );
}

/// "Maximum" (my own bid or an automatic one) and "Mise X DT".
class _AuctionButtons extends ConsumerStatefulWidget {
  const _AuctionButtons({required this.auction, required this.bidderId});

  final Auction auction;
  final String bidderId;

  @override
  ConsumerState<_AuctionButtons> createState() => _AuctionButtonsState();
}

class _AuctionButtonsState extends ConsumerState<_AuctionButtons> {
  bool _sending = false;

  Future<void> _bid(int amount) async {
    setState(() => _sending = true);
    await placeBidFlow(
      context,
      ref,
      auction: widget.auction,
      bidderId: widget.bidderId,
      amountMillimes: amount,
    );
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final next = minNextBid(widget.auction);
    final leading = widget.auction.highestBidderId == widget.bidderId;
    final auto = ref.watch(myAutoBidProvider(widget.auction.id)).value;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (auto != null)
          Text(
            l10n.autoBidMine(formatMillimes(auto.maxMillimes)),
            key: const Key('autoBidMine'),
            style: const TextStyle(color: Colors.white70, shadows: _shadow),
          ),
        Row(
          children: [
            Expanded(
              flex: 2,
              child: OutlinedButton(
                key: const Key('liveMaxBid'),
                style: _sideButtonStyle(context),
                onPressed: _sending
                    ? null
                    : () => unawaited(
                        showModalBottomSheet<void>(
                          context: context,
                          isScrollControlled: true,
                          showDragHandle: true,
                          builder: (_) => _BidSheet(
                            auction: widget.auction,
                            bidderId: widget.bidderId,
                          ),
                        ),
                      ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(l10n.liveMaxBid, maxLines: 1),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 3,
              child: FilledButton(
                key: const Key('bidMin'),
                style: _mainButtonStyle(context),
                onPressed: _sending || leading ? null : () => _bid(next),
                child: _MainLabel(l10n.auctionBidButton(formatMillimes(next))),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Behind "Maximum": a bid of my own amount, and the automatic bid.
class _BidSheet extends ConsumerStatefulWidget {
  const _BidSheet({required this.auction, required this.bidderId});

  final Auction auction;
  final String bidderId;

  @override
  ConsumerState<_BidSheet> createState() => _BidSheetState();
}

class _BidSheetState extends ConsumerState<_BidSheet> {
  final _custom = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _custom.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // The live auction, not the one the sheet opened on: bids move it.
    final auction =
        ref.watch(latestAuctionProvider(widget.auction.liveId)).value ??
        widget.auction;
    final leading = auction.highestBidderId == widget.bidderId;
    final auto = ref.watch(myAutoBidProvider(auction.id)).value;
    final open = auction.status == AuctionStatus.running;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.liveMyBidTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              auction.highestBidMillimes == null
                  ? l10n.auctionNoBid(
                      formatMillimes(auction.startPriceMillimes),
                    )
                  : l10n.auctionCurrentBid(
                      formatMillimes(auction.highestBidMillimes!),
                    ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('bidCustom'),
                    controller: _custom,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      isDense: true,
                      labelText: l10n.auctionCustomBid,
                      suffixText: 'DT',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  key: const Key('bidSend'),
                  tooltip: l10n.auctionSend,
                  icon: const Icon(Icons.send),
                  onPressed: _sending || leading || !open
                      ? null
                      : () async {
                          final amount = parseDinars(_custom.text);
                          if (amount == null) return;
                          final navigator = Navigator.of(context);
                          setState(() => _sending = true);
                          final ok = await placeBidFlow(
                            context,
                            ref,
                            auction: auction,
                            bidderId: widget.bidderId,
                            amountMillimes: amount,
                          );
                          if (!mounted) return;
                          setState(() => _sending = false);
                          if (ok) navigator.pop();
                        },
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Text(
                    auto == null
                        ? l10n.autoBidOpen
                        : l10n.autoBidMine(formatMillimes(auto.maxMillimes)),
                  ),
                ),
                if (auto != null)
                  IconButton(
                    key: const Key('autoBidCancel'),
                    tooltip: l10n.autoBidCancel,
                    icon: const Icon(Icons.close),
                    onPressed: () => unawaited(
                      ref
                          .read(auctionRepositoryProvider)
                          .cancelAutoBid(
                            auctionId: auction.id,
                            bidderId: widget.bidderId,
                          ),
                    ),
                  ),
                TextButton.icon(
                  key: const Key('autoBidOpen'),
                  icon: const Icon(Icons.autorenew),
                  label: Text(l10n.autoBidOpen),
                  onPressed: !open
                      ? null
                      : () async {
                          final navigator = Navigator.of(context);
                          final saved = await autoBidFlow(
                            context,
                            ref,
                            auction: auction,
                            bidderId: widget.bidderId,
                            current: auto,
                          );
                          if (saved && mounted) navigator.pop();
                        },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// "A3ti soumek" and "Echri taw · 120.000 DT".
class _BuyButtons extends ConsumerStatefulWidget {
  const _BuyButtons({required this.liveId, required this.item});

  final String liveId;
  final SellerItem item;

  @override
  ConsumerState<_BuyButtons> createState() => _BuyButtonsState();
}

class _BuyButtonsState extends ConsumerState<_BuyButtons> {
  bool _sending = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final item = widget.item;
    final me = ref.watch(currentUserProvider).value?.id;
    if (me == null || me == item.sellerId) return const SizedBox.shrink();
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buttons(context, l10n, item),
        const SizedBox(height: 4),
        // Pressing Buy shares the buyer's name and phone with the seller.
        const BuyNowPrivacyNote(),
      ],
    );
  }

  Widget _buttons(
    BuildContext context,
    AppLocalizations l10n,
    SellerItem item,
  ) {
    return Row(
      children: [
        Expanded(
          flex: 2,
          child: OutlinedButton(
            key: const Key('pinnedOffer'),
            style: _sideButtonStyle(context),
            onPressed: item.stock <= 0
                ? null
                : () => unawaited(
                    makeOfferFlow(
                      context,
                      ref,
                      liveId: widget.liveId,
                      item: item,
                    ),
                  ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(l10n.offerMake, maxLines: 1),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 3,
          child: FilledButton(
            key: const Key('buyNow'),
            style: _mainButtonStyle(context),
            onPressed: _sending
                ? null
                : () async {
                    setState(() => _sending = true);
                    await buyNowAndTell(
                      context,
                      ref,
                      liveId: widget.liveId,
                      itemId: item.id,
                    );
                    if (mounted) setState(() => _sending = false);
                  },
            child: _MainLabel(
              l10n.liveBuyAction(formatMillimes(item.priceMillimes)),
            ),
          ),
        ),
      ],
    );
  }
}

/// The buyer's own place for the product on show, once they pressed Buy.
class _MyStatus extends ConsumerWidget {
  const _MyStatus({required this.liveId, required this.itemId});

  final String liveId;
  final String itemId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(currentUserProvider).value;
    if (user == null) return const SizedBox.shrink();
    final mine = ref
        .watch(myPurchasesInLiveProvider(buyerId: user.id, liveId: liveId))
        .value;
    final purchase = mine?.where((p) => p.itemId == itemId).lastOrNull;
    final text = switch (purchase?.status) {
      null || PurchaseStatus.released => null,
      PurchaseStatus.reserved => l10n.buyStatusReserved,
      PurchaseStatus.backup => l10n.buyStatusBackup(purchase!.position),
    };
    if (text == null) return const SizedBox.shrink();
    return Text(
      text,
      key: const Key('myBuyStatus'),
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w700,
        shadows: _shadow,
      ),
    );
  }
}

/// Shows the connection state in Arabizi (rule FE-12).
class LiveStateBanner extends StatelessWidget {
  const LiveStateBanner({required this.state, super.key});

  final LiveConnectionState state;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = switch (state) {
      LiveIdle() => null,
      LiveOnAir() => l10n.liveNowBadge,
      LiveConnecting() => l10n.liveConnecting,
      LiveReconnecting() => l10n.liveReconnecting,
      LiveEnded() => l10n.liveEnded,
      LiveFailed() => l10n.liveFailed,
    };
    if (text == null) return const SizedBox.shrink();
    final onAir = state is LiveOnAir;
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Chip(
        backgroundColor: onAir ? AppTheme.live : null,
        side: onAir ? BorderSide.none : null,
        label: Text(
          text,
          overflow: TextOverflow.ellipsis,
          style: onAir
              ? const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                )
              : null,
        ),
      ),
    );
  }
}
