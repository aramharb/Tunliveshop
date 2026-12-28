import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/app/router.dart';
import 'package:souk_live/app/theme/app_spacing.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/core/ui/l10n_labels.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/offers/domain/price_offer.dart';
import 'package:souk_live/features/offers/presentation/offer_providers.dart';
import 'package:souk_live/features/orders/presentation/direct_refusal.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Asks the buyer for a price on [item], in the allowed range.
Future<int?> _askOffer(BuildContext context, SellerItem item) {
  final l10n = AppLocalizations.of(context);
  final price = item.priceMillimes;
  return showDialog<int>(
    context: context,
    builder: (_) => PriceInputDialog(
      title: '${formatProductCode(item.code)} · ${item.title}',
      lines: [
        l10n.offerRegular(formatMillimes(price)),
        l10n.offerRange(
          formatMillimes(minOfferMillimes(price)),
          formatMillimes(price),
        ),
      ],
      label: l10n.offerAmountLabel,
      sendLabel: l10n.offerSend,
      fieldKey: const Key('offerAmount'),
      sendKey: const Key('offerSend'),
      check: (v) => checkOffer(priceMillimes: price, amountMillimes: v),
    ),
  );
}

/// "Proposi soum" on [item] outside a live (ADR 0021): asks for the price,
/// sends the offer, then opens the thread with the seller, where it goes on.
Future<void> proposePriceFlow(
  BuildContext context,
  WidgetRef ref, {
  required SellerItem item,
}) async {
  final user = ref.read(authRepositoryProvider).currentUser;
  final amount = await _askOffer(context, item);
  if (amount == null || user == null || !context.mounted) return;
  final result = await ref
      .read(offerRepositoryProvider)
      .makeDirect(
        offerId: const Uuid().v4(),
        buyerId: user.id,
        itemId: item.id,
        amountMillimes: amount,
        expectedPriceMillimes: item.priceMillimes,
      );
  if (!context.mounted) return;
  switch (result) {
    case Ok():
      unawaited(context.push(AppRoutes.threadWith(item.sellerId)));
    case Err(:final failure):
      // Shows the new price, or that the last piece is gone.
      ref.invalidate(itemProvider(item.id));
      await showDirectRefusal(context, ref, failure, sellerId: item.sellerId);
  }
}

/// The buyer offers a price on [item] in a live. One id per confirmed offer,
/// so a retry sends it once.
Future<void> makeOfferFlow(
  BuildContext context,
  WidgetRef ref, {
  required String liveId,
  required SellerItem item,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context);
  final user = ref.read(authRepositoryProvider).currentUser;
  final amount = await _askOffer(context, item);
  if (amount == null || user == null) return;
  final result = await ref
      .read(offerRepositoryProvider)
      .make(
        offerId: const Uuid().v4(),
        buyerId: user.id,
        liveId: liveId,
        itemId: item.id,
        amountMillimes: amount,
      );
  messenger.showSnackBar(
    SnackBar(
      content: Text(switch (result) {
        Ok() => l10n.offerSent,
        Err(:final failure) => failureText(l10n, failure),
      }),
    ),
  );
}

/// Sends one answer and shows the refusal, if any.
Future<void> answerOffer(
  BuildContext context,
  WidgetRef ref,
  PriceOffer offer,
  OfferAnswer answer, {
  int? counterMillimes,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = AppLocalizations.of(context);
  final user = ref.read(authRepositoryProvider).currentUser;
  if (user == null) return;
  final result = await ref
      .read(offerRepositoryProvider)
      .answer(
        offerId: offer.id,
        callerId: user.id,
        answer: answer,
        counterMillimes: counterMillimes,
      );
  if (result case Err(:final failure)
      when offer.liveId == null && context.mounted) {
    await showDirectRefusal(context, ref, failure, sellerId: offer.sellerId);
  } else if (result case Err(:final failure)) {
    messenger.showSnackBar(SnackBar(content: Text(failureText(l10n, failure))));
  } else if (result case Ok(
    value: PriceOffer(status: OfferStatus.accepted, liveId: _?),
  )) {
    // Outside a live the card in the thread says it.
    messenger.showSnackBar(
      SnackBar(
        content: Text(l10n.offerAccepted(formatMillimes(offer.agreedMillimes))),
      ),
    );
  }
}

/// The seller proposes another price on a pending offer.
Future<void> counterOfferFlow(
  BuildContext context,
  WidgetRef ref,
  PriceOffer offer,
) async {
  final l10n = AppLocalizations.of(context);
  final counter = await showDialog<int>(
    context: context,
    builder: (_) => PriceInputDialog(
      title: l10n.offerCounterTitle,
      lines: [
        l10n.offerRegular(formatMillimes(offer.regularPriceMillimes)),
        l10n.offerTheirs(formatMillimes(offer.amountMillimes)),
      ],
      label: l10n.offerAmountLabel,
      sendLabel: l10n.offerSend,
      fieldKey: const Key('counterAmount'),
      sendKey: const Key('counterSend'),
      check: (v) => checkCounter(offer, v),
    ),
  );
  if (counter == null || !context.mounted) return;
  await answerOffer(
    context,
    ref,
    offer,
    OfferAnswer.counter,
    counterMillimes: counter,
  );
}

/// Asks for a price in DT and returns it in millimes once [check] passes.
class PriceInputDialog extends StatefulWidget {
  const PriceInputDialog({
    required this.title,
    required this.lines,
    required this.label,
    required this.sendLabel,
    required this.fieldKey,
    required this.sendKey,
    required this.check,
    super.key,
  });

  final String title;
  final List<String> lines;
  final String label;
  final String sendLabel;
  final Key fieldKey;
  final Key sendKey;
  final Result<void> Function(int millimes) check;

  @override
  State<PriceInputDialog> createState() => _PriceInputDialogState();
}

class _PriceInputDialogState extends State<PriceInputDialog> {
  final TextEditingController _amount = TextEditingController();
  bool _invalid = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  void _submit() {
    final value = parseDinars(_amount.text);
    if (value == null || widget.check(value) is Err) {
      setState(() => _invalid = true);
      return;
    }
    Navigator.of(context).pop<int>(value);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      scrollable: true,
      title: Text(widget.title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.field,
        children: [
          for (final line in widget.lines) Text(line),
          TextField(
            key: widget.fieldKey,
            controller: _amount,
            autofocus: true,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: widget.label,
              errorText: _invalid ? l10n.ruleInvalidOffer : null,
            ),
            onSubmitted: (_) => _submit(),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          key: widget.sendKey,
          onPressed: _submit,
          child: Text(widget.sendLabel),
        ),
      ],
    );
  }
}

