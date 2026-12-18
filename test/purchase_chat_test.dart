import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/messages/data/fake_message_repository.dart';
import 'package:souk_live/features/messages/presentation/order_confirmation_message.dart';
import 'package:souk_live/features/notifications/domain/app_notification.dart';
import 'package:souk_live/features/orders/domain/order.dart';
import 'package:souk_live/features/profile/domain/tunisia.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';
import 'package:souk_live/l10n/gen/app_localizations_aeb.dart';

/// Each Buy Now tells the seller who pressed and how to reach them; the seller
/// can then write first; the buyer's confirmation carries a first message.
void main() {
  late FakeBackend db;
  late FakePurchaseRepository purchases;

  setUp(() {
    db = FakeBackend(latency: Duration.zero);
    purchases = FakePurchaseRepository(db);
  });
  tearDown(() => db.dispose());

  List<AppNotification> buyRequests() => db.notifications
      .where((n) => n.kind == NotificationKind.buyRequest)
      .toList();

  test('the seller hears about each press, with name and phone', () async {
    final pinned = db.pinned['l1']!;
    final item = db.items[pinned]!;
    expect(
      await purchases.buyNow(
        purchaseId: 'p-1',
        liveId: 'l1',
        itemId: pinned,
        buyerId: 'b1',
      ),
      isA<Ok<Object?>>(),
    );
    final n = buyRequests().single;
    expect(n.userId, 's2');
    expect(n.data['buyer_id'], 'b1');
    expect(n.data['buyer_name'], db.users['b1']!.displayName);
    expect(n.data['buyer_phone'], '+21622123456');
    expect(n.data['title'], item.title);
    expect(n.data['code'], item.code);
    expect(n.data['amount_millimes'], item.priceMillimes);
    expect(n.data['position'], 1);
    expect(groupOf(NotificationKind.buyRequest), NotificationGroup.selling);
  });

  test(
    'a press in line is announced too, and the phone may be missing',
    () async {
      final pinned = db.pinned['l1']!;
      db.items[pinned] = db.items[pinned]!.copyWith(stock: 1);
      await purchases.buyNow(
        purchaseId: 'p-1',
        liveId: 'l1',
        itemId: pinned,
        buyerId: 'b1',
      );
      await purchases.buyNow(
        purchaseId: 'p-2',
        liveId: 'l1',
        itemId: pinned,
        buyerId: 'b2',
      );
      final second = buyRequests().last;
      expect(second.data['buyer_id'], 'b2');
      expect(second.data['position'], 2);
      expect(second.data['buyer_phone'], isNull);
      // Pressing again changes nothing.
      await purchases.buyNow(
        purchaseId: 'p-2',
        liveId: 'l1',
        itemId: pinned,
        buyerId: 'b2',
      );
      expect(buyRequests(), hasLength(2));
    },
  );

  test(
    'the shop writes first to a buyer who pressed Buy, not to others',
    () async {
      final messages = FakeMessageRepository(db);
      final pinned = db.pinned['l1']!;
      db.items[pinned] = db.items[pinned]!.copyWith(stock: 1);
      expect(
        await messages.send(id: 'm-0', senderId: 's2', to: 'b2', body: 'Salem'),
        isA<Err<Object?>>(),
      );
      await purchases.buyNow(
        purchaseId: 'p-1',
        liveId: 'l1',
        itemId: pinned,
        buyerId: 'b1',
      );
      await purchases.buyNow(
        purchaseId: 'p-2',
        liveId: 'l1',
        itemId: pinned,
        buyerId: 'b2',
      );
      expect(
        await messages.send(
          id: 'm-1',
          senderId: 's2',
          to: 'b2',
          body: 'Salem, mazelt theb fiha?',
          itemId: pinned,
        ),
        isA<Ok<Object?>>(),
      );
      expect(
        await messages.send(id: 'm-2', senderId: 's2', to: 'b3', body: 'Salem'),
        isA<Err<Object?>>(),
      );
    },
  );

  test('the confirmation message: name, address, phone, codes, prices', () {
    final l10n = AppLocalizationsAeb();
    final summary = OrderSummary(
      order: Order(
        id: 'o-1',
        number: 10001,
        buyerId: 'b1',
        sellerId: 's2',
        liveId: 'l1',
        status: OrderStatus.awaitingSeller,
        createdAt: DateTime(2026, 12, 18),
        deliveryFeeMillimes: 8000,
        delivery: const OrderDelivery(
          recipientName: 'Yassine',
          phone: '+21622123456',
          governorate: Governorate.ariana,
          delegation: 'Ariana Ville',
          street: 'Nahj el Yasmine 12',
        ),
      ),
      lines: [
        for (var i = 1; i <= 12; i++)
          OrderLine(
            purchaseId: 'p-$i',
            itemId: 'i-$i',
            code: i,
            title: 'Jebba $i',
            method: SellingMethod.fixedPrice,
            priceMillimes: 10000,
          ),
      ],
      buyerName: 'Yassine',
      liveTitle: 'Fripe',
    );
    final text = orderConfirmationMessage(l10n, summary);
    expect(
      text,
      startsWith(
        'Salam, confirmit el commande FRP-10001.\n'
        'Esmi: Yassine\n'
        'Adresse: Nahj el Yasmine 12, Ariana Ville, Ariana\n'
        'Tel: +216 22 123 456\n'
        'Nheb nechri:\n'
        '- 9at3a code #001 (Jebba 1) b 10.000 DT\n',
      ),
    );
    expect(text, contains('- w 2 9ta3 okhrin\n'));
    expect(text, endsWith('Total: 128.000 DT m3a el livraison'));
    expect(text.length, lessThan(1000));
    expect(
      orderConfirmationMessageId('o-1'),
      orderConfirmationMessageId('o-1'),
    );
  });
}
