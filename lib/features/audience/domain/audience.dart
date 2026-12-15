import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/chat/domain/chat_message.dart';
import 'package:souk_live/features/orders/domain/order.dart';

part 'audience.freezed.dart';

/// How often an open live room tells the server the viewer is still there.
const Duration viewerHeartbeat = Duration(seconds: 30);

/// A viewer counts as watching this long after their last heartbeat.
const Duration viewerFreshness = Duration(seconds: 60);

/// The mute lengths the seller can pick, in minutes (the server checks the
/// same list).
const List<int> muteChoices = [5, 15, 60];

/// The most blocked words a seller may keep.
const int maxBlockedWords = 100;

/// A poll has 2 to 4 answers.
const int minPollOptions = 2;
const int maxPollOptions = 4;
const int maxPollQuestion = 120;
const int maxPollOption = 40;

/// One person watching a live, as the seller sees them (scope 2.12).
@freezed
abstract class LiveViewer with _$LiveViewer {
  const factory LiveViewer({
    required String userId,
    required String name,
    required DateTime joinedAt,
    required DateTime lastSeenAt,

    /// Has already received an order (see [isVerifiedBuyer]).
    @Default(false) bool verified,

    /// Set while the seller has muted them in this live.
    DateTime? mutedUntil,
  }) = _LiveViewer;
}

/// A live poll and its results so far.
@freezed
abstract class LivePoll with _$LivePoll {
  const factory LivePoll({
    required String id,
    required String liveId,
    required String question,
    required List<String> options,
    required List<int> counts,
    required DateTime createdAt,
    DateTime? closedAt,

    /// The answer this viewer picked, if any.
    int? myVote,
  }) = _LivePoll;
}

extension LivePollX on LivePoll {
  bool get isOpen => closedAt == null;
  int get totalVotes => counts.fold(0, (a, b) => a + b);

  /// The share of [option] in whole percent; 0 with no votes yet.
  int percent(int option) =>
      totalVotes == 0 ? 0 : (counts[option] * 100 / totalVotes).round();
}

/// The chat filters the seller can pick (scope 2.12).
enum ChatFilter { all, questions, buyers }

/// A verified buyer has received at least one order. The owner can change
/// this rule later; the server uses the same one.
bool isVerifiedBuyer(Iterable<Order> ordersOfBuyer) => ordersOfBuyer.any(
  (o) => o.status == OrderStatus.delivered || o.status == OrderStatus.completed,
);

/// Lower case, trimmed; refused unless it is one word of 2 to 30 characters.
Result<String> checkBlockedWord(String word) {
  final w = word.trim().toLowerCase();
  if (w.length < 2 || w.length > 30 || w.contains(RegExp(r'\s'))) {
    return const Err(RuleFailure(RuleCode.invalidBlockedWord));
  }
  return Ok(w);
}

final _nonWord = RegExp(r'[^\p{L}\p{N}]+', unicode: true);

/// True when a whole word of [body] is one of [words] (lower case), so
/// "flouss" does not block "floussek".
bool hasBlockedWord(String body, Set<String> words) {
  if (words.isEmpty) return false;
  return body.toLowerCase().split(_nonWord).any(words.contains);
}

/// The trimmed question and answers, or `invalidPoll`.
Result<({String question, List<String> options})> checkPoll(
  String question,
  List<String> options,
) {
  final q = question.trim();
  final o = [for (final option in options) option.trim()];
  if (q.isEmpty ||
      q.length > maxPollQuestion ||
      o.length < minPollOptions ||
      o.length > maxPollOptions ||
      o.any((x) => x.isEmpty || x.length > maxPollOption)) {
    return const Err(RuleFailure(RuleCode.invalidPoll));
  }
  return Ok((question: q, options: o));
}

/// A comment that asks something.
bool isQuestion(ChatMessage m) =>
    m.kind == ChatKind.comment && m.body.contains(RegExp('[?؟]'));

/// The chat lines the seller sees under [filter]. Sale events stay in
/// "all" only; "buyers" keeps comments from people who bought in this live.
List<ChatMessage> filterChat(
  List<ChatMessage> lines,
  ChatFilter filter,
  Set<String> buyerIds,
) => switch (filter) {
  ChatFilter.all => lines,
  ChatFilter.questions => lines.where(isQuestion).toList(),
  ChatFilter.buyers =>
    lines
        .where(
          (m) => m.kind == ChatKind.comment && buyerIds.contains(m.authorId),
        )
        .toList(),
};

/// Whether [viewerId] sees [m]: hidden comments show only to their author
/// and the seller (the server does the same).
bool showsTo(
  ChatMessage m, {
  required String? viewerId,
  required bool asSeller,
}) => !m.hidden || asSeller || m.authorId == viewerId;
