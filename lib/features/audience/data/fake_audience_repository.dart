import 'package:souk_live/core/fake/fake_backend.dart';
import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/audience/data/audience_repository.dart';
import 'package:souk_live/features/audience/domain/audience.dart';
import 'package:souk_live/features/chat/domain/chat_message.dart';
import 'package:souk_live/features/live/domain/live_session.dart';

bool _blocked(FakeBackend db, String a, String b) =>
    db.blocks.contains((a, b)) || db.blocks.contains((b, a));

/// Whether [userId] is a verified buyer in mock mode (see [isVerifiedBuyer]).
bool fakeIsVerified(FakeBackend db, String userId) =>
    isVerifiedBuyer(db.orders.values.where((o) => o.buyerId == userId));

/// The check of `check_buyer_allowed`, run before every fake purchase, bid
/// and accepted offer: blocks both ways and verified-only lives.
RuleCode? fakeBuyerRefusal(FakeBackend db, String liveId, String buyerId) {
  final live = db.lives[liveId];
  if (live == null) return null;
  if (_blocked(db, buyerId, live.sellerId)) return RuleCode.blocked;
  if (live.verifiedBuyersOnly && !fakeIsVerified(db, buyerId)) {
    return RuleCode.verifiedBuyersOnly;
  }
  return null;
}

/// The extra comment checks of `check_chat_message` for viewers: blocks,
/// mutes and blocked words.
RuleCode? fakeCommentRefusal(
  FakeBackend db,
  LiveSession live,
  String authorId,
  String body,
) {
  if (authorId == live.sellerId) return null;
  if (_blocked(db, authorId, live.sellerId)) return RuleCode.blocked;
  final until = db.mutes[(live.id, authorId)];
  if (until != null && until.isAfter(db.clock())) return RuleCode.muted;
  if (hasBlockedWord(body, db.blockedWords[live.sellerId] ?? const {})) {
    return RuleCode.blockedWord;
  }
  return null;
}

/// Mock-mode audience tools with the rules of the P3-10 SQL.
class FakeAudienceRepository implements AudienceRepository {
  FakeAudienceRepository(this._db);

  final FakeBackend _db;

  Result<LiveSession> _owned(String sellerId, String liveId) {
    final live = _db.lives[liveId];
    if (live == null) return const Err(RuleFailure(RuleCode.notFound));
    if (live.sellerId != sellerId) {
      return const Err(RuleFailure(RuleCode.notOwner));
    }
    return Ok(live);
  }

  @override
  Future<void> heartbeat({
    required String liveId,
    required String userId,
  }) async {
    final now = _db.clock();
    final viewers = _db.liveViewers.putIfAbsent(liveId, () => {});
    final joined = viewers[userId]?.$1 ?? now;
    viewers[userId] = (joined, now);
    _db.notify();
  }

  @override
  Stream<List<LiveViewer>> watchViewers({
    required String liveId,
    required String sellerId,
  }) => _db.watch(() {
    if (_db.lives[liveId]?.sellerId != sellerId) return const <LiveViewer>[];
    final now = _db.clock();
    final rows =
        (_db.liveViewers[liveId] ?? const {}).entries
            .where((e) => now.difference(e.value.$2) < viewerFreshness)
            .map((e) {
              final until = _db.mutes[(liveId, e.key)];
              return LiveViewer(
                userId: e.key,
                name: _db.users[e.key]?.displayName ?? '',
                joinedAt: e.value.$1,
                lastSeenAt: e.value.$2,
                verified: fakeIsVerified(_db, e.key),
                mutedUntil: until != null && until.isAfter(now) ? until : null,
              );
            })
            .toList()
          ..sort((a, b) => a.joinedAt.compareTo(b.joinedAt));
    return rows;
  });

  @override
  Future<Result<void>> hideMessage({
    required String sellerId,
    required String messageId,
    required bool hidden,
  }) async {
    await _db.delay();
    final message = _db.chat[messageId];
    if (message == null) return const Err(RuleFailure(RuleCode.notFound));
    if (_owned(sellerId, message.liveId) case Err(:final failure)) {
      return Err(failure);
    }
    if (message.kind != ChatKind.comment) {
      return const Err(RuleFailure(RuleCode.notPinnableMessage));
    }
    _db.chat[messageId] = message.copyWith(hidden: hidden);
    if (hidden && _db.pinnedMessages[message.liveId] == messageId) {
      _db.pinnedMessages.remove(message.liveId);
    }
    _db.notify();
    return const Ok(null);
  }

  @override
  Future<Result<DateTime?>> mute({
    required String sellerId,
    required String liveId,
    required String userId,
    required int minutes,
  }) async {
    await _db.delay();
    final owned = _owned(sellerId, liveId);
    if (owned case Err(:final failure)) return Err(failure);
    if (userId == sellerId ||
        !(minutes == 0 || muteChoices.contains(minutes))) {
      return const Err(RuleFailure(RuleCode.invalidMute));
    }
    if (minutes == 0) {
      _db
        ..mutes.remove((liveId, userId))
        ..notify();
      return const Ok(null);
    }
    final until = _db.clock().add(Duration(minutes: minutes));
    _db
      ..mutes[(liveId, userId)] = until
      ..notify();
    return Ok(until);
  }

