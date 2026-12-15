import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/analytics/domain/seller_analytics.dart';
import 'package:souk_live/features/finance/domain/finance.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/orders/presentation/order_providers.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// The seller's basic performance (scope 2.18, basic): sales against the
/// period before, rates and the best lives and categories.
class AnalyticsScreen extends ConsumerStatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  ConsumerState<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends ConsumerState<AnalyticsScreen> {
  FinanceRange _range = FinanceRange.month;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final sellerId = ref.watch(currentUserProvider).value?.id;
    final orders = ref.watch(sellerOrdersProvider).value ?? const [];
    final items = <String, SellerItem>{
      if (sellerId != null)
        for (final i
            in ref.watch(sellerItemsProvider(sellerId)).value ?? const [])
          i.id: i,
    };
    final now = ref.watch(appClockProvider)();
    final a = sellerAnalytics(
      orders: orders,
      items: items,
      from: financeRangeStart(_range, now),
    );
    final previous = previousPeriod(_range, now);
    final before = previous == null
        ? null
        : sellerAnalytics(
            orders: orders,
            items: items,
            from: previous.from,
            to: previous.to,
          );
    final percent = NumberFormat.percentPattern();
    String rate(double? r) => r == null ? '–' : percent.format(r);
    String money(int? m) => m == null ? '–' : formatMillimes(m);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.analyticsTitle)),
      body: ListView(
        key: const Key('analyticsList'),
        padding: const EdgeInsets.all(16),
        children: [
          DropdownButton<FinanceRange>(
            key: const Key('analyticsRange'),
            value: _range,
            items: [
              for (final r in FinanceRange.values)
                DropdownMenuItem(value: r, child: Text(rangeLabel(l10n, r))),
            ],
            onChanged: (r) => setState(() => _range = r ?? _range),
          ),
          ListTile(
            key: const Key('stat-sales'),
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.analyticsSales),
            subtitle: before == null
                ? null
                : Text(
                    l10n.analyticsPrevious(
                      formatMillimes(before.salesMillimes),
                    ),
                    key: const Key('stat-previous'),
                  ),
            trailing: Text(
              formatMillimes(a.salesMillimes),
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          if (a.orderCount == 0)
            Text(l10n.analyticsEmpty, key: const Key('analyticsEmpty')),
          _Stat('orders', l10n.analyticsOrders, '${a.orderCount}'),
          _Stat('completed', l10n.analyticsCompleted, '${a.completedOrders}'),
          _Stat('products', l10n.analyticsProducts, '${a.productsSold}'),
          _Stat(
            'averageOrder',
            l10n.analyticsAverageOrder,
            money(a.averageOrderMillimes),
          ),
          _Stat(
            'averageAuction',
            l10n.analyticsAverageAuction,
            money(a.averageAuctionMillimes),
          ),
          const Divider(),
          _Stat(
            'confirmation',
            l10n.analyticsConfirmation,
            rate(a.confirmationRate),
          ),
          _Stat(
            'delivery',
            l10n.analyticsDelivery,
            rate(a.deliverySuccessRate),
          ),
          _Stat(
            'cancellation',
            l10n.analyticsCancellation,
            rate(a.cancellationRate),
          ),
          _Stat('refusal', l10n.analyticsRefusal, rate(a.refusalRate)),
          _Stat('return', l10n.analyticsReturn, rate(a.returnRate)),
          _Stat('repeat', l10n.analyticsRepeat, rate(a.repeatBuyerRate)),
          if (a.topLives.isNotEmpty) ...[
            const Divider(),
            Text(
              l10n.analyticsTopLives,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            for (final r in a.topLives)
              _Stat('live-${r.key}', r.label, formatMillimes(r.valueMillimes)),
          ],
          if (a.topCategories.isNotEmpty) ...[
            const Divider(),
            Text(
              l10n.analyticsTopCategories,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            for (final r in a.topCategories)
              _Stat(
                'category-${r.key}',
                categoryLabel(l10n, r.key),
                formatMillimes(r.valueMillimes),
              ),
          ],
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.name, this.label, this.value);

  final String name;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => ListTile(
    key: Key('stat-$name'),
    dense: true,
    contentPadding: EdgeInsets.zero,
    title: Text(label),
    trailing: Text(value, style: Theme.of(context).textTheme.titleSmall),
  );
}
