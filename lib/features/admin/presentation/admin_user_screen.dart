import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' show DateFormat;
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/core/ui/load_failed.dart';
import 'package:souk_live/features/admin/data/admin_repository.dart';
import 'package:souk_live/features/admin/domain/admin.dart';
import 'package:souk_live/features/admin/presentation/admin_providers.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/orders/presentation/order_widgets.dart';
import 'package:souk_live/features/score/domain/score.dart';
import 'package:souk_live/features/score/presentation/profile_figures.dart';
import 'package:souk_live/features/score/presentation/report_seller.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// One person as the admin sees them (scope 18.7): figures, orders by
/// status, reports and points ledger, and the two actions: give or take
/// points, close or reopen a seller.
class AdminUserScreen extends ConsumerWidget {
  const AdminUserScreen({required this.userId, super.key});

  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final loaded = ref.watch(adminUserProvider(userId));
    final detail = loaded.value;
    return Scaffold(
      appBar: AppBar(title: Text(detail?.user.displayName ?? l10n.adminTitle)),
      body: detail != null
          ? _Detail(detail: detail)
          : loaded.hasValue
          ? Center(child: Text(l10n.adminNobody))
          : loaded.hasError
          ? LoadFailed(
              error: loaded.error,
              busy: loaded.isLoading && !loaded.retrying,
              onRetry: () => ref.invalidate(adminUserProvider(userId)),
            )
          : const Center(child: CircularProgressIndicator()),
    );
  }
}

class _Detail extends ConsumerWidget {
  const _Detail({required this.detail});

  final AdminUserDetail detail;

  /// Runs one admin action and says how it went.
  Future<void> _run(
    BuildContext context,
    WidgetRef ref,
    Future<Result<Object?>> Function(AdminRepository repo, String adminId) act,
  ) async {
    final me = ref.read(currentUserProvider).value?.id;
    if (me == null) return;
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final result = await act(ref.read(adminRepositoryProvider), me);
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          Ok() => l10n.saved,
          Err(:final failure) => failureText(l10n, failure),
        }),
      ),
    );
  }

  Future<void> _assign(BuildContext context, WidgetRef ref) async {
    final got = await showDialog<(int, String)>(
      context: context,
      builder: (_) => const _PointsDialog(),
    );
    if (got == null || !context.mounted) return;
    await _run(
      context,
      ref,
      (repo, me) => repo.assignPoints(
        adminId: me,
        userId: detail.user.id,
        points: got.$1,
        reason: got.$2,
      ),
    );
  }

  Future<void> _close(BuildContext context, WidgetRef ref) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => const _CloseDialog(),
    );
    if (reason == null || !context.mounted) return;
    await _run(
      context,
      ref,
      (repo, me) => repo.closeSeller(
        adminId: me,
        sellerId: detail.user.id,
        reason: reason,
      ),
    );
  }

  Future<void> _reopen(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.adminReopen),
        content: Text(l10n.adminReopenConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const Key('adminReopenConfirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.adminReopen),
          ),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;
    await _run(
      context,
      ref,
      (repo, me) => repo.reopenSeller(adminId: me, sellerId: detail.user.id),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final d = detail;
    final date = DateFormat('dd/MM/yyyy');
    final closed = d.score.closed;
    return CustomScrollView(
      key: const Key('adminUserPage'),
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.all(AppSpacing.page),
          sliver: SliverList.list(
            children: [
              Text(
                [
                  if (d.user.username != null) '@${d.user.username}',
                  if (d.user.isSeller)
                    l10n.profileRoleSeller
                  else
                    l10n.profileRoleBuyer,
                  ?d.user.city,
                ].join(' · '),
              ),
              const SizedBox(height: 8),
              ProfileFigures(userId: d.user.id),
              if (d.score.closedReason case final reason?) ...[
                const SizedBox(height: 8),
                Text(
                  '${l10n.adminReason}: $reason',
                  key: const Key('adminClosedReason'),
                ),
              ],
              AppSpacing.fieldGap,
              OutlinedButton.icon(
                key: const Key('adminAssignPoints'),
                icon: const Icon(Icons.exposure),
                label: Text(l10n.adminAssign),
                onPressed: () => unawaited(_assign(context, ref)),
              ),
              // Only sellers can be closed.
              if (d.user.isSeller) ...[
                AppSpacing.fieldGap,
                OutlinedButton.icon(
                  key: Key(closed ? 'adminReopen' : 'adminClose'),
                  icon: Icon(closed ? Icons.lock_open : Icons.lock_outline),
                  label: Text(closed ? l10n.adminReopen : l10n.adminClose),
                  onPressed: () => unawaited(
                    closed ? _reopen(context, ref) : _close(context, ref),
                  ),
                ),
              ],
              for (final (key, title, counts) in [
                ('adminBought', l10n.adminOrdersBought, d.ordersAsBuyer),
                ('adminSold', l10n.adminOrdersSold, d.ordersAsSeller),
              ])
                if (counts.isNotEmpty) ...[
                  _Title(title),
                  Text(
                    [
                      for (final s in OrderStatus.values)
                        if (counts[s] case final n?)
                          '${orderStatusLabel(l10n, s)}: $n',
                    ].join('\n'),
                    key: Key(key),
                  ),
                ],
              if (d.reports.isNotEmpty)
                _Title(l10n.adminReports(d.openReports, d.totalReports)),
            ],
          ),
        ),
        SliverList.builder(
          itemCount: d.reports.length,
          itemBuilder: (context, i) => _ReportTile(
            report: d.reports[i],
            date: date,
            onClose: () => unawaited(
              _run(
                context,
                ref,
                (repo, me) =>
                    repo.closeReport(adminId: me, reportId: d.reports[i].id),
              ),
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.page),
          sliver: SliverToBoxAdapter(child: _Title(l10n.loyaltyHistory)),
        ),
        SliverList.builder(
          itemCount: d.ledger.length,
          itemBuilder: (_, i) => _LedgerTile(entry: d.ledger[i], date: date),
        ),
        const SliverPadding(padding: EdgeInsets.only(bottom: 24)),
      ],
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 16, bottom: 4),
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );
}

