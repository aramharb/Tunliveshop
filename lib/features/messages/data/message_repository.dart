import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/messages/domain/direct_message.dart';

/// Private messages, blocks and reports (P3-04). Real implementation:
/// `conversations` and `messages` tables (read), Edge Function `messages`
/// (send, read), `blocks` and `reports` tables under row-level security.
abstract interface class MessageRepository {
  /// The person's conversations, newest message first.
  Stream<List<Conversation>> watchConversations(String userId);

  /// Messages between [userId] and [otherId], oldest first.
  Stream<List<DirectMessage>> watchThread(String userId, String otherId);

  /// Sends a message. Refused with `blocked`, `invalidMessage`,
  /// `limitReached`, `notOwner` (a shop writing first to someone with no
  /// order) or `notFound`. Retrying with the same [id] sends nothing new.
  Future<Result<DirectMessage>> send({
    required String id,
    required String senderId,
    required String to,
    required String body,
    String? itemId,
    String? orderId,
  });

  Future<Result<void>> markRead({
    required String userId,
    required String otherId,
  });

  /// The name to show for [userId]: the shop's name, else the display name.
  Stream<String> watchName(String userId);

  /// Whether [userId] blocked [otherId].
  Stream<bool> watchBlocked(String userId, String otherId);

  Future<Result<void>> setBlocked({
    required String userId,
    required String otherId,
    required bool blocked,
  });

  /// Sends a person or a message to the owner's report list.
  Future<Result<void>> report({
    required String reporterId,
    required String reason,
    String? userId,
    String? messageId,
  });
}
