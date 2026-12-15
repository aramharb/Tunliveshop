import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/features/coupons/domain/coupon.dart';
import 'package:souk_live/features/loyalty/domain/loyalty.dart';
import 'package:souk_live/features/loyalty/presentation/loyalty_providers.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// The buyer's points, badges, reward codes and points history
/// (scope 3.13).
class LoyaltyScreen extends ConsumerWidget {
  const LoyaltyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final entries = ref.watch(myLoyaltyEntriesProvider).value ?? const [];
    final rewards = ref.watch(myRewardCodesProvider).value ?? const [];
    final now = ref.read(appClockProvider)();
    final points = entries.fold(0, (s, e) => s + e.points);
    final completed = entries
        .where((e) => e.kind == LoyaltyEntryKind.earned)
        .length;
    final badges = loyaltyBadges(points: points, completedOrders: completed);
    final next = nextLoyaltyBadge(points);
    final date = DateFormat('dd/MM/yyyy');
    return Scaffold(
      appBar: AppBar(title: Text(l10n.loyaltyTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            l10n.loyaltyPoints(points),
            key: const Key('loyaltyPoints'),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          if (next != null)
            Text(
              l10n.loyaltyNext(next.missing, _badgeName(l10n, next.badge)),
              key: const Key('loyaltyNext'),
            ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final b in LoyaltyBadge.values)
                Chip(
                  key: Key('badge-${b.name}'),
                  avatar: Icon(
                    badges.contains(b)
                        ? Icons.workspace_premium
                        : Icons.lock_outline,
                    size: 18,
                  ),
                  label: Text(_badgeName(l10n, b)),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l10n.loyaltyNotMoney,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          if (rewards.isNotEmpty) ...[
            const Divider(height: 32),
            Text(
              l10n.loyaltyRewards,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            for (final c in rewards)
              _RewardTile(coupon: c, now: now, date: date),
          ],
          const Divider(height: 32),
          Text(
            l10n.loyaltyHistory,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          if (entries.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(l10n.loyaltyEmpty, key: const Key('loyaltyEmpty')),
            ),
          for (final e in entries)
            ListTile(
              key: Key('loyaltyEntry-${e.orderId}-${e.kind.name}'),
              contentPadding: EdgeInsets.zero,
              leading: Icon(
                e.kind == LoyaltyEntryKind.earned
                    ? Icons.add_circle_outline
                    : Icons.undo,
              ),
              title: Text(
                e.kind == LoyaltyEntryKind.earned
                    ? l10n.loyaltyEarned(
                        ref.watch(userNameProvider(e.sellerId)),
                      )
                    : l10n.loyaltyReversed,
              ),
              subtitle: Text(date.format(e.createdAt)),
              trailing: Text(e.points > 0 ? '+${e.points}' : '${e.points}'),
            ),
        ],
      ),
    );
  }
}

String _badgeName(AppLocalizations l10n, LoyaltyBadge b) => switch (b) {
  LoyaltyBadge.firstOrder => l10n.badgeFirstOrder,
  LoyaltyBadge.bronze => l10n.badgeBronze,
  LoyaltyBadge.silver => l10n.badgeSilver,
  LoyaltyBadge.gold => l10n.badgeGold,
};

class _RewardTile extends ConsumerWidget {
  const _RewardTile({
    required this.coupon,
    required this.now,
    required this.date,
  });

  final Coupon coupon;
  final DateTime now;
  final DateFormat date;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final c = coupon;
    final off = switch (c.kind) {
      DiscountKind.percent => l10n.flashOff(c.value),
      DiscountKind.amount => '-${formatMillimes(c.value)}',
    };
    final state = c.uses > 0
        ? l10n.loyaltyRewardUsed
        : c.isValidAt(now)
        ? l10n.couponExpires(date.format(c.expiresAt))
        : l10n.couponOff;
    return ListTile(
      key: Key('reward-${c.code}'),
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.card_giftcard),
      title: SelectableText(c.code),
      subtitle: Text(
        [ref.watch(userNameProvider(c.sellerId)), off, state].join(' · '),
      ),
    );
  }
}
