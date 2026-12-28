import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/live/domain/live_session.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Tells why buying or offering outside a live was refused (ADR 0021). A
/// product in a flash sale is on sale in the seller's live, so the buyer
/// gets a link to it.
Future<void> showDirectRefusal(
  BuildContext context,
  WidgetRef ref,
  AppFailure failure, {
  required String sellerId,
}) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  if (failure case RuleFailure(code: RuleCode.flashSaleRunning)) {
    final router = GoRouter.of(context);
    final me = ref.read(currentUserProvider).value?.id;
    final lives = await ref
        .read(liveRepositoryProvider)
        .watchSellerLives(sellerId)
        .first;
    final onAir = lives.where((l) => l.status == LiveStatus.live).firstOrNull;
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.directFlashSale),
        action: onAir == null || me == sellerId
            ? null
            : SnackBarAction(
                label: l10n.directOpenLive,
                onPressed: () =>
                    unawaited(router.push(AppRoutes.liveRoomFor(onAir.id))),
              ),
      ),
    );
    return;
  }
  messenger.showSnackBar(SnackBar(content: Text(failureText(l10n, failure))));
}
