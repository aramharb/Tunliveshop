import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/theme/live_room_style.dart';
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

/// The seller on air (owner, 28 Dec 2026): the camera fills the whole screen
/// and every control floats over it in a see-through layer.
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

  /// Watches nothing, so chat, sales and viewer counts never rebuild the
  /// video (FE-13). The layer is its own Scaffold: the keyboard and the
  /// messages move the controls, never the video.
  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
      ),
      child: Material(
        color: LiveRoomStyle.of(context).backdrop,
        child: Stack(
          fit: StackFit.expand,
          children: [
            RepaintBoundary(child: LiveVideoView(liveId: widget.liveId)),
            _SellerLayer(
              liveId: widget.liveId,
              onEndLive: () => unawaited(_endLive()),
            ),
          ],
        ),
      ),
    );
  }
}

/// The lists that open over the lower part of the video.
enum _SellerPanel { buyers, offers, audience }

/// Everything over the video: the top bar, the side column, the chat and the
/// product on show. After the live ends, the chat and the lists stay.
class _SellerLayer extends ConsumerStatefulWidget {
  const _SellerLayer({required this.liveId, required this.onEndLive});

  final String liveId;
  final VoidCallback onEndLive;

  @override
  ConsumerState<_SellerLayer> createState() => _SellerLayerState();
}

class _SellerLayerState extends ConsumerState<_SellerLayer> {
  _SellerPanel? _panel;

  String get liveId => widget.liveId;

  void _open(_SellerPanel? panel) => setState(() => _panel = panel);

