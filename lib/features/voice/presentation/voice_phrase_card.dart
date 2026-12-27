import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/features/voice/domain/voice_test_phrase.dart';
import 'package:souk_live/features/voice/domain/voice_test_result.dart';
import 'package:souk_live/features/voice/presentation/voice_labels.dart';
import 'package:souk_live/features/voice/presentation/voice_test_notifier.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// The counted test: who speaks, in which round, and the phrase to read.
class VoicePhraseCard extends ConsumerWidget {
  const VoicePhraseCard({super.key});

  /// Asks the speaker first, once: a voice is personal data (ADR 0019).
  Future<void> _record(BuildContext context, WidgetRef ref) async {
    final test = ref.read(voiceTestProvider);
    final notifier = ref.read(voiceTestProvider.notifier);
    if (!test.agreed.contains(test.speaker)) {
      final l10n = AppLocalizations.of(context);
      final yes = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.voiceConsentTitle('${test.speaker}')),
          content: Text(l10n.voiceConsentBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              key: const Key('voiceConsentYes'),
              onPressed: () => Navigator.pop(context, true),
              child: Text(l10n.voiceConsentYes),
            ),
          ],
        ),
      );
      if (yes != true || !context.mounted) return;
      notifier.markAgreed();
    }
    await notifier.record();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final test = ref.watch(voiceTestProvider);
    final notifier = ref.read(voiceTestProvider.notifier);
    final phrase = test.phrase;
    final result = test.resultOf(phrase.number);
    final index = test.phraseIndex;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Text(l10n.voicePhraseTitle, style: theme.textTheme.titleMedium),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.voiceSpeaker(
                      test.speaker == practiceSpeaker
                          ? l10n.voiceSpeakerPractice
                          : '${test.speaker}',
                    ),
                    key: const Key('voiceSpeaker'),
                  ),
                ),
                IconButton(
                  key: const Key('voiceSpeakerLess'),
                  onPressed: test.isIdle && test.speaker > practiceSpeaker
                      ? () => notifier.setSpeaker(test.speaker - 1)
                      : null,
                  icon: const Icon(Icons.remove),
                ),
                IconButton(
                  key: const Key('voiceSpeakerMore'),
                  onPressed: test.isIdle
                      ? () => notifier.setSpeaker(test.speaker + 1)
                      : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
            Text(l10n.voiceSpeakerHelp, style: theme.textTheme.bodySmall),
            SegmentedButton<VoiceRound>(
              segments: [
                for (final round in VoiceRound.values)
                  ButtonSegment(
                    value: round,
                    label: Text(roundText(l10n, round)),
                  ),
              ],
              selected: {test.round},
              onSelectionChanged: test.isIdle
                  ? (picked) => notifier.setRound(picked.single)
                  : null,
            ),
            Text(
              l10n.voicePhraseCount(
                '${phrase.number}',
                '${voiceTestPhrases.length}',
              ),
            ),
            Text(
              phraseToSay(l10n, phrase),
              key: const Key('voicePhrase'),
              style: theme.textTheme.headlineSmall,
            ),
            if (phrase.cardShowing) Text(l10n.voiceCardShowing),
            _RecordButton(
              activity: test.activity,
              onRecord: () => unawaited(_record(context, ref)),
              onDone: () => unawaited(notifier.finishRecording()),
            ),
            if (result != null) _Result(result: result),
            OverflowBar(
              alignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  key: const Key('voicePrevious'),
                  onPressed: test.isIdle && index > 0
                      ? () => notifier.showPhrase(index - 1)
                      : null,
                  child: Text(l10n.voicePrevious),
                ),
                TextButton(
                  key: const Key('voiceNext'),
                  onPressed: test.isIdle && index < voiceTestPhrases.length - 1
                      ? () => notifier.showPhrase(index + 1)
                      : null,
                  child: Text(l10n.voiceNext),
                ),
              ],
            ),
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: [
                for (final p in voiceTestPhrases)
                  _PhraseDot(
                    number: p.number,
                    current: p == phrase,
                    score: test.resultOf(p.number)?.score,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RecordButton extends StatelessWidget {
  const _RecordButton({
    required this.activity,
    required this.onRecord,
    required this.onDone,
  });

  final VoiceActivity activity;
  final VoidCallback onRecord;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final (label, onPressed) = switch (activity) {
      VoiceActivity.idle => (l10n.voiceRecord, onRecord),
      VoiceActivity.recording => (l10n.voiceDone, onDone),
      VoiceActivity.loading => (l10n.voiceLoading, null),
      VoiceActivity.finishing => (l10n.voiceFinishing, null),
      VoiceActivity.recognizing => (l10n.voiceRecognizing, null),
      VoiceActivity.replaying ||
      VoiceActivity.listening ||
      VoiceActivity.talking => (l10n.voiceRecord, null),
    };
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        key: const Key('voiceRecord'),
        onPressed: onPressed,
        icon: Icon(
          activity == VoiceActivity.recording
              ? Icons.check
              : Icons.fiber_manual_record,
        ),
        label: Text(label),
      ),
    );
  }
}

class _Result extends StatelessWidget {
  const _Result({required this.result});

  final PhraseResult result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          scoreText(l10n, result.score),
          key: const Key('voiceScore'),
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: scoreColor(Theme.of(context).colorScheme, result.score),
          ),
        ),
        Text(
          result.heard.isEmpty
              ? l10n.voiceHeardNothing
              : l10n.voiceHeardLabel(result.heard),
        ),
        for (final command in result.commands)
          Text(l10n.voiceUnderstoodLabel(commandText(l10n, command))),
        if (result.delayMs != null)
          Text(l10n.voiceDelayLabel(secondsText(result.delayMs))),
      ],
    );
  }
}

Color scoreColor(ColorScheme scheme, PhraseScore score) => switch (score) {
  PhraseScore.correct => scheme.primary,
  PhraseScore.wrong => scheme.error,
  PhraseScore.missed => scheme.outline,
};

/// One phrase of the list: filled once it has a result.
class _PhraseDot extends StatelessWidget {
  const _PhraseDot({
    required this.number,
    required this.current,
    required this.score,
  });

  final int number;
  final bool current;
  final PhraseScore? score;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final s = score;
    final fill = s == null ? null : scoreColor(scheme, s);
    return Semantics(
      label: s == null ? null : scoreText(AppLocalizations.of(context), s),
      child: Container(
        width: 28,
        height: 28,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: fill,
          shape: BoxShape.circle,
          border: Border.all(
            color: current ? scheme.onSurface : scheme.outlineVariant,
            width: current ? 2 : 1,
          ),
        ),
        child: Text(
          '$number',
          style: TextStyle(
            fontSize: 11,
            color: fill == null ? scheme.onSurface : scheme.surface,
          ),
        ),
      ),
    );
  }
}
