import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/share/share_service.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/finance/domain/finance.dart';
import 'package:souk_live/features/finance/presentation/finance_providers.dart';
import 'package:souk_live/features/orders/presentation/order_providers.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// The seller's money (scope 2.17): order values, cash in, expenses, refunds
/// and the net, over a range or one live, with bars by day, week, month or
/// year and a CSV export.
class FinanceScreen extends ConsumerStatefulWidget {
  const FinanceScreen({super.key});

  @override
  ConsumerState<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends ConsumerState<FinanceScreen> {
  FinanceRange _range = FinanceRange.month;
  FinanceStep _step = FinanceStep.day;
  String? _liveId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final orders = ref.watch(sellerOrdersProvider).value ?? const [];
    final expenses = ref.watch(sellerExpensesProvider).value ?? const [];
    final now = ref.watch(appClockProvider)();
    final lives = <String, String>{
      for (final o in orders) o.order.liveId: o.liveTitle,
    };
    final liveId = lives.containsKey(_liveId) ? _liveId : null;
    final report = financeReport(
      orders: orders,
      expenses: expenses,
      from: financeRangeStart(_range, now),
      liveId: liveId,
    );
    final series = financeSeries(orders, _step, now, liveId: liveId);
    final maxBar = series.fold(
      0,
      (m, b) => b.orderValue > m ? b.orderValue : m,
    );
    final dates = DateFormat('dd/MM/yyyy');

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.financeTitle),
        actions: [
          IconButton(
            key: const Key('financeExport'),
            tooltip: l10n.exportCsv,
            icon: const Icon(Icons.ios_share),
            onPressed: () => unawaited(
              ref
                  .read(shareServiceProvider)
                  .shareFile(
                    fileName:
                        'fripilive-7sebet-'
                        '${DateFormat('yyyyMMdd').format(now)}.csv',
                    mimeType: 'text/csv',
                    text: financeCsv(
                      report: report,
                      series: series,
                      expenses: expenses,
                    ),
                  ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('addExpense'),
        icon: const Icon(Icons.add),
        label: Text(l10n.financeAddExpense),
        onPressed: () => unawaited(_addExpense(l10n, now)),
      ),
      body: ListView(
        key: const Key('financeList'),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              DropdownButton<FinanceRange>(
                key: const Key('financeRange'),
                value: _range,
                items: [
                  for (final r in FinanceRange.values)
                    DropdownMenuItem(
                      value: r,
                      child: Text(_rangeLabel(l10n, r)),
                    ),
                ],
                onChanged: (r) => setState(() => _range = r ?? _range),
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 220),
                child: DropdownButton<String?>(
                  key: const Key('financeLive'),
                  isExpanded: true,
                  value: liveId,
                  items: [
                    DropdownMenuItem(child: Text(l10n.financeAllLives)),
                    for (final e in lives.entries)
                      DropdownMenuItem(
                        key: Key('financeLive-${e.key}'),
                        value: e.key,
                        child: Text(e.value, overflow: TextOverflow.ellipsis),
                      ),
                  ],
                  onChanged: (id) => setState(() => _liveId = id),
                ),
              ),
            ],
          ),
          if (liveId != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                l10n.financeLiveHint,
                key: const Key('financeLiveHint'),
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          _Line(
            name: 'net',
            label: l10n.financeNet,
            millimes: report.netRevenue,
            strong: true,
          ),
          Text(
            l10n.financeOrderCount(report.orderCount),
            key: const Key('fin-count'),
          ),
          const Divider(),
          _Line(
            name: 'total',
            label: l10n.financeTotalValue,
            millimes: report.totalOrderValue,
          ),
          _Line(
            name: 'confirmed',
            label: l10n.financeConfirmed,
            millimes: report.confirmedValue,
          ),
          _Line(
            name: 'active',
            label: l10n.financeActive,
            millimes: report.activeEstimate,
          ),
          _Line(
            name: 'delivered',
            label: l10n.financeDelivered,
            millimes: report.deliveredRevenue,
          ),
          _Line(
            name: 'courier',
            label: l10n.financeCourier,
            millimes: report.courierCollected,
          ),
          _Line(
            name: 'awaiting',
            label: l10n.cashAwaitingTotal,
            millimes: report.awaitingSettlement,
          ),
          _Line(
            name: 'settled',
            label: l10n.cashSettledTotal,
            millimes: report.settledCash,
          ),
          const Divider(),
          _Line(
            name: 'deliveryCost',
            label: l10n.financeDeliveryCost,
            millimes: report.deliveryExpenses,
          ),
          _Line(
            name: 'otherCost',
            label: l10n.financeOtherCost,
            millimes: report.otherExpenses,
          ),
          _Line(
            name: 'discounts',
            label: l10n.financeDiscounts,
            millimes: report.discounts,
          ),
          _Line(
            name: 'refunds',
            label: l10n.financeRefunds,
            millimes: report.refunds,
          ),
          _Line(
            name: 'cancelled',
            label: l10n.financeCancelled,
            millimes: report.cancelledValue,
          ),
          _Line(
            name: 'refused',
            label: l10n.financeRefused,
            millimes: report.refusedValue,
          ),
          _Line(
            name: 'returned',
            label: l10n.financeReturned,
            millimes: report.returnedValue,
          ),
          const Divider(),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.financeStatsTitle,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              DropdownButton<FinanceStep>(
                key: const Key('financeStep'),
                value: _step,
                items: [
                  for (final s in FinanceStep.values)
                    DropdownMenuItem(
                      value: s,
                      child: Text(_stepLabel(l10n, s)),
                    ),
                ],
                onChanged: (s) => setState(() => _step = s ?? _step),
              ),
            ],
          ),
          for (final (i, b) in series.indexed)
            _Bar(
              key: Key('bucket-$i'),
              label: _bucketLabel(b.start),
              text: l10n.financeBucket(
                b.orderCount,
                formatMillimes(b.orderValue),
              ),
              fraction: maxBar == 0 ? 0 : b.orderValue / maxBar,
            ),
          const Divider(),
          Text(
            l10n.financeExpensesTitle,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          if (expenses.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                l10n.financeExpensesEmpty,
                key: const Key('financeExpensesEmpty'),
              ),
            ),
          for (final e in expenses)
            ListTile(
              key: Key('expense-${e.id}'),
              contentPadding: EdgeInsets.zero,
              title: Text(
                '${_categoryLabel(l10n, e.category)} · '
                '${formatMillimes(e.amountMillimes)}',
              ),
              subtitle: Text([dates.format(e.spentOn), ?e.note].join(' · ')),
              trailing: IconButton(
                key: Key('deleteExpense-${e.id}'),
                tooltip: l10n.expenseDelete,
                icon: const Icon(Icons.delete_outline),
                onPressed: () => unawaited(_delete(l10n, e)),
              ),
            ),
        ],
      ),
    );
  }

  String _bucketLabel(DateTime start) => switch (_step) {
    FinanceStep.day || FinanceStep.week => DateFormat('dd/MM').format(start),
    FinanceStep.month => DateFormat('MM/yyyy').format(start),
    FinanceStep.year => '${start.year}',
  };

  Future<void> _addExpense(AppLocalizations l10n, DateTime now) async {
    final sellerId = ref.read(currentUserProvider).value?.id;
    if (sellerId == null) return;
    final draft = await showDialog<_ExpenseDraft>(
      context: context,
      builder: (_) => _ExpenseDialog(today: now),
    );
    if (draft == null || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final result = await ref
        .read(financeRepositoryProvider)
        .addExpense(
          sellerId: sellerId,
          category: draft.category,
          amountMillimes: draft.amountMillimes,
          spentOn: draft.spentOn,
          note: draft.note,
        );
    if (!mounted) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          Ok() => l10n.expenseAdded,
          Err(:final failure) => failureText(l10n, failure),
        }),
      ),
    );
  }

  Future<void> _delete(AppLocalizations l10n, Expense e) async {
    final result = await ref
        .read(financeRepositoryProvider)
        .deleteExpense(expenseId: e.id, sellerId: e.sellerId);
    if (!mounted || result is Ok) return;
    if (result case Err(:final failure)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(failureText(l10n, failure))));
    }
  }
}

