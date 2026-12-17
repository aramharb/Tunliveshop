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

/// `next_weekly_start()` in SQL: whole weeks after [base], the first one
/// after [now].
DateTime nextWeeklyStart(DateTime base, DateTime now) {
  const week = Duration(days: 7);
  var weeks = 1;
  if (now.isAfter(base)) {
    weeks = now.difference(base).inSeconds ~/ week.inSeconds + 1;
  }
  return base.add(week * weeks);
}

/// The live planned when a weekly live ends (`plan_next_weekly_live()`):
/// same title, description, tags, cover and settings, a week later, with the
/// products still active and in stock in the same order. Null for a live
/// that does not repeat.
LiveSession? nextWeeklyLive(
  LiveSession ended, {
  required String id,
  required DateTime now,
  required Map<String, SellerItem> items,
}) {
  if (!ended.repeatWeekly) return null;
  final base = ended.scheduledAt ?? ended.startedAt ?? now;
  return LiveSession(
    id: id,
    sellerId: ended.sellerId,
    title: ended.title,
    category: ended.category,
    status: LiveStatus.scheduled,
    scheduledAt: nextWeeklyStart(base, now),
    description: ended.description,
    tags: ended.tags,
    thumbnailUrl: ended.thumbnailUrl,
    verifiedBuyersOnly: ended.verifiedBuyersOnly,
    repeatWeekly: true,
    repeatOf: ended.id,
    productIds: [
      for (final itemId in ended.productIds)
        if (items[itemId] case final item?
            when item.status == ItemStatus.active && item.stock > 0)
          itemId,
    ],
  );
}

/// How long before a planned live its followers and the people who saved it
/// get a reminder (owner, 17 Dec 2026). Same as `live_reminders()` in SQL.
const Duration liveReminderLead = Duration(hours: 1);

/// True when a live planned for [scheduledAt] starts within the reminder
/// lead of [now]: the announcement already says it is soon, so no separate
/// reminder goes out.
bool startsWithinReminderLead(DateTime? scheduledAt, DateTime now) =>
    scheduledAt != null && !scheduledAt.isAfter(now.add(liveReminderLead));

/// True when [live]'s one-hour reminder is due at [now]: still planned and
/// starting within the next hour.
bool liveReminderDue(LiveSession live, DateTime now) {
  final at = live.scheduledAt;
  return live.status == LiveStatus.scheduled &&
      at != null &&
      at.isAfter(now) &&
      startsWithinReminderLead(at, now);
}
