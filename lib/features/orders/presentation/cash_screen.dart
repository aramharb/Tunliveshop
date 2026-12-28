import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/orders/presentation/order_providers.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// The seller's cash check (scope 2.16): what is still to collect, what the
/// delivery company holds, what reached the seller. The seller ticks the
/// orders whose cash came in and records them as one settlement.
class CashScreen extends ConsumerStatefulWidget {
  const CashScreen({super.key});

  @override
  ConsumerState<CashScreen> createState() => _CashScreenState();
}

class _CashScreenState extends ConsumerState<CashScreen> {
  final Set<String> _picked = {};
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final orders = ref.watch(sellerOrdersProvider).value ?? const [];
    final settlements =
        ref.watch(sellerSettlementsProvider).value ?? const <Settlement>[];
    final summary = cashSummary(orders);
    final awaiting = [
      for (final o in orders)
        if (o.order.settlementStatus == SettlementStatus.awaiting) o,
    ];
    // Orders settled elsewhere (on their own page) leave the selection.
    _picked.removeWhere((id) => !awaiting.any((o) => o.order.id == id));
    final pickedTotal = awaiting
        .where((o) => _picked.contains(o.order.id))
        .fold(0, (s, o) => s + (o.order.cashCollectedMillimes ?? 0));
    final dates = DateFormat('dd/MM/yyyy');
    return Scaffold(
      appBar: AppBar(title: Text(l10n.cashTitle)),
      body: ListView(
        key: const Key('cashList'),
        padding: const EdgeInsets.all(16),
        children: [
          _Total(
            keyName: 'cashExpected',
            label: l10n.cashExpectedTotal,
            millimes: summary.expectedMillimes,
          ),
          _Total(
            keyName: 'cashAwaiting',
            label: l10n.cashAwaitingTotal,
            millimes: summary.awaitingMillimes,
          ),
          _Total(
            keyName: 'cashSettled',
            label: l10n.cashSettledTotal,
            millimes: summary.settledMillimes,
          ),
          const Divider(),
          Text(
            l10n.cashAwaitingList,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          if (awaiting.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                l10n.cashAwaitingEmpty,
                key: const Key('cashAwaitingEmpty'),
              ),
            ),
          for (final o in awaiting)
            CheckboxListTile(
              key: Key('awaiting-${o.order.id}'),
              contentPadding: EdgeInsets.zero,
              value: _picked.contains(o.order.id),
              title: Text(
                '${formatOrderNumber(o.order.number)} · ${o.buyerName}',
              ),
              subtitle: Text(
                [
                  formatMillimes(o.order.cashCollectedMillimes ?? 0),
                  ?o.order.carrier,
                  ?o.order.trackingNumber,
                ].join(' · '),
              ),
              secondary: IconButton(
                icon: const Icon(Icons.chevron_right),
                onPressed: () =>
                    unawaited(context.push(AppRoutes.orderFor(o.order.id))),
              ),
              onChanged: (v) => setState(
                () => v ?? false
                    ? _picked.add(o.order.id)
                    : _picked.remove(o.order.id),
              ),
            ),
          if (awaiting.isNotEmpty) ...[
            AppSpacing.actionGap,
            FilledButton(
              key: const Key('recordSettlement'),
              onPressed: _picked.isEmpty || _busy
                  ? null
                  : () => unawaited(_record(l10n)),
              child: Text(
                _picked.isEmpty
                    ? l10n.recordSettlement
                    : l10n.recordSettlementCount(
                        _picked.length,
                        formatMillimes(pickedTotal),
                      ),
              ),
            ),
          ],
          if (settlements.isNotEmpty) ...[
            const Divider(),
            Text(
              l10n.settlementsPast,
              style: Theme.of(context).textTheme.titleSmall,
            ),
            for (final s in settlements)
              ListTile(
                key: Key('settlement-${s.id}'),
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.account_balance_wallet_outlined),
                title: Text(formatMillimes(s.amountMillimes)),
                subtitle: Text(
                  [
                    l10n.settlementLine(
                      s.orderCount,
                      dates.format(s.createdAt),
                    ),
                    ?s.reference,
                  ].join('\n'),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Future<void> _record(AppLocalizations l10n) async {
    final sellerId = ref.read(currentUserProvider).value?.id;
    if (sellerId == null) return;
    final reference = await showDialog<String>(
      context: context,
      builder: (_) => const _ReferenceDialog(),
    );
    if (reference == null || !mounted) return;
    setState(() => _busy = true);
    final messenger = ScaffoldMessenger.of(context);
    final result = await ref
        .read(orderRepositoryProvider)
        .recordSettlement(
          sellerId: sellerId,
          orderIds: _picked.toList(),
          reference: reference,
        );
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (result is Ok) _picked.clear();
    });
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          Ok(:final value) => l10n.settlementRecorded(
            formatMillimes(value.amountMillimes),
          ),
          Err(:final failure) => failureText(l10n, failure),
        }),
      ),
    );
  }
}

class _Total extends StatelessWidget {
  const _Total({
    required this.keyName,
    required this.label,
    required this.millimes,
  });

  final String keyName;
  final String label;
  final int millimes;

  @override
  Widget build(BuildContext context) => ListTile(
    key: Key(keyName),
    contentPadding: EdgeInsets.zero,
    title: Text(label),
    trailing: Text(
      formatMillimes(millimes),
      style: Theme.of(context).textTheme.titleMedium,
    ),
  );
}

/// An optional reference for the settlement (transfer or receipt number).
class _ReferenceDialog extends StatefulWidget {
  const _ReferenceDialog();

  @override
  State<_ReferenceDialog> createState() => _ReferenceDialogState();
}

class _ReferenceDialogState extends State<_ReferenceDialog> {
  final _reference = TextEditingController();

  @override
  void dispose() {
    _reference.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.recordSettlement),
      content: TextField(
        key: const Key('settlementReference'),
        controller: _reference,
        maxLength: 80,
        decoration: InputDecoration(labelText: l10n.settlementReference),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          key: const Key('settlementSubmit'),
          onPressed: () => Navigator.of(context).pop(_reference.text),
          child: Text(l10n.shipmentSave),
        ),
      ],
    );
  }
}
