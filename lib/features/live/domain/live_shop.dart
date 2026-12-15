import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/seller_items/domain/inventory.dart';
import 'package:souk_live/features/seller_items/domain/pin_rule.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

/// Tabs of the live shop sheet (scope 2.7, 3.5). Giveaways and offers come in
/// later phases.
enum LiveShopTab { buyNow, auction, sold }

/// The products of [live] in presentation order. A live with no chosen
/// products shows every active product of the seller, sorted by code. Drafts
/// and inactive products never show.
List<SellerItem> liveShopProducts(LiveSession live, List<SellerItem> items) {
  final byId = {for (final i in items) i.id: i};
  final chosen = live.productIds.isEmpty
      ? (items.toList()..sort((a, b) => a.code.compareTo(b.code)))
      : [for (final id in live.productIds) ?byId[id]];
  return [
    for (final item in chosen)
      if (item.sellerId == live.sellerId && item.status == ItemStatus.active)
        item,
  ];
}

/// The products of one tab matching [search] (name in any Arabizi spelling,
/// or code such as `#12`), keeping presentation order.
List<SellerItem> liveShopTab(
  List<SellerItem> products,
  LiveShopTab tab, {
  String search = '',
}) {
  final matching = filterInventory(
    products,
    InventoryQuery(text: search),
  ).map((i) => i.id).toSet();
  bool inTab(SellerItem i) => switch (tab) {
    LiveShopTab.buyNow =>
      i.sellingMethod == SellingMethod.fixedPrice && i.stock > 0,
    LiveShopTab.auction =>
      i.sellingMethod == SellingMethod.auction && i.stock > 0,
    LiveShopTab.sold => i.stock == 0,
  };
  return [
    for (final i in products)
      if (matching.contains(i.id) && inTab(i)) i,
  ];
}

/// The next product to show after [currentId], in presentation order, wrapping
/// round and skipping products that cannot be pinned. Null when none can.
SellerItem? nextToPin(List<SellerItem> products, String? currentId) {
  if (products.isEmpty) return null;
  final start = products.indexWhere((i) => i.id == currentId);
  for (var step = 1; step <= products.length; step++) {
    final item = products[(start + step) % products.length];
    if (item.id != currentId && canPin(item)) return item;
  }
  return null;
}
