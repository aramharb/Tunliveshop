import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/features/live/domain/face_mask.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Tells the seller what the face mask does to their picture (scope 18.4).
///
/// The mask covers only the face. When no face is found the picture shows as
/// it is, with a warning. When the mask stops, the picture stays paused on the
/// last masked one and the card says why, with a button to try again.
class FaceMaskStatus extends StatelessWidget {
  const FaceMaskStatus({
    required this.state,
    required this.reason,
    required this.onRetry,
    super.key,
  });

  final ValueListenable<FaceMaskState> state;

  /// Why the mask stopped, read while [state] is failed.
  final String? Function() reason;

  /// Turns the mask on again after it stopped.
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return ValueListenableBuilder<FaceMaskState>(
      valueListenable: state,
      builder: (context, value, _) => switch (value) {
        FaceMaskState.off || FaceMaskState.starting => const SizedBox.shrink(),
        FaceMaskState.masked => Chip(
          key: const Key('faceMaskActive'),
          avatar: const Icon(Icons.theater_comedy, size: 18),
          label: Text(l10n.faceMaskActive),
        ),
        FaceMaskState.noFace => Chip(
          key: const Key('faceMaskNoFace'),
          avatar: const Icon(Icons.warning_amber_rounded, size: 18),
          label: Text(l10n.faceMaskNoFace),
        ),
        FaceMaskState.failed => Card(
          key: const Key('faceMaskFailed'),
          color: scheme.errorContainer,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.faceMaskFailed, textAlign: TextAlign.center),
                if (reason() case final why?)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      why,
                      key: const Key('faceMaskFailure'),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                TextButton(
                  key: const Key('faceMaskRetry'),
                  onPressed: () => unawaited(onRetry()),
                  child: Text(l10n.retry),
                ),
              ],
            ),
          ),
        ),
      },
    );
  }
}
