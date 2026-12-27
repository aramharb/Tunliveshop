import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/share/share_service.dart';
import 'package:souk_live/features/voice/domain/voice_model.dart';
import 'package:souk_live/features/voice/domain/voice_test_result.dart';
import 'package:souk_live/features/voice/presentation/voice_labels.dart';
import 'package:souk_live/features/voice/presentation/voice_providers.dart';
import 'package:souk_live/features/voice/presentation/voice_test_notifier.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// The numbers against the pass mark of ADR 0019, sharing them, and deleting
/// the voices.
class VoiceResultsCard extends ConsumerWidget {
  const VoiceResultsCard({super.key});

  Future<void> _confirmDelete(
    BuildContext context, {
    required String title,
    required String body,
    required Future<void> Function() onYes,
  }) async {
    final l10n = AppLocalizations.of(context);
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(body),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const Key('voiceDeleteConfirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.delete),
          ),
        ],
      ),
    );
    if (yes == true && context.mounted) await onYes();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final test = ref.watch(voiceTestProvider);
    final notifier = ref.read(voiceTestProvider.notifier);
    final realEngine = ref.watch(realVoiceEngineProvider);
    final hasResults = test.data != const VoiceTestData();
    final lines = summaryLines(
      l10n,
      VoiceTestSummary(test.data),
      realEngine: realEngine,
    );
    final share = ref.read(shareServiceProvider);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Text(
              l10n.voiceResultsTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (hasResults)
              Text(lines.join('\n'), key: const Key('voiceSummary'))
            else
              Text(l10n.voiceResultsEmpty),
            if (test.activity == VoiceActivity.replaying)
              Text(
                l10n.voiceReplaying(
                  '${test.replayed}',
                  '${test.data.phrases.length}',
                ),
              ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                OutlinedButton(
                  key: const Key('voiceShareText'),
                  onPressed: hasResults
                      ? () => unawaited(share.shareText(lines.join('\n')))
                      : null,
                  child: Text(l10n.voiceShareText),
                ),
                OutlinedButton(
                  key: const Key('voiceShareCsv'),
                  onPressed: hasResults
                      ? () => unawaited(
                          share.shareFile(
                            fileName: 'voice_test.csv',
                            mimeType: 'text/csv',
                            text: voiceResultsCsv(
                              test.data,
                              engine: realEngine
                                  ? frenchVoiceModel.folder
                                  : 'FAKE',
                            ),
                          ),
                        )
                      : null,
                  child: Text(l10n.voiceShareCsv),
                ),
                OutlinedButton(
                  key: const Key('voiceReplayAll'),
                  onPressed: test.isIdle && test.data.phrases.isNotEmpty
                      ? () => unawaited(notifier.replayAll())
                      : null,
                  child: Text(l10n.voiceReplayAll),
                ),
              ],
            ),
            TextButton(
              key: const Key('voiceDeleteRecordings'),
              onPressed: test.isIdle
                  ? () => unawaited(
                      _confirmDelete(
                        context,
                        title: l10n.voiceDeleteRecordings,
                        body: l10n.voiceDeleteRecordingsBody,
                        onYes: notifier.deleteRecordings,
                      ),
                    )
                  : null,
              child: Text(l10n.voiceDeleteRecordings),
            ),
            TextButton(
              key: const Key('voiceDeleteSpeaker'),
              onPressed: test.isIdle
                  ? () => unawaited(
                      _confirmDelete(
                        context,
                        title: l10n.voiceDeleteSpeaker('${test.speaker}'),
                        body: l10n.voiceDeleteSpeakerBody,
                        onYes: notifier.deleteSpeaker,
                      ),
                    )
                  : null,
              child: Text(l10n.voiceDeleteSpeaker('${test.speaker}')),
            ),
          ],
        ),
      ),
    );
  }
}