  /// The cards, chips, sheets and messages of the live, see-through over the
  /// video. Sheets opened from here (live shop, numbers) take it with them.
  static ThemeData _overVideo(ThemeData theme, LiveRoomStyle st) =>
      theme.copyWith(
        // Chips paint this under their own colour.
        canvasColor: Colors.transparent,
        colorScheme: theme.colorScheme.copyWith(tertiaryContainer: st.dock),
        cardTheme: theme.cardTheme.copyWith(color: st.dock),
        chipTheme: theme.chipTheme.copyWith(backgroundColor: st.dock),
        bottomSheetTheme: theme.bottomSheetTheme.copyWith(
          backgroundColor: st.panel,
          modalBackgroundColor: st.panel,
        ),
        // Messages float above the product and the comment box.
        snackBarTheme: theme.snackBarTheme.copyWith(
          behavior: SnackBarBehavior.floating,
          insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 140),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final live = ref.watch(liveProvider(liveId)).value;
    final onAir = live?.status == LiveStatus.live;
    final connection = ref
        .watch(liveConnectionProvider(liveId, asSeller: true))
        .value;
    final cameraOn = ref.watch(
      broadcastProvider(liveId).select((c) => c.cameraOn),
    );
    final stream = ref.watch(liveStreamServiceProvider(liveId));
    // Fake buyers run only while this screen is open and the live is on.
    if (onAir) ref.watch(fakeBuyerSimulatorProvider(liveId));
    // Kept warm so the buyers list opens filled.
    ref.watch(livePurchasesProvider(liveId).select((_) => null));

    final st = LiveRoomStyle.of(context);
    final theme = _overVideo(Theme.of(context), st);
    final typing = MediaQuery.viewInsetsOf(context).bottom > 0;
    final state = onAir
        ? connection ?? const LiveConnecting()
        : const LiveEnded();

    return PopScope(
      canPop: _panel == null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _open(null);
      },
      child: Theme(
        data: theme,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Stack(
            fit: StackFit.expand,
            children: [
              if (!cameraOn) const CameraOffNotice(),
              const _Shade(),
              if (onAir) ReactionLayer(liveId: liveId),
              if (onAir && connection is LiveReconnecting)
                const ReconnectMessage(),
              SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _SellerTopBar(
                      title: live?.title ?? '',
                      state: state,
                      onEndLive: onAir ? widget.onEndLive : null,
                    ),
                    Expanded(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                if (onAir && live != null && !typing)
                                  Padding(
                                    padding: const EdgeInsetsDirectional.only(
                                      start: 12,
                                    ),
                                    // Low chips, so the video stays clear.
                                    child: Theme(
                                      data: theme.copyWith(
                                        materialTapTargetSize:
                                            MaterialTapTargetSize.shrinkWrap,
                                        chipTheme: theme.chipTheme.copyWith(
                                          labelStyle: theme.chipTheme.labelStyle
                                              ?.merge(st.meta),
                                          labelPadding:
                                              const EdgeInsets.symmetric(
                                                horizontal: 3,
                                              ),
                                          padding: const EdgeInsets.all(4),
                                        ),
                                      ),
                                      child: OnAirStats(live: live),
                                    ),
                                  ),
                                if (state is! LiveOnAir)
                                  Center(child: LiveStateBanner(state: state)),
                                if (onAir && cameraOn)
                                  Align(
                                    alignment: AlignmentDirectional.centerStart,
                                    child: Padding(
                                      padding:
                                          const EdgeInsetsDirectional.fromSTEB(
                                            12,
                                            6,
                                            0,
                                            0,
                                          ),
                                      child: FaceMaskStatus(
                                        state: stream.faceMask,
                                        reason: () => stream.faceMaskFailure,
                                        onRetry: () =>
                                            stream.setFaceMask(on: true),
                                      ),
                                    ),
                                  ),
                                Expanded(
                                  child: _ChatAndProduct(
                                    live: live,
                                    liveId: liveId,
                                    onAir: onAir,
                                    typing: typing,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Hidden, not removed, while typing: a dialog opened
                          // from here still needs it when it closes.
                          Visibility(
                            visible: !typing,
                            maintainState: true,
                            child: _SellerRail(
                              liveId: liveId,
                              onAir: onAir,
                              onOpen: _open,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              AnimatedSwitcher(
                duration: LiveRoomStyle.motion(context, st.overlayIn),
                child: switch (_panel) {
                  null => const SizedBox.shrink(),
                  final panel => _PanelOverVideo(
                    key: ValueKey(panel),
                    panel: panel,
                    liveId: liveId,
                    onAir: onAir,
                    onClose: () => _open(null),
                  ),
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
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

/// Back, the live's title, the "live" badge and "end the live".
class _SellerTopBar extends StatelessWidget {
  const _SellerTopBar({
    required this.title,
    required this.state,
    required this.onEndLive,
  });

  final String title;
  final LiveConnectionState state;

  /// Null once the live is over.
  final VoidCallback? onEndLive;

  void _back(BuildContext context) {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(AppRoutes.goLive);
    }
  }

  @override
  Widget build(BuildContext context) {
    final st = LiveRoomStyle.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        children: [
          IconButton(
            key: const Key('sellerLiveBack'),
            tooltip: MaterialLocalizations.of(context).backButtonTooltip,
            style: IconButton.styleFrom(
              backgroundColor: st.dock,
              foregroundColor: st.text,
            ),
            icon: const BackButtonIcon(),
            onPressed: () => _back(context),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: ShapeDecoration(
                  color: st.dock,
                  shape: const StadiumBorder(),
                ),
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: st.headline.copyWith(color: st.text),
                ),
              ),
            ),
          ),
          if (state is LiveOnAir)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 100),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: LiveStateBanner(state: state),
              ),
            ),
          const SizedBox(width: 6),
          if (onEndLive case final end?)
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 130),
              child: TextButton(
                key: const Key('endLive'),
                style: TextButton.styleFrom(
                  backgroundColor: st.dock,
                  foregroundColor: st.text,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                ),
                onPressed: end,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    AppLocalizations.of(context).endLiveButton,
                    maxLines: 1,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The chat and its input, then the auction or flash sale, then the product
/// on show. On a short screen the top of it scrolls instead of overflowing.
class _ChatAndProduct extends StatelessWidget {
  const _ChatAndProduct({
    required this.live,
    required this.liveId,
    required this.onAir,
    required this.typing,
  });

  final LiveSession? live;
  final String liveId;
  final bool onAir;
  final bool typing;

  @override
  Widget build(BuildContext context) {
    final current = live;
    return LayoutBuilder(
      builder: (context, box) => SingleChildScrollView(
        reverse: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: (box.maxHeight * 0.5).clamp(130, 280),
              margin: const EdgeInsetsDirectional.only(start: 12),
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: LiveRoomStyle.of(context).dock,
                borderRadius: BorderRadius.circular(
                  LiveRoomStyle.of(context).panelRadius,
                ),
              ),
              child: LiveChatList(
                liveId: liveId,
                asSeller: true,
                onVideo: true,
              ),
            ),
            if (onAir)
              Container(
                margin: const EdgeInsetsDirectional.only(start: 12, top: 4),
                decoration: BoxDecoration(
                  color: LiveRoomStyle.of(context).dock,
                  borderRadius: BorderRadius.circular(
                    LiveRoomStyle.of(context).railRadius,
                  ),
                ),
                child: ChatInput(liveId: liveId, onVideo: true),
              ),
            if (onAir && current != null)
              // Makes room for the keyboard, but stays alive: the "start the
              // auction again" dialog needs it when it closes.
              Visibility(
                visible: !typing,
                maintainState: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Both at once scroll here, so they never push the
                    // comment box off a small screen.
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: (box.maxHeight * 0.45).clamp(150, 320),
                      ),
                      child: SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            AuctionPanel(liveId: liveId, asSeller: true),
                            FlashSalePanel(liveId: liveId, asSeller: true),
                          ],
                        ),
                      ),
                    ),
                    SellerShowRow(live: current, onVideo: true),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The side column: the shop and the lists, then the camera controls.
class _SellerRail extends ConsumerWidget {
  const _SellerRail({
    required this.liveId,
    required this.onAir,
    required this.onOpen,
  });

  final String liveId;
  final bool onAir;
  final ValueChanged<_SellerPanel> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final waiting = _waitingOffers(ref, liveId);
    return SizedBox(
      width: 68,
      child: SingleChildScrollView(
        padding: const EdgeInsets.only(top: 6, bottom: 8),
        child: Column(
          children: [
            if (onAir)
              _SellerRailButton(
                key: const Key('openLiveShop'),
                icon: Icons.storefront,
                label: l10n.liveShopLabel,
                onTap: () => unawaited(
                  showLiveShop(context, liveId: liveId, asSeller: true),
                ),
              ),
            _SellerRailButton(
              key: const Key('tab-buyers'),
              icon: Icons.receipt_long_outlined,
              label: l10n.buyersPanelTitle,
              onTap: () => onOpen(_SellerPanel.buyers),
            ),
            _SellerRailButton(
              key: const Key('tab-offers'),
              icon: Icons.local_offer_outlined,
              label: l10n.sellerOffersTab,
              badge: waiting,
              onTap: () => onOpen(_SellerPanel.offers),
            ),
            _SellerRailButton(
              key: const Key('tab-audience'),
              icon: Icons.groups_outlined,
              label: l10n.audienceTab,
              onTap: () => onOpen(_SellerPanel.audience),
            ),
            if (onAir) BroadcastControlsBar(liveId: liveId),
          ],
        ),
      ),
    );
  }
}

class _SellerRailButton extends StatelessWidget {
  const _SellerRailButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge = 0,
    super.key,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  /// Shown on the icon when above zero.
  final int badge;

  @override
  Widget build(BuildContext context) {
    final st = LiveRoomStyle.of(context);
    return Semantics(
      button: true,
      label: badge == 0 ? label : '$label ($badge)',
      excludeSemantics: true,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
        child: Material(
          color: st.dock,
          borderRadius: BorderRadius.circular(st.cardRadius),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(st.cardRadius),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Column(
                children: [
                  Badge(
                    isLabelVisible: badge > 0,
                    label: Text('$badge'),
                    child: Icon(icon, size: 22, color: st.text),
                  ),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      maxLines: 1,
                      style: st.railLabel.copyWith(
                        color: st.text,
                        shadows: st.textShadow,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// One list over the lower part of the video. A tap above it, the close
/// button or the phone's back button closes it.
class _PanelOverVideo extends StatelessWidget {
  const _PanelOverVideo({
    required this.panel,
    required this.liveId,
    required this.onAir,
    required this.onClose,
    super.key,
  });

  final _SellerPanel panel;
  final String liveId;
  final bool onAir;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final st = LiveRoomStyle.of(context);
    final material = MaterialLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          flex: 2,
          child: Semantics(
            button: true,
            label: material.closeButtonTooltip,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onClose,
            ),
          ),
        ),
        Expanded(
          flex: 3,
          child: Material(
            key: const Key('sellerPanel'),
            color: st.panel,
            clipBehavior: Clip.antiAlias,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(st.dockRadius),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsetsDirectional.only(start: 16),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(switch (panel) {
                            _SellerPanel.buyers => l10n.buyersPanelTitle,
                            _SellerPanel.offers => l10n.sellerOffersTab,
                            _SellerPanel.audience => l10n.audienceTab,
                          }, style: st.headline.copyWith(color: st.text)),
                        ),
                        IconButton(
                          key: const Key('closeSellerPanel'),
                          tooltip: material.closeButtonTooltip,
                          icon: const Icon(Icons.close),
                          onPressed: onClose,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: switch (panel) {
                      _SellerPanel.buyers => _BuyersPanel(liveId: liveId),
                      _SellerPanel.offers => SellerOffersPanel(liveId: liveId),
                      _SellerPanel.audience => AudiencePanel(
                        liveId: liveId,
                        onAir: onAir,
                      ),
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// The product on show, with the live shop, unpin and next product
/// (scope 2.7). The shop opens over the video, which keeps playing.
class SellerShowRow extends ConsumerWidget {
  const SellerShowRow({required this.live, this.onVideo = false, super.key});

  final LiveSession live;

  /// Over the full-screen video: a see-through box, and no shop button since
  /// the side column has it.
  final bool onVideo;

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
    final row = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Row(
        children: [
          if (!onVideo) ...[
            FilledButton.tonalIcon(
              key: const Key('openLiveShop'),
              icon: const Icon(Icons.storefront),
              label: Text(l10n.liveShop),
              onPressed: () => unawaited(
                showLiveShop(context, liveId: live.id, asSeller: true),
              ),
            ),
            const SizedBox(width: 8),
          ],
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
    if (!onVideo) return row;
    final st = LiveRoomStyle.of(context);
    return Container(
      key: const Key('sellerDock'),
      margin: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      decoration: BoxDecoration(
        color: st.dock,
        borderRadius: BorderRadius.circular(st.dockRadius),
      ),
      child: row,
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

/// Offers still waiting for the seller's answer.
int _waitingOffers(WidgetRef ref, String liveId) {
  final now = ref.read(appClockProvider)();
  return (ref.watch(liveOffersProvider(liveId)).value ?? const [])
      .where((o) => o.status == OfferStatus.pending && o.isOpenAt(now))
      .length;
}

/// "Offres" with the number waiting for an answer.
class _OffersTabLabel extends ConsumerWidget {
  const _OffersTabLabel(this.liveId);

  final String liveId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final waiting = _waitingOffers(ref, liveId);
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
