import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/app/theme/live_room_style.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/auctions/domain/auction.dart';
import 'package:souk_live/features/auctions/presentation/auction_providers.dart';
import 'package:souk_live/features/auctions/presentation/auction_widgets.dart';
import 'package:souk_live/features/flash_sales/presentation/flash_sale_widgets.dart';
import 'package:souk_live/features/live/domain/live_shop.dart';
import 'package:souk_live/features/live/presentation/buy_now_action.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/live/presentation/product_picker.dart';
import 'package:souk_live/features/offers/presentation/offer_widgets.dart';
import 'package:souk_live/features/seller_items/domain/pin_rule.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Opens the live shop over the video; the live keeps playing above it.
Future<void> showLiveShop(
  BuildContext context, {
  required String liveId,
  required bool asSeller,
}) => showModalBottomSheet<void>(
  useRootNavigator: true,
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  barrierColor: Colors.black26,
  builder: (context) => SizedBox(
    height: MediaQuery.sizeOf(context).height * 0.6,
    child: LiveShopSheet(liveId: liveId, asSeller: asSeller),
  ),
);

/// Products of the live in tabs, with search. The seller pins, edits and
/// adds products; a buyer buys any available fixed-price product.
class LiveShopSheet extends ConsumerStatefulWidget {
  const LiveShopSheet({
    required this.liveId,
    required this.asSeller,
    super.key,
  });

  final String liveId;
  final bool asSeller;

  @override
  ConsumerState<LiveShopSheet> createState() => _LiveShopSheetState();
}

class _LiveShopSheetState extends ConsumerState<LiveShopSheet> {
  String _search = '';

