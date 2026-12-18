import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import 'package:souk_live/app/repositories.dart';
import 'package:souk_live/core/money.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/l10n/gen/app_localizations.dart';

/// Most products listed one by one in the first message; the rest are
/// counted, so a big bundle stays well under the message limit.
const int orderMessageMaxLines = 10;

/// The first message a buyer sends to the seller with their confirmation:
/// their name, delivery address and phone, then each product with its code
/// and price, and the cash total.
String orderConfirmationMessage(AppLocalizations l10n, OrderSummary summary) {
  final order = summary.order;
  final d = order.delivery;
  final shown = summary.lines.take(orderMessageMaxLines);
  final more = summary.lines.length - shown.length;
  return [
    l10n.orderMessageIntro(formatOrderNumber(order.number)),
    if (d != null) ...[
      l10n.orderMessageName(d.recipientName),
      l10n.orderMessageAddress(
        [d.street, d.delegation, d.governorate.label].join(', '),
      ),
      l10n.orderMessagePhone(
        [
          formatTunisianPhone(d.phone),
          if (d.secondPhone case final second?) formatTunisianPhone(second),
        ].join(' / '),
      ),
    ],
    l10n.orderMessageWants,
    for (final line in shown)
      l10n.orderMessageLine(
        formatProductCode(line.code),
        line.title,
        formatMillimes(line.priceMillimes),
      ),
    if (more > 0) l10n.orderMessageMore('$more'),
    l10n.orderMessageTotal(formatMillimes(summary.totalMillimes)),
  ].join('\n');
}

/// One id per order, so sending it again never writes it twice.
String orderConfirmationMessageId(String orderId) =>
    const Uuid().v5(Namespace.url.value, 'fripilive:order-confirmed:$orderId');

/// Sends the confirmation message from the buyer to the seller, with the
/// order attached.
Future<Result<void>> sendOrderConfirmationMessage(
  WidgetRef ref,
  AppLocalizations l10n,
  OrderSummary summary,
) async {
  final result = await ref
      .read(messageRepositoryProvider)
      .send(
        id: orderConfirmationMessageId(summary.order.id),
        senderId: summary.order.buyerId,
        to: summary.order.sellerId,
        body: orderConfirmationMessage(l10n, summary),
        orderId: summary.order.id,
      );
  return switch (result) {
    Ok() => const Ok(null),
    Err(:final failure) => Err(failure),
  };
}
