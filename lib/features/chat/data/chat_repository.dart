import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/chat/domain/chat_message.dart';

/// A live's chat (scope 2.12, 3.4): comments, seller messages, one pinned
/// message, reactions, and sale events that the server writes itself.
abstract interface class ChatRepository {
  /// Sends a comment while the live is on. The seller's own comments become
  /// seller messages. The same [messageId] sent twice is stored once.
  Future<Result<ChatMessage>> sendComment({
    required String messageId,
    required String liveId,
    required String authorId,
    required String text,
  });

  /// The seller pins a comment or a seller message; null unpins.
  Future<Result<void>> pinMessage({
    required String callerId,
    required String liveId,
    required String? messageId,
  });

  /// Adds [count] reactions (the app sends them in small batches).
  Future<Result<void>> react({
    required String liveId,
    required String userId,
    required Reaction reaction,
    int count = 1,
  });

  /// The last lines, the pinned message and the reaction total, live.
  Stream<LiveChat> watchChat(String liveId);
}
