import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/web_dashboard.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/seller_items/domain/pin_rule.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Last check before going live: the live's products in presentation order
/// (scope 2.4), each showing whether it can be pinned (scope 18.2) or what it
/// still needs. With no products chosen, all active products are listed.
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
    final all = [
      ...?(live == null
          ? null
          : ref.watch(sellerItemsProvider(live.sellerId)).value),
    ];
    final byId = {for (final i in all) i.id: i};
    final planned = live?.productIds ?? const <String>[];
    final items = planned.isEmpty
        ? (all.where((i) => i.status == ItemStatus.active).toList()
            ..sort((a, b) => a.code.compareTo(b.code)))
        : [for (final id in planned) ?byId[id]];
    final onAir = live?.status == LiveStatus.live;
    final interested = ref.watch(interestedCountProvider(widget.liveId)).value;
    final web = ref.watch(webDashboardProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.prepareLiveTitle),
        actions: [
          if (live?.status == LiveStatus.scheduled)
            IconButton(
              key: const Key('editLive'),
              tooltip: l10n.liveEdit,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () =>
                  unawaited(context.push(AppRoutes.editLiveFor(widget.liveId))),
            ),
        ],
      ),
      body: items.isEmpty
          ? Center(child: Text(l10n.noItems))
          : ListView(
              children: [
                if (interested != null)
                  ListTile(
                    key: const Key('interestedCount'),
                    leading: const Icon(Icons.bookmark_outline),
                    title: Text(l10n.interestedCount(interested)),
                    subtitle: live?.repeatWeekly ?? false
                        ? Text(l10n.liveWeekly)
                        : null,
                  ),
                if (planned.isEmpty)
                  ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: Text(l10n.prepareNoProducts),
                  ),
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
                    web
                        ? AppRoutes.sellerControlFor(widget.liveId)
                        : AppRoutes.sellerLiveFor(widget.liveId),
                  ),
                  child: Text(l10n.studioOpenLive),
                )
              // The camera is the phone's: the web plans, the phone goes
              // live (P4-08).
              : web
              ? ListTile(
                  key: const Key('webGoLiveNote'),
                  leading: const Icon(Icons.phone_android),
                  title: Text(l10n.webGoLiveFromPhone),
                )
              : Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        key: const Key('techCheck'),
                        onPressed: () => unawaited(
                          context.push(AppRoutes.liveCheckFor(widget.liveId)),
                        ),
                        child: Text(l10n.techCheck),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        key: const Key('goLive'),
                        onPressed: _starting
                            ? null
                            : () => unawaited(_goLive()),
                        child: Text(l10n.goLiveButton),
                      ),
                    ),
                  ],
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
