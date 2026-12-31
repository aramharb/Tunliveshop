import 'package:souk_live/features/auth/domain/app_user.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/score/domain/score.dart';

/// Which people the admin list shows (scope 18.7).
enum AdminFilter { all, buyers, sellers, closed }

/// One line of the admin's user list.
class AdminUserRow {
  const AdminUserRow({
    required this.user,
    required this.score,
    required this.openReports,
  });

  final AppUser user;
  final ProfileScore score;

  /// Open reports against this person (sellers).
  final int openReports;
}

/// Everything the admin sees about one person.
class AdminUserDetail {
  const AdminUserDetail({
    required this.user,
    required this.score,
    required this.ordersAsBuyer,
    required this.ordersAsSeller,
    required this.openReports,
    required this.totalReports,
    required this.reports,
    required this.ledger,
  });

  final AppUser user;
  final ProfileScore score;

  /// Number of orders by status, as a buyer and as a seller.
  final Map<OrderStatus, int> ordersAsBuyer;
  final Map<OrderStatus, int> ordersAsSeller;
  final int openReports;
  final int totalReports;

  /// Reports against this person, newest first.
  final List<SellerReport> reports;

  /// Both ledgers, newest first.
  final List<ScoreEntry> ledger;

  int get expired => ordersAsBuyer[OrderStatus.expired] ?? 0;
  int get refused => ordersAsBuyer[OrderStatus.refused] ?? 0;
}

/// The rows [filter] and [query] keep: a name or username that contains the
/// query, ignoring case.
List<AdminUserRow> filterAdminUsers(
  Iterable<AdminUserRow> rows, {
  AdminFilter filter = AdminFilter.all,
  String query = '',
}) {
  final q = query.trim().toLowerCase();
  return rows.where((r) {
    final matches = switch (filter) {
      AdminFilter.all => true,
      AdminFilter.buyers => !r.user.isSeller,
      AdminFilter.sellers => r.user.isSeller,
      AdminFilter.closed => r.score.closed,
    };
    if (!matches) return false;
    if (q.isEmpty) return true;
    return r.user.displayName.toLowerCase().contains(q) ||
        (r.user.username?.toLowerCase().contains(q) ?? false);
  }).toList();
}

/// The largest point change an admin may give or take at once.
const int maxAdminPoints = 1000;
