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
