import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

/// A little slack so "now" chosen a minute ago is not "in the past".
const Duration scheduleGrace = Duration(minutes: 2);

/// Checks a live before it is saved (scope 2.4): a title, a start time not in
/// the past, and products that belong to the seller and are not drafts.
/// Returns the live trimmed, with duplicate product ids removed.
Result<LiveSession> validateLivePlan(
  LiveSession live, {
  required DateTime now,
  required Map<String, SellerItem> items,
}) {
  final title = live.title.trim();
  if (title.isEmpty || title.length > 120 || live.category.isEmpty) {
    return const Err(RuleFailure(RuleCode.invalidLive));
  }
  final at = live.scheduledAt;
  if (at != null && at.isBefore(now.subtract(scheduleGrace))) {
    return const Err(RuleFailure(RuleCode.scheduleInPast));
  }
  final ids = <String>[];
  for (final id in live.productIds) {
    final item = items[id];
    if (item == null || item.sellerId != live.sellerId) {
      return const Err(RuleFailure(RuleCode.notFound));
    }
    if (item.status == ItemStatus.draft) {
      return const Err(RuleFailure(RuleCode.invalidLive));
    }
    if (!ids.contains(id)) ids.add(id);
  }
  final tags = {
    for (final t in live.tags)
      if (t.trim().isNotEmpty) t.trim().toLowerCase().replaceFirst('#', ''),
  }.take(10).toList();
  String? clean(String? v) => (v == null || v.trim().isEmpty) ? null : v.trim();
  return Ok(
    live.copyWith(
      title: title,
      description: clean(live.description),
      tags: tags,
      productIds: ids,
    ),
  );
}

/// Moves the product at [from] to [to] in a presentation list.
List<String> moveProduct(List<String> ids, int from, int to) {
  if (from < 0 || from >= ids.length || to < 0 || to >= ids.length) {
    return ids;
  }
  final list = [...ids];
  final id = list.removeAt(from);
  list.insert(to, id);
  return list;
}
