import 'package:souk_live/features/seller_items/domain/seller_item.dart';

/// What a product still needs before it can be pinned in a live.
enum PinBlocker { notActive, noCode, noPrice, noStock }

/// Scope 18.2: a product can be pinned once it has a code, a selling method,
/// a price and a quantity. The selling method always has a value, so it is
/// never missing. Drafts and inactive products cannot be pinned either.
/// Empty list means the product can be pinned.
List<PinBlocker> pinBlockers(SellerItem item) => [
  if (item.status != ItemStatus.active) PinBlocker.notActive,
  if (item.code <= 0) PinBlocker.noCode,
  if (item.priceMillimes <= 0) PinBlocker.noPrice,
  if (item.stock <= 0) PinBlocker.noStock,
];

bool canPin(SellerItem item) => pinBlockers(item).isEmpty;
