import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/auctions/data/fake_auction_repository.dart';
import 'package:souk_live/features/auctions/domain/auction.dart';
import 'package:souk_live/features/chat/data/fake_chat_repository.dart';
import 'package:souk_live/features/chat/domain/chat_message.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

import 'profile_test.dart' show failsWith;

void main() {
  late DateTime now;
  late FakeBackend db;
  late FakeChatRepository chat;

  setUp(() {
    now = DateTime(2026, 12, 15, 21);
    db = FakeBackend(latency: Duration.zero, clock: () => now);
    chat = FakeChatRepository(db);
  });
  tearDown(() => db.dispose());

  Future<Result<ChatMessage>> say(String who, String text, {String? id}) =>
      chat.sendComment(
        messageId: id ?? '$who-$text',
        liveId: 'l1',
        authorId: who,
        text: text,
      );

  test('comments are trimmed and limited to 200 characters', () {
    expect(validateComment('  fama M?  '), isA<Ok<String>>());
    expect((validateComment('  fama M?  ') as Ok<String>).value, 'fama M?');
    expect(validateComment('   '), failsWith(RuleCode.invalidComment));
    expect(validateComment('a' * 200), isA<Ok<String>>());
    expect(validateComment('a' * 201), failsWith(RuleCode.invalidComment));
    // Emoji count once each, like the server's char_length.
    expect(validateComment('🔥' * 200), isA<Ok<String>>());
  });

  test('a comment shows for everyone; the seller writes as the seller; a '
      'retry is stored once', () async {
    expect(await say('b1', 'fama taille M?', id: 'm1'), isA<Ok<ChatMessage>>());
    expect(await say('b1', 'fama taille M?', id: 'm1'), isA<Ok<ChatMessage>>());
    now = now.add(const Duration(seconds: 1));
    await say('s2', 'ey fama', id: 'm2');
    final lines = (await chat.watchChat('l1').first).messages;
    expect(lines.map((m) => m.id), ['m1', 'm2']);
    expect(lines[0].kind, ChatKind.comment);
    expect(lines[0].authorName, 'Yassine');
    expect(lines[1].kind, ChatKind.seller);
  });

  test('no comment outside a running live', () async {
    expect(
      await chat.sendComment(
        messageId: 'x',
        liveId: 'l3',
        authorId: 'b1',
        text: 'salem',
      ),
      failsWith(RuleCode.liveNotOn),
    );
    expect(await say('b1', '  '), failsWith(RuleCode.invalidComment));
  });

  test('only the seller pins, only typed lines, and can unpin', () async {
    await say('b1', 'prix svp', id: 'm1');
    expect(
      await chat.pinMessage(callerId: 'b1', liveId: 'l1', messageId: 'm1'),
      failsWith(RuleCode.notOwner),
    );
    expect(
      await chat.pinMessage(callerId: 's2', liveId: 'l1', messageId: 'm1'),
      isA<Ok<void>>(),
    );
    expect((await chat.watchChat('l1').first).pinned?.body, 'prix svp');

    await FakePurchaseRepository(db)
        .buyNow(purchaseId: 'p1', liveId: 'l1', itemId: 's2-1', buyerId: 'b2');
    expect(
      await chat.pinMessage(callerId: 's2', liveId: 'l1', messageId: 'p-p1'),
      failsWith(RuleCode.notFound),
    );
    expect(
      await chat.pinMessage(callerId: 's2', liveId: 'l1', messageId: null),
      isA<Ok<void>>(),
    );
    expect((await chat.watchChat('l1').first).pinned, isNull);
  });

  test('purchases, bids and auction wins show in the chat in order', () async {
    await FakePurchaseRepository(db)
        .buyNow(purchaseId: 'p1', liveId: 'l1', itemId: 's2-1', buyerId: 'b2');
    db.items['s2-4'] = db.items['s2-4']!.copyWith(
      sellingMethod: SellingMethod.auction,
    );
    now = now.add(const Duration(seconds: 1));
    final auctions = FakeAuctionRepository(db);
    final started = await auctions.startAuction(
      callerId: 's2',
      liveId: 'l1',
      itemId: 's2-4',
      startPriceMillimes: 20000,
      minIncrementMillimes: 1000,
      duration: const Duration(seconds: 15),
      mode: AuctionMode.suddenDeath,
    );
    final a = (started as Ok<Auction>).value;
    now = now.add(const Duration(seconds: 2));
    await auctions.placeBid(
      bidId: 'bid1',
      auctionId: a.id,
      bidderId: 'b3',
      amountMillimes: 20000,
    );
    now = now.add(const Duration(seconds: 20));
    await auctions.closeAuction(a.id);

    final lines = (await chat.watchChat('l1').first).messages;
    expect(lines.map((m) => m.kind), [
      ChatKind.purchase,
      ChatKind.bid,
      ChatKind.auctionWon,
    ]);
    expect(lines[0].authorName, 'Mariem');
    expect(lines[0].itemCode, 1);
    expect(lines[1].amountMillimes, 20000);
    expect(lines[2].authorName, 'Oussema');
    expect(lines[2].itemCode, 4);
    expect(lines[2].amountMillimes, 20000);
  });

  test('reactions add to the total and keep the latest 20', () async {
    for (var i = 0; i < 25; i++) {
      await chat.react(liveId: 'l1', userId: 'b1', reaction: Reaction.fire);
    }
    await chat.react(
      liveId: 'l1',
      userId: 'b2',
      reaction: Reaction.heart,
      count: 3,
    );
    final state = await chat.watchChat('l1').first;
    expect(state.reactionCount, 28);
    expect(state.recentReactions, hasLength(recentReactionWindow));
    expect(
      state.recentReactions.last,
      const ReactionEvent(seq: 28, reaction: Reaction.heart),
    );
    expect(
      await chat.react(liveId: 'l3', userId: 'b1', reaction: Reaction.heart),
      failsWith(RuleCode.liveNotOn),
    );
  });

  test('the chat keeps the last 100 lines', () {
    final many = [
      for (var i = 0; i < 130; i++)
        ChatMessage(
          id: '$i',
          liveId: 'l1',
          authorId: 'b1',
          authorName: 'Yassine',
          kind: ChatKind.comment,
          body: '$i',
          createdAt: DateTime(2026).add(Duration(seconds: 130 - i)),
        ),
    ];
    final lines = chatLines(many);
    expect(lines, hasLength(chatWindow));
    expect(lines.first.id, '99');
    expect(lines.last.id, '0');
  });
}
