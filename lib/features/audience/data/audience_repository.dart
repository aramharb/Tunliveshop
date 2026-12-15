import 'package:souk_live/core/result.dart';
import 'package:souk_live/features/audience/domain/audience.dart';

/// Audience tools in a live (P3-10, scope 2.12). Real implementation: the
/// app upserts its own `live_viewers` row every [viewerHeartbeat]; the
/// seller reads `live_viewer_list(live)`; `chat_blocked_words`,
/// `live_mutes`, `live_polls` and `live_poll_votes` are read under
/// row-level security; every change goes through the `audience` Edge
/// Function. Blocks reuse the message blocks (P3-04).
abstract interface class AudienceRepository {
  /// Tells the server this viewer still has the live open.
  Future<void> heartbeat({required String liveId, required String userId});

  /// Who watched in the last [viewerFreshness]; the seller only.
  Stream<List<LiveViewer>> watchViewers({
    required String liveId,
    required String sellerId,
  });

  /// Hides a comment (or shows it again). Hiding a pinned one unpins it.
  Future<Result<void>> hideMessage({
    required String sellerId,
    required String messageId,
    required bool hidden,
  });

  /// Mutes a viewer in this live for one of [muteChoices] minutes; 0 lifts
  /// the mute. Returns when it ends.
  Future<Result<DateTime?>> mute({
    required String sellerId,
    required String liveId,
    required String userId,
    required int minutes,
  });

  /// When this viewer's mute ends in the live, or null.
  Stream<DateTime?> watchMyMute({
    required String liveId,
    required String userId,
  });

  Stream<List<String>> watchBlockedWords(String sellerId);

  Future<Result<String>> addBlockedWord({
    required String sellerId,
    required String word,
  });

  Future<Result<void>> removeBlockedWord({
    required String sellerId,
    required String word,
  });

  /// Only verified buyers may buy or bid in the live while on.
  Future<Result<void>> setVerifiedOnly({
    required String sellerId,
    required String liveId,
    required bool on,
  });

  Future<Result<LivePoll>> startPoll({
    required String pollId,
    required String sellerId,
    required String liveId,
    required String question,
    required List<String> options,
  });

  Future<Result<LivePoll>> closePoll({
    required String sellerId,
    required String pollId,
  });

  /// One vote per viewer; voting again moves the vote.
  Future<Result<LivePoll>> vote({
    required String userId,
    required String pollId,
    required int option,
  });

  /// The live's newest poll (open or closed), with this viewer's vote.
  Stream<LivePoll?> watchPoll({required String liveId, required String userId});
}
