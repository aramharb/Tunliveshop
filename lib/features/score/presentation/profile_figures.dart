import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/money.dart';
import 'package:souk_live/features/score/domain/score.dart';
import 'package:souk_live/features/score/presentation/score_providers.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// The public figures of a person (scope 18.7): buyer score, seller points,
/// money bought and sold; and "closed" when an admin closed the seller. The
/// same for every viewer.
class ProfileFigures extends ConsumerWidget {
  const ProfileFigures({required this.userId, this.oneLine = false, super.key});

  final String userId;

  /// One line that scrolls sideways, so a shop's products stay high on the
  /// page.
  final bool oneLine;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final score = ref.watch(profileScoreProvider(userId)).value;
    if (score == null) return const SizedBox.shrink();
    final error = Theme.of(context).colorScheme.error;
    final asBuyer = [
      _Figure(
        key: const Key('buyerScore'),
        icon: Icons.shopping_bag_outlined,
        text: l10n.scoreBuyer(leftToRight(l10n, '${score.buyerScore}')),
      ),
      _Figure(
        key: const Key('moneyBought'),
        icon: Icons.south_west,
        text: l10n.moneyBought(
          leftToRight(l10n, formatMillimesShort(score.moneyBoughtMillimes)),
        ),
      ),
    ];
    final asSeller = [
      _Figure(
        key: const Key('sellerPoints'),
        icon: Icons.storefront_outlined,
        text: l10n.scoreSeller(formatSellerPoints(score.sellerPoints)),
      ),
      _Figure(
        key: const Key('moneySold'),
        icon: Icons.north_east,
        text: l10n.moneySold(
          leftToRight(l10n, formatMillimesShort(score.moneySoldMillimes)),
        ),
      ),
    ];
    final figures = [
      if (score.closed)
        _Figure(
          key: const Key('sellerClosed'),
          icon: Icons.lock_outline,
          text: l10n.sellerClosedBadge,
          color: error,
        ),
      // What the person mostly does comes first.
      if (score.isSeller) ...[
        ...asSeller,
        ...asBuyer,
      ] else ...[
        ...asBuyer,
        ...asSeller,
      ],
    ];
    return oneLine
        ? SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(spacing: 16, children: figures),
          )
        : Wrap(spacing: 16, runSpacing: 4, children: figures);
  }
}

/// Keeps `-10` and `15 DT` in one piece inside a right-to-left sentence.
String leftToRight(AppLocalizations l10n, String text) =>
    l10n.localeName == 'ar' ? '\u2066$text\u2069' : text;

class _Figure extends StatelessWidget {
  const _Figure({
    required this.icon,
    required this.text,
    this.color,
    super.key,
  });

  final IconData icon;
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 16, color: color),
      const SizedBox(width: 4),
      Flexible(
        child: Text(text, style: TextStyle(color: color)),
      ),
    ],
  );
}
