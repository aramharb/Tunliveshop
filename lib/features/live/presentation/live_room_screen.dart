import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/theme.dart';
import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/audience/presentation/audience_widgets.dart';
import 'package:souk_live/features/auctions/presentation/auction_widgets.dart';
import 'package:souk_live/features/flash_sales/presentation/flash_sale_widgets.dart';
import 'package:souk_live/features/offers/presentation/offer_widgets.dart';
import 'package:souk_live/features/chat/presentation/live_chat_view.dart';
import 'package:souk_live/features/live/domain/live_connection_state.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/live/presentation/buy_now_action.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/live/presentation/live_shop_sheet.dart';
import 'package:souk_live/features/live/presentation/live_video_view.dart';
import 'package:souk_live/features/orders/presentation/order_widgets.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/social/presentation/social_widgets.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Buyer view of a live: the video, the product on show and "Echri taw".
class LiveRoomScreen extends ConsumerWidget {
  const LiveRoomScreen({required this.liveId, super.key});

  final String liveId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connection = ref
        .watch(liveConnectionProvider(liveId, asSeller: false))
        .value;
    final live = ref.watch(liveProvider(liveId)).value;
    final ended = live?.status == LiveStatus.ended;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(child: LiveVideoView(liveId: liveId)),
          if (!ended) ReactionLayer(liveId: liveId),
          if (!ended) ViewerHeartbeat(liveId: liveId),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _TopBar(
                  live: live,
                  state: ended
                      ? const LiveEnded()
                      : connection ?? const LiveConnecting(),
                ),
                Expanded(
                  child: ended
                      ? const SizedBox.shrink()
                      : LiveChatList(
                          liveId: liveId,
                          asSeller: false,
                          onVideo: true,
                        ),
                ),
                if (!ended)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        Flexible(child: CurrentOrderChip(liveId: liveId)),
                        const Spacer(),
                        FilledButton.icon(
                          key: const Key('openLiveShop'),
                          icon: const Icon(Icons.storefront),
                          label: Text(AppLocalizations.of(context).liveShop),
                          onPressed: () => unawaited(
                            showLiveShop(
                              context,
                              liveId: liveId,
                              asSeller: false,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (!ended) AuctionPanel(liveId: liveId, asSeller: false),
                if (!ended) FlashSalePanel(liveId: liveId, asSeller: false),
                if (!ended) PollCard(liveId: liveId, asSeller: false),
                if (!ended) BuyerOffersPanel(liveId: liveId),
                if (!ended) _PinnedItemPanel(liveId: liveId),
                if (!ended) ViewerNotices(liveId: liveId),
                if (!ended) ChatInput(liveId: liveId, onVideo: true),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends ConsumerWidget {
  const _TopBar({required this.live, required this.state});

  final LiveSession? live;
  final LiveConnectionState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final current = live;
    final seller = current == null
        ? ''
        : ref.watch(userNameProvider(current.sellerId));
    return Row(
      children: [
        IconButton(
          color: Colors.white,
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                current?.title ?? '',
                style: const TextStyle(color: Colors.white),
                overflow: TextOverflow.ellipsis,
              ),
              if (seller.isNotEmpty)
                GestureDetector(
                  key: const Key('openShop'),
                  onTap: () => unawaited(
                    context.push(AppRoutes.shopFor(current!.sellerId)),
                  ),
                  child: Text(
                    l10n.sellerBy(seller),
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      decoration: TextDecoration.underline,
                      decorationColor: Colors.white70,
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (current != null && state is! LiveEnded)
          _SyncedViewers(liveId: current.id),
        if (current != null)
          ShareLinkButton.live(
            liveId: current.id,
            name: current.title,
            color: Colors.white,
          ),
        Flexible(child: LiveStateBanner(state: state)),
      ],
    );
  }
}

/// Viewers, from the synced live state; greyed while it may be behind.
class _SyncedViewers extends ConsumerWidget {
  const _SyncedViewers({required this.liveId});

  final String liveId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(liveSyncProvider(liveId)).value;
    if (state == null) return const SizedBox.shrink();
    return Opacity(
      key: const Key('syncedViewers'),
      opacity: state.stale ? 0.5 : 1,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.visibility, size: 16, color: Colors.white),
          const SizedBox(width: 4),
          Text(
            '${state.viewerCount}',
            style: const TextStyle(color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _PinnedItemPanel extends ConsumerStatefulWidget {
  const _PinnedItemPanel({required this.liveId});

  final String liveId;

  @override
  ConsumerState<_PinnedItemPanel> createState() => _PinnedItemPanelState();
}

class _PinnedItemPanelState extends ConsumerState<_PinnedItemPanel> {
  bool _sending = false;

  Future<void> _buyNow(SellerItem item) async {
    setState(() => _sending = true);
    await buyNowAndTell(context, ref, liveId: widget.liveId, itemId: item.id);
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final item = ref.watch(pinnedItemProvider(widget.liveId)).value;
    return Card(
      margin: const EdgeInsets.all(12),
      color: Colors.black.withValues(alpha: 0.6),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: item == null
            ? Text(l10n.requestNoPinned, textAlign: TextAlign.center)
            : Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.pinnedItemTitle,
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                        Text(
                          item.title,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          [
                            formatProductCode(item.code),
                            formatMillimes(item.priceMillimes),
                            ?item.size,
                            if (item.condition case final c?)
                              conditionLabel(l10n, c),
                          ].join(' · '),
                        ),
                        _MyStatus(liveId: widget.liveId, itemId: item.id),
                      ],
                    ),
                  ),
                  if (item.sellingMethod == SellingMethod.fixedPrice)
                    FilledButton(
                      key: const Key('buyNow'),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.live,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: _sending ? null : () => _buyNow(item),
                      child: Text(l10n.buyNow),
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
    return Text(
      text,
      key: const Key('myBuyStatus'),
      style: TextStyle(color: Theme.of(context).colorScheme.primary),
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
