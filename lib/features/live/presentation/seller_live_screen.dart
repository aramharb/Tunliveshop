import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/app_logger.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/audience/presentation/audience_widgets.dart';
import 'package:souk_live/features/auctions/presentation/auction_widgets.dart';
import 'package:souk_live/features/flash_sales/presentation/flash_sale_widgets.dart';
import 'package:souk_live/features/offers/domain/price_offer.dart';
import 'package:souk_live/features/offers/presentation/offer_providers.dart';
import 'package:souk_live/features/offers/presentation/offer_widgets.dart';
import 'package:souk_live/features/chat/presentation/live_chat_view.dart';
import 'package:souk_live/features/live/domain/live_connection_state.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/live/presentation/broadcast_controls.dart';
import 'package:souk_live/features/live/presentation/face_mask_status.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/live/domain/live_shop.dart';
import 'package:souk_live/features/live/presentation/live_room_screen.dart';
import 'package:souk_live/features/live/presentation/live_shop_sheet.dart';
import 'package:souk_live/features/live/presentation/live_video_view.dart';
import 'package:souk_live/features/live/presentation/seller_control_screen.dart';
import 'package:souk_live/features/purchases/presentation/product_line_card.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// The seller on air: camera, the product on show and who bought what.
class SellerLiveScreen extends ConsumerStatefulWidget {
  const SellerLiveScreen({required this.liveId, super.key});

  final String liveId;

  @override
  ConsumerState<SellerLiveScreen> createState() => _SellerLiveScreenState();
}

class _SellerLiveScreenState extends ConsumerState<SellerLiveScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    unawaited(_setWakelock(on: true));
    // Mute, never unpublish, the camera in the background (FE-16), and
    // bring it back only if the seller left it on.
    _lifecycle = AppLifecycleListener(
      onHide: () => unawaited(_controls.appHidden()),
      onShow: () => unawaited(_controls.appShown()),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    unawaited(_setWakelock(on: false));
    super.dispose();
  }

  Broadcast get _controls =>
      ref.read(broadcastProvider(widget.liveId).notifier);

  static Future<void> _setWakelock({required bool on}) async {
    try {
      await WakelockPlus.toggle(enable: on);
    } on Object catch (error) {
      appLogger.w('Wakelock unavailable', error: error);
    }
  }

  /// Ending cannot be undone, so the seller confirms first (scope 2.6).
  Future<void> _endLive() async {
    final l10n = AppLocalizations.of(context);
    final sure = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.endLiveConfirm),
        content: Text(l10n.endLiveConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const Key('confirmEndLive'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.endLiveYes),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    final result = await ref
        .read(liveRepositoryProvider)
        .endLive(widget.liveId);
    if (!mounted) return;
    switch (result) {
      case Ok():
        context.go(AppRoutes.goLive);
      case Err(:final failure):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(failureText(AppLocalizations.of(context), failure)),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final live = ref.watch(liveProvider(widget.liveId)).value;
    final onAir = live?.status == LiveStatus.live;
    final connection = ref
        .watch(liveConnectionProvider(widget.liveId, asSeller: true))
        .value;
    final cameraOn = ref.watch(
      broadcastProvider(widget.liveId).select((c) => c.cameraOn),
    );
    final stream = ref.watch(liveStreamServiceProvider(widget.liveId));
    // Fake buyers run only while this screen is open and the live is on.
    if (onAir) ref.watch(fakeBuyerSimulatorProvider(widget.liveId));

    return Scaffold(
      appBar: AppBar(
        title: Text(live?.title ?? '', overflow: TextOverflow.ellipsis),
        actions: [
          if (onAir)
            TextButton(
              key: const Key('endLive'),
              onPressed: () => unawaited(_endLive()),
              child: Text(l10n.endLiveButton),
            ),
        ],
      ),
      body: Column(
        children: [
          // The video takes the larger share on any screen size, so the
          // controls and the buyers stay reachable (FE-19).
          Expanded(
            flex: 3,
            child: Stack(
              fit: StackFit.expand,
              children: [
                RepaintBoundary(child: LiveVideoView(liveId: widget.liveId)),
                if (!cameraOn) const CameraOffNotice(),
                if (onAir) ReactionLayer(liveId: widget.liveId),
                if (onAir && live != null)
                  Align(
                    alignment: AlignmentDirectional.topStart,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: OnAirStats(live: live),
                    ),
                  ),
                Align(
                  alignment: AlignmentDirectional.topEnd,
                  child: LiveStateBanner(
                    state: onAir
                        ? connection ?? const LiveConnecting()
                        : const LiveEnded(),
                  ),
                ),
                if (onAir && connection is LiveReconnecting)
                  const ReconnectMessage(),
                if (onAir)
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (cameraOn)
                            FaceMaskStatus(
                              state: stream.faceMask,
                              onNoFace: stream.confirmNoFace,
                            ),
                          BroadcastControlsBar(liveId: widget.liveId),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (onAir && live != null) SellerShowRow(live: live),
          if (onAir) AuctionPanel(liveId: widget.liveId, asSeller: true),
          if (onAir) FlashSalePanel(liveId: widget.liveId, asSeller: true),
          Expanded(
            flex: 2,
            child: SellerLiveTabs(liveId: widget.liveId, onAir: onAir),
          ),
        ],
      ),
    );
  }
}

/// The product on show, with the live shop, unpin and next product
/// (scope 2.7). The shop opens over the video, which keeps playing.
class SellerShowRow extends ConsumerWidget {
  const SellerShowRow({required this.live, super.key});

  final LiveSession live;

  Future<void> _next(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final items = ref.read(sellerItemsProvider(live.sellerId)).value ?? [];
    final current = ref.read(pinnedItemProvider(live.id)).value?.id;
    final next = nextToPin(liveShopProducts(live, items), current);
    if (next == null) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.noNextProduct)));
      return;
    }
    final result = await ref
        .read(liveRepositoryProvider)
        .pinItem(liveId: live.id, itemId: next.id);
    if (result case Err(:final failure)) {
      messenger.showSnackBar(
        SnackBar(content: Text(failureText(l10n, failure))),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final pinned = ref.watch(pinnedItemProvider(live.id)).value;
    // Kept warm so "next" knows the products at once.
    ref.watch(sellerItemsProvider(live.sellerId));
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          FilledButton.tonalIcon(
            key: const Key('openLiveShop'),
            icon: const Icon(Icons.storefront),
            label: Text(l10n.liveShop),
            onPressed: () => unawaited(
              showLiveShop(context, liveId: live.id, asSeller: true),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: pinned == null
                ? Text(l10n.requestNoPinned, overflow: TextOverflow.ellipsis)
                : InputChip(
                    key: const Key('pinnedChip'),
                    avatar: const Icon(Icons.push_pin, size: 18),
                    label: Text(
                      '${formatProductCode(pinned.code)} ${pinned.title}',
                      overflow: TextOverflow.ellipsis,
                    ),
                    deleteIcon: const Icon(
                      Icons.close,
                      key: Key('unpinItem'),
                      size: 18,
                    ),
                    deleteButtonTooltipMessage: l10n.unpinButton,
                    onDeleted: () => unawaited(
                      ref
                          .read(liveRepositoryProvider)
                          .unpinItem(liveId: live.id),
                    ),
                  ),
          ),
          IconButton(
            key: const Key('nextProduct'),
            tooltip: l10n.nextProduct,
            icon: const Icon(Icons.skip_next),
            onPressed: () => unawaited(_next(context, ref)),
          ),
        ],
      ),
    );
  }
}