  @override
  Stream<DateTime?> watchMyMute({
    required String liveId,
    required String userId,
  }) => _db.watch(() {
    final until = _db.mutes[(liveId, userId)];
    return until != null && until.isAfter(_db.clock()) ? until : null;
  });

  @override
  Stream<List<String>> watchBlockedWords(String sellerId) => _db.watch(
    () => (_db.blockedWords[sellerId] ?? const <String>{}).toList()..sort(),
  );

  @override
  Future<Result<String>> addBlockedWord({
    required String sellerId,
    required String word,
  }) async {
    await _db.delay();
    if (_db.users[sellerId]?.isSeller != true) {
      return const Err(RuleFailure(RuleCode.notOwner));
    }
    final checked = checkBlockedWord(word);
    if (checked case Err(:final failure)) return Err(failure);
    final w = (checked as Ok<String>).value;
    final words = _db.blockedWords.putIfAbsent(sellerId, () => {});
    if (words.contains(w)) return Ok(w);
    if (words.length >= maxBlockedWords) {
      return const Err(RuleFailure(RuleCode.limitReached));
    }
    words.add(w);
    _db.notify();
    return Ok(w);
  }

  @override
  Future<Result<void>> removeBlockedWord({
    required String sellerId,
    required String word,
  }) async {
    await _db.delay();
    _db.blockedWords[sellerId]?.remove(word.trim().toLowerCase());
    _db.notify();
    return const Ok(null);
  }

  @override
  Future<Result<void>> setVerifiedOnly({
    required String sellerId,
    required String liveId,
    required bool on,
  }) async {
    await _db.delay();
    final owned = _owned(sellerId, liveId);
    if (owned case Err(:final failure)) return Err(failure);
    _db
      ..lives[liveId] = (owned as Ok<LiveSession>).value.copyWith(
        verifiedBuyersOnly: on,
      )
      ..notify();
    return const Ok(null);
  }

  /// Closed by the seller, or because the live is no longer on.
  LivePoll _withState(LivePoll poll) {
    if (poll.closedAt != null) return poll;
    final live = _db.lives[poll.liveId];
    if (live?.status == LiveStatus.live) return poll;
    return poll.copyWith(closedAt: live?.endedAt ?? _db.clock());
  }

  @override
  Future<Result<LivePoll>> startPoll({
    required String pollId,
    required String sellerId,
    required String liveId,
    required String question,
    required List<String> options,
  }) async {
    await _db.delay();
    if (_db.polls[pollId] case final existing?) return Ok(existing);
    final owned = _owned(sellerId, liveId);
    if (owned case Err(:final failure)) return Err(failure);
    if ((owned as Ok<LiveSession>).value.status != LiveStatus.live) {
      return const Err(RuleFailure(RuleCode.liveNotOn));
    }
    final checked = checkPoll(question, options);
    if (checked case Err(:final failure)) return Err(failure);
    final poll =
        (checked as Ok<({String question, List<String> options})>).value;
    if (_db.polls.values.any((p) => p.liveId == liveId && p.isOpen)) {
      return const Err(RuleFailure(RuleCode.pollOpen));
    }
    final created = LivePoll(
      id: pollId,
      liveId: liveId,
      question: poll.question,
      options: poll.options,
      counts: List.filled(poll.options.length, 0),
      createdAt: _db.clock(),
    );
    _db
      ..polls[pollId] = created
      ..notify();
    return Ok(created);
  }

  @override
  Future<Result<LivePoll>> closePoll({
    required String sellerId,
    required String pollId,
  }) async {
    await _db.delay();
    final poll = _db.polls[pollId];
    if (poll == null) return const Err(RuleFailure(RuleCode.notFound));
    if (_owned(sellerId, poll.liveId) case Err(:final failure)) {
      return Err(failure);
    }
    final closed = poll.copyWith(closedAt: poll.closedAt ?? _db.clock());
    _db
      ..polls[pollId] = closed
      ..notify();
    return Ok(closed);
  }

  @override
  Future<Result<LivePoll>> vote({
    required String userId,
    required String pollId,
    required int option,
  }) async {
    await _db.delay();
    final stored = _db.polls[pollId];
    if (stored == null) return const Err(RuleFailure(RuleCode.notFound));
    if (!_withState(stored).isOpen) {
      return const Err(RuleFailure(RuleCode.pollClosed));
    }
    if (option < 0 || option >= stored.options.length) {
      return const Err(RuleFailure(RuleCode.invalidPoll));
    }
    final before = _db.pollVotes[(pollId, userId)];
    if (before == option) return Ok(stored.copyWith(myVote: option));
    final counts = [...stored.counts];
    if (before != null) counts[before]--;
    counts[option]++;
    final next = stored.copyWith(counts: counts);
    _db
      ..polls[pollId] = next
      ..pollVotes[(pollId, userId)] = option
      ..notify();
    return Ok(next.copyWith(myVote: option));
  }

  @override
  Stream<LivePoll?> watchPoll({
    required String liveId,
    required String userId,
  }) => _db.watch(() {
    final polls = _db.polls.values.where((p) => p.liveId == liveId).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    if (polls.isEmpty) return null;
    final poll = _withState(polls.last);
    return poll.copyWith(myVote: _db.pollVotes[(poll.id, userId)]);
  });
}
