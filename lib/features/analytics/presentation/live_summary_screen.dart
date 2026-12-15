import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/share/share_service.dart';
import 'package:souk_live/features/analytics/domain/live_stats.dart';
import 'package:souk_live/features/analytics/domain/live_summary.dart';
import 'package:souk_live/features/auctions/domain/auction.dart';
import 'package:souk_live/features/auctions/presentation/auction_providers.dart';
import 'package:souk_live/features/chat/presentation/chat_providers.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/orders/presentation/order_providers.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/social/presentation/social_providers.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// What a finished live brought (scope 2.14): sales, unsold products,
/// auction results, buyers, order value and audience, with a CSV export.
class LiveSummaryScreen extends ConsumerWidget {
  const LiveSummaryScreen({required this.liveId, super.key});

  final String liveId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final live = ref.watch(liveProvider(liveId)).value;
    if (live == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.summaryTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final items = <String, SellerItem>{
      for (final i
          in ref.watch(sellerItemsProvider(live.sellerId)).value ?? const [])
        i.id: i,
    };
    final chat = ref.watch(liveChatProvider(liveId)).value;
    final summary = liveSummary(
      live: live,
      purchases: ref.watch(livePurchasesProvider(liveId)).value ?? const [],
      items: items,
      auctions: ref.watch(liveAuctionsProvider(liveId)).value ?? const [],
      orders: ref.watch(sellerOrdersProvider).value ?? const [],
      commentCount: chat?.messages.length ?? 0,
      reactionCount: chat?.reactionCount ?? 0,
    );
    // New followers and shares come with the on-air numbers (P3-11).
    final stats = liveStats(
      live: live,
      purchases: const [],
      items: const {},
      now: ref.watch(appClockProvider)(),
      followTimes: ref.watch(myFollowTimesProvider).value ?? const [],
      shareCount: ref.watch(liveShareCountProvider(liveId)).value ?? 0,
    );
    String name(String userId) => ref.watch(userNameProvider(userId));
    final conversion = summary.conversion;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.summaryTitle),
        actions: [
          IconButton(
            key: const Key('summaryExport'),
            tooltip: l10n.exportCsv,
            icon: const Icon(Icons.ios_share),
            onPressed: () => unawaited(
              ref
                  .read(shareServiceProvider)
                  .shareFile(
                    fileName: 'fripilive-live-${live.id}.csv',
                    mimeType: 'text/csv',
                    text: liveSummaryCsv(summary, name),
                  ),
            ),
          ),
        ],
      ),
      body: ListView(
        key: const Key('summaryList'),
        padding: const EdgeInsets.all(16),
        children: [
          Text(live.title, style: Theme.of(context).textTheme.titleLarge),
          _Fact(
            name: 'value',
            label: l10n.summaryOrderValue,
            value: formatMillimes(summary.orderValueMillimes),
          ),
          if (summary.duration != null)
            _Fact(
              name: 'duration',
              label: l10n.summaryDuration,
              value: _duration(summary.duration!),
            ),
          _Fact(
            name: 'peak',
            label: l10n.summaryPeakViewers,
            value: '${summary.peakViewers}',
          ),
          if (conversion != null)
            _Fact(
              name: 'conversion',
              label: l10n.summaryConversion,
              value: NumberFormat.percentPattern().format(conversion),
            ),
          _Fact(
            name: 'requests',
            label: l10n.summaryRequests,
            value: '${summary.buyNowRequests}',
          ),
          _Fact(
            name: 'fees',
            label: l10n.summaryDeliveryFees,
            value: formatMillimes(summary.deliveryFeesMillimes),
          ),
          _Fact(
            name: 'comments',
            label: l10n.summaryComments,
            value: '${summary.commentCount}',
          ),
          _Fact(
            name: 'reactions',
            label: l10n.summaryReactions,
            value: '${summary.reactionCount}',
          ),
          _Fact(
            name: 'followers',
            label: l10n.statsNewFollowers,
            value: '${stats.newFollowers}',
          ),
          _Fact(
            name: 'shares',
            label: l10n.statsShares,
            value: '${stats.shares}',
          ),
          const SizedBox(height: 8),
          FilledButton.tonalIcon(
            key: const Key('summaryPrepareOrders'),
            icon: const Icon(Icons.local_shipping_outlined),
            label: Text(l10n.summaryPrepareOrders),
            onPressed: () => context.go(AppRoutes.sellerOrders),
          ),
          const Divider(),
          _Title(l10n.summaryBuyers(summary.buyers.length)),
          for (final b in summary.buyers)
            ListTile(
              key: Key('summaryBuyer-${b.buyerId}'),
              contentPadding: EdgeInsets.zero,
              title: Text(name(b.buyerId)),
              trailing: Text(
                l10n.summaryBuyerLine(
                  b.itemCount,
                  formatMillimes(b.totalMillimes),
                ),
              ),
            ),
          const Divider(),
          _Title(l10n.summarySold(summary.sold.length)),
          if (summary.sold.isEmpty) Text(l10n.summaryNothing),
          for (final s in summary.sold)
            ListTile(
              key: Key('summarySold-${s.itemId}'),
              contentPadding: EdgeInsets.zero,
              leading: Icon(s.byAuction ? Icons.gavel : Icons.bolt),
              title: Text('#${s.code} ${s.title}'),
              subtitle: Text(name(s.buyerId)),
              trailing: Text(formatMillimes(s.priceMillimes)),
            ),
          if (summary.auctions.isNotEmpty) ...[
            const Divider(),
            _Title(l10n.summaryAuctions),
            for (final a in summary.auctions)
              ListTile(
                key: Key('summaryAuction-${a.id}'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.gavel),
                title: Text(items[a.itemId]?.title ?? ''),
                subtitle: Text(
                  a.status == AuctionStatus.sold && a.highestBidderId != null
                      ? name(a.highestBidderId!)
                      : l10n.summaryAuctionNoWinner,
                ),
                trailing: a.highestBidMillimes == null
                    ? null
                    : Text(
                        l10n.summaryAuctionWon(
                          formatMillimes(a.highestBidMillimes!),
                          a.bidderCount,
                        ),
                      ),
              ),
          ],
          const Divider(),
          _Title(l10n.summaryUnsold(summary.unsold.length)),
          for (final i in summary.unsold)
            ListTile(
              key: Key('summaryUnsold-${i.id}'),
              contentPadding: EdgeInsets.zero,
              title: Text('#${i.code} ${i.title}'),
              trailing: Text(formatMillimes(i.priceMillimes)),
            ),
        ],
      ),
    );
  }

  static String _duration(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '${h.toString().padLeft(2, '0')}:$m:$s';
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Text(text, style: Theme.of(context).textTheme.titleSmall),
  );
}

class _Fact extends StatelessWidget {
  const _Fact({required this.name, required this.label, required this.value});

  final String name;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => ListTile(
    key: Key('summary-$name'),
    dense: true,
    contentPadding: EdgeInsets.zero,
    title: Text(label),
    trailing: Text(value, style: Theme.of(context).textTheme.titleSmall),
  );
}