  Future<void> _tell(Result<Object?> result, String okText) async {
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          Ok() => okText,
          Err(:final failure) => failureText(l10n, failure),
        }),
      ),
    );
  }

  Future<void> _import(List<SellerItem> all, List<String> inLive) async {
    final l10n = AppLocalizations.of(context);
    final user = ref.read(authRepositoryProvider).currentUser;
    if (user == null) return;
    final chosen = await showModalBottomSheet<List<String>>(
      context: context,
      isScrollControlled: true,
      builder: (_) => ProductPicker(
        items: [
          for (final i in all)
            if (i.status == ItemStatus.active && !inLive.contains(i.id)) i,
        ]..sort((a, b) => a.code.compareTo(b.code)),
        selected: const [],
      ),
    );
    if (chosen == null || chosen.isEmpty) return;
    final result = await ref
        .read(liveRepositoryProvider)
        .addProductsToLive(
          callerId: user.id,
          liveId: widget.liveId,
          itemIds: chosen,
        );
    await _tell(result, l10n.liveShopAdded);
  }

  Future<void> _addNew() async {
    final l10n = AppLocalizations.of(context);
    final user = ref.read(authRepositoryProvider).currentUser;
    final id = await context.push<String>(
      AppRoutes.liveNewItemFor(widget.liveId),
    );
    if (id == null || user == null) return;
    final result = await ref
        .read(liveRepositoryProvider)
        .addProductsToLive(
          callerId: user.id,
          liveId: widget.liveId,
          itemIds: [id],
        );
    await _tell(result, l10n.liveShopAdded);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final live = ref.watch(liveProvider(widget.liveId)).value;
    if (live == null) return const Center(child: CircularProgressIndicator());
    final all = ref.watch(sellerItemsProvider(live.sellerId)).value ?? [];
    final products = liveShopProducts(live, all);
    final pinnedId = ref.watch(pinnedItemProvider(widget.liveId)).value?.id;

    return DefaultTabController(
      length: LiveShopTab.values.length,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.liveShop,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ),
                if (widget.asSeller) ...[
                  IconButton(
                    key: const Key('liveShopImport'),
                    tooltip: l10n.liveShopImport,
                    icon: const Icon(Icons.playlist_add),
                    onPressed: () => unawaited(
                      _import(all, [for (final p in products) p.id]),
                    ),
                  ),
                  IconButton(
                    key: const Key('liveShopNew'),
                    tooltip: l10n.liveShopNewProduct,
                    icon: const Icon(Icons.add_box_outlined),
                    onPressed: () => unawaited(_addNew()),
                  ),
                ],
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
            child: TextField(
              key: const Key('liveShopSearch'),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.inventorySearchHint,
                isDense: true,
                contentPadding: AppSpacing.hintFieldDense,
              ),
              onChanged: (v) => setState(() => _search = v),
            ),
          ),
          TabBar(
            tabs: [
              for (final tab in LiveShopTab.values)
                Tab(
                  key: Key('tab-${tab.name}'),
                  text:
                      '${_tabLabel(l10n, tab)} '
                      '(${liveShopTab(products, tab, search: _search).length})',
                ),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                for (final tab in LiveShopTab.values)
                  _ShopList(
                    liveId: widget.liveId,
                    tab: tab,
                    items: liveShopTab(products, tab, search: _search),
                    pinnedId: pinnedId,
                    asSeller: widget.asSeller,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _tabLabel(AppLocalizations l10n, LiveShopTab tab) =>
      switch (tab) {
        LiveShopTab.buyNow => l10n.liveShopBuyNow,
        LiveShopTab.auction => l10n.liveShopAuction,
        LiveShopTab.sold => l10n.liveShopSold,
      };
}

class _ShopList extends ConsumerWidget {
  const _ShopList({
    required this.liveId,
    required this.tab,
    required this.items,
    required this.pinnedId,
    required this.asSeller,
  });

  final String liveId;
  final LiveShopTab tab;
  final List<SellerItem> items;
  final String? pinnedId;
  final bool asSeller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    if (items.isEmpty) return Center(child: Text(l10n.liveShopEmpty));
    final chosen = ref.watch(liveProvider(liveId)).value?.productIds ?? [];
    final auctioned = {
      for (final a in ref.watch(liveAuctionsProvider(liveId)).value ?? const [])
        a.itemId,
    };
    final preBidCounts = asSeller
        ? ref.watch(preBidCountsProvider(liveId)).value ?? const {}
        : const <String, int>{};
    final myPreBids = asSeller
        ? const <String, PreBid>{}
        : ref.watch(myPreBidsProvider(liveId)).value ?? const {};
    // Buyers see once, above the Buy Now list, that the seller gets their
    // name and phone.
    final note = !asSeller && tab == LiveShopTab.buyNow ? 1 : 0;
    return ListView.builder(
      key: Key('shopList-${tab.name}'),
      itemCount: items.length + note,
      itemBuilder: (context, index) {
        if (index < note) {
          return const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: BuyNowPrivacyNote(),
          );
        }
        final i = index - note;
        final item = items[i];
        final pinned = item.id == pinnedId;
        return ListTile(
          key: Key('shopItem-${item.id}'),
          selected: pinned,
          leading: pinned ? const Icon(Icons.push_pin) : null,
          title: Text('${formatProductCode(item.code)} · ${item.title}'),
          subtitle: Text(
            [
              formatMillimes(item.priceMillimes),
              if (item.stock > 0)
                l10n.liveShopAvailable(item.stock)
              else
                l10n.inventorySoldOut,
              if (asSeller && !canPin(item)) pinReadinessLabel(l10n, item),
              if ((preBidCounts[item.id] ?? 0) > 0)
                l10n.preBidCount(preBidCounts[item.id]!),
              if (myPreBids[item.id] case final mine?)
                l10n.preBidMine(formatMillimes(mine.maxMillimes)),
            ].join(' · '),
          ),
          trailing: asSeller
              ? _SellerActions(
                  liveId: liveId,
                  item: item,
                  pinned: pinned,
                  canPreBid:
                      item.sellingMethod == SellingMethod.auction &&
                      chosen.contains(item.id) &&
                      !auctioned.contains(item.id),
                )
              : _BuyerAction(liveId: liveId, item: item, tab: tab),
        );
      },
    );
  }
}

class _SellerActions extends ConsumerWidget {
  const _SellerActions({
    required this.liveId,
    required this.item,
    required this.pinned,
    required this.canPreBid,
  });

  final String liveId;
  final SellerItem item;
  final bool pinned;

