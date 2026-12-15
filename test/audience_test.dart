import 'package:flutter_test/flutter_test.dart';

import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/audience/data/fake_audience_repository.dart';
import 'package:souk_live/features/audience/domain/audience.dart';
import 'package:souk_live/features/auctions/data/fake_auction_repository.dart';
import 'package:souk_live/features/auctions/domain/auction.dart';
import 'package:souk_live/features/chat/data/fake_chat_repository.dart';
import 'package:souk_live/features/chat/domain/chat_message.dart';
import 'package:souk_live/features/purchases/data/fake_purchase_repository.dart';
import 'package:souk_live/features/seller_items/domain/seller_item.dart';

import 'profile_test.dart' show failsWith;
import 'support/delivered_order.dart';

/// P3-10: audience tools, same rules as the audience SQL.
void main() {
  late FakeBackend db;
  late FakeAudienceRepository audience;
  late FakeChatRepository chat;
  var now = DateTime(2026, 12, 17, 20);

  setUp(() {
    now = DateTime(2026, 12, 17, 20);
    db = FakeBackend(latency: Duration.zero, clock: () => now);
    audience = FakeAudienceRepository(db);
    chat = FakeChatRepository(db);
  });
  tearDown(() => db.dispose());

  var n = 0;
  Future<Result<ChatMessage>> comment(String author, String text) =>
      chat.sendComment(
        messageId: 'm${n++}',
        liveId: 'l1',
        authorId: author,
        text: text,
      );

  group('rules', () {
    test('blocked words match whole words in any case', () {
      expect(hasBlockedWord('Enti KHAYEB!', {'khayeb'}), isTrue);
      expect(hasBlockedWord('khayeba hedhi', {'khayeb'}), isFalse);
      expect(hasBlockedWord('anything', {}), isFalse);
      expect(checkBlockedWord(' Flouss '), isA<Ok<String>>());
      expect((checkBlockedWord(' Flouss ') as Ok<String>).value, 'flouss');
      expect(
        checkBlockedWord('two words'),
        failsWith(RuleCode.invalidBlockedWord),
      );
      expect(checkBlockedWord('k'), failsWith(RuleCode.invalidBlockedWord));
    });

    test('polls need a question and 2 to 4 answers', () {
      expect(checkPoll(' Loun? ', [' A ', 'B']), isA<Ok<Object?>>());
      expect(checkPoll('', ['A', 'B']), failsWith(RuleCode.invalidPoll));
      expect(checkPoll('Q', ['A']), failsWith(RuleCode.invalidPoll));
      expect(checkPoll('Q', ['A', ' ']), failsWith(RuleCode.invalidPoll));
      expect(
        checkPoll('Q', ['A', 'B', 'C', 'D', 'E']),
        failsWith(RuleCode.invalidPoll),
      );
    });

    test('chat filters keep questions or buyers comments', () {
      ChatMessage m(
        String id,
        String author,
        String body, [
        ChatKind k = ChatKind.comment,
      ]) => ChatMessage(
        id: id,
        liveId: 'l1',
        authorId: author,
        authorName: author,
        kind: k,
        body: body,
        createdAt: now,
      );
      final lines = [
        m('1', 'b1', 'b9addech?'),
        m('2', 'b2', 'jawwek behi'),
        m('3', 'b2', 'fama 9ies ekber ؟'),
        m('4', 'b1', '', ChatKind.purchase),
      ];
      expect(filterChat(lines, ChatFilter.all, {}), lines);
      expect(filterChat(lines, ChatFilter.questions, {}).map((e) => e.id), [
        '1',
        '3',
      ]);
      expect(filterChat(lines, ChatFilter.buyers, {'b1'}).map((e) => e.id), [
        '1',
      ]);
      final hidden = m('5', 'b2', 'x').copyWith(hidden: true);
      expect(showsTo(hidden, viewerId: 'b1', asSeller: false), isFalse);
      expect(showsTo(hidden, viewerId: 'b2', asSeller: false), isTrue);
      expect(showsTo(hidden, viewerId: 's2', asSeller: true), isTrue);
    });
  });

  test('a muted viewer cannot comment until the mute ends', () async {
    expect(
      await audience.mute(
        sellerId: 's2',
        liveId: 'l1',
        userId: 'b1',
        minutes: 7,
      ),
      failsWith(RuleCode.invalidMute),
    );
    expect(
      await audience.mute(
        sellerId: 'b2',
        liveId: 'l1',
        userId: 'b1',
        minutes: 5,
      ),
      failsWith(RuleCode.notOwner),
    );
    expect(
      await audience.mute(
        sellerId: 's2',
        liveId: 'l1',
        userId: 's2',
        minutes: 5,
      ),
      failsWith(RuleCode.invalidMute),
    );
    final muted = await audience.mute(
      sellerId: 's2',
      liveId: 'l1',
      userId: 'b1',
      minutes: 5,
    );
    expect((muted as Ok<DateTime?>).value, now.add(const Duration(minutes: 5)));
    expect(await comment('b1', 'salam'), failsWith(RuleCode.muted));
    expect(
      await audience.watchMyMute(liveId: 'l1', userId: 'b1').first,
      isNotNull,
    );
    expect(await comment('b2', 'salam'), isA<Ok<ChatMessage>>());
    expect(await comment('s2', 'ahla'), isA<Ok<ChatMessage>>());
    now = now.add(const Duration(minutes: 5, seconds: 1));
    expect(await comment('b1', 'rja3t'), isA<Ok<ChatMessage>>());
    await audience.mute(
      sellerId: 's2',
      liveId: 'l1',
      userId: 'b1',
      minutes: 60,
    );
    await audience.mute(sellerId: 's2', liveId: 'l1', userId: 'b1', minutes: 0);
    expect(await comment('b1', 'merci'), isA<Ok<ChatMessage>>());
  });

  test('blocked words refuse viewer comments, not the seller', () async {
    expect(
      await audience.addBlockedWord(sellerId: 'b1', word: 'khayeb'),
      failsWith(RuleCode.notOwner),
    );
    await audience.addBlockedWord(sellerId: 's2', word: 'KHAYEB');
    expect(await audience.watchBlockedWords('s2').first, ['khayeb']);
    expect(await comment('b1', 'enti khayeb'), failsWith(RuleCode.blockedWord));
    expect(await comment('b1', 'khayeba?'), isA<Ok<ChatMessage>>());
    expect(await comment('s2', 'khayeb'), isA<Ok<ChatMessage>>());
    await audience.removeBlockedWord(sellerId: 's2', word: 'Khayeb');
    expect(await comment('b1', 'enti khayeb'), isA<Ok<ChatMessage>>());
    for (var i = 0; i < maxBlockedWords; i++) {
      await audience.addBlockedWord(sellerId: 's2', word: 'w$i');
    }
    expect(
      await audience.addBlockedWord(sellerId: 's2', word: 'one-more'),
      failsWith(RuleCode.limitReached),
    );
  });

  test('hidden comments are kept for the author and the seller', () async {
    final sent = (await comment('b1', 'raqmi 22 333 444')) as Ok<ChatMessage>;
    await chat.pinMessage(
      callerId: 's2',
      liveId: 'l1',
      messageId: sent.value.id,
    );
    expect(
      await audience.hideMessage(
        sellerId: 'b2',
        messageId: sent.value.id,
        hidden: true,
      ),
      failsWith(RuleCode.notOwner),
    );
    await audience.hideMessage(
      sellerId: 's2',
      messageId: sent.value.id,
      hidden: true,
    );
    final read = chat.read('l1');
    expect(read.pinned, isNull);
    expect(read.messages.single.hidden, isTrue);
  });

  test('a blocked user cannot comment, buy or bid', () async {
    db.blocks.add(('s2', 'b1'));
    expect(await comment('b1', 'ahla'), failsWith(RuleCode.blocked));
    expect(
      await FakePurchaseRepository(
        db,
      ).buyNow(purchaseId: 'p1', liveId: 'l1', itemId: 's2-2', buyerId: 'b1'),
      failsWith(RuleCode.blocked),
    );
    db.items['s2-4'] = db.items['s2-4']!.copyWith(
      sellingMethod: SellingMethod.auction,
      priceMillimes: 20000,
    );
    final auction = await FakeAuctionRepository(db).startAuction(
      callerId: 's2',
      liveId: 'l1',
      itemId: 's2-4',
      startPriceMillimes: 20000,
      minIncrementMillimes: 1000,
      duration: const Duration(seconds: 30),
      mode: AuctionMode.standard,
    );
    expect(
      await FakeAuctionRepository(db).placeBid(
        bidId: 'bid1',
        auctionId: (auction as Ok<Auction>).value.id,
        bidderId: 'b1',
        amountMillimes: 21000,
      ),
      failsWith(RuleCode.blocked),
    );
  });

  test('a verified-only live sells to buyers who received an order', () async {
    await deliveredOrder(db);
    expect(
      await audience.setVerifiedOnly(sellerId: 'b1', liveId: 'l1', on: true),
      failsWith(RuleCode.notOwner),
    );
    await audience.setVerifiedOnly(sellerId: 's2', liveId: 'l1', on: true);
    final buy = FakePurchaseRepository(db);
    expect(
      await buy.buyNow(
        purchaseId: 'p2',
        liveId: 'l1',
        itemId: 's2-2',
        buyerId: 'b2',
      ),
      failsWith(RuleCode.verifiedBuyersOnly),
    );
    expect(
      await buy.buyNow(
        purchaseId: 'p3',
        liveId: 'l1',
        itemId: 's2-1',
        buyerId: 'b1',
      ),
      isA<Ok<Object?>>(),
    );
    await audience.setVerifiedOnly(sellerId: 's2', liveId: 'l1', on: false);
    expect(
      await buy.buyNow(
        purchaseId: 'p4',
        liveId: 'l1',
        itemId: 's2-2',
        buyerId: 'b2',
      ),
      isA<Ok<Object?>>(),
    );
  });

  test('polls: one open per live, votes move, closed polls refuse', () async {
    Future<Result<LivePoll>> start(String id) => audience.startPoll(
      pollId: id,
      sellerId: 's2',
      liveId: 'l1',
      question: ' Ama loun? ',
      options: ['A7mer', 'Azrak'],
    );
    final poll = ((await start('q1')) as Ok<LivePoll>).value;
    expect(poll.question, 'Ama loun?');
    expect(await start('q2'), failsWith(RuleCode.pollOpen));
    await audience.vote(userId: 'b1', pollId: 'q1', option: 0);
    await audience.vote(userId: 'b2', pollId: 'q1', option: 1);
    final moved = await audience.vote(userId: 'b1', pollId: 'q1', option: 1);
    expect((moved as Ok<LivePoll>).value.counts, [0, 2]);
    expect(
      await audience.vote(userId: 'b1', pollId: 'q1', option: 2),
      failsWith(RuleCode.invalidPoll),
    );
    final mine = await audience.watchPoll(liveId: 'l1', userId: 'b1').first;
    expect(mine!.myVote, 1);
    expect(mine.percent(1), 100);
    expect(
      await audience.closePoll(sellerId: 'b1', pollId: 'q1'),
      failsWith(RuleCode.notOwner),
    );
    await audience.closePoll(sellerId: 's2', pollId: 'q1');
    expect(
      await audience.vote(userId: 'b2', pollId: 'q1', option: 0),
      failsWith(RuleCode.pollClosed),
    );
    expect(await start('q3'), isA<Ok<LivePoll>>());
  });

  test('the viewer list keeps who was seen in the last minute', () async {
    await deliveredOrder(db);
    await audience.heartbeat(liveId: 'l1', userId: 'b1');
    now = now.add(const Duration(seconds: 30));
    await audience.heartbeat(liveId: 'l1', userId: 'b2');
    await audience.mute(
      sellerId: 's2',
      liveId: 'l1',
      userId: 'b2',
      minutes: 15,
    );
    var viewers = await audience
        .watchViewers(liveId: 'l1', sellerId: 's2')
        .first;
    expect(viewers.map((v) => v.userId), ['b1', 'b2']);
    expect(viewers.first.verified, isTrue);
    expect(viewers.last.verified, isFalse);
    expect(viewers.last.mutedUntil, isNotNull);
    expect(
      await audience.watchViewers(liveId: 'l1', sellerId: 'b1').first,
      isEmpty,
    );
    now = now.add(const Duration(seconds: 31));
    viewers = await audience.watchViewers(liveId: 'l1', sellerId: 's2').first;
    expect(viewers.map((v) => v.userId), ['b2']);
  });
}
