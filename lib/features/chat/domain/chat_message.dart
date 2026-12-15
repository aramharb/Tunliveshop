import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:souk_live/core/result.dart';

part 'chat_message.freezed.dart';

/// What a chat line is. Comments and seller messages are typed by people;
/// the others are sale events the server adds (scope 2.12, 3.4).
enum ChatKind { comment, seller, purchase, bid, auctionWon }

/// Reactions viewers can send. They float over the video and add to the
/// live's total; they are not stored one by one.
enum Reaction { heart, fire, laugh, wow }

/// The longest comment accepted (the server checks the same limit).
const int maxCommentLength = 200;

/// How many lines the chat keeps on screen.
const int chatWindow = 100;

/// One line in a live's chat.
@freezed
abstract class ChatMessage with _$ChatMessage {
  const factory ChatMessage({
    /// From the phone for comments, so a retry is stored once (FE-15).
    required String id,
    required String liveId,
    required String authorId,

    /// Shown name of the author (joined from profiles by the server).
    required String authorName,
    required ChatKind kind,
    required DateTime createdAt,

    /// The text of a comment or a seller message.
    @Default('') String body,

    /// The product of a sale event, and its code as shown (#024).
    String? itemId,
    int? itemCode,

    /// The bid, or the winning price.
    int? amountMillimes,

    /// Hidden by the seller (P3-10): shown only to its author and the
    /// seller. The server leaves it out for everyone else.
    @Default(false) bool hidden,
  }) = _ChatMessage;
}

/// Everything the chat shows: the last lines, the pinned message and the
/// live's reaction total.
@freezed
abstract class LiveChat with _$LiveChat {
  const factory LiveChat({
    @Default(<ChatMessage>[]) List<ChatMessage> messages,
    ChatMessage? pinned,
    @Default(0) int reactionCount,

    /// The latest reactions, newest last, for the floating animation.
    @Default(<ReactionEvent>[]) List<ReactionEvent> recentReactions,
  }) = _LiveChat;
}

/// One reaction sent by someone. [seq] grows, so a screen can tell which
/// ones it has already shown.
@freezed
abstract class ReactionEvent with _$ReactionEvent {
  const factory ReactionEvent({required int seq, required Reaction reaction}) =
      _ReactionEvent;
}

/// How many recent reactions are kept for the animation.
const int recentReactionWindow = 20;

/// The emoji drawn for a reaction.
String reactionEmoji(Reaction reaction) => switch (reaction) {
  Reaction.heart => '❤️',
  Reaction.fire => '🔥',
  Reaction.laugh => '😂',
  Reaction.wow => '😮',
};

extension ChatMessageX on ChatMessage {
  /// Typed by a person, so it can be pinned.
  bool get isTyped => kind == ChatKind.comment || kind == ChatKind.seller;
}

/// Trims a comment and checks its length in code points, like the server;
/// returns the text to send.
Result<String> validateComment(String text) {
  final trimmed = text.trim();
  if (trimmed.isEmpty || trimmed.runes.length > maxCommentLength) {
    return const Err(RuleFailure(RuleCode.invalidComment));
  }
  return Ok(trimmed);
}

/// Oldest first, only the last [chatWindow] lines.
List<ChatMessage> chatLines(Iterable<ChatMessage> messages) {
  final sorted = messages.toList()
    ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  return sorted.length <= chatWindow
      ? sorted
      : sorted.sublist(sorted.length - chatWindow);
}
