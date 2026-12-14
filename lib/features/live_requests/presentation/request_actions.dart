import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/live_requests/domain/live_request.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Accept, hold or reject a request and tell the seller what happened.
/// Accepting creates a cash-on-delivery order.
Future<void> decideRequest(
  BuildContext context,
  WidgetRef ref,
  LiveRequest request,
  LiveRequestStatus status,
) async {
  final seller = ref.read(currentUserProvider).value;
  if (seller == null) return;
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context);
  final result = await ref
      .read(requestRepositoryProvider)
      .decide(requestId: request.id, sellerId: seller.id, status: status);
  final text = switch (result) {
    Ok() when status == LiveRequestStatus.accepted => l10n.orderCreated,
    Ok() => null,
    Err(:final failure) => failureText(l10n, failure),
  };
  if (text != null) {
    messenger.showSnackBar(SnackBar(content: Text(text)));
  }
}
