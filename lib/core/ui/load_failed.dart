import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Something did not load: why, and a button to try again. Never shown as an
/// empty list.
class LoadFailed extends StatelessWidget {
  const LoadFailed({
    required this.error,
    required this.onRetry,
    this.busy = false,
    super.key,
  });

  final Object? error;
  final VoidCallback onRetry;

  /// Trying again right now. Not while an automatic retry only waits: then
  /// the person can still press.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final error = this.error;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              error is AppFailure ? failureText(l10n, error) : l10n.liveFailed,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            FilledButton(
              key: const Key('loadRetry'),
              onPressed: busy ? null : onRetry,
              child: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }
}
