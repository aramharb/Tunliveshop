import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/audience/domain/audience.dart';
import 'package:souk_live/features/audience/presentation/audience_providers.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// "14:05" in the phone's time.
String clockTime(DateTime t) {
  final local = t.toLocal();
  return '${local.hour.toString().padLeft(2, '0')}:'
      '${local.minute.toString().padLeft(2, '0')}';
}

/// Shows a refusal, if any, as a snack bar.
void _tell(
  ScaffoldMessengerState messenger,
  AppLocalizations l10n,
  Result<Object?> r,
) {
  if (r case Err(:final failure)) {
    messenger.showSnackBar(SnackBar(content: Text(failureText(l10n, failure))));
  }
}

/// Keeps telling the server this viewer has the live open, so they show in
/// the seller's viewer list. Draws nothing.
class ViewerHeartbeat extends ConsumerStatefulWidget {
  const ViewerHeartbeat({required this.liveId, super.key});

  final String liveId;

  @override
  ConsumerState<ViewerHeartbeat> createState() => _ViewerHeartbeatState();
}

class _ViewerHeartbeatState extends ConsumerState<ViewerHeartbeat> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    unawaited(_beat());
    _timer = Timer.periodic(viewerHeartbeat, (_) => unawaited(_beat()));
  }

  Future<void> _beat() async {
    final user = ref.read(currentUserProvider).value;
    if (user == null) return;
    await ref
        .read(audienceRepositoryProvider)
        .heartbeat(liveId: widget.liveId, userId: user.id);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

/// What a viewer sees about the live's rules: verified-only buying and
/// their own mute.
class ViewerNotices extends ConsumerWidget {
  const ViewerNotices({required this.liveId, super.key});

  final String liveId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final verifiedOnly =
        ref.watch(liveProvider(liveId)).value?.verifiedBuyersOnly ?? false;
    final mutedUntil = ref.watch(myMuteProvider(liveId)).value;
    const style = TextStyle(color: Colors.white, fontSize: 12);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (verifiedOnly)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
            child: Text(
              l10n.verifiedOnlyNotice,
              key: const Key('verifiedOnlyNotice'),
              style: style,
            ),
          ),
        if (mutedUntil != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
            child: Text(
              l10n.mutedNotice(clockTime(mutedUntil)),
              key: const Key('mutedNotice'),
              style: style,
            ),
          ),
      ],
    );
  }
}

/// The live's poll: viewers vote, the seller watches the results and closes
/// it. Nothing shows without a poll.
class PollCard extends ConsumerWidget {
  const PollCard({required this.liveId, required this.asSeller, super.key});

  final String liveId;
  final bool asSeller;

  Future<void> _vote(
    BuildContext context,
    WidgetRef ref,
    LivePoll poll,
    int i,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final user = ref.read(currentUserProvider).value;
    if (user == null) return;
    _tell(
      messenger,
      l10n,
      await ref
          .read(audienceRepositoryProvider)
          .vote(userId: user.id, pollId: poll.id, option: i),
    );
  }

