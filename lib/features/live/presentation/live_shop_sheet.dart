import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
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
    return ListView.builder(
      key: Key('shopList-${tab.name}'),
      itemCount: items.length,
      itemBuilder: (context, i) {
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
            ].join(' · '),
          ),
          trailing: asSeller
              ? _SellerActions(liveId: liveId, item: item, pinned: pinned)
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
  });

  final String liveId;
  final SellerItem item;
  final bool pinned;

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

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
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
      LiveShopTab.auction => Tooltip(
        message: l10n.liveShopAuctionSoon,
        child: const Icon(Icons.gavel),
      ),
      LiveShopTab.sold => const SizedBox.shrink(),
    };
  }
}