String _rangeLabel(AppLocalizations l10n, FinanceRange r) => switch (r) {
  FinanceRange.today => l10n.financeRangeToday,
  FinanceRange.week => l10n.financeRangeWeek,
  FinanceRange.month => l10n.financeRangeMonth,
  FinanceRange.year => l10n.financeRangeYear,
  FinanceRange.all => l10n.financeRangeAll,
};

String _stepLabel(AppLocalizations l10n, FinanceStep s) => switch (s) {
  FinanceStep.day => l10n.financeStepDay,
  FinanceStep.week => l10n.financeStepWeek,
  FinanceStep.month => l10n.financeStepMonth,
  FinanceStep.year => l10n.financeStepYear,
};

String _categoryLabel(AppLocalizations l10n, ExpenseCategory c) => switch (c) {
  ExpenseCategory.delivery => l10n.expenseDelivery,
  ExpenseCategory.packaging => l10n.expensePackaging,
  ExpenseCategory.other => l10n.expenseOther,
};

class _Line extends StatelessWidget {
  const _Line({
    required this.name,
    required this.label,
    required this.millimes,
    this.strong = false,
  });

  final String name;
  final String label;
  final int millimes;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return ListTile(
      key: Key('fin-$name'),
      contentPadding: EdgeInsets.zero,
      dense: !strong,
      title: Text(label, style: strong ? theme.titleMedium : null),
      trailing: Text(
        formatMillimes(millimes),
        style: strong ? theme.titleLarge : theme.titleSmall,
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.label,
    required this.text,
    required this.fraction,
    super.key,
  });

