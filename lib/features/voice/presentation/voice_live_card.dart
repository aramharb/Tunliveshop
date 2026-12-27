import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/features/live/presentation/pre_live_providers.dart';
import 'package:souk_live/features/voice/domain/voice_command.dart';
import 'package:souk_live/features/voice/presentation/voice_labels.dart';
import 'package:souk_live/features/voice/presentation/voice_test_notifier.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Live listening: the raw text, the command understood and the delay. The
/// camera can run at the same time, to load the phone.
class VoiceLiveCard extends ConsumerWidget {
  const VoiceLiveCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final test = ref.watch(voiceTestProvider);
    final notifier = ref.read(voiceTestProvider.notifier);
    final parse = test.liveParse;
    final delay = test.liveDelayMs;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            Text(
              l10n.voiceLiveTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(l10n.voiceTalkHelp),
            if (test.isLive)
              FilledButton.icon(
                key: const Key('voiceStop'),
                onPressed: () => unawaited(notifier.stop()),
                icon: const Icon(Icons.stop),
                label: Text(l10n.voiceStop),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  OutlinedButton.icon(
                    key: const Key('voiceListen'),
                    onPressed: test.isIdle
                        ? () => unawaited(notifier.listen())
                        : null,
                    icon: const Icon(Icons.mic_none),
                    label: Text(l10n.voiceLiveStart),
                  ),
                  OutlinedButton.icon(
                    key: const Key('voiceTalk'),
                    onPressed: test.isIdle
                        ? () => unawaited(notifier.listen(talk: true))
                        : null,
                    icon: const Icon(Icons.forum_outlined),
                    label: Text(l10n.voiceTalkStart),
                  ),
                ],
              ),
            Text(
              l10n.voiceLiveCount(
                clockText(test.liveSeconds),
                '${test.liveCards}',
              ),
              key: const Key('voiceLiveCount'),
            ),
            Text(
              test.liveText.isEmpty
                  ? l10n.voiceHeardNothing
                  : l10n.voiceHeardLabel(test.liveText),
              key: const Key('voiceLiveText'),
            ),
            if (parse != null)
              Text(
                switch (parse) {
                  VoiceNothing() => l10n.voiceNoCommand,
                  VoiceUnclear() => l10n.voiceUnclear,
                  VoiceHeard(:final command) => l10n.voiceUnderstoodLabel(
                    commandText(l10n, command),
                  ),
                },
                key: const Key('voiceLiveCommand'),
                style: Theme.of(context).textTheme.titleMedium,
              ),
            if (delay != null)
              Text(
                l10n.voiceDelayLabel(secondsText(delay)),
                key: const Key('voiceLiveDelay'),
              ),
            const _CameraLoad(),
          ],
        ),
      ),
    );
  }
}

/// Runs the camera beside the recogniser. Nothing is sent.
class _CameraLoad extends ConsumerStatefulWidget {
  const _CameraLoad();

  @override
  ConsumerState<_CameraLoad> createState() => _CameraLoadState();
}

class _CameraLoadState extends ConsumerState<_CameraLoad> {
  bool _on = false;
  LocalVideoTrack? _preview;

  @override
  void dispose() {
    unawaited(_preview?.stop());
    super.dispose();
  }

  Future<void> _toggle(bool on) async {
    setState(() => _on = on);
    if (!on) {
      final old = _preview;
      setState(() => _preview = null);
      await old?.stop();
      return;
    }
    final test = await ref
        .read(deviceCheckServiceProvider)
        // The back camera, only to load the phone: nothing is sent, so no mask.
        .openCamera(front: false, faceMaskOn: false);
    if (!mounted || !_on) {
      await test.preview?.stop();
      return;
    }
    setState(() {
      _on = test.works;
      _preview = test.preview;
    });
  }

  @override
  Widget build(BuildContext context) {
    final preview = _preview;
    return Column(
      children: [
        SwitchListTile(
          key: const Key('voiceCamera'),
          contentPadding: EdgeInsets.zero,
          value: _on,
          onChanged: (on) => unawaited(_toggle(on)),
          title: Text(AppLocalizations.of(context).voiceCameraOn),
        ),
        if (preview != null)
          RepaintBoundary(
            child: SizedBox(height: 160, child: VideoTrackRenderer(preview)),
          ),
      ],
    );
  }
}