  Future<void> _close(
    BuildContext context,
    WidgetRef ref,
    LivePoll poll,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final user = ref.read(currentUserProvider).value;
    if (user == null) return;
    _tell(
      messenger,
      l10n,
      await ref
          .read(audienceRepositoryProvider)
          .closePoll(sellerId: user.id, pollId: poll.id),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final poll = ref.watch(livePollProvider(liveId)).value;
    // A viewer sees an open poll, or the one they voted in.
    if (poll == null || (!asSeller && !poll.isOpen && poll.myVote == null)) {
      return const SizedBox.shrink();
    }
    final canVote = !asSeller && poll.isOpen;
    return Card(
      key: Key('poll-${poll.id}'),
      margin: const EdgeInsets.fromLTRB(12, 4, 12, 4),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(Icons.poll_outlined, size: 18),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    poll.question,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Text(
                  poll.isOpen
                      ? l10n.pollVotes(poll.totalVotes)
                      : '${l10n.pollClosedLabel} · ${l10n.pollVotes(poll.totalVotes)}',
                  key: const Key('pollTotal'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            for (var i = 0; i < poll.options.length; i++)
              _PollOption(
                key: Key('pollOption-$i'),
                label: poll.options[i],
                percent: poll.percent(i),
                picked: poll.myVote == i,
                onTap: canVote
                    ? () => unawaited(_vote(context, ref, poll, i))
                    : null,
              ),
            if (asSeller && poll.isOpen)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  key: const Key('pollClose'),
                  onPressed: () => unawaited(_close(context, ref, poll)),
                  child: Text(l10n.pollClose),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PollOption extends StatelessWidget {
  const _PollOption({
    required this.label,
    required this.percent,
    required this.picked,
    required this.onTap,
    super.key,
  });

  final String label;
  final int percent;
  final bool picked;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Stack(
          children: [
            Positioned.fill(
              child: FractionallySizedBox(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: percent / 100,
                child: ColoredBox(color: scheme.primaryContainer),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Row(
                children: [
                  if (picked) const Icon(Icons.check, size: 16),
                  Expanded(child: Text(label)),
                  Text('$percent%'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The seller's audience tab: verified-only buying, blocked words, a new
/// poll, the poll on screen and who is watching.
class AudiencePanel extends ConsumerWidget {
  const AudiencePanel({required this.liveId, required this.onAir, super.key});

  final String liveId;
  final bool onAir;

  Future<void> _setVerifiedOnly(
    BuildContext context,
    WidgetRef ref,
    bool on,
  ) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final user = ref.read(currentUserProvider).value;
    if (user == null) return;
    _tell(
      messenger,
      l10n,
      await ref
          .read(audienceRepositoryProvider)
          .setVerifiedOnly(sellerId: user.id, liveId: liveId, on: on),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final verifiedOnly =
        ref.watch(liveProvider(liveId)).value?.verifiedBuyersOnly ?? false;
    final viewers = ref.watch(liveViewersProvider(liveId)).value ?? const [];
    return ListView(
      key: const Key('audiencePanel'),
      children: [
        SwitchListTile(
          key: const Key('verifiedOnly'),
          title: Text(l10n.verifiedOnlyTitle),
          subtitle: Text(l10n.verifiedOnlySubtitle),
          value: verifiedOnly,
          onChanged: onAir
              ? (on) => unawaited(_setVerifiedOnly(context, ref, on))
              : null,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Wrap(
            spacing: 8,
            children: [
              OutlinedButton.icon(
                key: const Key('openBlockedWords'),
                icon: const Icon(Icons.block),
                label: Text(l10n.blockedWordsButton),
                onPressed: () => unawaited(
                  showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => const BlockedWordsSheet(),
                  ),
                ),
              ),
              if (onAir)
                OutlinedButton.icon(
                  key: const Key('newPoll'),
                  icon: const Icon(Icons.poll_outlined),
                  label: Text(l10n.newPollButton),
                  onPressed: () => unawaited(newPollFlow(context, ref, liveId)),
                ),
            ],
          ),
        ),
        PollCard(liveId: liveId, asSeller: true),
        ListTile(
          dense: true,
          title: Text(
            l10n.viewersTitle(viewers.length),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        if (viewers.isEmpty)
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(l10n.viewersEmpty, key: const Key('viewersEmpty')),
          ),
        for (final v in viewers)
          ListTile(
            key: Key('viewer-${v.userId}'),
            leading: const Icon(Icons.person_outline),
            title: Text(v.name),
            subtitle: v.mutedUntil == null
                ? null
                : Text(l10n.viewerMutedUntil(clockTime(v.mutedUntil!))),
            trailing: v.verified
                ? Chip(
                    key: Key('verified-${v.userId}'),
                    avatar: const Icon(Icons.verified, size: 16),
                    label: Text(l10n.viewerVerified),
                  )
                : null,
            onTap: () => unawaited(
              showModalBottomSheet<void>(
                context: context,
                builder: (_) => _ViewerActions(liveId: liveId, viewer: v),
              ),
            ),
          ),
      ],
    );
  }
}

/// Mute or block one viewer.
class _ViewerActions extends ConsumerWidget {
  const _ViewerActions({required this.liveId, required this.viewer});

  final String liveId;
  final LiveViewer viewer;

  Future<void> _mute(BuildContext context, WidgetRef ref, int minutes) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final user = ref.read(currentUserProvider).value;
    if (user == null) return;
    final result = await ref
        .read(audienceRepositoryProvider)
        .mute(
          sellerId: user.id,
          liveId: liveId,
          userId: viewer.userId,
          minutes: minutes,
        );
    _tell(messenger, l10n, result);
    navigator.pop();
  }

  Future<void> _block(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final user = ref.read(currentUserProvider).value;
    if (user == null) return;
    final result = await ref
        .read(messageRepositoryProvider)
        .setBlocked(userId: user.id, otherId: viewer.userId, blocked: true);
    navigator.pop();
    switch (result) {
      case Ok():
        messenger.showSnackBar(SnackBar(content: Text(l10n.viewerBlockedDone)));
      case Err():
        _tell(messenger, l10n, result);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            title: Text(
              viewer.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: viewer.verified ? Text(l10n.viewerVerified) : null,
          ),
          for (final m in muteChoices)
            ListTile(
              key: Key('mute-$m'),
              leading: const Icon(Icons.volume_off_outlined),
              title: Text(l10n.muteFor(m)),
              onTap: () => unawaited(_mute(context, ref, m)),
            ),
          if (viewer.mutedUntil != null)
            ListTile(
              key: const Key('unmute'),
              leading: const Icon(Icons.volume_up_outlined),
              title: Text(l10n.unmuteViewer),
              onTap: () => unawaited(_mute(context, ref, 0)),
            ),
          ListTile(
            key: const Key('blockViewer'),
            leading: const Icon(Icons.block),
            title: Text(l10n.blockViewer),
            onTap: () => unawaited(_block(context, ref)),
          ),
        ],
      ),
    );
  }
}

/// The seller's blocked words: add and remove.
class BlockedWordsSheet extends ConsumerStatefulWidget {
  const BlockedWordsSheet({super.key});

  @override
  ConsumerState<BlockedWordsSheet> createState() => _BlockedWordsSheetState();
}

class _BlockedWordsSheetState extends ConsumerState<BlockedWordsSheet> {
  final _word = TextEditingController();

  @override
  void dispose() {
    _word.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final user = ref.read(currentUserProvider).value;
    if (user == null) return;
    final result = await ref
        .read(audienceRepositoryProvider)
        .addBlockedWord(sellerId: user.id, word: _word.text);
    if (!mounted) return;
    if (result is Ok) _word.clear();
    _tell(messenger, l10n, result);
  }

  Future<void> _remove(String word) async {
    final user = ref.read(currentUserProvider).value;
    if (user == null) return;
    await ref
        .read(audienceRepositoryProvider)
        .removeBlockedWord(sellerId: user.id, word: word);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final words = ref.watch(myBlockedWordsProvider).value ?? const [];
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          16,
          16,
          16 + MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.blockedWordsTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('blockedWordInput'),
                    controller: _word,
                    maxLength: 30,
                    decoration: InputDecoration(
                      hintText: l10n.blockedWordHint,
                      counterText: '',
                      contentPadding: AppSpacing.hintField,
                    ),
                    onSubmitted: (_) => unawaited(_add()),
                  ),
                ),
                TextButton(
                  key: const Key('blockedWordAdd'),
                  onPressed: () => unawaited(_add()),
                  child: Text(l10n.blockedWordAdd),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (words.isEmpty)
              Text(l10n.blockedWordsEmpty)
            else
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final w in words)
                    InputChip(
                      key: Key('word-$w'),
                      label: Text(w),
                      onDeleted: () => unawaited(_remove(w)),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

/// Asks for a question and 2 to 4 answers, then starts the poll.
Future<void> newPollFlow(
  BuildContext context,
  WidgetRef ref,
  String liveId,
) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final user = ref.read(currentUserProvider).value;
  if (user == null) return;
  final poll = await showDialog<({String question, List<String> options})>(
    context: context,
    builder: (_) => const _NewPollDialog(),
  );
  if (poll == null) return;
  _tell(
    messenger,
    l10n,
    await ref
        .read(audienceRepositoryProvider)
        .startPoll(
          pollId: const Uuid().v4(),
          sellerId: user.id,
          liveId: liveId,
          question: poll.question,
          options: poll.options,
        ),
  );
}

class _NewPollDialog extends StatefulWidget {
  const _NewPollDialog();

  @override
  State<_NewPollDialog> createState() => _NewPollDialogState();
}

class _NewPollDialogState extends State<_NewPollDialog> {
  final _question = TextEditingController();
  final List<TextEditingController> _options = [
    TextEditingController(),
    TextEditingController(),
  ];
  bool _invalid = false;

  @override
  void dispose() {
    _question.dispose();
    for (final c in _options) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    final checked = checkPoll(_question.text, [
      for (final c in _options) c.text,
    ]);
    switch (checked) {
      case Ok(:final value):
        Navigator.of(context).pop(value);
      case Err():
        setState(() => _invalid = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.newPollButton),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.field,
          children: [
            TextField(
              key: const Key('pollQuestion'),
              controller: _question,
              maxLength: maxPollQuestion,
              decoration: InputDecoration(labelText: l10n.pollQuestionLabel),
            ),
            for (var i = 0; i < _options.length; i++)
              TextField(
                key: Key('pollInput-$i'),
                controller: _options[i],
                maxLength: maxPollOption,
                decoration: InputDecoration(
                  labelText: l10n.pollOptionLabel(i + 1),
                ),
              ),
            if (_options.length < maxPollOptions)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  key: const Key('pollAddOption'),
                  icon: const Icon(Icons.add),
                  label: Text(l10n.pollAddOption),
                  onPressed: () =>
                      setState(() => _options.add(TextEditingController())),
                ),
              ),
            if (_invalid)
              Text(
                l10n.ruleInvalidPoll,
                key: const Key('pollInvalid'),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: const Key('pollStart'),
          onPressed: _submit,
          child: Text(l10n.pollStart),
        ),
      ],
    );
  }
}