  final String label;
  final String text;
  final double fraction;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: '$label: $text',
    child: ExcludeSemantics(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(label)),
                Flexible(child: Text(text, textAlign: TextAlign.end)),
              ],
            ),
            const SizedBox(height: 4),
            LinearProgressIndicator(value: fraction),
          ],
        ),
      ),
    ),
  );
}

class _ExpenseDraft {
  const _ExpenseDraft(
    this.category,
    this.amountMillimes,
    this.spentOn,
    this.note,
  );

  final ExpenseCategory category;
  final int amountMillimes;
  final DateTime spentOn;
  final String? note;
}

class _ExpenseDialog extends StatefulWidget {
  const _ExpenseDialog({required this.today});

  final DateTime today;

  @override
  State<_ExpenseDialog> createState() => _ExpenseDialogState();
}

class _ExpenseDialogState extends State<_ExpenseDialog> {
  final _amount = TextEditingController();
  final _note = TextEditingController();
  ExpenseCategory _category = ExpenseCategory.delivery;
  late DateTime _day = widget.today;
  bool _invalid = false;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.financeAddExpense),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<ExpenseCategory>(
              key: const Key('expenseCategory'),
              isExpanded: true,
              initialValue: _category,
              decoration: InputDecoration(labelText: l10n.expenseCategory),
              items: [
                for (final c in ExpenseCategory.values)
                  DropdownMenuItem(
                    value: c,
                    child: Text(_categoryLabel(l10n, c)),
                  ),
              ],
              onChanged: (c) => setState(() => _category = c ?? _category),
            ),
            TextField(
              key: const Key('expenseAmount'),
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: l10n.expenseAmount,
                errorText: _invalid ? l10n.expenseInvalid : null,
              ),
            ),
            TextField(
              key: const Key('expenseNote'),
              controller: _note,
              maxLength: 200,
              decoration: InputDecoration(labelText: l10n.expenseNote),
            ),
            TextButton.icon(
              key: const Key('expenseDate'),
              icon: const Icon(Icons.event_outlined),
              label: Text(
                l10n.expenseDate(DateFormat('dd/MM/yyyy').format(_day)),
              ),
              onPressed: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _day,
                  firstDate: DateTime(widget.today.year - 2),
                  lastDate: widget.today,
                );
                if (picked != null) setState(() => _day = picked);
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          key: const Key('expenseSave'),
          onPressed: () {
            final millimes = parseDinars(_amount.text);
            if (millimes == null ||
                millimes < 1 ||
                millimes > maxExpenseMillimes) {
              setState(() => _invalid = true);
              return;
            }
            final note = _note.text.trim();
            Navigator.of(context).pop(
              _ExpenseDraft(
                _category,
                millimes,
                _day,
                note.isEmpty ? null : note,
              ),
            );
          },
          child: Text(l10n.expenseSave),
        ),
      ],
    );
  }
}
