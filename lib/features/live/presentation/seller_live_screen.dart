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
import 'package:souk_live/features/live/domain/live_connection_state.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/live/presentation/broadcast_controls.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/live/presentation/live_room_screen.dart';
import 'package:souk_live/features/live/presentation/live_video_view.dart';
import 'package:souk_live/features/purchases/presentation/product_line_card.dart';
import 'package:souk_live/features/seller_items/domain/pin_rule.dart';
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
        context.go(AppRoutes.studio);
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
                if (onAir && live != null)
                  Align(
                    alignment: Alignment.topLeft,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: OnAirStats(live: live),
                    ),
                  ),
                Align(
                  alignment: Alignment.topRight,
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
                      child: BroadcastControlsBar(liveId: widget.liveId),
                    ),
                  ),
              ],
            ),
          ),
          if (onAir && live != null)
            _PinRow(liveId: widget.liveId, sellerId: live.sellerId),
          Expanded(flex: 2, child: _BuyersPanel(liveId: widget.liveId)),
        ],
      ),
    );
  }
}

/// The seller's products; tapping one shows it to buyers. Products missing a
/// code, a price or a quantity are greyed out and cannot be pinned (FE-31).
class _PinRow extends ConsumerWidget {
  const _PinRow({required this.liveId, required this.sellerId});

  final String liveId;
  final String sellerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final items = [...?ref.watch(sellerItemsProvider(sellerId)).value]
      ..sort((a, b) => a.code.compareTo(b.code));
    final pinned = ref.watch(pinnedItemProvider(liveId)).value;
    return SizedBox(
      height: 56,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        children: [
          for (final item in items)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: _PinChip(
                liveId: liveId,
                item: item,
                pinned: pinned?.id == item.id,
                l10n: l10n,
              ),
            ),
        ],
      ),
    );
  }
}

class _PinChip extends ConsumerWidget {
  const _PinChip({
    required this.liveId,
    required this.item,
    required this.pinned,
    required this.l10n,
  });

  final String liveId;
  final SellerItem item;
  final bool pinned;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ready = canPin(item);
    return ChoiceChip(
      key: Key('pin-${item.id}'),
      avatar: Icon(pinned ? Icons.push_pin : Icons.push_pin_outlined, size: 18),
      label: Text('${formatProductCode(item.code)} ${item.title}'),
      tooltip: ready
          ? (pinned ? l10n.pinnedLabel : l10n.pinButton)
          : pinReadinessLabel(l10n, item),
      selected: pinned,
      onSelected: (_) => unawaited(
        ref
            .read(liveRepositoryProvider)
            .pinItem(liveId: liveId, itemId: item.id)
            .then((result) {
              if (result case Err(:final failure) when context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(failureText(l10n, failure))),
                );
              }
            }),
      ),
    );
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
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
          child: Text(
            l10n.buyersPanelTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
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
