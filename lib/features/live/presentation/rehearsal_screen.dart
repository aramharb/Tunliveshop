import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/auctions/domain/auction.dart';
import 'package:souk_live/features/live/domain/rehearsal.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/live/presentation/pre_live_providers.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// A private rehearsal (scope 2.5): nobody sees it, and test buyers buy and
/// bid on the phone only. Nothing is reserved, ordered or sent.
class RehearsalScreen extends ConsumerWidget {
  const RehearsalScreen({required this.liveId, super.key});

  final String liveId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final live = ref.watch(liveProvider(liveId)).value;
    if (live == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.rehearsalTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final provider = rehearsalProvider(liveId, live.sellerId);
    final s = ref.watch(provider);
    final controller = ref.read(provider.notifier);

    void show(RuleCode? refused) {
      if (refused == null) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(failureText(l10n, RuleFailure(refused)))),
        );
    }

    final byId = {for (final i in s.items) i.id: i};
    final pinned = s.pinnedItemId == null ? null : byId[s.pinnedItemId];
    final auction = s.auction;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.rehearsalTitle)),
      body: ListView(
        children: [
          Container(
            key: const Key('rehearsalBanner'),
            width: double.infinity,
            color: Theme.of(context).colorScheme.secondaryContainer,
            padding: const EdgeInsets.all(12),
            child: Text(l10n.rehearsalBanner),
          ),
          if (pinned != null &&
              pinned.sellingMethod == SellingMethod.fixedPrice)
            Card(
              margin: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ListTile(
                    leading: const Icon(Icons.push_pin),
                    title: Text(
                      '${formatProductCode(pinned.code)} · ${pinned.title}',
                    ),
                    subtitle: Text(
                      '${formatMillimes(pinned.priceMillimes)} · '
                      '${l10n.itemStock(s.stock[pinned.id] ?? 0)}',
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                    child: FilledButton(
                      key: const Key('rehearsalBuy'),
                      onPressed: () => show(controller.buy()),
                      child: Text(l10n.rehearsalBuy),
                    ),
                  ),
                ],
              ),
            ),
          if (auction != null)
            _TestAuction(
              auction: auction,
              item: byId[auction.itemId],
              onBid: () => show(controller.bid()),
              onClose: () => show(controller.closeAuction()),
            ),
          if (s.items.isEmpty)
            ListTile(title: Text(l10n.noItems))
          else
            for (final item in s.items)
              ListTile(
                key: Key('rehearsalItem-${item.id}'),
                title: Text('${formatProductCode(item.code)} · ${item.title}'),
                subtitle: Text(
                  '${formatMillimes(item.priceMillimes)} · '
                  '${l10n.itemStock(s.stock[item.id] ?? 0)}',
                ),
                trailing: item.sellingMethod == SellingMethod.auction
                    ? IconButton(
                        key: Key('rehearsalAuction-${item.id}'),
                        tooltip: l10n.rehearsalStartAuction,
                        icon: const Icon(Icons.gavel),
                        onPressed: () => show(controller.startAuction(item.id)),
                      )
                    : IconButton(
                        key: Key('rehearsalPin-${item.id}'),
                        tooltip: l10n.rehearsalPin,
                        icon: const Icon(Icons.push_pin_outlined),
                        onPressed: () => show(controller.pin(item.id)),
                      ),
              ),
          const Divider(),
          ListTile(
            key: const Key('rehearsalSales'),
            leading: const Icon(Icons.receipt_long_outlined),
            title: Text(l10n.rehearsalSales(s.sales.length)),
            subtitle: Text(formatMillimes(rehearsalTotal(s))),
          ),
          for (final sale in s.sales)
            ListTile(
              dense: true,
              title: Text(
                '${l10n.rehearsalBuyer(sale.buyer)} · '
                '${byId[sale.itemId]?.title ?? ''}',
              ),
              trailing: Text(formatMillimes(sale.priceMillimes)),
            ),
          const SizedBox(height: 24),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            key: const Key('rehearsalEnd'),
            onPressed: () => context.pop(),
            child: Text(l10n.rehearsalEnd),
          ),
        ),
      ),
    );
  }
}

class _TestAuction extends StatelessWidget {
  const _TestAuction({
    required this.auction,
    required this.item,
    required this.onBid,
    required this.onClose,
  });

  final Auction auction;
  final SellerItem? item;
  final VoidCallback onBid;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final running = auction.status == AuctionStatus.running;
    final leader = auction.highestBidderId;
    final price = auction.highestBidMillimes ?? auction.startPriceMillimes;
    final status = switch (auction.status) {
      AuctionStatus.running when leader == null => l10n.rehearsalNoBid,
      AuctionStatus.running => l10n.rehearsalLeader(
        l10n.rehearsalBuyer(rehearsalBuyerNumber(leader!)),
      ),
      AuctionStatus.sold => l10n.rehearsalSoldTo(
        l10n.rehearsalBuyer(rehearsalBuyerNumber(leader!)),
      ),
      AuctionStatus.unsold => l10n.rehearsalUnsold,
    };
    return Card(
      key: const Key('rehearsalAuction'),
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${item?.title ?? ''} · ${formatMillimes(price)}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(status),
            if (running)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const Key('rehearsalBid'),
                      onPressed: onBid,
                      child: Text(l10n.rehearsalBid),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton(
                      key: const Key('rehearsalClose'),
                      onPressed: onClose,
                      child: Text(l10n.rehearsalClose),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
