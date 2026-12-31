import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/score/domain/score.dart';
import 'package:souk_live/features/score/presentation/score_providers.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

String reportReasonLabel(AppLocalizations l10n, ReportReason reason) =>
    switch (reason) {
      ReportReason.wrongProduct => l10n.reportReasonWrongProduct,
      ReportReason.abusive => l10n.reportReasonAbusive,
      ReportReason.neverDelivered => l10n.reportReasonNeverDelivered,
      ReportReason.harassment => l10n.reportReasonHarassment,
      ReportReason.other => l10n.reasonOther,
    };

/// Reports the seller of this page to the admin (scope 18.7). Not shown on
/// one's own page nor on a buyer's mini boutique.
class ReportSellerButton extends ConsumerWidget {
  const ReportSellerButton({required this.sellerId, super.key});

  final String sellerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final me = ref.watch(currentUserProvider).value?.id;
    final seller =
        ref.watch(profileScoreProvider(sellerId)).value?.isSeller ?? false;
    if (me == null || me == sellerId || !seller) return const SizedBox.shrink();
    final reported = ref.watch(hasOpenReportProvider(sellerId)).value ?? false;
    return IconButton(
      key: const Key('reportSeller'),
      tooltip: l10n.reportSeller,
      icon: Icon(reported ? Icons.flag : Icons.flag_outlined),
      onPressed: () => unawaited(_report(context, ref, me, reported: reported)),
    );
  }

  Future<void> _report(
    BuildContext context,
    WidgetRef ref,
    String me, {
    required bool reported,
  }) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (reported) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.reportSellerAlready)));
      return;
    }
    final picked = await showDialog<(ReportReason, String)>(
      context: context,
      builder: (_) => const _ReportDialog(),
    );
    if (picked == null || !context.mounted) return;
    final result = await ref
        .read(scoreRepositoryProvider)
        .reportSeller(
          id: const Uuid().v4(),
          reporterId: me,
          sellerId: sellerId,
          reason: picked.$1,
          note: picked.$2,
        );
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          Ok() => l10n.reviewReportDone,
          Err(:final failure) => failureText(l10n, failure),
        }),
      ),
    );
  }
}

class _ReportDialog extends StatefulWidget {
  const _ReportDialog();

  @override
  State<_ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends State<_ReportDialog> {
  final _note = TextEditingController();
  ReportReason? _reason;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final reason = _reason;
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.reportSeller),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RadioGroup<ReportReason>(
            groupValue: reason,
            onChanged: (r) => setState(() => _reason = r),
            child: Column(
              children: [
                for (final r in ReportReason.values)
                  RadioListTile<ReportReason>(
                    key: Key('reportReason-${r.name}'),
                    contentPadding: EdgeInsets.zero,
                    value: r,
                    title: Text(reportReasonLabel(l10n, r)),
                  ),
              ],
            ),
          ),
          AppSpacing.fieldGap,
          TextField(
            key: const Key('reportSellerNote'),
            controller: _note,
            maxLength: maxScoreNoteLength,
            maxLines: 3,
            minLines: 1,
            decoration: InputDecoration(labelText: l10n.reportSellerNote),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('reportSellerSend'),
          onPressed: reason == null
              ? null
              : () => Navigator.pop(context, (reason, _note.text)),
          child: Text(l10n.reviewSend),
        ),
      ],
    );
  }
}
