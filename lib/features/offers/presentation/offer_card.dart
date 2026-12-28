import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/offers/domain/price_offer.dart';
import 'package:souk_live/features/offers/presentation/offer_widgets.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/orders/presentation/order_providers.dart';
import 'package:souk_live/features/orders/presentation/order_widgets.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// One step of an offer made outside a live, inside its message in the
/// thread (ADR 0021): the product, its regular price and the price offered.
/// Only the [latest] step of an offer has buttons, for the person whose turn
/// it is, and only while the offer is open.
class OfferCard extends ConsumerWidget {
  const OfferCard({
    required this.offer,
    required this.event,
    required this.latest,
    super.key,
  });

  final PriceOffer offer;
  final OfferEvent event;
  final bool latest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final item = ref.watch(itemProvider(offer.itemId)).value;
    // A counter changes the offer; its first card keeps the first price.
    final amount = event == OfferEvent.made
        ? offer.amountMillimes
        : offer.agreedMillimes;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        if (item != null)
          Text(
            l10n.offerCardTitle(item.title),
            style: Theme.of(context).textTheme.labelLarge,
          ),
        Text(l10n.offerRegular(formatMillimes(offer.regularPriceMillimes))),
        Text(
          l10n.offerCardAmount(formatMillimes(amount)),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        if (latest) _OfferState(offer: offer),
      ],
    );
  }
}

/// Where the offer stands, with what the signed-in person can do about it.
class _OfferState extends ConsumerWidget {
  const _OfferState({required this.offer});

  final PriceOffer offer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final me = ref.watch(currentUserProvider).value?.id;
    final isBuyer = me == offer.buyerId;
    final open = offer.isOpenAt(ref.read(appClockProvider)());
    return switch (offer.status) {
      OfferStatus.accepted => _AcceptedOffer(offer: offer, isBuyer: isBuyer),
      OfferStatus.rejected => Text(l10n.offerCardRejected),
      OfferStatus.withdrawn => Text(l10n.offerCardWithdrawn),
      OfferStatus.pending || OfferStatus.countered when !open => Text(
        l10n.offerCardExpired,
        key: Key('offerExpired-${offer.id}'),
      ),
      OfferStatus.pending => _actions(
        context,
        ref,
        l10n,
        myTurn: !isBuyer,
        isBuyer: isBuyer,
      ),
      OfferStatus.countered => _actions(
        context,
        ref,
        l10n,
        myTurn: isBuyer,
        isBuyer: isBuyer,
      ),
    };
  }

  Widget _actions(
    BuildContext context,
    WidgetRef ref,
    AppLocalizations l10n, {
    required bool myTurn,
    required bool isBuyer,
  }) {
    void answer(OfferAnswer a) =>
        unawaited(answerOffer(context, ref, offer, a));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!myTurn) Text(l10n.offerCardWaiting),
        Wrap(
          spacing: 8,
          children: [
            if (myTurn) ...[
              FilledButton(
                key: Key('offerAccept-${offer.id}'),
                onPressed: () => answer(OfferAnswer.accept),
                child: Text(l10n.offerAccept),
              ),
              TextButton(
                key: Key('offerReject-${offer.id}'),
                onPressed: () => answer(OfferAnswer.reject),
                child: Text(l10n.offerReject),
              ),
            ],
            if (myTurn && !isBuyer)
              TextButton(
                key: Key('offerCounter-${offer.id}'),
                onPressed: () =>
                    unawaited(counterOfferFlow(context, ref, offer)),
                child: Text(l10n.offerCounter),
              ),
            if (isBuyer)
              TextButton(
                key: Key('offerWithdraw-${offer.id}'),
                onPressed: () => answer(OfferAnswer.withdraw),
                child: Text(l10n.offerWithdraw),
              ),
          ],
        ),
      ],
    );
  }
}

/// An accepted offer holds one piece in an open order: the buyer finishes it
/// in the normal checkout, and both see what became of it.
class _AcceptedOffer extends ConsumerWidget {
  const _AcceptedOffer({required this.offer, required this.isBuyer});

  final PriceOffer offer;
  final bool isBuyer;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final orders =
        ref
            .watch(isBuyer ? buyerOrdersProvider : sellerOrdersProvider)
            .value ??
        const <OrderSummary>[];
    final order = orders
        .where((o) => o.lines.any((l) => l.purchaseId == offer.purchaseId))
        .firstOrNull
        ?.order;
    if (order == null) return const SizedBox.shrink();
    if (isBuyer && order.status == OrderStatus.open) {
      return FilledButton(
        key: Key('offerFinish-${offer.id}'),
        onPressed: () =>
            unawaited(context.push(AppRoutes.checkoutFor(order.id))),
        child: Text(l10n.offerFinishOrder),
      );
    }
    return Text(
      '${formatOrderNumber(order.number)} · '
      '${orderStatusLabel(l10n, order.status)}',
      key: Key('offerOrder-${offer.id}'),
    );
  }
}
