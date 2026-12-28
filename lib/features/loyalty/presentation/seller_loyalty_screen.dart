import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/loyalty/domain/loyalty.dart';
import 'package:souk_live/features/loyalty/presentation/loyalty_providers.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// The seller's returning buyers and loyalty program (scope 2.19).
class SellerLoyaltyScreen extends ConsumerWidget {
  const SellerLoyaltyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final stats = ref.watch(myLoyaltyStatsProvider).value;
    final program = ref.watch(myLoyaltyProgramProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.sellerLoyaltyTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.page),
        children: [
          if (stats != null) ...[
            Text(
              l10n.loyaltyReturningBuyers(stats.returningBuyers, stats.buyers),
              key: const Key('loyaltyReturning'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              l10n.loyaltyReturningOrders(stats.returningOrders, stats.orders),
              key: const Key('loyaltyReturningOrders'),
            ),
          ],
          const Divider(height: 32),
          Text(
            l10n.loyaltyProgramTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text(l10n.loyaltyProgramHelp),
          if (program.hasValue)
            _ProgramForm(key: ValueKey(program.value), program: program.value),
        ],
      ),
    );
  }
}

class _ProgramForm extends ConsumerStatefulWidget {
  const _ProgramForm({required this.program, super.key});

  final LoyaltyProgram? program;

  @override
  ConsumerState<_ProgramForm> createState() => _ProgramFormState();
}

class _ProgramFormState extends ConsumerState<_ProgramForm> {
  late bool _active = widget.program?.active ?? false;
  late int _orders = widget.program?.ordersNeeded ?? 3;
  late DiscountKind _kind = widget.program?.kind ?? DiscountKind.percent;
  late final TextEditingController _value = TextEditingController(
    text: switch (widget.program) {
      LoyaltyProgram(kind: DiscountKind.amount, :final value) =>
        millimesToInput(value),
      LoyaltyProgram(:final value) => '$value',
      null => '10',
    },
  );
  late int _days = widget.program?.days ?? 30;
  bool _invalid = false;
  bool _saving = false;

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  int _parsedValue() => switch (_kind) {
    DiscountKind.percent => int.tryParse(_value.text.trim()) ?? 0,
    DiscountKind.amount => parseDinars(_value.text) ?? 0,
  };

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final value = _parsedValue();
    if (checkLoyaltyProgram(
      ordersNeeded: _orders,
      kind: _kind,
      value: value,
      days: _days,
    ) is Err) {
      setState(() => _invalid = true);
      return;
    }
    final me = ref.read(currentUserProvider).value?.id;
    if (me == null) return;
    setState(() {
      _invalid = false;
      _saving = true;
    });
    final result = await ref
        .read(loyaltyRepositoryProvider)
        .setProgram(
          sellerId: me,
          ordersNeeded: _orders,
          kind: _kind,
          value: value,
          days: _days,
          active: _active,
        );
    if (mounted) setState(() => _saving = false);
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          Ok() => l10n.loyaltySaved,
          Err(:final failure) => failureText(l10n, failure),
        }),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.field,
      children: [
        SwitchListTile(
          key: const Key('loyaltyActive'),
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.loyaltyActive),
          value: _active,
          onChanged: (v) => setState(() => _active = v),
        ),
        Text(l10n.loyaltyOrdersLabel),
        Wrap(
          spacing: 6,
          children: [
            for (final n in loyaltyOrderPicks)
              ChoiceChip(
                key: Key('loyaltyOrders-$n'),
                label: Text('$n'),
                selected: _orders == n,
                onSelected: (_) => setState(() => _orders = n),
              ),
          ],
        ),
        Wrap(
          spacing: 6,
          children: [
            for (final kind in DiscountKind.values)
              ChoiceChip(
                key: Key('loyaltyKind-${kind.name}'),
                label: Text(switch (kind) {
                  DiscountKind.percent => l10n.flashKindPercent,
                  DiscountKind.amount => l10n.flashKindAmount,
                }),
                selected: _kind == kind,
                onSelected: (_) => setState(() {
                  _kind = kind;
                  _value.text = kind == DiscountKind.percent ? '10' : '';
                }),
              ),
          ],
        ),
        TextField(
          key: const Key('loyaltyValue'),
          controller: _value,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: _kind == DiscountKind.percent
                ? l10n.flashValuePercent
                : l10n.flashValueAmount,
          ),
        ),
        Text(l10n.couponDaysLabel),
        Wrap(
          spacing: 6,
          children: [
            for (final d in loyaltyDayPicks)
              ChoiceChip(
                key: Key('loyaltyDays-$d'),
                label: Text(l10n.couponDays(d)),
                selected: _days == d,
                onSelected: (_) => setState(() => _days = d),
              ),
          ],
        ),
        if (_invalid)
          Text(
            l10n.ruleInvalidLoyalty,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        const SizedBox(height: AppSpacing.action - 2 * AppSpacing.field),
        FilledButton(
          key: const Key('loyaltySave'),
          onPressed: _saving ? null : _save,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
