import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/orders/presentation/order_providers.dart';
import 'package:souk_live/features/orders/presentation/order_widgets.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// The buyer's orders (scope 3.10): going on, and previous ones.
class MyOrdersScreen extends ConsumerWidget {
  const MyOrdersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final orders = ref.watch(buyerOrdersProvider).value ?? const [];
    final active = orders.where((o) => o.order.isActive).toList();
    final past = orders.where((o) => !o.order.isActive).toList();
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.myOrdersTitle),
          bottom: TabBar(
            tabs: [
              Tab(key: const Key('ordersActive'), text: l10n.myOrdersActive),
              Tab(key: const Key('ordersPast'), text: l10n.myOrdersPast),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _OrderList(orders: active),
            _OrderList(orders: past),
          ],
        ),
      ),
    );
  }
}

class _OrderList extends StatelessWidget {
  const _OrderList({required this.orders});

  final List<OrderSummary> orders;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (orders.isEmpty) return Center(child: Text(l10n.myOrdersEmpty));
    return ListView.separated(
      itemCount: orders.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, i) {
        final o = orders[i];
        return ListTile(
          key: Key('myOrder-${o.order.id}'),
          title: Text(
            '${formatOrderNumber(o.order.number)} · ${o.sellerName}',
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            '${[orderStatusLabel(l10n, o.order.status), ?o.order.carrier, ?o.order.trackingNumber].join(' · ')}\n'
            '${l10n.orderRunning(o.itemCount, formatMillimes(o.totalMillimes))}',
          ),
          isThreeLine: true,
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (o.hasUpdate) OrderUpdateDot(orderId: o.order.id),
              const Icon(Icons.chevron_right),
            ],
          ),
          onTap: () => unawaited(context.push(AppRoutes.orderFor(o.order.id))),
        );
      },
    );
  }
}
