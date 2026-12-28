import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/trust/domain/trust.dart';
import 'package:souk_live/features/trust/presentation/trust_providers.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Profile line: how many reservations wait, out of the limit (P3-12).
class TrustTile extends ConsumerWidget {
  const TrustTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final trust = ref.watch(myTrustProvider).value;
    if (trust == null) return const SizedBox.shrink();
    return ListTile(
      key: const Key('trust'),
      leading: Icon(
        trust.isLimited
            ? Icons.gpp_maybe_outlined
            : Icons.verified_user_outlined,
      ),
      title: Text(l10n.trustTile),
      subtitle: Text(
        l10n.trustReservations(trust.openReservations, trust.reservationLimit),
      ),
      onTap: () => unawaited(
        showModalBottomSheet<void>(
          context: context,
          isScrollControlled: true,
          showDragHandle: true,
          builder: (_) => const TrustSheet(),
        ),
      ),
    );
  }
}

/// The person's standing, why limits exist, and an appeal when limited.
class TrustSheet extends ConsumerStatefulWidget {
  const TrustSheet({super.key});

  @override
  ConsumerState<TrustSheet> createState() => _TrustSheetState();
}

class _TrustSheetState extends ConsumerState<TrustSheet> {
  final _message = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final me = ref.read(currentUserProvider).value?.id;
    if (me == null) return;
    setState(() => _sending = true);
    final result = await ref
        .read(trustRepositoryProvider)
        .appeal(userId: me, message: _message.text);
    if (!mounted) return;
    setState(() => _sending = false);
    switch (result) {
      case Ok():
        _message.clear();
      case Err(:final failure):
        messenger.showSnackBar(
          SnackBar(content: Text(failureText(l10n, failure))),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final trust = ref.watch(myTrustProvider).value;
    if (trust == null) return const SizedBox.shrink();
    final until = trust.restrictedUntil;
    final state = switch (trust.level) {
      TrustLevel.blocked => l10n.trustBlocked,
      TrustLevel.restricted => l10n.trustRestricted,
      _ => l10n.trustGood,
    };
    return Padding(
      key: const Key('trustSheet'),
      padding: EdgeInsets.fromLTRB(
        16,
        0,
        16,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              state,
              key: const Key('trustState'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (until != null)
              Text(l10n.trustUntil(DateFormat('dd/MM/yyyy').format(until))),
            const SizedBox(height: 8),
            Text(
              l10n.trustReservations(
                trust.openReservations,
                trust.reservationLimit,
              ),
              key: const Key('trustReservations'),
            ),
            const SizedBox(height: 8),
            Text(l10n.trustWhy, style: Theme.of(context).textTheme.bodySmall),
            if (trust.isLimited) ...[
              const SizedBox(height: 16),
              switch (trust.appealStatus) {
                AppealStatus.open => Text(
                  l10n.trustAppealOpen,
                  key: const Key('trustAppealOpen'),
                ),
                _ => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (trust.appealStatus == AppealStatus.answered)
                      Text(l10n.trustAppealAnswered),
                    Text(
                      l10n.trustAppeal,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    AppSpacing.fieldGap,
                    TextField(
                      key: const Key('trustAppealText'),
                      controller: _message,
                      maxLength: 500,
                      maxLines: 3,
                      minLines: 2,
                      decoration: InputDecoration(
                        hintText: l10n.trustAppealHint,
                        contentPadding: AppSpacing.hintField,
                      ),
                    ),
                    AppSpacing.actionGap,
                    FilledButton(
                      key: const Key('trustAppealSend'),
                      onPressed: _sending ? null : () => unawaited(_send()),
                      child: Text(l10n.trustAppealSend),
                    ),
                  ],
                ),
              },
            ],
          ],
        ),
      ),
    );
  }
}
