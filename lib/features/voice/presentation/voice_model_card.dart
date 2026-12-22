import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/features/voice/domain/voice_model.dart';
import 'package:souk_live/features/voice/presentation/voice_providers.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

String _mb(int bytes) => (bytes / 1000000).toStringAsFixed(1);

/// The one-time download of the speech model: size first, then a yes, then
/// the progress. [locked] while the model is in use.
class VoiceModelCard extends ConsumerWidget {
  const VoiceModelCard({required this.locked, super.key});

  final bool locked;

  Future<void> _download(BuildContext context, WidgetRef ref) async {
    final mobile = await ref.read(voiceModelStoreProvider).onMobileData();
    if (!context.mounted) return;
    final l10n = AppLocalizations.of(context);
    final size = _mb(frenchVoiceModel.bytes);
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.voiceModelConfirmTitle(size)),
        content: Text(
          [
            l10n.voiceModelConfirmBody,
            if (mobile) l10n.voiceModelMobileData(size),
          ].join('\n\n'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            key: const Key('voiceModelConfirm'),
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.voiceModelDownload(size)),
          ),
        ],
      ),
    );
    if (yes != true || !context.mounted) return;
    await ref.read(voiceModelProvider.notifier).download();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final model = ref.watch(voiceModelProvider);
    final size = _mb(frenchVoiceModel.bytes);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Text(
              l10n.voiceModelTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            ...switch (model) {
              VoiceModelChecking() => const [LinearProgressIndicator()],
              VoiceModelMissing(:final partBytes, :final problem) => [
                Text(l10n.voiceModelAbout(size, '$voiceModelFreeMb')),
                if (problem != null)
                  Text(
                    switch (problem) {
                      VoiceModelProblem.network => l10n.voiceModelNetwork,
                      VoiceModelProblem.badFile => l10n.voiceModelBadFile,
                      VoiceModelProblem.storage => l10n.voiceModelStorage,
                    },
                    key: const Key('voiceModelProblem'),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                FilledButton(
                  key: const Key('voiceModelDownload'),
                  onPressed: () => unawaited(_download(context, ref)),
                  child: Text(
                    partBytes > 0
                        ? l10n.voiceModelResume(_mb(partBytes), size)
                        : l10n.voiceModelDownload(size),
                  ),
                ),
              ],
              VoiceModelDownloading(:final receivedBytes) => [
                Text(l10n.voiceModelDownloading(_mb(receivedBytes), size)),
                LinearProgressIndicator(
                  value: receivedBytes / frenchVoiceModel.bytes,
                ),
                TextButton(
                  key: const Key('voiceModelCancel'),
                  onPressed: ref.read(voiceModelProvider.notifier).cancel,
                  child: Text(l10n.cancel),
                ),
              ],
              VoiceModelInstalling() => [
                Text(l10n.voiceModelInstalling),
                const LinearProgressIndicator(),
              ],
              VoiceModelReady() => [
                Text(l10n.voiceModelReady),
                TextButton(
                  key: const Key('voiceModelDelete'),
                  onPressed: locked
                      ? null
                      : () => unawaited(
                          ref.read(voiceModelProvider.notifier).delete(),
                        ),
                  child: Text(l10n.voiceModelDelete),
                ),
              ],
            },
          ],
        ),
      ),
    );
  }
}
