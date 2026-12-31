import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/share/share_service.dart';
import 'package:souk_live/features/orders/domain/order_dashboard.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/orders/presentation/order_providers.dart';
import 'package:souk_live/features/orders/presentation/order_widgets.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

enum _Grouping { byLive, byBuyer }

/// The seller's orders (scope 2.15): grouped by live or by buyer, searched by
/// buyer, phone, order number or product code, filtered by stage and date.
/// The filtered list exports to CSV and makes a packing list.
class SellerOrdersScreen extends ConsumerStatefulWidget {
  const SellerOrdersScreen({this.simple = false, super.key});

  /// The orders of a buyer's mini boutique (ADR 0022): by buyer, without the
  /// cash check, the packing list, the CSV and the lives.
  final bool simple;

  @override
  ConsumerState<SellerOrdersScreen> createState() => _SellerOrdersScreenState();
}

class _SellerOrdersScreenState extends ConsumerState<SellerOrdersScreen> {
  late _Grouping _grouping = widget.simple
      ? _Grouping.byBuyer
      : _Grouping.byLive;
  OrderStage _stage = OrderStage.all;
  OrderPeriod _period = OrderPeriod.all;
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final orders = ref.watch(sellerOrdersProvider);
    final shown = switch (orders) {
      AsyncData(:final value) => filterOrders(
        value,
        now: DateTime.now(),
        stage: _stage,
        period: _period,
        search: _search,
      ),
      _ => const <OrderSummary>[],
    };
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.ordersTitle),
        actions: widget.simple
            ? null
            : [
                IconButton(
                  key: const Key('cashReconcile'),
                  tooltip: l10n.cashTitle,
                  icon: const Icon(Icons.account_balance_wallet_outlined),
                  onPressed: () => unawaited(context.push(AppRoutes.cash)),
                ),
                IconButton(
                  key: const Key('packingList'),
                  tooltip: l10n.packingList,
                  icon: const Icon(Icons.inventory_2_outlined),
                  onPressed: shown.isEmpty
                      ? null
                      : () => unawaited(
                          ref
                              .read(shareServiceProvider)
                              .shareText(
                                packingListText(l10n, shown, DateTime.now()),
                                subject: l10n.packingList,
                              ),
                        ),
                ),
                IconButton(
                  key: const Key('exportCsv'),
                  tooltip: l10n.exportCsv,
                  icon: const Icon(Icons.ios_share),
                  onPressed: shown.isEmpty
                      ? null
                      : () => unawaited(
                          ref
                              .read(shareServiceProvider)
                              .shareFile(
                                fileName:
                                    'fripilive-commandes-'
                                    '${DateFormat('yyyyMMdd').format(DateTime.now())}'
                                    '.csv',
                                mimeType: 'text/csv',
                                text: ordersCsv(shown),
                              ),
                        ),
                ),
              ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.page,
              8,
              AppSpacing.page,
              0,
            ),
            child: TextField(
              key: const Key('ordersSearch'),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.ordersSearchHint,
                isDense: true,
                contentPadding: AppSpacing.hintFieldDense,
              ),
              onChanged: (v) => setState(() => _search = v),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.page,
              vertical: 4,
            ),
            child: Row(
              children: [
                for (final stage in OrderStage.values)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 6),
                    child: ChoiceChip(
                      key: Key('stage-${stage.name}'),
                      label: Text(_stageLabel(l10n, stage)),
                      selected: _stage == stage,
                      onSelected: (_) => setState(() => _stage = stage),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
            child: widget.simple
                ? _periodPicker(l10n)
                : Row(
                    children: [
                      Expanded(
                        child: SegmentedButton<_Grouping>(
                          showSelectedIcon: false,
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
                          onSelectionChanged: (s) =>
                              setState(() => _grouping = s.first),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _periodPicker(l10n),
                    ],
                  ),
          ),
          Expanded(
            child: switch (orders) {
              AsyncData(:final value) when value.isEmpty => Center(
                child: Text(l10n.ordersEmpty, key: const Key('ordersEmpty')),
              ),
              AsyncData() when shown.isEmpty => Center(
                child: Text(
                  l10n.ordersNoMatch,
                  key: const Key('ordersNoMatch'),
                ),
              ),
              AsyncData() => _GroupedOrders(
                groups: _grouping == _Grouping.byLive
                    ? ordersByLive(shown)
                    : ordersByBuyer(shown),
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

  Widget _periodPicker(AppLocalizations l10n) => DropdownButton<OrderPeriod>(
    key: const Key('ordersPeriod'),
    // Alone on its line there.
    isExpanded: widget.simple,
    value: _period,
    onChanged: (p) => setState(() => _period = p ?? _period),
    items: [
      for (final p in OrderPeriod.values)
        DropdownMenuItem(value: p, child: Text(_periodLabel(l10n, p))),
    ],
  );
}

String _stageLabel(AppLocalizations l10n, OrderStage stage) => switch (stage) {
  OrderStage.all => l10n.stageAll,
  OrderStage.toConfirm => l10n.stageToConfirm,
  OrderStage.toPrepare => l10n.stageToPrepare,
  OrderStage.onTheWay => l10n.stageOnTheWay,
  OrderStage.delivered => l10n.stageDelivered,
  OrderStage.closed => l10n.stageClosed,
  OrderStage.requests => l10n.stageRequests,
};

String _periodLabel(AppLocalizations l10n, OrderPeriod period) =>
    switch (period) {
      OrderPeriod.all => l10n.periodAll,
      OrderPeriod.today => l10n.periodToday,
      OrderPeriod.week => l10n.periodWeek,
      OrderPeriod.month => l10n.periodMonth,
    };

/// The packing list of [orders] (scope 2.15): for each order, who and where,
/// the product codes to pick, the cash to collect and the seller's note.
String packingListText(
  AppLocalizations l10n,
  List<OrderSummary> orders,
  DateTime now,
) {
  final out = StringBuffer(
    l10n.packingListTitle(DateFormat('dd/MM/yyyy').format(now), orders.length),
  )..writeln();
  for (final o in orders) {
    final d = o.order.delivery;
    out
      ..writeln()
      ..writeln(
        [
          formatOrderNumber(o.order.number),
          d?.recipientName ?? o.buyerName,
          ?d?.phone,
        ].join(' · '),
      );
    if (d != null) {
      out.writeln('${d.street}, ${d.delegation}, ${d.governorate.label}');
    }
    for (final l in o.lines) {
      out.writeln('  [ ] #${l.code} ${l.title}');
    }
    out.writeln(l10n.packingCash(formatMillimes(o.totalMillimes)));
    if (o.sellerNote case final note?) out.writeln(l10n.packingNote(note));
  }
  return out.toString();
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
                byLive ? orderLiveTitle(l10n, first) : first.buyerName,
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
                  '${byLive ? o.buyerName : orderLiveTitle(l10n, o)}',
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  [
                    orderStatusLabel(l10n, o.order.status),
                    l10n.orderRunning(
                      o.itemCount,
                      formatMillimes(o.subtotalMillimes),
                    ),
                    if (o.packageLeadNumber case final n?)
                      l10n.packageWith(formatOrderNumber(n)),
                  ].join(' · '),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (o.openRequest != null)
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 4),
                        child: Badge(
                          key: Key('orderRequest-${o.order.id}'),
                          label: Text(l10n.requestBadge),
                        ),
                      ),
                    if (o.hasUpdate) OrderUpdateDot(orderId: o.order.id),
                    const Icon(Icons.chevron_right),
                  ],
                ),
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
