import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/features/voice/domain/voice_model.dart';
import 'package:souk_live/features/voice/presentation/voice_live_card.dart';
import 'package:souk_live/features/voice/presentation/voice_model_card.dart';
import 'package:souk_live/features/voice/presentation/voice_phrase_card.dart';
import 'package:souk_live/features/voice/presentation/voice_providers.dart';
import 'package:souk_live/features/voice/presentation/voice_results_card.dart';
import 'package:souk_live/features/voice/presentation/voice_test_notifier.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// The recognition test for seller voice commands (P4-10). It exists only in
/// builds made with `VOICE_TEST=true` and touches no product, live or server.
class VoiceTestScreen extends ConsumerStatefulWidget {
  const VoiceTestScreen({super.key});

  @override
  ConsumerState<VoiceTestScreen> createState() => _VoiceTestScreenState();
}

class _VoiceTestScreenState extends ConsumerState<VoiceTestScreen> {
  static bool _creditAdded = false;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Never keep the microphone open behind another app.
    _lifecycle = AppLifecycleListener(
      onPause: () => unawaited(ref.read(voiceTestProvider.notifier).stop()),
    );
    if (!_creditAdded) {
      _creditAdded = true;
      // The engine is a package, so Flutter lists its licence (the full
      // Apache 2.0 text) by itself. The model is downloaded: add it here.
      LicenseRegistry.addLicense(
        () => Stream.value(
          const LicenseEntryWithLineBreaks(
            ['vosk-model-small-fr-0.22'],
            'Copyright Alpha Cephei Inc.\n\n'
            'Licensed under the Apache License, Version 2.0. The full text '
            'is under "sherpa_onnx" in this list and at '
            'http://www.apache.org/licenses/LICENSE-2.0\n\n'
            'Source: https://alphacephei.com/vosk/models\n'
            'ONNX export: https://github.com/k2-fsa/sherpa-onnx',
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final ready = ref.watch(voiceModelProvider) is VoiceModelReady;
    final idle = ref.watch(voiceTestProvider.select((t) => t.isIdle));
    final problem = ref.watch(voiceTestProvider.select((t) => t.problem));
    return Scaffold(
      appBar: AppBar(title: Text(l10n.voiceTestTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.page),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 8,
          children: [
            if (!ref.watch(realVoiceEngineProvider))
              Text(
                l10n.voiceFakeEngine,
                key: const Key('voiceFakeEngine'),
                style: TextStyle(color: scheme.error),
              ),
            VoiceModelCard(locked: !idle),
            if (problem != null)
              Card(
                color: scheme.errorContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(switch (problem) {
                    VoiceProblem.micDenied => l10n.voiceMicDenied,
                    VoiceProblem.noSound => l10n.voiceNoSound,
                    VoiceProblem.engineFailed => l10n.voiceEngineFailed,
                  }, key: const Key('voiceProblem')),
                ),
              ),
            if (ready) ...const [VoicePhraseCard(), VoiceLiveCard()],
            const VoiceResultsCard(),
            Text(
              l10n.voiceCredits,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () => showLicensePage(context: context),
                child: Text(l10n.voiceLicences),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
