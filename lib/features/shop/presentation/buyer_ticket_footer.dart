import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/theme.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/features/social/presentation/social_widgets.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Under a product ticket shown to buyers, on a shop page and in Lawwej: "Echri
/// taw" (or "only in the live" for an auction), the bookmark, and the page.
class BuyerTicketFooter extends ConsumerWidget {
  const BuyerTicketFooter({
    required this.itemId,
    required this.sellerId,
    required this.method,
    super.key,
  });

  final String itemId;
  final String sellerId;
  final SellingMethod method;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final me = ref.watch(currentUserProvider).value?.id;
    final auction = method == SellingMethod.auction;
    void open() => unawaited(context.push(AppRoutes.productFor(itemId)));
    return Row(
      children: [
        Expanded(
          child: auction
              ? Row(
                  children: [
                    const Icon(Icons.live_tv, size: 18, color: AppTheme.muted),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        l10n.productOnlyInLive,
                        style: const TextStyle(color: AppTheme.muted),
                      ),
                    ),
                  ],
                )
              : me != null && me != sellerId
              ? Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FilledButton(
                    key: Key('ticketBuy-$itemId'),
                    onPressed: () => unawaited(
                      context.push(AppRoutes.directCheckoutFor(itemId)),
                    ),
                    child: Text(l10n.buyNow),
                  ),
                )
              : const SizedBox.shrink(),
        ),
        BookmarkButton(itemId: itemId),
        IconButton(
          key: Key('ticketOpen-$itemId'),
          tooltip: l10n.productTitle,
          icon: const Icon(Icons.chevron_right),
          onPressed: open,
        ),
      ],
    );
  }
}