  /// An auction product chosen for this live: pre-bidding can open (P4-02).
  final bool canPreBid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lives = ref.read(liveRepositoryProvider);
    Future<void> run(Future<Result<void>> action) async {
      final result = await action;
      if (result case Err(:final failure) when context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failureText(l10n, failure))));
      }
    }

    final preBidding =
        canPreBid &&
        (ref.watch(preBiddingItemsProvider(liveId)).value ?? const {}).contains(
          item.id,
        );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (canPreBid)
          IconButton(
            key: Key('preBidding-${item.id}'),
            tooltip: l10n.preBidToggle,
            isSelected: preBidding,
            icon: const Icon(Icons.schedule_outlined),
            selectedIcon: const Icon(Icons.schedule),
            onPressed: () => unawaited(
              run(
                ref
                    .read(auctionRepositoryProvider)
                    .setPreBidding(
                      callerId:
                          ref.read(authRepositoryProvider).currentUser?.id ??
                          '',
                      liveId: liveId,
                      itemId: item.id,
                      enabled: !preBidding,
                    ),
              ),
            ),
          ),
        if (item.sellingMethod == SellingMethod.auction && item.stock > 0)
          IconButton(
            key: Key('startAuction-${item.id}'),
            tooltip: l10n.auctionStart,
            icon: const Icon(Icons.gavel),
            onPressed: () => unawaited(
              startAuctionFlow(context, ref, liveId: liveId, item: item),
            ),
          ),
        if (item.sellingMethod == SellingMethod.fixedPrice &&
            item.stock > 0 &&
            canPin(item))
          IconButton(
            key: Key('startFlash-${item.id}'),
            tooltip: l10n.flashSaleStart,
            icon: const Icon(Icons.bolt),
            onPressed: () => unawaited(
              startFlashSaleFlow(context, ref, liveId: liveId, item: item),
            ),
          ),
        IconButton(
          key: Key('edit-${item.id}'),
          tooltip: l10n.editProduct,
          icon: const Icon(Icons.edit_outlined),
          onPressed: () => unawaited(
            context.push(AppRoutes.liveEditItemFor(liveId, item.id)),
          ),
        ),
        IconButton(
          key: Key('pin-${item.id}'),
          tooltip: pinned ? l10n.unpinButton : l10n.pinButton,
          isSelected: pinned,
          icon: const Icon(Icons.push_pin_outlined),
          selectedIcon: const Icon(Icons.push_pin),
          onPressed: canPin(item) || pinned
              ? () => unawaited(
                  run(
                    pinned
                        ? lives.unpinItem(liveId: liveId)
                        : lives.pinItem(liveId: liveId, itemId: item.id),
                  ),
                )
              : null,
        ),
      ],
    );
  }
}

class _BuyerAction extends ConsumerStatefulWidget {
  const _BuyerAction({
    required this.liveId,
    required this.item,
    required this.tab,
  });

  final String liveId;
  final SellerItem item;
  final LiveShopTab tab;

  @override
  ConsumerState<_BuyerAction> createState() => _BuyerActionState();
}

class _BuyerActionState extends ConsumerState<_BuyerAction> {
  bool _sending = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (widget.tab) {
      LiveShopTab.buyNow => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.item.stock > 0)
            IconButton(
              key: Key('offer-${widget.item.id}'),
              tooltip: l10n.offerMake,
              icon: const Icon(Icons.local_offer_outlined),
              onPressed: () => unawaited(
                makeOfferFlow(
                  context,
                  ref,
                  liveId: widget.liveId,
                  item: widget.item,
                ),
              ),
            ),
          FilledButton(
            key: Key('buy-${widget.item.id}'),
            onPressed: _sending
                ? null
                : () async {
                    setState(() => _sending = true);
                    await buyNowAndTell(
                      context,
                      ref,
                      liveId: widget.liveId,
                      itemId: widget.item.id,
                    );
                    if (mounted) setState(() => _sending = false);
                  },
            child: Text(l10n.buyNow),
          ),
        ],
      ),
      LiveShopTab.auction => _PreBidAction(
        liveId: widget.liveId,
        item: widget.item,
      ),
      LiveShopTab.sold => const SizedBox.shrink(),
    };
  }
}

/// A buyer's pre-bid on an auction product before its auction (P4-02);
/// a gavel when the seller did not open pre-bidding.
class _PreBidAction extends ConsumerStatefulWidget {
  const _PreBidAction({required this.liveId, required this.item});

