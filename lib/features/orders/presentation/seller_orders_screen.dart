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

enum _Grouping { byLive, byBuyer }

/// The seller's orders, grouped by live or by buyer (scope 2.15).
class SellerOrdersScreen extends ConsumerStatefulWidget {
  const SellerOrdersScreen({super.key});

  @override
  ConsumerState<SellerOrdersScreen> createState() => _SellerOrdersScreenState();
}

class _SellerOrdersScreenState extends ConsumerState<SellerOrdersScreen> {
  _Grouping _grouping = _Grouping.byLive;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final orders = ref.watch(sellerOrdersProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.ordersTitle)),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: SegmentedButton<_Grouping>(
              segments: [
                ButtonSegment(
                  value: _Grouping.byLive,
                  label: Text(
                    l10n.ordersByLive,
                    key: const Key('ordersByLive'),
                  ),
                ),
                ButtonSegment(
                  value: _Grouping.byBuyer,
                  label: Text(
                    l10n.ordersByBuyer,
                    key: const Key('ordersByBuyer'),
                  ),
                ),
              ],
              selected: {_grouping},
              onSelectionChanged: (s) => setState(() => _grouping = s.first),
            ),
          ),
          Expanded(
            child: switch (orders) {
              AsyncData(:final value) when value.isEmpty => Center(
                child: Text(l10n.ordersEmpty, key: const Key('ordersEmpty')),
              ),
              AsyncData(:final value) => _GroupedOrders(
                groups: _grouping == _Grouping.byLive
                    ? ordersByLive(value)
                    : ordersByBuyer(value),
                byLive: _grouping == _Grouping.byLive,
              ),
              AsyncError() => Center(child: Text(l10n.networkError)),
              _ => const Center(child: CircularProgressIndicator()),
            },
          ),
        ],
      ),
    );
  }
}

class _GroupedOrders extends StatelessWidget {
  const _GroupedOrders({required this.groups, required this.byLive});

  final Map<String, List<OrderSummary>> groups;
  final bool byLive;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final entries = groups.entries.toList();
    return ListView.builder(
      key: const Key('ordersList'),
      itemCount: entries.length,
      itemBuilder: (context, i) {
        final MapEntry(:key, value: orders) = entries[i];
        final first = orders.first;
        final total = orders.fold(0, (s, o) => s + o.subtotalMillimes);
        return Column(
          key: Key('orderGroup-$key'),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              title: Text(
                byLive ? first.liveTitle : first.buyerName,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              subtitle: Text(
                l10n.ordersGroupTotal(orders.length, formatMillimes(total)),
              ),
            ),
            for (final o in orders)
              ListTile(
                key: Key('order-${o.order.id}'),
                title: Text(
                  '${formatOrderNumber(o.order.number)} · '
                  '${byLive ? o.buyerName : o.liveTitle}',
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  '${orderStatusLabel(l10n, o.order.status)} · '
                  '${l10n.orderRunning(o.itemCount, formatMillimes(o.subtotalMillimes))}',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () =>
                    unawaited(context.push(AppRoutes.orderFor(o.order.id))),
              ),
            const Divider(),
          ],
        );
      },
    );
  }
}
