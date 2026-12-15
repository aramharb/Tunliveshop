import 'package:souk_live/features/orders/domain/order.dart';

/// Orders that have not left the seller yet can take more orders in their
/// package (P4-05, `package_open_status()` in SQL).
bool isPackageOpen(OrderStatus status) => switch (status) {
  OrderStatus.awaitingSeller ||
  OrderStatus.confirmed ||
  OrderStatus.preparing ||
  OrderStatus.ready => true,
  _ => false,
};

/// An order leaving its package (back to open, cancelled, expired).
bool leavesPackage(OrderStatus status) => switch (status) {
  OrderStatus.open || OrderStatus.cancelled || OrderStatus.expired => true,
  _ => false,
};

String _norm(String s) => s.trim().toLowerCase();

/// Same governorate, delegation, street and phone, ignoring case and spaces
/// around (`same_delivery_address()` in SQL).
bool sameDeliveryAddress(OrderDelivery a, OrderDelivery b) =>
    a.governorate == b.governorate &&
    _norm(a.delegation) == _norm(b.delegation) &&
    _norm(a.street) == _norm(b.street) &&
    a.phone.trim() == b.phone.trim();

/// The package [order] joins when checked out to [to]: the buyer's oldest
/// order of the same seller, leading its own package, not left yet, going
/// to the same address. Null when it starts its own package.
Order? packageLeadFor(Order order, OrderDelivery to, Iterable<Order> others) {
  final leads = [
    for (final o in others)
      if (o.id != order.id &&
          o.sellerId == order.sellerId &&
          o.buyerId == order.buyerId &&
          o.packageLeadId == null &&
          isPackageOpen(o.status) &&
          o.delivery != null &&
          sameDeliveryAddress(o.delivery!, to))
        o,
  ];
  if (leads.isEmpty) return null;
  int byAge(Order a, Order b) {
    final at = (a.checkedOutAt ?? a.createdAt).compareTo(
      b.checkedOutAt ?? b.createdAt,
    );
    return at != 0 ? at : a.number.compareTo(b.number);
  }

  return (leads..sort(byAge)).first;
}

/// The order that leads the package after [lead] left it: its oldest joined
/// order still waiting to leave, or null.
Order? nextPackageLead(Order lead, Iterable<Order> all) {
  final members = [
    for (final o in all)
      if (o.packageLeadId == lead.id && isPackageOpen(o.status)) o,
  ];
  if (members.isEmpty) return null;
  members.sort((a, b) {
    final at = (a.checkedOutAt ?? a.createdAt).compareTo(
      b.checkedOutAt ?? b.createdAt,
    );
    return at != 0 ? at : a.number.compareTo(b.number);
  });
  return members.first;
}
