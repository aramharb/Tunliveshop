import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/features/auctions/presentation/auction_widgets.dart';
import 'package:souk_live/features/flash_sales/presentation/flash_sale_widgets.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/live/presentation/broadcast_controls.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/live/presentation/seller_live_screen.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/orders/presentation/order_providers.dart';
import 'package:souk_live/features/orders/presentation/order_widgets.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// The seller's second phone during a live (P4-04): no camera, the same
/// controls as the camera phone (live shop, pin, next product, auctions,
/// flash sales, buyers, offers, chat, audience) and the live's orders.
/// Every action goes through the server, so both phones stay in step.
class SellerControlScreen extends ConsumerWidget {
  const SellerControlScreen({required this.liveId, super.key});

  final String liveId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final live = ref.watch(liveProvider(liveId)).value;
    final onAir = live?.status == LiveStatus.live;
    return Scaffold(
      appBar: AppBar(
        title: Text(live?.title ?? '', overflow: TextOverflow.ellipsis),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(24),
          child: Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              key: const Key('controlsBanner'),
              onAir ? l10n.controlsBanner : l10n.liveEnded,
            ),
          ),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (onAir && live != null) ...[
            Padding(
              padding: const EdgeInsets.all(8),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: OnAirStats(live: live),
              ),
            ),
            SellerShowRow(live: live),
            AuctionPanel(liveId: liveId, asSeller: true),
            FlashSalePanel(liveId: liveId, asSeller: true),
          ],
          Expanded(
            child: SellerLiveTabs(
              liveId: liveId,
              onAir: onAir,
              withOrders: true,
            ),
          ),
        ],
      ),
    );
  }
}

/// The orders made in this live, newest first, each opening its details.
class LiveOrdersList extends ConsumerWidget {
  const LiveOrdersList({required this.liveId, super.key});

  final String liveId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final orders = [
      for (final o in ref.watch(sellerOrdersProvider).value ?? const [])
        if (o.order.liveId == liveId) o,
    ]..sort((a, b) => b.order.number.compareTo(a.order.number));
    if (orders.isEmpty) return Center(child: Text(l10n.liveOrdersEmpty));
    return ListView.builder(
      key: const Key('liveOrders'),
      itemCount: orders.length,
      itemBuilder: (context, i) {
        final o = orders[i];
        return ListTile(
          key: Key('liveOrder-${o.order.id}'),
          title: Text(
            '${formatOrderNumber(o.order.number)} · ${o.buyerName}',
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            '${orderStatusLabel(l10n, o.order.status)} · '
            '${l10n.orderRunning(o.itemCount, formatMillimes(o.subtotalMillimes))}',
          ),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => unawaited(context.push(AppRoutes.orderFor(o.order.id))),
        );
      },
    );
  }
}