/// The buyer's open offers in the live, under the video: waiting for the
/// seller (withdraw), or a counter to accept or refuse.
class BuyerOffersPanel extends ConsumerWidget {
  const BuyerOffersPanel({required this.liveId, super.key});

  final String liveId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final now = ref.read(appClockProvider)();
    final open = (ref.watch(liveOffersProvider(liveId)).value ?? const [])
        .where((o) => o.isOpenAt(now))
        .toList();
    if (open.isEmpty) return const SizedBox.shrink();
    return Card(
      key: const Key('buyerOffers'),
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final o in open.take(3))
            ListTile(
              key: Key('buyerOffer-${o.id}'),
              dense: true,
              leading: const Icon(Icons.local_offer_outlined),
              title: Text(_ItemTitle.of(ref, o.itemId)),
              subtitle: Text(
                o.status == OfferStatus.countered
                    ? l10n.offerCountered(formatMillimes(o.counterMillimes!))
                    : l10n.offerPending(formatMillimes(o.amountMillimes)),
              ),
              trailing: o.status == OfferStatus.countered
                  ? Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          key: Key('offerReject-${o.id}'),
                          tooltip: l10n.offerReject,
                          icon: const Icon(Icons.close),
                          onPressed: () => unawaited(
                            answerOffer(context, ref, o, OfferAnswer.reject),
                          ),
                        ),
                        FilledButton(
                          key: Key('offerAccept-${o.id}'),
                          onPressed: () => unawaited(
                            answerOffer(context, ref, o, OfferAnswer.accept),
                          ),
                          child: Text(l10n.offerAccept),
                        ),
                      ],
                    )
                  : TextButton(
                      key: Key('offerWithdraw-${o.id}'),
                      onPressed: () => unawaited(
                        answerOffer(context, ref, o, OfferAnswer.withdraw),
                      ),
                      child: Text(l10n.offerWithdraw),
                    ),
            ),
        ],
      ),
    );
  }
}

/// The seller's tab: offers waiting for an answer, then counters waiting
/// for the buyer.
class SellerOffersPanel extends ConsumerWidget {
  const SellerOffersPanel({required this.liveId, super.key});

  final String liveId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final now = ref.read(appClockProvider)();
    final open =
        (ref.watch(liveOffersProvider(liveId)).value ?? const [])
            .where((o) => o.isOpenAt(now))
            .toList()
          ..sort(
            (a, b) => a.status.index.compareTo(b.status.index) != 0
                ? a.status.index.compareTo(b.status.index)
                : a.createdAt.compareTo(b.createdAt),
          );
    if (open.isEmpty) {
      return Center(
        key: const Key('sellerOffersEmpty'),
        child: Text(l10n.sellerOffersEmpty),
      );
    }
    return ListView.builder(
      key: const Key('sellerOffers'),
      itemCount: open.length,
      itemBuilder: (context, i) {
        final o = open[i];
        final name = ref.watch(userNameProvider(o.buyerId));
        final pending = o.status == OfferStatus.pending;
        return ListTile(
          key: Key('sellerOffer-${o.id}'),
          title: Text(_ItemTitle.of(ref, o.itemId)),
          subtitle: Text(
            pending
                ? l10n.sellerOfferLine(
                    name,
                    formatMillimes(o.amountMillimes),
                    formatMillimes(o.regularPriceMillimes),
                  )
                : l10n.sellerOfferCountered(
                    name,
                    formatMillimes(o.counterMillimes!),
                  ),
          ),
          trailing: pending
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      key: Key('offerReject-${o.id}'),
                      tooltip: l10n.offerReject,
                      icon: const Icon(Icons.close),
                      onPressed: () => unawaited(
                        answerOffer(context, ref, o, OfferAnswer.reject),
                      ),
                    ),
                    IconButton(
                      key: Key('offerCounter-${o.id}'),
                      tooltip: l10n.offerCounter,
                      icon: const Icon(Icons.swap_vert),
                      onPressed: () =>
                          unawaited(counterOfferFlow(context, ref, o)),
                    ),
                    IconButton(
                      key: Key('offerAccept-${o.id}'),
                      tooltip: l10n.offerAccept,
                      icon: const Icon(Icons.check),
                      onPressed: () => unawaited(
                        answerOffer(context, ref, o, OfferAnswer.accept),
                      ),
                    ),
                  ],
                )
              : null,
        );
      },
    );
  }
}

/// The product's code and title, or nothing while it loads.
abstract final class _ItemTitle {
  static String of(WidgetRef ref, String itemId) {
    final item = ref.watch(itemProvider(itemId)).value;
    return item == null
        ? ''
        : '${formatProductCode(item.code)} · ${item.title}';
  }
}
