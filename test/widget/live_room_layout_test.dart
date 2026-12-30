import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/features/chat/presentation/live_chat_view.dart';
import 'package:souk_live/features/live/data/fake_live_stream_service.dart';
import 'package:souk_live/features/live/presentation/live_providers.dart';
import 'package:souk_live/features/live/presentation/live_room_screen.dart';
import 'package:souk_live/features/live/presentation/live_video_view.dart';
import 'package:souk_live/features/live/presentation/live_winner_overlay.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';

import '../support/pump_app.dart';

Finder _keyStartsWith(String prefix) => find.byWidgetPredicate(
  (w) =>
      w.key is ValueKey<String> &&
      (w.key! as ValueKey<String>).value.startsWith(prefix),
);

Future<void> _openLive(
  WidgetTester tester,
  FakeBackend db, {
  List<Override> overrides = const [],
}) async {
  await pumpApp(
    tester,
    db,
    signInAsSeller: false,
    nearBuyer: false,
    overrides: overrides,
  );
  // The full-screen room, opened from Discover (the Live tab's feed shows
  // it without the leave button).
  await tester.tap(find.text('Lawwej'));
  await tester.pumpAndSettle();
  final card = find.byKey(const Key('live-l1'));
  await tester.scrollUntilVisible(
    card,
    200,
    scrollable: find
        .descendant(
          of: find.byKey(const Key('discoveryResults')),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.tap(card);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Buy Now adds the order and opens a chat with the seller', (
    tester,
  ) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await _openLive(tester, db);

    await tester.tap(find.byKey(const Key('buyNow')));
    await tester.pumpAndSettle();

    // The chat sheet opens with the product and the order attached.
    expect(find.byKey(const Key('buyChat')), findsOneWidget);
    expect(find.byKey(const Key('pendingItem')), findsOneWidget);
    expect(find.byKey(const Key('pendingOrder')), findsOneWidget);
    expect(find.text('Es2el el boutique 3al produit…'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('messageInput')),
      'Mazelt jdida?',
    );
    await tester.tap(find.byKey(const Key('messageSend')));
    await tester.pumpAndSettle();
    final sent = db.directMessages.single;
    expect(sent.body, 'Mazelt jdida?');
    expect(sent.itemId, 's2-1');
    expect(sent.orderId, db.orders.values.single.id);

    await closeBuyChat(tester);
    expect(find.byType(LiveRoomScreen), findsOneWidget);

    // The order is in the buyer's orders.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('liveLeave')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('navOrders')));
    await tester.pumpAndSettle();
    expect(_keyStartsWith('myOrder-'), findsOneWidget);
  });

  testWidgets('live room controls sit where the layout puts them', (
    tester,
  ) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await _openLive(tester, db);

    // Like the seller's room (owner, 29 Dec 2026): the video fills the
    // whole screen and every control floats over it.
    final screen = tester.getSize(find.byType(LiveRoomScreen));
    expect(tester.getSize(find.byType(LiveVideoView)), screen);

    // Top: back, then the seller, delivery time and follow, then the live
    // badge; the viewers, time on air and connection pills under it.
    expect(
      tester.widget<Text>(find.byKey(const Key('liveSellerName'))).data,
      'Sabbat Sami',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('liveDeliveryDays'))).data,
      '2j',
    );
    final back = tester.getCenter(find.byKey(const Key('liveLeave')));
    expect(back.dx, lessThan(60));
    expect(
      tester.getCenter(find.byKey(const Key('liveSellerName'))).dx,
      greaterThan(back.dx),
    );
    for (final key in ['liveLeave', 'liveSellerName', 'follow']) {
      expect(
        tester.getCenter(find.byKey(Key(key))).dy,
        lessThan(80),
        reason: key,
      );
    }
    for (final key in ['syncedViewers', 'linkQuality']) {
      final c = tester.getCenter(find.byKey(Key(key)));
      expect(c.dy, greaterThan(back.dy), reason: key);
      expect(c.dy, lessThan(160), reason: key);
    }
    expect(find.textContaining('ytfarrjou'), findsOneWidget);

    // Right column, top to bottom, like the seller's: the labelled boxes,
    // then sound and settings in one tall box. No seller controls.
    final rail = [
      'openLiveShop',
      'liveWallet',
      'shareLive',
      'liveSound',
      'liveSettings',
    ];
    var lastY = 0.0;
    for (final key in rail) {
      final c = tester.getCenter(find.byKey(Key(key)));
      expect(c.dx, greaterThan(290), reason: key);
      expect(c.dy, greaterThan(lastY), reason: key);
      lastY = c.dy;
    }
    for (final key in [
      'toggleMic',
      'toggleCamera',
      'switchCamera',
      'endLive',
    ]) {
      expect(find.byKey(Key(key)), findsNothing, reason: key);
    }

    // Bottom left: the comments in their box, the comment box under it,
    // then the item card and the buttons at the bottom, full width.
    final chat = tester.getRect(find.byKey(const Key('liveChatBox')));
    final input = tester.getCenter(find.byKey(const Key('chatInput')));
    expect(input.dx, lessThan(200));
    expect(input.dy, greaterThan(chat.bottom));
    expect(chat.right, lessThan(300));
    expect(find.byKey(const Key('react-heart')), findsOneWidget);
    final buy = tester.getCenter(find.byKey(const Key('buyNow')));
    final offer = tester.getCenter(find.byKey(const Key('pinnedOffer')));
    expect(buy.dy, greaterThan(input.dy));
    expect(buy.dy, greaterThan(650));
    expect(buy.dx, greaterThan(offer.dx));
    expect(
      tester.getRect(find.byKey(const Key('liveDock'))).right,
      greaterThan(330),
    );
    expect(
      tester.getCenter(find.byKey(const Key('liveItemTitle'))).dy,
      lessThan(buy.dy),
    );

    // Sound: the rail button mutes the stream.
    final service = ProviderScope.containerOf(
      tester.element(find.byType(LiveRoomScreen)),
    ).read(liveStreamServiceProvider('l1')) as FakeLiveStreamService;
    expect(service.soundMuted, isFalse);
    await tester.tap(find.byKey(const Key('liveSound')));
    await tester.pumpAndSettle();
    expect(service.soundMuted, isTrue);

    // Settings: hide the comments.
    expect(find.byType(LiveChatList), findsOneWidget);
    await tester.tap(find.byKey(const Key('liveSettings')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('liveHideChat')));
    await tester.pumpAndSettle();
    await tester.tapAt(const Offset(180, 40));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('liveHideChat')), findsNothing);
    expect(find.byType(LiveChatList), findsNothing);

    // Wallet with nothing bought yet: cash on delivery note.
    await tester.tap(find.byKey(const Key('liveWallet')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('walletEmpty')), findsOneWidget);
    expect(find.textContaining('El khlas cash'), findsOneWidget);
    expect(find.byKey(const Key('walletMyOrders')), findsOneWidget);
  });

  testWidgets('on a short phone nothing overflows and the buttons stay', (
    tester,
  ) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await _openLive(tester, db);
    tester.view.physicalSize = const Size(1080, 1680);
    await tester.pumpAndSettle();
    final buy = tester.getRect(find.byKey(const Key('buyNow')));
    expect(buy.bottom, lessThan(560));
    expect(find.byKey(const Key('liveSettings')), findsOneWidget);
    expect(
      tester.getRect(find.byKey(const Key('liveSettings'))).bottom,
      lessThan(buy.top),
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('another buyer\'s purchase shows the winner overlay', (
    tester,
  ) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await _openLive(tester, db);
    expect(find.byKey(const Key('liveWinner')), findsNothing);

    await FakePurchaseRepository(db).buyNow(
      purchaseId: 'p-mariem',
      liveId: 'l1',
      itemId: 's2-1',
      buyerId: 'b2',
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('liveWinner')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('liveWinnerName'))).data,
      'Mariem',
    );

    await tester.pump(winnerShowTime);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('liveWinner')), findsNothing);
  });

  testWidgets('giveaway slots show only when a giveaway exists', (
    tester,
  ) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await _openLive(tester, db);
    expect(find.byKey(const Key('watchToWin')), findsNothing);
    expect(find.byKey(const Key('giveawayCard')), findsNothing);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets('giveaway slots sit under the top bar', (tester) async {
    final db = FakeBackend(latency: Duration.zero);
    addTearDown(db.dispose);
    await _openLive(
      tester,
      db,
      overrides: [
        liveGiveawayProvider('l1').overrideWith(
          (ref) => Stream.value((
            title: 'Giveaway',
            entries: 103,
            endsAt: DateTime.now().add(const Duration(minutes: 2)),
            watchToWin: true,
          )),
        ),
      ],
    );
    final watch = tester.getCenter(find.byKey(const Key('watchToWin')));
    final giveaway = tester.getCenter(find.byKey(const Key('giveawayCard')));
    expect(watch.dx, lessThan(180));
    expect(giveaway.dx, greaterThan(180));
    expect(
      watch.dy,
      greaterThan(tester.getCenter(find.byKey(const Key('liveSellerName'))).dy),
    );
    expect(find.text('103 msharkin'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pump();
  });
}
