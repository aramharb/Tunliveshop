import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/features/discovery/presentation/for_you_providers.dart';
import 'package:souk_live/features/discovery/presentation/market_product_card.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// "Lik inti" at the top of the Accueil (P4-21): a row of products picked
/// from the buyer's searches and views, swiped sideways. Hidden while it
/// first loads, when it fails and when nothing is on sale for them, so the
/// feed under it always shows.
class ForYouStrip extends ConsumerWidget {
  const ForYouStrip({super.key});

  static const double cardWidth = 150;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final products = ref.watch(forYouProductsProvider).value ?? const [];
    if (products.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Column(
      key: const Key('forYouStrip'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.page,
            8,
            AppSpacing.page,
            4,
          ),
          child: Semantics(
            header: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.forYouTitle, style: theme.textTheme.titleMedium),
                Text(
                  l10n.forYouHint,
                  style: theme.textTheme.bodySmall,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
        SizedBox(
          height: MarketProductCard.heightFor(context, cardWidth),
          child: ListView.separated(
            key: const Key('forYouList'),
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
            itemCount: products.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, i) => SizedBox(
              key: Key('forYou-${products[i].id}'),
              width: cardWidth,
              child: MarketProductCard(
                product: products[i],
                width: cardWidth,
                index: i,
                keyPrefix: 'forYouProduct',
              ),
            ),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}
