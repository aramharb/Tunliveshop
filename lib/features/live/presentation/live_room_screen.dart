import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/theme/live_room_style.dart';
import 'package:souk_live/core/media/photo_image.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/audience/domain/audience.dart';
import 'package:souk_live/features/audience/presentation/audience_widgets.dart';
import 'package:souk_live/features/auctions/domain/auction.dart';
import 'package:souk_live/features/auctions/presentation/auction_providers.dart';
import 'package:souk_live/features/auctions/presentation/auction_widgets.dart';
import 'package:souk_live/features/chat/presentation/live_chat_view.dart';
import 'package:souk_live/features/flash_sales/presentation/flash_sale_widgets.dart';
import 'package:souk_live/features/live/domain/buyer_panel.dart';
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
  const LiveRoomScreen({
    required this.liveId,
    this.embedded = false,
    this.topInset = 0,
    super.key,
  });

  final String liveId;

  /// Shown as one page of the Live tab's swipe feed instead of a page of its
  /// own: no leave button, since a swipe moves on.
  final bool embedded;

  /// Room left free at the top for what the feed shows over the video (its
  /// filter bar); the video itself still fills the screen.
  final double topInset;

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
    // In the Live tab the app's bar already makes room for the keyboard, so
    // the screen's own insets are read too.
    final typing =
        MediaQuery.viewInsetsOf(context).bottom > 0 ||
        (widget.embedded && View.of(context).viewInsets.bottom > 0);
    final rail = _SideRail(
      live: live,
      muted: _muted,
      onMuted: _setMuted,
      chatHidden: _chatHidden,
      onChatHidden: (v) => setState(() => _chatHidden = v),
      canLeave: !widget.embedded,
    );
    // Messages float above the product card, never over the big buttons.
    return Theme(
      data: theme.copyWith(
        snackBarTheme: theme.snackBarTheme.copyWith(
          behavior: SnackBarBehavior.floating,
          insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 230),
        ),
      ),
      child: Scaffold(
        backgroundColor: LiveRoomStyle.of(context).backdrop,
        body: MediaQuery(
          data: _withTopInset(MediaQuery.of(context)),
          child: Stack(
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
                    _TopBar(
                      live: live,
                      state: state,
                      canLeave: !widget.embedded,
                    ),
                    if (state is! LiveOnAir)
                      Center(child: LiveStateBanner(state: state)),
                    if (!ended) _GiveawayRow(liveId: liveId),
                    // The comments, the product and the buttons sit at the
                    // bottom; on a short screen (or with the keyboard up) the
                    // top of that part scrolls instead of overflowing.
                    Expanded(
                      child: ended
                          ? const SizedBox.shrink()
                          : LayoutBuilder(
                              builder: (context, box) => SingleChildScrollView(
                                reverse: true,
                                // In the feed an up or down swipe moves to
                                // another live: what does not fit is cut at
                                // the top instead of scrolling.
                                physics: widget.embedded
                                    ? const NeverScrollableScrollPhysics()
                                    : null,
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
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
                                        // In the feed the bar on top takes
                                        // the room's top, so the right-side
                                        // buttons sit beside the comments and
                                        // shrink on a short screen instead of
                                        // covering the product card.
                                        if (widget.embedded && !typing)
                                          ConstrainedBox(
                                            constraints: BoxConstraints(
                                              maxHeight: box.maxHeight * 0.6,
                                            ),
                                            child: FittedBox(
                                              fit: BoxFit.scaleDown,
                                              alignment: Alignment.bottomCenter,
                                              child: rail,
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
                    ),
                  ],
                ),
              ),
              // The right-side buttons sit near the top, a short gap under the
              // seller header (owner, 18 Dec). Hidden while typing so they never
              // cover the comment box.
              if (!ended && !typing && !widget.embedded)
                SafeArea(
                  child: Align(
                    alignment: AlignmentDirectional.topEnd,
                    child: Padding(
                      padding: const EdgeInsets.only(top: _railTop),
                      child: rail,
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
      ),
    );
  }

  /// Moves the safe area down by [LiveRoomScreen.topInset], so the seller
  /// header and the buttons start under the feed's bar.
  MediaQueryData _withTopInset(MediaQueryData data) => widget.topInset <= 0
      ? data
      : data.copyWith(
          padding: data.padding.copyWith(
            top: data.padding.top + widget.topInset,
          ),
        );
}

/// Darkens the top and the bottom of the video so the white text reads.
class _Shade extends StatelessWidget {
  const _Shade();

  @override
  Widget build(BuildContext context) {
    final st = LiveRoomStyle.of(context);
    return IgnorePointer(
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0, 0.18, 0.5, 1],
            colors: [...st.scrimTop, ...st.scrimBottom],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- top bar --

class _TopBar extends ConsumerWidget {
  const _TopBar({
    required this.live,
    required this.state,
    required this.canLeave,
  });

  final LiveSession? live;
  final LiveConnectionState state;
  final bool canLeave;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final current = live;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 8, 4),
      child: Row(
        children: [
          Expanded(
            child: current == null
                ? const SizedBox.shrink()
                : _SellerHeader(sellerId: current.sellerId),
          ),
          if (current != null && state is! LiveEnded)
            _ViewerPill(liveId: current.id),
          if (canLeave) ...[
            const SizedBox(width: 8),
            _RoundButton(
              key: const Key('liveLeave'),
              tooltip: l10n.liveLeave,
              icon: Icons.keyboard_arrow_down,
              onPressed: () => context.pop(),
            ),
          ],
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
    final st = LiveRoomStyle.of(context);
    final meta = st.sellerMeta.copyWith(
      color: st.textMuted,
      shadows: st.textShadow,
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
                  backgroundColor: st.actionFill,
                  foregroundColor: st.onActionFill,
                  backgroundImage: logo,
                  child: logo == null
                      ? Text(
                          name.isEmpty ? '?' : name.characters.first,
                          style: st.avatarLetter,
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
                        style: st.sellerName.copyWith(
                          color: st.text,
                          shadows: st.textShadow,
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
                              Icon(Icons.star, size: 14, color: st.text),
                              const SizedBox(width: 2),
                              Text(
                                rating.toStringAsFixed(1),
                                key: const Key('liveSellerRating'),
                                style: meta,
                              ),
                            ],
                            if (rating != null && days != null)
                              Text(' · ', style: meta),
                            if (days != null) ...[
                              Icon(
                                Icons.local_shipping,
                                size: 14,
                                color: st.textMuted,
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
    final st = LiveRoomStyle.of(context);
    return Semantics(
      label: l10n.liveViewers(state.viewerCount),
      child: Opacity(
        key: const Key('syncedViewers'),
        opacity: state.stale ? 0.5 : 1,
        child: Container(
          height: 40,
          padding: const EdgeInsetsDirectional.fromSTEB(4, 4, 12, 4),
          decoration: ShapeDecoration(
            color: st.glass,
            shape: const StadiumBorder(),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: st.accent,
                  shape: BoxShape.circle,
                ),
                child: Icon(Icons.bar_chart, size: 20, color: st.text),
              ),
              const SizedBox(width: 6),
              Text(
                '${state.viewerCount}',
                style: st.count.copyWith(color: st.text),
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
      padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 8 + _railWidth, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          if (teaser.watchToWin)
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.topStart,
                child: _WatchToWinCard(teaser: teaser),
              ),
            ),
          const SizedBox(width: 8),
          Flexible(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.topEnd,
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
    _tick = Timer.periodic(LiveRoomStyle.dark.tick, (_) {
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
    final st = LiveRoomStyle.of(context);
    return Container(
      key: const Key('watchToWin'),
      width: 150,
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
      decoration: BoxDecoration(
        color: st.glass,
        borderRadius: BorderRadius.circular(st.panelRadius),
      ),
      child: Column(
        children: [
          Icon(Icons.card_giftcard, color: st.text, size: 22),
          Text(
            l10n.liveWatchToWin,
            style: TextStyle(color: st.text, fontWeight: FontWeight.w700),
          ),
          Text('$mm:$ss', style: TextStyle(color: st.textMuted)),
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
    final st = LiveRoomStyle.of(context);
    return Container(
      key: const Key('giveawayCard'),
      padding: const EdgeInsets.fromLTRB(14, 8, 14, 8),
      decoration: BoxDecoration(
        color: st.glass,
        borderRadius: BorderRadius.circular(st.panelRadius),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.liveGiveaway,
            style: st.giveawayTitle.copyWith(color: st.text),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.redeem, color: st.text, size: 20),
              const SizedBox(width: 6),
              Text(
                l10n.liveGiveawayEntries(teaser.entries),
                style: TextStyle(color: st.textMuted),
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
    required this.canLeave,
  });

  final LiveSession? live;
  final bool muted;
  final ValueChanged<bool> onMuted;
  final bool chatHidden;
  final ValueChanged<bool> onChatHidden;
  final bool canLeave;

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
    final st = LiveRoomStyle.of(context);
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
              color: st.glass,
              borderRadius: BorderRadius.circular(st.railRadius),
            ),
            child: Column(
              children: [
                IconButton(
                  key: const Key('liveSound'),
                  tooltip: muted ? l10n.liveSoundOn : l10n.liveSoundOff,
                  color: st.text,
                  iconSize: _railIcon,
                  visualDensity: VisualDensity.compact,
                  isSelected: muted,
                  icon: const Icon(Icons.volume_up),
                  selectedIcon: const Icon(Icons.volume_off),
                  onPressed: () => onMuted(!muted),
                ),
                SizedBox(
                  width: 20,
                  child: Divider(color: st.hairline, height: 8),
                ),
                IconButton(
                  key: const Key('liveSettings'),
                  tooltip: l10n.liveSettings,
                  color: st.text,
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
            icon: Icon(Icons.ios_share, color: st.text, size: _railIcon),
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
            icon: Icon(
              Icons.account_balance_wallet_outlined,
              color: st.text,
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
                useRootNavigator: true,
                context: context,
                showDragHandle: true,
                // Tall enough for the order on a small phone.
                isScrollControlled: true,
                useSafeArea: true,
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
                color: st.actionFill,
                borderRadius: BorderRadius.circular(st.cardRadius),
                image: logo == null
                    ? null
                    : DecorationImage(image: logo, fit: BoxFit.cover),
              ),
              child: logo == null
                  ? Icon(
                      Icons.storefront,
                      color: st.onActionFill,
                      size: _railIcon,
                    )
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
    useRootNavigator: true,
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
            if (canLeave)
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
    final st = LiveRoomStyle.of(context);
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
                  PositionedDirectional(
                    top: -6,
                    end: -10,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 18),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 5,
                        vertical: 1,
                      ),
                      decoration: ShapeDecoration(
                        color: st.actionFill,
                        shape: const StadiumBorder(),
                      ),
                      child: Text(
                        b,
                        textAlign: TextAlign.center,
                        style: st.tiny.copyWith(color: st.onActionFill),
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
              style: st.railLabel.copyWith(
                color: st.text,
                shadows: st.textShadow,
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

/// "Commandeti": the buyer's running order in this live, or what buying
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
      backgroundColor: LiveRoomStyle.of(context).glass,
      foregroundColor: LiveRoomStyle.of(context).text,
      fixedSize: const Size(40, 40),
    ),
    icon: Icon(icon, size: 26),
    onPressed: onPressed,
  );
}

// ----------------------------------------------------- the product on show --

/// Who leads, the product on show and the buyer's buttons. Which buttons
/// show depends on how the seller set the product up (owner, 18 Dec 2026):
/// see [buyerPanelFor].
class _ItemOnShow extends ConsumerWidget {
  const _ItemOnShow({required this.liveId});

  final String liveId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final st = LiveRoomStyle.of(context);
    final item = ref.watch(pinnedItemProvider(liveId)).value;
    final latest = ref.watch(latestAuctionProvider(liveId)).value;
    final me = ref.watch(currentUserProvider).value?.id;
    final auction = item != null && latest?.itemId == item.id ? latest : null;
    final mine = me == null
        ? null
        : ref
              .watch(myPurchasesInLiveProvider(buyerId: me, liveId: liveId))
              .value;
    final myPreBid = item == null
        ? null
        : ref.watch(myPreBidsProvider(liveId)).value?[item.id];
    final orders = ref.watch(buyerOrdersProvider).value ?? const [];
    final panel = buyerPanelFor(
      me: me,
      item: item,
      auction: auction,
      giveawayOn: ref.watch(liveGiveawayProvider(liveId)).value != null,
      verifiedOnly:
          ref.watch(liveProvider(liveId)).value?.verifiedBuyersOnly ?? false,
      iAmVerified: isVerifiedBuyer(orders.map((o) => o.order)),
      myPlace: mine?.where((p) => p.itemId == item?.id).lastOrNull?.status,
      preBiddingOpen:
          item != null &&
          (ref.watch(preBiddingItemsProvider(liveId)).value ?? const {})
              .contains(item.id),
      hasPreBid: myPreBid != null,
    );
    if (item == null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: panel == BuyerPanel.giveaway
            ? _StatePill(
                key: const Key('buyerGiveaway'),
                icon: Icons.redeem,
                text: l10n.buyerGiveaway,
              )
            : Text(
                l10n.requestNoPinned,
                textAlign: TextAlign.center,
                style: TextStyle(color: st.textMuted, shadows: st.textShadow),
              ),
      );
    }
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
          _Dock(
            children: [
              _ItemCard(item: item, auction: auction),
              if (panel != BuyerPanel.hidden) ...[
                const SizedBox(height: 12),
                _BuyerActions(
                  panel: panel,
                  liveId: liveId,
                  item: item,
                  auction: auction,
                  me: me,
                  myPreBidMillimes: myPreBid?.maxMillimes,
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

/// The buttons for one [BuyerPanel]. Every state takes the same height, so
/// nothing jumps when the seller moves on.
class _BuyerActions extends ConsumerStatefulWidget {
  const _BuyerActions({
    required this.panel,
    required this.liveId,
    required this.item,
    required this.auction,
    required this.me,
    required this.myPreBidMillimes,
  });

  final BuyerPanel panel;
  final String liveId;
  final SellerItem item;
  final Auction? auction;
  final String? me;
  final int? myPreBidMillimes;

  @override
  ConsumerState<_BuyerActions> createState() => _BuyerActionsState();
}

class _BuyerActionsState extends ConsumerState<_BuyerActions> {
  bool _sending = false;

  Future<void> _busy(Future<void> Function() action) async {
    setState(() => _sending = true);
    await action();
    if (mounted) setState(() => _sending = false);
  }

  Future<void> _buy() => _busy(
    () => buyNowAndTell(
      context,
      ref,
      liveId: widget.liveId,
      itemId: widget.item.id,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final st = LiveRoomStyle.of(context);
    final item = widget.item;
    final price = formatMillimes(item.priceMillimes);
    return switch (widget.panel) {
      BuyerPanel.hidden ||
      BuyerPanel.nothingOnShow ||
      BuyerPanel.giveaway => const SizedBox.shrink(),
      BuyerPanel.buyNow => _WithPrivacyNote(
        child: _ActionRow(
          side: OutlinedButton(
            key: const Key('pinnedOffer'),
            style: st.sideButton(Theme.of(context).textTheme.labelLarge),
            onPressed: _sending
                ? null
                : () => unawaited(
                    makeOfferFlow(
                      context,
                      ref,
                      liveId: widget.liveId,
                      item: item,
                    ),
                  ),
            child: _SideLabel(l10n.offerMake, icon: Icons.local_offer_outlined),
          ),
          main: FilledButton(
            key: const Key('buyNow'),
            style: st.mainButton(Theme.of(context).textTheme.labelLarge),
            onPressed: _sending ? null : () => unawaited(_buy()),
            child: _MainLabel(
              l10n.liveBuyAction(price),
              icon: Icons.shopping_bag_outlined,
            ),
          ),
        ),
      ),
      BuyerPanel.joinLine => _WithPrivacyNote(
        hint: l10n.buyerJoinLineHint,
        child: _ActionRow(
          main: FilledButton(
            key: const Key('buyNow'),
            style: st.mainButton(Theme.of(context).textTheme.labelLarge),
            onPressed: _sending ? null : () => unawaited(_buy()),
            child: _MainLabel(
              l10n.buyerJoinLine(price),
              icon: Icons.group_add_outlined,
            ),
          ),
        ),
      ),
      BuyerPanel.holding => _ActionRow(
        main: FilledButton(
          key: const Key('finishOrder'),
          style: st.mainButton(Theme.of(context).textTheme.labelLarge),
          onPressed: () => unawaited(
            showModalBottomSheet<void>(
              useRootNavigator: true,
              context: context,
              showDragHandle: true,
              // Tall enough for the order on a small phone.
              isScrollControlled: true,
              useSafeArea: true,
              builder: (_) => _WalletSheet(liveId: widget.liveId),
            ),
          ),
          child: _MainLabel(
            l10n.buyerHolding,
            icon: Icons.receipt_long_outlined,
          ),
        ),
      ),
      BuyerPanel.preBid => _ActionRow(
        main: FilledButton(
          key: const Key('pinnedPreBid'),
          style: st.mainButton(Theme.of(context).textTheme.labelLarge),
          onPressed: _sending
              ? null
              : () => unawaited(
                  _busy(
                    () => preBidFlow(
                      context,
                      ref,
                      liveId: widget.liveId,
                      item: item,
                      current: widget.myPreBidMillimes,
                    ),
                  ),
                ),
          child: _MainLabel(
            icon: Icons.gavel,
            switch (widget.myPreBidMillimes) {
              final max? => l10n.buyerPreBidMine(formatMillimes(max)),
              null => l10n.buyerPreBid(price),
            },
          ),
        ),
      ),
      BuyerPanel.bidding => _AuctionButtons(
        auction: widget.auction!,
        bidderId: widget.me!,
      ),
      BuyerPanel.waitingInLine => _StatePill(
        key: const Key('buyerWaiting'),
        icon: Icons.hourglass_top,
        text: l10n.buyerWaiting,
      ),
      BuyerPanel.soldOut => _StatePill(
        key: const Key('buyerSoldOut'),
        icon: Icons.block,
        text: l10n.buyerSoldOut,
      ),
      BuyerPanel.auctionSoon => _StatePill(
        key: const Key('buyerAuctionSoon'),
        icon: Icons.gavel,
        text: l10n.buyerAuctionSoon,
      ),
      BuyerPanel.auctionOver => _StatePill(
        key: const Key('buyerAuctionOver'),
        icon: Icons.flag_outlined,
        text: l10n.buyerAuctionOver,
      ),
      BuyerPanel.verifiedOnly => _StatePill(
        key: const Key('buyerVerifiedOnly'),
        icon: Icons.verified_user_outlined,
        text: l10n.buyerVerifiedOnly,
      ),
    };
  }
}

/// The second action on the left (two parts of the width), the main one on
/// the right (three parts) under the thumb. Without a second action the main
/// one takes the row.
class _ActionRow extends StatelessWidget {
  const _ActionRow({required this.main, this.side});

  final Widget main;
  final Widget? side;

  @override
  Widget build(BuildContext context) {
    final st = LiveRoomStyle.of(context);
    final second = side;
    if (second == null) return main;
    return Row(
      children: [
        Expanded(flex: 2, child: second),
        SizedBox(width: st.actionGap),
        Expanded(flex: 3, child: main),
      ],
    );
  }
}

/// A state where nothing can be pressed: an icon and a word, never colour
/// alone, at the height of the buttons.
class _StatePill extends StatelessWidget {
  const _StatePill({required this.icon, required this.text, super.key});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final st = LiveRoomStyle.of(context);
    return Semantics(
      container: true,
      label: text,
      child: ExcludeSemantics(
        child: Container(
          height: st.actionHeight,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: st.stateFill,
            borderRadius: BorderRadius.circular(st.buttonRadius),
            border: Border.all(color: st.hairline),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 18, color: st.textMuted),
              const SizedBox(width: 8),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    text,
                    maxLines: 1,
                    style: st.stateLabel.copyWith(color: st.onStateFill),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The dark glass card at the bottom: the product on show and, under it,
/// what the buyer can do with it, read as one block over the video.
class _Dock extends StatelessWidget {
  const _Dock({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final st = LiveRoomStyle.of(context);
    return Container(
      key: const Key('liveDock'),
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
      decoration: BoxDecoration(
        color: st.dock,
        borderRadius: BorderRadius.circular(st.dockRadius),
        border: Border.all(color: st.hairline, width: 0.6),
        boxShadow: st.raisedShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: children,
      ),
    );
  }
}

/// Buy buttons with the line that the seller sees the buyer's name and
/// phone (owner, 18 Dec 2026), and an optional hint above them.
class _WithPrivacyNote extends StatelessWidget {
  const _WithPrivacyNote({required this.child, this.hint});

  final Widget child;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final st = LiveRoomStyle.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (hint case final h?) ...[
          Row(
            key: const Key('joinLineHint'),
            children: [
              Icon(Icons.info_outline, size: 14, color: st.textMuted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(h, style: st.meta.copyWith(color: st.textMuted)),
              ),
            ],
          ),
          const SizedBox(height: 8),
        ],
        child,
        const SizedBox(height: 8),
        const BuyNowPrivacyNote(compact: true),
      ],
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
    final st = LiveRoomStyle.of(context);
    final style = st.headline.copyWith(color: st.text, shadows: st.textShadow);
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
        style: style.copyWith(color: st.textMuted),
      );
    }
    return Row(
      key: const Key('auctionLeader'),
      children: [
        CircleAvatar(
          radius: 11,
          backgroundColor: st.actionFill,
          foregroundColor: st.onActionFill,
          child: Text(
            name.isEmpty ? '?' : name.characters.first.toUpperCase(),
            style: st.initial,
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

/// The product on show inside the dock: picture or code on the left; its
/// selling type, name and details in the middle; the price, its second line,
/// the countdown and the heart on the right.
class _ItemCard extends StatelessWidget {
  const _ItemCard({required this.item, required this.auction});

  final SellerItem item;
  final Auction? auction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final st = LiveRoomStyle.of(context);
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
    final muted = st.meta.copyWith(color: st.textMuted);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(st.buttonRadius),
          child: Container(
            width: 60,
            height: 60,
            color: st.actionFill,
            alignment: Alignment.center,
            child: photo == null
                ? Text(
                    formatProductCode(item.code),
                    style: st.itemCode.copyWith(color: st.onActionFill),
                  )
                : Image(image: photo, fit: BoxFit.cover, width: 60, height: 60),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _TypeChip(item: item, auction: a),
              const SizedBox(height: 4),
              Text(
                item.title,
                key: const Key('liveItemTitle'),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: st.itemTitle.copyWith(color: st.text),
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
            ],
          ),
        ),
        const SizedBox(width: 8),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 118),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatMillimes(price),
                key: Key(a == null ? 'livePrice' : 'auctionPrice'),
                style: st.itemPrice.copyWith(color: st.text),
              ),
              Text(
                second,
                textAlign: TextAlign.end,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: muted,
              ),
              Text(l10n.liveDeliveryExtra, style: muted),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (running) AuctionCountdown(auction: a!, compact: true),
                    BookmarkButton(
                      itemId: item.id,
                      heart: true,
                      color: st.text,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// How the seller sells the product, as a small tag: fixed price, auction
/// to come, auction now (with a red dot, the live colour) or auction over.
/// Icon and word, never colour alone.
class _TypeChip extends StatelessWidget {
  const _TypeChip({required this.item, required this.auction});

  final SellerItem item;
  final Auction? auction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final st = LiveRoomStyle.of(context);
    final a = auction;
    final (icon, text, live) = switch (item.sellingMethod) {
      SellingMethod.fixedPrice => (
        Icons.sell_outlined,
        l10n.chipFixedPrice,
        false,
      ),
      SellingMethod.auction when a == null => (
        Icons.gavel,
        l10n.chipAuction,
        false,
      ),
      SellingMethod.auction when a!.status == AuctionStatus.running => (
        Icons.gavel,
        l10n.chipAuctionNow,
        true,
      ),
      SellingMethod.auction => (
        Icons.flag_outlined,
        l10n.chipAuctionOver,
        false,
      ),
    };
    return Container(
      key: const Key('sellingTypeChip'),
      padding: const EdgeInsetsDirectional.fromSTEB(6, 2, 8, 2),
      decoration: ShapeDecoration(color: st.chip, shape: const StadiumBorder()),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (live) ...[
            Container(
              width: 7,
              height: 7,
              decoration: BoxDecoration(
                color: st.accent,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 4),
          ],
          Icon(icon, size: 12, color: st.text),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: st.chipLabel.copyWith(color: st.text),
            ),
          ),
        ],
      ),
    );
  }
}

/// The second action's label: an icon and one line, shrunk to fit.
class _SideLabel extends StatelessWidget {
  const _SideLabel(this.text, {required this.icon});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Icon(icon, size: 18),
      const SizedBox(width: 6),
      Flexible(
        child: FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1)),
      ),
    ],
  );
}

/// The main action's label: what pressing it does, with its icon first.
class _MainLabel extends StatelessWidget {
  const _MainLabel(this.text, {required this.icon});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: [
      Icon(icon, size: 20),
      const SizedBox(width: 8),
      Flexible(
        child: FittedBox(fit: BoxFit.scaleDown, child: Text(text, maxLines: 1)),
      ),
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
    final st = LiveRoomStyle.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (auto != null)
          Text(
            l10n.autoBidMine(formatMillimes(auto.maxMillimes)),
            key: const Key('autoBidMine'),
            style: TextStyle(color: st.textMuted, shadows: st.textShadow),
          ),
        _ActionRow(
          side: OutlinedButton(
            key: const Key('liveMaxBid'),
            style: st.sideButton(Theme.of(context).textTheme.labelLarge),
            onPressed: _sending
                ? null
                : () => unawaited(
                    showModalBottomSheet<void>(
                      useRootNavigator: true,
                      context: context,
                      isScrollControlled: true,
                      showDragHandle: true,
                      builder: (_) => _BidSheet(
                        auction: widget.auction,
                        bidderId: widget.bidderId,
                      ),
                    ),
                  ),
            child: _SideLabel(l10n.liveMaxBid, icon: Icons.tune),
          ),
          main: FilledButton(
            key: const Key('bidMin'),
            style: st.mainButton(Theme.of(context).textTheme.labelLarge),
            onPressed: _sending || leading ? null : () => _bid(next),
            child: _MainLabel(
              l10n.auctionBidButton(formatMillimes(next)),
              icon: Icons.gavel,
            ),
          ),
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
    final st = LiveRoomStyle.of(context);
    return Text(
      text,
      key: const Key('myBuyStatus'),
      style: st.headline.copyWith(color: st.text, shadows: st.textShadow),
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
    final st = LiveRoomStyle.of(context);
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Chip(
        backgroundColor: onAir ? st.accent : null,
        side: onAir ? BorderSide.none : null,
        label: Text(
          text,
          overflow: TextOverflow.ellipsis,
          style: onAir
              ? TextStyle(color: st.text, fontWeight: FontWeight.w700)
              : null,
        ),
      ),
    );
  }
}