class _ReportTile extends ConsumerWidget {
  const _ReportTile({
    required this.report,
    required this.date,
    required this.onClose,
  });

  final SellerReport report;
  final DateFormat date;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final open = report.status == ReportStatus.open;
    return ListTile(
      key: Key('adminReport-${report.id}'),
      leading: Icon(open ? Icons.flag : Icons.flag_outlined),
      title: Text(reportReasonLabel(l10n, report.reason)),
      subtitle: Text(
        [
          ?report.note,
          '${ref.watch(userNameProvider(report.reporterId))} · '
              '${date.format(report.createdAt)}',
        ].join('\n'),
      ),
      trailing: open
          ? TextButton(
              key: Key('adminCloseReport-${report.id}'),
              onPressed: onClose,
              child: Text(l10n.pollClose),
            )
          : Text(l10n.requestStatusResolved),
    );
  }
}

class _LedgerTile extends StatelessWidget {
  const _LedgerTile({required this.entry, required this.date});

  final ScoreEntry entry;
  final DateFormat date;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final e = entry;
    return ListTile(
      dense: true,
      title: Text(switch (e.kind) {
        ScoreKind.order => l10n.adminLedgerOrder,
        ScoreKind.rating => l10n.adminLedgerRating,
        ScoreKind.adminAdjustment => l10n.adminTitle,
        ScoreKind.reversal => l10n.loyaltyReversed,
      }),
      subtitle: Text(
        [
          date.format(e.createdAt),
          ?e.reason,
          if (e.informational) l10n.adminLedgerInfo,
        ].join(' · '),
      ),
      trailing: Text(
        e.points > 0 ? '+${e.points}' : '${e.points}',
        textDirection: TextDirection.ltr,
      ),
    );
  }
}

/// Plus or minus points, and why.
class _PointsDialog extends StatefulWidget {
  const _PointsDialog();

  @override
  State<_PointsDialog> createState() => _PointsDialogState();
}

class _PointsDialogState extends State<_PointsDialog> {
  final _points = TextEditingController();
  final _reason = TextEditingController();
  bool _minus = false;

  @override
  void dispose() {
    _points.dispose();
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final points = int.tryParse(_points.text) ?? 0;
    final reason = validCancelReason(_reason.text);
    final ready = points > 0 && points <= maxAdminPoints && reason != null;
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.adminAssign),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(
                value: false,
                label: Text('+', key: Key('adminPlus')),
              ),
              ButtonSegment(
                value: true,
                label: Text('-', key: Key('adminMinus')),
              ),
            ],
            selected: {_minus},
            onSelectionChanged: (s) => setState(() => _minus = s.single),
          ),
          AppSpacing.fieldGap,
          TextField(
            key: const Key('adminPoints'),
            controller: _points,
            onChanged: (_) => setState(() {}),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(
              labelText: l10n.adminPointsField(maxAdminPoints),
            ),
          ),
          AppSpacing.fieldGap,
          _ReasonField(controller: _reason, onChanged: () => setState(() {})),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('adminPointsSave'),
          onPressed: ready
              ? () =>
                    Navigator.pop(context, (_minus ? -points : points, reason))
              : null,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

/// What closing does, and why it is done.
class _CloseDialog extends StatefulWidget {
  const _CloseDialog();

  @override
  State<_CloseDialog> createState() => _CloseDialogState();
}

class _CloseDialogState extends State<_CloseDialog> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reason = validCancelReason(_reason.text);
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.adminClose),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.adminCloseConfirm),
          AppSpacing.fieldGap,
          _ReasonField(controller: _reason, onChanged: () => setState(() {})),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('adminCloseConfirm'),
          onPressed: reason == null
              ? null
              : () => Navigator.pop(context, reason),
          child: Text(l10n.adminClose),
        ),
      ],
    );
  }
}

class _ReasonField extends StatelessWidget {
  const _ReasonField({required this.controller, required this.onChanged});

  final TextEditingController controller;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return TextField(
      key: const Key('adminReason'),
      controller: controller,
      onChanged: (_) => onChanged(),
      maxLength: maxScoreNoteLength,
      decoration: InputDecoration(
        labelText: l10n.adminReason,
        helperText: l10n.ruleInvalidReason,
        helperMaxLines: 2,
      ),
    );
  }
}
