import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/purchases/domain/purchase.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Presses Buy for the signed-in buyer and tells them where they stand.
/// One id per tap: a network retry reuses it and never buys twice (FE-15).
Future<void> buyNowAndTell(
  BuildContext context,
  WidgetRef ref, {
  required String liveId,
  required String itemId,
}) async {
  final user = ref.read(currentUserProvider).value;
  if (user == null) return;
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context);
  final result = await ref
      .read(purchaseRepositoryProvider)
      .buyNow(
        purchaseId: const Uuid().v4(),
        liveId: liveId,
        itemId: itemId,
        buyerId: user.id,
      );
  final text = switch (result) {
    Ok(value: Purchase(status: PurchaseStatus.reserved)) => l10n.buyReserved,
    Ok(value: final p) => l10n.buyBackup(p.position),
    Err(:final failure) => failureText(l10n, failure),
  };
  messenger.showSnackBar(SnackBar(content: Text(text)));
}