  final String liveId;
  final SellerItem item;

  @override
  ConsumerState<_PreBidAction> createState() => _PreBidActionState();
}

class _PreBidActionState extends ConsumerState<_PreBidAction> {
  bool _sending = false;

  Future<void> _run(Future<Result<Object?>> action, String okText) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _sending = true);
    final result = await action;
    if (!mounted) return;
    setState(() => _sending = false);
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          Ok() => okText,
          Err(:final failure) => failureText(l10n, failure),
        }),
      ),
    );
  }

  Future<void> _open(int? current) async {
    setState(() => _sending = true);
    await preBidFlow(
      context,
      ref,
      liveId: widget.liveId,
      item: widget.item,
      current: current,
    );
    if (mounted) setState(() => _sending = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final open =
        (ref.watch(preBiddingItemsProvider(widget.liveId)).value ?? const {})
            .contains(widget.item.id);
    final mine = ref
        .watch(myPreBidsProvider(widget.liveId))
        .value?[widget.item.id];
    final started =
        (ref.watch(liveAuctionsProvider(widget.liveId)).value ?? const []).any(
          (a) => a.itemId == widget.item.id,
        );
    if (started || (!open && mine == null)) {
      return Tooltip(
        message: l10n.liveShopAuctionSoon,
        child: const Icon(Icons.gavel),
      );
    }
    final user = ref.read(authRepositoryProvider).currentUser;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (mine != null && user != null)
          IconButton(
            key: Key('preBidCancel-${widget.item.id}'),
            tooltip: l10n.preBidCancel,
            icon: const Icon(Icons.close),
            onPressed: _sending
                ? null
                : () => unawaited(
                    _run(
                      ref
                          .read(auctionRepositoryProvider)
                          .cancelPreBid(
                            liveId: widget.liveId,
                            itemId: widget.item.id,
                            bidderId: user.id,
                          ),
                      l10n.preBidCancel,
                    ),
                  ),
          ),
        TextButton(
          key: Key('preBid-${widget.item.id}'),
          onPressed: _sending || !open
              ? null
              : () => unawaited(_open(mine?.maxMillimes)),
          child: Text(l10n.preBidOpen),
        ),
      ],
    );
  }
}

/// Asks the buyer's maximum for [item] before its auction and saves it as a
/// pre-bid (P4-02). [current] is their pre-bid so far.
Future<void> preBidFlow(
  BuildContext context,
  WidgetRef ref, {
  required String liveId,
  required SellerItem item,
  int? current,
}) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final user = ref.read(authRepositoryProvider).currentUser;
  if (user == null) return;
  final max = await showDialog<int>(
    context: context,
    builder: (_) =>
        MaxBidDialog(floor: item.priceMillimes, current: current, preBid: true),
  );
  if (max == null || !context.mounted) return;
  final result = await ref
      .read(auctionRepositoryProvider)
      .placePreBid(
        liveId: liveId,
        itemId: item.id,
        bidderId: user.id,
        maxMillimes: max,
      );
  messenger.showSnackBar(
    SnackBar(
      content: Text(switch (result) {
        Ok() => l10n.preBidSaved,
        Err(:final failure) => failureText(l10n, failure),
      }),
    ),
  );
}

/// One small line under Buy Now: the seller will see the buyer's name and
/// phone (owner, 18 Dec 2026).
class BuyNowPrivacyNote extends StatelessWidget {
  const BuyNowPrivacyNote({this.compact = false, super.key});

  /// Smaller, with a lock, inside the live room's product card.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final st = LiveRoomStyle.of(context);
    final text = AppLocalizations.of(context).buyNowPrivacyNote;
    if (!compact) {
      return Text(
        text,
        key: const Key('buyNowPrivacyNote'),
        textAlign: TextAlign.center,
        maxLines: 2,
        style: Theme.of(context).textTheme.bodySmall
            ?.copyWith(color: st.textMuted),
      );
    }
    return Row(
      key: const Key('buyNowPrivacyNote'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(Icons.lock_outline, size: 12, color: st.textMuted),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            maxLines: 2,
            style: st.meta.copyWith(color: st.textMuted),
          ),
        ),
      ],
    );
  }
}
