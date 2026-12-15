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
import 'package:souk_live/features/seller_items/domain/pin_rule.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Seller reviews their products before going live: each one shows whether
/// it can be pinned (code, price and quantity, scope 18.2) or what it still
/// needs. The full product editor comes with P1-03.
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
    final items = [
      ...?(live == null
          ? null
          : ref.watch(sellerItemsProvider(live.sellerId)).value),
    ]..sort((a, b) => a.code.compareTo(b.code));
    final onAir = live?.status == LiveStatus.live;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.prepareLiveTitle)),
      body: items.isEmpty
          ? Center(child: Text(l10n.noItems))
          : ListView(
              children: [
                for (final item in items) _ProductTile(item: item),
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
                  onPressed: _starting ? null : () => unawaited(_goLive()),
                  child: Text(l10n.goLiveButton),
                ),
        ),
      ),
    );
  }
}

class _ProductTile extends StatelessWidget {
  const _ProductTile({required this.item});

  final SellerItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final ready = canPin(item);
    return ListTile(
      key: Key('item-${item.id}'),
      leading: Icon(
        ready ? Icons.check_circle : Icons.error_outline,
        color: ready ? theme.colorScheme.primary : theme.colorScheme.error,
      ),
      title: Text('${formatProductCode(item.code)} · ${item.title}'),
      subtitle: Text(
        [
          sellingMethodLabel(l10n, item.sellingMethod),
          formatMillimes(item.priceMillimes),
          l10n.itemStock(item.stock),
          pinReadinessLabel(l10n, item),
        ].join(' · '),
      ),
    );
  }
}
