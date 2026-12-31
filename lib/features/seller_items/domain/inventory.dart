import 'package:souk_live/core/catalog/categories.dart';
import 'package:souk_live/core/catalog/tags.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/text/arabizi.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

/// Stock filter of the inventory (scope 2.3).
enum StockFilter { all, inStock, lowStock, soldOut }

/// Search and filters of the seller's inventory. Null means "any".
class InventoryQuery {
  const InventoryQuery({
    this.text = '',
    this.category,
    this.stock = StockFilter.all,
    this.method,
    this.status,
  });

  final String text;
  final String? category;
  final StockFilter stock;
  final SellingMethod? method;
  final ItemStatus? status;

  InventoryQuery copyWith({
    String? text,
    String? Function()? category,
    StockFilter? stock,
    SellingMethod? Function()? method,
    ItemStatus? Function()? status,
  }) => InventoryQuery(
    text: text ?? this.text,
    category: category == null ? this.category : category(),
    stock: stock ?? this.stock,
    method: method == null ? this.method : method(),
    status: status == null ? this.status : status(),
  );
}

/// Whether [text] searches for a product code: `#12`, `12` or `012`.
int? codeQuery(String text) {
  final t = text.trim().replaceFirst('#', '');
  return RegExp(r'^\d{1,6}$').hasMatch(t) ? int.parse(t) : null;
}

/// Applies [q] to [items], sorted by code.
List<SellerItem> filterInventory(List<SellerItem> items, InventoryQuery q) {
  final code = codeQuery(q.text);
  final words = normalizeArabizi(q.text);
  bool matchesText(SellerItem i) {
    if (q.text.trim().isEmpty) return true;
    if (code != null && i.code == code) return true;
    return normalizeArabizi('${i.title} ${i.description ?? ''}')
        .contains(words);
  }

  bool matchesStock(SellerItem i) => switch (q.stock) {
    StockFilter.all => true,
    StockFilter.inStock => i.stock > 0,
    StockFilter.lowStock => i.stock > 0 && i.stock <= lowStockThreshold,
    StockFilter.soldOut => i.stock == 0,
  };

  return items
      .where(
        (i) =>
            matchesText(i) &&
            matchesStock(i) &&
            (q.category == null || matchesCategory(i.category, q.category!)) &&
            (q.method == null || i.sellingMethod == q.method) &&
            (q.status == null || i.status == q.status),
      )
      .toList()
    ..sort((a, b) => a.code.compareTo(b.code));
}

/// Checks a product the way the server does. A draft needs only a title;
/// an active or inactive product also needs a category, a price above 0 and a
/// quantity of 0 or more. Returns it trimmed, or the rule it breaks.
Result<SellerItem> validateItem(SellerItem item) {
  final title = item.title.trim();
  if (title.isEmpty || title.length > 120) {
    return const Err(RuleFailure(RuleCode.invalidItem));
  }
  if (item.stock < 0 || item.priceMillimes < 0) {
    return const Err(RuleFailure(RuleCode.invalidItem));
  }
  if (item.status != ItemStatus.draft &&
      (item.category.isEmpty || item.priceMillimes <= 0)) {
    return const Err(RuleFailure(RuleCode.invalidItem));
  }
  String? clean(String? v) => (v == null || v.trim().isEmpty) ? null : v.trim();
  return Ok(
    item.copyWith(
      title: title,
      description: clean(item.description),
      size: clean(item.size),
      color: clean(item.color),
      tags: normalizeTags(item.tags),
    ),
  );
}

/// A buyer who is not a seller has at most this many items on sale at once
/// (scope 18.8, ADR 0022).
const int buyerItemsOnSale = 5;

/// "On sale" of ADR 0022: active with at least one piece left.
bool isOnSale(SellerItem item) =>
    item.status == ItemStatus.active && item.stock > 0;

final RegExp _categoryId = RegExp(r'^[a-z]+(\.[a-z]+)?$');

/// Why a buyer who is not a seller cannot have [item] (`items_buyer_rules` in
/// SQL); null when they can. [before] is the same item as saved now and
/// [all] every item, of anyone.
///
/// Only a fixed price, never for the live only, always with a category, and
/// with a governorate once active. An item that becomes on sale also needs a
/// free place among the owner's [buyerItemsOnSale].
RuleCode? buyerItemRefusal(
  SellerItem item, {
  required SellerItem? before,
  required Iterable<SellerItem> all,
}) {
  if (item.sellingMethod != SellingMethod.fixedPrice ||
      item.liveOnly ||
      !_categoryId.hasMatch(item.category) ||
      item.status == ItemStatus.active && item.governorate == null) {
    return RuleCode.invalidItem;
  }
  if (!isOnSale(item) || before != null && isOnSale(before)) return null;
  final others = all.where(
    (i) => i.sellerId == item.sellerId && i.id != item.id && isOnSale(i),
  );
  return others.length >= buyerItemsOnSale ? RuleCode.buyerItemLimit : null;
}
