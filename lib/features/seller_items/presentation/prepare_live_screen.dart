import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/seller_items/domain/item_check.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Seller checks each item before going live. "Ebda el live" stays disabled
/// until at least one item is fully checked (rule FE-20); the backend checks
/// the same rule again.
class PrepareLiveScreen extends ConsumerStatefulWidget {
  const PrepareLiveScreen({required this.liveId, super.key});

  final String liveId;

  @override
  ConsumerState<PrepareLiveScreen> createState() => _PrepareLiveScreenState();
}

class _PrepareLiveScreenState extends ConsumerState<PrepareLiveScreen> {
  bool _starting = false;

  Future<void> _goLive() async {
    setState(() => _starting = true);
    final result = await ref
        .read(liveRepositoryProvider)
        .startLive(widget.liveId);
    if (!mounted) return;
    setState(() => _starting = false);
    switch (result) {
      case Ok():
        context.pushReplacement(AppRoutes.sellerLiveFor(widget.liveId));
      case Err(:final failure):
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(failureText(AppLocalizations.of(context), failure)),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final live = ref.watch(liveProvider(widget.liveId)).value;
    final checks = ref.watch(liveChecksProvider(widget.liveId)).value ?? [];
    final items = live == null
        ? const <SellerItem>[]
        : ref.watch(sellerItemsProvider(live.sellerId)).value ?? [];
    final checkedCount = checks.where((c) => c.isComplete).length;
    final ready = canGoLive(checks);
    final onAir = live?.status == LiveStatus.live;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.prepareLiveTitle)),
      body: items.isEmpty
          ? Center(child: Text(l10n.noItems))
          : ListView(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    ready
                        ? l10n.checkedCount(checkedCount, items.length)
                        : l10n.goLiveBlocked,
                    key: const Key('checkSummary'),
                  ),
                ),
                for (final item in items)
                  _ItemCheckTile(
                    item: item,
                    check:
                        checks.where((c) => c.itemId == item.id).firstOrNull ??
                        ItemCheck(itemId: item.id, liveId: widget.liveId),
                  ),
                const SizedBox(height: 80),
              ],
            ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: onAir
              ? FilledButton(
                  onPressed: () => context.pushReplacement(
                    AppRoutes.sellerLiveFor(widget.liveId),
                  ),
                  child: Text(l10n.studioOpenLive),
                )
              : FilledButton(
                  key: const Key('goLive'),
                  onPressed: ready && !_starting
                      ? () => unawaited(_goLive())
                      : null,
                  child: Text(l10n.goLiveButton),
                ),
        ),
      ),
    );
  }
}

class _ItemCheckTile extends ConsumerWidget {
  const _ItemCheckTile({required this.item, required this.check});

  final SellerItem item;
  final ItemCheck check;

  void _save(WidgetRef ref, BuildContext context, ItemCheck next) {
    unawaited(
      ref.read(liveRepositoryProvider).saveCheck(next).then((result) {
        if (result case Err(:final failure) when context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(failureText(AppLocalizations.of(context), failure)),
            ),
          );
        }
      }),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final rows = <(String, bool, ItemCheck Function(bool))>[
      (l10n.checkPhoto, check.photoOk, (v) => check.copyWith(photoOk: v)),
      (l10n.checkPrice, check.priceOk, (v) => check.copyWith(priceOk: v)),
      (l10n.checkSize, check.sizeOk, (v) => check.copyWith(sizeOk: v)),
      (
        l10n.checkCondition,
        check.conditionOk,
        (v) => check.copyWith(conditionOk: v),
      ),
      (l10n.checkStock, check.stockOk, (v) => check.copyWith(stockOk: v)),
    ];
    return ExpansionTile(
      key: Key('item-${item.id}'),
      leading: Icon(
        check.isComplete ? Icons.check_circle : Icons.radio_button_unchecked,
        color: check.isComplete ? theme.colorScheme.primary : null,
      ),
      title: Text(item.title),
      subtitle: Text(
        [
          formatMillimes(item.priceMillimes),
          ?item.size,
          if (check.isComplete) l10n.checkComplete,
        ].join(' · '),
      ),
      children: [
        for (final (label, value, apply) in rows)
          CheckboxListTile(
            title: Text(label),
            value: value,
            onChanged: (v) => _save(ref, context, apply(v ?? false)),
          ),
      ],
    );
  }
}
