import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/share/share_service.dart';
import 'package:souk_live/features/analytics/domain/seller_analytics.dart';
import 'package:souk_live/features/discovery/domain/ranking.dart';
import 'package:souk_live/features/finance/domain/finance.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/orders/presentation/order_providers.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/social/presentation/social_providers.dart';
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
    final lives = <String, LiveSession>{
      if (sellerId != null)
        for (final l
            in ref.watch(sellerLivesProvider(sellerId)).value ?? const [])
          l.id: l,
    };
    final followTimes = ref.watch(myFollowTimesProvider).value ?? const [];
    final a = sellerAnalytics(
      orders: orders,
      items: items,
      lives: lives,
      followTimes: followTimes,
      from: financeRangeStart(_range, now),
    );
    final previous = previousPeriod(_range, now);
    final before = previous == null
        ? null
        : sellerAnalytics(
            orders: orders,
            items: items,
            lives: lives,
            followTimes: followTimes,
            from: previous.from,
            to: previous.to,
          );
    final percent = NumberFormat.percentPattern();
    String rate(double? r) => r == null ? '–' : percent.format(r);
    String money(int? m) => m == null ? '–' : formatMillimes(m);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.analyticsTitle),
        actions: [
          IconButton(
            key: const Key('analyticsExport'),
            tooltip: l10n.exportCsv,
            icon: const Icon(Icons.download_outlined),
            onPressed: () => unawaited(
              ref
                  .read(shareServiceProvider)
                  .shareFile(
                    fileName: 'fripilive-analytics-${_range.name}.csv',
                    mimeType: 'text/csv',
                    text: sellerAnalyticsCsv(a, previous: before),
                  ),
            ),
          ),
        ],
      ),
      body: ListView(
        key: const Key('analyticsList'),
        padding: const EdgeInsets.all(AppSpacing.page),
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
          _Stat('conversion', l10n.analyticsConversion, rate(a.conversionRate)),
          _Stat(
            'followers',
            l10n.analyticsNewFollowers,
            before == null
                ? '${a.newFollowers}'
                : '${a.newFollowers} (${before.newFollowers})',
          ),
          if (a.topLives.isNotEmpty) ...[
            const Divider(),
            Text(
              l10n.analyticsTopLives,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            for (final r in a.topLives)
              _Stat(
                'live-${r.key}',
                r.conversion == null
                    ? r.label
                    : '${r.label} · '
                          '${l10n.liveConversionShort(percent.format(r.conversion))}',
                formatMillimes(r.valueMillimes),
              ),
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
          if (a.topProducts.isNotEmpty) ...[
            const Divider(),
            Text(
              l10n.analyticsTopProducts,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            for (final r in a.topProducts)
              _Stat(
                'product-${r.key}',
                r.label,
                '${r.count} · ${formatMillimes(r.valueMillimes)}',
              ),
          ],
          const _PerformanceCard(),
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
    // A long value wraps instead of pushing the label out.
    trailing: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 160),
      child: Text(
        value,
        textAlign: TextAlign.end,
        style: Theme.of(context).textTheme.titleSmall,
      ),
    ),
  );
}

/// The seller's ranking score and the indicators behind it (P3-03).
final _myStatsProvider = FutureProvider.autoDispose<SellerStats?>((ref) async {
  final me = ref.watch(currentUserProvider).value?.id;
  if (me == null) return null;
  final r = await ref.watch(shopRepositoryProvider).myStats(callerId: me);
  return switch (r) {
    Ok(:final value) => value,
    Err() => null,
  };
});

class _PerformanceCard extends ConsumerWidget {
  const _PerformanceCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final stats = ref.watch(_myStatsProvider).value;
    if (stats == null) return const SizedBox.shrink();
    final percent = NumberFormat.percentPattern();
    String rate(double? r) => r == null ? '–' : percent.format(r);
    final average = stats.ratingAverage;
    return Card(
      key: const Key('performanceCard'),
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.performanceTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              l10n.performanceScore(stats.score.toStringAsFixed(1)),
              key: const Key('performanceScore'),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            Text(
              l10n.performanceHint,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            _Stat(
              'perfRating',
              l10n.performanceRating,
              stats.ratingCount < minReviewsForRating || average == null
                  ? l10n.performanceRatingFew
                  : '${average.toStringAsFixed(1)} ★ (${stats.ratingCount})',
            ),
            _Stat(
              'perfDelivery',
              l10n.performanceDelivery,
              rate(stats.deliveryRate),
            ),
            _Stat(
              'perfCancels',
              l10n.performanceCancels,
              rate(stats.cancelRate),
            ),
            _Stat(
              'perfComplaints',
              l10n.performanceComplaints,
              '${stats.complaints}',
            ),
            _Stat(
              'perfFollowers',
              l10n.performanceFollowers,
              '${stats.followers}',
            ),
          ],
        ),
      ),
    );
  }
}
