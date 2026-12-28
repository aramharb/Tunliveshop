import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/trust/domain/account_freeze.dart';
import 'package:souk_live/features/trust/presentation/trust_providers.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Account safety (owner, 18 Dec 2026): recovery goes through Google, plus
/// "sign out my other phones" and "my account was hacked".
class AccountSecurityScreen extends ConsumerWidget {
  const AccountSecurityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final freeze = ref.watch(myFreezeProvider).value;
    final frozen = freeze?.isFrozen ?? false;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.accountSecurityTitle)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 8),
        children: [
          if (frozen) _FrozenBanner(freeze: freeze!),
          if (freeze != null && !frozen)
            ListTile(
              key: const Key('accountReleased'),
              leading: const Icon(Icons.verified_user_outlined),
              title: Text(l10n.accountReleasedNote),
            ),
          ListTile(
            key: const Key('accountGoogleNote'),
            leading: const Icon(Icons.account_circle_outlined),
            title: Text(
              l10n.accountSecurityGoogle,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          const Divider(),
          ListTile(
            key: const Key('signOutOthers'),
            leading: const Icon(Icons.devices_other_outlined),
            title: Text(l10n.signOutOthers),
            subtitle: Text(l10n.signOutOthersHelp),
            onTap: () => unawaited(_signOutOthers(context, ref)),
          ),
          if (!frozen)
            ListTile(
              key: const Key('reportHacked'),
              leading: const Icon(Icons.report_gmailerrorred_outlined),
              title: Text(l10n.reportHacked),
              subtitle: Text(l10n.reportHackedHelp),
              onTap: () => unawaited(
                showModalBottomSheet<void>(
                  context: context,
                  isScrollControlled: true,
                  showDragHandle: true,
                  builder: (_) => const ReportHackedSheet(),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _signOutOthers(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.signOutOthersConfirm),
        content: Text(l10n.signOutOthersHelp),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const Key('signOutOthersYes'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.signOutOthersYes),
          ),
        ],
      ),
    );
    if (yes != true) return;
    final result = await ref.read(authRepositoryProvider).signOutOtherDevices();
    messenger.showSnackBar(
      SnackBar(
        content: Text(switch (result) {
          Ok() => l10n.signOutOthersDone,
          Err(:final failure) => failureText(l10n, failure),
        }),
      ),
    );
  }
}

class _FrozenBanner extends StatelessWidget {
  const _FrozenBanner({required this.freeze});

  final AccountFreeze freeze;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Container(
      key: const Key('accountFrozenBanner'),
      margin: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        border: Border.all(color: Theme.of(context).colorScheme.error),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lock_outline, color: Theme.of(context).colorScheme.error),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              l10n.accountFrozenBanner(
                DateFormat('dd/MM/yyyy HH:mm').format(freeze.reportedAt),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// "My account was hacked": what happens, an optional note, and the
/// button that freezes the account and signs out the other phones.
class ReportHackedSheet extends ConsumerStatefulWidget {
  const ReportHackedSheet({super.key});

  @override
  ConsumerState<ReportHackedSheet> createState() => _ReportHackedSheetState();
}

class _ReportHackedSheetState extends ConsumerState<ReportHackedSheet> {
  final _note = TextEditingController();
  bool _sending = false;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final me = ref.read(currentUserProvider).value?.id;
    if (me == null) return;
    setState(() => _sending = true);
    final result = await ref
        .read(trustRepositoryProvider)
        .reportHacked(userId: me, note: _note.text);
    if (result case Err(:final failure)) {
      if (!mounted) return;
      setState(() => _sending = false);
      messenger.showSnackBar(
        SnackBar(content: Text(failureText(l10n, failure))),
      );
      return;
    }
    // Whoever has the account on another phone loses it too.
    await ref.read(authRepositoryProvider).signOutOtherDevices();
    navigator.pop();
    messenger.showSnackBar(SnackBar(content: Text(l10n.reportHackedDone)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.page,
        0,
        AppSpacing.page,
        AppSpacing.page + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(l10n.reportHackedTitle, style: theme.textTheme.titleLarge),
            const SizedBox(height: 12),
            Text(l10n.reportHackedGoogleFirst),
            const SizedBox(height: 12),
            Text(l10n.reportHackedBody),
            const SizedBox(height: 16),
            TextField(
              key: const Key('reportHackedNote'),
              controller: _note,
              maxLength: maxHackNoteLength,
              maxLines: 3,
              minLines: 2,
              decoration: InputDecoration(labelText: l10n.reportHackedNote),
            ),
            AppSpacing.actionGap,
            FilledButton(
              key: const Key('reportHackedSend'),
              style: FilledButton.styleFrom(
                backgroundColor: theme.colorScheme.error,
                foregroundColor: theme.colorScheme.onError,
                minimumSize: const Size.fromHeight(52),
              ),
              onPressed: _sending ? null : _send,
              child: Text(l10n.reportHackedSend),
            ),
          ],
        ),
      ),
    );
  }
}
