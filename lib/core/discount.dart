/// How a price cut is set: a percentage off, or an amount off. Used by flash
/// sales (P3-06) and coupons (P3-07); `public.flash_discount` in SQL.
enum DiscountKind { percent, amount }

/// The most a percentage can take off.
const int maxDiscountPercent = 90;
