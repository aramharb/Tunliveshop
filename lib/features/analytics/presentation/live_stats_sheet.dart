import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/features/analytics/domain/live_stats.dart';
import 'package:souk_live/features/auctions/presentation/auction_providers.dart';
import 'package:souk_live/features/chat/domain/chat_message.dart';
import 'package:souk_live/features/chat/presentation/chat_providers.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/orders/presentation/order_providers.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/social/presentation/social_providers.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Opens the live's numbers over the seller's screen (scope 2.13).
Future<void> showLiveStats(BuildContext context, String liveId) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.7,
        builder: (context, controller) =>
            LiveStatsView(liveId: liveId, controller: controller),
      ),
    );

/// "01:05:09".
String hms(Duration d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(d.inHours)}:${two(d.inMinutes.remainder(60))}:'
      '${two(d.inSeconds.remainder(60))}';
}

/// Every on-air number, updated as the live goes on.
class LiveStatsView extends ConsumerWidget {
  const LiveStatsView({required this.liveId, this.controller, super.key});

  final String liveId;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final live = ref.watch(liveProvider(liveId)).value;
    if (live == null) return const Center(child: CircularProgressIndicator());
    final items = <String, SellerItem>{
      for (final i
          in ref.watch(sellerItemsProvider(live.sellerId)).value ?? const [])
        i.id: i,
    };
    final chat = ref.watch(liveChatProvider(liveId)).value;
    final stats = liveStats(
      live: live,
      purchases: ref.watch(livePurchasesProvider(liveId)).value ?? const [],
      items: items,
      now: ref.watch(appClockProvider)(),
      auctions: ref.watch(liveAuctionsProvider(liveId)).value ?? const [],
      orders: ref.watch(sellerOrdersProvider).value ?? const [],
      followTimes: ref.watch(myFollowTimesProvider).value ?? const [],
      commentCount: chat?.messages.where((m) => m.isTyped).length ?? 0,
      reactionCount: chat?.reactionCount ?? 0,
      shareCount: ref.watch(liveShareCountProvider(liveId)).value ?? 0,
    );
    String name(String id) => ref.watch(userNameProvider(id));
    final conversion = stats.conversion;
    final facts = <(String, String, String)>[
      ('viewers', l10n.statsViewers, '${stats.viewers}'),
      ('peak', l10n.summaryPeakViewers, '${stats.peakViewers}'),
      if (stats.duration case final d?)
        ('duration', l10n.statsDuration, hms(d)),
      if (conversion != null)
        (
          'conversion',
          l10n.summaryConversion,
          NumberFormat.percentPattern().format(conversion),
        ),
      ('requests', l10n.summaryRequests, '${stats.purchaseRequests}'),
      ('products', l10n.statsProducts, '${stats.productsPurchased}'),
      ('orders', l10n.statsActiveOrders, '${stats.activeOrders}'),
      ('gross', l10n.statsGross, formatMillimes(stats.grossMillimes)),
      ('auction', l10n.statsAuction, formatMillimes(stats.auctionMillimes)),
      ('fixed', l10n.statsFixed, formatMillimes(stats.fixedPriceMillimes)),
      ('bidders', l10n.statsBidders, '${stats.activeBidders}'),
      ('stock', l10n.statsStock, '${stats.stockRemaining}'),
      ('followers', l10n.statsNewFollowers, '${stats.newFollowers}'),
      ('reactions', l10n.summaryReactions, '${stats.reactions}'),
      ('comments', l10n.summaryComments, '${stats.comments}'),
      ('shares', l10n.statsShares, '${stats.shares}'),
    ];
    return ListView(
      key: const Key('liveStats'),
      controller: controller,
      padding: const EdgeInsets.all(16),
      children: [
        Text(l10n.statsTitle, style: Theme.of(context).textTheme.titleMedium),
        for (final (key, label, value) in facts)
          ListTile(
            key: Key('liveStat-$key'),
            dense: true,
            contentPadding: EdgeInsets.zero,
            title: Text(label),
            trailing: Text(
              value,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
        if (stats.topBuyers.isNotEmpty) ...[
          const Divider(),
          Text(
            l10n.statsTopBuyers,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          for (final b in stats.topBuyers)
            ListTile(
              key: Key('liveTopBuyer-${b.buyerId}'),
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.emoji_events_outlined),
              title: Text(name(b.buyerId)),
              trailing: Text(formatMillimes(b.totalMillimes)),
            ),
        ],
      ],
    );
  }
}
