import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/fake/fake_seed.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/purchases/presentation/product_line_card.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Seller home: their lives, a new live, and the buyers who still wait on the
/// seller after a live (scope 18.1).
class StudioScreen extends ConsumerWidget {
  const StudioScreen({super.key});

  Future<void> _newLive(BuildContext context, WidgetRef ref) async {
    final seller = ref.read(currentUserProvider).value;
    if (seller == null) return;
    final draft = await showDialog<(String, String)>(
      context: context,
      builder: (_) => const _NewLiveDialog(),
    );
    if (draft == null || !context.mounted) return;
    final result = await ref
        .read(liveRepositoryProvider)
        .createLive(sellerId: seller.id, title: draft.$1, category: draft.$2);
    if (!context.mounted) return;
    switch (result) {
      case Ok(:final value):
        unawaited(context.push(AppRoutes.prepareLiveFor(value.id)));
      case Err(:final failure):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(failureText(AppLocalizations.of(context), failure)),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final seller = ref.watch(currentUserProvider).value;
    if (seller == null) return const SizedBox.shrink();
    final lives = ref.watch(sellerLivesProvider(seller.id)).value ?? [];
    final open =
        ref.watch(openPurchasesForSellerProvider(seller.id)).value ?? [];
    final byProduct = purchasesByProduct(open).entries.toList();
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.sellerStudioTitle)),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('newLive'),
        onPressed: () => unawaited(_newLive(context, ref)),
        icon: const Icon(Icons.add),
        label: Text(l10n.studioNewLive),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          ListTile(
            key: const Key('myShop'),
            leading: const Icon(Icons.storefront_outlined),
            title: Text(l10n.shopMyShop),
            subtitle: Text(l10n.shopSetUp),
            onTap: () => unawaited(context.push(AppRoutes.studioShop)),
          ),
          ListTile(
            key: const Key('inventory'),
            leading: const Icon(Icons.inventory_2_outlined),
            title: Text(l10n.studioInventory),
            onTap: () => unawaited(context.push(AppRoutes.inventory)),
          ),
          ListTile(
            key: const Key('viewMyShop'),
            leading: const Icon(Icons.visibility_outlined),
            title: Text(l10n.shopOpen),
            onTap: () => unawaited(context.push(AppRoutes.shopFor(seller.id))),
          ),
          const Divider(),
          _SectionTitle(text: l10n.studioOpenPurchasesTitle),
          if (byProduct.isEmpty)
            ListTile(title: Text(l10n.studioOpenPurchasesEmpty))
          else
            for (final entry in byProduct)
              ProductLineCard(
                key: Key('studioLine-${entry.key}'),
                itemId: entry.key,
                line: entry.value,
              ),
          const Divider(),
          _SectionTitle(text: l10n.studioMyLives),
          if (lives.isEmpty)
            ListTile(title: Text(l10n.studioNoLives))
          else
            for (final live in lives)
              ListTile(
                key: Key('studioLive-${live.id}'),
                leading: Icon(
                  switch (live.status) {
                    LiveStatus.live => Icons.videocam,
                    LiveStatus.scheduled => Icons.schedule,
                    LiveStatus.ended => Icons.check,
                  },
                  color: live.status == LiveStatus.live
                      ? theme.colorScheme.primary
                      : null,
                ),
                title: Text(live.title),
                subtitle: Text(
                  [
                    categoryLabel(l10n, live.category),
                    switch (live.status) {
                      LiveStatus.live => l10n.liveNowBadge,
                      LiveStatus.scheduled => l10n.upcomingBadge,
                      LiveStatus.ended => l10n.liveEnded,
                    },
                  ].join(' · '),
                ),
                onTap: switch (live.status) {
                  LiveStatus.scheduled => () => unawaited(
                    context.push(AppRoutes.prepareLiveFor(live.id)),
                  ),
                  LiveStatus.live => () => unawaited(
                    context.push(AppRoutes.sellerLiveFor(live.id)),
                  ),
                  LiveStatus.ended => null,
                },
              ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}

/// Asks for the live's title and category.
class _NewLiveDialog extends StatefulWidget {
  const _NewLiveDialog();

  @override
  State<_NewLiveDialog> createState() => _NewLiveDialogState();
}

class _NewLiveDialogState extends State<_NewLiveDialog> {
  final TextEditingController _title = TextEditingController();
  String _category = Categories.clothes;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.studioNewLive),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            key: const Key('newLiveTitle'),
            controller: _title,
            autofocus: true,
            decoration: InputDecoration(labelText: l10n.newLiveTitleLabel),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          Text(l10n.newLiveCategoryLabel),
          Wrap(
            spacing: 6,
            children: [
              for (final c in Categories.all)
                ChoiceChip(
                  label: Text(categoryLabel(l10n, c)),
                  selected: _category == c,
                  onSelected: (_) => setState(() => _category = c),
                ),
            ],
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('newLiveCreate'),
          onPressed: _title.text.trim().isEmpty
              ? null
              : () =>
                    Navigator.of(context).pop((_title.text.trim(), _category)),
          child: Text(l10n.newLiveCreate),
        ),
      ],
    );
  }
}