/// Buyers by product, and the chat with the seller's own messages
/// (scope 2.12). Sales also show in the chat as events.
class SellerLiveTabs extends StatelessWidget {
  const SellerLiveTabs({
    required this.liveId,
    required this.onAir,
    this.withOrders = false,
    super.key,
  });

  final String liveId;
  final bool onAir;

  /// Adds the live's orders, for the controls phone (P4-04).
  final bool withOrders;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DefaultTabController(
      length: withOrders ? 5 : 4,
      child: Column(
        children: [
          TabBar(
            isScrollable: withOrders,
            tabs: [
              Tab(key: const Key('tab-buyers'), text: l10n.buyersPanelTitle),
              Tab(key: const Key('tab-offers'), child: _OffersTabLabel(liveId)),
              Tab(key: const Key('tab-chat'), text: l10n.tabChat),
              Tab(key: const Key('tab-audience'), text: l10n.audienceTab),
              if (withOrders)
                Tab(key: const Key('tab-orders'), text: l10n.liveOrdersTab),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                _BuyersPanel(liveId: liveId),
                SellerOffersPanel(liveId: liveId),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: LiveChatList(liveId: liveId, asSeller: true),
                    ),
                    if (onAir) ChatInput(liveId: liveId),
                  ],
                ),
                AudiencePanel(liveId: liveId, onAir: onAir),
                if (withOrders) LiveOrdersList(liveId: liveId),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// "Offres" with the number waiting for an answer.
class _OffersTabLabel extends ConsumerWidget {
  const _OffersTabLabel(this.liveId);

  final String liveId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final now = ref.read(appClockProvider)();
    final waiting = (ref.watch(liveOffersProvider(liveId)).value ?? const [])
        .where((o) => o.status == OfferStatus.pending && o.isOpenAt(now))
        .length;
    final label = AppLocalizations.of(context).sellerOffersTab;
    return Text(waiting == 0 ? label : '$label ($waiting)');
  }
}

/// Every product bought in this live with its buyers in order.
class _BuyersPanel extends ConsumerWidget {
  const _BuyersPanel({required this.liveId});

  final String liveId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final purchases = ref.watch(livePurchasesProvider(liveId)).value ?? [];
    final byProduct = purchasesByProduct(purchases).entries.toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: byProduct.isEmpty
              ? Center(child: Text(l10n.buyersPanelEmpty))
              : ListView.builder(
                  key: const Key('buyersPanel'),
                  // Newest product first, so new sales show at once.
                  itemCount: byProduct.length,
                  itemBuilder: (context, i) {
                    final entry = byProduct[byProduct.length - 1 - i];
                    return ProductLineCard(
                      key: Key('line-${entry.key}'),
                      itemId: entry.key,
                      line: entry.value,
                    );
                  },
                ),
        ),
      ],
    );
  }
}
