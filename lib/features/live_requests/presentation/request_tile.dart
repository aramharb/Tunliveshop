import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/live_requests/domain/live_request.dart';
import 'package:souk_live/features/live_requests/presentation/request_actions.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// One buyer request with the seller's choices.
/// During the live: Mriguel / Khalliha ba3d / Le. After it, held requests
/// get Akked / Le.
class RequestTile extends ConsumerWidget {
  const RequestTile({required this.request, this.allowHold = true, super.key});

  final LiveRequest request;
  final bool allowHold;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final buyer = ref.watch(userNameProvider(request.buyerId));
    final item = ref.watch(itemProvider(request.itemId)).value;
    final open =
        request.status == LiveRequestStatus.pending ||
        request.status == LiveRequestStatus.held;

    void decide(LiveRequestStatus status) =>
        unawaited(decideRequest(context, ref, request, status));

    return ListTile(
      key: Key('request-${request.id}'),
      title: Text('$buyer · ${item?.title ?? ''}'),
      subtitle: Text(
        [
          if (item != null) formatMillimes(item.priceMillimes),
          requestStatusLabel(l10n, request.status),
        ].join(' · '),
      ),
      trailing: open
          ? Wrap(
              spacing: 4,
              children: [
                IconButton(
                  tooltip: allowHold ? l10n.requestAccept : l10n.heldConfirm,
                  icon: const Icon(Icons.check_circle_outline),
                  onPressed: () => decide(LiveRequestStatus.accepted),
                ),
                if (allowHold && request.status == LiveRequestStatus.pending)
                  IconButton(
                    tooltip: l10n.requestHold,
                    icon: const Icon(Icons.schedule),
                    onPressed: () => decide(LiveRequestStatus.held),
                  ),
                IconButton(
                  tooltip: l10n.requestReject,
                  icon: const Icon(Icons.cancel_outlined),
                  onPressed: () => decide(LiveRequestStatus.rejected),
                ),
              ],
            )
          : null,
    );
  }
}
