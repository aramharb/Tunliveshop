import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/features/live/domain/face_mask.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Tells the seller what the face mask does to their picture (scope 18.4).
class FaceMaskStatus extends StatelessWidget {
  const FaceMaskStatus({
    required this.state,
    required this.onNoFace,
    super.key,
  });

  final ValueListenable<FaceMaskState> state;
  final Future<void> Function() onNoFace;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ValueListenableBuilder<FaceMaskState>(
      valueListenable: state,
      builder: (context, value, _) => switch (value) {
        FaceMaskState.off ||
        FaceMaskState.starting ||
        FaceMaskState.noFace => const SizedBox.shrink(),
        FaceMaskState.masked => Chip(
          key: const Key('faceMaskActive'),
          avatar: const Icon(Icons.theater_comedy, size: 18),
          label: Text(l10n.faceMaskActive),
        ),
        FaceMaskState.blurred => Card(
          key: const Key('faceMaskLost'),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(l10n.faceMaskLost, textAlign: TextAlign.center),
                TextButton(
                  key: const Key('faceMaskNoFace'),
                  onPressed: () => unawaited(onNoFace()),
                  child: Text(l10n.faceMaskNoFace),
                ),
              ],
            ),
          ),
        ),
        FaceMaskState.failed => Card(
          key: const Key('faceMaskFailed'),
          color: Theme.of(context).colorScheme.errorContainer,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Text(l10n.faceMaskFailed, textAlign: TextAlign.center),
          ),
        ),
      },
    );
  }
}
