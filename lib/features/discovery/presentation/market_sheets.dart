import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/fake/fake_seed.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/discovery/presentation/category_icon.dart';
import 'package:souk_live/features/discovery/presentation/market_view_model.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Picks where the products are: one governorate opens Locale on it, "Kol el
/// wilayet" goes back to Découvrir. Closing the sheet changes nothing.
Future<void> pickMarketGovernorate(BuildContext context, WidgetRef ref) async {
  final current = ref.read(marketViewModelProvider).filter.governorate;
  final picked = await showModalBottomSheet<({Governorate? value})>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) => FractionallySizedBox(
      heightFactor: 0.8,
      child: Builder(
        builder: (context) {
          final l10n = AppLocalizations.of(context);
          return Column(
            children: [
              Text(
                l10n.marketPickGovernorate,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Expanded(
                child: ListView(
                  key: const Key('marketGovernorates'),
                  children: [
                    for (final g in [null, ...Governorate.values])
                      ListTile(
                        key: Key('marketGovernorate-${g?.name ?? 'all'}'),
                        title: Text(g?.label ?? l10n.filterAnyGovernorate),
                        trailing: g == current ? const Icon(Icons.check) : null,
                        onTap: () => Navigator.of(context).pop((value: g)),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    ),
  );
  if (picked == null || !context.mounted) return;
  final feed = ref.read(marketViewModelProvider.notifier);
  switch (picked.value) {
    case final governorate?:
      feed.showGovernorate(governorate);
    case null:
      feed.showAll();
  }
}

/// Plus: picks the category of the feed.
Future<void> pickMarketCategory(BuildContext context) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => const SingleChildScrollView(
        child: _CategoryTiles(keyPrefix: 'marketCategory'),
      ),
    );

/// The three-line menu: categories, then shortcuts to the buyer's pages.
Future<void> showMarketMenu(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => _MarketMenu(page: context),
);

class _MarketMenu extends StatelessWidget {
  const _MarketMenu({required this.page});

  /// The page under the sheet: it opens the shortcut once the sheet closed.
  final BuildContext page;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      key: const Key('marketMenuSheet'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Title(l10n.itemCategory),
          const _CategoryTiles(keyPrefix: 'menuCategory'),
          _Title(l10n.marketShortcuts),
          for (final (icon, label, path, isTab) in [
            (Icons.live_tv_outlined, l10n.navLive, AppRoutes.lives, true),
            (
              Icons.receipt_long_outlined,
              l10n.navOrders,
              AppRoutes.myOrders,
              true,
            ),
            (Icons.bookmark_outline, l10n.profileSaved, AppRoutes.saved, false),
            (
              Icons.home_outlined,
              l10n.addressesTitle,
              AppRoutes.addresses,
              false,
            ),
          ])
            ListTile(
              key: Key('menuShortcut-$path'),
              leading: Icon(icon),
              title: Text(label),
              onTap: () {
                Navigator.of(context).pop();
                // A tab switches the bar; a page comes back to Accueil.
                isTab ? page.go(path) : unawaited(page.push(path));
              },
            ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}

/// "Kol chay" and every category; a tap filters the feed and closes the
/// sheet.
class _CategoryTiles extends ConsumerWidget {
  const _CategoryTiles({required this.keyPrefix});

  final String keyPrefix;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final current = ref.watch(
      marketViewModelProvider.select((s) => s.filter.category),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final c in [null, ...Categories.all])
          ListTile(
            key: Key('$keyPrefix-${c ?? 'all'}'),
            leading: Icon(c == null ? Icons.apps : categoryIcon(c)),
            title: Text(c == null ? l10n.categoryAll : categoryLabel(l10n, c)),
            trailing: c == current ? const Icon(Icons.check) : null,
            onTap: () {
              ref.read(marketViewModelProvider.notifier).setCategory(c);
              Navigator.of(context).pop();
            },
          ),
      ],
    );
  }
}
